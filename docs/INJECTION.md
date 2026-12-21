> **Legacy note (2026-12-22).** Everything below describes the kernel-r/w
> runtime injector in `legacy-app/`, which is parked after BUG-005. The
> shipping injector is the TrollFools app in `injector/` — see
> `injector/README.md`.

# Runtime dylib injection — how it works and how to debug it

## Code map

| file | role |
|---|---|
| `app/Cofi/Injector/DSInjector.h/.m` | engine: environment, discovery, staging, policy, remote call, dlopen |
| `app/Cofi/Injector/DSInjectorViewController.h/.m` | Inject tab (target list, dylib list, import, run) |
| `app/Cofi/TaskRop/RemoteCall.h/.m` | exception-port hijack + remote function call |
| `app/Cofi/kexploit/*` | DarkSword kernel r/w, `proc_find`, offsets per band |
| `app/Cofi/kpf/patchfinder.m` | kernelcache grab + XPF symbols (`init_xpf`) |
| `app/Cofi/utils/sandbox.*` | sandbox escape used to write the target container |

## Sequence

1. **Environment** (`prepareEnvironment`)
   `kexploit_opa334()` → `kexploit_krw_ready()`; on <17 the sandbox is patched
   *before* XPF (`patch_sandbox_ext`, fallback `borrow_sandbox_ext`); then
   `init_xpf()` resolves `allproc`/`proc`/`task` layouts.
2. **Target resolution**
   `proc_find(pid)` (kernel walk) — never `task_for_pid`. The target's data
   container is read from
   `/var/mobile/Containers/Data/Application/*/.com.apple.mobile_container_manager.metadata.plist`
   (`MCMMetadataIdentifier` == bundle id).
3. **Staging**
   The dylib is copied to `<target container>/Documents/DSInject/<name>.dylib`
   (0755). The target can read its own container; our app can write it because
   the sandbox is escaped.
4. **Policy**
   `proc_ro = kread_ptr(proc + off_proc_p_proc_ro)`, `p_csflags` at
   `proc_ro + 0x1C` (xnu `bsd/sys/proc_ro.h`: `pr_proc` 0x0, `pr_task` 0x8,
   `p_uniqueid` 0x10, `p_idversion` 0x18, `p_csflags` 0x1C, `p_ucred` 0x20 —
   matches `off_proc_ro_pr_task = 0x8`, `off_proc_ro_p_ucred = 0x20`).
   Clear `CS_REQUIRE_LV|CS_RUNTIME|CS_HARD|CS_RESTRICT|CS_ENFORCEMENT`, set
   `CS_DEBUGGED|CS_GET_TASK_ALLOW`, log before/after/readback.
5. **Channel**
   `g_RC_targetProcOverride = proc`, then
   `init_remote_call_with_first_exception_timeout(comm, false, 15000)`.
6. **Call**
   `remote_call_trojan_mem()` gives a writable page inside the target;
   `remote_writeStr` puts the staged path there;
   `do_remote_call_stable(10000, "dlopen", path, RTLD_NOW|RTLD_GLOBAL, …)`.
7. **Diagnostics**
   On a null handle: `dlerror()` remote call + `remote_read` of the string.
   On success: `dlsym(handle, "ds_injector_entry")` and, when exported, a call
   with the handle as the first argument.
8. **Teardown**
   `destroy_remote_call()` (restores the hijacked thread and exception ports).

## What the log must show

```
[INJECT] environment: kernel r/w established, slide=0x…
[INJECT] environment: ready
[INJECT] inject: target pid=5315 proc=0xffffffe0… comm=FreeFire
[INJECT] stage: Monite.dylib -> /var/mobile/Containers/Data/Application/…/Documents/DSInject/Monite.dylib
[INJECT] policy: p_csflags=0x… (LV=… runtime=… hard=… restrict=… enforcement=…)
[INJECT] policy: p_csflags -> 0x… (readback 0x…)
[INJECT] inject: channel open (pid=5315)
[INJECT] inject: dlopen(…/Monite.dylib)
[INJECT] inject: dlopen -> 0x…            ← success
   or
[INJECT] inject: dlerror: <reason>        ← the real blocker
```

Read the failure by the last line:

| symptom | meaning | next step |
|---|---|---|
| `environment not ready` | exploit failed | check the Log tab for `[kexploit]` lines |
| `stage: mkdir/copy failed` | sandbox not escaped or container unknown | verify `check_sandbox_var_rw()==0`; check the container map |
| `channel failed — …` | TaskRop hijack refused | see `remote_call_init_failure_description`; 16.x needs the lara thread profile |
| `dlerror: … not valid for use in process` | code signing / library validation | rung A2/A3 |
| `dlerror: no such file` | staging path wrong or target sandbox | print the path, verify from the target's container |
| `dlopen -> 0x…` then nothing happens | payload loaded but idle | payload entry/constructor, offsets |

## Device test procedure

1. Install the IPA (TrollStore), open it, tap **Prepare exploit**.
2. Start Free Fire, return to the injector (it keeps running in background).
3. **Inject** tab → select Free Fire (green = running) → select `Monite.dylib`
   → **Inject**.
4. Collect `Log` tab output or `/var/mobile/Documents/chain-*.log`.
5. Record the result in `docs/BUGJOURNAL.md` with the exact `dlerror` text.

## Known constraints

* `dlopen` from a *file* is the only supported path; loading from memory is the
  manual-map fallback (rung B) and is not implemented.
* The dylib must be signed (ldid ad-hoc) before staging; the CI signs every
  payload.
* `proc_ro` does not exist on 15.0/15.1, so `relaxTargetCodeSigning` logs and
  skips there.

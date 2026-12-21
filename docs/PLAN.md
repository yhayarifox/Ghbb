# BlackSword Injector — plan

> **2026-12-22 pivot.** The injector is not the BlackSword external app any
> more. Shipping injector: `injector/` — the TrollFools engine forked from 33e
> `apps/trollfools-mizze` (commit `a6eac52`), one Enable/Disable button for
> `com.dts.freefireth`. The kernel-r/w app moved to `legacy-app/` after its last
> device run panicked the phone (BUG-005) and is built manually only.

Two delivery paths, one payload (`dylib/monite`, Monite FFTH, OB56 offsets):

| path | mechanism | coverage | status |
|---|---|---|---|
| **A. TrollFools** (`injector/`) | on-disk Mach-O injection + ldid re-sign of a TrollStore-installed game | iOS 14 – 17.x (TrollStore range) | shipping |
| **B. kernel runtime loader** (`legacy-app/`) | DarkSword kernel r/w + TaskRop remote `dlopen` | 15.0 – 18.7.1, 26.0 – 26.0.1 | parked after a panic |

Path A needs no kernel write at all, so it cannot panic the device and cannot
trip an anti-cheat kernel check. Path B is the only way to reach 18.x/26.x and
stays parked until (i) the BUG-005 root cause is known and (ii) the
code-signing relaxation is device-verified.

---

## 1. Repository layout

```
injector/                Swift injector app (TrollFools engine), ships the .tipa
legacy-app/              kernel-r/w external app (forked from BlackSword ob56-rebuild)
  Cofi/kexploit/         DarkSword kernel r/w + per-band offsets
  Cofi/kpf/              XPF driver: kernelcache grab + patchfinder symbols
  Cofi/TaskRop/          exception-port remote call (thread hijack, PAC signing)
  Cofi/Injector/         NEW: injection engine + UI
  Cofi/ESP/              external ESP (kept, unused by the Injector tab)
dylib/monite/            the payload dylib (Monite, FFTH), Theos build
  OFFSETS-OB55-to-OB56.md  generated migration report
tools/offsets_migrate/   il2cpp offset migration (script.json → script.json)
.github/workflows/       build-injector.yml (payload + .tipa), build-dylib.yml,
                         legacy-app.yml (manual)
```

## 2. Injection architecture

```
[Inject tab]
   │ prepare            kexploit_opa334()  → kernel r/w
   │                    patch_sandbox_ext() → our app can write containers
   │                    init_xpf()          → allproc / proc / task symbols
   ▼
[target pick]           filesystem scan: /var/containers/Bundle/Application
   │                    data container:  /var/mobile/Containers/Data/Application
   ▼
[inject]
   1. proc_find(pid)                          (kernel walk, no task_for_pid)
   2. stage dylib → <target container>/Documents/DSInject/<name>.dylib
   3. relax target p_csflags (proc_ro+0x1C): clear LV/runtime/hard/restrict,
      set CS_DEBUGGED|CS_GET_TASK_ALLOW, log before/after
   4. init_remote_call(target)                (exception-port hijack)
   5. write path into the target's scratch page, call dlopen(path, NOW|GLOBAL)
   6. on 0: call dlerror(), read the string back, log it
   7. dlsym("ds_injector_entry") and call it when the payload exports one
   8. destroy_remote_call()
```

`dlopen`/`dlsym`/`dlerror` resolve to the same address in both processes
because they live in the dyld shared cache, whose slide is per-boot, not
per-process — that is why the remote call can use the local `dlsym` result.

## 3. The hard problem: code signing of the injected dylib

`dlopen` of our dylib inside an App Store process is gated by AMFI/trust-cache
policy, not by the kernel r/w itself. The engine therefore ships a **ladder**
and logs exactly which rung the device allows:

| rung | mechanism | status |
|---|---|---|
| A0 | plain `dlopen` of an ldid-signed dylib (no policy patch) | probe — runs first |
| A1 | clear `CS_REQUIRE_LV/CS_RUNTIME/CS_HARD/CS_RESTRICT/CS_ENFORCEMENT` in `proc_ro.p_csflags` | implemented |
| A2 | disable kernel code-signing policy (`cs_config` allow-any-signature bits, the modern equivalent of the `amfi_get_out_of_my_way` boot-arg) | next, needs kernelcache-verified finder |
| A3 | insert the dylib's cdhash into a dynamic trust cache module | later, per-band structures |
| B  | manual map: create the executable mapping through `vm_map_enter` via kernel r/w, bind symbols ourselves, call the initializer | fallback of last resort |

Notes that drive this ladder:

* `amfi_get_out_of_my_way` is **not** a global in modern XNU. It is a local
  parsed in `cs_init()` and folded into `cs_config`
  (`CS_CONFIG_ALLOW_ANY_SIGNATURE | CS_CONFIG_GET_OUT_OF_MY_WAY`), which is
  `SECURITY_READ_ONLY_LATE` — so a runtime patch has to go through the
  physical alias, and `cs_config` must be found with a patchfinder.
* dyld caches library-validation state at launch, so patching `p_csflags`
  alone cannot retroactively change the target's dyld decision; A1 is kept
  because it still relaxes kernel-side checks and because the readback is
  useful evidence.
* iOS 17+ / 26 may enforce signing in TXM rather than in `cs_config`. A2/A3
  must be verified per band against a real kernelcache before shipping.

## 4. Version matrix

| iOS | exploit | remote call | injection rung target |
|---|---|---|---|
| 15.0–15.1.1 | DarkSword (no proc_ro band) | 16.x port (unproven on 15) | A0→A2 |
| 15.2–15.8.x | DarkSword (proc_ro band) | 16.x port | A0→A2 |
| 16.0–16.7.x | DarkSword (Lara band + 20G75 profile) | device-proven | A0→A2 |
| 17.0–17.7.x | DarkSword (Cofi tables) | device-proven | A0→A3 |
| 18.0–18.7.1 | DarkSword (Cofi tables) | device-proven | A0→A3 |
| 26.0–26.0.1 | DarkSword (Cofi tables) | device-proven | A0→A3 |

The first device test is **iOS 16.6 / iPhone 12**, the only configuration with
a proven chain end to end in the parent project.

## 5. Phases

**Phase 1 — scaffold (this commit).**
App forked from `dump/ob56`/`ob56-rebuild`, injector engine + Inject tab, CI
for app and dylib, offset-migration tooling, docs. Deliverable: a green build
and an IPA that runs the chain and reports the A0/A1 probe result.

**Phase 2 — device probe on 16.6.**
Run the chain, inject into Free Fire, read the log:
* `dlopen -> 0x…` → signing is not a blocker on this device; proceed to the
  payload work.
* `dlerror: … code signature …` → implement A2 (kernelcache-verified
  `cs_config` finder) and re-test.
* channel failure → the 16.x RemoteCall port needs the same work the parent
  project did for SpringBoard (fix15/fix16/fix17 lessons apply).

**Phase 3 — payload (Monite → OB56).**
`tools/offsets_migrate` already resolves **48/49** method offsets from the OB55
dump to the OB56 dump. Remaining: three obfuscated-class symbols
(`GetLocalPlayer`, `Player_TakeDamage`, `SilentAim_VTableMethod`) need class
fingerprinting (field-layout matching against `dump.cs`), plus a review of the
27 field offsets. Then the dylib is rebuilt for OB56 and injected.

**Phase 4 — matrix.**
Repeat the probe on 15.x, 17.x, 18.x, 26.x; add per-band injection rungs where
the device evidence demands them. Every new failure gets a BUGJOURNAL entry.

## 6. Non-goals / rules

* No PAC/PPL bypass: DarkSword is data-only.
* No `task_for_pid`/`vm_read`/`vm_write` in the game I/O path.
* No idle writes into the target: the injector writes only the staged path and
  the payload's own state.
* Never select an offset from the iOS version alone when a kernelcache/profile
  check is possible.

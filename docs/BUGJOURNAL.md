# Bug journal — BlackSword Injector

Append-only. Every failure (panic, crash, silent logic failure, broken build,
regression) gets an entry the same session it is diagnosed.

Format: manifest → evidence → root cause → fix → status → lesson.
Status: `OPEN` (not understood / not fixed), `FIXED-UNVERIFIED` (fix merged,
needs a device run), `FIXED` (verified on device).

---

## BUG-001 — no device run yet (2026-12-21)

Manifest: this repository is a scaffold; the injection path has never executed
on a device.

Evidence: none.

Root cause: n/a.

Fix: n/a.

Status: OPEN — first device run is the 16.6 / iPhone 12 probe described in
`docs/PLAN.md` §5 phase 2.

Lesson: the first build must be a probe, not a feature drop. The engine logs
`dlopen`'s handle and `dlerror`'s text so the code-signing gate can be read
from one run instead of guessed.

## BUG-002 — build: `libproc.h` not found (2026-12-21)

Manifest: CI run 50895656893 failed at compile with
`app/Cofi/Injector/DSInjector.m:9:9: error: 'libproc.h' file not found`.

Evidence: build-injector.log line 5436.

Root cause: `proc_pidpath()` is declared in `<libproc.h>`, which exists in the
macOS SDK but is not shipped in the iOS SDK, even though the symbol is present
in libproc on device.

Fix: drop the import and declare the single symbol
(`extern int proc_pidpath(int, void *, uint32_t)`) with a local
`PROC_PIDPATHINFO_MAXSIZE`.

Status: FIXED (build green, run 50903394008).

Lesson: the iOS SDK is not the macOS SDK — headers that exist for simulator
hosts often do not exist for the device target. Declare the symbol instead of
importing the framework header.

## BUG-003 — build: too few arguments to `do_remote_call_stable_addr` (2026-12-21)

Manifest: would have failed compilation once BUG-002 was fixed; caught by
reading the header before the next run.

Evidence: `RemoteCall.h:62` takes `(timeout, pcAddr, name, x0…x7)` — eleven
parameters; the entry-point call passed ten.

Root cause: register arguments are positional; a missing tail argument silently
shifts nothing but does not compile.

Fix: pass all eight x registers (`handle` + seven zeros).

Status: FIXED (build green).

Lesson: remote-call sites are wide (8 registers); count them against the header
every time, and prefer a small wrapper over repeated 10-argument calls.

## BUG-004 — build: DSLOG macro with C string literals (2026-12-21)

Manifest: CI run 50897173629 failed with
`DSInjector.m:85:15: error: string literal must be prefixed by '@'`.

Evidence: build-injector.log lines 6925-7058 (36 sites).

Root cause: the log macro forwards its first argument to
`[NSString stringWithFormat:]`, which needs an NSString, while call sites used
C literals.

Fix: all `DSLOG("…")` call sites became `DSLOG(@"…")`.

Status: FIXED (build green).

Lesson: a printf-style macro that ends in `stringWithFormat:` must take ObjC
literals; keep the conversion inside the macro only if every call site is a
literal.

## BUG-005 — device panic after running the BlackSword-based injector (2026-12-22 01:22)

Manifest: `panic-full-2026-12-22-012237.000.ips` (bug_type 210, iPhone13,2 /
iOS 16.6 / 20G75) followed 5 s later by `ResetCounter-2026-12-22-012242.ips`
(bug_type 115, reset count 1). The device rebooted.

Evidence:
```
panic(cpu 4 caller 0xfffffff0180f7fec): zone bound checks:
  address 0xffffffdfe74248d8 is a per-cpu allocation @zalloc.c:1268
```
The .ips carries no kernel backtrace (only the stackshot), so the faulting
syscall path is not recoverable from it. `processByPid` at panic time lists
SpringBoard (32), backboardd (64), FreeFire (534) and BlackSword (618) — the
game and our app were both alive.

Two candidate root causes, in order of likelihood:

1. **Corrupted socket zone freed without parking.** The DarkSword primitive
   corrupts the control socket's `icmp6_filter` pointer; when the owning
   process frees that interior pointer the socket zone is corrupted and the
   next zone operation panics (the same class as the legacy project's
   "Invalid/destroyed mutex @lock_mtx.c:161"). The legacy app only parked the
   filters when the user tapped Settings → Safe Shutdown; our injector app
   never parked them, so closing the app was enough to trigger it.
2. **Unverified `proc_ro.p_csflags` write.** `relaxTargetCodeSigning:` writes
   `proc + off_proc_p_proc_ro` (0x18 on 16.x) + 0x1C. That offset pair was
   derived from xnu's `proc_ro.h`, not from a device-verified table, and no
   device log ever showed the printed `p_csflags=0x…` value. A wrong hop would
   write four bytes into an unrelated heap object — a per-cpu zone element
   would then fail the bounds check at free time.

Status: OPEN. The shipping path no longer performs kernel writes (the
TrollFools injector replaced the kernel-rw app), so the defect cannot recur
there. Reopening requires the chain log (`[INJECT]` lines) from the app run
that panicked.

Lesson: a kernel write is only as safe as the offset's provenance. Offsets
copied from a header must be device-verified before they ship, and a
data-only exploit still needs the socket park path on every exit route.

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

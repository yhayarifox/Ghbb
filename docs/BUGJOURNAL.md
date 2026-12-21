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

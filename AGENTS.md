# AGENTS.md — BlackSword Injector

Repo rules for any agent working here. The exploit engine in `app/` is a fork
of the BlackSword external-ESP project; its full engineering history lives in
`app/AGENTS.md`, `app/HISTORY.md` and `app/docs/BUGJOURNAL.md` — read those
before changing anything under `app/Cofi/kexploit`, `app/Cofi/kpf` or
`app/Cofi/TaskRop`. Those three directories are the parent project's code and
its lessons apply verbatim.

## What this repo is

An IPA that (1) takes kernel r/w with the in-tree DarkSword exploit on iOS
15.0–18.7.1 and 26.0–26.0.1 and (2) loads a dylib into a running process with
a TaskRop remote call. The payload dylib (Monite) is built from `dylib/`.

Read order for a new session: this file → `docs/PLAN.md` →
`docs/INJECTION.md` → `docs/BUGJOURNAL.md` → newest CI run.

## Hard rules

* **No `task_for_pid`, `vm_read`, `vm_write` in the game I/O path.** Transport
  is `proc → task → vm_map` through the kernel exploit.
* **No PAC/PPL bypass.** DarkSword is data-only; adding Titan/momentarius here
  is wrong by design.
* **No speculative kernel writes.** Every offset written to the kernel must be
  either device-proven or kernelcache-verified (`app/tools/kcverify`). When an
  offset is unknown, log and skip — never guess.
* **Per-band, per-device offsets.** New device evidence → a `sysctl`-gated
  profile block in `app/Cofi/kexploit/offsets.m`, applied last.
* **One variable per build.** Behavioural layers validated only on paper must
  not ride along with a bug-fix build.
* **Every new failure gets a `BUG-xxx` entry in `docs/BUGJOURNAL.md`** the same
  session it is diagnosed: manifest → evidence → root cause → fix → status
  (`OPEN` / `FIXED-UNVERIFIED` / `FIXED`) → lesson. Never delete entries.
* Docs are append-only: a wrong claim gets a dated correction, not an edit.
* Never push to `main` and never open a PR unless the user asks.

## CI contract

* `build-app.yml` (macOS) must produce `BlackSwordInjector.ipa` with
  `Payload/BlackSword.app/Info.plist` present and a universal arm64+arm64e
  executable. A good IPA is ~7 MB; "Parsing Error 302" in TrollStore means the
  bundle was packaged from the wrong directory.
* `build-dylib.yml` (Ubuntu + Theos) must produce an arm64 `MH_DYLIB`.
* Build logs are always uploaded, including on failure.

## Code conventions

* Objective-C++ where the engine needs C++ (offsets/il2cpp), plain ObjC for UI.
* Engine log lines go through `log_user("[INJECT] …")` so they land in the
  persistent chain log; UI-only state never goes to the log.
* `app/Cofi/Injector/` is the only place injection logic lives. Do not grow
  injection into `ESPInstallerViewController`.
* Xcode project uses `PBXFileSystemSynchronizedRootGroup`: new files under
  `app/Cofi/` are picked up automatically — do not hand-edit the pbxproj.

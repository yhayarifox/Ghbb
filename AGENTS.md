# AGENTS.md — BlackSword for Free Fire

**Current product (2026-12-22): one signed IPA.** `builder/` turns a clean
Free Fire 1.135.1 IPA into `FreeFire-BlackSword-1.135.1.ipa` — payload inside,
snapshot bypass inside, no key, no server, no injector app. Pipeline:

```
payload job (ubuntu + theos)  ->  dylib/monite/packages/Monite.dylib
ipa job     (ubuntu + ldid)   ->  builder/make_ipa.py -> verify_ipa.py (14 checks)
.github/workflows/build-ff-ipa.yml is the only shipping workflow
```

Hard rules learned the hard way:

* **Never truncate a Mach-O before ldid runs.** `ldid` asserts `end <= size`
  when `__LINKEDIT` no longer matches the file. Insert the load command next to
  the existing signature and let ldid replace it (builder/machotool.py).
* **Every Mach-O in the bundle must be re-signed** (launcher, UnityFramework,
  DataDomeSDK, payload). A stale CodeDirectory page is the `cs_invalid_page`
  SIGBUS of BUG-008 — `verify_ipa.py` fails the build instead.
* **The payload must not see its own artifacts.** `bs_is_hidden` hides
  `Monite.dylib` / `blacksword.zip` from the first frame; `bs_internal_depth`
  keeps the extractor's own `open`/`stat` calls on the real filesystem.
* **Snapshot first, then redirect.** `blacksword.zip` holds the pristine
  bundle; reads under the live bundle are rewritten to the extracted copy only
  once it is ready (marker file = zip size).
* Don't add a second workflow that builds the same payload (BUG-012).

Legacy trees below are kept for research only.

Two trees, one payload:

* `injector/` — the **shipping** app: a Swift TrollFools fork with one
  Enable/Disable button for `com.dts.freefireth`. It injects the dylib into the
  installed game bundle on disk and re-signs it with `ldid`. No kernel exploit.
* `legacy-app/` — the kernel-r/w external app (fork of the BlackSword
  external-ESP project, `ob56-rebuild`), parked after BUG-005. Its engineering
  history lives in `legacy-app/AGENTS.md`, `legacy-app/HISTORY.md` and
  `legacy-app/docs/BUGJOURNAL.md`; read those before touching
  `legacy-app/Cofi/kexploit`, `kpf` or `TaskRop`.

`dylib/monite/` is the payload (Monite FFTH), built with Theos.

Read order for a new session: this file → `docs/PLAN.md` →
`docs/BUGJOURNAL.md` → newest CI run.

## What this repo is

A single-button injector for Free Fire plus the menu dylib it injects.

| path | mechanism | coverage | status |
|---|---|---|---|
| A. `injector/` (TrollFools) | on-disk Mach-O injection + ldid re-sign of a TrollStore-installed game | iOS 14 – 17.x | shipping |
| B. `legacy-app/` (kernel r/w + TaskRop `dlopen`) | DarkSword data-only exploit | 15.0 – 18.7.1, 26.0 – 26.0.1 | parked (BUG-005) |

Path A writes nothing to the kernel, so it cannot panic the device. Path B is
the only route to 18.x/26.x and stays parked until the BUG-005 root cause is
known and the code-signing relaxation is device-verified.

## Hard rules

* **The shipping path does not write to the kernel.** Anything that needs
  kernel r/w belongs in `legacy-app/`, never in `injector/`.
* **No speculative kernel writes (legacy).** Every offset written to the kernel
  must be device-proven or kernelcache-verified (`legacy-app/tools/kcverify`).
  When an offset is unknown, log and skip — never guess.
* **Per-band, per-device offsets (legacy).** New device evidence → a
  `sysctl`-gated profile block in `legacy-app/Cofi/kexploit/offsets.m`.
* **No `task_for_pid`, `vm_read`, `vm_write` in the legacy game I/O path.**
  Its transport is `proc → task → vm_map`; no PAC/PPL bypass either.
* **Payload offsets come from the dump, never from memory.** Run
  `tools/offsets_migrate` against the current OB `script.json` and keep
  `dylib/monite/OFFSETS-*.md` in sync.
* **One variable per build.** Behavioural layers validated only on paper must
  not ride along with a bug-fix build.
* **Every new failure gets a `BUG-xxx` entry in `docs/BUGJOURNAL.md`** the same
  session it is diagnosed: manifest → evidence → root cause → fix → status
  (`OPEN` / `FIXED-UNVERIFIED` / `FIXED`) → lesson. Never delete entries.
* Docs are append-only: a wrong claim gets a dated correction, not an edit.
* Never push to `main` and never open a PR unless the user asks.

## CI contract

* `build-injector.yml` — job 1 builds `Monite.dylib` (Ubuntu + Theos), job 2
  builds and signs `BlackSword-Injector.tipa` on macOS. The `.tipa` must carry
  `Payload/BlackSword.app/Info.plist`, `CFBundleIdentifier =
  com.blacksword.injector`, the pinned `BlackSwordPayloadSHA256` and an arm64
  executable.
* `build-dylib.yml` (Ubuntu + Theos) must produce an arm64 `MH_DYLIB`.
* `legacy-app.yml` is manual-only.
* Build logs are always uploaded, including on failure.

## Code conventions

* Objective-C++ where the engine needs C++ (offsets/il2cpp), plain ObjC for UI.
* Engine log lines go through `log_user("[INJECT] …")` so they land in the
  persistent chain log; UI-only state never goes to the log.
* Injection logic lives in `injector/TrollFools/InjectorV3*.swift`; the
  single-button policy is `MizzeHomeView.swift` (`MizzeGameBackend`).
* `legacy-app`'s Xcode project uses `PBXFileSystemSynchronizedRootGroup`: new
  files under `legacy-app/Cofi/` are picked up automatically — do not hand-edit
  the pbxproj.
* `injector`'s project is a normal pbxproj: new Swift files must be added to
  the `TrollFools` target.

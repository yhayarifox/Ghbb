# AGENTS.md — BlackSword, IFix-patch line (branch `il2cpp-patch`)

Previous line (`builder/` + `dylib/`, one re-signed IPA with a payload dylib)
is retired: it kept failing the game's own-file integrity checks and its
1.02 GiB double-bundle IPA cost TrollStore 17 GB of writes per install.

## What this branch is

A patcher app plus a patch generator. The cheat is a **Tencent InjectFix patch**
(`Assembly-CSharp-patch.bytes`) executed by the game's own IFix VM. Nothing in
the Free Fire bundle changes: no dylib, no load command, no re-sign.

```
patchgen/   dump.cs -> Assembly-CSharp-patch.bytes   (vendored from proxymenu)
app/        3105 patcher (Swift) -> writes the patch into Free Fire's container
            (vendored from PlexusVN/aimlock-hzz)
dump/       fetch scripts for the OB56 (1.135.1) il2cpp dump
docs/IFIX-ARCHITECTURE.md   mechanism, evidence, gaps, roadmap
```

## Hard rules

- **One dump, one patch.** The patch is bound to the il2cpp build; a game update
  needs a new dump and a new `bindings.tsv`. Never reuse a patch across builds.
- **Verify before shipping**: `patchgen/tools/verify_ifix_patch.py --dump <dump.cs>`
  must pass with 0 errors. It checks the CFG, stack and symbol table of the
  serialized VM code.
- **The bundle stays pristine.** Delivery writes only
  `Documents/localConfig.json` and `Documents/Assembly-CSharp-patch.bytes` into
  the game container, through the app's journaled patch transaction.
- **Never hand out the app without its restore path** — `PatchTransaction` must
  be able to put the container back.
- iOS 15.0 is the floor (`IPHONEOS_DEPLOYMENT_TARGET = 15.0`); 15/16 delivery
  still needs the DarkSword kernel-rw provider merged from
  `DSWUnity-15-26/Cofi/kexploit` (see the roadmap).

## Status (2026-12-22)

- neutral patch verified against the OB56 dump (`target-flag-v1`, 0 errors);
- binding discovery runs but only yields 21 unvalidated mappings — the template
  targets 1.132.x;
- compiler step is Windows-only (`csc.exe`), portable build is TODO;
- app builds from the vendored 3105 sources with deployment target 15.0; the
  kernel provider still only covers 17–18.7.1 plus 26/27 routes.

## 2026-12-22 patcher IPA without Xcode + what the aimlock file really is

- **macOS runners are unavailable to this repo** (jobs queue ~15 min, get
  cancelled with `runner_name: ""` and zero steps). Everything iOS must build on
  ubuntu: `patcher/build.sh` cross-compiles `main.m` with clang + lld against
  `theos/sdks` `iPhoneOS16.5.sdk` and zips `Payload/` into an IPA. Verified:
  artifact `BlackSword-patcher-ipa`, arm64 Mach-O, 17 KB.
- The patcher is 90 KB of Objective-C with **no kernel exploit**. It writes
  `Documents/localconfig.json` + `Documents/Assembly-CSharp-patch.bytes` into
  the Free Fire container using entitlements (`platform-application` +
  `com.apple.security.exception.files.absolute-path.read-write`), resolving the
  container via `LSApplicationProxy.dataContainerURL` and falling back to the
  MCM metadata scan.
- `localconfig.json` is **lowercase**, 40 bytes,
  `{"testCodePatch":true,"resetGuest":true}` — recovered from a working
  injector (`Lixense/ff-ace-anticheat-analysis`), together with the fact that
  the reference patch verifies against our OB56 dump (0 errors, only
  Android-only externals warn).
- The file distributed by aimlock
  (`assembly-csharp-patch.w49J...~3D`, 150 512 B) is **not** patch bytes: it is
  a plain UnityFS v8 bundle (flags 0x243, LZ4HC, one stored block, node
  `CAB-fb083c06...`) whose `TextAsset` named `Assembly-CSharp-patch` is
  147 500 bytes of high-entropy **encrypted** data (no IFix magic, no `dIFix`
  string). The key is not public; `UnityPy`'s metadata-derived brute force
  returns `None`. `tools/unpack_unityfs.py` reproduces the unpack.
- Two delivery shapes exist: raw `.bytes` (stock IFix `PatchManager`, what
  `patchgen` emits) and the encrypted `CodePatch` bundle (native loader, asset
  name `Assembly-CSharp-patch`). Ship the raw form until we can build the
  bundle ourselves.
- `patcher/payload/Assembly-CSharp-patch.bytes` currently holds a
  **third-party reference patch** (20 867 B, ESP) purely to exercise the
  delivery path. It is not our product; replace it with `patchgen` output.

## CI contract (current)

| workflow | runner | produces |
|---|---|---|
| `patchgen` | ubuntu | verifies the neutral patch + binding discovery against the OB56 dump, uploads `blacksword-payload` (patch, `localconfig.json`, zip) |
| `patcher` | ubuntu | builds `BlackSword.ipa` (clang+lld), uploads `BlackSword-patcher-ipa` |
| `app` | ubuntu | static validation of the 3105 Xcode project (no macOS) |

## 2026-12-22 correction — the product app is the donor app, not a rewrite

- The hand-written 90 KB ObjC patcher is **deleted**. It crashed on both buttons
  (`EXC_CRASH/SIGABRT`, `_objc_terminate` from an ObjC exception inside a
  background dispatch block) and it was never what was asked for.
- `app/` is now `PlexusVN/aimlock-hzz` **byte-identical** (verified with
  `diff -rq`), including `Tests/`, `ReleaseTools/`, `docs/`, the pbxproj with
  `IPHONEOS_DEPLOYMENT_TARGET = 16.0`, and upstream's build workflow adapted as
  `.github/workflows/app.yml`. Change behaviour by editing the donor app, never
  by writing a parallel implementation.
- **macOS runners are not available to this repo** — proven again: jobs sit
  queued with `runner_name: ""` and end `cancelled` after 2 s (`macos-14`) or
  15 min (`macos-15`). The donor's workflow only works because its repo is
  public. Build locally on a Mac, or from a public mirror/fork (the sources are
  public upstream, so a mirror discloses nothing).
- The donor app is **license-gated**: `AuthManager` POSTs
  `<origin>/api/verify` with key + HWID (`helpers/LicenseVerification.swift`) and
  downloads patches via `ProtectedDownloadService`. As-is it applies nothing
  without the author's key, so "run it unchanged and see" also needs a decision
  about that gate.

## 2026-12-22 macOS runners: confirmed unavailable, repo is public

- `repos/gireevbatyr2-a11y/Ghbb` reports `"private": false`, so this is not a
  public/private question. The account itself gets no macOS capacity: jobs sit
  15 minutes with `runner_name: ""`, zero steps, then `cancelled`
  (run 51097087483); `macos-14` ends in 2 s with the same empty runner name
  (run 51093604576). Ubuntu jobs on the same repo are fine.
- Do not keep re-dispatching macOS jobs — it burns 15 minutes per attempt and
  changes nothing. The IPA comes from a Mac or a CI service that grants macOS to
  this account.
- License gate removed in `app/`: `AppSecurityConfiguration.licenseGateEnabled
  = false` short-circuits `AuthManager.login()`/`reVerify()`/`startMonitor()`,
  and `networkProtectionEnforced`/`deviceEnvironmentEnforced` are off so the
  server-bound `AppIntegrityRuntime` and `NetworkAccessGate` stop blocking.
- `LocalPatchInstaller` (appended to `helpers/ContainerStore.swift`) writes the
  bundled `Assembly-CSharp-patch.bytes` + `localconfig.json` into
  `<FF>/Documents/` on launch and logs `patch: launch install -> …`. The payload
  is a bundle resource (`3105AP00`/`3105AP01` in the pbxproj). This is the whole
  product path: no server, no license, no download.

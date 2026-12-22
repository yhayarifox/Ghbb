# Building this app

`app/` is `PlexusVN/aimlock-hzz` **verbatim** (sources, xcodeproj, Tests,
ReleaseTools, `docs/`). Nothing was rewritten; upstream's own
`.github/workflows/build.yml` was copied to `../.github/workflows/app.yml` and
only the working directory was adjusted to `app/`.

## On a Mac

```
cd app
xcodebuild build -project ThreeOneOSFive.xcodeproj -target 3105 \
  -configuration Release CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" CONFIGURATION_BUILD_DIR="$(pwd)/build"
mkdir -p build/Payload && cp -R build/3105.app build/Payload/ && (cd build && zip -r Aimlock-Hzz.ipa Payload)
```

Install the IPA with TrollStore / ESign. Upstream also re-signs with the App
Group entitlements (`ThreeOneOSFive/ThreeOneOSFive.entitlements`) so an external
signer can keep `group.com.novax.app`.

## In CI

`app.yml` is upstream's workflow and it needs a **macOS runner**. This account
never gets one, and the repository is public already
(`repos/gireevbatyr2-a11y/Ghbb` -> `"private": false`):

```
run 51097087483  job "build"  started 15:33:05  completed 15:48:06  steps 0
                 runner_name ""  conclusion cancelled     (exactly 15 min)
run 51093604576  macos-14      completed in 2 s           runner_name ""
```

A 15-minute queue that ends in `cancelled` with zero steps and no runner name is
the "no macOS capacity/entitlement for this account" path, not a workflow bug.
Ubuntu jobs on the same repo run normally (`patchgen`, the old `patcher` job).

So the IPA has to come from a Mac, or from a CI service that grants macOS
runners to this account (Codemagic, Bitrise, Cirrus). Nothing in the repository
can change that.

## What the app does on its own

- Bundle id `com.apple.mobile.MobileHouseArrest`, display name `Aimlock Hzz`,
  2.4 (62), iOS 16.0+.
- Resolves the game container through `MobileInstallation` /
  `LSApplicationWorkspace` and writes the patch into
  `<FF>/Documents/Assembly-CSharp-patch.bytes` + `localconfig.json`.
- **License gate**: `AuthManager` POSTs `origin + "/api/verify"` with the key and
  the device HWID (`helpers/LicenseVerification.swift`), then downloads the
  patch through `ProtectedDownloadService`. As-is it needs a key from the
  author; without one the app authenticates nothing and applies nothing.

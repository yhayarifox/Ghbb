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

`app.yml` is upstream's workflow. It needs a **macOS runner**, and this private
repository does not get one: every attempt stays queued with `runner_name: ""`
and is cancelled (2 s to 15 min). Public repositories get macOS minutes for
free, and the app sources are public upstream, so a public mirror or fork of
`PlexusVN/aimlock-hzz` builds it without exposing anything new.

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

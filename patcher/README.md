# BlackSword patcher

A ~90 KB Objective-C app whose only job is to put the IFix payload where Free
Fire reads it:

```
<FF container>/Documents/localconfig.json              {"testCodePatch":true,"resetGuest":true}
<FF container>/Documents/Assembly-CSharp-patch.bytes   the patch
```

It does not touch the game bundle, does not re-sign anything and uses no kernel
exploit: the container is reached through the entitlements in
`entitlements.plist` (`platform-application` plus an absolute-path read-write
exception), the same route the 3105 family takes. Container lookup tries
`LSApplicationProxy.dataContainerURL` first and falls back to scanning
`/private/var/mobile/Containers/Data/Application/*` for the MCM metadata plist.

## Build

CI builds it on ubuntu with clang + lld, no Xcode:

```
sudo apt-get install -y clang lld
./patcher/build.sh                       # -> patcher/build/BlackSword.ipa
PAYLOAD=path/to/patch.bytes ./patcher/build.sh
```

`ldid` is optional (not packaged for Ubuntu); TrollStore fake-signs the IPA on
install, so CI ships it unsigned. `build.sh` downloads `theos/sdks` `iPhoneOS16.5.sdk` on first run, cross-compiles
`main.m` for `arm64-apple-ios15.0`, embeds the payload, signs with `ldid -S`
when available and zips `Payload/` into an IPA.

## Install

TrollStore. Minimum iOS 15.0. The bundle id is `com.apple.mobile.MobileHouseArrest`
(the container-access identity), so it cannot coexist with another app that uses
the same id.

## Test

1. Install the IPA, open it, tap **Install patch**.
2. Launch Free Fire with a guest account (`resetGuest` clears the previous one).
3. The patch runs inside the game's own IFix VM — no dylib, no menu app.
4. **Remove patch** deletes both files.

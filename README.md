# BlackSword — Free Fire IPA

**One file, no key, no server.** A signed Free Fire **1.135.1** IPA with the
BlackSword payload already inside: menu, ESP, aimbot, silent aim, plus the
anti-detection layer that keeps the patched bundle looking untouched.

```
builder/            clean IPA  ->  product IPA  (snapshot, inject, sign, verify)
dylib/monite/       the payload — one dylib, one feature set, FFTH 1.135.1 (OB56)
dylib/monite/Bypass anti-detection: pristine-snapshot redirect + anti-debug
injector/           legacy TrollFools injector (manual dispatch only)
legacy-app/         kernel-r/w external app, research only
docs/               PRODUCT.md (architecture), BUGJOURNAL.md, INJECTION.md
```

## Install

1. Download `FreeFire-BlackSword-<version>.ipa` from Releases.
2. Install with **TrollStore** (or ESign) on iOS 15.0 – 18.7.1 / 26.0 – 26.0.1.
3. Launch the game. The first launch extracts the clean snapshot in the
   background (~10–30 s, once); the menu opens with the game.
4. If Free Fire is already installed, remove it first — the bundle id is the
   same (`com.dts.freefireth`) and iOS will not install over an App Store copy.

## What is inside

| layer | what it does |
|---|---|
| payload | Monite menu (liquid-glass UI, sidebar tabs, accent colours, EN/RU/ID/PT), ESP, aimbot, silent aim, FOV, filters |
| snapshot | the untouched `FreeFire.app` zipped into the bundle; at runtime every game file read is answered from that copy |
| hooks | `open/stat/fopen/opendir/access/readlink/getxattr` + `NSFileManager/NSData/NSString/NSBundle` |
| anti-debug | `PT_DENY_ATTACH` neutralised, `P_TRACED` stripped, `DYLD_*` hidden, `MNT_ROOTFS` forced, `fork` refused, `utun*` renamed, own images/classes hidden, `SecCode*` pass-through, DataDome no-op |

Details: [`docs/PRODUCT.md`](docs/PRODUCT.md).

## Build it yourself

```bash
# payload (needs Theos + iOS SDK)
cd dylib/monite && make clean package FINALPACKAGE=1 FOR_RELEASE=1

# product IPA (needs python3 + ldid)
cd ../.. && python3 builder/make_ipa.py \
    --ipa Free.Fire_1.135.1.ipa \
    --dylib dylib/monite/packages/Monite.dylib \
    --out FreeFire-BlackSword-1.135.1.ipa \
    --ldid "$(command -v ldid)"

python3 builder/verify_ipa.py FreeFire-BlackSword-1.135.1.ipa
```

CI does the same on every push (`.github/workflows/build-ff-ipa.yml`) and
uploads the IPA as an artifact.

## Signing

The builder injects `LC_LOAD_DYLIB @rpath/libFFRuntime.dylib` into the clean
`FreeFire` launcher, copies the payload to `Frameworks/libFFRuntime.dylib`,
stages a pristine copy of the bundle at `FreeFire.app/.cache/FreeFire.app`,
strips stale `_CodeSignature` directories outside the clean copy, and re-signs
every touched Mach-O with `ldid` using the launcher's original `ldid -e`
entitlements only. No debug/overlay entitlements and no fake `_MASReceipt` /
`SC_Info` files are added; the clean copy is left byte-identical. The verifier
checks CodeDirectory page hashes, so a mismatched page fails the build instead
of shipping the `cs_invalid_page` SIGBUS from BUG-008.

## Rebuild / ship a new build

```bash
tools/release.sh 1.0.4 /path/to/clean-ff-1.135.1.ipa /path/to/ldid
PUBLISH=1 tools/release.sh 1.0.4 /path/to/clean-ff-1.135.1.ipa /path/to/ldid
```

CI is the normal path: push and `.github/workflows/build-ff-ipa.yml` builds the
payload and the IPA on ubuntu and uploads `freefire-blacksword-ipa`.

## Legacy

`injector/` (TrollFools fork) and `legacy-app/` (kernel-r/w external) are kept
for research and are no longer part of the product.

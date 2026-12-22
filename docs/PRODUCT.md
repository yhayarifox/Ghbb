# BlackSword for Free Fire — product architecture

The deliverable is **one signed IPA**: stock Free Fire 1.135.1 with the payload
already inside. The user installs it (TrollStore / ESign), opens the game, and
the menu appears. No injector app, no key, no server.

```
builder/            turns a clean IPA into the product IPA
dylib/monite/       the payload (menu, ESP, aim) — one dylib, one feature set
dylib/monite/Bypass the anti-detection layer that makes the patched IPA look clean
```

## 1. Build pipeline (`builder/`)

`make_ipa.py` performs six steps on a pristine App Store IPA:

1. **extract** — pure-Python, symlink aware (frameworks ship symlinks).
2. **snapshot** — zip the untouched `FreeFire.app` into
   `FreeFire.app/blacksword.zip` (~516 MB). This snapshot is the file-system
   truth the game will be shown at runtime.
3. **payload** — copy `Monite.dylib` into `FreeFire.app/Frameworks/`.
4. **inject** — `machotool.inject_dylib` strips the stale `LC_CODE_SIGNATURE`
   and writes `LC_LOAD_DYLIB @rpath/Monite.dylib` into the launcher's header
   padding (the launcher already carries `LC_RPATH @executable_path/Frameworks`).
5. **sign** — every Mach-O in the bundle is re-signed with `ldid`; the launcher
   keeps the game's original entitlements plus the debug/dynamic-codesigning
   overlay needed for text patches.
6. **verify** — `verify_ipa.py` checks structure, bundle id, load command,
   signature page hashes and that the snapshot contains no payload files.

`machotool.check_signature` walks the CodeDirectory and compares SHA-256 page
hashes with the file, so a broken re-sign fails the build instead of the device.

## 2. Payload (`dylib/monite/`)

Theos tweak, arm64, iOS 15.0+, `install_name @rpath/Monite.dylib`.

- `teste.mm` — constructor, offline bootstrap (`g_plan = "pro"`, no key),
  `CADisplayLink` aim loop, menu setup.
- `Menu/` — UIKit "liquid glass" menu: sidebar tabs, sliders, combos, accent
  colours, localization.
- `Cheat/` — OB56 (1.135.1) offsets, ESP, aimbot, silent aim, il2cpp helpers.
- `Bypass/` — see below.

## 3. Anti-detection (`dylib/monite/Bypass/`)

The patched IPA differs from the App Store build in three files (launcher,
`Info.plist` untouched, added `Frameworks/Monite.dylib` + `blacksword.zip`).
Any self-integrity check that reads those files must be answered with the
pristine snapshot.

| file | role |
|---|---|
| `BSZip.c` | streaming zlib unzip (stored + deflate, symlinks, dirs) |
| `BSPaths.mm` | extracts `blacksword.zip` once into `Library/Application Support/BlackSword/clean`, keeps a size marker, exposes `bs_redirect_path` / `bs_is_hidden` |
| `BSRebind.c` | fishhook-style rebinding of lazy/non-lazy symbol pointers in every loaded image, with indirect-table bounds clamping |
| `BSHooks.mm` | `open/openat/fopen/stat/lstat/access/readlink/getxattr/opendir` + `NSFileManager`, `NSData`, `NSString`, `NSBundle` — bundle reads go to the snapshot, jailbreak/cheat paths return `ENOENT` |
| `BSAntiDebug.mm` | `ptrace(PT_DENY_ATTACH)` neutralised, `P_TRACED` stripped from `sysctl`, `DYLD_*` hidden, `MNT_ROOTFS` forced, `fork` refused, `utun*` renamed, own images/classes hidden from dyld and the ObjC runtime, `SecCode*CheckValidity` pass-through, DataDome selectors no-op'd |
| `BSBypass.mm` | `constructor(101)` installer so the first file probe already sees the snapshot |

Redirect rules: only paths under the live bundle are rewritten; the payload's
own artifacts (`blacksword.zip`, `Monite.dylib`) and the snapshot itself are
never redirected, so extraction cannot recurse.

## 4. Known limits

- The snapshot doubles the on-device footprint (~950 MB app + ~950 MB clean
  copy). First launch extracts it in the background (~10 s on A14).
- iOS 15/16 devices with a jailbreak still need the snapshot to hide `/var/jb`.
- A jailbroken device that already has `CydiaSubstrate` in the game process is
  out of scope: this product targets a clean device plus a signed IPA.

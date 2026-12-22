# Changelog — BlackSword for Free Fire

## product-1.0.3 — 2026-12-22

- Snapshot extraction streams each deflate entry straight to disk: peak
  allocation per file drops from the entry size (UnityFramework is 207 MB) to
  a 64 KB buffer, so first launch cannot jetsam on 3 GB devices. Verified
  byte-exact against 400 random entries of the shipped snapshot.
- Extraction starts immediately (no 2 s delay) inside an autorelease pool, so
  the window in which the game could read the live bundle is as short as
  possible.

## product-1.0.2 — 2026-12-22

- Settings row **Protection** (`ready` / `extracting` / `unavailable`).
- `verify_ipa.py --deep` (CI): extracts the snapshot with the system unzip and
  checks the launcher's minimum iOS; 17 checks total.
- Requires iOS 15.0+ (see `payload min iOS`): on 13/14 the loader would refuse
  the payload, so 15.0 is the floor of the product.

## product-1.0.1 — 2026-12-22

Payload
- dyld image hiding now uses one compacted index space across
  `_dyld_image_count` / `_dyld_get_image_name` / `_dyld_get_image_header` /
  `_dyld_get_image_vmaddr_slide`; a header/name cross-check no longer exposes
  the payload.
- `objc_getClassList` drops every class living inside the payload's segments
  (was: name prefix only).
- `-[NSProcessInfo environment]` filtered of `DYLD_*` / safe-mode keys.
- jailbreak/emulator path list widened (fstab, apt/dpkg, TrollStore, frida,
  corellium, sileo, sshd config, …).
- payload builds without the rootless scheme: no `/var/jb` rpaths in the dylib.

Injector/builder
- `make_ipa.py` keeps the existing `LC_CODE_SIGNATURE` while inserting the load
  command and lets ldid replace it (ldid rejects a truncated `__LINKEDIT`).
- `is_macho` ignores files shorter than 4 bytes.
- the IPA job runs on ubuntu with the Procursus `ldid` binary; the clean IPA is
  cached between runs.

## product-1.0.0 — 2026-12-22

- first shipping IPA: snapshot bypass, hidden artifacts, anti-debug, signed
  launcher + UnityFramework + DataDomeSDK + payload, `verify_ipa.py` 14/14.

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

## product-1.0.4 (2026-12-22)

- Payload is the OB56 hook core (`dylib/blacksword`), 1.8 MB arm64, MinOS 15.0.
  Monite is no longer shipped.
- No pristine-bundle snapshot: product IPA is 518 MB (543,002,007 B),
  SHA-256 `8e5d8285fa6715f08c51bdfb8a934e5da7d65b328d13cf7d43cf2a6537428078`.
- Hooks are in-memory (`DobbyHook` on the UnityFramework image); the three `ret`
  patches use `bs_patch_ret` (`vm_protect` + write). The donor's on-disk hook
  blocks are gone (BUG-018).
- Menu window resolution is scene-safe and the icon lives in the system canvas
  overlay, so it floats above the game.
- `product-1.0.3` deleted; `clean-1.135.1` (decrypted 1.135.1) is the CI base.

## product-1.1.0 (2026-12-22)

- Payload rebuilt from the vesper-x / Fluorite lineage (`dylib/vesper`):
  `new_bypass.m`, `fishhook.c`, ImGui Metal menu, `hook/` (inline hook +
  mach exception server). 4.1 MB arm64, MinOS 15.0.
- IPA state matches that lineage, with the clean container enabled:
  `FreeFire.app/vesper/FreeFire.app` (pristine, `_CodeSignature` intact) is the
  read source for bundle paths; the payload itself lives in `Frameworks/`.
- No zip snapshot. IPA 1,090,321,078 B, SHA-256
  `b2d1f1262f1a256a3919225d31004e764275c3622c345c64c3a41e546cde18cb`.
- `product-1.0.4` deleted. CI: 12/12 checks.
- TrollFools must not be used on this IPA (double injection, BUG-021).

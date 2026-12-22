# BlackSword for Free Fire — product architecture

The deliverable is **one signed IPA**: stock Free Fire 1.135.1 with the payload
already inside. The user installs it (TrollStore / ESign), opens the game, and
the menu appears. No injector app, no key, no server.

```
builder/            turns a clean IPA into the product IPA
dylib/blacksword/   the payload (menu, ESP, aim, hooks) — one dylib, one feature set
dylib/blacksword/Bypass  the anti-detection layer
```

## 1. Build pipeline (`builder/`)

`make_ipa.py` performs five steps on a pristine decrypted IPA:

1. **extract** — pure-Python, symlink aware (frameworks ship symlinks).
2. **payload** — copy `BlackSword.dylib` into `FreeFire.app/Frameworks/`.
3. **inject** — `machotool.inject_dylib` strips the stale `LC_CODE_SIGNATURE`
   and writes `LC_LOAD_DYLIB @rpath/BlackSword.dylib` into the launcher's header
   padding (the launcher already carries `LC_RPATH @executable_path/Frameworks`).
4. **sign** — every Mach-O in the bundle is re-signed with `ldid`; the launcher
   keeps the game's original entitlements plus the debug/dynamic-codesigning
   overlay needed for text patches.
5. **verify** — `verify_ipa.py` checks structure, bundle id, load command and
   signature page hashes.

`--no-snapshot` (what the product uses) skips the pristine-bundle zip.
`machotool.check_signature` walks the CodeDirectory and compares SHA-256 page
hashes with the file, so a broken re-sign fails the build instead of the device.

## 2. Payload (`dylib/blacksword/`)

Theos tweak, arm64, iOS 15.0+, `install_name @rpath/BlackSword.dylib`.
Derived from the OB56 donor core (see `docs/RESOURCES.md`), rebranded, with our
anti-detection layer on top.

- `LoadView/` — menu host: a floating draggable icon is added to the system
  canvas overlay (secure-`UITextField` layer), so the menu floats above the
  game without SpringBoard hosting; falls back to the foreground scene window.
- `ImGuiDrawView.mm` — the menu and the feature set; installs the hooks in
  `viewDidLoad`.
- `Helper/Hooks.h` — feature hooks and offsets (`getRealOffset(UnityFramework
  base + offset)`).
- `Bypass/` — see below.

## 3. Hooks and patches

Two mechanisms, both **memory only**:

- `Hook(x, y, z)` → `DobbyHook(ufw_base() + x, y, &z)`, where `ufw_base()` is
  the image header of the loaded `UnityFramework`.
- `bs_patch_ret(offset, enable)` (`Bypass/BSPatch.mm`) → `vm_protect` + write
  `0xD65F03C0` (`ret`); the original instruction is cached per offset for the
  disable path.

The donor's `StaticInlineHookFunction` / `ActiveCodePatch` /
`StaticInlineHookPatch` are **not** used: they resolve through hook blocks that
must be written into the UnityFramework Mach-O on disk before launch, which an
installed IPA never has (BUG-018).

## 4. Anti-detection (`dylib/blacksword/Bypass/`)

| file | role |
|---|---|
| `BSAntiDebug.mm` | `ptrace(PT_DENY_ATTACH)` neutralised, `P_TRACED` stripped from `sysctl`, `DYLD_*` hidden, `MNT_ROOTFS` forced, `fork` refused, `utun*` renamed, own images/classes hidden from dyld and the ObjC runtime, `SecCode*CheckValidity` pass-through, DataDome selectors no-op'd |
| `BSHooks.mm` | `open/openat/fopen/stat/lstat/access/readlink/getxattr/opendir` + `NSFileManager`, `NSData`, `NSString`, `NSBundle`; jailbreak/cheat paths return `ENOENT` |
| `BSRebind.c` | fishhook-style rebinding of lazy/non-lazy symbol pointers in every loaded image |
| `BSBypass.mm` | `constructor(101)` installer so the first file probe is already covered |
| `BSPatch.mm` | in-memory `ret` patch helper |

## 5. Known limits

- The menu lives in the game process, so it is visible while Free Fire is
  foreground — which is always the case in play.
- Hook offsets are bound to this UnityFramework build (1.135.1 / OB56); 36 of
  37 were verified as exact function starts. A game update needs a re-verify.
- A jailbroken device that already has `CydiaSubstrate` in the game process is
  out of scope: this product targets a clean device plus a signed IPA.

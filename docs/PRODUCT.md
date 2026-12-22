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

## 2. Payload (`dylib/vesper/`)

Theos tweak, arm64, iOS 15.0+, `install_name @rpath/BlackSword.dylib`.
Copied from the vesper-x / Fluorite lineage (`bilalslaoui2098-hub/dylib-vesper-x-`,
see `docs/BUGJOURNAL.md` NOTE), rebranded to BlackSword.

- `Esp/LoadView.mm` — menu host: a floating draggable icon lives in the system
  canvas overlay (secure-`UITextField` layer); 5 s after
  `UIApplicationDidFinishLaunching`, inside `@try/@catch`.
- `ImGuiDrawView.mm` — the menu and the feature set; `hook()` calls in
  `viewDidLoad`.
- `Helper/Hooks.h` — feature offsets (`getRealOffset(...)`).
- `new_bypass.m` — the anti-detection layer (see below).
- `hook/` — inline hook engine (`ldr x16/br x16` thunk) + mach exception server.

The previous payload (`dylib/blacksword`, CHAMALY core) stays in the tree for
reference but is no longer what CI builds.

## 3. Hooks and patches

`hook(address[], function[], count)` (`hook/hook.c`) writes a 16-byte arm64
thunk (`ldr x16,#8; br x16; .quad fn`) after `vm_protect`, keeps the original
16 bytes for `unhook()`, and never hooks the same address twice. All of it is
memory only; nothing is written to the bundle.

The CHAMALY-era helpers (`StaticInlineHookFunction`, `ActiveCodePatch`,
`StaticInlineHookPatch`) required hook blocks written into the UnityFramework
Mach-O on disk and are gone (BUG-018).

## 4. Anti-detection (`dylib/vesper/new_bypass.m`, `hook/hook.c`)

### Clean container

The IPA ships a pristine copy of the bundle at
`FreeFire.app/vesper/FreeFire.app` (`builder/make_ipa.py --clean-copy`, signed
tree skipped so `_CodeSignature` stays original). At install time the payload
sets `g_bundle_path`/`g_clean_prefix` and redirects:

- `fopen`, `stat` — any path under the live bundle;
- `NSFileManager -fileExistsAtPath:`, `NSData +dataWithContentsOfFile:` — the
  `UnityFramework` paths.

Paths containing `vesper/` are never redirected, so the copy is not recursive.

### Layer table (`dylib/blacksword/Bypass/` — legacy payload)

| file | role |
|---|---|
| `BSAntiDebug.mm` | `ptrace(PT_DENY_ATTACH)` neutralised, `P_TRACED` stripped from `sysctl`, `DYLD_*` hidden, `MNT_ROOTFS` forced, `fork` refused, `utun*` renamed, own images/classes hidden from dyld and the ObjC runtime, `SecCode*CheckValidity` pass-through, DataDome selectors no-op'd |
| `BSHooks.mm` | `open/openat/fopen/stat/lstat/access/readlink/getxattr/opendir` + `NSFileManager`, `NSData`, `NSString`, `NSBundle`; jailbreak/cheat paths return `ENOENT` |
| `BSRebind.c` | fishhook-style rebinding of lazy/non-lazy symbol pointers in every loaded image |
| `BSBypass.mm` | `constructor(101)` installer so the first file probe is already covered |
| `BSPatch.mm` | in-memory `ret` patch helper |

## 5. Known limits

- The IPA is ~1.02 GiB: the stock bundle plus the pristine clean container.
  The device needs ~2.1 GiB free to install it.
- The menu lives in the game process, so it is visible while Free Fire is
  foreground — which is always the case in play.
- Do not run TrollFools on this IPA (BUG-021: it injects the payload twice).
- Hook offsets are bound to this UnityFramework build (1.135.1 / OB56); 36 of
  37 were verified as exact function starts. A game update needs a re-verify.
- A jailbroken device that already has `CydiaSubstrate` in the game process is
  out of scope: this product targets a clean device plus a signed IPA.

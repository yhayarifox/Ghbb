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


---

## Addendum 2026-12-25 — hardening pass (supersedes parts of sections 2–4)

Historical entries above stay as written. Current state of the shipping
1.135.1 build after BUG-025:

- **Payload name**: `Frameworks/libFFRuntime.dylib`, `LC_ID_DYLIB
  @rpath/libFFRuntime.dylib`; the launcher links `@rpath/libFFRuntime.dylib`.
  The CI artifact name `BlackSword.dylib` is internal only.
- **Clean container**: `FreeFire.app/.cache/FreeFire.app`, copied before the
  payload is added and before `_CodeSignature` is stripped; skipped by
  stripping and signing so launcher, UnityFramework and CodeResources stay
  byte-identical to the clean 1.135.1 input (SHA-256 verified in CI).
- **No fake store metadata**: `_MASReceipt` and `SC_Info` are not created.
  **No entitlement overlay**: the launcher is signed with its original
  `ldid -e` entitlements only (no `get-task-allow`, `dynamic-codesigning`,
  `platform-application`, `task_for_pid-allow`, `com.apple.private.cs.debugger`).
- **Runtime string hygiene**: path/name strings in `new_bypass.m` are XOR-
  encoded (key 0xA7) and decoded once at init; all payload debug logging is
  removed; exported symbols are hidden and renamed `bsr_runtime_init` / `bs_*`.
- **Clean reads**: filesystem wrappers redirect read-only access under the
  live bundle to the clean copy (no fallback), block jailbreak/artifact paths
  fail-closed, hide the payload from dyld, ObjC runtime enumerations, env and
  network interfaces, spoof the two clean binary digests, and return success
  from `SecCodeCheckValidity`.
- **Protocol gates** (`hook/ff_gates.c`): FFANTI (29) sends from
  `SendMessageToLobby`, `SendMessageToChatChannel` and
  `ServiceConnectionHandler.Send` return `true`; `MatchGameClient.Send`
  returns `true` for message IDs 431 and 453; `OnMsgFFAnti`, `FILJLLNLBLD`
  and `HFNKPKPCCHL` are neutralised. Each site is prologue-verified against
  the clean UnityFramework before hooking; if `vm_protect` fails the gates
  skip and the rest of the payload still runs.
- **Verifier**: `verify_ipa.py --deep --clean-copy --payload-name
  libFFRuntime.dylib` now checks clean-copy hashes/pristineness, no legacy
  names, no fake store metadata, original vs debug entitlements, signatures
  for launcher/payload/UnityFramework, and payload min iOS.

Status: FIXED-UNVERIFIED on device. App Attest and server-side attestation
remain out of scope for on-device masking; the stealth improvement is not
device-measured.

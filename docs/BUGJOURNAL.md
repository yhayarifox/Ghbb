# Bug journal — BlackSword Injector

Append-only. Every failure (panic, crash, silent logic failure, broken build,
regression) gets an entry the same session it is diagnosed.

Format: manifest → evidence → root cause → fix → status → lesson.
Status: `OPEN` (not understood / not fixed), `FIXED-UNVERIFIED` (fix merged,
needs a device run), `FIXED` (verified on device).

---

## BUG-001 — no device run yet (2026-12-21)

Manifest: this repository is a scaffold; the injection path has never executed
on a device.

Evidence: none.

Root cause: n/a.

Fix: n/a.

Status: OPEN — first device run is the 16.6 / iPhone 12 probe described in
`docs/PLAN.md` §5 phase 2.

Lesson: the first build must be a probe, not a feature drop. The engine logs
`dlopen`'s handle and `dlerror`'s text so the code-signing gate can be read
from one run instead of guessed.

## BUG-002 — build: `libproc.h` not found (2026-12-21)

Manifest: CI run 50895656893 failed at compile with
`app/Cofi/Injector/DSInjector.m:9:9: error: 'libproc.h' file not found`.

Evidence: build-injector.log line 5436.

Root cause: `proc_pidpath()` is declared in `<libproc.h>`, which exists in the
macOS SDK but is not shipped in the iOS SDK, even though the symbol is present
in libproc on device.

Fix: drop the import and declare the single symbol
(`extern int proc_pidpath(int, void *, uint32_t)`) with a local
`PROC_PIDPATHINFO_MAXSIZE`.

Status: FIXED (build green, run 50903394008).

Lesson: the iOS SDK is not the macOS SDK — headers that exist for simulator
hosts often do not exist for the device target. Declare the symbol instead of
importing the framework header.

## BUG-003 — build: too few arguments to `do_remote_call_stable_addr` (2026-12-21)

Manifest: would have failed compilation once BUG-002 was fixed; caught by
reading the header before the next run.

Evidence: `RemoteCall.h:62` takes `(timeout, pcAddr, name, x0…x7)` — eleven
parameters; the entry-point call passed ten.

Root cause: register arguments are positional; a missing tail argument silently
shifts nothing but does not compile.

Fix: pass all eight x registers (`handle` + seven zeros).

Status: FIXED (build green).

Lesson: remote-call sites are wide (8 registers); count them against the header
every time, and prefer a small wrapper over repeated 10-argument calls.

## BUG-004 — build: DSLOG macro with C string literals (2026-12-21)

Manifest: CI run 50897173629 failed with
`DSInjector.m:85:15: error: string literal must be prefixed by '@'`.

Evidence: build-injector.log lines 6925-7058 (36 sites).

Root cause: the log macro forwards its first argument to
`[NSString stringWithFormat:]`, which needs an NSString, while call sites used
C literals.

Fix: all `DSLOG("…")` call sites became `DSLOG(@"…")`.

Status: FIXED (build green).

Lesson: a printf-style macro that ends in `stringWithFormat:` must take ObjC
literals; keep the conversion inside the macro only if every call site is a
literal.

## BUG-005 — device panic after running the BlackSword-based injector (2026-12-22 01:22)

Manifest: `panic-full-2026-12-22-012237.000.ips` (bug_type 210, iPhone13,2 /
iOS 16.6 / 20G75) followed 5 s later by `ResetCounter-2026-12-22-012242.ips`
(bug_type 115, reset count 1). The device rebooted.

Evidence:
```
panic(cpu 4 caller 0xfffffff0180f7fec): zone bound checks:
  address 0xffffffdfe74248d8 is a per-cpu allocation @zalloc.c:1268
```
The .ips carries no kernel backtrace (only the stackshot), so the faulting
syscall path is not recoverable from it. `processByPid` at panic time lists
SpringBoard (32), backboardd (64), FreeFire (534) and BlackSword (618) — the
game and our app were both alive.

Two candidate root causes, in order of likelihood:

1. **Corrupted socket zone freed without parking.** The DarkSword primitive
   corrupts the control socket's `icmp6_filter` pointer; when the owning
   process frees that interior pointer the socket zone is corrupted and the
   next zone operation panics (the same class as the legacy project's
   "Invalid/destroyed mutex @lock_mtx.c:161"). The legacy app only parked the
   filters when the user tapped Settings → Safe Shutdown; our injector app
   never parked them, so closing the app was enough to trigger it.
2. **Unverified `proc_ro.p_csflags` write.** `relaxTargetCodeSigning:` writes
   `proc + off_proc_p_proc_ro` (0x18 on 16.x) + 0x1C. That offset pair was
   derived from xnu's `proc_ro.h`, not from a device-verified table, and no
   device log ever showed the printed `p_csflags=0x…` value. A wrong hop would
   write four bytes into an unrelated heap object — a per-cpu zone element
   would then fail the bounds check at free time.

Status: OPEN. The shipping path no longer performs kernel writes (the
TrollFools injector replaced the kernel-rw app), so the defect cannot recur
there. Reopening requires the chain log (`[INJECT]` lines) from the app run
that panicked.

Lesson: a kernel write is only as safe as the offset's provenance. Offsets
copied from a header must be device-verified before they ship, and a
data-only exploit still needs the socket park path on every exit route.

## BUG-006 — "Not completed / could not confirm the injected dylib link" (2026-12-22)

Manifest: the 1.0.0 injector copied `Monite.dylib` into the game and the game
loaded it, yet Enable ended with `Not completed — Could not confirm the injected
dylib link.`

Root cause: `hasLiveLink` walked load commands from the launcher
(`FreeFire.app/FreeFire`). Unity apps load `UnityFramework` through `dlopen`, so
the launcher's LC list does not reach the framework that actually got the
`@rpath/Monite.dylib` command, and the walk ended with `false`.

Fix (1.1.0): the check enumerates the launcher plus every `*.dylib` /
`UnityFramework` under `Frameworks/` and matches the load-command basename.
Status: FIXED-UNVERIFIED (needs the next device run).

Lesson: "is it injected" must be answered from the image that was patched, not
from the launcher's graph.

## BUG-007 — CydiaSubstrate.framework copied into the game (2026-12-22)

Manifest: the 1.0.0 injector put `CydiaSubstrate.framework` into
`FreeFire.app/Frameworks/` although Monite links no substrate.

Root cause: `injectDylibsAndFrameworks` always ran `prepareSubstrate()` and
always rewrote `libsubstrate.dylib` load commands.

Fix (1.1.0): substrate is prepared and injected only when a payload actually
links `libsubstrate.dylib`/`CydiaSubstrate`. Monite does not, so the game bundle
now receives the payload alone.
Status: FIXED-UNVERIFIED.

## BUG-008 — Free Fire SIGBUS on match entry with the injected dylib (2026-12-21/22)

Manifest: three crash logs, all identical:
`FreeFire-2026-12-21-021754`, `-091004`, `-091337` (iPhone 12 / 16.6 / FF
1.135.1). `EXC_BAD_ACCESS / SIGBUS`, subtype `UNKNOWN_0x32`, `ESR 0x82000007`
(instruction abort, translation fault level 3), `PC == FAR ==
UnityFramework+0x71f8728`, same call chain (`0x71f8728 ← 0x71fcfec ← 0x71fd6b8
← 0x8bf10b0 ← 0xa07aaf0 ← 0xa07aa28 ← 0xa02c9e8 ← 0xa0410c4 ← pthread_start`),
faulting thread is an unnamed Unity worker, process had lived 116 s.

Reading:
- The PC page is inside UnityFramework `__TEXT` (region
  `0x10e5b4000-0x119640000`), so the address is mapped but the page cannot be
  paged in — the kernel rejected it. On iOS that is `cs_invalid_page()`, i.e. a
  page that does not match the CodeDirectory, delivered as SIGBUS. It is the
  same signature the legacy project recorded in BUG-223 for modified text pages.
- The fault address is identical across three launches, so it is not a data
  write corrupting a pointer; it is a fixed code page that cannot be faulted in.
- Monite itself does not patch code: `Cheat/patch.mm` has a `vm()` writer that
  no caller uses, and the dylib has no substrate/ptrace/stealth hooks, so the
  dylib is not writing into `__TEXT`.

Prime suspect: TrollFools modified the target with `insert_dylib` and then
skipped `ldid` (`cmdPseudoSign` returns early when a signature already exists),
leaving the App Store CodeDirectory to describe a file it no longer matches.
`ct_bypass` runs afterwards and does rewrite code slot hashes, which is why this
is a suspect rather than a proven cause.

Changes in 1.1.0:
1. the target is always re-signed (`cmdPseudoSign(force: true)`) before
   `ct_bypass`, with `get-task-allow`, `dynamic-codesigning`,
   `com.apple.private.cs.debugger` and `platform-application` merged into its
   entitlements, so the kernel treats the process as debuggable;
2. the injector verifies sampled SHA-1/SHA-256 CodeDirectory page hashes of the
   launcher and of UnityFramework after injection and refuses to report success
   when the signature does not cover the file.

Status: OPEN. Next data point needed: eject → relaunch → enter a match with the
game unmodified. If that also crashes, the binary/install is broken (TrollStore
decrypted dump) and the injection is innocent; if it is clean, re-inject with
1.1.0 and compare.

---

## BUG-009 — snapshot zip swallowed itself (build hang)

Manifest: first `builder/make_ipa.py` run grew its work dir past 2 GB and never
finished; the log stopped before "snapshot … entries".

Root cause: `snapshot()` walked `Payload/FreeFire.app` while writing
`Payload/FreeFire.app/blacksword.zip` into that same tree, so the archive kept
consuming its own growing output.

Fix: write the snapshot to a staging path outside the bundle and move it in
after the walk completes.

Lesson: any archive of a directory must be staged outside that directory.

Status: FIXED (build completed: 3628 entries, 516 MB).

---

## BUG-010 — `bool symlink` shadowed `symlink(2)`

Manifest: `Bypass/BSZip.c:141: error: called object type 'bool' is not a
function or function pointer`.

Root cause: the local `bool symlink` in `bs_unzip` shadowed the POSIX
`symlink()` declaration; the later `symlink(target, path)` call resolved to the
local bool.

Fix: renamed the flag to `is_symlink`.

Lesson: never name locals after libc functions (`symlink`, `link`, `open`,
`stat`, `time`, `index`, `remove`).

Status: FIXED.

---

## BUG-011 — `IMP` assigned to typed function pointers

Manifest: eight errors in `Bypass/BSHooks.mm` (`incompatible function pointer
types assigning to 'BOOL (*)(id, SEL, NSString *)' … from 'IMP'`).

Root cause: `method_setImplementation` returns `IMP` (`void (*)(void)`), which
does not implicitly convert to a typed hook pointer under ARC.

Fix: explicit cast at each assignment.

Status: FIXED.

---

## BUG-012 — duplicate dylib workflow built the payload twice

Manifest: a push touching `dylib/monite/**` started two workflows, both
compiling the payload; the older `build-dylib.yml` also failed on the same
sources and produced a misleading red run.

Fix: `build-dylib.yml` removed; `build-ff-ipa.yml` owns payload + IPA.

Status: FIXED.

---

## BUG-013 — snapshot extractor buffered whole entries (jetsam risk)

Manifest: first-launch extraction allocated `malloc(uncompressed)` per entry.
`UnityFramework` is 207 MB, so on a 3 GB device (iPhone 8 / SE2) the peak
allocation overlapped with Unity's own footprint.

Evidence: `BSZip.c` `inflate_to(...)` + `malloc(uncompressed)`; entry sizes from
`unzip -l blacksword.zip`.

Root cause: whole-entry inflate instead of streaming.

Fix: `inflate_stream_to_file()` inflates through a 64 KB window straight into
the destination fd; only symlink targets (tiny) stay buffered. Verified byte
exact against 400 random entries by CRC32 (0 mismatches) and 5.0 s for the full
3448-entry snapshot.

Status: FIXED (built into product-1.0.3).

Lesson: the extractor runs inside the game process; every temporary allocation
is a jetsam candidate. Stream, never buffer.

---

## BUG-014 — dyld hiding exposed a header/name mismatch

Manifest: `_dyld_get_image_name(i)` returned `libobjc` for our index while
`_dyld_get_image_header(i)` still returned our own header, so a detector that
cross-checks the pair sees an image claiming to be libobjc but pointing at a
foreign Mach-O.

Fix: one compacted index space — `_dyld_image_count` returns the visible count
and name/header/slide map visible index → raw index through a hidden-image mask.
`objc_getClassList` now filters by `bs_class_is_ours()` (payload segment range)
instead of a name prefix.

Status: FIXED (product-1.0.1).

---

## BUG-015 — `ML()` cannot take a runtime string

Manifest: CI `-Werror`: `sizeof (protectionState) will return the size of the
pointer` and `variable 'protectionState' cannot be implicitly captured in a
lambda` in `Menu+Tabs.mm`.

Root cause: Monite's `ML("...")` is a compile-time obfuscation macro that
measures the literal; passing a `const char *` breaks it.

Fix: compare the state string with `strcmp` and call `ML()` with literals.

Status: FIXED.

---

## BUG-016 — category method appended after `@end`

Manifest: `method definition for 'makeStatusRowWithTitle:detail:' not found` /
`missing context for method declaration`.

Root cause: the new method was appended at end of file, past the category's
`@end`.

Fix: insert before the final `@end`.

Status: FIXED.

---

## BUG-017 — product-1.0.3 exits on launch (no UI at all)

Manifest: the shipped IPA opens and closes immediately; nothing renders.

Root cause (two, both structural):
1. `make_ipa.py` wrote a 520 MB `blacksword.zip` snapshot of the pristine
   bundle into the app, so first launch allocated ~1 GB of extra I/O and
   archive state under the jetsam limit (see BUG-013). The snapshot was only
   ever read by Monite's path-redirect layer, which the shipped payload never
   used.
2. The Monite core itself was never device-proven; its 19 MB menu pulls in
   Metal + libcurl and does its own module scanning.

Fix: the product no longer carries a snapshot (`make_ipa.py --no-snapshot`) and
the payload is the donor cheat core (below), 1.8 MB, arm64, MinOS 15.0.
Product IPA: 518 MB (was 1.07 GB).

Status: FIXED-UNVERIFIED (awaiting device run).

---

## BUG-018 — donor hooks silently no-op in an IPA install

Manifest: after the payload loads, every `Hook(...)` feature is dead; no crash,
no log.

Root cause: `StaticInlineHookFunction`, `ActiveCodePatch` and
`DeactiveCodePatch` from `Other/H5hook.h` do not patch code. They look up a
**hook block** that `StaticInlineHookPatch` must have written into the
UnityFramework Mach-O *on disk* beforehand, then set `target_replace` in that
block. A freshly installed IPA has no hook blocks, so every call returns NULL
and the feature pointers stay NULL.

Fix: `Hook(x, y, z)` now resolves the UnityFramework image base
(`_dyld_get_image_header` of the first image whose path contains
"UnityFramework") and calls `DobbyHook(base + x, y, &z)`; the three `ret`
patches go through `Bypass/BSPatch.mm` (`bs_patch_ret(offset, enable)` —
`vm_protect` + write `0xD65F03C0`, original instruction cached per offset for
the disable path). Nothing is written to the bundle.

Status: FIXED-UNVERIFIED.

Lesson: a donor's hook helper is not portable by name. Read what the function
does before wiring 37 call sites to it — "hook block" ≠ inline hook.

---

## BUG-019 — tweak build fails after linking

Manifest: `You are missing a filter property list` then `make package requires
you to have a control file`.

Root cause: Theos needs `NAME.plist` (bundle filter) and a `control` file for
the `tweak`/`package` targets; the donor repo carried them, the port did not.

Fix: `BlackSword.plist` (Bundles: com.dts.freefireth / com.dts.freefiremax) and
`control` in `dylib/blacksword/`.

Status: FIXED.

---

## BUG-020 — CI never rebuilds on payload changes

Manifest: pushes touching `dylib/blacksword/**` produced no workflow run.

Root cause: the workflow `paths:` filter still listed `dylib/monite/**`.

Fix: filter updated; the clean-IPA cache key and asset name
(`clean-1.135.1/clean11351.ipa`) also corrected — the 404 came from using the
local file name instead of the uploaded asset name.

Status: FIXED.

---

## NOTE — Monite 1.132.1 "no-key" reverse (2026-12-22)

`FreeFire_1.132.1_no-key_no-mod-server_needs-resign_UNTESTED.ipa` injects a
single 19 MB `Frameworks/Monite.dylib` (arm64, Metal + ImGui, links libcurl).
It contains **no bypass and no unpacking**: no unzip/zip reader, no bundle
snapshot, no signature or integrity hook, no path redirect. Its only state is
`runtime.settings.snapshot` / `runtime.ui.snapshot` /
`runtime.entitlements.snapshot` JSON blobs with `"channel":"offline"`, i.e. the
menu persists its own toggles; features are ESP (boxes/skeleton/health/names/
vehicles/airdrop), aimbot (bone, FOV, priority, silent, vectored, trigger),
speed/spin/fast-medkit. It hooks `Frameworks/UnityFramework.framework/
UnityFramework` in-process. Nothing is extracted to disk at runtime — the
"unpacking" in the name refers to the decrypted IPA payload itself.

Conclusion: the industry approach for this class of product is plain dylib
injection with in-memory hooks. Our snapshot/path-redirect layer was the
outlier, and it is now removed.

---

## BUG-021 — TrollFools on a pre-injected IPA injects the payload twice

Manifest (user's TrollFools log, 2026-12-22 10:07):
```
rm -rf .../PersistentPlugins/com.dts.freefireth/BlackSword.dylib
cp -rfp .../FreeFire.app/Frameworks/BlackSword.dylib .../PersistentPlugins/...
Linked dylibs (2): ["FreeFire", "BlackSword.dylib"]
Sorted Mach-Os ["BlackSword.dylib"]
Unable to find any modified Mach-Os
```
Root cause: TrollFools recognises its own injection marker in the launcher's
load commands. Our launcher carries `LC_LOAD_DYLIB @rpath/BlackSword.dylib`,
which TrollFools does not own, so "Unable to find any modified Mach-Os" — it
then injects its own `@executable_path/Frameworks/BlackSword.dylib` on top.
The dylib is loaded twice: two constructors, two Metal/ImGui instances, two
menu hosts, and a launcher whose signature no longer matches.

Fix: the product must be installed and launched as-is; TrollFools is only for
plain App Store IPAs. Release notes say so.

Status: FIXED (documentation; the IPA is unchanged).

Lesson: never combine a pre-injected IPA with a runtime injector. If a user
reports an instant exit right after using TrollFools, the first thing to check
is a duplicated load command, not the payload.

---

## NOTE — vesper-x (`bilalslaoui2098-hub/dylib-vesper-x-`) reverse

What the repo actually ships (Makefile `DARK_FILES`):
`new_bypass.m`, `fishhook.c`, `ImGuiDrawView.mm`, `Esp/*`, `IMGUI/*`,
`hook/hook.c`, `hook/mach_excServer.c`.

- **The clean-environment code is not compiled.** `bypass.mm` (which contains
  `cache_paths()` → `<bundle>/vesper/FreeFire.app`, the `fopen`/`stat`
  redirect and the ObjC swizzles) is absent from `DARK_FILES`; `hook.c`'s
  `g_clean_prefix` is therefore never set and `redirect_to_clean_c()` is dead.
  There is no zip and no unpacking anywhere in the repo.
- What *is* active in `new_bypass.m`: fishhook rebinds of `open/stat/fopen/
  access/opendir/readlink/getxattr/...` (jailbreak paths → ENOENT), dyld image
  and ObjC class hiding, `ptrace`/`sysctl`/`getenv`/`setenv`/`fork`/`statfs`/
  `getifaddrs` neutralisation, UnityFramework MD5 + SHA-256 spoofing to fixed
  "clean" values, `task_info(TASK_DYLD_INFO)` blanking, `vm_read*` hooks.
- Boot order: `ctor` → `newbypass_install()` (rebinds + a detached thread that
  waits for UnityFramework and rebinds again 0.5 s later); the menu is created
  5 s after `UIApplicationDidFinishLaunching` inside `@try/@catch`.

Decision for our product: keep their file set and boot order, and **enable**
the clean-container layer they left out — `new_bypass.m` now sets
`g_clean_prefix` and redirects `fopen`/`stat` (whole bundle) plus
`NSFileManager.fileExistsAtPath:` / `NSData.dataWithContentsOfFile:` (the
UnityFramework paths) to `<bundle>/vesper/FreeFire.app`. The IPA ships that
copy pristine (`_CodeSignature` untouched).

---

## BUG-022 — `--clean-copy` also produced the zip snapshot (2.17 GB IPA)

Manifest: first vesper build produced a 2,170,954,839-byte IPA and the verifier
reported both "snapshot present" and "clean container".

Root cause: the CI step replaced `--no-snapshot` with `--clean-copy`, so the
snapshot step ran as well (two copies of the bundle plus a 520 MB zip).

Fix: `--clean-copy` now implies `--no-snapshot`. IPA is 1,090,321,078 B.

Status: FIXED.

---

## BUG-023 — donor header declares class methods that are instance methods

Manifest: `-Werror,-Wincomplete-implementation` ×14 —
`method definition for 'toggleSpeedX2:' not found` … for six toggles.

Root cause: `Esp/ImGuiDrawView.h` declares `+ (void)toggleScope:(BOOL)` etc.,
while `ImGuiDrawView.mm` implements `- (void)toggleScope:(BOOL)`. The donor
builds with `THEOS_NO_DEFAULTS = 1`, so `-Werror` was off and the mismatch was
invisible. Callers use `[self toggleScope:…]` (instance), so the runtime was
never affected.

Fix: header declares them as instance methods; our Makefile also passes
`-Wno-error` last (donor code is warning-heavy by design).

Status: FIXED.

---

## BUG-024 — the menu was unreachable in the donor build (and in ours)

Manifest (user): three fingers, any number of taps, no icon, no button, nothing.

Evidence (`Esp/LoadView.mm` as shipped by vesper-x):
1. `initTapGes` puts the icon in `hideRecordView`, which is the secure
   `UITextField`'s `_UITextLayoutCanvasView` — `nil` unless that trick works, and
   the donor never adds the field to a window nor makes it first responder.
2. `loadView` sized the MTKView from `[UIApplication sharedApplication].windows[0]`
   — Free Fire's `Info.plist` has `UIApplicationSceneManifest`, and at that
   moment the array can be empty → a 0×0 MTKView (nothing draws).
3. `menuTouchView` was built from `mainView.frame` where `mainView` may be nil
   → zero-size touch router.
4. `vesper_handleTripleTap:` exists but is **never** added to any recogniser.

Fix (product-1.2.0):
- `BSOverlayWindow` (private `_isSystemWindow`, `_isSecure`,
  `_isWindowServerHostingManaged=NO`) at level `10000010`, attached to the
  foreground-active `UIWindowScene`, retried every 0.5 s until a scene exists.
- Root view is `BSPassthroughView` (`hitTest` returns nil for itself), so the
  game keeps every touch except the icon.
- The icon is a real 50×50 button in that window; the ImGui view sits behind it
  and only accepts touches while the menu is open.
- `-[UIWindow sendEvent:]` is swizzled: three touches down and up within 0.6 s
  toggle the menu anywhere on screen, without stealing normal touches.

Status: FIXED-UNVERIFIED (needs a device run).

Lesson: a cheat menu must be hosted by a window the scene graph actually owns.
`windows[0]`, `keyWindow` and the canvas trick are all unreliable on
scene-based Unity apps.

---

## NOTE — OB56 install-source map (static analysis of `global-metadata.dat`)

The bundle has no `_MASReceipt`, no `SC_Info`, and both the launcher and
UnityFramework have `LC_ENCRYPTION_INFO_64 cryptid = 0` — an App Store install
has `cryptid = 1` plus both directories. Everything below is what the client
itself can see:

| Signal | Where (il2cpp names) |
|---|---|
| own-file hash scan | `MultiTreadHashCheck`, `CheckFileNeedHashCheckForNewDownload`, `m_NeedHashCheckFiles`, `OnHashCheckFinished`, `EnableRepairHashCheck`, `ProjectDataMD5`, `RuntimeDataMD5`, `ClientRuntimeDataMD5` |
| hash-scan report codes | `HackerPoolCdt_MD5_COUNT`, `HackerPoolCdt_MD5_COUNT_AND_VALUE`, `HackerPoolCdt_MD5_SCAN_COUNT`, `HackerPoolCdt_MD5_FILE_EXCEPTION` |
| self report | `COW|Report_SelfDetection`, `EnableHackCheck`, `CheckHackBehavior`, `ProcessffantihackOpen`, `RUDP_SEND_FFANTIHACKINFO(EXT)` |
| root/jailbreak | `GCommon.Checker|RootDetect` (`Assets/Scripts/GCommon/Misc/RootDetect.cs`) |
| signature | `IsSignATureFuncOpen`, `NeedSignatureInfo`, `signature_md5`, `InfoType_SIGNATURE`, `ReportType_ILLEGAL_SIGNATURE`, `MainReason_ILLEGAL_SIGNATURE` |
| device attestation | `Proto_CLIENT_VERIFY_APP_ATTEST`, `GinClientVerifyAppAttestReq/Ntf` (DCAppAttestService — server side, cannot be faked locally) |
| emulator | `IsEmulator`, `Proto_EMULATORCHECK_NTF`, `EMULATORCHECK` |
| protected ints | `TssSdt*` slots (see the NEVER-WRITE map) |

Consequences for the product:
1. The file-hash scan is answered by the clean container: every
   `open/openat/fopen/stat/lstat/access/opendir` on a bundle path, plus
   `NSData`/`NSFileManager`, is redirected to `vesper/FreeFire.app`, and the
   in-memory UnityFramework MD5/SHA-256 are spoofed to the clean values.
2. `SecCodeCheckValidity`/`SecStaticCodeCheckValidity` return 0.
3. `_MASReceipt/receipt` and `SC_Info/<exe>.sinf` are now shipped in both
   bundles.
4. `cryptid = 0` cannot be masked safely: flipping it to 1 makes dyld ask for
   FairPlay decryption of a file that has no valid `sinf` → the app dies before
   `main`. Accept it, and rely on 1–3.
5. App Attest (`GinClientVerifyAppAttestReq`) is verified by the server against
   Apple. Nothing on-device can forge it. That is the path that ends in a ban,
   and it is why a flagged account stays flagged.

---

## BUG-025 — the 1.135.1 build still carried the payload's name, logs and store fakes

Manifest: the shipped IPA was identifiable from three directions at once —
stale/forged metadata, plaintext payload markers, and the absence of any
block on the FFANTI report path.

Evidence:
1. `builder/make_ipa.py` appended `get-task-allow`, `dynamic-codesigning`,
   `com.apple.private.cs.debugger`, `platform-application` and
   `task_for_pid-allow` to the launcher entitlements, and wrote a truncated
   fake `_MASReceipt/receipt` plus 16-byte `SC_Info/*.sinf` files. Both are
   exact-match flags, not camouflage.
2. The clean container lived at `FreeFire.app/vesper/FreeFire.app`; the string
   `vesper` was itself part of the old bypass check set.
3. The payload was named `BlackSword.dylib` and linked as
   `@rpath/BlackSword.dylib`; `new_bypass.m` held every path/name as a
   plaintext literal, `fishhook.c` wrote a `[fishhook]` line to stderr for
   every rebind, `LoadView.mm` had six `NSLog(@"[bs] ...")` lines and the
   ObjC symbols `newbypass_install` / `vesper_toggle_menu` /
   `vesper_handleTripleTap:` were default-visible.
4. No gate existed for `EProtocol.Proto.FFANTI` (29) in
   `SendMessageToLobby` (0x16275DC), `SendMessageToChatChannel`
   (0x1629A60) or `ServiceConnectionHandler.Send` (0x1627CEC), for
   `GOPKBMJCLPL.RUDP_SEND_FFANTIHACKINFO` (431) /
   `RUDP_SEND_FFANTIHACKINFOEXT` (453) in `MatchGameClient.Send`
   (0x71C54D8), or for the void consumers `OnMsgFFAnti` (0x15D0F40),
   `FILJLLNLBLD` (0x21F970C), `HFNKPKPCCHL` (0x210E0C4).

Root cause: the older build added detection surface faster than the verifier
covered it; the verifier only checked that the payload was present and signed,
never that the launcher kept its original entitlements or that the clean copy
was pristine and marker-free.

Fix:
- `builder/make_ipa.py`: entitlement overlay removed; launcher is signed with
  the original `ldid -e` XML only. Fake `_MASReceipt`/`SC_Info` removed.
  Clean copy created at `<bundle>/.cache/FreeFire.app` before the payload is
  copied or any `_CodeSignature` is removed, and is excluded from stripping
  and re-signing.
- Payload ships as `Frameworks/libFFRuntime.dylib` with
  `LC_ID_DYLIB @rpath/libFFRuntime.dylib`; CI artifact keeps the internal
  `BlackSword.dylib` name.
- `new_bypass.m`: path/name literals moved to eight XOR-encoded arrays
  (key 0xA7) decoded once in `bsr_runtime_init`; all debug output removed from
  the payload path; `newbypass_install` renamed `bsr_runtime_init`, menu
  helpers renamed `bs_*`; `HOOK_EXPORT` is hidden.
- `hook/ff_gates.c`: seven inline arm64 gates installed after UnityFramework
  is found; each site's first four words are compared with the clean 1.135.1
  constants before hooking, and the pass path replays those words then branches
  to `site + 16`. FFANTI sends return `true`, FFANTI message IDs 431/453
  return `true`, and the three void consumers return immediately.
- `builder/verify_ipa.py`: added clean-container hash/pristine/no-payload/
  non-recursive checks, no-legacy-entry and no-fake-store-metadata checks,
  original-entitlement and no-debug-entitlement checks, payload min-iOS check,
  and deep signature checks for launcher, payload and UnityFramework.

Status: FIXED-UNVERIFIED (compiles and verifies through the GitHub Actions
`build-ff-ipa.yml` run; no iOS device is available to confirm runtime stealth
or that the inline gates survive code-signing page protection).

Lesson: fake store files and debug entitlements are signatures, not cover.
Keep identifiers out of the binary's plaintext, keep the clean copy pristine,
and close the report path at the protocol boundary.

---

## BUG-026 — CI payload build failed on an ARC bridged cast in `new_bypass.m`

Manifest: GitHub Actions run 51737678670 (`build-ff-ipa.yml`, commit 7e849d0)
failed in the payload job; `new_bypass.m` did not compile.

Evidence (`payload-log` artifact, `/tmp` runner lines):
```
new_bypass.m:332:32: error: cast of Objective-C pointer type 'Class' to C pointer type 'const void *' requires a bridged cast
    return cls && is_self_addr((const void *)cls);
```
`new_bypass.m` is compiled as Objective-C with `-fobjc-arc` (Theos default in
this Makefile). Every other translation unit in that run compiled or only
emitted existing warnings.

Root cause: `is_self_class(Class cls)` cast the object pointer `cls` directly
to `const void *`. Under ARC an ObjC object pointer cannot be implicitly
bridged to a C pointer; the compiler requires `__bridge` for a non-owning
address cast.

Fix: `return cls && is_self_addr((__bridge void *)cls);` (commit after 7e849d0).
No other direct ObjC-to-C pointer casts exist in `new_bypass.m`; the remaining
`(void *)` casts are function pointers in the `rebinding` table.

Status: FIXED-UNVERIFIED (compile re-check only possible through the next
GitHub Actions run).

Lesson: in an ARC `.m` file, address-only comparisons of `id`/`Class`/`SEL`
go through `__bridge void *`; `-fno-objc-arc` is not set here.

---

## BUG-027 — arm64 inline gates rejected named `.L` branch labels

Manifest: GitHub Actions run 51737988026 (`build-ff-ipa.yml`, commit a8b44f3)
failed compiling `hook/ff_gates.c`; `new_bypass.m` compiled clean.

Evidence (`payload-log` artifact):
```
<inline asm>:7:1: error: conditional branch requires assembler-local label. '.Lff_lobby_pass' is external.
<inline asm>:23:1: error: conditional branch requires assembler-local label. '.Lff_chat_pass' is external.
<inline asm>:39:1: error: conditional branch requires assembler-local label. '.Lff_svc_send_pass' is external.
<inline asm>:55:1: error: conditional branch requires assembler-local label. '.Lff_match_send_block' is external.
<inline asm>:57:1: error: conditional branch requires assembler-local label. '.Lff_match_send_pass' is external.
```

Root cause: the LLVM integrated assembler for arm64 Mach-O does not accept
dot-`L` prefixed labels as local targets for conditional branches inside a
top-level `__asm__` block; it treats them as external symbols.

Fix: replaced each named `.L*` branch target with numeric local labels
(`1:` / `2:` with `b.ne 1f`, `b.eq 1f`, `b.ne 2f`). Branch distances and
instruction replay are unchanged.

Status: FIXED-UNVERIFIED (compile re-check only possible through the next
GitHub Actions run).

Lesson: in inline arm64 asm written for Clang/Mach-O, use numeric local labels
for conditional branches; keep `.L` names out of asm strings.

---

## BUG-028 — game crashes at launch: `online_cfg_get` was an undefined dynamic-lookup symbol

Manifest: the hardened IPA installed on iPhone (iPhone13,2, iOS 27.2.1) closes
within ~5 seconds of launch; crash report `FreeFire-2026-12-25-065104.ips`
(pid 56757, build 2019121487, bundle `com.dts.freefireth.46A9F483YU`).

Evidence:
1. Crash report: exception `EXC_BAD_ACCESS` / `SIGKILL`,
   `KERN_PROTECTION_FAILURE at 0x0`, `ktriageinfo`
   `"VM - (arg = 0x0) Failed to fault in a page with execute permissions"`,
   termination `CODESIGNING/Invalid Page` (`codeSigningFlags 0x22002305`,
   category 3, trust 4). Triggered thread is the main thread:
   `-[MTKView draw]` (MetalKit) -> `libFFRuntime.dylib+0x21CFC`
   (`-[ImGuiDrawView drawInMTKView:]`) -> `libFFRuntime.dylib+0x13F54` -> `pc=0`.
2. Disassembly of the payload (`libFFRuntime.dylib` from release
   `hardened-1.135.1`): `0x13F34` is `game_sdk_t::init()` compiled from
   `Helper/Hooks.h:291`. At `0x13F48` it loads `"GetHp"`
   (`__cstring 0xd2dc7`), `0x13F50` calls stub `0x89728`, which does
   `ldr x16, [GOT 0x130420]; br x16`; `0x13F54` tests `x0` and falls back to
   `0x05B93E38`, then `0x13F64` calls `getRealOffset`. The GOT slot is
   `_online_cfg_get`.
3. Symbol table of the shipped payload lists `_online_cfg_get` with
   `n_sect = 0` (undefined) — the only non-system undefined symbol besides
   `_catch_mach_exception_raise*` (defined in `hook/mach_excServer.c`). The
   Makefile links with `-Wl,-undefined,dynamic_lookup`, so dyld bound the slot
   to 0; the first `bl` through it jumped to address 0 and iOS killed the
   process.
4. Root cause: `dylib/vesper/Helper/online_cfg.mm` (defines `online_cfg_get`,
   `online_cfg_init`) was never listed in `BlackSword_FILES` in
   `dylib/vesper/Makefile`. `Helper/Hooks.h:1` includes `online_cfg.h` and
   every `getOffsetByName()` call in `game_sdk_t::init()` inlines a call to
   `online_cfg_get()`. Missing since `5d01c80` introduced the file.
5. The old `online_cfg.mm` could not simply be compiled as-is: it declared
   twelve `extern bool` feature flags (`_aimsilent`, `_aimsilent2`,
   `_aimsilentnew`, `_hitaimsilent`, `_fastReload`, `_fastRunSpeed`,
   `_fastRunWithWeapon`, `_fastparachute`, `_enableBlood`, `_IgnoreBots`,
   `_IgnoreKnocked`, `_OnlyVisibleEnemies`) that are defined nowhere in the
   tree (they would become further NULL dynamic-lookup bindings), fetched a
   third-party `config.json` from `raw.githubusercontent.com` with a HMAC key,
   and wrote `[vesper]` `NSLog` lines that BUG-025 removed elsewhere. Nothing
   calls `online_cfg_init()`.

Root cause: the header declared an out-of-line function with no translation
unit in the build, and `-undefined dynamic_lookup` turned that omission into
a runtime NULL call instead of a link error.

Fix:
- `dylib/vesper/Makefile`: added `Helper/online_cfg.mm` to
  `BlackSword_FILES`.
- `dylib/vesper/Helper/online_cfg.mm`: reduced to a quiet, self-contained
  implementation — `online_cfg_get()` returns 0 for every name (so
  `getOffsetByName()` always takes the hardcoded 1.135.1 fallback RVA) and
  `online_cfg_init()` returns false. No extern feature flags, no network
  fetch, no HMAC key, no `[vesper]` logs.

Status: FIXED-UNVERIFIED (rebuild + verifier + undefined-symbol audit on the
CI artifact; not yet run on an iPhone).

Lesson: with `-undefined dynamic_lookup`, any app symbol that is declared but
missing from `BlackSword_FILES` links clean and kills the process on first
call. Audit the built dylib's undefined symbol table every build.

---

## BUG-029 — launch crash after BUG-028 fix: runtime `__TEXT` patches rejected by TXM

Manifest: `fixed-1.135.1` (commit `d2fe449`, BUG-028 fixed) launched, ran
~7 seconds, then closed on the same iPhone.

Evidence (`FreeFire-2026-12-25-071630.ips`, pid 57158, incident
`45FABA34-AECF-4DDA-A3DB-8A43637AAB02`, launched 07:16:20.1247, captured
07:16:27.4776, iPhone13,2 iOS 27.2.1 24B156):
1. `exception`: `EXC_BAD_ACCESS` / `SIGKILL`,
   `KERN_PROTECTION_FAILURE at 0x0000000113d6bc08`, `termination`
   `CODESIGNING/Invalid Page`, `ktriageinfo`
   `"VM - (arg = 0x0) Failed to fault in a page with execute permissions"`,
   `codeSigningFlags 0x22002305`, `codeSigningMonitor 2`.
2. `usedImages`: `libFFRuntime.dylib` base `0x105248000`,
   `UnityFramework` base `0x112740000`. Triggered main thread:
   frame 0 `UnityFramework+0x162bc08` (pc = `0x113d6bc08`),
   frame 1 `UnityFramework+0x54e1940` (lr = `0x117c21940`), both inside
   UnityFramework. The previous crash at `pc=0` inside `libFFRuntime` is gone.
3. `0x162bc08` lies in the 16 KiB page `0x1628000..0x162BFFF`. The BUG-025
   inline gate `SendMessageToChatChannel` is installed at UnityFramework
   `0x1629A60` — the same page. `ff_gates_install()` called `hook()`
   (`hook/hook.c`), which `vm_protect(VM_PROT_WRITE|VM_PROT_COPY)` + memcpy's
   a 16-byte `ldr x16,#8; br x16; .quad func` thunk over `__TEXT` and flips it
   back to RX. On iOS 27 TXM the rewritten page no longer matches the code
   signature; the next execute fault on that page is denied and the process
   is killed with `CODESIGNING/Invalid Page`. The game happened to hit another
   function on page `0x1628000` 7 seconds after launch.
4. A second runtime `__TEXT` patch was armed at init in
   `ImGuiDrawView.mm -loadView`: `hook(getRealOffset(0x54D3060), Guest)` —
   page `0x54D0000`; the Ghost switch also called `hook/unhook` on
   `getRealOffset(0x105C0DC8C)` (offset beyond the 185 MB UnityFramework image,
   so it was already a wild address). Any of these would produce the same
   TXM kill.

Root cause: BUG-025 added inline arm64 gates that patch UnityFramework
`__TEXT` at runtime, and the inherited `loadView` Guest hook did the same.
Under TXM (A12+ devices on current iOS) code pages are signature-checked on
execute; in-memory code modification is fatal, unlike data-page writes.

Fix:
- `new_bypass.m`: removed `#include "hook/ff_gates.h"` and the
  `ff_gates_install()` call; retry thread now only installs the import
  rebinds.
- `ImGuiDrawView.mm`: removed the `loadView` Guest `hook()` block and the
  Ghost switch `hook()`/`unhook()` calls (the timer UI remains; no code
  page is touched).
- `dylib/vesper/Makefile`: dropped `hook/ff_gates.c` and
  `hook/mach_excServer.c` from `BlackSword_FILES`. `hook/hook.c` stays only
  because it owns the clean-container redirect globals; its `hook()` is no
  longer called.

Status: FIXED-UNVERIFIED (rebuilt, verified 25/25 and audited in CI; not yet
run on an iPhone).

Lesson: on TXM-enforced iOS, never write to `__TEXT` at runtime — not gates,
not inline hooks. Data-page writes (fishhook rebinds, ObjC method_setImplementation)
are the only runtime patching that survives.

Addendum (2026-12-25) to BUG-025: the seven inline FFANTI gates described
there are removed from the payload by BUG-029; they cannot be shipped as
runtime `__TEXT` patches on iOS 27.

---

## BUG-030 - circle icon dead, game UI unclickable, 3-finger toggle flaky (`fixed-1.135.1-bug029`)

Manifest (user, device): `fixed-1.135.1-bug029` launches and the menu is
reachable with a three-finger tap, but:
1. tapping the floating circle does nothing;
2. tapping game UI ("Continue" on the login hotfix dialog, etc.) does not
   register;
3. the three-finger gesture only worked intermittently.

Evidence (`Esp/LoadView.mm`, `ImGuiDrawView.mm` at `64c5867`):
1. `initTapGes` adds `InvisibleMenuButton` (owns the tap recognizer
   `showMenu:` and the `TouchDragInside` mover), then adds
   `VisibleMenuButton` on top at the same 50x50 frame with no target and no
   action. It is a normal `UIButton` with interaction enabled, so every touch
   landed on the decoration and never reached the button underneath.
2. `drawInMTKView:` ran
   `[self.view.superview setUserInteractionEnabled:NO]` whenever the menu
   was closed. `self.view.superview` is the passthrough host that contains
   both the Metal view and the icon buttons, so closing the menu disabled
   the icon as well. With the menu open the full-screen Metal view
   intentionally holds all touches, so game taps are blocked while the menu
   is up (by design), but a user who tapped "Continue" with the menu open
   saw nothing happen and had no obvious way to know why.
3. The title-bar `X` lets ImGui clear `MenDeal` inside `ImGui::Begin`, but
   `g_menuVisible` in `LoadView.mm` stayed `YES`. The next three-finger tap
   called `bs_toggle_menu()` -> `bs_set_menu(NO)` on a menu that was already
   closed; the following tap was needed to open it. First tap after X was
   dead.
4. `bs_send_event` counted only touches whose phase was `Began` in the
   current event (`began >= 3`). When three fingers arrive in separate
   events (common on a fast tap), `began` is never >= 3 and the gesture is
   dropped. It also required the lift to arrive within 0.6 s of the last
   `Began` event, which could fire at the wrong time.

Root cause: decoration button stole the icon's touches, the per-frame
interaction toggle disabled the icon's host, the host-side visibility flag
drifted from `MenDeal` after the title-bar close, and the three-finger
detector assumed batched began events.

Fix:
- `Esp/LoadView.mm`: `VisibleMenuButton.userInteractionEnabled = NO`
  (decoration only; `InvisibleMenuButton` underneath now receives the tap
  and drag).
- `Esp/LoadView.mm`: new `void bs_menu_sync(BOOL open)` updates
  `g_menuVisible` and the Metal view's interaction when ImGui closes itself
  via `X` (declared in `Esp/Includes.h`).
- `ImGuiDrawView.mm`: `drawInMTKView:` toggles only `[self.view
  setUserInteractionEnabled:(MenDeal == true)]` and calls `bs_menu_sync`;
  the host (`self.view.superview`) and `menuTouchView` are no longer
  disabled. The `BSPassthroughView` hitTest already passes touches outside
  the icon to the game while closed.
- `Esp/LoadView.mm`: `bs_send_event` counts currently active touches
  (`phase` not Ended/Cancelled), starts the clock the first moment three are
  down together, and on the lift toggles if the three-finger hold was under
  0.6 s. Works whether touches arrive batched or one per event.

Status: FIXED-UNVERIFIED (rebuilt, verified in CI; not yet run on an
iPhone).

Lesson: one view owns a touch. A stacked decoration must be interaction
disabled, and toggling a sibling's superview off takes the sibling with it.

---

## BUG-031 - login hotfix fails with `Failed to download hotfix: SaveFailed` (`fixed-1.135.1-bug030`)

Manifest (user, iPhone13,2 / iOS 27.2.1): every launch of
`fixed-1.135.1-bug030` stops on the login hotfix download at 12%
(2.92 MB / 23.19 MB) with the dialog `Failed to download hotfix: SaveFailed`.
Tapping the menu's `Fix Login` button (hides the overlay for 40 s) moves the
bar to 15%, then the same dialog returns. Game UI taps work; the menu reopens
after the dialog.

Evidence (CI artifact for `edfc8f2`):
1. The dialog text is `T_50_HQ_LOGINERROR_3` in
   `Data/resources.assets`: `Failed to download hotfix: {0} ...` ({0} is the
   runtime error token).
2. The resource updater lives in `global-metadata.dat` (`ResFileLoader`,
   `ResMultiDownloadLoader`, `ResHotUpdater`, `DownloadMgr` with
   `GetAvailableStorageBytes`, `HasEnoughStorage`, `IsStorageWriteFailure`,
   `SaveFlagFile`; `ResFileLoaderState` carries `ERR_SAVE_TEMP_FAILED`,
   `ERR_INSUFFICIENT_STORAGE`, ...). The updater writes hotfix files and flags
   and reads them back for hash/flag checks.
3. `make_ipa.py --clean-copy` copied the whole 1.59 GB bundle to
   `.cache/FreeFire.app` before patching (installed footprint 3.19 GB), and
   `new_bypass.m` redirected every read under the live bundle to that
   build-time copy with no fallback. Any file the updater wrote under the
   bundle was read back from the stale clean copy (missing/old content), so
   the save/verify step failed with `SaveFailed`. The extra 1.59 GB also
   narrowed the free space the updater's storage checks need.
4. `_CodeSignature` directories are stripped from the live bundle during
   signing; the full clean copy was the only place those paths could be read
   from.

Root cause: clean-container reads had no live fallback for paths the build
does not replace, and the container duplicated the whole bundle on disk.

Fix:
- `builder/make_ipa.py`: clean container is now slim - `copy_clean_container`
  copies only the pristine files the build mutates (all Mach-O images and the
  `_CodeSignature` files) into `.cache/FreeFire.app`. The clean copy drops from
  ~1.59 GB to ~209 MB; installed footprint drops to ~1.80 GB.
- `dylib/vesper/new_bypass.m`: `redirect_path` redirects only when the clean
  path is a regular file, or is a directory that no longer exists in the live
  bundle (stripped `_CodeSignature`). Missing clean paths fall through to the
  live bundle, so hotfix writes and read-backs stay consistent. Directory
  listings come from the live bundle with the hidden-name filter.
- `dylib/vesper/new_bypass.m`: `bsr_runtime_init` installs rebinds before the
  ObjC swizzles so `orig_lstat` is resolved before `redirect_path` uses it.
- `builder/verify_ipa.py`: pins clean `DataDomeSDK` and
  `libswift_Concurrency.dylib` hashes, checks the clean container holds only
  the four Mach-Os plus `_CodeSignature` files, and requires
  `_CodeSignature/CodeResources`.

Status: FIXED-UNVERIFIED (CI rebuild + verifier + undefined-symbol audit; not
yet run on an iPhone). If `SaveFailed` persists, check free space first
(Settings > General > iPhone Storage) and whether stock 1.135.1 shows the same
dialog on the device.

Lesson: a read redirect that shadows the live bundle must be limited to the
paths the build actually replaced; anything the game writes at runtime has to
stay readable from where it wrote it. Slim the pristine copy to what the
detector asks for, not the whole bundle.

---

## BUG-032 - `SaveFailed` at 12% (2.82 MB / 23.19 MB) persists on `fixed-1.135.1-bug031`; diagnostic build (`fixed-1.135.1-bug032`)

Date: 2026-12-25

Manifest (user, iPhone13,2 / iOS 27.2.1): `fixed-1.135.1-bug031` stops
again on the login hotfix download at 12% (2.82 MB / 23.19 MB) with the
dialog `Failed to download hotfix: SaveFailed`. BUG-031 (slim clean
container + live fallback reads) did not change the symptom.

Dated addendum to BUG-031 (entry kept, append-only): the FIXED-UNVERIFIED
claim for `fixed-1.135.1-bug031` is disproven on device. Release
`fixed-1.135.1-bug031` is SUPERSEDED. Root cause of `SaveFailed` remains open.

Evidence (static, UnityFramework 1.135.1 / global-metadata):
1. `ResHotUpdaterContext`: caller at `0x5508e20`-`0x5508f14` sets
   `VersionInfoPath` (`+0x28`) = `"versioninfo"`, `FileInfoPath` (`+0x30`)
   = `"fileinfo"`.
2. `ResHotUpdater::InitContextInfo` (`0x721d62c`) builds `CacheAddr`
   (`+0xa0`) = `Path.Combine(Application.persistentDataPath,
   "contentcache/Compulsory/ios")`, `OptionalCacheAddr` (`+0xb8`) =
   `.../contentcache/Optional/ios`, `TempCacheAddr` (`+0xc0`) =
   `.../contentcache/Temp/ios`; `+0x98/+0xa8/+0xb0` come from
   `Application.streamingAssetsPath` (`0x8d3fda8`, `file://` + `/streaming...`);
   `persistentDataPath` is `0x8d3fde8`.
3. `NotifyFileDownloaded` (`0x7227078`) at `0x7227144`-`0x7227158` calls
   `ResVersionInfo.SaveFileInfo(this=m_LocalVersionInfo, context=m_Context, 0)`;
   nonzero return -> `SetLastError(2)` at `0x72271d4`.
4. `ResVersionInfo.SaveFileInfo` (`0x728a270`) branches on `this+0x27 == 1`
   -> `SaveFileinfo_Optimize` (`0x728a284`), else `SaveFilleInfo_Old`.
5. `SaveFileinfo_Optimize` writes `Path.Combine(CacheAddr, FileInfoPath)` =
   `<persistentDataPath>/contentcache/Compulsory/ios/fileinfo` via
   `Directory.CreateDirectory` + `File.Create` + per-row `FileStream.Write`.
   Every exception in the method is caught and returns
   `HaveEnoughStorage() ? 2 : 5`; `HaveEnoughStorage` is free > 1023 B, so
   `SaveFailed` (2) does not rule out disk-full by itself (5 only fires when
   free < 1 KiB).
6. `ResDownloadFileLoader.OnUpdate` maps temp write/hash exceptions to 2
   unless `IsDiskFull` (`free < loader+0x30` TotalSize) -> 5, logging
   `Write Temp File failed :  ` / `Hash Temp File failed :  `.
7. `persistentDataPath` is outside the bundle, so the slim clean-container
   redirect does not touch hotfix paths (static reading). The failure is a
   real runtime FS/exception outcome; no device log existed before this
   build.

Fix (diagnostic only, `fixed-1.135.1-bug032`):
- `dylib/vesper/new_bypass.m`: pass-through FS instrumentation, no
  behaviour change. Appends events to `<Documents>/bs_diag.log` (2 MiB cap).
  Raw libc `open/write/close/statfs` pointers resolved before fishhook
  rebinds, errno saved/restored around every log line, TLS recursion guard.
  Logged hooks: `stat/lstat/fstatat/stat64/lstat64/fstatat64/statfs/access/
  faccessat/open/openat/open_dprotected_np/fopen/freopen/close/fclose/
  opendir/readlink/realpath`; new pass-through stubs for
  `write/mkdir/rmdir/rename/unlink`; fd table (64 slots) reports first
  write, every 64 KiB, write failures, and close summary. Path filter:
  `contentcache`, `streaming`, `fileinfo`, `versioninfo`, `gameassetbundles`,
  `/Documents`, `/Library/Application Support`, and bundle paths on
  write/failure (own log path excluded). Startup header logs OS version and
  `statfs` free/total for home, `/`, docs.
- `dylib/vesper/new_bypass.h`: `bs_diag_log_path()` declaration.
- `dylib/vesper/ImGuiDrawView.mm`: `Diag` tab showing the last 12 KB of the
  log (2 s auto-refresh) with `Refresh` and `Copy Log` (UIPasteboard).
- One variable: diagnostics only; BUG-030 touch work untouched.

Status: OPEN (diagnostic build pending CI/device run; no device log yet).

Next check on device:
1. Install `fixed-1.135.1-bug032`, reproduce the hotfix dialog.
2. Circle icon -> `Diag` tab -> `Refresh` -> `Copy Log`, paste the log back.
3. Report Settings > General > iPhone Storage free space.
4. What the log will tell: whether `mkdir` / `open` of
   `.../contentcache/Compulsory/ios/fileinfo` or the temp file failed and
   with which errno; whether `write` returned short/error and at which byte
   count; `statfs` free space at failure time; `rename`/`unlink` failures; or
   no FS failure at all (pure managed exception path).

Lesson: the error token comes from a catch-all mapper, so it cannot name the
failing syscall. Instrument the boundary and read the errno instead of
guessing from the error name.

Build record: commit `820899a` on `feat/injector-scaffold`; CI run
`51814363548` green (payload job 1m28s, IPA job 1m20s); no warnings from
`new_bypass.m`; `verify_ipa.py --deep --clean-copy --payload-name
libFFRuntime.dylib` 29/29; undefined symbols system libraries only.
Release `fixed-1.135.1-bug032` asset `FreeFire-BlackSword-1.135.1.ipa`,
size 626145675 bytes, sha256
`cea414bdd0095d4278a8c988ad69c694ca44194097f634d8a444b26615f7ac1e`.

Dated addendum (2026-12-25, device log received): user installed
`fixed-1.135.1-bug032` and reproduced `Failed to download hotfix: SaveFailed`
at 12%. `Diag` tail (pid 58970, container
`50B8DD9B-4BB0-43E0-8E7D-93493C47923B`) shows:
- `stat` of `.../Documents/contentcache/Compulsory/ios` and
  `.../Compulsory/ios/fileinfo` returned 0, then
  `open .../fileinfo flags=0x602` returned -1 errno=13 (EACCES).
- Cached files under `.../contentcache/Compulsory/ios/gameassetbundles/...`
  had `stat` ret=0 and `open flags=0x0` ret=-1 errno=13.
- Writes to contentcache temp files and `Documents/ImageCache/...` succeeded
  (fd=29, 344033 bytes written, close ret=0); `mkdir` under `ImageCache`
  returned 0; user reports ~5 GB free.
Root cause is not disk space; fixed in BUG-033.

---

## BUG-033 - variadic fishhook ABI mismatch in `open`/`openat`/`fcntl`: mode/arg read from x2 instead of the arm64 variadic stack slot (root cause of BUG-032)

Date: 2026-12-25

Manifest: `fixed-1.135.1-bug032` on device fails at 12% with
`Failed to download hotfix: SaveFailed`; the BUG-032 Diag log shows stat OK
but `open` EACCES on `fileinfo` (flags=0x602) and cached `Compulsory/ios`
files (flags=0x0), while fresh writes in the same container succeed.

Root cause: on Apple arm64 variadic arguments are passed on the stack, not
in registers. UnityFramework call sites confirm the ABI: at `0x90d8424`
`mov w8, #0x1b6` (0666), `0x90d8428` `str x8, [sp, #-0x80]!`,
`0x90d8430` `bl _open`; `fcntl` sites likewise push the third arg
(`0x90c660c` `str x21, [sp]`, `0x90c6618` `bl _fcntl`; 28 call sites).
The fishhook wrappers were fixed-arity:
`stub_open(const char *, int, mode_t)`, `stub_openat(int, const char *, int,
mode_t)`, `stub_fcntl(int, int, void *)`, and `orig_open`/`orig_openat`/
`orig_fcntl` were fixed-arity too. Every call therefore read the mode/arg
from x2 (leftover garbage), then called the real variadic libc function
fixed-arity so the real function read a garbage stack slot. Files created via
`O_CREAT` got garbage permission bits (commonly 0000); the creating fd still
wrote fine, but every later `open` of those files failed EACCES with `stat`
still working. This explains `fileinfo` (created by an earlier run) failing
`open(O_RDWR|O_CREAT|O_TRUNC)` EACCES, cached `Compulsory/ios` files failing
`open(O_RDONLY)` EACCES, and fresh `ImageCache`/temp writes succeeding on the
new fd. Introduced with the fishhook FS hooks in `5d01c80`; surfaced at the
first hotfix save/read-back.

Fix (`fixed-1.135.1-bug033`):
- `dylib/vesper/new_bypass.m`: `orig_open`/`orig_openat`/`orig_fcntl` typed
  variadic; `stub_open`/`stub_openat` are variadic, pull `mode_t` with
  `va_arg(ap, int)` when `O_CREAT` is set, and forward as a variadic call;
  `stub_fcntl` is variadic and forwards the third arg through `va_arg`.
- `dylib/vesper/new_bypass.m`: `diag_heal_owner_mode()` repairs files already
  damaged by prior builds: on `EACCES` for a regular file inside the app
  container (`NSHomeDirectory()` prefix) whose owner bits lack the requested
  read/write access, `chmod` adds `S_IRUSR|S_IWUSR`, retries the open once,
  and logs `open repair path=... flags=... oldmode=... newmode=... chmod=...`.
  `bs_diag_init` captures the home prefix and resolves raw `chmod`.
- BUG-032 diagnostics stay in place; the fix build's `Diag` log will show
  repair lines if damaged files were present.
- One variable: variadic hook ABI correctness plus healing of files mangled
  by the old hook.

Status: FIXED-UNVERIFIED (CI and device pending).

Lesson: a fishhook replacement for a variadic libc function on arm64 must be
variadic itself, and its saved original must be typed variadic so the
forwarded call puts arguments in the stack slots the real function reads.

Build record: commit `32c59a3` on `feat/injector-scaffold`; CI run
`51819334206` green (payload job 1m36s, IPA job 1m51s); no warnings from
`new_bypass.m`; `verify_ipa.py --deep --clean-copy --payload-name
libFFRuntime.dylib` 29/29; undefined symbols system libraries only.
Release `fixed-1.135.1-bug033` asset `FreeFire-BlackSword-1.135.1.ipa`,
size 626146470 bytes, sha256
`edb04e4a5945a9227b7db8a8e8f9988d13a77e709d259233709dccbdaec288fe`.

Dated addendum (2026-12-25, device verified): user installed
`fixed-1.135.1-bug033` on iPhone13,2 / iOS 27.2.1; the login hotfix
completes and the game reaches the login/account screen. BUG-033 is FIXED on
device.

---

## BUG-034 - game UI unclickable while the menu is closed: overlay window hit-tests to itself (`fixed-1.135.1-bug033`)

Date: 2026-12-25

Manifest (user, iPhone13,2 / iOS 27.2.1): on `fixed-1.135.1-bug033` the
hotfix works and the game loads to the login/account screen, but the game
does not respond to any touch - tapping "create account" and the rest of the
game UI does nothing. The circle icon and the ImGui menu still open and
respond to touches.

Dated addendum to BUG-030 / BUG-031 (entries kept, append-only): the claim
that game UI taps worked after the BUG-030 fix was not true for the game
screen under the overlay. BUG-030 re-enabled the overlay host but only
vetoed the passthrough in the root view's `hitTest:`; the overlay `UIWindow`
itself still hit-tested to itself whenever no subview was hit, so the game
window underneath never received the touch. This stayed hidden while
BUG-031/032 died at the hotfix dialog and `Fix Login` hid only the Metal
view (the overlay window stayed up); it became the blocker now that BUG-033
lets the game reach the login UI.

Evidence (`dylib/vesper/Esp/LoadView.mm` at `32c59a3`):
1. `BSOverlayWindow` is a separate `UIWindow` at `windowLevel = 10000010`
   with `rootViewController.view = BSPassthroughView`.
2. `BSPassthroughView -hitTest:withEvent:` returns nil when the hit is the
   view itself, but `UIView`'s default hit-test then falls back to returning
   the window (`hit == self`). `BSOverlayWindow` did not override
   `hitTest:withEvent:`.
3. With the menu closed, `self.view.userInteractionEnabled = NO` on the
   MTKView; the icon covers only its 50x50 frame; every other point on the
   screen hit-tests to the overlay window and is swallowed. With the menu
   open the MTKView is interactive and gets the touches (menu works).
4. The 3-finger toggle still fires because it is hooked on
   `UIWindow sendEvent:` for all windows; the extra feature buttons
   (underground/blamyban/telekill/ninja/ghost) are added to the game's
   `keyWindow`, not to the overlay window.

Root cause: the overlay window had no window-level hit-test veto, so the
window itself absorbed every touch outside the icon/menu instead of passing
it to the game window below.

Fix (`fixed-1.135.1-bug034`):
- `dylib/vesper/Esp/LoadView.mm`: `BSOverlayWindow` overrides
  `hitTest:withEvent:`: when `[super hitTest:]` returns the window itself or
  the root passthrough view, return nil; otherwise return the hit view. Icon
  and open-menu hits still resolve to their views; everything else returns
  nil and UIKit routes the touch to the game window underneath. The
  `BSPassthroughView` veto stays as defence in depth.
- One variable: window-level touch passthrough only.

Status: FIXED-UNVERIFIED (CI and device pending).

Lesson: a passthrough overlay must veto the hit in the overlay window's
`hitTest:withEvent:`, not only in its root view; `UIWindow` is itself the
fallback hit-tested view and will swallow touches meant for windows below.

Build record: commit `d06e1ff` on `feat/injector-scaffold`; CI run
`51823212116` green (payload job 12m10s, IPA job 1m34s); no warnings from
`LoadView.mm`; `verify_ipa.py --deep --clean-copy --payload-name
libFFRuntime.dylib` 29/29; undefined symbols system libraries only.
Release `fixed-1.135.1-bug034` asset `FreeFire-BlackSword-1.135.1.ipa`,
size 626146516 bytes, sha256
`36f1a032298cc88a86225ae0060a3432fcf4b769f553d0c8477cf51d2357e03f`.

Dated addendum (2026-12-25, device verified): user installed
`fixed-1.135.1-bug034` on iPhone13,2 / iOS 27.2.1; the game now responds to
touches with the circle menu closed. BUG-034 is FIXED on device. At login on
this build the account was immediately banned with reason `used modifier`
before any cheat was used; that is tracked as BUG-035.

---

## BUG-035 - instant login ban ("used modifier") on `fixed-1.135.1-bug034`: FairGuard hash and GOT-prologue detection

Date: 2026-12-25

Manifest (user, iPhone13,2 / iOS 27.2.1): on `fixed-1.135.1-bug034` the
game reaches the login screen and touches work, but the account is instantly
banned at login with reason `used modifier` before any cheat is used.

Evidence and analysis:
- Free Fire 1.135.1 carries FairGuard natively inside UnityFramework.
  `used modifier` is the local/serverside outcome of a FairGuard report
  (`dataReportIosPv/create` + `CheckHackBehavior`), not proof that a cheat
  feature ran.
- Hash trigger: FairGuard reports `h` = SHA-256 of the UnityFramework
  `__TEXT` slice (length `0xb08c000` = 185,122,816 bytes). The previous
  `CC_MD5`/`CC_SHA1`/`CC_SHA256` hooks returned the whole clean file digest
  for any Mach-O buffer in the 100-260 MB / 80-120 KB ranges. A
  `0xb08c000`-byte `__TEXT` hash therefore got the whole-file digest instead
  of the clean `__TEXT` digest, so the client reported a tampered hash at
  login.
- GOT-prologue trigger: FairGuard's checker at `0x9289ac4` flags a GOT target
  whose first byte is `0xE8`/`0xE9` (or `0x68 ... 0xC3` / `0xB8 ... FF E0`).
  In fn2 at `0x926d3c0` it checks the `method_getImplementation` slot
  (`0xb08e578`, file offset `0xb08e578` in the clean UnityFramework); the replacement stub began with
  `adrp x8` (`e8 1f 00 f0`), tripping the pattern and setting flag `0x400`.
- ARM64 VM reproduction on the built dylibs: bug-034 fn1 clean, fn2 =
  `0x400` (only `method_getImplementation` flagged); bug-035 fn1 clean, fn2
  clean; 62/62 rebound stubs scanned with zero flagged prologues.

Root cause: two independent FairGuard detections on the tampered client -
wrong `__TEXT` length-to-digest mapping in the hash hooks, and an x86-hook
pattern match on the `method_getImplementation` stub prologue.

Fix (`fixed-1.135.1-bug035`):
- `dylib/vesper/new_bypass.m`: hash spoof now discriminates by exact length
  and Mach-O magic. `0xb08c000` -> clean UF `__TEXT` MD5/SHA1/SHA256;
  `207300128`/`203728480` -> clean UF whole-file digests; `0x8000` -> clean
  launcher `__TEXT` digests; `88560`/`69056` -> clean launcher whole-file
  digests. Other buffers fall through to the real `CC_*` function.
- `dylib/vesper/new_bypass.m`: top-level asm thunks (`nop; b _stub_*`) for
  `_dyld_register_func_for_add_image`, `_dyld_register_func_for_remove_image`,
  `method_getImplementation`, `class_getMethodImplementation`; rebind table
  points those four symbols at the thunks.
- `dylib/vesper/new_bypass.m`, `ImGuiDrawView.mm`, `new_bypass.h`: BUG-032
  diagnostic logger and Diag tab removed; rebuilt from pre-BUG-032 baseline
  `31a46c3` with BUG-033 variadic fix and owner-mode heal kept. Diagnostic-only
  `write`/`mkdir`/`rmdir`/`rename`/`unlink` hooks dropped (rebind table 62
  entries). No diag references remain.
- One variable: anti-cheat hash/prologue remediation and diagnostic-surface
  removal only.

Status: FIXED-UNVERIFIED (CI green, device pending).

Lesson: a length-range hash spoof is not a hash spoof; the exact slice length
and the exact pristine digest must match, and every GOT replacement prologue
must survive FairGuard's byte-pattern scan (`0xE8`-starting ARM64 `adrp`
encodings included).

Build record: commit `e023a4f` on `feat/injector-scaffold`; CI run
`51840102012` green (payload job 1m26s, IPA job 1m45s); no warnings from
`new_bypass.m`; `verify_ipa.py --deep --clean-copy --payload-name
libFFRuntime.dylib` 29/29; undefined symbols system libraries only. Clean
container digests recomputed from the IPA and matched the payload constants:
UF `__TEXT` sha256 `b0858c22c0e8187d67e5e2988ba9fdc0d45ca815a4c31bd432d873b0c0c8a08a`,
launcher `__TEXT` sha256 `4cae2622437cd12d8b0c7b958d38c74d9c9041f4f9bcd09bd1810605d930858b`.
Release `fixed-1.135.1-bug035` asset `FreeFire-BlackSword-1.135.1.ipa`,
size 626138630 bytes, sha256
`70b97b0cdd53533262185646f96bdbe43849af059ce6b17c7f6c9a3912954f0f`.

## BUG-036 - banned guest identity survives reinstall; in-menu Reset Guest is a dead stub (`reset-guest-1.135.1` one-shot tool)

Manifest (2026-12-25): after installing the BUG-035 build and choosing Guest
login, the client still signs in with the old guest ID, which is banned
("used modifier"). Deleting and reinstalling the app does not clear it, so a
fresh guest account cannot be created. The "Reset Guest" checkbox in the
payload menu does nothing.

Evidence:
- `dylib/vesper/ImGuiDrawView.mm:152-158`: `rsttk` is checked by `Guest()`,
  but both branches return `true`; the checkbox at line 1526 toggles a value
  that changes nothing. `dylib/vesper/Esp/ImGuiDrawView.h:98` declares
  `- (void)resetGuest:(BOOL)enable;` with no implementation in the tree.
- UnityFramework 1.135.1 (clean) stores the guest credentials in the iOS
  Keychain through the BeeTalk SDK (`BTKeychainService`, service `@""` for
  the standard entries): account names `kGuestAccountUid`,
  `kGuestAccountPassword`, `kGuestAccountGroupUid`,
  `kGuestAccountGroupPassword`, plus `...Sandbox` variants. The access group
  comes from `+[BTSessionGuest accessGroup]`, which reads `AppGroup` from
  Info.plist (`group.freefire`); the launcher entitlements carry a
  production `application-identifier` and no `keychain-access-groups`.
- Keychain items outlive app deletion under the same signing identity, so
  reinstalling the same bundle ID presents the same guest UID.
- Environment branch: `+[BTSessionGuest uidIdentifer]` at `0x9b09178`,
  `uidGroupIdentifer` `0x9b09200`, `passwordIdentifier` `0x9b09288`,
  `passwordGroupIdentifier` `0x9b09310` check
  `[[BTUtility appParameters] objectForKeyedSubscript:@"env"]
  isEqualToString:@"production"` and otherwise select the `...Sandbox`
  names. `env` comes from the global `BTUtility currentEnvType`
  (`0xbf91830`), set to `@"production"` only when it equals 1
  (`0x9b124a8`-`0x9b124d4`); early in launch it is still unset.
- `+[BTSessionGuest removeGuestAccount]` (`0x9b08494`) deletes only the
  names selected by the current `env`, and `+[BeeTalk resetGuest]`
  (`0x9ab9428`) ends with a tail call to it. A reset that runs before the
  SDK sets `env` would leave the production entries behind.

Fix (`reset-guest-1.135.1` pre-release, one-shot):
- `dylib/vesper/guest_reset.m` + `guest_reset.h` (new): a watcher thread
  polls `objc_lookUpClass` for `BeeTalk`, `BTSessionGuest` and
  `BTKeychainService` (1200 x 50 ms); once present it dispatches to the main
  queue. The main pass calls `+[BeeTalk resetGuest]` and
  `+[BTSessionGuest removeGuestAccount]`, then wipes every production and
  sandbox account name directly through `+[BTKeychainService
  sharedInstance]` (`passwordForService:account:accessGroup:` and
  `deletePasswordForService:account:accessGroup:` plus the no-group
  variants, for both standard and `group.freefire`) and both the standard
  and app-group `NSUserDefaults` suites. It reads every entry back, retries
  the direct wipe up to 2 more times (800 ms apart) if anything remains or
  `+[BTSessionGuest guestLoginExisted]` / `+[BeeTalk hasGuestAccount]` is
  still true, writes `bs.guestReset.done.v1` to `NSUserDefaults` only on a
  clean pass, and shows a `UIAlertController` (window level 10000020) with
  "Guest Reset Complete" / "Guest Reset FAILED" and the before/after counts
  (`production=%d sandbox=%d`).
- `dylib/vesper/Esp/LoadView.mm`: under `#ifdef GUEST_RESET` the
  `initialize` constructor calls `bs_guest_reset_start()` after
  `bsr_runtime_init()` and `bs_install_three_finger_tap()`.
- `dylib/vesper/Makefile`: `ifeq ($(GUEST_RESET),1)` appends `guest_reset.m`
  and `-DGUEST_RESET=1`.
- `.github/workflows/build-ff-ipa.yml`: `guest_reset` boolean
  workflow_dispatch input (`default: false`); output IPA is named
  `FreeFire-ResetGuest-1.135.1.ipa` when true. With no input, or on push,
  the normal BUG-035 IPA is built unchanged.
- One variable: guest reset only. No change to `new_bypass.m`.

Verification (CI + artifact inspection):
- CI run `51845528762` (`guest_reset=true`, commit `aa55080`) green;
  `guest_reset.m` compiled arm64 with no warnings from it; `verify_ipa.py
  --deep --clean-copy --payload-name libFFRuntime.dylib` 29/29; artifact
  `FreeFire-ResetGuest-1.135.1.ipa` 626144540 bytes, sha256
  `00d7399904edbd58253ea6256c16461adde5c09291dddf3c72f51a9cc25c10c1`.
- Dylib wiring on the downloaded `BlackSword.dylib` (4318336 bytes):
  `__mod_init_func` ctor `0x28cc8` calls `0x8abb8` at `0x28d30` after
  `0x10260` and `0x8c2b0`; `0x8abb8` is `bs_guest_reset_start` (loads the
  marker CFString `0x131bc0`, `standardUserDefaults` + `boolForKey:`,
  returns when set, else `pthread_create(&th, NULL, 0x8ac40, NULL)` +
  `pthread_detach`); `0x8ac40` polls the three classes and dispatches to
  main. All guest CFStrings (`kGuestAccount*`, "Guest Reset Complete",
  "Guest Reset FAILED", the before/after message) and selector strings
  (`resetGuest`, `removeGuestAccount`, `guestLoginExisted`,
  `hasGuestAccount`, keychain get/delete selectors) are referenced from the
  reset code.
- Non-reset variant re-confirmed on the same commit: CI run `51847394619`
  (workflow_dispatch with default `guest_reset=false`) green.
- Release: pre-release `reset-guest-1.135.1` on commit `aa55080`, asset
  `FreeFire-ResetGuest-1.135.1.ipa`. `fixed-1.135.1-bug035` stays Latest.

Status: FIXED-UNVERIFIED (CI-verified, device pending).

Usage: install the reset IPA the same way/signing identity as the current
build; open Free Fire once and wait for the alert; note the before/after
counts; tap OK; force-close; install `fixed-1.135.1-bug035` over it; log in
as Guest and expect a new UID. If the alert says FAILED, open the reset
build again (the marker is only set on a clean pass) and report the counts.

Lesson: local guest credentials live in the Keychain under the signing
identity, not in the app container, so reinstalling does not reset them; a
reset must cover both env-specific account-name sets and verify by read-back
rather than trusting a single SDK call; a UI checkbox whose handler is
unimplemented is not a feature.

# RESOURCES — everything this project is built on

Every donor, source, tool and document the work relies on. If a future agent
needs context for a mechanism (sandbox escape, ipc decode, offsets, VM
layout), start here — each entry says **what it was used for**.

## Exploit donors (code we borrowed design or data from)

| Donor | Link | What we took |
|---|---|---|
| Z-main DSWUnity drop (base tree) | user-provided zip `Z-main-06a872b38eaf.zip` | The 17–26.0.1-proven Cofi engine: kernel exploit, provider, overlay, aim. All Z variants verified identical by md5. |
| KeepSword / lara (FFKRW 16.x) | user-provided zip `KeepSword-main-bd95107358e1.zip` (linked project: https://github.com/tttanh48-alt) | iOS 16 device-proven logic: sandbox escape via real `sandbox_extension_consume_file` + container-meta transplant (`lara/lara/kexploit/pe/sbx.m`), 16.x exception-port remote call + EXC_GUARD thread hijack (`lara/lara/kexploit/TaskRop/RemoteCall.m`, `utils.m` `task_self`), 16.x/A13+ thread offsets, exception-port verify + PAC'd port comparator (`nativestrip & 0x7FFFFFFFFF`), vm walk with `task_threads_next` (`task+0x58` on 16.x). |
| Dopamine2-roothide | https://github.com/gireevbatyr2-a11y/Dopamine-roothide (fork of mmishaal's Dopamine2-roothide) | iOS 15.x offset values (proc/p_fd/fd_ofiles/ucred/label layout), filedesc `fd_flags` usage, the philosophy that 15/16 need NO PPL/PSC bypass for data-only patches (`BaseBin/libjailbreak`). |
| iOS-KernelExternal (own research tree) | https://github.com/gireevbatyr2-a11y/iOS-KernelExternal | Kernelcache-verified offset profiles incl. the 20G75/A14 (iPhone 12, T8101) profile in `vendor/darksword/offsets.m`. |
| auto-darksword / SeeMirra | https://github.com/SeeMirra/auto-darksword | Verified DarkSword socket-bug applicability column per iOS band. |
| wh1te4ever | https://github.com/wh1te4ever | CVE-2021-30937 (iOS 15.0) tables used to seed 15.0/15.1 bands. |
| opa334 XPF | vendored snapshot in `Cofi/XPF/` (upstream ships in khanhduyokzz-sys/Z @ bcac0b9) | Kernel offset runtime resolution (XPF) + ChOma MachO parsing. Two-arg-era `xpf_start_with_kernel_path`. |
| kfd (felix-pb) | https://github.com/felix-pb/kfd | `dynamic_info.h` per-device/per-version struct offsets (incl. iPhone13,3 / iOS 16.6 `proc__p_fd__fd_ofiles = 0xF8` evidence for the 16.x band split). |
| Lrdsnow kfd_offsets | https://github.com/Lrdsnow/kfd_offsets | Cross-check table for kfd-style offsets. |
| in7egral ios-jailbreak-patchfinder64 | https://github.com/in7egral/ios-jailbreak-patchfinder64 | Patchfinder techniques reference. |
| Trigon | https://github.com/alfiecg24/Trigon | Jailbreak chain reference (offset handling patterns). |
| TrollStore | https://github.com/opa334/TrollStore (mirror seen: conchimlenmen12/trollstore) | Install path (TrollStore installs the IPA); CoreTrust signing-bypass knowledge; TrollStore-edition Filza donor for sandbox-extension behavior. |
| FilzaJailedDS | https://github.com/linxiang1208-netizen/FilzaJailedDS | Jailed-app sandbox escape reference. |
| new-darksword- fork | https://github.com/kvyy01391-sudo/new-darksword- | DarkSword fork comparison (what NOT to change). |
| darksword-agent | https://github.com/linxiang1208-netizen/darksword-agent | DarkSword agent/automation notes. |
| DSPloit | https://github.com/tosoonmulu123-ui/DSPloit | lara-based external with `lara/kexploit/pe/sbx.m` (same donor design as KeepSword). |
| Polaris / Rein / maaaba / makemenu2 | https://github.com/Y4s7cyzyfm-png/Polaris · https://github.com/Y4s7cyzyfm-png/Rein · https://github.com/Y4s7cyzyfm-png/maaaba · https://github.com/conchimlenmen12/makemenu2 | Community menu/overlay implementations (UI patterns only; kernel paths in these forks were rejected — see BUGJOURNAL). |
| w0lfsword (Devpost) | https://devpost.com/software/w0lfsword | Public description of the DarkSword-style external approach. |
| deepwiki: DarkSword supported targets | https://deepwiki.com/jianbuzhai698-ui/ios/1.2-supported-targets:-ios-versions-and-apple-silicon-chips | Version/chip support matrix for DarkSword. |
| 95yd5qz4fb-gif/-exte (branch `Good`) | https://github.com/95yd5qz4fb-gif/-exte/tree/Good | fix23 donor for the silent-aim writer thread (fire-window burst, per-write direction refresh), `aimPos` head/neck/chest bone selection, and the trigger-mode feature set. |

## Kernel sources (ground truth for every offset argument)

- **xnu-7195 (iOS 14.x)** — for 15.0/15.1 proc layout roots. Apple opensource mirrors (e.g. https://github.com/apple-oss-distributions/xnu tag `xnu-7195.*`).
- **xnu-8019 (iOS 15.x/16.x family)** — local snapshot at `/tmp/xnutrees/xnu-xnu-8019.80.24` during development (re-download via Apple opensource distribution tags when needed).
- **xnu-8796 (iOS 16.6, Darwin 22.6)** — THE reference for the 16.x band. Key reads:
  - `osfmk/mach/arm/vm_param.h` — kernel VA window (VM_MIN/VM_MAX, LARGE_MEMORY split) → fix5 hard rule.
  - `osfmk/kern/lock_mtx.h` + `kern/lockc.c` — mutex struct size/validity (fix15 park logic).
  - `osfmk/ipc/ipc_entry.c` / `ipc_table.c` / `ipc_space.h` — `kalloc_array_decode` table encoding, `IE_BITS_RO`, entries grow-from-front rule → fix11 table decode.
  - `osfmk/arm64/copyio.c` `copy_validate` — why addresses outside `[VM_MIN, 0xFFFFFFFBFFFFFFFF]` panic.
  - `bsd/sys/proc_internal.h` — proc struct (p_pid 0x60, p_fd 0xD0/0xD8/0xE0 per band, p_ucred).
- **Offset math helper**: a clang-based offsetof dumper compiled the three xnu trees to produce authoritative struct offsets (see BUGJOURNAL BUG-016 for the method and its pitfalls).

## Tools & infrastructure

| Tool | Purpose |
|---|---|
| `ldid` | Fake-sign the IPA in CI (https://github.com/ProcursusTeam/ldid). |
| `ipsw` (blacktop) | IPSW/kernelcache extraction for offset verification — https://github.com/blacktop/ipsw. Downloads run on the user's machine, never in the sandbox. |
| AppleDB / ipsw.me | Firmware URL lookup for kernelcache pulls (https://appledb.dev, https://ipsw.me). |
| `tools/kcverify/` (this repo) | Our own pipeline: `extract_ipa_uuids.py` (fat-slice LC_UUID extraction), `verify_checklist.py`, `offsets_checklist.md`, `kcverify.sh` — every shipped band/profile must be checked here. |
| Xcode + xcodebuild on CI runner | macOS runner builds `libxpf.dylib` (arm64+arm64e) and the Cofi app; see `.github/workflows/build.yml`. |
| entitlements donor | lara `Config/lara.entitlements` — `platform-application` + `com.apple.security.exception.iokit-user-client-class` (IOSurfaceRoot, IOSurfaceRootUserClient, AGX*) — required for PurpleGfxMem/IOSurface on 16.x (fix10). |

## Internal documents (read in this order)

1. `AGENTS.md` — current state, hard rules, fix notes (the resume protocol).
2. `HISTORY.md` — full chronicle: prehistory, one section per fix, release table with shipped IPA LC_UUIDs.
3. `docs/BUGJOURNAL.md` — every failure (BUG-001…), manifest → evidence → root cause → fix → status → lesson.
4. `HANDOFF.md` — the original Z-main author's handoff (historical; offset tables there are 17+ era).

## Rules of engagement for future agents

- **No PPL/PSC bypass in this codebase** — DarkSword is data-only on every supported version. If a 15/16 task seems to need PPL, the task is wrong (see AGENTS.md hard rules).
- **Never trust a guessed offset** — verify against a real kernelcache via `tools/kcverify/` before shipping, or annotate as FIXED-UNVERIFIED in the journal.
- **One `;`-terminated assignment per line in `offsets.m`** — `//` runs swallow everything after them (BUG-018/BUG-020 class).
- **Log every hop**: provider/attach/activation code must `log_user` each resolution step — invisible failures cost a whole device round-trip to diagnose (fix12 lesson).

- `Tranduc1124/Minhduchehe` — FF external with a **separate `-hud` process**
  (`HUDApp.mm`: `HUDMainApplication`, `BKSHIDEventRegisterEventCallback`,
  `AXEventRepresentation`, `TSEventFetcher` re-inject) and `DSMemory.m`
  (DarkSword `vm_map_remote_page`). Silent: HitObjectInfo 0xDC8/0xDD0,
  origin +0x4C, direction +0x40 normalized, 2 writes/iter, no camera.
- `dungleioshax-droid/DarkLQ` commit `2e936e4f` — SpringBoard remote
  `WKWebView` overlay (`RemoteWebViewOverlay.m`) + local WebSocket server:
  full-screen ESP webview `interactive:NO`, menu webview `interactive:YES`
  hidden until opened, small FAB webview. Lesson: remove blocking
  `scrollView` work from the main thread and lay the window out before
  attaching the overlay.

- `https://github.com/okphong582-png/33e/tree/codex/mizze-kernel-mk211` —
  "Mizze" FF toolbox (TrollStore IPA, in-game injection). Audited 2026-12-07
  for BUG-058: AntiDetectEngine.mm layers 8–17 (FS/vm/dladdr/hash/NSURLSession
  hooks) only apply to injected dylibs; Layer12 kernel CS patch is a stub;
  masquerade names CoreSpeechKit/libsubsystem/iOSViet. Confirmed the game-side
  dyld-image enumeration threat model; no code adopted (external kernel-rw).
- `https://github.com/okphong582-png/33e/tree/codex/ffvn-kernel-tipa` —
  lara-based FF VN kernel TIPA (same DarkSword exploit family as ours;
  offsets/profiles: kernel-profile.json, ffvn-profile-parity.json). Audited
  2026-12-07; no new offsets needed for our bands; kept as donor reference.

- `https://github.com/gireevbatyr2-a11y/files-archive` (release `v1`) —
  `FreeFire.zip` (iOS bundle, 1.132.x) + `Documents.zip`. Source for the ESP
  weapon tables (fix81): `resources.assets` carries `WeaponTable` (binary),
  `WorkshopIconLibrary` (CSV: `IconImg` -> `IconKey`) and the `loc_id` key list
  whose line order matches `loc_en` / `loc_ru` values. Weapon HUD icons live in
  the `weapon_hud` UI atlas inside the encrypted `contentcache` bundles (UnityCN
  `CAB-` format; `UnityPy` `brute_force_key` against `global-metadata.dat`
  returns None), so the shipped `weapon_icons.ttf` silhouettes stay the glyph
  source and the game data supplies id -> icon/name.

## Weapon icon art — what is reachable and what is not (2026-12-13, fix82)

- `tools/weaponfont/weapon_icons.ttf` is the **csgo_icons** font shipped by
  OpenBrMods (family name `csgo_icons`, 117 usable glyphs at `U+E000..`).
  It is a CS:GO silhouette set, not Free Fire art — that is why two FF weapons
  can only differ by class unless the real icons are extracted.
- Free Fire's own `Icon_HUD_*` / `Icon_weapon_*` sprites live in
  `Documents/contentcache/**.bundle` files that are **ArchiveStorage-encrypted
  UnityFS** (`UnityPy` raises "The BundleFile is encrypted, but no key was
  provided"). 221 of the 292 bundles in the shipped `Documents.zip` parse
  without a key; the UI atlases are among the encrypted 152.
- Key search (both negative, keep for the next attempt):
  `UnityPy.helpers.ArchiveStorageManager.brute_force_key` over
  `Data/Managed/Metadata/global-metadata.dat` with `\w{16}` → None; every
  printable-ASCII 16-byte window in that metadata (3,984,668 unique) → None;
  every printable window in `Frameworks/UnityFramework.framework/UnityFramework`
  (960,906 unique) → None; 37k hex-32 strings → None. So the AES key is a
  binary blob (or derived), not a printable string in the shipped files.
- With the key (memory dump of the running game is the practical source), the
  font can be rebuilt as a colour `sbix` font — one glyph per weapon — and
  `families.tsv`/`grenades.tsv` stay the mapping layer.
- Donor icon/asset sources checked: `90xExe/FreeFireAllIconBy90x` (28k PNGs,
  cosmetic item ids only, no base weapon HUD icons), `fakestarexx/FFItems`
  (`itemData.json`, cosmetics only), `lucky-craftland-ff/Editor_Craftland`
  (`js/iconos.js` lists sprite *names* only, no URLs).

- `tools/weapondata/gen_icon_atlas.py` + `tools/weaponicons/` — weapon icons
  rasterised from Free Fire's own `1P_PW_*` meshes (UnityPy `Mesh.export()` +
  orthographic z-buffer). Replaces the csgo_icons font for weapon icons.

## 2026-12-13 — OB55 recoil donors (no-recoil flag + slider)

- `https://github.com/kgzgxkhdk-commits/silenttipa` — OB55 iOS port. THE
  reference for no-recoil: `esp/drawing_view/offset.h` `kWeaponNoRecoilFlag
  0x548` (bool `HBIBDMMOOOK.NBLAHOMKIBK`), `kWeaponFireComponent 0x80`,
  `kWeaponTangentTheta 0x18`, `kWeaponGunFeelProfile 0x4A0`, and the
  `RecoilControl` 0..100 slider formula `0.0174825 * (1 - control/100)`.
  Its commits `6ceb507` (port flag), `f5b86df` (bool->float attempt) and
  `5504482` (revert) settle the type as **bool, cleared to false**.
  Profile extras (`kWeaponEnableRecoil 0x214`, `EnableVisualRecoil 0x215`,
  `EnableFireMoveCurve 0x216`, `EnableLegacyCameraShake 0x217`,
  `EnableSpread 0x21A`) match our `WeaponGunFeelProfileData` dump exactly.
- `https://github.com/kgzgxkhdk-commits/Starbacks` — same codebase family
  (aimlock/camera/position exploits), no recoil chain of its own.
- `https://github.com/kgzgxkhdk-commits/Safe` — older HUD/AntibanCleaner
  build, no recoil chain.

## Pull / magnet donors (2026-12-14)

- `LegiteriumZ/OpenBrMods` — `example_win32_directx11/EspLines/Exploits/Others/PullEnemy.cpp`.
  Projection-onto-fire-line variant, 5 m clamp, restore on release.
- `minhhai1356tq-sudo/dllexe` — `EspLines/Exploits/Exploit/EnemyPull360.cpp`.
  Lock-once + force thread + `PullHeightOffset`.
- `minhhai1356tq-sudo/builld-dll` — `Cheat/EnemyPull360.cpp`.
- `minhhai1356tq-sudo/builld-dll` — `Cheat/DownPlayer.cpp` + `DownPlayer.hpp`
  (2026-12-15): the DownPlayer feature ported in fix157. Holds the root 0.45 m
  below the position captured when the target was picked, restores on release.
  Modern transform resolver (`index * 0x30 + list`), two offset generations.
- `tchungctee/AotForms` — `AotForms/pull360.cs`. C# il2cpp variant of the same.

## 2026-12-17 silent-aim donors (surveyed for the OB56 shot path)

| repo / branch | what it is | silent-aim mechanism |
|---|---|---|
| `LegiteriumZ/OpenBrMods` (main, PC) | external ESP for Free Fire PC | `EspLines/BrutalSilent/BrutalSilent.cpp`: gate on local fire flag `sAim1 0x58C`, read bullet track `sAim2 0x9D0`, write direction at `+0x2C` while firing. Data-only, same class as our ray writes. |
| `okphong582-png/33e` — `codex/ffvn-kernel-tipa` (`dylib source no key/esp/Core/SilentAim.mm`) | **injected dylib** into FF | swaps the IL2CPP class vtable slot (`0x138 + slot*16`; handler slot 17, modifier slot 11) with `__atomic_compare_exchange_n`, then `RedirectModifier` calls the original and rewrites the `ref Vector3 direction` before the raycast. True silent aim, camera untouched — but requires code inside FF. |
| `33e` `codex/mizze-kernel-mk211`, `codex/ffvn-kernel-tipa`, `codex/mizze-trollfools-toggle`, `codex/menu-bytes`, `codex/fc-mobile`, `codex/ff-dylib-no-key`, `codex/android-viet`, `codex/hoangha-*`, `build/*` | same engine family (Mizze), dylib/TrollFools builds | same vtable-slot approach; `VirtualHookRegistry` + `SilentAimDirection` helpers. |
| `Tranduc1124/Minhduchehe` (main + `safe`, `fix/stamp`, `build/aimbot-maintenance`) | external kernel-rw app | writes `Player+0xDC8` "HitObjectInfo" (`+0x28` point, `+0x4C` origin, `+0x40` dir). **0xDC8 is a uint in OB56** — the offset is from an older build and does not apply to 1.135.1. |
| `hoang-nam-dev12/askldn-jlasnd`, `hoang-nam-dev12/asdhkbahkbsdasgjkbd` | same app shell as Minhduchehe | "silent" there means a silent-audio keepalive; no silent aim. |

OB56 equivalents for an in-process route (dump-verified): the per-shot direction
modifier is `HFCAFDGAPDF.MJGFIIOFACL(ref Vector3 dir, float spread, float range)`
at `0x616309c`, vtable **slot 11**, overridden by `OIMHMHBKIHL.MJGFIIOFACL`
(`0x616d288`, same slot). The handler object holds the aim-info at `+0x28`, with
direction `+0x40` and origin `+0x4C`.

## Down Player / Down Enemy donors (survey 2026-12-19)

Every FF external we could find implements "down" the same way — lower the
pawn's ROOT BONE world Y and hold it, write the captured Y back on release.
None of them touch the entity transform or the CharacterController.

| repo / path | target | value | cadence |
|---|---|---|---|
| `minhhai1356tq-sudo/builld-dll` `Cheat/DownPlayer.cpp` | `Bones::Root` → `+8`→`+8`→`+0x20`, write Vector3 at entry | 0.45 | 6 ms, fire window only, closest target in FOV |
| `LibraOnTop/Free-Fire-External-Cheat-Source` `EspLines/Exploits/Exploit/DownPlayer.cpp` | same chain, position at `+0x80` | 0.45 | fire window only |
| `pedrivv/Na` `Exploits/DownPlayer.cpp` | same chain, `+0x80` | 0.06 | 1 ms, fire window |
| `Sohibaidaoui/method-c-` `DownPlayer.cpp` | root matrix `+0x60`, freeze + re-write loop | 0.9 | 1 ms hold, 20×10 ms restore |
| `LegiteriumZ/OpenBrMods` `EspLines/Exploits/Others/DownPlayer.*` | root bone (hpp only) | — | — |
| NoryxEngine OB55 (`docs/REVERSE-noryx-engine-ob55.md`) | `lp + 0x60` world position, DE on entity transform | 0.9 | 1 ms |

OB56 mapping: `Player + 0x748` (`Player.RootTF()`, `ITransformNode`) → `+0x10`
(`Transform`) → `TransformAccess(+0x38)` → `TransformData(+0x18)` +
`sizeof(TMatrix) * index`, Y at `entry + 4`.

## `cristiancordova1207` — full account survey (2026-12-19)

47 repos, 21 with releases. Only two are Free Fire related:
`Coreus-CHT-Free-Fire-External` and `Coreus-CHT-Free-Fire-Internal`
(`v1.0.0`, ~663 KB `.exe` each).

Both are **.NET assemblies and UI mockups only** — "simulación visual de un
panel (solo interfaz)". No `GameAssembly` / `il2cpp` / offset / memory strings;
the only interop strings are WinForms (`ToolStripDropDown`, `add_KeyDown`).
There is no down/underground implementation in them to port.

What the internal mockup's menu does tell us is the *feature set* their real
product advertises:

```
KeyBinds|k:Speed Lite|s:Speed:0:10:0|k:Invisible|k:Fly Hack X40|
s:Xiao Alt (m):0:1000:580:2|k:No Gravity Fly|k:Down Player|k:Fake Damage
```

i.e. their down is driven by **No Gravity + altitude** (`Xiao Alt (m)`), not by a
collision-aware teleport. That matches the OB55 engine dump
(`docs/REVERSE-noryx-engine-ob55.md`): DP writes a plain `Vector3` world
position on the player object (`lp + 0x60`), not the entity transform.

## Android / PC (BlueStacks) FF donors — down / fly / underground (2026-12-19)

| repo / path | what it does | offsets |
|---|---|---|
| `Sohibaidaoui/PROJECT4` `NX NO GRAVITY FLY.cs` | fly by writing the **movement component** position, never the transform | `Player+0x124C` moveComp, `+0x20` Vector3 position, `+0x2C` vSpeed, `Player+0x150` isGrounded |
| `Sohibaidaoui/PROJECT4` `NxUnderGroundKill.cs` | underground: root bone matrix, `-0.9`, 50 writes then freeze | `Bones.Root` → `+8`→`+8`→`+0x20`, `+0x60` |
| `Sohibaidaoui/PROJECT4` `DownPlayer.cs` | same, plus enemy lock at `-1.7` | same |
| `Sohibaidaoui/PROJECT4` `Offsets.cs` | `MatrixPosition 0x60`, `TransformIndex 0x24`, `MatrixList 0x18`, `BoneRoot 0x4B0` | — |
| `LegiteriumZ/OpenBrMods` `NoGravityFly.cpp` | same moveComp pattern, `isGrounded` cleared on Player | `Offsets::MovementComponent`, `Position`, `VSpeed`, `IsGrounded` |
| `LegiteriumZ/OpenBrMods` `UnderCam.cpp`, `TeleportMark.cpp` | camera/teleport helpers | — |
| `ac3ss0r/GG-Script-Collection` `saved/garena free fire/*.lua.txt` | GameGuardian scripts (Android), 20 files, 1.54–1.68 | search/write by pattern, no static offsets |
| `Coreus-CHT-Free-Fire-Internal` (cristiancordova1207) | UI mockup only; menu lists `No Gravity Fly` + `Xiao Alt (m)` | — |

The common thread: **down/fly writes the movement-state position, not the transform**.

### Выбранный рабочий референс (2026-12-19)

`Anonymousyasin/ffmax-external` @ `44ccf66` (2026-12-18) — FF MAX Android
`armeabi-v7a` external (socket ESP + silent aim), самый свежий из найденных
проектов с реальным кодом. Актуальная цепочка игрока, view matrix, полный
`EPHYSXPOSE` enum и математика `get_position` с подъёмом по parent indices.
Разбор и сопоставление с OB56: `docs/DONOR-ffmax-external.md`.

## Второй проход поиска (2026-12-19, сортировка по updated)

Найдено помимо первого списка:

| репозиторий | что | дата |
|---|---|---|
| `JamesVAG/FreeFireTool` | **iOS**, Objective-C++, il2cpp runtime invoke (dylib), Aimbot.mm / ESPLayer.mm / Menu.mm; euler get/set через `invoke`, silent через хук fire-метода | 2026-12-17 |
| `jsjsjwieje658-spec/External_ESP_Free_Fire` | **iOS**, `docs/OFFSETS_1.132.1.md` — полный отчёт по OB55: цепочки Match/Player/камера, подтверждение `Transform` internals `0x38/0x40/0x18/0x20` | 2026-11-05 |
| `Aether-Frame-Creater/Free-Fire-Max-Mobile-Internal-Cheats` | Android internal, GOT-хуки + il2cpp resolver | 2026-12-10 |
| `Matrix-codes/FF_PC_GAME_CHEAT_SRC` | PC (BlueStacks), C#, только helper | 2026-12-11 |
| `pulse-cheats/Free-fire-dylib-mod-menu-` | iOS dylib, модули Aimbot/ESP | 2026-08-21 |
| `ngt1338-ship-it/ImguiIos` | iOS ImGui-оверлей | 2026-09-15 |
| `SalesProgramador/SalesXit-FreeFire` | C++ (Android/PC), 28 КБ | 2026-12-17 |

Полезное из `OFFSETS_1.132.1.md`: Unity `Transform` internals (`+0x38` hierarchy,
`+0x40` index, `+0x18` matrices, `+0x20` parent indices) стабильны между версиями —
это подтверждает, что запись в `transformData + 0x90` из ffmax-external применима
и к нашему билду.

## Доноры магнита и «отпускания» (поиск 2026-12-19)

| репозиторий | что даёт |
|---|---|
| `Anonymousyasin/ffmax-external` @ `44ccf66` | `AimMagnet (1) (1).h` — `UpdateAimMagnet`: проекция врага на луч камеры, запись в `transformData + 0x90` |
| `LegiteriumZ/OpenBrMods` | `EspLines/Exploits/Others/DownPlayer.cpp` — down через `matrixPtr + 0x60`, при выключении оригинальная позиция пишется обратно 20 раз по 10 мс (шаг «отпускания»); «Magnet Lite» → `PullEnemyBind` |
| `pedrivv/Na` | `Exploits/DownPlayer.cpp` — цепочка `root+0x8 → +0x8 → +0x20`, позиция `matrix + 0x80` |
| `pedrivv/dsfg` | тот же down-модуль в другой сборке |
| `minhhai1356tq-sudo/builld-dll` | `Cheat/DownPlayer.cpp`, `DownLocalPlayer.cpp`, `TeleportMark.cpp` |
| `LibraOnTop/Free-Fire-External-Cheat-Source` | `DownPlayer.cpp`, `DownLocalPlayer.cpp` |
| `Tanhh05/esp_ff`, `LDVQuang2306/TROLLTHEOS-FF`, `tttanh48-alt/luvdev-50m` | iOS-форки нашей же линии (`esp.mm`, `GameOffsets`, `kexploit/offsets`) |
| `K0986/OpenGl_Cpp_backend_dll` | `offsets.h` с `MainCameraTransform` |

Вывод по цели записи: у каждой сборки своё место — `+0x60`, `+0x80`, `+0x90`.
Общего «правильного» смещения нет, поэтому в нашей линии пишется матрица самого
узла (проверенный путь) плюс возврат сохранённой позиции.

### Обход сети аккаунтов (2026-12-19)

Первый круг: `Anonymousyasin`, `pedrivv`, `LegiteriumZ`, `minhhai1356tq-sudo`,
`LibraOnTop`, `khangpro2323`, `jsjsjwieje658-spec`, `JamesVAG`, `Tanhh05`,
`LDVQuang2306`, `tttanh48-alt`, `K0986`, `Aether-Frame-Creater`, `Fl0rk`.

Второй круг (подписки и подписчики первого): `xS3Cx`, `ADILOXFF`, `LLOS-Lord`,
`zerus2g`, `khanhduygithub`, `Rednick16`, `andrd3v`, `KMODs-dev`,
`WusThanhDieu`, `nkodder`, `dhmm1`, `bito444`, `Insanexd2`, `KhanhNguyen9872`,
`Legit-Hax-Team`, `SPEEDBOY19`, `DONI1610`, `TiackHoshino2009`.

Стоящее из второго круга:

| репозиторий | что |
|---|---|
| `jsjsjwieje658-spec/FF-NAPO-RE` | theos-проект NAPOESP, `Sources/FFOffsets.h` (23 КБ) + `docs/OFFSET_AUDIT_2026-12-18.md`; подтверждает `Player.MainCameraTransform 0x460`, `TransformNode.transform 0x10`, `MatchGame.m_CameraControllerManager 0xE0` |
| `LLOS-Lord/External_ESP` | форк iOS ESP (ObjC++) |
| `LLOS-Lord/ClearSword` | форк, 30 КБ |
| `Insanexd2/Kernel-Driver` | kernel driver C++ |
| `Legit-Hax-Team/OpenBrMods` | зеркало OpenBrMods |

Магнит как таковой есть только в двух местах: `ffmax-external` (`UpdateAimMagnet`)
и `OpenBrMods` (`PullEnemy.cpp`, порт BLAZE). Второй содержит правила,
которых не хватало: кламп 5 м по X/Z и фиксация высоты.

## Ссылки от 2026-12-19

| ссылка | что внутри | польза |
|---|---|---|
| `Legit-Hax-Team/Loader` | `legithax-loader.exe` + `version`, исходников нет | нет |
| `siambhau/FreeFireApi` | TypeScript REST API Free Fire: 34 эндпоинта (инфо игрока, JWT, бан-чек, гильдии, бинды, скины) | нет |
| `latexgold` (репозитории) | `StormMods_Build` (Android ESP, Java+JNI, Dobby/oxorany), `Krypt-KMP` (KernelSU-модуль mem reader), `rea` (форк 177 МБ) | только как память/чтение |
| `minhhai1356tq-sudo` | `Free-Fire-` (Windows ESP 1.9x: `offsets.h` с `FollowCamera 0x494`, `Camera 0x18`, `ViewMatrix 0xE8`), `builld-dll` (down/teleport) | чужие смещения, к магниту не относятся |
| `archive.tar.bz2` (`remote-ff-main`) | вендорный ImGui (244 файла, ничего игрового) | нет |

### archive.tar.bz2 (`remote-ff-main`) — разобрано 2026-12-19

Внутри не только ImGui: `examples/example_win32_directx11` — полный Windows-чит
(ESP lines, Chams, FakeLag, Auth, MinHook).

| файл | что даёт |
|---|---|
| `main.cpp` (`EnemyPullEnabledHeadV2`) | рабочий enemy pull: 400–600 мс, pull 0.30–0.69, lerp 0.40–0.69, Y×0.5, запись `Vector3` в `matrixValue + 0x80` / `+0x90`, возврат исходной позиции |
| `ESP LINES/Complementos.h` `GetPosition` | раскладка: `transform+0x8` → cachedPtr, `+0x24` индекс, `+0x20` → hierarchy, `hierarchy+0x18` матрицы, `+0x1C` родители |
| `ESP LINES/Offset.hpp` | чужая сборка FF: `Bones::Root 0x3D4`, `Head 0x3C0`, `sAim1 0x540`, `MainCameraTransform 0x24C` |
| `FakeLag/*` | WinDivert-лаг, к нашей линии не применим |

### Legit-Hax-Team/Loader — разобрано 2026-12-19

`legithax-loader.exe`, 32 149 504 байта, PE32+ x64, 6 секций, подпись версии
`LegitHax Loader 26.7.25`, компания `legithax`, `requireAdministrator`.
Это **Tauri** (Rust + WebView2) оболочка доставки, не сам чит.

- Команды: `prepare_tool`, `inject_tool`, `install_bluestacks`, `check_update`, `run_update`.
- Цель: BlueStacks 5 `HD-Player.exe` (пути `C:\Program Files\BlueStacks_nxt\HD-Player.exe` и др.).
- Ставит BlueStacks 5 при отсутствии, чинит ADB-порт 5555 (`ADB FIX.bat`).
- Инжект: `OpenProcess → VirtualAllocEx → WriteProcessMemory → CreateRemoteThread(LoadLibraryA)`.
- Грузит три файла со сверкой SHA-256:
  `Chams Menu.dll` `209f55945ea8285b289619455bf2bc606c5bb5e1cd296bd049e7bb8fad175e93`,
  `LegitHax Internal.dll` `86d75a38940afbe8de9705a6caa0741a581b96d97b27d9839c532d7be2178d3c`,
  `LegitHax Emulator Bypass.exe` `740909b63e29090327502922f1301a2a69ab7c7fe35a4e4deb8019844356fc20`.
- Самих DLL в репозитории нет — только загрузчик. Для iOS-линии неприменимо.

### XinoxExternalsrc (2026-12-19) — рабочий магнит

Внутренний Android-чит (JNI + Dobby), но раскладка трансформа совпадает с нашей.

| файл | что даёт |
|---|---|
| `app/src/main/jni/features/MagnetLock.h` | запись в `matrixList + index*0x30`, цель `camPos + fwd*2.0`, `lerp 0.5` за тик, возврат оригинала при отпускании |
| `app/src/main/jni/features/EnemyPull.h` | тот же адрес, но снап: `camPos + fwd*2.0`, `y - 0.3` |
| `app/src/main/jni/engine/Worker.h` | порядок вызова: `magnetLock.update()`, `enemyPull.update()` каждый тик, `stopMagnetAim()` при отпускании |
| `app/src/main/jni/game/Player.h` | `getHeadPosition`, `isFiring`, `isValidEnemy` |
| `app/src/main/jni/game/Offsets.h` | словарь игроков, `Bone_Root` |

Раскладка: `node+0x10 → transform`, `transform+0x10 → transObj`, `transObj+0x38 →
hierarchy`, `+0x40 → index`, `hierarchy+0x18 → list`. У нас `transform+0x8 →
cachedPtr`, `cachedPtr+0x38 → hierarchy`, `+0x24 → index` — та же схема, другой
младший формат.


### LDVQuang2306/XToolAI — https://github.com/LDVQuang2306/XToolAI

In-process iOS cheat framework (C/ObjC++): Dobby-хуки (`Hook/`, `5Toubun/`),
il2cpp-обход (`Il2cpp/`), Cocos/Unreal SDK, ESP-рендерер, MCP-сервер, Lua.
Не FreeFire-специфичен и к нашей внешней kernel-rw схеме неприменим напрямую
(у нас нет in-process инъекции), но полезен как справочник по обходу
il2cpp-классов и по архитектуре хуков. Проверено 2026-12-20.

## DownPlayer / PullEnemy (Downkill) — `no_krw_task_for_pid.zip`

- `no_krw_task_for_pid/sources/downplayer.mm` — порт OpenBrMods (PC)
  `DownPlayer.cpp` и `PullEnemy.cpp` (BLAZE): запись позиции корневой записи
  матрицы трансформа (`TransformData + 48*rootIndex`), переворот врага через
  `scale.y = -1`, магнит-проекция на линию огня ±5 м. Разбор и соответствие
  ob56 — `docs/DOWNKILL-ANALYSIS.md`.

## vudaiduong191-lang/dylib (2026-12-21)
https://github.com/vudaiduong191-lang/dylib — in-game Free Fire dylib (33e-git
export, Theos, TrollFools-style). Read for `esp/Core/GhostMode.mm`,
`esp/Core/GhostRemote.S`, `GhostRemoteLayout.h`. The only public ghost-mode
implementation we have: anchor captured at enable, outgoing move/axis packets
rewritten with the anchor, disable calls `SetPosition(anchor)` (returns the
player to the anchor). Installs by swapping IL2CPP method slots
(`class+0x198`) to its own RX shellcode page — needs code execution inside the
game, which our external kernel-rw transport does not have. We replicate the
semantics data-only through `Player.WaitForForceSync`.

## 2026-12-21 — реверс PC/Android-донаров (ghost)

Скачано из `releases/download/fix2/` этого репозитория.

- **ZYREX_LOADER_Bundle.zip** — Windows-лоадер (37 МБ) + `cimgui.dll` +
  `WinDivert.dll`/`WinDivert64.sys` (перехват пакетов) + `libs/libinjectEmulator.so`,
  `libs/lib_tx999.so`. Логики фич нет — оболочка/инжектор.
- **XinoxExternalsrc.zip** — полный исходник Android-экстернала (Java UI + JNI).
  Фичи: Aimbot, ESP, TeleKill, EnemyPull, MagnetLock, DownPlayer, SpeedHack,
  FOVChanger, NoRecoil. **Ghost/невидимости нет.** Телепорт =
  `mem.write(matList + index*0x30, pos)` (`game/Player.h`, `features/EnemyPull.h`) —
  тот же примитив, что наш `TransformEntrySetPosition`. Оффсеты в `game/Offsets.h`
  совпадают с нашими: `Player_AimInfo 0xE58`, `AimInfo_Direction 0x40`,
  `AimInfo_StartPosition 0x4C`, `Player_IsFiring 0x850`, `Player_HP 0x70`,
  `Player_IsDead 0x7C`, `Match_LocalPlayer 0xD8`, `Match_PlayerDict 0x148`,
  `Timer_Delta 0x2C`. Локальная видимость аватара: `Avatar_Uma 0x138`,
  `Uma_Visible 0x101`, `Uma_Data 0x28`, `UmaData_Skip 0x81` (только фильтр ESP).
- **NoryxEngine.dll** — PE32+ x64, MSVC 14.52, 8.2 МБ, D3D11+ImGui, ADB/эмулятор,
  il2cpp + кэш трансляции оффсетов. Фичи: `ghost`, `ghost_sync` ("Ghost Sync"),
  `invisible_player` ("Invisible Player"), `teleport_wall`, `teleport_waypoint`,
  `down_player`, `fly_hack`, `no_clip`, `freeze_time`, `fix_lag`, `flush_lag`,
  `fake_damage`, `tele_kill`, `pull_enemy`.
  Адреса: bool `ghost` @ `0x18082FCD8`, `ghost_sync` @ `0x1807C175C`,
  бинды InvisiblePlayer @ `0x1807C1785/8D/95/9D/A5`, регистрация меню
  `0x1800EA7EC..0x1800EA839`, рендер строки `0x1800DD050`.
  Записи позиции (DP/DE/FLY) идут через `0x180068300`/`0x180068740` и логируются,
  **у ghost логов нет** — статически тело не выделяется; нужен динамический трейс
  (точка останова на чтении `0x18082FCD8` при запущенном эмуляторе).

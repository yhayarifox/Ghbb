# ZYREX_LOADER_Bundle — разбор

Источник: `https://github.com/gireevbatyr2-a11y/DSWUnity-15-26/releases/download/fix2/ZYREX_LOADER_Bundle.zip`
(26 167 572 байт, 6 файлов). Разбор статический: IDA/Ghidra не нужны,
всё восстановлено capstone + разбор ELF/PE.

## 1. Состав

| файл | размер | что это |
|---|---|---|
| `ZYREX_LOADER.exe` | 37 691 244 | Windows x64, **NativeAOT .NET** (не IL — метаданных `BSJB` нет, типы живут как нативные символы), GUI на Dear ImGui |
| `cimgui.dll` | 1 204 224 | C-обёртка ImGui |
| `WinDivert.dll` | 47 616 | перехват пакетов в user-mode (драйвер ниже) |
| `WinDivert64.sys` | 94 144 | драйвер WinDivert 2.x |
| `libs/lib_tx999.so` | 485 596 | **ARM32 (armeabi-v7a) Android**, сам чит: teleport, energy, speed |
| `libs/libinjectEmulator.so` | 495 928 | инжектор в процесс Android-эмулятора (LDPlayer/BlueStacks и т.п.) |

Итог: Windows-лоадер управляет эмулятором по ADB, инжектит `lib_tx999.so`
в `com.dts.freefireth`, а сам показывает меню на ImGui и (через WinDivert)
правит сетевой трафик.

## 2. libinjectEmulator.so — как происходит инжект

Строки (`.rodata`):

```
E: nativeInject: Failed to open remote memfd file, errno = %s.
E: injectLibrary: %s
I: emuInject: memfd_rand(%d) = %s.
I: callEntryPoint: JavaVM(%p) | SecretKey(%d) | JNI_OnLoad(%p).
classloader-namespace
__loader_dlopen / __dl__Z9do_dlopenPKciPK17android_dlextinfoPv
/system/bin/app_process, app_process32
```

Импорты, которые всё объясняют: `ptrace`, `waitpid`, `pread64`, `pwrite64`,
`android_dlopen_ext`, `__system_property_get/set`, `inotify_*`,
`android_logger_open/read`.

Схема (стандартная для «эмуляторных» инжекторов, но с двумя особенностями):

1. Находит процесс эмулятора, `ptrace(PTRACE_ATTACH)`.
2. Создаёт **memfd** с рандомным именем (`memfd_rand`) и заливает туда `.so`
   через `pwrite64` — файл на диске не появляется, `readlink /proc/pid/maps`
   показывает `/memfd:... (deleted)`.
3. `__loader_dlopen` вызывается **внутри** целевого процесса (через
   ptrace-инъекцию вызова), а не через `dlopen` из libc — обход
   `classloader-namespace` (Android 9+ запрещает грузить сторонние .so).
4. После загрузки вызывается `JNI_OnLoad(JavaVM*, SecretKey)` — второй
   аргумент это нестандартный «секретный ключ», который payload проверяет,
   чтобы его нельзя было загрузить вручную/другим лоадером.
5. `lib_tx999.so` возвращает `JNI_VERSION_1_6` (0x10006) и **ничего не
   регистрирует**: `RegisterNatives` в `JNI_OnLoad` отсутствует, экспорт
   только один. Значит, вся работа идёт из потока, созданного внутри
   `JNI_OnLoad`/`SecretKey`-ветки, и управляется не Java-вызовами, а
   глобальными переменными, которые пишет лоадер (см. §4).

Для iOS этот файл бесполезен: там нет ptrace-инъекции в чужой процесс,
наш транспорт — kernel r/w (DarkSword), и это правильнее.

## 3. lib_tx999.so — сам чит

### 3.1. Формат и защита

* ELF32, `EM_ARM` (armeabi-v7a), **ARM-режим** (не Thumb): прологи вида
  `push {r4,...,lr}`, PIC-строки через `ldr rX,[pc,#imm]; add rX,pc,rX`.
* Секции: `.text` 0x65f08, `.rodata` 0x42ba, `.ARM.exidx` 0x2270
  (1102 функции с unwind-инфо), `.data.rel.ro`, `.bss` 0x5ec8.
* Экспорт один — `JNI_OnLoad` @ `0x2fd90`.
* **Строки частично зашифрованы**: в `.bss` есть блоки, которые
  расшифровываются на месте XOR-ом с константами
  `0x83 0xef 0xdf 0xd9 0xdd 0xe5 0x2d 0x85 0x83 0xef`
  (функция `0x4d4c`, флаги «расшифровано» по смещениям `+0x50`, `+0x67`).
  Поэтому статические xref-ы на часть строк не строятся — это осознанная
  анти-анализ мера.
* Внутри лежит **Dobby** (полный, с `ARMInstructionRelocation`,
  `ThumbTurboAssembler`, `MemoryArena`) — строки путей
  `/Users/runner/work/Dobby/Dobby/source/...`.
* Плюс **свой** hook-движок `EscNativeHook32` с реестром «verified cell»
  (см. §3.3).

### 3.2. il2cpp-биндинги

Резолвится динамически из `libil2cpp.so` (строки 24–38, 220–229):

```
il2cpp_domain_get            il2cpp_domain_assembly_open
il2cpp_assembly_get_image    il2cpp_class_from_name
il2cpp_class_get_method_from_name   il2cpp_class_get_field_from_name
il2cpp_field_get_offset      il2cpp_object_get_virtual_method
il2cpp_object_new            il2cpp_resolve_icall
il2cpp_image_get_class_count il2cpp_image_get_class
il2cpp_class_get_methods     il2cpp_method_get_param_count
il2cpp_field_static_get_value/set_value, il2cpp_array_new,
il2cpp_string_chars, il2cpp_string_new, il2cpp_type_get_name,
il2cpp_method_get_param, il2cpp_method_get_name, il2cpp_domain_get_assemblies,
il2cpp_image_get_name
```

Классы, которые он достаёт (`Assembly-CSharp.dll`):

```
COW.GameFacade, COW.MatchGame, COW.GamePlay.{Player, PlayerNetwork,
AttackableEntity, JMAGGLCNGIG, HBIBDMMOOOK, IEFJGCGOMID, IPBGFJNGLOH,
CGKJLKPMGDJ, OEOBPHDFJMO, HPCOJHGFEEG, KECMKGHBLDO, OIADHMGFBBK,
FOMLLGKJKAC}, COW.BaseProfileInfo, COW.GamePlay.AvatarManager,
UMA.UMAAvatarBase, UMA.UMAData, message.KCHIKCOKCBM, message.EOBFCLNNIJH,
GCommon.TimeService, BaseGame, UIInGameScene, UIMapBaseController,
UIMapContentController, UIHudPlayerMarkController,
UnityEngine.CharacterController (UnityEngine.PhysicsModule.dll)
```

Методы/поля:

```
Player: get_IsDieing, GetWeaponOnHand, get_CurHP, SetAimRotation,
        GetChestPos, SetUMARendererActive, get_HeadCollider,
        ChangeBackFromGBFootBall, get_FireColliders, StartFiring, StopFire,
        m_CachedPtr, IODLOCEJIOK (energy)
PlayerNetwork: OnUpdate, UpdateBehavior, m_ShadowState
MatchGame: CurrentGameSimulationTimer, CurrentServerTime,
           IsCSLikePreparePhase, m_Match, m_ReplicationEntitis,
           CurrentGame, CurrentMatchGame, LocalPlayerUserID,
           GameServerMatchID, GameServerMatchMode
BaseGame: m_UIScene; UIInGameScene: m_BigMapCtrl;
UIMapBaseController: m_MapContentCtrl; UIMapContentController:
m_LocalMapMarkController; UIHudPlayerMarkController: m_pos
Transform: get/set_position_Injected, get_rotation_Injected,
           SetPositionAndRotation_Injected; Component::get_transform
```

Это ровно тот же словарь, что у нас в `GameOffsets`/`GameLogic`, только
другие имена (обфусцированные Garena-классы).

### 3.3. Хуки: два уровня

**(а) metadata-swap (главный путь)** — функция `0x51470`:

```
swap %s installed mi=%08x original=%p
swap %s failed rc=%d %s
```

Берёт `MethodInfo*`, сохраняет `methodPointer`, пишет свой указатель.
Лог `mi=%08x original=%p` — это адрес MethodInfo и старый `methodPointer`.
Плюс `0x51bd4` — «witness entry hit=%u owner=%08x second=%08x seqA=%08x»:
проверка, что подмена реально сработала (счётчик входов).

Для iOS это **самый переносимый механизм**: у нас уже есть kernel r/w,
`MethodInfo->methodPointer` — обычный указатель в data-сегменте
`UnityFramework`, PAC его не подписывает (это поле структуры, не код).
Не нужен inline-hook, не нужен JIT, не нужна запись в `__TEXT` —
а именно запись в `__TEXT` и убила Free Fire в fix307 (SIGBUS/instruction
abort на пропатченной странице).

**(б) EscNativeHook32 (ARM32 inline-hook)** — функции `0x4fc54`
(`CharacterController.get_isGrounded`), `0x50798` (`OKOHBMOFDHE` witness).
Пишет трамплин, релоцирует первые инструкции, ставит `mprotect RWX`,
проверяет «verified cell» (строки 513–533: `verified cell already owned`,
`entry write did not stick`, `mmap trampoline failed` и т.д.).
Для iOS не переносится: arm64 + PAC + KTRR делают inline-hook в чужой
`__TEXT` дорогим и палевным. Наш эквивалент — metadata-swap.

### 3.4. Teleport — карта функций

| адрес | что делает | строки-маркеры |
|---|---|---|
| `0x4d4c` | ленивая расшифровка XOR-строк + `snprintf`-сборка | `t stage=…`, `s entry hit=…`, `OFDHE`, `mp=%p` |
| `0xb308` | проверка «phase1 local player + supported match» | `teleport requires active phase1 local player and supported match` |
| `0x4fc54` | установка хука `CharacterController.get_isGrounded` | `native get_isGrounded code=%08x tramp=%p`, `using metadata swap` |
| `0x4fdac` | большой диспетчер вкл/выкл: teleport, energy, restore | `enable requires a live match`, `energy on applied=%d`, `energy off restored=%d`, `teleport OFF restore failed` |
| `0x50798` | установка «свидетеля» `OKOHBMOFDHE` | `native witness OKOHBMOFDHE code=%08x tramp=%p` |
| `0x50928` | **стейт-машина телепорта** (тело хука UpdateBehavior) | `teleport stage=%u lift=%d place=%d`, `stage26 waiting: required=%d phase=%d flag=%u want1 seqA=%u observedA=%u base=%llu tid=%d own=%d delta=%lld` |
| `0x51470` | metadata-swap метода | `swap %s installed mi=%08x original=%p` |
| `0x51bd4` | обработчик входа witness | `witness entry hit=%u owner=%08x second=%08x seqA=%08x` |
| `0x5467c` | резолв «core bindings» (GCommon/BaseGame/UI-карта) | `teleport requires resolved core bindings` |
| `0x54df4` | финальная проверка матча | `teleport requires active local phase1 and FOMLLGKJKAC match` |

### 3.5. Как устроен телепорт (по строкам и коду `0x50928`)

Состояния (`stage=N`) и переменные из лога:

* `lift` / `place` — две стадии одного шага: сначала «поднять» (сдвиг по Y),
  затем «поставить» (XZ).
* `lead=%d ms` — «опережение»: телепорт ставится **до** тика репликации,
  чтобы сервер получил позицию в том же окне.
* `stage26 waiting: required=%d phase=%d flag=%u want1 seqA=%u
  observedA=%u base=%llu tid=%d own=%d delta=%lld` — ожидание конкретной
  фазы (`phase`), флага (`flag`), наблюдаемой последовательности (`seqA`)
  и проверка «свой ли поток» (`tid`, `own`) и дельты времени (`delta`).
* `UpdateBehavior entry hit=%u flags=%08x self=%08x` — тело хука
  `PlayerNetwork.UpdateBehavior`, то есть перехват **на каждом сетевом
  апдейте игрока**, а не по таймеру.
* `m_ShadowState` / `live_shadow` / `local PlayerNetwork.m_ShadowState` —
  запись идёт в **теневую копию состояния**, которую сетевой слой
  отправляет, а не в трансформ. Отсюда «модель стоит, а я бегаю»: тень
  держится на старой позиции, клиент рисует по ней.
* `OKOHBMOFDHE` — «свидетель»: функция, которая обязана вызваться после
  применения позиции; по её счётчику чит понимает, что подмена принята
  игрой (иначе — откат).
* `get_isGrounded` — отдельный хук, чтобы CharacterController не «приземлял»
  игрока после телепорта (иначе физика возвращает на землю).

Порядок, который вычитывается из строк:

1. `enable requires a live match` — без матча ничего не делаем.
2. Резолв `core bindings` (GameFacade → MatchGame → Player → PlayerNetwork).
3. Подмена `UpdateBehavior` (metadata-swap, с witness-проверкой).
4. `teleport armed stage=%u lead=%d ms` — взвод с опережением.
5. На каждом `UpdateBehavior`: `stage` 1..N, `lift`, `place`, ожидание
   `seqA`/`phase`, проверка `own` (свой поток).
6. `witness entry hit` — подтверждение, что игра приняла новую позицию.
7. Выключение: `teleport OFF restore failed` — если откат не удался,
   чит это логирует (и, судя по коду, повторяет).

Ключевая идея, которой у нас **нет**: они не «морозят» модель и не рвут
пакеты. Они подменяют **источник позиции на один сетевой апдейт**, а
`m_ShadowState` + witness гарантируют, что сервер увидит именно то, что
нужно, и что клиент это подтвердил.

### 3.6. Energy

`energy requires Player.IODLOCEJIOK`, `energy on applied=%d`,
`energy off restored=%d`, `energy requires active phase1 local player and
match`. То есть поле `Player.IODLOCEJIOK` (по смыслу — энергия/щит)
пишется напрямую, с сохранением оригинала и откатом при выключении.
У нас есть `TickAttributes` — это тот же класс фичи.

### 3.7. Speed

`RunSpeedUpScale` + `PlayerNetwork.OnUpdate` — множитель скорости
записывается в поле, которое читает `PlayerNetwork.OnUpdate`, а не в
трансформ. У нас `TickSpeed` пишет в `speedScale` игрока; их вариант
надёжнее, потому что значение переживает репликацию.

## 4. ZYREX_LOADER.exe — что он умеет

NativeAOT, x64, 6 секций, `.rdata` 29 МБ (встроенный рантайм + ресурсы
`LOADER_EXE.Resources.models`, `.panel`, шрифт `FreeFireFontGroup7.tt`).

Строки (UTF-16, склеенные в кучи — разбиты по ключевым словам):

**Aimbot**: Aimbot (Head/Neck/Chest/Drag/Rage), Visible, Aim FOV + цвет,
Aim Smooth, AimBotMaxDistance, Legit Aimbot, Silent Aim (режимы,
`SilentV2HeadshotRate`, Silent Rage, Silent Sting), AimKill
(`AIMKILL_HITOBJECT_OFF`, `AIMKILL_SEND_OFF`, `AIMKILL_TAKE_OFF` — три
оффсета, как в наших `HitObjectInfo`), ExtAimbot* (внешний вариант).

**ESP**: Box, Name, Health, Line, Skeleton, Tracer, Weapon, Chams
(цвет, glow, 3D), Loot ESP + фильтры (`SET:LOOT_FILTER`,
`##LootEnableAl`, `##LootSearchInpu`), Ignore Bots, Ignore Knocked,
Distance, `ESP Skeleton`, `ESP Chams IN`.

**Wall / Ghost**: `Wall Hack Normal`, `Wall Hack Brutal`, `Wall Push`
(+`WallPushDuration`, `##WallPushComb`), `Ghost`, `Ghost Float`,
`Ghost Hack`, `GhostWhite`, `WALL_NORMAL:ON/OFF`, `WALLPUSH`.

**Movement**: `Speed Hack` (+`speedValue`, `SPEED_TIMER_ON/OFF`),
`Fly Hack`, `Climb Up`, `Auto-Spin 360` (+`Spin Speed`,
`PlayerSpinSpeed`), `Ghost`.

**Combat**: `Rapid Fire` (+`RapidFireSpeed`), `Endless Bullet`,
`Max Firepower`, `Glitch Fire`, `Weapon Magician`, `Shield Booster`,
`Pull Enemy` (`COVERPULL_ON/OFF`), `Ignore Knock`.

**Utility**: `NetTeleportActive`, `MARKTELEPORT_ON/OFF`, Loot, Emote/Vault
(`VAULT:EMOTE`, `_CLEAR`, `_REMOVE`, `_RESCAN`), `Dress Changer`,
`Gun Skin`, `Restore Official Game Skin`, `FPS Booster`
(`##FpsTargetComb`), `Multitasking`, `Config Mode` (`SET:CONFIG`),
`Menu Key` (`##SetMenuKe`), `Scope Fire Key` (`##ScopeFireKeyRo`),
`Streamer Mode (OBS Bypass)`, `UID Bypass V1/V2/V3`
(`StormUidBypassV`, `UidV2Bypass*`), `Bypass Connect` (ADB-пайплайн).

**Плумбинг**: `DownloadAndLoadDll`, `ClientLoader.dll`, `UIDBypassDll.dll`,
`loader_prefs.ini`, `emotes.json`, `gunskins.json`, `bypass_pid.txt`,
`download_url`, `Downloading core`, `Core DLL loaded`,
`powershell -NoProfile -ExecutionPolicy Bypass -File`,
`Applying External Boost` / `Internal Boost`, `Injecting boost module`,
`stealth pipeline reset`, `Stealth ADB Pipeline`, WinDivert.

Вывод: лоадер — это магазин фич с серверной выдачей ядра
(`DownloadAndLoadDll` → `ClientLoader.dll`), ADB-обвязкой (запуск
эмулятора, `adb push` в `/sdcard/Download`), обновлением самого себя
(`Downloading updated loader`) и WinDivert для сетевых фич
(wall push / ghost).

## 5. Что из этого переносить на iOS

По убыванию ценности для нашего проекта:

### 5.1. metadata-swap вместо inline-hook (высокая)

Причина: fix307 показал, что запись в `__TEXT` UnityFramework валит игру
`SIGBUS / instruction abort` на этой же странице — наша запись ломает
исполняемое отображение. Патчить код нельзя, патчить данные можно.

Что делать:

1. Через `il2cpp_class_get_method_from_name` (или наши оффсеты
   `MethodInfo` из `GameOffsets`) получить `MethodInfo*`.
2. Прочитать `methodPointer` (смещение в `MethodInfo` на 16.6 — 0x0
   для arm64? проверить по KC; в il2cpp `MethodInfo` начинается с
   `Il2CppMethodPointer methodPointer`).
3. Записать туда указатель на наш «трамплин» в data-странице
   (например, в нашем же маппинге через `vm_allocate` в процессе игры
   или в свободной RW-странице UnityFramework).
4. Хранить оригинал, откатывать при выключении, проверять «witness» —
   счётчик входов, как у них.

Цель №1: `PlayerNetwork.UpdateBehavior` — тот же хук, что у ZYREX.

### 5.2. Teleport через `m_ShadowState` (высокая)

У нас сейчас `TickGhost` пинит `WaitForForceSync` у павна и
`FeatureGhostReset` сбрасывает модель. У них — запись в
`PlayerNetwork.m_ShadowState` на конкретном апдейте с witness-проверкой
и `lead ms`.

План:

1. Найти `m_ShadowState` в `PlayerNetwork` (offset из дампа, у нас
   `GameOffsets` уже содержит `PlayerNetwork` поля — сверить).
2. Внутри хука `UpdateBehavior` (см. 5.1) писать нужную позицию в тень
   **до** `OnUpdate`.
3. `lead` — ставить за 1–2 тика до желаемого момента.
4. Проверять принятие по счётчику входов `OKOHBMOFDHE`-аналога
   (у нас это может быть `SetPositionAndRotation_Injected`).

Это ровно сценарий «ультиматум»: модель остаётся, игрок уходит,
на следующем выстреле тень переставляется в текущую позицию.

### 5.3. `get_isGrounded` (средняя)

Хук, который не даёт `CharacterController` приземлить игрока после
телепорта. У нас после записи позиции физика может вернуть на землю —
это объясняет часть «откатов» в логах.

### 5.4. Speed через `RunSpeedUpScale` (средняя)

Писать множитель в поле, которое читает `PlayerNetwork.OnUpdate`, а не
в трансформ — значение переживает репликацию.

### 5.5. Energy через `Player.IODLOCEJIOK` (низкая, у нас есть аналог)

С сохранением оригинала и откатом.

### 5.6. Чего НЕ брать

* `EscNativeHook32` — ARM32-only, на arm64e с PAC это тупик.
* XOR-обфускация строк — не нужна, у нас нет анти-чита в бинаре.
* Инжектор — у нас kernel r/w, инжект не нужен.
* WinDivert/ADB — Windows/Android-специфика.

## 6. Сверка с нашей сборкой (ob56, дамп `docs/ob56-symbols.tsv.gz`)

Проверено по нашему дампу — всё, что нужно для порта, **уже есть**:

| донор | у нас (ob56) | смещение/адрес |
|---|---|---|
| `PlayerNetwork.m_ShadowState` | `PlayerNetwork.m_ShadowState` | **0x2908**, тип `PlayerNetwork.FNIOKOCMLBN` (указатель) |
| `PlayerNetwork.UpdateBehavior` | `PlayerNetwork.UpdateBehavior(float)` | код `0x5F7BD90` |
| `m_LastValidTickCount` (это их `seqA`) | `PlayerNetwork.m_LastValidTickCount` | **0x28FC** |
| `PreKnockDownState` | `PlayerNetwork.PreKnockDownState` | 0x2938 |
| `Player.UpdateBehavior` | `Player.UpdateBehavior(float)` | код `0x5B6F540` |
| `RunSpeedUpScale` | `PlayerAttributes.RunSpeedUpScale` | **0x2C8** |
| `MaxRunSpeedUpScale` | `GameVarDef.MaxRunSpeedUpScale` (static) | 0x2C64 |
| `get_isGrounded` | `CharacterController.get_isGrounded()` | код `0x8E238AC` |
| `LocalPlayerUserID` | `GameFacade.LocalPlayerUserID` (static) | 0x58 |
| `GameServerMatchID` | `GameFacade.GameServerMatchID` (static) | 0xA8 |
| `IsCSLikePreparePhase` | `GameFacade.IsCSLikePreparePhase()` | код `0x5DC776C` |
| `SetPositionAndRotation` | `Transform.SetPositionAndRotation` / `_Injected` | `0x8DAB0BC` / `0x8DAB124` |

`OKOHBMOFDHE` и `IODLOCEJIOK` — имена другой версии Garena-обфускации, в ob56
их нет (это witness-функция и поле энергии соответственно).

### 6.1. Тень состояния — точная раскладка (наш бинарь)

`PlayerNetwork.UpdateBehavior` (`0x5F7BD90`) пишет в тень
(`x21 = *(PlayerNetwork + 0x2908)`) так:

```
0x5f7c15c  stp s0, s1, [x21, #0x30]   ; позиция (Vector3 @ 0x30 = ANAIGJIFOAK)
0x5f7c160  str s2,    [x21, #0x38]
0x5f7c128  str w0,    [x21, #0x7c]   ; состояние (enum, сравнивается с 7)
0x5f7c144  str w0,    [x21, #0x80]
0x5f7c17c  str s0,    [x21, #0x84]
0x5f7c198  str s0,    [x21, #0x88]
0x5f7c1b4  str w8,    [x21, #0x94]   ; + Vector3 @ 0x8c
```

Поля структуры `PlayerNetwork.FNIOKOCMLBN` (из дампа):

```
0x24 Vector3 NKJJDGNCAMB
0x30 Vector3 ANAIGJIFOAK      <-- позиция, которую реплицирует UpdateBehavior
0x3C Quaternion NAOHCOCPGBI
0x4C Quaternion EENNOFPPBCF
0x5C Quaternion BMBGKBKAGEL
0x6C Quaternion ANGAOLADDGK
0x7C int     HHDLLIIBKFA      (state)
0x80 uint    IJICOAMBKOM
0x84 float   OHLCEMNDLCE
0x88 float   HCKGIMLMFFL
0x8C Vector3 ICHPJPPENFM
0x98 uint    NCDDKNLPCIA
0x9C Vector3 AGDENOIDKLC
0xA8 Vector3 NMMFFPCDEFI
0xB4 int     MJNOJPAJPOM
0xB8 uint    KFEEICGAEGI
```

**Это и есть ответ на «ультиматум»**: не надо ни патчить код, ни рвать
пакеты. Достаточно, пока ghost включён, каждые 5–10 мс писать нашу
позицию в `shadow+0x30` — игра сама отправит её серверу, а клиент
продолжит рисовать модель по `Transform` (её мы не трогаем).

### 6.2. Почему fix307 уронил игру (вывод из этого разбора)

fix307 писал 4-байтный `ret` в **код** `SocketClient.Send`
(`0x71F8884`) — то есть в исполняемую страницу `__TEXT`
UnityFramework. На arm64 запись в `__TEXT` требует снятия прав
(`mprotect`/`vm_protect`), после чего страница становится RWX/RW, и
любой другой поток, исполняющий код с этой страницы, получает
`SIGBUS / instruction abort` — ровно тот IPS, что мы видели.

Донор вообще не трогает код: он подменяет **данные** (указатель метода
в `MethodInfo`) и **поля состояния** (`m_ShadowState`). Это на порядок
безопаснее и не требует снятия прав страниц.

## 7. План fix308 — ghost/ультиматум по данным (без патча кода)

1. В `FeatureController` при включении ghost:
   * резолвим `PlayerNetwork` локального игрока (он уже есть в
     `GameOffsets`/`GameLogic`);
   * `shadow = kread64(pn + 0x2908)`, проверяем `is_kaddr_valid`;
   * запоминаем `shadow+0x30` (оригинал) для отката.
2. Пока ghost включён, воркер (5–10 мс, с учётом `FeatureCpuThrottled`)
   пишет `Vector3` нашей позиции в `shadow+0x30`.
3. Модель (Transform) не трогаем — клиент рисует её на месте, сервер
   видит нашу позицию.
4. Выключение: пишем обратно оригинал, `GhostStop` снимает пин
   `WaitForForceSync`.
5. `m_LastValidTickCount` (0x28FC) — «часы» для witness-проверки:
   если после записи счётчик не растёт, запись не принята → откат.

Никаких `vm_protect`, никаких записей в `__TEXT`, никакого `ret`-хака.

## 8. Открытые вопросы

1. `shadow+0x24` (NKJJDGNCAMB) — вторая позиция (вероятно «серверная»).
   Проверить на устройстве: писать в 0x30, если не работает — в 0x24,
   если не работает — в обе.
2. `methodPointer` в `MethodInfo` — нужен только если пойдём в
   metadata-swap (для `UpdateBehavior`-хука). Для ghost по данным не
   требуется.
3. `OKOHBMOFDHE`-аналог в ob56 — искать по счётчику входов
   `SetPositionAndRotation_Injected` (0x8DAB124).

## 9. «Ультиматум» на ob56: разделить рендер и симуляцию

Главный вывод из §3.2: донор биндит **UMA-слой**
(`UMA.UMAAvatarBase`, `UMA.UMAData`, `AvatarManager`,
`Player.SetUMARendererActive`) — то есть работает с *отрисовкой* отдельно
от *симуляции*. Наш текущий ghost (fix305) наоборот пинит
`Player.WaitForForceSync` (0x88C), то есть глушит пакет движения, — и
сервер перестаёт видеть реальную позицию. Отсюда «модель стоит, но
попадания не проходят».

В ob56 всё нужное есть:

| что | где |
|---|---|
| `UMAData.umaRoot` (GameObject корня аватара) | **0x120** |
| `UMAData.myRenderer` (SkinnedMeshRenderer) | 0x20 |
| `UMAData.SetUMARendererActive(bool)` | `0x19AFC30` |
| `AvatarManager.SetUMARendererActive(bool)` | `0x5D9CD30` |
| `UMAAvatarBase.umaData` | 0x28 |
| `Player.GetChestPos` / `get_HeadCollider` (хитбоксы) | из дампа |

Схема «ультиматума» (fix308):

1. `WaitForForceSync` **не трогаем** (или держим 0) — пакеты движения идут,
   сервер видит реальную позицию, хитбокс (`get_HeadCollider`,
   `GetChestPos`) едет вместе с игроком.
2. Каждый тик пишем `umaRoot.transform.position/rotation` = замороженная
   точка (та, где враг видит модель).
3. Враг стреляет в модель — промах (хитбокс уже в другом месте), мы
   стреляем по его реальной позиции — попадание.
4. Приёмка: `shadow+0x30` (то, что сервер принял) должен двигаться вместе
   с нами, а не стоять — это и есть witness-метр.

Отличие от fix307: ни одной записи в код, ни одного `vm_protect`.

Риск: если игра каждый кадр пересинхронизирует `umaRoot` из сущности —
писать чаще (1–2 мс) либо морозить `myRenderer`-объект, а не корень.
Проверяется одним логом: `[GHOST] server=(x y z) model=(x y z)` раз в
секунду — серверная позиция должна идти за игроком, модельная стоять.

## 10. Что ещё лежит в бандле (не портировать, но знать)

* `WinDivert` + `WallPushDuration` — «прокидывание» через сеть: правка
  исходящих пакетов на Windows. На iOS аналог — только через kernel r/w
  в сокет-буферы (мы это уже делали в packet-gate).
* `UID Bypass V1/V2/V3` (`StormUidBypassV`, `UidBypassDll.dll`) — обход
  привязки аккаунта по UID. Серверная тема, к iOS-клиенту не относится.
* `Loot`/`Emote`/`Gun Skin`/`Dress Changer` — правка `emotes.json`,
  `gunskins.json` и vault-списков; у нас это `TickVault`/`TickSkins`.
* `FPS Booster` — правка `QualitySettings`/`Application.targetFrameRate`;
  безопасно, но не приоритет.

## 11. Проверки по коду ob56 (сделано)

* `Player.get_WaitForForceSync` (`0x5B1C380`) читает `ldrb w0,[x19,#0x88c]`
  → наш константный offset `0x88C` верен; бэкинг-поле
  `Player.NBIALNHJLEI` (bool) @ 0x88C в дампе есть.
* `PlayerNetwork.m_ShadowState` @ 0x2908 — поле есть в дампе, тип
  `PlayerNetwork.FNIOKOCMLBN`.
* `PlayerNetwork.UpdateBehavior` (`0x5F7BD90`) пишет позицию в
  `shadow+0x30` (`stp s0,s1,[x21,#0x30]`, `str s2,[x21,#0x38]`) —
  подтверждено дизассемблером.
* `UMAData.umaRoot` @ 0x120, `SetUMARendererActive` @ 0x19AFC30 —
  доступны для схемы §9.
* `Entity.get_Position` (`0x714DFEC`), `Entity.get_Rotation`
  (`0x714E9F4`), `Player.GetChestPos` (`0x5AF85D4`),
  `Player.get_HeadCollider` (`0x5B1A3A8`) — все на месте.

## 12. Тело хука UpdateBehavior (0x50928) — что видно в коде

```
0x50970  ldrex/strex   ; счётчик тиков в контексте (sl+0x34)
0x50988  magic 0x10624DD3 → % 2000 ; лог не чаще 1 раза на 2000 тиков
0x509c8  tst r7,#0x30000           ; флаги контекста
0x50a88  bl 0x53dac                ; «резолв локального игрока/матча»
0x50abc  cmp r0,#4                 ; 4 состояния матча
0x50d38  ldrbeq r0,[r4,#4]         ; текущая стадия
0x50d3c  cmpeq r0,#0x1a            ; == 26 → ветка «stage26 waiting»
0x50da0  счётчик + деление на 100 (0xC28F5C29) — троттлинг лога
0x50d94  blx r7                    ; вызов ОРИГИНАЛА через трамплин (sl+0x18)
```

То есть: хук не подменяет UpdateBehavior целиком, а **оборачивает** его —
считает стадию/флаги, пишет в тень, и в конце вызывает оригинал по
указателю из контекста (`sl+0x18`). Это тот самый «трамплин», который
ставит `swap %s installed mi=%08x original=%p`.

Вывод для нас: даже если мы не пойдём в metadata-swap, нам доступен
эквивалент «обёртки» — писать в `shadow+0x30` **после** того, как
`UpdateBehavior` вернулся (по `m_LastValidTickCount` 0x28FC понимаем,
что тик прошёл), и до следующего кадра. Именно так можно обойтись без
хука вообще.

## 13. Канал управления lib_tx999 (найдено в коде)

`lib_tx999.so` импортирует `socket/bind/listen/accept/setsockopt/read/write`.
Единственный `bind` — функция, начинающаяся около `0x46a50`:

```
0x46a50 mov  r0, #2              ; AF_INET
0x46a54 bl   socket
0x46a6c movw r1, #2
0x46a74 movt r1, #0xc3e9         ; sockaddr_in: family=2, port=0xC3E9
0x46a7c str  r1, [r6, #0x28]     ; sin_family + sin_port
0x46a88 mov  r1, #1  ; SO_REUSEADDR (уровень SOL_SOCKET=1)
0x46a8c mov  r2, #2  ; SO_REUSEADDR
0x46aa4 bl   setsockopt
0x46ab4 bl   bind  (0.0.0.0:50153)
```

`0xC3E9` = **50153** — TCP-порт, на котором чит слушает команды.
Лоадер поднимает `adb forward tcp:50153 tcp:50153` (в exe есть строки
`tcp:` и `forward`) и говорит с библиотекой по этому сокету: отсюда
`NetTeleportActive`, `MARKTELEPORT_ON/OFF`, `SET:CONFIG` и прочие
команды, которые мы видели в списке фич.

Для iOS это не нужно: у нас меню в процессе, команды идут через
глобальные флаги (`cofi_aim_write_armed` и т.п.).

## 14. Teleport / Downkill в `lib_tx999.so` — механизм и хук

Строки `.rodata` (имена — прямо из бинарника):

```
teleport requires resolved core bindings
teleport requires active phase1 local player and supported match
teleport requires active local phase1 and FOMLLGKJKAC match
teleport armed stage=%u lead=%d ms
teleport stage=%u lift=%d place=%d
teleport OFF restore failed
teleport native target
teleport memory I/O failed
CharacterController.get_isGrounded
native get_isGrounded code=%08x tramp=%p
native get_isGrounded failed (%s); using metadata swap
/Users/runner/work/Dobby/Dobby/source/InterceptRouting/...
```

Что это значит по шагам:

1. **Хук `CharacterController.get_isGrounded`.** Основной путь — Dobby
   (`FunctionInlineReplaceRouting`, инлайн-хук с трамплином), резервный —
   **metadata swap** (`MethodInfo->methodPointer`). Смысл: контроллер
   персонажа считает себя «на земле», иначе CCT тянет позицию обратно и
   телепорт не держится.
2. **Стадиями, не одним прыжком.** `stage=%u lift=%d place=%d` — сначала
   «подъём» (отрыв от земли на lift), потом «постановка» (place), с
   `lead=%d ms` упреждением. Это ровно то, что делает DownPlayer в
   `no_krw_task_for_pid` записью в матрицу, только здесь через
   `Transform::set_position_Injected` / `SetPositionAndRotation_Injected`.
3. **Требования перед взводом:** активный локальный игрок «phase1» и
   объект матча `FOMLLGKJKAC`; без них телепорт не армится (защита от
   срабатывания в лобби/на респавне).
4. Восстановление при выключении (`teleport OFF restore failed` — если
   откат не удался, пишут ошибку, а не молчат).

### Что из этого переносится на наш ob56 (external, kernel r/w)

- `CharacterController` в ob56 есть, `get_isGrounded` @ **0x8E238AC**
  (`UnityEngine.PhysicsModule.dll`). Инлайн-хук нам недоступен — запись в
  `__TEXT` уже один раз дала SIGBUS (BUG-104). Зато **metadata swap**
  доступен: `MethodInfo->methodPointer = base + stub`, где `stub` — любая
  точка `mov w0,#1; ret`. В `UnityFramework` таких 2010 штук (например,
  RVA 0xB220).
- MethodInfo ищется по данным: `methodPointer == base + 0x8E238AC`,
  `name -> "get_isGrounded"`, `klass -> "CharacterController"`. Один скан
  `__DATA` при активации, потом только запись/откат указателя.
- Позиция пишется не через `set_position_Injected` (вызвать не можем), а
  записью в корневую запись матрицы трансформа — тот же результат, что у
  DownPlayer (`TransformData + 48*rootIndex`), данные, не код.
- Стадийность `lift/place` переносим как есть: подъём на 0.5–1 м, затем
  постановка, затем откат через 100–200 мс.

**Вывод.** Их «downkill» — это не отдельная магия, а связка «хук
`get_isGrounded` + staged set_position». Хук нужен именно для того, чтобы
позиция не отскакивала; без него любая запись трансформа отыгрывается CCT.

# OB56 (FreeFire 1.135.1) — карта дампа il2cpp

Полная инвентаризация символов, снятая из `/workspace/dumps/ob56/dump.cs`
(82 614 221 B, 44 575 `// TypeDefIndex:` блоков). Ничего не пропущено:

| сущность | разобрано |
|---|---|
| типов | **44 085** (class 37 559, enum 5 215, struct 757, interface 554) |
| полей | **263 056** |
| методов | **342 788** (совпадает с аудитом `docs/OB56-DUMP-COMPLETENESS.md`) |
| подклассов `UDPClientMessageBase` | **2 757** |
| констант `RUDP_*` | **1 992** (C2S 257, S2C 783) |

Полный индекс лежит рядом: `docs/ob56-symbols.tsv.gz`
(`tdef / kind / type / member / kind2 / value`). Запросы:

```bash
zgrep -P '\tfield\t0x1C94$' docs/ob56-symbols.tsv.gz      # поле по смещению
zgrep -i 'TakeDamage' docs/ob56-symbols.tsv.gz            # символ по имени
zgrep -P '\tmethod\t0x5B92280$' docs/ob56-symbols.tsv.gz  # метод по RVA
```

## 1. Сетевая стопка

| класс | роль | ключевые методы (RVA) |
|---|---|---|
| `NetworkClient` | транспорт, регистрация хендлеров | `Connect` 0x71D94A4, `RegisterHandler<T>(uint cmd)` -1 (generic), `RegisterFrameEndHandler` 0x71D982C |
| `MatchGameClient` | RUDP-сессия матча | `Send(uint messageID, UDPClientMessageBase, byte…)` **0x71C54D8**, `DispatchMsg(ushort cmd, FastBinaryReader, bool)` **0x71CA8E0**, `OnSerializeMessageThread` 0x71C64BC, `OnUnSerializeMessageThread` 0x71C6BFC |
| `UDPClientMessageBase` | базовый пакет | `Serialize(FastBinaryWriter)` **0x71F05C8**, `UnSerialize` 0x71F061C, `UnSerializeMessage` 0x71F438C |
| `UDPMessagePool<T>` | пул пакетов | 4 метода |

Поля `MatchGameClient`, полезные для зонда: `m_SendMsgCmdQueue` 0x188,
`m_lastRudpCmd` 0x15A, `m_HandleMsgCmdList` 0x88, `m_RecvUDPMsgList` 0x58,
`m_UnSerializedMsgCmdList` 0x70, `m_SendMemoryStream` 0x28.

### Инвентарь команд

- `RUDP_C2S_*`: **257**
- `RUDP_S2C_*`: **783**

**Выстрела, попадания и движения среди C2S нет.** Полный список C2S
просмотрен посимвольно; всё, что связано с уроном, живёт в отдельных
режимах: `TrainingHuman_TakeDamage`, `PVEENERGYBALL_HIT_ENEMY`,
`WolfKillHuman`, `ShopTokenGun_Hit`, `GB_GP_Football_Hit`.

Урон приходит только с сервера: `S2C_ENEMY_HIT_NOTIFY`,
`S2C_TAKE_DAMAGE_SOURCE`, `S2C_Sync_PlayerWeaponDamageReviseValue`.

### Кандидаты на пакет движения/состояния

Пакеты-подклассы `UDPClientMessageBase`, у которых три и больше `float`
поля (позиция/поворот/скорость сериализуются именно так). Это ровно тот
список, по которому ищется «сетевая» позиция:

| класс | float-полей |
|---|---|
| `LANLNOMADGE` | 11 |
| `OCALEEBHCFC` | 3 |
| `AHMHOBODPCK` | 4 |
| `FHIDDIFJDAM` | 3 |
| `BNCGNAFIECG` | 3 |
| `EANLCGAECEH` | 6 |
| `BBDMIIJNLJN` | 8 |
| `FFHEHCMJHAE` | 3 |
| `FHMJEAPAOON` | 4 |
| `AHCBGALPNPC` | 4 |
| `EANNLKDLFAN` | 6 |
| `IEKMKFANHJN` | 10 |
| `JMMJHIICOJI` | 3 |
| `JDPMCFPLGJO` | 3 |
| `PAGDNKCFJDA` | 3 |
| `GMHLNBFFLMM` | 6 |
| `LDMOOKKMJKI` | 6 |
| `BGEFPPPJFLN` | 3 |
| `IPHBOGCCEJL` | 3 |
| `HPOCOJPALHC` | 3 |
| `JKFDDGBNAFI` | 5 |
| `HIEEHKIFHHF` | 3 |
| `HDCMAGMGKPG` | 4 |
| `JMNCMKOIGIC` | 3 |
| `NNLEJDIMGKM` | 3 |
| `PBPBHINJNLH` | 3 |
| `GLOAEDKADIB` | 3 |
| `PCBHLOLKPPE` | 3 |
| `PKGIBINLHHK` | 10 |
| `IIDEKDPFNEP` | 7 |
| `MFIHIOCBJJA` | 3 |
| `PCGBFEDMOIL` | 3 |
| `ELHLFOCLFMA` | 5 |
| `ODIPEHHGPHC` | 3 |
| `PHNHDLPBAJG` | 7 |

## 2. Цепочка урона

`AIKKFGIADLN` (TypeDefIndex 36333) — структура урона, 15 полей:

```
0x10 int ILKNILBBKOM            0x14 FIDHDOHBNGM BGHGAIAAMJF
0x18 string OELHIKOCNFB         0x20 bool AGHEKKABONI
0x28 HMGPJFPFGNN LHCDHDODMHP    0x40 LLKBKJNHFAO LLKBKJNHFAO   <- оружие
0x48 int IMGOMCLKOJI            0x4C Vector3 ABCKDGBFBJC       <- точка попадания
0x58 Vector3 MKJOHLFHMDF        0x64 Vector3 FNGPECCEDNC
0x70 short LPEFMMIGMNB          0x72 bool IBIBEFLOFOO
0x74 int NOLLCLFOABD             0x78 LazyDictionary<short, DLHLBIHEHNF>
```

Входные точки:

| метод | RVA |
|---|---|
| `Player.TakeDamage(AIKKFGIADLN, EMCCNFPLHJJ, List<float> checkParams, uint)` | **0x5B92280** |
| `Player.TakeDamage(int, HMGPJFPFGNN, AIKKFGIADLN, int, Vector3 hitPos, Vector3 hitDir, List<float>, EMCCNFPLHJJ, uint)` | **0x5B923DC** |
| `AIKKFGIADLN.ELIHIDBHCJO(...)` — калькулятор урона | 0x67011DC / 0x6702E64 |
| `Player.CheckTakeDamageFromFront(DGJHNGMHEAG)` | 0x5C32F44 |
| `Player.CheckTakeDamageByKnife(DGJHNGMHEAG)` | 0x5C32DB0 |
| `MatchGame.CanTakeDamage(Player, FDAJGPHKDCE, JLKLCBKGBAO)` | 0x5F11350 |

`checkParams` (`List<float>`) — серверные параметры проверки, они приходят
в S2C-пакете урона и передаются в калькулятор. Клиент их пересчитывает,
но не отправляет.

`CheckTakeDamageFromFront` — та самая проверка «спереди/сзади», о которой
ты писал: урон проходит только если цель в поле зрения атакующего.

## 3. Прицел и повороты (`Player`)

| смещение | поле | поведение по логу |
|---|---|---|
| 0x05C8 | `KPJBJIPPDEA` Quaternion | самый свежий ввод, идёт впереди всех |
| 0x068C | `<FABFBCAOJLP>k__BackingField` | совпадает с `curAim` |
| 0x06A8 | `<OKOONBOMFOO>k__BackingField` | совпадает с `curAim` |
| 0x0A58 / 0x0A68 | `INECGPFCENJ` / `AALNKOEKEPP` | постоянны, поворот тела |
| 0x1C84 | `CNPEIKPCKFO` | между `q5C8` и `curAim` |
| **0x1C94** | **`m_CurrentAimRotation`** | сглаженный текущий прицел |
| 0x1CA4 | `AMEGBCAGNAJ` | отстаёт от `curAim` |
| 0x1CBC…0x1CEC | `ENJPCMCDPGD`, `PCMHAMKKKAL`, `EHKAJNIFLJJ`, `NOAHABKGBJE` | нули |
| 0x0890 | `CallSetAimRotationCount` | за сессию не менялся |
| 0x0F18 / 0x0F20 | aim-info слоты | `HitInfoStartPosition` 0x4C, `HitInfoRayDirection` 0x40 |

`start` aim-info = позиция игрока + 1.29 м (глаза) — пересчитывается каждый
кадр. `RayDirection` игра держит единичным; запись неединичного вектора
уводила pitch за клэмп (BUG-102, fix274).

## 4. Античит-поверхность

| система | символы |
|---|---|
| Tss-слоты (целостность) | `TssSdtIntSlot`, `TssSdtFloatSlot`, `TssSdtLongSlot`, `TssSdtSmallFloat`, `TssSdtInt`, `TssSdtFloat`, `TssSdtDataTypeFactory` |
| аттестация | `GinClientVerifyAppAttestReq/Ntf`, `DCAppAttestService` (вне il2cpp) |
| отчёты GGP | `ReportGGPInfo` (0x10 `is_report_to_ggp`, 0x18 `ggp_url`, 0x30 `content`, 0x40 `gin_token`), `GGPInfoExt` (C2S) |
| панель | `UIAntiHackWindowController`, `AntiHackCenterDesc`, `AntiHackerMemCheckDesc`, `EAntiHackType`, `AssistAntiHackInfo` |
| репорты игроков | `TeammateCheatingNtf`, `UiReportCheatOpenContext`, `UiReportCheatSentContext` |

`AssistAntiHackInfo` (7 полей) — структура «помощи античиту», которую клиент
заполняет и отправляет; её стоит прочитать целиком перед любой попыткой
скрыть запись.

## 5. Открытые нити (следующий шаг)

1. **Пакет движения.** 35 кандидатов с float-тройками. Определить можно
   рантайм-зондом: читать `MatchGameClient.m_SendMsgCmdQueue` (0x188) и
   `m_lastRudpCmd` (0x15A) раз в секунду и смотреть, какой cmd уходит
   постоянно. Самый частый cmd = движение/состояние.
2. **Экземпляр клиента.** Статической ссылки нет; поля типа
   `MatchGameClient` есть в `AKMKJMDGJCG` 0x18, `GLAODEBJGJF` 0x60,
   `JOMGMEEDHPP` 0x20, `JDMPLFNDIBA` 0x18 — один из них держит активную
   сессию матча.
3. **Сериализатор.** `UDPClientMessageBase.Serialize` 0x71F05C8 — точка,
   где поля объекта превращаются в байты. Если сетевой пакет движения
   существует, его поля читаются здесь.
4. **`checkParams`.** Прочитать, что именно сервер кладёт в список, и как
   `ELIHIDBHCJO` его использует: это единственное место, где видно, что
   сервер считает обязательным для урона.

## 6. Транспорт: сырые байты, а не объекты

`INetworkSession` (интерфейс) объявляет:

```
Send(uint cmd, byte[] data, int byteCount, byte sendOption = 0)
```

`MatchGameClient.Send(uint messageID, UDPClientMessageBase msg, byte sendOption, bool cacheMsgAnyWay)`
(RVA 0x71C54D8) — обёртка: объект сериализуется в `m_SendMemoryStream` (0x28)
через `FastBinaryWriter` (0x40) и уходит сырыми байтами. Классов-пакетов с
`byte[]`-полем в дампе **нет** (проверено по всем 2 757 подклассам), значит
любой сырой payload собирается кодом, который пишет поля прямо в поток.

## 7. Кандидаты в деталях

Пакеты с раскладкой «позиция + поворот/скорость»:

| класс | раскладка |
|---|---|
| `OCALEEBHCFC` | ровно три float: 0x14, 0x18, 0x1C — чистый Vector3 |
| `LDMOOKKMJKI` / `GMHLNBFFLMM` | 0x20..0x34 шесть float (позиция + поворот или скорость), плюс `MFIFPHKCDAB LHLEJEDBFPB` |
| `BBDMIIJNLJN` | 0x1C..0x38 восемь float, `string BKEKGJDLIEP` в 0x40 |
| `EANNLKDLFAN` | 0x24..0x44: 7 float + `MFIFPHKCDAB LHLEJEDBFPB`, три bool |
| `LANLNOMADGE` | 11 float (0x38, 0x3C, 0x78..0x98), в 0xD8 вложенный `OCALEEBHCFC` |

`OCALEEBHCFC` встречается и как самостоятельное поле в `LANLNOMADGE` —
это самый вероятный «вектор состояния».

Обработчик входящих пакетов — `JDMPLFNDIBA`: у него десятки приватных
методов вида `private void XXX(<Packet>)` (0x67D2914, 0x68023A4, 0x684AD50,
0x682E06C, 0x6854204, 0x686734C, 0x688AEB0…) и поле `MatchGameClient` в 0x18.
Через него можно добраться до активной сессии в рантайме.

## 8. Проверено и исключено

- движения/выстрела/попадания среди 257 `RUDP_C2S_*` — нет;
- пакетов-подклассов с `Vector3`/`Quaternion` полями — 1 из 2 757
  (`DHADDLOIPOM`, это список `PKPNPLBLDEN`, не игрок);
- пакетов с `byte[]` — 0;
- `MatchGame` (65 полей) не держит ни клиента, ни сессии.

## 9. Найдено: репликация состояния игрока (PRI)

`Player` — не просто сущность: он **`AttackableEntity : COWReplicationEntity :
ReplicationEntity`**, то есть сам является реплицируемым объектом. Состояние,
которое видит сервер, лежит в `Player.m_PRIDataPool` (**Player+0x70**,
`ReplicationEntity.m_PRIDataPool`). Пул пишет ключ/значение: id (`ushort`) +
8 байт (`long`), блоки `PCGCLMGEEKB`, сообщение `JENCKHDAKIP`
(`uint entityId` + `List<PCGCLMGEEKB>`), сериализация 0x366688C.

**`Player.OnUserDefineReplicationInfo()` (RVA 0x5C9D090)** — вот та функция,
которая каждый тик заполняет PRI: `x20 = [x19+0x70]` (пул), затем серия
вызовов `blr` через vtable пула с индексами `w1 = 0, 1, 2, …` и значением из
геттера `[player_vtable + 0x1870/0x1878/0x1880…]`.

Разобранные слоты (дизассемблер UnityFramework, arm64, RVA = file offset):

| PRI-слот | что | символ |
|---|---|---|
| **0x14 (20)** | состояние выстрела (запись) | `Player.SetFireStatePRIData(byte)` **0x5CC67BC** |
| **0x19 (25)** | прицеливание/ADS (запись) | `Player.SetSightingPRIData(uint)` **0x5CC68D0** |
| **0x0B (11)** | состояние стрельбы (чтение) | `Player.get_IsFiringFromPRI()` **0x5CB5DE4**, `Get3PFiringStateFromPRI()` 0x5B1E964 |
| — | позиция/поворот (чтение) | `Player.GetSyncStatePos()` 0x5CCC77C |

Путь записи в пул (из `SetFireStatePRIData`):

```
ldr  x20, [x20, #0x70]      ; m_PRIDataPool
ldr  x22, [x20]             ; vtable пула
... поиск слота 0x14 ...
mov  w2, #0x14              ; индекс
bl   <pool::GetSlot>
ldp  x8, x4, [x0]           ; метод записи
mov  x3, <value>
blr  x8
```

**Что это значит для Remote Strike.** Состояние «стреляю» и «прицеливаюсь» —
не косметика клиента: они уходят на сервер через PRI. Если записать слот 0x14
и 0x19 в пуле локального игрока, сервер получит выстрел без нажатия. Дальше
нужно только совпадение направления с реальным попаданием — и урон посчитает
сервер.

Следующий шаг — зонд: `Player+0x70` → пул → слот 0x14/0x19, чтение и запись,
с логом в `[PRI]`.

## 10. Поправка 2026-12-13 — PRI varID ≠ индекс метода интерфейса

§9 выше читал `w2 = 0x14` в `SetFireStatePRIData` как номер слота. Это
**индекс метода** интерфейса `IPRIDataPool` (0x14 = `SetDataUInt8`),
который il2cpp передаёт при interface invoke. Настоящий varID идёт в `w1`
непосредственно перед `br x4`:

| метод | RVA | varID | смысл значения |
|---|---|---|---|
| `Player.SetFireStatePRIData(byte)` | 0x5CC67BC | 0x15 | 2 = стреляю, 0 = нет |
| `Player.get_IsFiringFromPRI()` | 0x5CB5DE4 | 0x15 | `return slot == 2` |
| `Player.SetSightingPRIData(uint)` | 0x5CC68D0 | 0x0C | != 0 = ADS |

`ReplicationData` = `GroupID 0x10`, `Value (union, 8 B) 0x18`;
`ReplicationDataPool` = `m_Datas 0x10`, `m_MaxVarCount 0x18`,
`m_Handlers 0x20`; `PRIDataPool` добавляет `m_Owner 0x28`,
`m_LOwner 0x30`, `m_ReplicationID 0x38`. Индексация подтверждена по
`GetDataUInt8` (0x71EA99C): `array+0x18` = длина, элементы с `+0x20`,
шаг 8.

Потребитель: `Cofi/Core/PriStrike.mm` (fix327).

## 11. Force-move канал (2026-12-13)

`Player.PGAFCIAIJKJ` @ **0x1188** — внешняя скорость, которую контроллер
прибавляет к движению каждый кадр.

- `Player.SetForceMoveVelocity(Vector3,uint)` `0x5BF0DB0`
- `Player.GetForceMoveVelocity()` `0x5B7ECAC`
- интегратор `0x5C91440`: `([player+0x2178]+0x48) * dt + [player+0x1188] * dt`
- `Player.GetPlayerForceMoveManager()` `0x5AF79EC` → `Player+0x1308`
- `CLFDDBIAOKA`: `m_Player 0x10`, `List<MLCFBCCLKEF> 0x18`,
  `List<KBEJIGKMNPD> 0x20`, `List<FMANMFPIGIK> 0x28`
- записи: `uint id 0x10`, `Vector3 vel 0x14`, `float ttl 0x20` (FMANMFPIGIK
  добавляет `float 0x24`, `HMGPJFPFGNN 0x28`)

Писателей ровно два (`0x6A3CC50`, `0x6A3D0F4`), оба в менеджере: между
событиями вектор не обнуляется. Потребитель: `Cofi/Core/Impulse.mm` (fix328).

## 12. Рендер-гейт аватара (2026-12-13)

`Player.CNELANECFHO` @ **0xB78** → `GCommon.BitArrayBoolean`
(`m_Value 0x10`, `m_InitialValue 0x14`, `m_Mode 0x18`).

- `mode 0` (`AND_TRUE`): виден ⇔ `m_Value == 0xFFFFFFFF`.
- `0xFFFFFDFB` — STREAMER/ZoneChange сброшены, модель скрыта.
- Обход: `match+0x148` → `DictionaryEntries 0x18` → `ArrayItems 0x20`,
  шаг `0x18`, `entry.value 0x10` = pawn.
- Потребитель: `Cofi/Core/ForceVisible.mm` (fix329).

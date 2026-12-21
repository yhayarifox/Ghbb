# Downkill (DownPlayer / PullEnemy) — разбор донора и перенос на ob56

Источник: `no_krw_task_for_pid.zip` → `sources/downplayer.mm` + `downplayer.h`.
Шапка файла прямо говорит, откуда взято: **порт OpenBrMods (PC)
`DownPlayer.cpp`**; Pull Enemy — порт `PullEnemy.cpp` проекта BLAZE.
Транспорт донора — `task_for_pid` (`no_krw`), у нас — kernel r/w; на механику
это не влияет, важны только адреса и порядок записей.

## 1. Что он делает

### 1.1 DownPlayer — локальный игрок (главное)

```
включили:  orig = rootPosition (читается ОДИН раз)
           frozen = orig - (0, depth, 0)      // depth слайдер 0.1..2.0, дефолт 0.9
каждый тик (5 мс): write(rootPosition, frozen)
           + если CCT резолвится: gravityScale = 0, velocity = 0
выключили: 20 записей orig по 10 мс, вернуть gravityScale, velocity = 0
```

Ключевое: **ничего не ресинкается и не перечитывается**. Захват один раз,
дальше только запись. Модель стоит под плоскостью, физика не стаскивает её
вниз, потому что гравитация выключена и скорость обнулена.

### 1.2 Переворот врага (пока стреляем)

```
для врага под прицелом: write(rootEntry + 32, scale с scale.y = -1)
при остановке/выключении: вернуть исходный scale
```

Позицию врага **не трогают** — он ходит как обычно, модель зеркалится вниз
вокруг корня и визуально уходит под плоскость. Каждый затронутый враг
запоминается в `touched{pos, scale}` и восстанавливается при выключении.
Корень каждый раз **пере-обходится** (`RootPosAddr`), адреса не кэшируются —
это то, что мы записали в правило после BUG-101.

### 1.3 Pull Enemy (магнит)

```
пока стреляем и цель валидна:
  cur = rootPosition(target)
  cam = getPositionExt(myPawn + MainCameraTransform)
  dir = кватернион AimRotation * (0,0,1), нормализовать
  proj = dot(cur - cam, dir)
  final = cam + dir*proj                     // проекция на линию огня
  XZ клампится ±5 м от исходной позиции, Y = исходный
  write(rootPosition(target), final)
  + radius капсулы CCT = 4.0                 // хитбокс торчит сквозь укрытие
```

## 2. Адресная цепочка и соответствие ob56

Донор (OB55):

```
Player → hip-нода → +0x10 (inner) → +0x38 (matrix), +0x40 (index)
matrix → +0x18 (list), +0x20 (indices)
entry = list + 48*rootIndex;  rootIndex = подъём по indices до parent < 0
TMatrix = { Vector4 position; Quaternion rotation; Vector4 scale; }  // 48 B
```

Наш ob56 (`GameOffsets.h`, `UnityMath.mm:GXGetPositionExt`) — **тот же
layout, один в один**:

| донор OB55 | ob56 | значение |
|---|---|---|
| `kTransformInner 0x10` | `UnityObjectCachedPtr 0x10` | компонент → нативный объект |
| `kTransformMatrix 0x38` | `TransformAccess 0x38` | matrix |
| `kTransformIndex 0x40` | `TransformIndex 0x40` | index |
| `kMatrixList 0x18` | `TransformData 0x18` | list |
| `kMatrixIndices 0x20` | `TransformParents 0x20` | indices |
| `kPhysCCT 0x268` | `PlayerPhysicalCCT 0x2E0` | CCT |
| `kPhysCCT_Velocity 0x17C` | `PhysicalCCTVelocity 0x17C` | velocity |
| `kMainCameraTransform 0x3E8` | `PlayerMainCameraTransform 0x460` | камера |
| `kAimRotation 0x614` | `PlayerAimRotation 0x68C` | прицел |

То есть писатель позиции у нас уже есть — `list + 48*index` пишется прямо,
как `Vector3` (позиция) и `+32` (scale). `getPositionExt` читает ровно этот
же слот, значит запись видит и рендер, и пакет движения (пакет читает
`Entity.get_Position` → трансформ, см. fix309).

## 3. Зачем это нам

1. **Писатель позиции.** Это то, чего не хватало для ступенчатого
   телепорта: `TransformData + 48*rootIndex` — данные, кода не трогаем.
2. **ULTIMATUM-VISIBILITY.** DownPlayer и есть ответ на «враг не должен
   видеть обычное движение»: модель уходит на `depth` под плоскость и
   замирает, ты при этом стреляешь. Это дешевле и надёжнее, чем ловить
   серверную тень.
3. **Enemy flip** — враг визуально под плоскостью, его модель
   переворачивается; полезно как «down»-эффект, не трогая его позицию.

## 4. Риски и что проверить на ob56 перед портом

- **CCT.** В логе 19.12 (`REVERSE-down-pose.md`) `PlayerPhysicalCCT 0x2E0`
  в матче не резолвился (`g=-1 sc=-1 gh=-1`). У донора CCT — только
  подстраховка от падения; основное — запись каждые 5 мс. Порт должен
  работать и без CCT, но с CCT стабильнее.
- **`gravityScale 0x4C` и `radius 0x2C`** в ob56 не подтверждены — это
  OB55-адреса. Перед записью сверить по `docs/ob56-symbols.tsv.gz` /
  `dump.cs`, иначе не писать (правило BUG-101: не писать в чужой объект).
- **CPU.** Донор тикает 5 мс (200 Гц). У нас каждый тик — kernel-rw
  чтение+запись. Ставить 10–16 мс и уважать `FeatureCpuThrottled()`
  (правило fix25: watchdog бьёт на 80% ядра).
- **Восстановление.** Адрес корня не кэшировать: пере-обходить цепочку
  каждый раз (донор так и делает). При смене pawn — сброс, старый объект
  мог быть освобождён (BUG-101/105).
- **Запись scale врагу** — только пока стреляем, иначе враг «пляшет»
  перевёрнутым.

## 5. План порта (если делаем)

1. `Cofi/Core/TransformWrite.h/.mm`: `RootEntryAddr(transformComp, &entry)`
   (цепочка как в `GXGetPositionExt`, но с выходом на адрес записи) и
   `WriteEntryPosition/WriteEntryScale`.
2. `Cofi/Core/DownPlayer.mm`: воркер по схеме донора (захват один раз,
   тик 12 мс, restore 20×10 мс), тумблер `renew.downPlayer` + слайдер
   глубины.
3. Enemy flip — в тот же воркер, цель берётся из текущего таргета ESP.
4. Pull Enemy — отдельный тумблер, клампинг ±5 м, радиус 4.0 только если
   `radius`-оффсет подтверждён.
5. Проверка: сначала только локальный DownPlayer (без врагов), лог
   `[DOWN] entry=… y=… depth=…`, потом flip, потом pull.

## 6. Что проверено, а что нет

- Проверено по коду: цепочка трансформа совпадает с нашей 1:1; пакет
  движения читает ту же позицию (fix309, дизасм `BGGNICPOCNF`).
- Не проверено: `gravityScale`, `radius`, поведение CCT в ob56; влияние
  записи root-позиции на локальную камеру/физику (у донора это OB55).

# 20G75 (iPhone 13 / 16.6, T8101) — разбор по настоящему kernelcache

Источник: `iPhone13,2,iPhone13,3_16.6_20G75_Restore.ipsw`
(`https://updates.cdn-apple.com/2023SummerFCS/fullrestores/042-17911/44B7CA34-2785-49D8-8BDB-D435C1B4A3B0/...`),
частичный ZIP-range → `kernelcache.release.iphone13` (17 931 374 B, deflate)
→ IM4P/LZFSE → Mach-O 57 491 456 B (arm64e, `__TEXT_EXEC` 39 МБ).

Сегменты (vmaddr):

| сегмент | vmaddr | size | fileoff |
|---|---|---|---|
| `__TEXT` | `0xfffffff007004000` | 0x8000 | 0x0 |
| `__PRELINK_TEXT` | `0xfffffff00700c000` | 0x888000 | 0x8000 |
| `__DATA_CONST` | `0xfffffff007894000` | 0x4e0000 | 0x890000 |
| `__TEXT_EXEC` | `0xfffffff007d74000` | 0x255c000 | 0xd70000 |
| `__DATA` | `0xfffffff00a488000` | 0x1d4000 | 0x3484000 |

Символов нет (LC_SYMTAB отсутствует, `__PRELINK_INFO` — только XML
с 258 kext-ами). Поэтому адрес → код, а не адрес → имя.

## Паника 2026-12-21 11:02:14 (`panic-full-…-110214`)

```
pc  0xfffffff01f0bccdc   text exec base 0xfffffff01f0bc000   → offset 0xCDC
esr 0x96000046 (write, level 2)   x0=x3=0xfffffff576d4c5e8   x2=0x18
```

`__TEXT_EXEC+0xC60`:

```
fffffff007d74c60  pacibsp
fffffff007d74c64  stp  x29, x30, [sp, #-0x10]!
fffffff007d74c6c  and  x1, x1, #0xff
fffffff007d74c70  mov  x3, #0x101010101010101
fffffff007d74c74  mul  x1, x1, x3
fffffff007d74c78  mov  x3, x0
...
fffffff007d74cdc  str  x1, [x3], #8      ← fault
```

Это **`memset(dst, c, len)`**. То есть ядро вызвало
`memset(0xfffffff576d4c5e8, 0, 0x18)` — 24 байта по невалидному адресу.

24 байта — это `sizeof(struct ipc_entry)` (xnu-8796: `ie_object` 8,
`ie_name` 4, `ie_index` 4, `ie_bits` 4, `ie_request` 4). Тот же размер
`ipc_entry_alloc()` зануляет при выдаче новой записи. Значит испорчена
таблица `ipc_space`, через которую ядро берёт `&table[index]`.

Обратите внимание на адрес: `0xfffffff5_76d4c5e8` против нормального
`0xffffffe5_76d4c5e8` — разница ровно в бите 36 (`0x1000000000`).
Бит 36 — это `zone_mask` для `t1sz_boot = 0x1B` в `kalloc_array_decode`
(на этом устройстве XPF отдаёт `0x19`, лог `[xpf] t1sz_boot: 0x19`,
то есть маска `1<<38`). Любой путь, который применил декод
kalloc-array к **обычному** указателю (или с чужой маской), даёт
ровно такой сдвиг — и следующая запись ядра уходит в дыру.

## Паника 2026-12-21 11:03:54 (`panic-full-…-110354`)

```
pc 0xfffffff01f2da260  base 0xfffffff01f228000 → offset 0xB2260
esr 0x96000006 (read, level 2)
```

0xB2260 — известный класс BUG-103/108: `rip6_detach` → `zfree` на
`inp6_icmp6filt`, который указывает в чужую память (внутрь pcb или на
последний прочитанный адрес). Любой teardown сокета в таком состоянии
падает.

## Что из этого следует

1. Оба класса паник — про **чужой указатель, попавший в ядро из наших
   структур**: либо в `ipc_space.is_table`, либо в `inp6_icmp6filt`.
2. `inp6_icmp6filt` rw-сокета теперь восстанавливается после **каждой**
   операции (`krw_restore_rw_filter`, fix315), а не живёт испорченным всю
   сессию. Остаётся испорченным только control pcb — его мы никогда не
   закрываем (fix314), а `setsockopt` по нему пишет 32 байта в исходный
   объект фильтра, что безопасно.
3. `ipc_space.is_table` на 20G75 **не декодируется** ни одним из наших
   способов: в логе `[STABLE] ipc? off=0x300 … tbl[raw=0xecbdfe24cac28026
   paci=0xffffffa4cac28026 smr=0xffffffa4cac28020]`. Это не мешает работе
   (`ipc_entry_lookup_for_task` проверяет каждый хоп и возвращает 0),
   но и не подтверждает layout. Проверка `[STABLE] itk_space` поэтому
   FAIL — это статус «не подтверждено», а не «сломано».

## Подтверждено на этом kernelcache

| что | значение | как проверено |
|---|---|---|
| `__TEXT_EXEC+0xCDC` | `memset` | дизасм |
| `__TEXT_EXEC+0xB2260` | teardown-класс `zfree` | совпадение с BUG-103 |
| `t1sz_boot` | `0x19` | `[xpf]` в логе |
| `task.itk_space` | `0x300` | значение по 0x300 — валидный ipc_space, `[STABLE]` |

## Что ещё нужно проверить (следующий шаг)

- `ipc_space.is_table` (сейчас 0x20): найти `ipc_entry_lookup` в
  `__TEXT_EXEC` по вызову `memset(…,0x18)` + доступу к таблице
  (`madd` с множителем 24) и снять реальный offset и кодировку.
- `thread`-профиль 20G75 (`t_tro 0x370`, `ctid 0x418`, `kstackptr 0xf0`,
  `mutex 0x3a0`, `ast 0x340`, `guard 0x318`) — подтверждается только
  рантайм-пробами из `[STABLE]`/`rc16` (в логе 10:41 все hop-ы сошлись,
  канал открылся).

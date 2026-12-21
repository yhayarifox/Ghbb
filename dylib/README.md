# Monite dylib (payload)

In-game payload for Free Fire TH (`com.dts.freefireth`): menu, ESP, silent aim,
il2cpp offset table, WebSocket client.

* Upstream: `okphong582-png/33e`, branch `build/monite-ffth-1.132.1-20261215`
* Built for game build 1.132.1 (OB55). Target: OB56 (1.135.1).

## Build

Theos, arm64:

```bash
cd dylib/monite
make clean package FINALPACKAGE=1 FOR_RELEASE=1
# artifact: packages/Monite.dylib (ldid-signed by the Makefile when available)
```

CI does the same in `.github/workflows/build-dylib.yml`.

## Offsets

`Cheat/Offsets.cpp` holds two kinds of numbers:

* method RVAs (≥ `0x100000`) — change on every game build;
* field offsets (< `0x100000`) — stable unless the class layout changed.

Migration to OB56 is automated for methods:

```bash
python3 tools/offsets_migrate/migrate_offsets.py \
  --old-script ob55/script.json.gz --new-script ob56/script.json.gz \
  --offsets dylib/monite/Cheat/Offsets.cpp \
  --out dylib/monite/OFFSETS-OB55-to-OB56.md
```

Result: 48/49 method offsets resolved; the remaining one is unused in the
source. The two hard cases are solved structurally:

| symbol | resolution |
|---|---|
| `GetLocalPlayer` | class obfuscated per build. `GameFacade.CurrentMatch` returns the match class, so the new return type (`COW.GamePlay.HGLGCJPLLHH`) identifies it; the method is the first of the two `Player*`-returning no-arg methods, in both builds. Result `0x5e5b124`. |
| `Player_TakeDamage` | overloaded; picked by return type (`int32_t`) and argument count (10). Result `0x5b923dc`. |
| `SilentAim_VTableMethod` | declared but never referenced — nothing to migrate. |

Remaining verification: the 27 field offsets are assumed layout-stable and
still need a `dump.cs` check, and every value needs a device run.

## Entry point

The payload may export

```c
void ds_injector_entry(uint64_t handle);
```

The injector calls it after a successful `dlopen` (runs in the target process).
Without it, the dylib's constructors run as usual.

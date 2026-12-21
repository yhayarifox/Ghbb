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

Result: 46/49 method offsets resolved automatically. The three that need
structural matching are listed at the end of the generated report:

| symbol | old symbol | why unresolved |
|---|---|---|
| `GetLocalPlayer` | `COW.GamePlay.JMAGGLCNGIG$$IKKLCLKFBHM` | obfuscated class name changes per build |
| `Player_TakeDamage` | `COW.GamePlay.Player$$TakeDamage` | overloaded method, signature embeds obfuscated types |
| `SilentAim_VTableMethod` | `COW.GamePlay.MDPBNKPCGNG$$IONEHPNFAJD` | obfuscated class name changes per build |

The next step for those three is class fingerprinting: match the old class's
field layout (name-independent offsets and types from `dump.cs`) against the
new dump, then take the method with the same ordinal/shape.

## Entry point

The payload may export

```c
void ds_injector_entry(uint64_t handle);
```

The injector calls it after a successful `dlopen` (runs in the target process).
Without it, the dylib's constructors run as usual.

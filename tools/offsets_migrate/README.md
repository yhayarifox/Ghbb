# Offset migration (il2cpp game builds)

`migrate_offsets.py` rewrites the method RVAs in
`dylib/monite/Cheat/Offsets.cpp` from one Free Fire build to the next and
reports the field offsets that need a human look.

## Inputs

Two il2cppdumper `script.json` files (old and new build). In the parent project
they live in the dump branches of `gireevbatyr2-a11y/DSWUnity-15-26`:

```bash
git -C DSWUnity-15-26 show origin/dump/ob55-20261207:dump/ob55/script.json.gz > ob55-script.json.gz
git -C DSWUnity-15-26 show origin/dump/ob56-20261216:dump/ob56-20261216/script.json.gz > ob56-script.json.gz
```

## Run

```bash
python3 tools/offsets_migrate/migrate_offsets.py \
  --old-script ob55-script.json.gz --new-script ob56-script.json.gz \
  --offsets dylib/monite/Cheat/Offsets.cpp \
  --out dylib/monite/OFFSETS-OB55-to-OB56.md \
  --old-label OB55 --new-label OB56 \
  [--emit-cpp /tmp/Offsets.ob56.cpp]
```

`--emit-cpp` writes a candidate `Offsets.cpp`; it is never committed blindly —
review the report first.

## Matching order

1. exact `(name, signature)` in the new dump;
2. unique `name` (signatures embed obfuscated type names that change per build);
3. unique *signature shape* with obfuscated identifiers collapsed to `X`;
4. otherwise the entry is reported with its candidates.

## Current result (OB55 → OB56)

`48/49` methods resolved. Unresolved: `GetLocalPlayer`, `Player_TakeDamage`,
`SilentAim_VTableMethod` — all three belong to classes whose names are
obfuscated per build, so shape matching is ambiguous. The fix is class
fingerprinting from `dump.cs` (field offsets/types are name-independent), which
is the next tool to add here.

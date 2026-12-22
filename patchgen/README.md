# patchgen — dump → `Assembly-CSharp-patch.bytes`

Vendored from `dtnhan205/proxymenu` (`project-freefire_c#`); see
`docs/IFIX-ARCHITECTURE.md` for why this replaces the dylib payload.

## Pipeline

```
dump.cs ──► tools/update_from_dump.py ──► generated/bindings.tsv + generated/ESPLogic.cs
        ──► tools/prepare_compiler.py ──► build/compiler-src (opcode table from the dump)
        ──► csc + src/WeaveEsp.cs (Mono.Cecil) ──► build/Assembly-CSharp-patch.bytes
        ──► tools/verify_ifix_patch.py ──► dist/Assembly-CSharp-patch.bytes
```

`src/WeaveEsp.cs` injects the ESP/aim logic into the dummy `Assembly-CSharp.dll`
and hands the result to the vendored `vendor/InjectFix` builder, which serialises
it into the patch format the game's VM reads. `src/ESPLogic.template.cs` is the
feature source; `update_from_dump.py` rewrites the obfuscated names for a new
build.

## Requirements

- Python 3.9+
- A C# compiler. `build.ps1` hardcodes Windows `csc.exe`; on Linux/macOS use
  `mono` (`mcs`) or a `dotnet` project that references
  `vendor/InjectFix/ThirdParty/Mono.Cecil.dll`. **This port is not done yet.**
- `baseline/DummyDll/Assembly-CSharp.dll` and `baseline/DummyDll/IFix.Core.dll`
  from the target build (both are inside `dump/ob56-*/DummyDll`).

## Run (current, Windows)

```powershell
./build.ps1 -DumpPath ../dump/ob56-20261216/dump.cs
```

## Verified against OB56

```bash
python3 tools/verify_ifix_patch.py --dump ../dump/ob56-20261216/dump.cs \
    baseline/Assembly-CSharp-patch-neutral.bytes
# dialect target-flag-v1, 0 errors
```

That proves the vendored format and opcode dialect match Free Fire 1.135.1.

## Open items

1. Re-derive `bindings.tsv` for OB56 — the template targets 1.132.x; a run
   against the 1.135.1 dump yields only 21 mappings, all unvalidated.
2. Make the compiler step portable (`mcs`/`dotnet`) so CI can build the patch.
3. Check the on-disk `localConfig.json` form (plaintext vs `LocalConfigCrypto`).

# Dumps

One directory per game build. `patchgen` consumes `dump.cs` and the dummy
assemblies.

| build | game | iOS | source |
|---|---|---|---|
| `ob56-20261216` | 1.135.1 (OB56) | any that runs 1.135.1 | `DSWUnity-15-26` branch `dump/ob56-20261216` |

```bash
./dump/fetch_dump.sh                     # OB56 artifacts (~110 MB)
```

Files: `dump.cs`, `DummyDll/Assembly-CSharp.dll`, `DummyDll/IFix.Core.dll`,
`script.json`, `global-metadata.dat`. Dumps are not committed (see
`.gitignore`); the fetch script pulls them from the dump branch.

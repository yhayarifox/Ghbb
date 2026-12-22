# Project memory

- **Active line (2026-12-22): branch `il2cpp-patch` in `Ghbb`.** Cheat is a
  Tencent InjectFix patch (`Assembly-CSharp-patch.bytes`) run by Free Fire's own
  IFix VM. No dylib, no re-sign, no bundle change. Old `builder/`+`dylib/` line
  is retired (integrity failures + 1.02 GiB IPA cost TrollStore 17 GB of writes).
- Delivery: patcher app (`app/`, 3105 from PlexusVN/aimlock-hzz, deployment
  target 15.0) writes `Documents/localConfig.json {"testCodePatch":true}` +
  `Documents/Assembly-CSharp-patch.bytes` into the FF container.
- FF 1.135.1 ships a hardened IFix fork: 181 shuffled opcodes, `PatchEnvelope`
  with Magic+signature, `PatchManager.OptimizeLoadVerified`. Unsigned patches
  only load via `OptimizeLoad` while `GameConfig.TestCodePatch` is true.
- `patchgen/` (vendored from dtnhan205/proxymenu): `tools/verify_ifix_patch.py`
  passes on the OB56 dump (dialect `target-flag-v1`, 0 errors) — patch format
  matches the title. `tools/update_from_dump.py` runs but only emits 21
  unvalidated bindings; the template targets 1.132.x.
- Compiler step is Windows-only (`build.ps1` -> `csc.exe`); portable mcs/dotnet
  build is TODO.
- OB56 dump artifacts live in Ghbb release `dump-ob56` (dump.cs.gz,
  DummyDll.tgz); source of truth DSWUnity-15-26 branch `dump/ob56-20261216`
  (private — a CI token of another repo cannot read it; encode `ref` slashes).
- The 3105 app's `ExploitSupportPolicy` only covers 17-18.7.1 + 26/27; iOS 15/16
  need the DarkSword bands from `DSWUnity-15-26/Cofi/kexploit` merged in.
- macOS CI cancelled jobs after ~15 min with no steps; app workflow is
  dispatch-only for now.

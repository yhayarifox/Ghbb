# Project memory

- **Active line (2026-12-22): branch `il2cpp-patch` in `Ghbb`.** The cheat is a
  Tencent InjectFix patch run by Free Fire's own IFix VM. No dylib, no re-sign,
  no bundle change. Old `builder/`+`dylib/` line retired.
- **Delivery (confirmed by a recovered working injector):** write
  `<persistentDataPath>/localconfig.json` = `{"testCodePatch":true,"resetGuest":true}`
  (lowercase name, 40 B) and `<persistentDataPath>/Assembly-CSharp-patch.bytes`
  into FF's data dir. iOS `persistentDataPath` = `<container>/Documents`.
  `testCodePatch` is what lets the VM load an unsigned patch.
- **A working reference patch exists and verifies against our OB56 dump**:
  `Lixense/ff-ace-anticheat-analysis` `teamproxy/payload_modes/ALL01_*_Assembly-CSharp-patch.bytes`
  (20 867 B, 2 VM methods, 88 externals, 53 strings, ESP via canvas + COW.GamePlay.Player).
  Only warnings are Android-only externals.
- The aimlock artifact the user downloaded is **not** raw patch bytes: it is an
  encrypted UnityFS AssetBundle (Unity 2018.4.12f1, UnityCN key index 4) for the
  native `CodePatch` loader (`CodePatch/Assembly-CSharp-patch`). Key is in
  UnityFramework; UnityPy's metadata-derived brute force returns None.
- FF 1.135.1's IFix fork: 181 shuffled opcodes, `PatchEnvelope` with signature,
  `PatchManager.OptimizeLoadVerified`; `verify_ifix_patch.py` handles the dialect
  (`target-flag-v1`).
- `patchgen/` from dtnhan205/proxymenu; compiler step is Windows-only (`csc.exe`).
  OB56 dump lives in Ghbb release `dump-ob56`; source DSWUnity-15-26 branch
  `dump/ob56-20261216` (private; encode `ref` slashes as %2F).
- **CI**: `patchgen` green. `app` runs a ubuntu validator (`tools/check_app_project.py`)
  because macOS jobs here queue ~15 min and get cancelled without a runner; the
  IPA is built locally with `app/build.sh` (needs Xcode).
- 3105 app: target `3105`, product `NovaX.app`, bundle id
  `com.apple.mobile.MobileHouseArrest`, deployment target now 15.0.
  `ExploitSupportPolicy` covers 17-18.7.1 + 26/27 only; 15/16 needs the DarkSword
  bands from `DSWUnity-15-26/Cofi/kexploit`.

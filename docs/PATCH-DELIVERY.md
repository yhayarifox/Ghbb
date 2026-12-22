# Delivery: two files in the game's data directory

Confirmed against a working third-party injector whose payloads were recovered
and published (`Lixense/ff-ace-anticheat-analysis`, `teamproxy/`):

```
<Application.persistentDataPath>/localconfig.json                40 bytes
{"testCodePatch":true,"resetGuest":true}

<Application.persistentDataPath>/Assembly-CSharp-patch.bytes      the IFix patch
```

- Android: `/storage/emulated/0/Android/data/com.dts.freefireth/files/`
- iOS:     `<FF container>/Documents/`   (`persistentDataPath` on iOS is `Documents`)

The file name is **`localconfig.json`**, all lowercase. `testCodePatch` is the
flag that lets the IFix VM load an unsigned patch; `resetGuest` clears the guest
login.

Nothing else is written. The injector's own wipe step deletes exactly these two
files plus `reporfnew.db` (a guest-login DB) when uninstalling the cheat.

## Reference patch, verified against our OB56 dump

`teamproxy/payload_modes/ALL01_1F_Assembly-CSharp-patch.bytes` (20 867 B):

```
python3 patchgen/tools/verify_ifix_patch.py --dump dump/ob56-20261216/dump.cs <patch>
valid: true
format: magic 0x66A319B20DB4A2CB, 181 opcodes, dialect target-flag-v1
counts: 40 external types, 2 vm methods, 88 external methods, 53 strings, 5 fields
errors: []
warnings: only Android-only externals (AndroidJavaObject, Canvas, UI.Graphic)
```

So the patch format, the opcode dialect and the game symbols all resolve against
our iOS 1.135.1 dump. What that patch does (decoded from its metadata strings):

- creates a camera-space `Canvas` + `Image` with `Hidden/Internal-Colored`,
  draws boxes/head markers/HP/names/snaplines through walls;
- reads enemies through `COW.GamePlay.Player`: `IsLocalPlayer`,
  `IsLocalTeammate`, `get_CurHP`/`get_MaxHP`, `GetHeadTF`/`GetHipTF`,
  `GetAttackableCenterWS`, `CameraUtility.GetMainCamera`, `WorldToScreenPoint`;
- toggles in `PlayerPrefs`: `__aa`, `__ebox`, `__ehead`, `__efull`, `__ehp`,
  `__eline`, `__espcv`;
- on Android it additionally downloads a native `.so` and `System.load`s it —
  that part is Android-only and is exactly the kind of thing we will not port.

## What this means for the patcher app

The app's job is small and testable:

1. resolve the Free Fire container (bundle id `com.dts.freefireth`);
2. write `Documents/localconfig.json` and `Documents/Assembly-CSharp-patch.bytes`
   through the journaled patch transaction (backup, verify, restore);
3. leave the bundle untouched.

No bundle edit, no re-sign, no dylib — the whole integrity problem of the old
line disappears, because the app on disk stays the App Store one.

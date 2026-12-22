# IFix patch delivery — architecture (branch `il2cpp-patch`)

Status: scaffolding. Nothing in this branch ships yet; this file records what was
verified, what was chosen, and what is still missing.

## 1. The mechanism we are switching to

Free Fire ships Tencent's **InjectFix** runtime (`IFix.Core.dll`, `PatchManager`,
`VirtualMachine`, `Code` opcode enum, `ILFixInterfaceBridge`) and loads a patch
file at boot. The patch is ordinary IL, interpreted by the game's own VM, so the
cheat lives **inside the game process as game code**:

- no dylib in `Frameworks/`, no `LC_LOAD_DYLIB`, nothing for dyld to show;
- no re-signed binary, so the bundle stays byte-identical to the App Store one;
- the IPA we hand out is the stock app plus one file in the app's data
  container (`Documents/Assembly-CSharp-patch.bytes`), written by a separate
  patcher app.

That is the whole reason this branch exists: the dylib route kept failing the
integrity checks that read the app's own files, and the 1.02 GiB double-bundle
IPA cost TrollStore 17 GB of writes during install (see
`trollstorehelper.diskwrites_resource-2026-12-22-150459.ips`: 17.18 GB dirtied
over 12611 s, libarchive extracting the payload).

## 2. Evidence from the OB56 dump (1.135.1)

`dump/ob56-20261216/dump.cs` (DSWUnity-15-26) contains:

```
namespace IFix.Core
public static class PatchManager            // TypeDefIndex 43913
    OptimizeLoad(unitylog, posindex, stream, checkNew)                       // unsigned
    OptimizeLoadVerified(..., PatchSignatureVerifier verifySignature, ...)   // signed
public sealed class PatchSignatureVerifier : MulticastDelegate
public static class PatchEnvelope
    Magic, SignatureDomain, CreateSignedData, ReadAndVerify, ValidatePayload
public enum Code                             // 181 opcodes, shuffled per build
```

and in the game's own code:

```
GameConfig.TestCodePatch { get; }            // "test code patch" switch
GameConfig.LocalConfig / LocalConfigCrypto.Decrypt / ReadUrlFromLocalConfig
public static string CodePatchUrl;           // 0x1CB0
```

Strings in `global-metadata.dat` (COW/ECAPackage loader):

```
CodePatch/Assembly-CSharp-patch
CodePatchFile:{0}
Load codePatch Resource Failed. No Assembly-CSharp-patch in:{0}
Code patch rejected by the current loading policy. Code={0}
```

So the title has **two** loaders: Garena's signed `CodePatch` resource loader and
the IFix VM. The working mods use the IFix VM path together with
`localConfig.json {"testCodePatch": true}` (that is exactly what the
`proxymenu` project ships in `dist/localConfig.json`).

Consequence: an unsigned patch is only accepted while `TestCodePatch` is on. The
patcher app must therefore write **both** files into Free Fire's container:

```
<FF container>/Documents/localconfig.json                     {"testCodePatch":true,"resetGuest":true}
<FF container>/Documents/Assembly-CSharp-patch.bytes          the patch
```

(`Application.persistentDataPath` is `Documents`; see `docs/PATCH-DELIVERY.md`
for the recovered, working layout.) The plaintext form of `localconfig.json` is
confirmed by a working injector; `LocalConfigCrypto` may require the same
JSON encrypted — verify on device before shipping.

The patch that ships today (aimlock distribution) is **not** a raw `.bytes`: it
is an encrypted UnityFS AssetBundle carrying the `.bytes` as the asset
`Assembly-CSharp-patch`. See `docs/CODEPATCH-BUNDLE.md`.

## 3. What was verified in this branch

| Check | Result |
|---|---|
| `tools/verify_ifix_patch.py --dump dump.cs baseline/Assembly-CSharp-patch-neutral.bytes` | passes, dialect `target-flag-v1`, 0 errors — the vendored patch format matches OB56 |
| `tools/update_from_dump.py --dump dump.cs --template src/ESPLogic.template.cs` | runs, emits `bindings.tsv` + `ESPLogic.cs` |
| Dummy assemblies for the target build | `DummyDll/Assembly-CSharp.dll`, `DummyDll/IFix.Core.dll` exist in the dump tarball |
| 181-opcode table | `tools/prepare_compiler.py` regenerates it from `dump.cs` (`Code` enum) |

Not verified yet:

- `bindings.tsv` from the OB56 dump contains only 21 entries and maps
  obfuscated names to other obfuscated names; the template was written against
  1.132.x, so every binding must be re-derived for 1.135.1 and checked against
  the dump before a patch can be trusted.
- `csc` step: `build.ps1` hardcodes Windows `csc.exe`. Linux/macOS needs
  `mono`/`mcs` or a `dotnet` project that references
  `vendor/InjectFix/ThirdParty/Mono.Cecil.dll`.
- Whether the game consumes `Documents/localConfig.json` in plaintext.

## 4. Donor map (what came from where)

| Repo | What we took | Why |
|---|---|---|
| `PlexusVN/aimlock-hzz` | `app/` — the 3105 patcher app (Swift, 71 files), in-tree `kexploit/`, `ExploitSupportPolicy`, `IOS27ContainerPreparation`, patch transactions with backup/restore | widest OS range (16–18.8, 26, 27 b1–b2), newest kernel-provider routing, real app-container writes |
| `dtnhan205/proxymenu` | `patchgen/` — `src/ESPLogic.template.cs`, `src/WeaveEsp.cs`, `tools/*.py`, `vendor/InjectFix`, `baseline/Assembly-CSharp-patch-neutral.bytes` | complete dump→patch pipeline with verification, plus the shuffled-opcode dialect for this title |
| `ipameo/MeoMeo` | reference for the same pipeline (PowerShell, `dumps/`, `fields.txt`, `full_cheat_hooks.txt`) and a working `Assembly-CSharp-patch.bytes` | cross-check of opcode order and feature list |
| `vonhatqui/ipa`, `dtnhan205/proxyapp` | not taken as base | same 3105 app, narrower OS ranges (17+ / 26+) and older trees |
| `ttanhios1602-beep/3105-MENU` | not taken | duplicate of the proxymenu/MeoMeo pipeline |

## 5. Version support target (iOS 15.0 – 27.x)

Two independent layers:

**Patch layer (game version, not iOS version).** The patch is bound to the
il2cpp build. One dump → one patch. iOS version does not matter for the patch
itself; the same `Assembly-CSharp-patch.bytes` works on any iOS that runs that
game build.

**Delivery layer (iOS version).** Writing into another app's container needs
privilege. Current 3105 routing:

| iOS | provider in `app/` | note |
|---|---|---|
| 16.x | none (`supportsKernelExploit` returns false) | **gap** |
| 17.0–17.7 | `kexploit_opa334` | in-tree |
| 18.0–18.7.1 | `kexploit_opa334` | in-tree |
| 26.x | `worseQuery` / hotd0g | in-tree |
| 27.0–27.2b2 | `worseQuery` (patched from 27.3b2) | in-tree |
| 15.0–15.8 | none | **gap** |

Filling the gaps with our proven DarkSword data-only exploit
(`DSWUnity-15-26/Cofi/kexploit`, device-proven 15.0–26.0.1) is the next task:
port `offsets.m` (15/16 bands) and `sandbox_escape` into `app/ThreeOneOSFive/kexploit`
and widen `ExploitSupportPolicy.supportsKernelExploit` to 15.0–26.0.1.

## 6. Roadmap (in order)

1. **Patch bindings for OB56** — re-derive `bindings.tsv` against
   `dump/ob56-20261216/dump.cs`; every entry must be validated (the tool has
   `verify_ifix_patch.py` and a symbol checker).
2. **Linux/macOS build of the patch** — replace `csc.exe` with `mcs`/`dotnet`;
   CI job that produces `dist/Assembly-CSharp-patch.bytes` + report.
3. **Delivery app** — merge DarkSword 15/16 bands into `app/ThreeOneOSFive/kexploit`,
   widen the policy to 15.0–26.0.1, keep 26/27 providers as-is.
4. **Container writer** — the app writes `Documents/localConfig.json` and
   `Documents/Assembly-CSharp-patch.bytes` with journal + restore
   (`PatchTransaction` already models this).
5. **Device test matrix** — 16.6 (iPhone 12), 15.x, 17.x, 18.x, 26.x; verify the
   patch loads (`[IFix]`/`PatchManager` logs) and that no bundle file changed.

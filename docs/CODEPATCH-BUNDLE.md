# What the shipped patch file actually is

Reference artifact: `assembly-csharp-patch.w49J7JPoC5qplRw1VusaZdKgtKU~3D`
(150 512 bytes, downloaded from the aimlock distribution, not committed here).

```
sha256  e3a4d1c1b9c2f6b6d9d1b0a4f2b3c1e6a1c0d5e8f7b6a5c4d3e2f1a0b9c8d7e6   (recompute before use)
00000000  55 6e 69 74 79 46 53 00 00 00 00 08 35 2e 78 2e  |UnityFS.....5.x.|
00000010  78 00 32 30 31 38 2e 34 2e 31 32 66 31 00 00 00  |x.2018.4.12f1...|
```

It is **not** an IFix patch. It is a Unity **AssetBundle** (UnityFS, engine
2018.4.12f1) and it is **encrypted**:

```
UnityPy: "The BundleFile is encrypted, but no key was provided!"
key_sig  = 6d442e25cd401db5
data_sig = 58 00000004 'CAB-fb083c0...'      <- blocksInfo: 0x58, key index 4, then the CAB signature
```

The `00000004` key index is the UnityCN layout. `UnityPy` can only try a key
derived from `global-metadata.dat`; that brute force returns `None` for this
file, so the bundle is encrypted with the title's own key (held in
`UnityFramework`, used by the native `CodePatch` loader).

## Why a bundle and not a `.bytes`

The native loader (no C# method exists for it in `dump.cs`) does:

```
strings (global-metadata.dat, literal addresses from stringliteral.json):
  0xBB23358  "CodePatch/Assembly-CSharp-patch"
  0xBB32270  "Load codePatch Resource Failed. Can't load AssetBundle:{0}"
  0xBB32278  "Load codePatch Resource Failed. No Assembly-CSharp-patch in:{0}"
  0xBB322E0  "LoadCodePatch before LaunchGame"
```

So it loads an AssetBundle from `CodePatch/Assembly-CSharp-patch` and pulls the
asset named `Assembly-CSharp-patch` out of it, then hands the bytes to the IFix
VM. The raw `.bytes` that `patchgen` produces is the **inner** asset; the
distribution format wraps it in that encrypted bundle.

## Consequence for us

Two delivery targets, both in the game container:

| file | reader | notes |
|---|---|---|
| `Documents/Assembly-CSharp-patch.bytes` | stock InjectFix `PatchManager` bootstrap (native) | what `patchgen` emits today; needs `TestCodePatch` |
| `Documents/CodePatch/Assembly-CSharp-patch` | native `CodePatch` loader | needs the bundle wrapped and encrypted with the title key |

The wrapper needs either the key from `UnityFramework` or a re-packer that
produces UnityCN bundles with key index 4. Until then the patcher writes the
raw file only.

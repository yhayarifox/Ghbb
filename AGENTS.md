# AGENTS.md — BlackSword, IFix-patch line (branch `il2cpp-patch`)

Previous line (`builder/` + `dylib/`, one re-signed IPA with a payload dylib)
is retired: it kept failing the game's own-file integrity checks and its
1.02 GiB double-bundle IPA cost TrollStore 17 GB of writes per install.

## What this branch is

A patcher app plus a patch generator. The cheat is a **Tencent InjectFix patch**
(`Assembly-CSharp-patch.bytes`) executed by the game's own IFix VM. Nothing in
the Free Fire bundle changes: no dylib, no load command, no re-sign.

```
patchgen/   dump.cs -> Assembly-CSharp-patch.bytes   (vendored from proxymenu)
app/        3105 patcher (Swift) -> writes the patch into Free Fire's container
            (vendored from PlexusVN/aimlock-hzz)
dump/       fetch scripts for the OB56 (1.135.1) il2cpp dump
docs/IFIX-ARCHITECTURE.md   mechanism, evidence, gaps, roadmap
```

## Hard rules

- **One dump, one patch.** The patch is bound to the il2cpp build; a game update
  needs a new dump and a new `bindings.tsv`. Never reuse a patch across builds.
- **Verify before shipping**: `patchgen/tools/verify_ifix_patch.py --dump <dump.cs>`
  must pass with 0 errors. It checks the CFG, stack and symbol table of the
  serialized VM code.
- **The bundle stays pristine.** Delivery writes only
  `Documents/localConfig.json` and `Documents/Assembly-CSharp-patch.bytes` into
  the game container, through the app's journaled patch transaction.
- **Never hand out the app without its restore path** — `PatchTransaction` must
  be able to put the container back.
- iOS 15.0 is the floor (`IPHONEOS_DEPLOYMENT_TARGET = 15.0`); 15/16 delivery
  still needs the DarkSword kernel-rw provider merged from
  `DSWUnity-15-26/Cofi/kexploit` (see the roadmap).

## Status (2026-12-22)

- neutral patch verified against the OB56 dump (`target-flag-v1`, 0 errors);
- binding discovery runs but only yields 21 unvalidated mappings — the template
  targets 1.132.x;
- compiler step is Windows-only (`csc.exe`), portable build is TODO;
- app builds from the vendored 3105 sources with deployment target 15.0; the
  kernel provider still only covers 17–18.7.1 plus 26/27 routes.

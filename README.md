# BlackSword Injector

iOS 15.0–18.7.1 / 26.0–26.0.1 IPA that takes kernel r/w with the in-tree
DarkSword exploit and loads a `.dylib` into a **running** app (Free Fire
first). The payload dylib (Monite) is built from this same repository.

* Plan and phase status: [`docs/PLAN.md`](docs/PLAN.md)
* Injection internals and log decoding: [`docs/INJECTION.md`](docs/INJECTION.md)
* Failure journal: [`docs/BUGJOURNAL.md`](docs/BUGJOURNAL.md)

## Layout

```
app/      iOS app (Xcode project; exploit + TaskRop + Injector tab)
dylib/    payload dylib sources (Theos) and the OB56 offset report
tools/    offset migration between game dumps
```

## Build

The app and the dylib are built by GitHub Actions:

* `.github/workflows/build-app.yml` — macOS runner: builds `libxpf.dylib`,
  builds the `BlackSword` scheme (arm64 + arm64e), signs with ldid, packages
  `BlackSwordInjector.ipa` with `Payload/BlackSword.app/Info.plist` present.
* `.github/workflows/build-dylib.yml` — Ubuntu runner with Theos: builds
  `Monite.dylib` for arm64, ldid-signs it and uploads the artifact.

Drop a built dylib into `dylib/prebuilt/` to have it shipped inside the IPA
(`BlackSword.app/InjectorDylibs/`); the app seeds that folder into
`/var/mobile/Documents/BlackSwordInjector/Dylibs` on first launch.

## Updating the dylib to a new game build

```bash
python3 tools/offsets_migrate/migrate_offsets.py \
  --old-script ob55/script.json.gz --new-script ob56/script.json.gz \
  --offsets dylib/monite/Cheat/Offsets.cpp \
  --out dylib/monite/OFFSETS-OB55-to-OB56.md
```

The tool resolves method RVAs through il2cppdumper's `script.json`
(old RVA → `class$$method` → new RVA) and reports field offsets for review.
Current status against the OB56 dump: **46/49 methods resolved**; the three
obfuscated-class symbols need class fingerprinting.

## Status

Scaffold + engine + probe. Nothing in this repository has been verified on a
device yet — the first target is iOS 16.6 / iPhone 12, where the parent
project's chain is device-proven.

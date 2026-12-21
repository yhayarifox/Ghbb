# BlackSword Injector

A single-button injector that puts the **Monite** menu dylib into
**Free Fire** (`com.dts.freefireth`), plus the dylib itself.

```
injector/     TrollFools-engine Swift app: one Enable/Disable button per game
dylib/monite/ the payload (ESP, aim, silent aim) — FFTH 1.135.1 (OB56) offsets
tools/        offset migration (OB55 -> OB56) and dump tooling
legacy-app/   kernel-r/w external app, kept for research, manual build only
docs/         plan, injection notes, bug journal
```

## How injection works

`injector/` is a rebranded fork of `okphong582-png/33e` → `apps/trollfools-mizze`
(commit `a6eac52`), itself a fork of Lessica/TrollFools. Pressing **Enable**:

1. resolves Free Fire via `LSApplicationProxy` (any other bundle is refused);
2. checks the bundled `BlackSwordPayload.zip` against the SHA-256 pinned in
   `Info.plist`;
3. unpacks `Monite.dylib` into `FreeFire.app/Frameworks/`, adds the load
   command with the bundled `insert_dylib`/`optool`, and re-signs with `ldid`;
4. **Disable** ejects only the plugins TrollFools recognises, never the game's
   own frameworks.

The game must be installed by **TrollStore**: its bundle has to be writable and
its signature accepted from the trust cache. App Store installs are read-only,
so this path covers **iOS 14 – 17.x**.

## Payload

`dylib/monite` is Monite FFTH 1.132.1 (source drop from `33e`) with the method
RVAs migrated to the **OB56 / 1.135.1** dump: 48 of 49 offsets resolved
automatically (`GetLocalPlayer` through the `GameFacade.CurrentMatch` return
type, `Player_TakeDamage` by overload shape, one offset unused). Report:
`dylib/monite/OFFSETS-OB55-to-OB56.md`.

## Build

Payload (Linux/macOS, Theos):

```sh
cd dylib/monite && make clean package FINALPACKAGE=1 FOR_RELEASE=1
```

Injector (macOS, Xcode, ldid):

```sh
bash injector/devkit/build-injector.sh dylib/monite/packages/Monite.dylib
# -> injector/build/BlackSword-Injector.tipa
```

CI: `.github/workflows/build-injector.yml` builds the dylib on Ubuntu, then the
`.tipa` on macOS and uploads both artifacts. `.github/workflows/build-dylib.yml`
builds the dylib alone.

## iOS 18 / 26

TrollStore does not exist there, so on-disk injection is impossible. The
kernel-r/w route in `legacy-app/` was the attempt at covering 15.0–26.0.1; its
last device run panicked the phone (BUG-005 in `docs/BUGJOURNAL.md`), so it is
no longer built or shipped. Covering 18.x/26.x needs a runtime loader
(`dlopen` in the target) with a device-verified code-signing relaxation — see
`docs/PLAN.md`.

## Docs

- `docs/PLAN.md` — phased plan and open questions
- `docs/INJECTION.md` — injection mechanics and the legacy kernel path
- `docs/BUGJOURNAL.md` — every failure, with evidence and status
- `injector/README.md` — the injector app in detail

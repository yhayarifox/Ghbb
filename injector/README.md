# BlackSword Injector (TrollFools engine)

Single-button injector for `com.dts.freefireth`. It is a rebranded fork of
`okphong582-png/33e` → `apps/trollfools-mizze` (commit `a6eac52`, branch
`codex/mizze-trollfools-toggle`), which is itself a fork of
[Lessica/TrollFools](https://github.com/Lessica/TrollFools).

What it does:

1. Locates Free Fire through `LSApplicationProxy` and refuses any other bundle.
2. Verifies the bundled `BlackSwordPayload.zip` against the SHA-256 pinned in
   `Info.plist` (`BlackSwordPayloadSHA256`).
3. Unpacks `Monite.dylib` into `FreeFire.app/Frameworks/` and adds the load
   command with the bundled `insert_dylib`/`optool`, re-signing with `ldid`.
4. "Disable" calls `ejectAll(shouldDesist:)`, which removes only the plugins
   TrollFools recognises — never the game's own frameworks.

Requirements: the game must be installed by **TrollStore** (writable bundle +
trust-cache signature). An App Store install is read-only and cannot be
patched; iOS 18/26 have no TrollStore, so this path covers iOS 14–17.x.

Build (macOS + Xcode + ldid):

```sh
bash devkit/build-injector.sh ../dylib/monite/packages/Monite.dylib
# -> build/BlackSword-Injector.tipa
```

The payload is not committed; CI builds `dylib/monite` first and feeds the
result into the script. The upstream TrollFools LICENSE and helper binaries
are kept as-is.

# Debugging on the device

Everything the payload does is logged with the `[blacksword]` prefix through
`NSLog`, so it lands in the system log. You do not need a Mac.

## Capture the console

- **3uTools / iMazing / iTools** (Windows): open the device, Tools → realtime
  log, filter `blacksword`.
- **pymobiledevice3** (Apple-free, any OS):
  `pymobiledevice3 syslog live -f blacksword`
- **Console.app** (macOS): select the device, filter `blacksword`.

## Healthy first launch

```
[blacksword] bypass installed: file=1 antidetect=1
[blacksword] snapshot extract ok=1 entries=3448 in 11.4s
[blacksword] snapshot ready at .../Library/Application Support/BlackSword/clean
```

`entries` must be in the thousands and `ok=1`. If `snapshot missing` appears,
the IPA was built without `blacksword.zip` — rebuild it with
`builder/make_ipa.py`.

The second launch must **not** print `snapshot extract`; it prints
`snapshot ready at ...` immediately.

## Menu does not appear

- The menu is created on the main thread a few seconds after launch; give it
  5–10 s.
- Settings → **Protection** must read `ready`. `extracting` means the snapshot
  is still unpacking (see the elapsed time above); `unavailable` means the zip
  was missing or unreadable.
- If both are green and the menu is still invisible, capture the log and check
  for `unrecognized selector` / `UIKit … main thread` exceptions.

## Crash on launch

`EXC_BAD_ACCESS` at or near `0x1` in `early_kread` belongs to the *legacy*
kernel app, not this product. For this IPA the usual causes are:

- installed over an App Store copy instead of a clean install;
- iOS below 15.0 (the loader refuses the payload);
- a build where `verify_ipa.py --deep` was not run — page hashes must match.

## Reporting

Attach the log lines from `bypass installed` through the first match, plus the
PHP/bundle version shown in Settings → About.

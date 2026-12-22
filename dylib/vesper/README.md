# Payload: vesper-x lineage

Source of truth: `bilalslaoui2098-hub/dylib-vesper-x-` (Fluorite-derived bypass),
copied verbatim except:

- `TWEAK_NAME`/filter/control renamed to BlackSword;
- `Helper/M3SB` (licence SDK) and `*.bak` dropped;
- `new_bypass.m` gained the clean-container redirect (`cache_clean_paths`,
  `redirect_path`, `install_clean_swizzles`) so bundle reads are answered from
  `<bundle>/vesper/FreeFire.app`, plus `fopen`/`stat` redirection.

Not compiled, by design: `bypass.mm` (upstream also leaves it out of
`DARK_FILES`; it carries the M3SB licence gate and duplicates the redirect).

Boot order is the donor's: `ctor` → `newbypass_install()` (rebinds + 0.5 s
UnityFramework retry), menu after `UIApplicationDidFinishLaunching + 5 s`
inside `@try/@catch`.

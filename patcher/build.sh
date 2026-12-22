#!/usr/bin/env bash
# Build the patcher IPA without Xcode: clang cross-compiles against an iPhoneOS
# SDK, lld links Mach-O, zip packs Payload/. Runs on Linux (CI) and macOS.
#
#   PAYLOAD=/path/to/Assembly-CSharp-patch.bytes ./patcher/build.sh
set -euo pipefail
cd "$(dirname "$0")"
OUT=${OUT:-build}
SDK_VERSION=${SDK_VERSION:-16.5}
SDK_DIR=${SDK_DIR:-$PWD/sdk}
APP_NAME=BlackSword
BIN=BlackSwordPatcher

if [ ! -d "$SDK_DIR/iPhoneOS$SDK_VERSION.sdk" ]; then
  echo "[build] fetching iPhoneOS$SDK_VERSION.sdk"
  mkdir -p "$SDK_DIR"
  curl -fsSL https://github.com/theos/sdks/archive/refs/heads/master.tar.gz |
    tar xz -C "$SDK_DIR" --strip-components=1 "sdks-master/iPhoneOS$SDK_VERSION.sdk"
fi
SDK="$SDK_DIR/iPhoneOS$SDK_VERSION.sdk"

CLANG=${CLANG:-clang}
command -v "$CLANG" >/dev/null || { echo "clang not found" >&2; exit 1; }

rm -rf "$OUT"
APP="$OUT/Payload/$APP_NAME.app"
mkdir -p "$APP"

"$CLANG" -target arm64-apple-ios15.0 -isysroot "$SDK" -miphoneos-version-min=15.0 \
  -fobjc-arc -fblocks -O2 -Wall \
  -fuse-ld=lld \
  -Wl,-platform_version -Wl,ios,15.0,15.0 \
  -framework UIKit -framework Foundation -framework CoreGraphics \
  main.m -o "$APP/$BIN"

cp Info.plist "$APP/Info.plist"
cp entitlements.plist "$APP/entitlements.plist"
printf 'APPL????' > "$APP/PkgInfo"
# TrollStore re-signs on install, but embedding the entitlements keeps them
# with the binary if it is installed through another loader.
if command -v ldid >/dev/null 2>&1; then
  ldid -S"$PWD/entitlements.plist" "$APP/$BIN"
  echo "[build] signed with entitlements"
else
  echo "[build] ldid not found: IPA ships unsigned (TrollStore fake-signs)"
fi

PAYLOAD=${PAYLOAD:-payload/Assembly-CSharp-patch.bytes}
cp "$PAYLOAD" "$APP/Assembly-CSharp-patch.bytes"
printf '{"testCodePatch":true,"resetGuest":true}' > "$APP/localconfig.json"

python3 - "$OUT" "$APP_NAME" <<'PY'
import sys, zipfile, pathlib
out, name = pathlib.Path(sys.argv[1]), sys.argv[2]
ipa = out / f"{name}.ipa"
with zipfile.ZipFile(ipa, "w", zipfile.ZIP_DEFLATED) as z:
    for p in sorted((out / "Payload").rglob("*")):
        z.write(p, p.relative_to(out))
print(f"[build] {ipa} ({ipa.stat().st_size} bytes)")
PY

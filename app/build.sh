#!/usr/bin/env bash
# Local build of the patcher app (needs macOS + Xcode; CI has no macOS runner).
#   ./app/build.sh            -> app/build/3105-unsigned.ipa
set -euo pipefail
cd "$(dirname "$0")/.."
OUT=${OUT:-build/app}
rm -rf "$OUT"
xcodebuild -project app/ThreeOneOSFive.xcodeproj \
  -scheme 3105 -configuration Release -sdk iphoneos \
  -derivedDataPath "$OUT/derived" \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" \
  build
APP_PATH=$(find "$OUT/derived/Build/Products" -maxdepth 2 -name '*.app' | head -1)
test -n "$APP_PATH"
rm -rf "$OUT/Payload" && mkdir -p "$OUT/Payload"
cp -R "$APP_PATH" "$OUT/Payload/"
(cd "$OUT/Payload" && zip -qry ../3105-unsigned.ipa .)
echo "ipa: $OUT/3105-unsigned.ipa"

#!/bin/bash
# Build BlackSword Injector (.tipa) with a Monite payload.
# Usage: devkit/build-injector.sh <path/to/Monite.dylib>
set -euo pipefail
cd "$(dirname "$0")/.."

if [ -z "${1:-}" ] || [ ! -f "$1" ]; then
  echo "usage: $0 <Monite.dylib>" >&2
  exit 2
fi
DYLIB="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"


mkdir -p build
HASH=$(python3 - "$DYLIB" <<'PY'
import hashlib, pathlib, struct, sys, zipfile

dylib = pathlib.Path(sys.argv[1]).read_bytes()
magic, cputype, _, filetype = struct.unpack_from('<IIII', dylib)
assert magic == 0xFEEDFACF and cputype == 0x0100000C and filetype == 6, 'expected arm64 MH_DYLIB'

zip_path = pathlib.Path('build/BlackSwordPayload.zip')
with zipfile.ZipFile(zip_path, 'w', zipfile.ZIP_DEFLATED) as z:
    item = zipfile.ZipInfo('Monite.dylib', (2026, 12, 22, 0, 0, 0))
    item.external_attr = 0o100755 << 16
    z.writestr(item, dylib, compress_type=zipfile.ZIP_DEFLATED)
print(hashlib.sha256(zip_path.read_bytes()).hexdigest())
PY
)

cp build/BlackSwordPayload.zip TrollFools/BlackSwordPayload.zip

xcodebuild -project TrollFools.xcodeproj -scheme TrollFools -configuration Release \
  -sdk iphoneos -derivedDataPath build/DerivedData CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" build

APP="build/DerivedData/Build/Products/Release-iphoneos/TrollFools.app"
test -f "$APP/BlackSwordPayload.zip"

/usr/bin/plutil -replace CFBundleDisplayName -string BlackSword "$APP/Info.plist"
for localized in "$APP"/*.lproj/InfoPlist.strings; do
  [ -f "$localized" ] && /usr/bin/plutil -replace CFBundleDisplayName -string BlackSword "$localized"
done
/usr/libexec/PlistBuddy -c "Add :BlackSwordPayloadSHA256 string $HASH" "$APP/Info.plist"

# Xcode rewrites the bundled helper signatures; restore the distributed tools.
python3 - "$APP" <<'PY'
import hashlib, json, pathlib, shutil, sys

app = pathlib.Path(sys.argv[1])
source = pathlib.Path('TrollFools')
known = json.loads(pathlib.Path('devkit/upstream-tools-sha256.json').read_text())
for name, digest in known['files'].items():
    data = (source / name).read_bytes()
    assert hashlib.sha256(data).hexdigest() == digest, 'Source helper changed: ' + name
    shutil.copy2(source / name, app / name)
PY

for name in chown cp cp-15 ct_bypass insert_dylib mkdir mv mv-15 rm install_name_tool optool ldid; do
  test -f "$APP/$name"
  chmod +x "$APP/$name"
done
for name in libcrypto.3.dylib libintl.8.dylib libiosexec.1.dylib libxar.1.dylib; do
  test -f "$APP/$name"
done

ldid -STrollFools/TrollFools.entitlements "$APP/TrollFools"

python3 - "$APP" "$HASH" <<'PY'
import hashlib, pathlib, plistlib, sys, zipfile

app = pathlib.Path(sys.argv[1])
expected = sys.argv[2]
assert hashlib.sha256((app / 'BlackSwordPayload.zip').read_bytes()).hexdigest() == expected
with zipfile.ZipFile(app / 'BlackSwordPayload.zip') as packed:
    assert packed.namelist() == ['Monite.dylib']
info = plistlib.loads((app / 'Info.plist').read_bytes())
assert info['CFBundleDisplayName'] == 'BlackSword'
assert info['CFBundleIdentifier'] == 'com.blacksword.injector'
assert info['BlackSwordPayloadSHA256'] == expected
print('[OK] payload hash, bundle id and display name verified')
PY

rm -rf build/Package
mkdir -p build/Package/Payload
ditto "$APP" build/Package/Payload/BlackSword.app
(cd build/Package && zip -qry ../BlackSword-Injector.tipa Payload)
ls -lh build/BlackSword-Injector.tipa

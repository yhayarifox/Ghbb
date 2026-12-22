#!/usr/bin/env bash
# Build the payload + IPA locally, verify, and (optionally) publish a release.
#
#   tools/release.sh 1.0.4 /path/to/clean-ff.ipa [/path/to/ldid]
#
# ldid: `brew install ldid`, the Procursus linux binary, or a macOS build.
set -euo pipefail

VERSION="${1:?usage: release.sh <version> <clean-ipa> [ldid]}"
CLEAN_IPA="${2:?usage: release.sh <version> <clean-ipa> [ldid]}"
LDID="${3:-$(command -v ldid)}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="FreeFire-BlackSword-1.135.1.ipa"

cd "$ROOT/dylib/monite"
make clean package FINALPACKAGE=1 FOR_RELEASE=1

cd "$ROOT"
python3 builder/make_ipa.py --ipa "$CLEAN_IPA" \
    --dylib dylib/monite/packages/Monite.dylib --out "$OUT" --ldid "$LDID"
python3 builder/verify_ipa.py "$OUT" --deep

if command -v gh >/dev/null 2>&1 && [ -n "${PUBLISH:-}" ]; then
    gh release create "product-$VERSION" \
        --repo "$(gh repo view --json nameWithOwner -q .nameWithOwner)" \
        --title "Free Fire 1.135.1 — BlackSword IPA (product $VERSION)" \
        --notes "SHA-256: $(shasum -a 256 "$OUT" | cut -d' ' -f1)" \
        --latest "$OUT"
fi

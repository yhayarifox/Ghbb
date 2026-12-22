#!/usr/bin/env bash
# Pull the OB56 (1.135.1) il2cpp dump artifacts used by patchgen.
#
# Source: gireevbatyr2-a11y/DSWUnity-15-26, branch dump/ob56-20261216
#   dump/ob56-20261216/dump.cs.gz          il2cppdumper output (12.8 MB)
#   dump/ob56-20261216/DummyDll.tgz        dummy assemblies incl. Assembly-CSharp + IFix.Core
#   dump/ob56-20261216/script.json.gz      method/string addresses
#   dump/ob56-20261216/global-metadata.dat.gz
set -euo pipefail
REPO=${REPO:-gireevbatyr2-a11y/DSWUnity-15-26}
REF=${REF:-dump/ob56-20261216}
DIR=${DIR:-dump/ob56-20261216}
REF_ENC=${REF//\//%2F}   # the contents API needs the branch slash encoded
mkdir -p "$DIR"

fetch() {
  local path="$1" out="$2"
  [ -s "$out" ] && { echo "have $out"; return; }
  if command -v gh >/dev/null 2>&1; then
    gh api "repos/$REPO/contents/$path?ref=$REF_ENC" -H 'Accept: application/vnd.github.raw' > "$out"
  else
    curl -fsSL -H "Authorization: Bearer $GITHUB_TOKEN" \
      "https://api.github.com/repos/$REPO/contents/$path?ref=$REF_ENC" -H 'Accept: application/vnd.github.raw' > "$out"
  fi
  echo "$out $(stat -c%s "$out" 2>/dev/null || stat -f%z "$out")"
}

fetch "dump/ob56-20261216/dump.cs.gz"            "$DIR/dump.cs.gz"
fetch "dump/ob56-20261216/DummyDll.tgz"          "$DIR/DummyDll.tgz"
fetch "dump/ob56-20261216/script.json.gz"        "$DIR/script.json.gz"
fetch "dump/ob56-20261216/global-metadata.dat.gz" "$DIR/global-metadata.dat.gz"

gunzip -kf "$DIR/dump.cs.gz"
mkdir -p "$DIR/DummyDll" && tar xzf "$DIR/DummyDll.tgz" -C "$DIR"
echo "dump ready: $DIR/dump.cs"

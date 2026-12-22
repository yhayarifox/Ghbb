#!/usr/bin/env bash
# Fetch the OB56 (1.135.1) il2cpp dump that patchgen consumes.
#
# Primary source: release `dump-ob56` in this repo (same-repo, so the CI
# workflow token can read it). Fallback: branch dump/ob56-20261216 of the
# private DSWUnity-15-26 repo, which needs a token that can read it.
set -euo pipefail
REPO=${REPO:-gireevbatyr2-a11y/Ghbb}
TAG=${TAG:-dump-ob56}
UPSTREAM=${UPSTREAM:-gireevbatyr2-a11y/DSWUnity-15-26}
UPSTREAM_REF=${UPSTREAM_REF:-dump/ob56-20261216}
DIR=${DIR:-dump/ob56-20261216}
mkdir -p "$DIR"

have() { [ -s "$1" ]; }

from_release() {
  have "$DIR/dump.cs.gz" && have "$DIR/DummyDll.tgz" && return 0
  command -v gh >/dev/null 2>&1 || return 1
  gh release download "$TAG" --repo "$REPO" --dir "$DIR" \
    --pattern 'dump.cs.gz' --pattern 'DummyDll.tgz' --clobber 2>/dev/null || return 1
}

from_upstream() {
  local ref_enc=${UPSTREAM_REF//\//%2F}
  command -v gh >/dev/null 2>&1 || return 1
  gh api "repos/$UPSTREAM/contents/dump/ob56-20261216/dump.cs.gz?ref=$ref_enc" \
    -H 'Accept: application/vnd.github.raw' > "$DIR/dump.cs.gz" || return 1
  gh api "repos/$UPSTREAM/contents/dump/ob56-20261216/DummyDll.tgz?ref=$ref_enc" \
    -H 'Accept: application/vnd.github.raw' > "$DIR/DummyDll.tgz" || return 1
}

from_release || from_upstream || { echo "no source for the dump (need gh + access)" >&2; exit 1; }

gunzip -kf "$DIR/dump.cs.gz"
mkdir -p "$DIR/DummyDll" && tar xzf "$DIR/DummyDll.tgz" -C "$DIR"
echo "dump ready: $DIR/dump.cs"

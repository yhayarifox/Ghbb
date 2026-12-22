#!/usr/bin/env python3
"""Static checks for the 3105 Xcode project.

macOS runners are not available to this repo (jobs queue for 15 min and are
cancelled without ever getting a runner), so the project is validated here:
every referenced file must exist, the shared scheme must point at a real
target, the deployment floor must be iOS 15.0, and the plist/entitlements must
parse.
"""

from __future__ import annotations

import plistlib
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
APP = ROOT / "app"
PROJ = APP / "ThreeOneOSFive.xcodeproj"
PBX = PROJ / "project.pbxproj"


def fail(msg: str) -> None:
    print(f"FAIL  {msg}")
    sys.exit(1)


def ok(msg: str) -> None:
    print(f"PASS  {msg}")


def main() -> int:
    if not PBX.exists():
        fail(f"missing {PBX}")
    text = PBX.read_text()

    missing = []
    for m in re.finditer(r"path = ([^;]+);", text):
        raw = m.group(1).strip().strip('"')
        if raw.endswith((".swift", ".m", ".c", ".h", ".plist", ".xcassets", ".storyboard", ".xib")):
            if not (APP / raw).exists() and not list(APP.glob(f"**/{Path(raw).name}")):
                missing.append(raw)
    if missing:
        fail(f"{len(missing)} referenced files do not exist, e.g. {missing[:5]}")
    ok("every referenced source/resource exists")

    targets = set(re.findall(r"IPHONEOS_DEPLOYMENT_TARGET = ([0-9.]+);", text))
    if targets != {"15.0"}:
        fail(f"deployment target must be 15.0 everywhere, found {sorted(targets)}")
    ok("IPHONEOS_DEPLOYMENT_TARGET = 15.0 in every configuration")

    schemes = sorted((PROJ / "xcshareddata" / "xcschemes").glob("*.xcscheme"))
    if not schemes:
        fail("no shared scheme")
    target_ids = set(
        re.findall(r"([0-9A-Z]{8,24}) /\* [^*]+ \*/ = \{\s*isa = PBXNativeTarget;", text)
    )
    for s in schemes:
        ids = set(re.findall(r'BlueprintIdentifier = "([0-9A-Z]{8,24})"', s.read_text()))
        if not ids or not ids <= target_ids:
            fail(f"{s.name}: blueprint ids {sorted(ids)} not in {sorted(target_ids)}")
    ok(f"shared scheme(s) {[s.stem for s in schemes]} map to a native target")

    info = plistlib.loads((APP / "ThreeOneOSFive" / "Info.plist").read_bytes())
    if info.get("CFBundleIdentifier") != "com.apple.mobile.MobileHouseArrest":
        fail(f"unexpected CFBundleIdentifier {info.get('CFBundleIdentifier')!r}")
    ok("Info.plist bundle id is the container-access one")

    ent = APP / "ThreeOneOSFive" / "ThreeOneOSFive.entitlements"
    if not ent.exists():
        fail("entitlements missing")
    plistlib.loads(ent.read_bytes())
    ok("entitlements parse")

    kx = APP / "ThreeOneOSFive" / "kexploit"
    for name in ("kexploit_opa334.m", "krw.m", "kutils.m", "offsets.m", "sandbox_escape.m"):
        if not (kx / name).exists():
            fail(f"kexploit/{name} missing")
    ok("kexploit sources present")

    return 0


if __name__ == "__main__":
    sys.exit(main())

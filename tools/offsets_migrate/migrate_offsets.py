#!/usr/bin/env python3
"""Migrate Monite's il2cpp offsets from one Free Fire build to the next.

The dylib stores two kinds of numbers in Cheat/Offsets.cpp:

  * method RVAs  (>= 0x100000): an offset into UnityFramework's il2cpp code.
    These shift on every game build and must be re-resolved.
  * field offsets (< 0x100000): a C# field offset inside a class. Layouts are
    stable between builds unless the class itself changed, so these are only
    reported for manual review.

Method mapping works through il2cppdumper's script.json:

    old RVA  --(old script.json)-->  (class$$method, signature)
             --(new script.json)-->  new RVA

Exact (name, signature) hits are used first; a unique name-only hit second
(signatures embed obfuscated type names that change every build). Anything
left over is matched by *signature shape* (obfuscated identifiers replaced by
placeholders) and reported with candidates instead of being guessed.

Usage:
  migrate_offsets.py --old-script old/script.json --new-script new/script.json \
      --offsets dylib/monite/Cheat/Offsets.cpp --out report.md [--emit-cpp out.cpp]
"""

from __future__ import annotations

import argparse
import gzip
import json
import re
import sys
from dataclasses import dataclass
from pathlib import Path

OFFSET_RE = re.compile(r"Offsets::(\w+)\s*=\s*(0x[0-9A-Fa-f]+)\s*;")
OBFUSCATED_RE = re.compile(r"\b[A-Z]{9,12}\b")
METHOD_MIN = 0x100000


@dataclass
class Entry:
    name: str
    value: int
    kind: str  # "method" | "field"
    old_method: str | None = None
    new_value: int | None = None
    how: str = ""


def load_script(path: Path) -> dict:
    raw = path.read_bytes()
    if raw[:2] == b"\x1f\x8b":
        raw = gzip.decompress(raw)
    return json.loads(raw.decode("utf-8", "replace"))


def shape(signature: str) -> str:
    """Signature with obfuscated identifiers collapsed to 'X'."""
    s = OBFUSCATED_RE.sub("X", signature)
    s = re.sub(r"MethodInfo_\w+", "MethodInfo", s)
    s = re.sub(r"\s+", " ", s)
    return s


def parse_offsets(path: Path) -> list[Entry]:
    entries = []
    for m in OFFSET_RE.finditer(path.read_text()):
        name, value = m.group(1), int(m.group(2), 16)
        kind = "method" if value >= METHOD_MIN else "field"
        entries.append(Entry(name=name, value=value, kind=kind))
    return entries


def migrate(entries: list[Entry], old: dict, new: dict) -> list[Entry]:
    old_by_addr = {m["Address"]: m for m in old["ScriptMethod"]}

    new_by_sig: dict[tuple[str, str], list[int]] = {}
    new_by_name: dict[str, list[int]] = {}
    new_by_shape: dict[str, list[tuple[str, int]]] = {}
    for m in new["ScriptMethod"]:
        new_by_sig.setdefault((m["Name"], m["Signature"]), []).append(m["Address"])
        new_by_name.setdefault(m["Name"], []).append(m["Address"])
        new_by_shape.setdefault(shape(m["Signature"]), []).append((m["Name"], m["Address"]))

    for e in entries:
        if e.kind != "method":
            e.how = "field offset — assumed stable, verify against dump.cs"
            continue

        old_method = old_by_addr.get(e.value)
        if not old_method:
            e.how = "old RVA not present in old script.json"
            continue
        e.old_method = old_method["Name"]

        hits = new_by_sig.get((old_method["Name"], old_method["Signature"]))
        if hits and len(hits) == 1:
            e.new_value, e.how = hits[0], "exact name+signature"
            continue

        hits = new_by_name.get(old_method["Name"], [])
        if len(hits) == 1:
            e.new_value, e.how = hits[0], "unique name (signature changed)"
            continue

        cands = new_by_shape.get(shape(old_method["Signature"]), [])
        if len(cands) == 1:
            e.new_value, e.how = cands[0][1], "unique signature shape"
        elif cands:
            e.how = "ambiguous — candidates: " + ", ".join(
                f"{n}={a:#x}" for n, a in cands[:6]
            )
        else:
            e.how = "unresolved"
    return entries


def render(entries: list[Entry], old_label: str, new_label: str) -> str:
    lines = [
        f"# Offset migration {old_label} → {new_label}",
        "",
        "| symbol | kind | old | new | how |",
        "|---|---|---|---|---|",
    ]
    for e in entries:
        new = f"`{e.new_value:#x}`" if e.new_value is not None else "—"
        old = f"`{e.value:#x}`" + (f" `{e.old_method}`" if e.old_method else "")
        lines.append(f"| `{e.name}` | {e.kind} | {old} | {new} | {e.how} |")

    methods = [e for e in entries if e.kind == "method"]
    resolved = [e for e in methods if e.new_value is not None]
    lines += [
        "",
        f"Methods resolved: **{len(resolved)}/{len(methods)}**",
        f"Field offsets reported for review: **{len(entries) - len(methods)}**",
        "",
    ]
    return "\n".join(lines)


def emit_cpp(entries: list[Entry], template: Path) -> str:
    text = template.read_text()
    for e in entries:
        if e.new_value is None:
            continue
        text = re.sub(
            rf"(Offsets::{e.name}\s*=\s*)0x[0-9A-Fa-f]+;",
            rf"\g<1>{e.new_value:#x};",
            text,
        )
    return text


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--old-script", required=True, type=Path)
    ap.add_argument("--new-script", required=True, type=Path)
    ap.add_argument("--offsets", required=True, type=Path)
    ap.add_argument("--out", required=True, type=Path)
    ap.add_argument("--emit-cpp", type=Path)
    ap.add_argument("--old-label", default="old")
    ap.add_argument("--new-label", default="new")
    args = ap.parse_args()

    entries = parse_offsets(args.offsets)
    if not entries:
        print("no Offsets:: entries found", file=sys.stderr)
        return 1

    entries = migrate(entries, load_script(args.old_script), load_script(args.new_script))
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(render(entries, args.old_label, args.new_label))

    if args.emit_cpp:
        args.emit_cpp.write_text(emit_cpp(entries, args.offsets))

    methods = [e for e in entries if e.kind == "method"]
    resolved = sum(1 for e in methods if e.new_value is not None)
    print(f"resolved {resolved}/{len(methods)} methods, report: {args.out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

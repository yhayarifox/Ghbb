#!/usr/bin/env python3
"""Unpack a UnityFS AssetBundle and dump its TextAssets.

Handles the bundles the CodePatch pipeline uses (UnityFS v8, big-endian block
info, LZ4/LZ4HC or stored blocks, optional 16-byte alignment). UnityPy is used
only to walk the serialized file; the container is parsed here so the tool also
works when UnityPy's encryptor heuristic misfires on the 0x200 alignment flag.

    python3 tools/unpack_unityfs.py bundle.bin --outdir out/
"""

from __future__ import annotations

import argparse
import io
import struct
import sys
from pathlib import Path

COMPRESSION = {0: "none", 1: "lzma", 2: "lz4", 3: "lz4hc"}


def read_cstr(data: bytes, pos: int) -> tuple[str, int]:
    end = data.index(b"\0", pos)
    return data[pos:end].decode("latin1"), end + 1


def unpack(data: bytes) -> tuple[bytes, list[tuple[int, int, int, str]], dict]:
    if data[:8] != b"UnityFS\0":
        raise SystemExit("not a UnityFS bundle")
    pos = 8
    version = struct.unpack(">I", data[pos : pos + 4])[0]
    pos += 4
    unity_version, pos = read_cstr(data, pos)
    revision, pos = read_cstr(data, pos)
    size, = struct.unpack(">q", data[pos : pos + 8])
    pos += 8
    blocks_info_size, blocks_info_raw, flags = struct.unpack(">III", data[pos : pos + 12])
    pos += 12
    meta = {
        "version": version,
        "unity": unity_version,
        "revision": revision,
        "size": size,
        "flags": flags,
        "compression": COMPRESSION.get(flags & 0x3F, hex(flags & 0x3F)),
        "blocks_info_at_end": bool(flags & 0x80),
        "blocks_info_combined": bool(flags & 0x40),
    }

    if version >= 7:
        pos = (pos + 15) // 16 * 16
    info_at = pos
    if flags & 0x80:
        info_at = len(data) - blocks_info_size
    info = data[info_at : info_at + blocks_info_size]
    if (flags & 0x3F) in (2, 3):
        import lz4.block

        info = lz4.block.decompress(info, uncompressed_size=blocks_info_raw)

    r = io.BytesIO(info)
    r.read(16)
    block_count, = struct.unpack(">i", r.read(4))
    blocks = [struct.unpack(">IIH", r.read(10)) for _ in range(block_count)]
    node_count, = struct.unpack(">i", r.read(4))
    nodes = []
    for _ in range(node_count):
        offset, node_size, node_flags = struct.unpack(">qqI", r.read(20))
        end = info.index(b"\0", r.tell())
        path = info[r.tell() : end].decode("latin1")
        r.seek(end + 1)
        nodes.append((offset, node_size, node_flags, path))

    cursor = info_at + blocks_info_size
    if flags & 0x200:
        cursor = (cursor + 15) // 16 * 16
    payload = b""
    for raw_size, stored_size, block_flags in blocks:
        chunk = data[cursor : cursor + stored_size]
        cursor += stored_size
        if raw_size != stored_size:
            import lz4.block

            chunk = lz4.block.decompress(chunk, uncompressed_size=raw_size)
        payload += chunk
    return payload, nodes, meta


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("bundle")
    ap.add_argument("--outdir", default="unpacked")
    args = ap.parse_args()

    data = Path(args.bundle).read_bytes()
    payload, nodes, meta = unpack(data)
    out = Path(args.outdir)
    out.mkdir(parents=True, exist_ok=True)

    for key, value in meta.items():
        print(f"{key:20} {value}")
    for _, size, node_flags, path in nodes:
        print(f"node {path} size={size} flags={node_flags}")

    serialized = out / f"{nodes[0][3] if nodes else 'serialized'}.bin"
    serialized.write_bytes(payload[: nodes[0][1]] if nodes else payload)
    print(f"wrote {serialized} ({serialized.stat().st_size} bytes)")

    try:
        import UnityPy
    except ImportError:
        print("UnityPy not installed: serialized file only")
        return 0

    for obj in UnityPy.load(str(serialized)).objects:
        if obj.type.name != "TextAsset":
            continue
        asset = obj.read()
        script = asset.m_Script
        raw = script.encode("utf-8", "surrogateescape") if isinstance(script, str) else bytes(script)
        target = out / f"{asset.m_Name}.bytes"
        target.write_bytes(raw)
        printable = raw[:8].hex()
        print(f"TextAsset {asset.m_Name!r} -> {target} ({len(raw)} bytes, head {printable})")
    return 0


if __name__ == "__main__":
    sys.exit(main())

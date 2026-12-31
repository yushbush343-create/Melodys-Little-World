#!/usr/bin/env python3
"""Losslessly repacks Godot's compressed resources (RSCC) in larger blocks.

Godot writes 4 KB blocks, which pack poorly. The content stays byte for byte
the same; every file is read back and compared before it replaces the old one.
Run after baking or importing, before the export: python3 scripts/repack.py
"""
import glob, hashlib, os, re, struct, sys
from concurrent.futures import ProcessPoolExecutor
import zstandard

BLOCK = 1 << 20
ZSTD = 2


def unpack(raw):
    assert raw[:4] == b"RSCC" == raw[-4:]
    mode, block, total = struct.unpack_from("<3I", raw, 4)
    assert mode == ZSTD, mode
    count = total // block + 1
    sizes = struct.unpack_from(f"<{count}I", raw, 16)
    at, out = 16 + 4 * count, []
    for i, size in enumerate(sizes):
        want = block if i < count - 1 else total % block
        if want:
            out.append(zstandard.ZstdDecompressor().decompress(raw[at:at + size], max_output_size=want))
        at += size
    body = b"".join(out)
    assert len(body) == total and at + 4 == len(raw)
    return block, body


def pack(body):
    count = len(body) // BLOCK + 1
    # Levels up to 19 need no special decoder settings.
    parts = [zstandard.ZstdCompressor(level=19).compress(body[i * BLOCK:(i + 1) * BLOCK]) for i in range(count)]
    return b"RSCC" + struct.pack(f"<3I{count}I", ZSTD, BLOCK, len(body), *map(len, parts)) + b"".join(parts) + b"RSCC"


def one(path):
    raw = open(path, "rb").read()
    if raw[:4] != b"RSCC":
        return 0, 0
    block, body = unpack(raw)
    if block == BLOCK:
        return len(raw), len(raw)
    new = pack(body)
    assert unpack(new)[1] == body, path
    if len(new) >= len(raw):
        return len(raw), len(raw)
    with open(path + ".tmp", "wb") as f:
        f.write(new)
    os.replace(path + ".tmp", path)
    stamp = path[:-4] + ".md5"
    if "/imported/" in path and os.path.exists(stamp):  # or Godot would import it again
        text = open(stamp).read()
        open(stamp, "w").write(re.sub(r'dest_md5="\w+"', f'dest_md5="{hashlib.md5(new).hexdigest()}"', text))
    return len(raw), len(new)


if __name__ == "__main__":
    os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
    files = sys.argv[1:] or [f for d in ("assets/play", "assets/atelier") for e in ("scn", "res") for f in glob.glob(f"{d}/**/*.{e}", recursive=True)]
    if not sys.argv[1:]:
        for source in glob.glob("assets/atelier/*.glb.import"):
            files += re.findall(r'path="res://(\.godot/imported/[^"]+\.scn)"', open(source).read())
    with ProcessPoolExecutor(4) as pool:
        sizes = list(pool.map(one, files, chunksize=8))
    print(f"{len(files)} files, {sum(s[0] for s in sizes) / 1e6:.1f} MB to {sum(s[1] for s in sizes) / 1e6:.1f} MB")

"""Strict host-only extraction of APK resources for the Godot QA runner.

Info-ZIP 6.0 can corrupt valid UTF-8 names in DOS-made/zipaligned APKs.
Use Python's ZIP decoding and CRC-checked streams, never extractall or ignore
warnings. Validate the whole archive before publishing exactly one asset tree.
"""
from contextlib import nullcontext
from pathlib import Path
import argparse
import os
import re
import shutil
import stat
import struct
import sys
import tempfile
import unicodedata
import zipfile
import zlib

MAX_ENTRIES = 100_000
MAX_ENTRY_BYTES = 2 << 30
MAX_TOTAL_BYTES = 8 << 30
MAX_CENTRAL_BYTES = 64 << 20
FREE_MARGIN = 64 << 20
CHUNK = 1 << 20


def safe_name(name):
    # Avoid paths that can acquire a different meaning on another host.
    parts = name[:-1].split("/") if name.endswith("/") else name.split("/")
    if (not name or len(name.encode("utf-8")) > 4096 or
            any(not p or p in (".", "..") or p.endswith((" ", ".")) or
                len(p.encode("utf-8")) > 255 or
                any(ord(c) < 32 or ord(c) == 127 or c in '\\<>:"|?*' for c in p) or
                re.fullmatch(r"(?i)(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])", p.split(".")[0])
                for p in parts)):
        raise ValueError(f"unsafe archive name: {name!r}")
    return "/".join(parts)


def name_key(name):
    return unicodedata.normalize("NFC", name).casefold()


def read_exact(raw, size):
    data = raw.read(size)
    if len(data) != size:
        raise ValueError("truncated APK archive header")
    return data


def open_bounded_archive(raw):
    # Bound central-directory allocation before ZipFile reads it into memory.
    # APKs use a single-disk EOCD; support standard ZIP64 records as well.
    size = raw.seek(0, os.SEEK_END)
    if size > MAX_TOTAL_BYTES + MAX_CENTRAL_BYTES:
        raise ValueError("archive size limit: file bytes")
    tail_size = min(size, 22 + 65535)
    raw.seek(size - tail_size)
    tail = read_exact(raw, tail_size)
    pos = tail.rfind(b"PK\x05\x06")
    if pos < 0 or len(tail) - pos < 22:
        raise ValueError("missing APK archive end record")
    _, disk, cd_disk, here, count, cd_size, cd_offset, comment = struct.unpack_from("<4s4H2IH", tail, pos)
    if len(tail) - pos != 22 + comment:
        raise ValueError("invalid APK archive end record")
    end = size - tail_size + pos
    if end >= 20:
        raw.seek(end - 20)
        locator = read_exact(raw, 20)
        if locator[:4] == b"PK\x06\x07":
            _, locator_disk, record_offset, disks = struct.unpack("<4sIQI", locator)
            if locator_disk != 0 or disks != 1 or record_offset + 56 > end - 20:
                raise ValueError("invalid APK archive ZIP64 locator")
            raw.seek(record_offset)
            record = read_exact(raw, 56)
            sig, record_size, _, _, disk, cd_disk, here, count, cd_size, cd_offset = struct.unpack("<4sQ2H2I4Q", record)
            if sig != b"PK\x06\x06" or record_size < 44 or record_offset + 12 + record_size != end - 20:
                raise ValueError("invalid APK archive ZIP64 record")
            end = record_offset
    if disk != 0 or cd_disk != 0 or here != count:
        raise ValueError("split APK archive not supported")
    if not 0 < count <= MAX_ENTRIES:
        raise ValueError("archive entry count limit")
    if not 0 < cd_size <= MAX_CENTRAL_BYTES:
        raise ValueError("central directory size limit")
    if cd_offset + cd_size > end:
        raise ValueError("central directory outside APK archive")
    archive = zipfile.ZipFile(raw)
    if len(archive.infolist()) != count:
        archive.close()
        raise ValueError("archive entry count mismatch")
    return archive


def inspect_archive(archive, raw):
    infos = archive.infolist()
    if not infos or len(infos) > MAX_ENTRIES:
        raise ValueError("archive entry count limit")
    # All names, including unextracted entries, must be unambiguous.
    paths = {}
    total = 0
    selected = []
    cursor = archive.start_dir
    utf8 = 0
    for entry in infos:
        name = entry.orig_filename
        path = safe_name(name)
        if entry.filename != name:
            raise ValueError(f"unsafe archive name: {name!r}")
        key = name_key(path)
        if key in paths:
            raise ValueError(f"duplicate archive name: {name!r}")
        paths[key] = (path, entry.is_dir())
        mode = stat.S_IFMT(entry.external_attr >> 16)
        expected_type = stat.S_IFDIR if entry.is_dir() else stat.S_IFREG
        if mode not in (0, expected_type):
            raise ValueError(f"nonregular archive entry: {name!r}")
        if entry.flag_bits & (0x1 | 0x40 | 0x2000):
            raise ValueError(f"encrypted archive entry: {name!r}")
        if entry.compress_type not in (zipfile.ZIP_STORED, zipfile.ZIP_DEFLATED):
            raise ValueError(f"unsupported compression: {name!r}")
        if not 0 <= entry.file_size <= MAX_ENTRY_BYTES or not 0 <= entry.compress_size <= MAX_ENTRY_BYTES:
            raise ValueError(f"archive size limit: {name!r}")
        if entry.is_dir() and entry.file_size:
            raise ValueError(f"nonempty archive directory: {name!r}")
        total += entry.file_size
        if total > MAX_TOTAL_BYTES:
            raise ValueError("archive size limit: total inflated bytes")
        if path.startswith("assets/") and not entry.is_dir():
            selected.append((entry, path))

        # Compare raw local/central header names and flags, rather than trusting
        # a lossy locale-dependent unzip conversion. ZIP offsets already come
        # from ZipFile's validated central directory (including signed APKs).
        raw.seek(cursor)
        central = read_exact(raw, 46)
        if central[:4] != b"PK\x01\x02":
            raise ValueError("invalid APK archive central header")
        flags, method = struct.unpack_from("<HH", central, 8)
        name_len, extra_len, comment_len = struct.unpack_from("<HHH", central, 28)
        central_name = read_exact(raw, name_len)
        cursor += 46 + name_len + extra_len + comment_len
        raw.seek(entry.header_offset)
        local = read_exact(raw, 30)
        if local[:4] != b"PK\x03\x04":
            raise ValueError("invalid APK archive local header")
        local_flags, local_method = struct.unpack_from("<HH", local, 6)
        local_name_len, local_extra_len = struct.unpack_from("<HH", local, 26)
        local_name = read_exact(raw, local_name_len)
        decoded_name = central_name.decode("utf-8" if flags & 0x800 else "cp437")
        if (local_name != central_name or decoded_name != name or
                flags != local_flags or flags != entry.flag_bits or
                method != local_method or method != entry.compress_type):
            raise ValueError(f"local/central header mismatch: {name!r}")
        if entry.header_offset + 30 + local_name_len + local_extra_len + entry.compress_size > archive.start_dir:
            raise ValueError(f"archive payload exceeds local region: {name!r}")
        if flags & 0x800 and any(b >= 128 for b in central_name):
            utf8 += 1

    # No file may double as a directory (including normalized aliases).
    parent_names = {}
    for path, is_dir in paths.values():
        components = path.split("/")
        for stop in range(1, len(components)):
            parent = "/".join(components[:stop])
            parent_key = name_key(parent)
            existing = paths.get(parent_key)
            if existing is not None and existing != (parent, True):
                raise ValueError(f"file/directory collision: {parent!r}")
            if parent_names.setdefault(parent_key, parent) != parent:
                raise ValueError(f"file/directory collision: {parent!r}")
    if paths.get(name_key("assets/project.binary")) != ("assets/project.binary", False):
        raise ValueError("missing assets/project.binary")
    if not any(path == "assets/project.binary" and entry.file_size > 0 for entry, path in selected):
        raise ValueError("empty assets/project.binary")
    asset_bytes = sum(entry.file_size for entry, _ in selected)
    return infos, selected, asset_bytes, utf8


def stream_entry(archive, entry, output):
    # Reading through EOF verifies the ZIP CRC for every entry. Never allocate
    # a whole inflated resource, and never write more than its declared size.
    count = 0
    with archive.open(entry) as source, (output.open("xb") if output else nullcontext()) as dest:
        while True:
            block = source.read(CHUNK)
            if not block:
                break
            count += len(block)
            if count > entry.file_size:
                raise ValueError(f"archive size limit: inflated {entry.orig_filename!r}")
            if dest is not None:
                dest.write(block)
    if count != entry.file_size:
        raise ValueError(f"archive size mismatch: {entry.orig_filename!r}")


def verify_or_extract(apk, destination):
    with apk.open("rb") as raw, open_bounded_archive(raw) as archive:
        infos, selected, asset_bytes, utf8 = inspect_archive(archive, raw)
        if destination is None:
            for entry in infos:
                stream_entry(archive, entry, None)
            label = "PACKED_AUDIT"
        else:
            if destination.is_symlink() or not destination.is_dir():
                raise ValueError("expected existing private destination directory")
            destination = destination.resolve()
            target = destination / "assets"
            if target.exists() or target.is_symlink():
                raise ValueError("existing assets destination; refusing overwrite")
            if shutil.disk_usage(destination).free < asset_bytes + FREE_MARGIN:
                raise ValueError("insufficient private destination disk space")
            wanted = {entry: path for entry, path in selected}
            # Atomic publish only after every CRC passed. Non-asset data is
            # streamed and discarded. Staging is the single extracted tree.
            with tempfile.TemporaryDirectory(prefix=".apk-assets-", dir=destination) as tmp:
                staging = Path(tmp)
                for entry in infos:
                    output = staging / wanted[entry] if entry in wanted else None
                    if output is not None:
                        output.parent.mkdir(parents=True, exist_ok=True)
                    stream_entry(archive, entry, output)
                if target.exists() or target.is_symlink():
                    raise ValueError("existing assets destination; refusing overwrite")
                (staging / "assets").rename(target)
            label = "PACKED_EXTRACT"
        print(f"{label} entries={len(infos)} assets={len(selected)} bytes={asset_bytes} utf8={utf8} crc={len(infos)}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("apk", type=Path)
    parser.add_argument("destination", nargs="?", type=Path)
    parser.add_argument("--audit", action="store_true", help="read-only CRC/header/name audit, no files extracted")
    args = parser.parse_args()
    if args.audit == (args.destination is not None):
        parser.error("supply one private destination or --audit")
    os.umask(0o077)
    try:
        verify_or_extract(args.apk, args.destination)
    except (OSError, ValueError, RuntimeError, EOFError, zipfile.BadZipFile, zlib.error, struct.error) as exc:
        print(f"APK archive rejected: {exc}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())

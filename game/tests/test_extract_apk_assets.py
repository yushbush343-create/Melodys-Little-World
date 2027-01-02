"""Host APK extraction: exact Godot DOS UTF-8 names, fail-closed ZIP handling."""
from pathlib import Path
import hashlib
import stat
import struct
import subprocess
import sys
import tempfile
import unittest
import zipfile
import zlib

SCRIPT = Path(__file__).resolve().parent.parent / "scripts" / "extract_apk_assets.py"
PROJECT = ("assets/project.binary", b"test-project")
UNICODE = ("assets/.godot/imported/Minky • directional plush.png-e56.ctex", b"test-texture")
ALIGN_EXTRA = struct.pack("<HH", 0xD935, 3) + b"\x04\x00\x00"


def raw_zip(path, records):
    """Small stored ZIP with Godot/zipalign-style DOS-made central headers.
    Overrides deliberately let negative controls encode malformed metadata."""
    data = bytearray()
    central = []
    for row in records:
        if isinstance(row, tuple):
            row = dict(name=row[0], body=row[1])
        name = row["name"]
        name = name.encode("utf-8") if isinstance(name, str) else name
        body = row.get("body", b"")
        flag = row.get("flag", 0x800 if any(b >= 128 for b in name) else 0)
        local_name = row.get("local_name", name)
        local_flags = row.get("local_flags", flag)
        crc = row.get("crc", zlib.crc32(body))
        size = row.get("size", len(body))
        extra = ALIGN_EXTRA
        offset = len(data)
        data.extend(struct.pack("<4s5H3I2H", b"PK\x03\x04", 20, local_flags,
                                0, 0, 0, crc, len(body), size,
                                len(local_name), len(extra)) + local_name + extra + row.get("payload", body))
        central.append(struct.pack("<4s6H3I5H2I", b"PK\x01\x02", row.get("made", 0),
                                   20, flag, 0, 0, 0, crc, len(body), size,
                                   len(name), 0, 0, 0, 0, row.get("attrs", 0), offset) + name)
    start = len(data)
    directory = b"".join(central)
    data.extend(directory + struct.pack("<4s4H2IH", b"PK\x05\x06", 0, 0, len(central),
                                        len(central), len(directory), start, 0))
    path.write_bytes(data)


class ExtractApkAssetsTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        self.apk = self.root / "fixture.apk"
        self.out = self.root / "output"
        self.out.mkdir()

    def run_extract(self, *args):
        return subprocess.run([sys.executable, str(SCRIPT), str(self.apk), *map(str, args)],
                              capture_output=True, text=True, errors="replace", timeout=20)

    def extract(self):
        return self.run_extract(str(self.out))

    def assert_rejected(self, rows, message):
        raw_zip(self.apk, rows)
        before = hashlib.sha256(self.apk.read_bytes()).hexdigest()
        result = self.extract()
        self.assertNotEqual(result.returncode, 0, result.stdout)
        self.assertIn(message, result.stderr, result.stderr)
        self.assertFalse((self.out / "assets").exists(), "partial runtime was published")
        self.assertFalse((self.root / "escape").exists(), "path escaped")
        self.assertEqual(hashlib.sha256(self.apk.read_bytes()).hexdigest(), before)

    def test_dos_utf8_exact_name_and_only_assets(self):
        raw_zip(self.apk, [PROJECT, UNICODE, ("classes.dex", b"not a game resource")])
        # The tiny reproducer is a valid archive, not intentionally corrupt.
        with zipfile.ZipFile(self.apk) as z:
            self.assertIsNone(z.testzip())
            self.assertEqual(z.read(UNICODE[0]), UNICODE[1])
        before = hashlib.sha256(self.apk.read_bytes()).hexdigest()
        result = self.extract()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("PACKED_EXTRACT entries=3 assets=2 bytes=24 utf8=1 crc=3", result.stdout)
        actual = {str(p.relative_to(self.out)): p.read_bytes()
                  for p in self.out.rglob("*") if p.is_file()}
        self.assertEqual(actual, dict([PROJECT, UNICODE]))
        self.assertEqual(hashlib.sha256(self.apk.read_bytes()).hexdigest(), before)

    def test_standard_deflate_and_explicit_directory(self):
        with zipfile.ZipFile(self.apk, "w", compression=zipfile.ZIP_DEFLATED) as z:
            z.writestr("assets/", b"")
            z.writestr("assets/.godot/", b"")
            z.writestr(*PROJECT)
            z.writestr(*UNICODE)
        result = self.extract()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual((self.out / UNICODE[0]).read_bytes(), UNICODE[1])
        self.assertIn("assets=2 bytes=24", result.stdout)

    def test_standard_zip64_end_records_still_extract_exact_names(self):
        raw_zip(self.apk, [PROJECT, UNICODE])
        data = self.apk.read_bytes()
        _, _, _, count, _, size, start, _ = struct.unpack("<4s4H2IH", data[-22:])
        record = struct.pack("<4sQ2H2I4Q", b"PK\x06\x06", 44, 45, 45, 0, 0,
                             count, count, size, start)
        locator = struct.pack("<4sIQI", b"PK\x06\x07", 0, len(data)-22, 1)
        end = struct.pack("<4s4H2IH", b"PK\x05\x06", 0, 0, 65535, 65535, 0xffffffff, 0xffffffff, 0)
        self.apk.write_bytes(data[:-22] + record + locator + end)
        with zipfile.ZipFile(self.apk) as z:
            self.assertIsNone(z.testzip())
        result = self.extract()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual((self.out / UNICODE[0]).read_bytes(), UNICODE[1])

    def test_audit_is_read_only_and_checks_all_entries(self):
        raw_zip(self.apk, [PROJECT, UNICODE, ("classes.dex", b"native")])
        before = hashlib.sha256(self.apk.read_bytes()).hexdigest()
        result = self.run_extract("--audit")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("PACKED_AUDIT entries=3 assets=2 bytes=24 utf8=1 crc=3", result.stdout)
        self.assertEqual(list(self.out.iterdir()), [])
        self.assertEqual(hashlib.sha256(self.apk.read_bytes()).hexdigest(), before)

    def test_unsafe_names_before_writing_any_asset(self):
        names = ("assets/../escape", "../escape", "/assets/escape", "assets\\escape",
                 "assets/./escape", "assets//escape", "C:/escape", "assets/C:escape",
                 "assets/invalid\x00tail", "assets/control\x1f", "assets/escape. ", "assets/NUL.txt")
        for name in names:
            with self.subTest(name=name):
                self.assert_rejected([PROJECT, (name, b"x")], "unsafe archive name")

    def test_duplicate_and_file_directory_collision(self):
        self.assert_rejected([PROJECT, PROJECT], "duplicate archive name")
        self.assert_rejected([PROJECT, ("assets/a", b"x"), ("assets/a/b", b"x")], "file/directory collision")
        self.assert_rejected([PROJECT, ("assets/a/", b""), ("assets/a", b"x")], "duplicate archive name")
        self.assert_rejected([PROJECT, ("assets/A", b"x"), ("assets/a", b"y")], "duplicate archive name")

    def test_symlink_and_special_file_rejected(self):
        for kind in (stat.S_IFLNK, stat.S_IFIFO, stat.S_IFCHR):
            with self.subTest(kind=kind):
                self.assert_rejected([PROJECT, dict(name="assets/escape", body=b"../escape",
                    made=(3 << 8) | 20, attrs=(kind | 0o777) << 16)], "nonregular archive entry")

    def test_missing_project_or_project_is_directory(self):
        self.assert_rejected([UNICODE], "missing assets/project.binary")
        self.assert_rejected([("assets/project.binary/", b"")], "missing assets/project.binary")
        self.assert_rejected([("assets/project.binary", b"")], "empty assets/project.binary")

    def test_local_name_and_flags_must_match_exactly(self):
        self.assert_rejected([PROJECT, dict(name="assets/a", local_name=b"assets/b", body=b"x")],
                             "local/central header mismatch")
        self.assert_rejected([PROJECT, dict(name=UNICODE[0], local_flags=0, body=b"x")],
                             "local/central header mismatch")

    def test_invalid_utf8_and_encryption(self):
        self.assert_rejected([PROJECT, dict(name=b"assets/\xff", flag=0x800, body=b"x")], "APK archive")
        self.assert_rejected([PROJECT, dict(name="assets/private", flag=1, body=b"x")], "encrypted archive entry")

    def test_bounded_sizes_before_extraction(self):
        self.assert_rejected([PROJECT, dict(name="assets/big", body=b"x", size=(2 << 30)+1)],
                             "archive size limit")
        large = [dict(name=f"assets/big{i}", body=b"x", size=2 << 30) for i in range(5)]
        self.assert_rejected([PROJECT, *large], "archive size limit")

    def test_central_metadata_is_bounded_before_zipfile_allocation(self):
        raw_zip(self.apk, [PROJECT])
        data = bytearray(self.apk.read_bytes())
        # Declared central directory metadata beyond the 64 MiB policy.
        struct.pack_into("<I", data, len(data) - 22 + 12, (64 << 20) + 1)
        self.apk.write_bytes(data)
        result = self.run_extract("--audit")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("central directory size limit", result.stderr)
        self.assertEqual(list(self.out.iterdir()), [])

    def test_crc_failure_never_publishes_partial_assets(self):
        for name in ("assets/broken", "classes.dex"):
            with self.subTest(name=name):
                self.assert_rejected([PROJECT, dict(name=name, body=b"good", payload=b"evil")], "CRC")
                result = self.run_extract("--audit")
                self.assertNotEqual(result.returncode, 0)
                self.assertIn("CRC", result.stderr)

    def test_empty_entry_bad_crc_is_not_skipped(self):
        self.assert_rejected([PROJECT, dict(name="assets/empty", body=b"", crc=1)], "CRC")

    def test_declared_end_entry_count_cannot_hide_a_record(self):
        raw_zip(self.apk, [PROJECT, UNICODE])
        data = bytearray(self.apk.read_bytes())
        struct.pack_into("<HH", data, len(data)-22+8, 1, 1)
        self.apk.write_bytes(data)
        result = self.run_extract("--audit")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("archive entry count mismatch", result.stderr)

    def test_existing_destination_not_modified(self):
        raw_zip(self.apk, [PROJECT])
        existing = self.out / "assets"
        existing.mkdir()
        marker = existing / "keep.txt"
        marker.write_text("already there")
        result = self.extract()
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("existing assets destination", result.stderr)
        self.assertEqual(marker.read_text(), "already there")

    def test_symlink_destination_root_rejected(self):
        raw_zip(self.apk, [PROJECT])
        link = self.root / "output_link"
        link.symlink_to(self.out, target_is_directory=True)
        result = self.run_extract(link)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("private destination", result.stderr)
        self.assertEqual(list(self.out.iterdir()), [])


if __name__ == "__main__":
    unittest.main()

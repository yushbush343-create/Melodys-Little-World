"""Exact per-look release coverage: a green aggregate alone is insufficient."""
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "scripts"))
from check_creator_shard import confirm


def report(kind, shard):
    ids = [f"atelier_{i:02d}" for i in range(1, 61)]
    if kind == "feel":
        models = (["plush"] + ids)[shard::4]
        return [f"STUDIO_MODEL id={x} failed=0" for x in models]
    models = (["original"] if shard == 0 else []) + ids[shard::4]
    return [f"CREATOR_MATRIX_MODEL {x} passed=true" for x in models] + [
        f"CREATOR_MATRIX_COVERAGE completed={len(models)} requested={len(models)} models=" + ",".join(models)]


class CreatorShardGateTest(unittest.TestCase):
    def test_exact_all_four_shards(self):
        for s in range(4):
            for kind in ("matrix", "feel"):
                with self.subTest(kind=kind, shard=s):
                    confirm(kind, s, ["Godot Engine"] + report(kind, s))

    def test_missing_duplicated_swapped_or_foreign_model(self):
        for kind in ("matrix", "feel"):
            lines = report(kind, 0)
            for bad in [lines[1:], [lines[0]] + lines, [lines[1], lines[0]] + lines[2:],
                        [lines[0].replace("original", "intruder").replace("plush", "intruder")] + lines[1:]]:
                with self.subTest(kind=kind, bad=bad[0]), self.assertRaises(ValueError):
                    confirm(kind, 0, bad)

    def test_explicit_failure_cannot_be_hidden_by_later_green(self):
        for kind, fail in [("matrix", "CREATOR_MATRIX_MODEL original passed=false"), ("feel", "STUDIO_MODEL id=plush failed=1")]:
            with self.subTest(kind=kind), self.assertRaises(ValueError):
                confirm(kind, 0, [fail] + report(kind, 0))

    def test_inaccurate_or_repeated_coverage_rejected(self):
        lines = report("matrix", 0)
        for bad in [lines[:-1], lines + lines[-1:], lines[:-1] + [lines[-1].replace("completed=16", "completed=15")]]:
            with self.assertRaises(ValueError):
                confirm("matrix", 0, bad)

    def test_wrong_suite_or_range_rejected(self):
        for kind, s in [("matrix", -1), ("feel", 4), ("other", 0)]:
            with self.assertRaises(ValueError):
                confirm(kind, s, [])


if __name__ == "__main__":
    unittest.main()

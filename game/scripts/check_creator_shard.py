#!/usr/bin/env python3
"""Reject a truncated or repeated model matrix, even when the suite prints its final marker."""
import re
import sys
from pathlib import Path

def confirm(suite, shard, lines):
    if shard not in range(4):
        raise ValueError("Expected shard 0–3")
    looks = [f"atelier_{n:02d}" for n in range(1, 61)]
    if suite == "matrix":
        expected = (["original"] if shard == 0 else []) + looks[shard::4]
        prefix, success = "CREATOR_MATRIX_MODEL", r"CREATOR_MATRIX_MODEL (\S+) passed=true"
        n = len(expected)
        summary = f"CREATOR_MATRIX_COVERAGE completed={n} requested={n} models=" + ",".join(expected)
        if [line for line in lines if line.startswith("CREATOR_MATRIX_COVERAGE ")] != [summary]:
            raise ValueError("Wrong or missing completed matrix coverage line")
    elif suite == "feel":
        expected = (["plush"] + looks)[shard::4]
        prefix, success = "STUDIO_MODEL", r"STUDIO_MODEL id=(\S+) failed=0"
    else:
        raise ValueError("Unknown studio suite")
    actual = []
    for line in lines:
        if not line.startswith(prefix):
            continue
        match = re.fullmatch(success, line)
        if not match:
            raise ValueError(f"Unsuccessful or malformed {suite} model marker: {line}")
        actual.append(match[1])
    if actual != expected:
        raise ValueError(f"Wrong model coverage for {suite} {shard}/4: expected {expected!r}, got {actual!r}")

if __name__ == "__main__":
    try:
        confirm(sys.argv[1], int(sys.argv[2]), Path(sys.argv[3]).read_text().splitlines())
    except (ValueError, OSError, IndexError) as exc:
        sys.exit(f"Creator release check failed: {exc}")

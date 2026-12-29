#!/usr/bin/env bash
# Script errors (Godot sometimes logs these without exiting nonzero) and timeouts fail.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
export XDG_CONFIG_HOME="$work/config" XDG_CACHE_HOME="$work/cache" XDG_DATA_HOME="$work/data"
engine=${GODOT_BIN:-godot}
timeout 120 "$engine" --headless --path "$here" --import 2>&1 | tee "$work/import.log"
timeout 90 "$engine" --headless --path "$here" --script res://tests/test_personal.gd 2>&1 | tee "$work/test.log"
if grep -E 'SCRIPT ERROR|^ERROR:' "$work"/{import,test}.log; then exit 1; fi
grep -E '^PERSONAL_QA_RESULT checks=[1-9][0-9]* failed=0 ' "$work/test.log"

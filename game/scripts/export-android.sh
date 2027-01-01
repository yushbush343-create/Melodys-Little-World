#!/usr/bin/env bash
# Local offline personal QA export. No downloads, deployment or publish.
set -euo pipefail
umask 077
project="$(cd "$(dirname "$0")/.." && pwd -P)"
godot="${GODOT_BIN:-godot}"
: "${ANDROID_HOME:?Android SDK required (platform 36, build-tools 36.1.0)}"
: "${JAVA_HOME:?Java 17+ with java and keytool required}"
: "${GODOT_ANDROID_KEYSTORE_DEBUG_PATH:?Absolute local QA keystore path outside project}"
: "${GODOT_ANDROID_KEYSTORE_DEBUG_USER:?Local QA signing alias}"
: "${GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD:?Local QA signing password}"
export GODOT_ANDROID_KEYSTORE_DEBUG_PATH GODOT_ANDROID_KEYSTORE_DEBUG_USER GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD
[[ "$("$godot" --version 2>/dev/null)" == '4.8.stable.official.6b1d9928d' ]] || { echo 'Godot 4.8 stable required.' >&2; exit 1; }
template="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/4.8.stable/android_debug.apk"
[[ -f "$template" ]] || { echo 'Missing official Godot 4.8 Android debug export template.' >&2; exit 1; }
printf '%s  %s\n' '1814b37b1cb96da6ea6215fefeba2fe48c352f6c1c1a082493dc2bd2031cb023' "$template" | sha256sum -c -
for path in "$ANDROID_HOME/platforms/android-36/android.jar" "$ANDROID_HOME/build-tools/36.1.0/apksigner" "$ANDROID_HOME/platform-tools/adb" "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" "$JAVA_HOME/bin/keytool" "$GODOT_ANDROID_KEYSTORE_DEBUG_PATH"; do
  [[ -f "$path" ]] || { echo "Missing prerequisite: $path" >&2; exit 1; }
done
case "$(realpath "$GODOT_ANDROID_KEYSTORE_DEBUG_PATH")" in "$project"/*) echo 'Keep signing keys outside the repository.' >&2; exit 1;; esac
apk="$(realpath -m "${1:-$project/../mlw-gpt2-delivery/Melodys-Little-World-Personal-GPT2.apk}")"
if (($#)); then shift; fi
case "$apk" in "$project"/*) echo 'Write the APK outside the project.' >&2; exit 1;; esac
mkdir -p "$(dirname "$apk")"
config="$(mktemp -d)"; trap 'rm -rf -- "$config"' EXIT
export XDG_CONFIG_HOME="$config/config" XDG_CACHE_HOME="$config/cache"
mkdir -p "$XDG_CONFIG_HOME/godot" "$XDG_CACHE_HOME"
python3 - "$XDG_CONFIG_HOME/godot/editor_settings-4.8.tres" "$JAVA_HOME" "$ANDROID_HOME" <<'PY'
import json,sys
from pathlib import Path
out,java,sdk = sys.argv[1:]
Path(out).write_text('[gd_resource type="EditorSettings" format=3]\n\n[resource]\n' +
    'export/android/java_sdk_path = '+json.dumps(str(Path(java).resolve()))+'\n' +
    'export/android/android_sdk_path = '+json.dumps(str(Path(sdk).resolve()))+'\n')
PY
# Check the same production inputs survive the whole source→APK run without
# a concurrent edit. Generated editor cache/remap/UID metadata is excluded.
snapshot_tree() {
  python3 - "$project" <<'PYTREE'
import hashlib, pathlib, sys
root=pathlib.Path(sys.argv[1])
roots=[root/name for name in ("project.godot","export_presets.cfg","main.tscn","icon.svg","assets","core","play","scene","ui","licenses")]
files=[]
for path in roots:
    candidates=path.rglob('*') if path.is_dir() else [path]
    for f in candidates:
        rel=f.relative_to(root)
        if not f.is_file() or any(part.startswith('.') or part=='tests' for part in rel.parts): continue
        if f.name.startswith('qa_') or f.suffix in ('.import','.uid','.md5','.py','.sh','.log'): continue
        if f.suffix=='.md' and rel.parts[0]!='licenses': continue
        files.append(f)
digest=hashlib.sha256()
for f in sorted(files):
    digest.update(str(f.relative_to(root)).encode()+b'\0')
    digest.update(hashlib.sha256(f.read_bytes()).digest())
print(digest.hexdigest())
PYTREE
}
snapshot_gate() {
  python3 - "$project" <<'PYGATE'
import hashlib,pathlib,sys
root=pathlib.Path(sys.argv[1])
files=[f for base in ('tests','ui/tests') for suffix in ('*.gd','*.py') for f in (root/base).rglob(suffix)]
files += [root/'scene/qa_room.gd'] + [f for suffix in ('*.gd','*.py','*.sh') for f in (root/'scripts').rglob(suffix)]
digest=hashlib.sha256()
for f in sorted(files):
    digest.update(str(f.relative_to(root)).encode()+b'\0')
    digest.update(hashlib.sha256(f.read_bytes()).digest())
print(digest.hexdigest())
PYGATE
}
frozen_gate="$(snapshot_gate)"
frozen_tree="$(snapshot_tree)"
printf 'Frozen production input SHA256: %s\nFrozen QA gate SHA256: %s\n' "$frozen_tree" "$frozen_gate"
verify_frozen() {
  [[ "$(snapshot_tree)" == "$frozen_tree" ]] || { echo 'Production source changed during QA/export; re-freeze then rebuild.' >&2; exit 1; }
  [[ "$(snapshot_gate)" == "$frozen_gate" ]] || { echo 'QA scripts changed during build; re-freeze then rebuild.' >&2; exit 1; }
}
timeout "${MLW_IMPORT_TIMEOUT:-2400}" "$godot" --headless --path "$project" --import 2>&1 | tee "$config/import.log"
if grep -Eq 'SCRIPT ERROR|^ERROR:' "$config/import.log"; then exit 1; fi
# Check the complete authoring inventory before spending time on any runtime
# suite. A successful boot cannot hide absent or blank menu artwork.
timeout "${MLW_QA_TIMEOUT:-1800}" "$godot" --headless --path "$project" --script res://scripts/audit-authored-assets.gd -- "$config/authored-assets.json" 2>&1 | tee "$config/asset-audit.log"
if grep -Eq 'SCRIPT ERROR|^ERROR:' "$config/asset-audit.log" || ! grep -Eq '^AUTHORED_ASSET_RESULT total=[1-9][0-9]* failed=0$' "$config/asset-audit.log"; then exit 1; fi
python3 -B -m unittest discover -s "$project/tests" -p 'test_*.py'
timeout "${MLW_QA_TIMEOUT:-1800}" "$godot" --headless --path "$project" --script res://tests/test_art_bake_routes.gd 2>&1 | tee "$config/art-route.log"
if grep -Eq 'SCRIPT ERROR|^ERROR:' "$config/art-route.log" || ! grep -Eq '^ART_ROUTE checks=[1-9][0-9]* failed=0$' "$config/art-route.log"; then exit 1; fi
"$(dirname "$0")/check-packed-game.sh" --source "$@"
verify_frozen
timeout "${MLW_EXPORT_TIMEOUT:-1200}" "$godot" --headless --path "$project" --export-debug 'Android Personal GPT2' "$apk" 2>&1 | tee "$config/export.log"
if grep -Eq 'SCRIPT ERROR|^ERROR:' "$config/export.log"; then exit 1; fi
test -s "$apk"
"$(dirname "$0")/verify-android.sh" "$apk"
"$(dirname "$0")/check-packed-game.sh" "$apk" "$@"
verify_frozen
printf 'Production source unchanged across source test/export/packed QA: %s\n' "$frozen_tree"

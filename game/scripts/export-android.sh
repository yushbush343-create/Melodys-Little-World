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
for path in "$ANDROID_HOME/platforms/android-36/android.jar" "$ANDROID_HOME/build-tools/36.1.0/apksigner" "$ANDROID_HOME/platform-tools/adb" "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" "$JAVA_HOME/bin/keytool" "$GODOT_ANDROID_KEYSTORE_DEBUG_PATH"; do
  [[ -f "$path" ]] || { echo "Missing prerequisite: $path" >&2; exit 1; }
done
case "$(realpath "$GODOT_ANDROID_KEYSTORE_DEBUG_PATH")" in "$project"/*) echo 'Keep signing keys outside the repository.' >&2; exit 1;; esac
apk="$(realpath -m "${1:-$project/../mlw-phase1-delivery/Melodys-Little-World-Personal-QA1.apk}")"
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
timeout 240 "$godot" --headless --path "$project" --import 2>&1 | tee "$config/import.log"
if grep -Eq 'SCRIPT ERROR|^ERROR:' "$config/import.log"; then exit 1; fi
"$(dirname "$0")/check-packed-game.sh" --source "$@"
timeout 240 "$godot" --headless --path "$project" --export-debug 'Android Personal QA1' "$apk" 2>&1 | tee "$config/export.log"
if grep -Eq 'SCRIPT ERROR|^ERROR:' "$config/export.log"; then exit 1; fi
test -s "$apk"
"$(dirname "$0")/verify-android.sh" "$apk"
"$(dirname "$0")/check-packed-game.sh" "$apk" "$@"

#!/usr/bin/env bash
# Roadmap-wide gameplay checks inherited from v20. Invoked by the normal
# check-packed-game.sh release gate; do not run a render check on a dummy display.
# This helper receives a prepared project mount and private test directory.
set -euo pipefail
game="$1"; scripts="$2"; scratch="$3"; scope="$4"; shift 4
engine="${GODOT_BIN:-godot}"
mkdir -p "$scratch"
one() {
  local suite="$1" expected="$2"; shift 2
  local label="${suite}-${*// /_}"
  label="${label//\//_of_}"
  local log="$scratch/$label.log"
  printf 'World QA: %s %s\n' "$suite" "$*"
  local -a display=(--headless)
  if [[ "$scope" == light ]]; then display=(); fi
  if ! XDG_DATA_HOME="$scratch/saves/$label" timeout "${MLW_WORLD_TIMEOUT:-1800}" "$engine" "${display[@]}" --fixed-fps 60 --path "$game" "${pack[@]}" --script "$scripts/$suite.gd" -- "$@" >"$log" 2>&1; then
    cat "$log"; return 1
  fi
  cat "$log"
  if grep -Eq 'SCRIPT ERROR|^ERROR:' "$log" || ! grep -Eq "$expected" "$log"; then
    echo "World QA failed or was truncated: $label" >&2; return 1
  fi
  if [[ "$suite" == test_atelier && "${1:-}" == models ]]; then
    python3 "$scripts/../scripts/check_atelier_shard.py" "$2" "$log"
  fi
}
feel() { one test_feel "^FEEL_RESULT $* checks=[1-9][0-9]* failed=0$" "$@"; }
pack=("$@")
case "$scope" in
  gameplay)
    # The inherited Atelier test formerly tried every borrowed piece on all 60
    # models in a single 600s process. Keep its entire test body: warm shaders
    # once, run one exact model per isolated bounded shard, and run the original
    # cross-model save/selection interaction contract once.
    one test_atelier '^ATELIER_WARMUP_RESULT checks=1280 paths=1278 failed=0$' warmup
    for lane in {0..59}; do
      one test_atelier "^ATELIER_MODELS_RESULT checks=[1-9][0-9]* failed=0 completed=1 requested=1 shard=$lane/60$" models "$lane/60"
    done
    one test_atelier '^ATELIER_CONTRACT_RESULT checks=[1-9][0-9]* failed=0$' contract
    # All release looks, not just the original and one representative Collector.
    for model in plush $(printf 'atelier_%02d ' {1..60}); do
      feel moves "$model"
      feel town "$model"
      feel place "$model" 0 1
    done
    for lane in 0 1 2 3; do
      feel reach "$lane" 4
      feel camera "$lane" 4
      feel screens "$lane"
    done
    feel studio_bounds # intentional off-site stage vs a genuinely lost character
    feel silly 21029
    one test_backup_migration '^BACKUP_MIGRATION_RESULT checks=66 failed=0$'
    one test_craft_material_lifetime '^CRAFT_MATERIAL_LIFETIME products=100 checks=700 failed=0$'
    one test_photo_in_preflight '^PHOTO_IN_PREFLIGHT checks=11 failed=0$'
    one test_clinic_guest_request_lifetime '^CLINIC_GUEST_REQUEST_LIFETIME checks=11 failed=0$'
    # Original playground's named independent parts, including all jobs, crafts,
    # games, brewing, naps and v20 story; don't hide untested parts behind "smoke".
    for part in a b c d e f g h i j k l m n o p q r s t u v w y z A B C D; do
      one test_playground '^PLAYGROUND_RESULT checks=[1-9][0-9]* failed=0$' "$part"
    done ;;
  light)
    for home in splash strawberry bakery library tower greenhouse seaside nursery manor; do feel light "$home"; done ;;
  *) echo "Expected gameplay or light" >&2; exit 2 ;;
esac

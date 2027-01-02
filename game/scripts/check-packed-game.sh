#!/usr/bin/env bash
# Verify exact APK assets or the corresponding source with matching host Godot; no device runtime claim.
set -euo pipefail
umask 077
input="${1:?Pass locally built signed QA APK or --source}"; shift
project="$(cd "$(dirname "$0")/.." && pwd -P)"
godot="${GODOT_BIN:-godot}"
tmp="$(mktemp -d)"; trap 'rm -rf -- "$tmp"' EXIT
pack_args=()
if [[ "$input" == --source ]]; then
  game="$project"
  label="Source"
elif [[ "$input" == *.pck ]]; then
  # Tests still live outside the pack. All res:// resources are read from the
  # specified pack, never the source checkout or an augmented extracted project.
  pack="$(realpath "$input")"
  [[ -s "$pack" ]] || { echo "Missing QA data pack: $pack" >&2; exit 1; }
  game="$tmp/pck-project"; mkdir -p "$game"
  pack_args=(--main-pack "$pack")
  label="Exported PCK (not an APK)"
else
  apk="$(realpath "$input")"
  python3 -B "$project/scripts/extract_apk_assets.py" "$apk" "$tmp"
  game="$tmp/assets"
  label="Packed"
fi
export XDG_CONFIG_HOME="$tmp/config" XDG_CACHE_HOME="$tmp/cache" XDG_DATA_HOME="$tmp/data"
timeout 120 "$godot" --headless --path "$game" "${pack_args[@]}" --quit-after 30 >"$tmp/start.log" 2>&1
cat "$tmp/start.log"
if grep -Eq 'SCRIPT ERROR|^ERROR:' "$tmp/start.log"; then exit 1; fi
# Use --creator for this same complete v21 gate without the older suites.
# Every model runs through the real studio, in a fresh save directory for each test.
if (($#==0)) || [[ "${1:-}" == "--creator" ]]; then
  creator_run() {
    local name="$1" marker="$2"; shift 2
    local suite="$project/tests/$name.gd"
    local data="$tmp/creator-data/$name-${*// /_}"
    [[ -f "$suite" ]] || { echo "Missing Creator suite: $suite" >&2; return 1; }
    echo "$label Creator QA: $name $*"
    if ! XDG_DATA_HOME="$data" timeout "${MLW_QA_TIMEOUT:-600}" "$godot" --headless --fixed-fps 60 --path "$game" "${pack_args[@]}" --script "$suite" -- "$@" >"$tmp/creator.log" 2>&1; then
      cat "$tmp/creator.log"; return 1
    fi
    cat "$tmp/creator.log"
    if grep -Eq 'SCRIPT ERROR|^ERROR:' "$tmp/creator.log" || ! grep -Eq "$marker" "$tmp/creator.log"; then
      echo "Failed Creator assertions or missing final sentinel: $name $*" >&2; return 1
    fi
  }
  creator_run test_share_codes '^SHARE CODES: ([1-9][0-9]*)/\1 checks passed$'
  creator_run test_album '^Album: [1-9][0-9]* checks, 0 failed \(headless\)$'
  creator_run test_share_code_flow '^SHARE PAGE: ([1-9][0-9]*)/\1 passed; native clipboard=(false|true)$'
  creator_run test_studio_quiet '^STUDIO_QUIET checks=[1-9][0-9]* failed=0$'
  creator_run test_studio_ownership '^STUDIO_OWNERSHIP_RESULT checks=35 failed=0$'
  creator_run test_studio_collector_heart '^CREATOR_HEART models=60 passed=60 failed=0$' all
  creator_run test_photo_motion_smoothness '^PHOTO_SMOOTH_RESULT models=60 clips=120 samples=21720 checks=544 failed=0$'
  creator_run test_rain_fields '^RAIN_FIELD_GEOMETRY checks=249648 failed=0$'
  creator_run test_weather_batch_geometry '^WEATHER_BATCH_GEOMETRY checks=757824 failed=0$'
  creator_run test_photo_workshop '^PHOTO_ART_RESULT checks=[1-9][0-9]* failed=0$' art
  for model in plush atelier_21; do
    creator_run test_photo_workshop '^PHOTO_ART_RESULT checks=[1-9][0-9]* failed=0$' play "$model"
  done
  for shard in 0 1 2 3; do
    creator_run test_creator_matrix '^CREATOR_MATRIX_RESULT checks=[1-9][0-9]* failed=0$' all "$shard/4"
    python3 "$project/scripts/check_creator_shard.py" matrix "$shard" "$tmp/creator.log"
    creator_run test_studio_feel '^STUDIO_FEEL passed=[1-9][0-9]* failed=0$' all "$shard/4"
    python3 "$project/scripts/check_creator_shard.py" feel "$shard" "$tmp/creator.log"
  done
  echo "$label Creator: original Melody and all 60 Collector models passed the headless gate."
  if [[ "${1:-}" == "--creator" ]]; then
    shift
    if (($#==0)); then exit 0; fi
  fi
fi
# Separate invocations permit real-display infrastructure to run the light gate.
# A default full release includes both; --creator alone never claims world QA.
if (($#==0)); then
  for scope in gameplay light; do
    bash "$project/scripts/check-world-gates.sh" "$game" "$project/tests" "$tmp/world-$scope" "$scope" "${pack_args[@]}"
  done
elif [[ "$1" == --world-gameplay || "$1" == --world-light ]]; then
  scope="${1#--world-}"
  bash "$project/scripts/check-world-gates.sh" "$game" "$project/tests" "$tmp/world-$scope" "$scope" "${pack_args[@]}"
  shift; if (($#==0)); then exit 0; fi
fi
if (($#==0)); then
  # Phase0 singleton runtime/integration contracts are historical; the world
  # runtime and Phase1 integration contracts replace those two only.
  for test in ui/tests/play_motion_contract.gd tests/test_character_studio_main_qa22.gd tests/test_character_live_matrix_qa22.gd ui/tests/character_studio_contract.gd tests/test_character_collection_phase22.gd tests/test_character_save_phase22.gd tests/test_character_motion_qa22.gd tests/test_surface_studio_main_qa21.gd tests/test_fabric_patterns_phase21.gd tests/test_surface_stickers_phase21.gd ui/tests/stitch_studio_contract.gd tests/test_decor_storage_phase21.gd tests/test_custom_save_phase2.gd tests/test_custom_runtime_phase2.gd tests/test_wardrobe.gd tests/test_part_colors_phase2.gd tests/test_catalog_color_regions_phase2.gd tests/test_room_style_phase2.gd tests/test_camera_cozy_phase2.gd tests/test_phase1_integration.gd tests/test_world_runtime.gd tests/test_world_save.gd tests/test_room_templates.gd tests/test_room_style_phase1.gd tests/test_sandbox_placement.gd tests/test_catalog.gd tests/test_catalog_qa11.gd tests/test_catalog_saved_qa11.gd tests/test_character_phase0.gd tests/test_placement.gd tests/test_save_phase0.gd tests/test_graphics_phase0.gd tests/test_personal.gd scene/qa_room.gd ui/tests/hud_contract.gd ui/tests/phase0_menu_contract.gd ui/tests/phase1_panel_contract.gd ui/tests/phase2_panel_contract.gd tests/test_cottage.gd tests/test_cottage_catalog.gd tests/test_cottage_editor.gd tests/test_cottage_models.gd tests/test_cottage_previews.gd tests/test_cottage_rooms.gd tests/test_cottage_runtime.gd tests/test_cottage_travel.gd tests/test_whole_house.gd; do
    [[ -f "$project/$test" ]] || { echo "Required QA file missing: $test" >&2; exit 1; }
    set -- "$@" "$test"
  done
  if [[ -f "$project/tests/test_camera.gd" ]]; then set -- "$@" tests/test_camera.gd; fi
fi
if (($#==0)); then echo 'No packed integration tests found.' >&2; exit 1; fi
for test in "$@"; do
  echo "$label QA: $test"
  test_data="$tmp/testdata/${test//\//_}"
  if ! XDG_DATA_HOME="$test_data" timeout 600 "$godot" --headless --path "$game" "${pack_args[@]}" --script "$project/$test" --quit-after 1600 >"$tmp/test.log" 2>&1; then cat "$tmp/test.log"; exit 1; fi
  cat "$tmp/test.log"
  if grep -Eq 'SCRIPT ERROR|^ERROR:' "$tmp/test.log"; then exit 1; fi
  case "$test" in
    tests/test_cottage_models.gd) grep -Eq '^COTTAGE_MODELS_RESULT checks=[1-9][0-9]* failed=0' "$tmp/test.log" || exit 1 ;;
    tests/test_cottage*.gd|tests/test_whole_house.gd) grep -Eq '^[A-Z ]+ PASS' "$tmp/test.log" || exit 1 ;;
    ui/tests/play_motion_contract.gd) grep -Eq '^QA22B_PLAY_MOTION_UI checks=[1-9][0-9]* failed=0( |$)' "$tmp/test.log";;
    tests/test_character_studio_main_qa22.gd) grep -Eq '^QA22_CHARACTER_STUDIO_MAIN checks=[1-9][0-9]* failed=0( |$)' "$tmp/test.log";;
    tests/test_character_live_matrix_qa22.gd) grep -Eq '^QA22_LIVE_MATRIX_RESULT checks=[1-9][0-9]* failed=0 design_count=10 outfit_count=11 look_cases=11 pose_cases=1287 samples=3861 min_idle=27 min_emote=90$' "$tmp/test.log";;
    tests/test_atelier.gd) grep -Eq "^ATELIER_RESULT checks=[1-9][0-9]* failed=0$" "$tmp/test.log";;
    ui/tests/character_studio_contract.gd) grep -Eq '^QA22_CHARACTER_UI_RESULT checks=[1-9][0-9]* failed=0( |$)' "$tmp/test.log";;
    tests/test_character_collection_phase22.gd) grep -Eq '^QA22_COLLECTION_RESULT checks=[1-9][0-9]* failed=0( |$)' "$tmp/test.log";;
    tests/test_character_save_phase22.gd) grep -Eq '^QA22_CHARACTER_SAVE_RESULT checks=[1-9][0-9]* failed=0( |$)' "$tmp/test.log";;
    tests/test_character_motion_qa22.gd) grep -Eq '^QA22_MOTION_RESULT checks=[1-9][0-9]* failed=0( |$)' "$tmp/test.log";;
    tests/test_surface_studio_main_qa21.gd) grep -Eq '^QA21_STUDIO_MAIN_RESULT checks=[1-9][0-9]* failed=0( |$)' "$tmp/test.log";;
    tests/test_fabric_patterns_phase21.gd) grep -Eq '^QA21_FABRIC_RESULT checks=[1-9][0-9]* failed=0( |$)' "$tmp/test.log";;
    tests/test_surface_stickers_phase21.gd) grep -Eq '^QA21_STICKERS_RESULT checks=[1-9][0-9]* failed=0( |$)' "$tmp/test.log";;
    ui/tests/stitch_studio_contract.gd) grep -Eq '^QA21_STUDIO_UI_RESULT checks=[1-9][0-9]* failed=0( |$)' "$tmp/test.log";;
    tests/test_decor_storage_phase21.gd) grep -Eq '^QA21_DECOR_STORAGE_RESULT checks=[1-9][0-9]* failed=0$' "$tmp/test.log";;
    tests/test_wardrobe.gd) grep -Eq '^WARDROBE_QA_RESULT checks=[1-9][0-9]* failed=0 base_meshes=119 base_triangles=142214 color_roles=117 choices=38 ' "$tmp/test.log"; grep -Eq '(^| )four_outfits=4( |$)' "$tmp/test.log"; grep -Eq '(^| )full_outfits=10 expanded_choices=20 ensemble_switches=30 animated_fitting_frames=480( |$)' "$tmp/test.log";;
    tests/test_custom_runtime_phase2.gd) grep -Eq '^QA2_RUNTIME_RESULT checks=[1-9][0-9]* failed=0$' "$tmp/test.log";;
    tests/test_custom_save_phase2.gd) grep -Eq '^QA2_CUSTOM_SAVE_RESULT checks=[1-9][0-9]* failed=0$' "$tmp/test.log";;
    tests/test_catalog_color_regions_phase2.gd) grep -Eq '^QA2_REGION_RESULT checks=[1-9][0-9]* failed=0$' "$tmp/test.log";;
    tests/test_part_colors_phase2.gd) grep -Eq '^QA2_COLORS_RESULT checks=[1-9][0-9]* failed=0$' "$tmp/test.log";;
    tests/test_camera_cozy_phase2.gd) grep -Eq '^CAMERA_COZY_PHASE2_RESULT checks=[1-9][0-9]* failed=0$' "$tmp/test.log";;
    tests/test_room_style_phase2.gd) grep -Eq '^ROOM_STYLE_PHASE2_RESULT checks=[1-9][0-9]* failed=0$' "$tmp/test.log";;
    tests/test_room_templates.gd) grep -Eq '^ROOM_TEMPLATE_QA checks=[1-9][0-9]* failed=0$' "$tmp/test.log";;
    tests/test_room_style_phase1.gd) grep -Eq '^ROOM_STYLE_PHASE1_RESULT checks=[1-9][0-9]* failed=0$' "$tmp/test.log";;
    tests/test_catalog_saved_qa11.gd) grep -Eq '^QA11_SAVED_RESULT checks=[1-9][0-9]* failed=0$' "$tmp/test.log";;
    tests/test_catalog_qa11.gd) grep -Eq '^QA11_CATALOG_RESULT checks=[1-9][0-9]* failed=0$' "$tmp/test.log";;
    tests/test_catalog.gd) grep -Eq '^Catalog QA: .*; [1-9][0-9]* checks; 0 failures$' "$tmp/test.log";;
    tests/test_sandbox_placement.gd) grep -Eq '^SANDBOX_PHASE1 checks=[1-9][0-9]* failed=0 stress_items=' "$tmp/test.log";;
    tests/test_phase1_integration.gd) grep -Eq '^PHASE1_INTEGRATION checks=[1-9][0-9]* failed=0$' "$tmp/test.log";;
    tests/test_world_runtime.gd) grep -Eq '^WORLD_RUNTIME_RESULT checks=[1-9][0-9]* failed=0$' "$tmp/test.log";;
    tests/test_world_save.gd) grep -Eq '^WORLD_SAVE_RESULT checks=[1-9][0-9]* failed=0$' "$tmp/test.log";;
    tests/test_phase0_integration.gd) grep -Eq '^PHASE0_INTEGRATION checks=[1-9][0-9]* failed=0$' "$tmp/test.log";;
    tests/test_character_phase0.gd) grep -Eq '^CHARACTER_PHASE0 checks=[1-9][0-9]* failed=0 exact_triangles=142214$' "$tmp/test.log";;
    tests/test_save_runtime_phase0.gd) grep -Eq '^RUNTIME_SAVE_PHASE0 checks=[1-9][0-9]* failed=0$' "$tmp/test.log";;
    tests/test_save_phase0.gd) grep -Eq '^SAVE_PHASE0_RESULT checks=[1-9][0-9]* failed=0$' "$tmp/test.log";;
    tests/test_placement.gd) grep -Eq '^Placement QA: [1-9][0-9]* checks; 0 failures$' "$tmp/test.log";;
    ui/tests/phase2_panel_contract.gd) grep -Eq '^Phase2 panel: [1-9][0-9]* checks, 0 failures\.$' "$tmp/test.log";;
    ui/tests/phase1_panel_contract.gd) grep -Eq '^Phase1 panel: [1-9][0-9]* checks, 0 failures' "$tmp/test.log";;
    ui/tests/phase0_menu_contract.gd) grep -Eq '^Phase0 menu: [1-9][0-9]* checks, 0 failures' "$tmp/test.log";;
    tests/test_graphics_phase0.gd) grep -Eq '^GRAPHICS_PHASE0_RESULT checks=[1-9][0-9]* failed=0$' "$tmp/test.log";;
    tests/test_personal.gd) grep -Eq '^PERSONAL_QA_RESULT checks=[1-9][0-9]* failed=0 ' "$tmp/test.log";;
    tests/test_camera.gd) grep -Eq '^Camera QA: [1-9][0-9]* passed, 0 failed' "$tmp/test.log";;
    scene/qa_room.gd) grep -Eq '^(Private room QA: .*; 0 failures|Room QA: .*0 failure\(s\))' "$tmp/test.log";;
    ui/tests/hud_contract.gd) grep -Eq '^HUD: [1-9][0-9]* checks, 0 failures' "$tmp/test.log";;
  esac
done

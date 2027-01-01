#!/usr/bin/env bash
# Verify exact APK assets or the corresponding source with matching host Godot; no device runtime claim.
set -euo pipefail
umask 077
input="${1:?Pass locally built signed QA APK or --source}"; shift
project="$(cd "$(dirname "$0")/.." && pwd -P)"
godot="${GODOT_BIN:-godot}"
tmp="$(mktemp -d)"; trap 'rm -rf -- "$tmp"' EXIT
if [[ "$input" == --source ]]; then
  game="$project"
  label="Source"
else
  apk="$(realpath "$input")"
  unzip -qq "$apk" 'assets/*' -d "$tmp"
  game="$tmp/assets"
  label="Packed"
fi
export XDG_CONFIG_HOME="$tmp/config" XDG_CACHE_HOME="$tmp/cache" XDG_DATA_HOME="$tmp/data"
timeout 120 "$godot" --headless --path "$game" --quit-after 30 >"$tmp/start.log" 2>&1
cat "$tmp/start.log"
if grep -Eq 'SCRIPT ERROR|^ERROR:' "$tmp/start.log"; then exit 1; fi
if (($#==0)); then
  # Phase0 singleton runtime/integration contracts are historical; the world
  # runtime and Phase1 integration contracts replace those two only.
  for test in ui/tests/play_motion_contract.gd tests/test_character_studio_main_qa22.gd tests/test_character_live_matrix_qa22.gd tests/test_atelier.gd ui/tests/character_studio_contract.gd tests/test_character_collection_phase22.gd tests/test_character_save_phase22.gd tests/test_character_motion_qa22.gd tests/test_surface_studio_main_qa21.gd tests/test_fabric_patterns_phase21.gd tests/test_surface_stickers_phase21.gd ui/tests/stitch_studio_contract.gd tests/test_decor_storage_phase21.gd tests/test_custom_save_phase2.gd tests/test_custom_runtime_phase2.gd tests/test_wardrobe.gd tests/test_part_colors_phase2.gd tests/test_catalog_color_regions_phase2.gd tests/test_room_style_phase2.gd tests/test_camera_cozy_phase2.gd tests/test_phase1_integration.gd tests/test_world_runtime.gd tests/test_world_save.gd tests/test_room_templates.gd tests/test_room_style_phase1.gd tests/test_sandbox_placement.gd tests/test_catalog.gd tests/test_catalog_qa11.gd tests/test_catalog_saved_qa11.gd tests/test_character_phase0.gd tests/test_placement.gd tests/test_save_phase0.gd tests/test_graphics_phase0.gd tests/test_personal.gd scene/qa_room.gd ui/tests/hud_contract.gd ui/tests/phase0_menu_contract.gd ui/tests/phase1_panel_contract.gd ui/tests/phase2_panel_contract.gd tests/test_cottage.gd tests/test_cottage_catalog.gd tests/test_cottage_editor.gd tests/test_cottage_models.gd tests/test_cottage_previews.gd tests/test_cottage_rooms.gd tests/test_cottage_runtime.gd tests/test_cottage_travel.gd tests/test_whole_house.gd; do
    [[ -f "$project/$test" ]] || { echo "Required QA file missing: $test" >&2; exit 1; }
    set -- "$@" "$test"
  done
  if [[ -f "$project/tests/test_camera.gd" ]]; then set -- "$@" tests/test_camera.gd; fi
fi
if (($#==0)); then echo 'No packed integration tests found.' >&2; exit 1; fi
for test in "$@"; do
  echo "$label QA: $test"
  test_data="$tmp/testdata/${test//\//_}"
  if ! XDG_DATA_HOME="$test_data" timeout 600 "$godot" --headless --path "$game" --script "$project/$test" --quit-after 1600 >"$tmp/test.log" 2>&1; then cat "$tmp/test.log"; exit 1; fi
  cat "$tmp/test.log"
  if grep -Eq 'SCRIPT ERROR|^ERROR:' "$tmp/test.log"; then exit 1; fi
  case "$test" in
    tests/test_cottage_models.gd) grep -Eq '^COTTAGE_MODELS_RESULT checks=[1-9][0-9]* failed=0' "$tmp/test.log" || exit 1 ;;
    tests/test_cottage*.gd|tests/test_whole_house.gd) grep -Eq '^[A-Z ]+ PASS' "$tmp/test.log" || exit 1 ;;
    ui/tests/play_motion_contract.gd) grep -Eq '^QA22B_PLAY_MOTION_UI checks=[1-9][0-9]* failed=0( |$)' "$tmp/test.log";;
    tests/test_character_studio_main_qa22.gd) grep -Eq '^QA22_CHARACTER_STUDIO_MAIN checks=[1-9][0-9]* failed=0( |$)' "$tmp/test.log";;
    tests/test_character_live_matrix_qa22.gd) grep -Eq '^QA22_LIVE_MATRIX_RESULT checks=[1-9][0-9]* failed=0 design_count=10 pose_cases=360 samples=1080 min_idle=12 min_emote=24$' "$tmp/test.log";;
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
    tests/test_wardrobe.gd) grep -Eq '^WARDROBE_QA_RESULT checks=[1-9][0-9]* failed=0 base_meshes=119 base_triangles=142214 color_roles=117 choices=37 ' "$tmp/test.log"; grep -Eq '(^| )four_outfits=4( |$)' "$tmp/test.log"; grep -Eq '(^| )nine_outfits=9 expanded_choices=19 ensemble_switches=30 animated_fitting_frames=480( |$)' "$tmp/test.log";;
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

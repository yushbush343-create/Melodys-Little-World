# Phase 0: bringing My Melody to life

The isolated Sculta V4 character (119 visible meshes, 142,214 triangles) is unchanged. Original GLB materials, UVs, woven textures, geometry, articulations and eight motion clips are preserved. There is no LOD substitution or second character. Procedural motion owns all of its runtime pivot transforms; the packaged clips remain authored reference assets, not a competing animator. The figure rests seated, because that is the original sculpt's neutral pose.

- Distance-driven alternating foot stride, eased start/stop, soft body and ear follow-through, restrained hand/berry oscillation; no human gait or generic replacement figure.
- Seated idle features subtle breathing, head curiosity, slight ear movement and deterministic irregular embroidered-eye blink. At the end of a route a brief settle leads back to sitting.
- Petting interrupts the route without changing the controller position; Melody tilts, gently squeezes and closes her eyes before returning to her exact rest transforms as the effect ends. A busy pet reaction cannot be stacked.
- Reduced motion disables body bounce, squash, tilt and swing immediately without stopping navigation or the natural blink.
- Six wardrobe attachment markers are parented directly to original head, bow, bag, neck and cuff pivots: `get_wardrobe_anchor("hat"|"bow"|"bag"|"neck"|"wrist_left"|"wrist_right")`. These are attachment affordances; no clothing item is implied to be equipped by them.
- `set_dynamic_blocks(Array[Rect2]) -> bool` accepts copied raw room-local horizontal footprints, expands them by 0.55 m (normalized figure width clearance), marks grid centres conservatively and refuses edits trapping the actor. A successful change invalidates the old route; straight segments are checked against the expanded dynamic footprint. A rejected update is atomic. Duplicate unchanged footprints preserve the current route. Navigation still uses existing static furniture footprints; not a full physical collision solver.

Public room methods: `pet() -> bool`, signal `petted`, `set_reduced_motion(bool)`, `get_pose_state() -> String`, `get_wardrobe_anchor(String) -> Node3D`, `set_dynamic_blocks(Array[Rect2]) -> bool`. The room owns direct movement and authored character presentation; the caller owns HUD, tap targeting, accessory choice and placement state.

Acceptance: `godot --headless --path . --script res://tests/test_character_phase0.gd` after import, plus original `tests/test_personal.gd` and `scene/qa_room.gd`. Host tests do not replace a Tecno Spark 10 Pro frame-pacing or appearance test.

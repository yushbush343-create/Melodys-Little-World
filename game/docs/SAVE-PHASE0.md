# Phase 0 personal local save

## Contract

`core/local_save.gd` is a single-writer RefCounted. The game constructs it with no path argument; it uses `user://phase0.json` in app-private storage. Tests may inject a separate local path. No path is read from a saved payload. The JSON schema is version 1 and contains plain bounded values:

- `settings`: preset high/balanced/battery/custom, fps 30/60, scale .65/.8/1, volume 0..1, and actual booleans for shadows, lighting, effects, reduced_motion, audio, haptics, diagnostics.
- `playing`: guided mode, true/false.
- `layout`: [] (trial props inactive) or exactly three unique item entries for berry_cushion, honey_basket, ribbon_stool, each with id, finite x/z coordinates and quarter (0..3 integer). The save system bounds coordinates at ±16; the room independently checks its actual walkable/placement area, overlaps and character safety before applying. The save layer cannot guarantee valid geometry.

`save_state(data)` returns true only for a successfully staged, verified and renamed primary file. `load_state()` returns a validated, normalized dictionary (with integer FPS/quarter and float coordinates/volume/scale) or an empty dictionary when there is no usable supported snapshot. Callers keep their own defaults in the latter case. `last_status`: missing, loaded, recovered_backup, recovered_temp, invalid, unsupported_version, invalid_state, write_failed, saved. No file body is logged, and no native objects or resources are decoded from save data.

## Durability and bounds

Write a same-directory temp, flush, reread and compare bytes, validate the staged schema, rotate the previous *valid* primary to .bak, rename to primary. Corrupt primary is never promoted over a good backup. The loader first tries primary, then backup, then temp. A valid temp-only first save is recovered and promoted before replacing staging later. Errors are reported, and a future or unsupported schema cannot be overwritten by this build. The app must not show “saved” on failed write. Godot flush/rename protects against normal process interruptions, but cannot promise full power-loss durability (no exposed fsync). Concurrent processes editing this same path are unsupported.

Files are capped at 128 KiB before reading/decoding; preflight bounds container nesting; value validation bounds recursion, collection sizes, strings, count and finite JSON numbers. Input uses JSON.parse(), not object deserialization. Structurally invalid saves are not partially applied, and backup is independently validated.

## Measured QA

Godot 4.8 stable host test `tests/test_save_phase0.gd`: **41 passing, zero failed**. Covers typed two-state roundtrip with changed volume/content/layout; invalid/missing/all-corrupt save defaults; truncated and corrupt primary fallback; last-good backup retained after recovery; future schema preservation; primary/backup precedence over staged temp; interrupted first-write temp recovery; failed staging and failed backup rotation induced by directory fixtures; nonfinite/invalid options, numeric boolean, duplicate prop, fractional quarter, overlong strings, recursive object/native value rejection, excessive nesting, size cap and corrupt on-disk settings.

Run with a fresh `XDG_DATA_HOME`, `XDG_CACHE_HOME`, and `XDG_CONFIG_HOME` and `godot --headless --path . --script res://tests/test_save_phase0.gd`; require the success marker `SAVE_PHASE0_RESULT checks=41 failed=0` and zero exit status. This is host filesystem verification, not physical Android crash/relaunch verification. On Tecno verify settings and placed props remain after force-closing and relaunching the app; confirm recovery indicator if intentionally testing a damaged file. Do not modify the player's real save for automated test fixtures.

Independent full-game integration `tests/test_save_runtime_phase0.gd`: **38 passing, zero failed** with actual SceneTree touch dispatch into pet, native room/graphics/comfort buttons, modal drag blocking/release, guide mode, Arrange/Snap/Done, default overhead actual cushion selection, rotate, undo and snapped placement, dirty-state Android pause notification, resume, exact state restoration on destroying and reopening actual main scene, and corrupt-primary recovery on a subsequent new scene. Requires an **empty per-test isolated user data directory**; refuses to overwrite any existing save. Fresh source baseline `tests/test_personal.gd` also passed **52/52** (4,970 simulated frames, 119 visible original mesh instances). QA first reproduced the default overhead edit toolbar obscuring the cushion; the UI owner moved it to the bottom row, and the same real touch path then passed. Neither suite represents device touch hardware/performance or OS process death tests.

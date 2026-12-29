# Technical architecture and mobile QA
Status: private QA1 software milestone built and tested. Public source and documentation available; no device benchmarks yet.

## Engine and device validation
Godot 4.8 stable + GDScript for native ARM64 Android APK; test Compatibility (OpenGL ES) first on Tecno Spark 10 Pro (Android 13, Helio G88, Mali-G52 MC2, 8GB RAM). Mobile/Vulkan renderer can be compared during the device spike; Forward+ not the baseline. Use engine scene graph, glTF imports, navigation and animation; avoid building a custom engine or requiring a server. No Rust-only constraint has been imposed on this game. Official matching Godot/Android toolchain and signed ARM64 QA export verified; Compatibility chosen for baseline. Physical Android performance remains open.

## Components
- World: persistent data model independent of rendered nodes; room templates and editable floor/walls; stable IDs.
- Catalog: immutable resource definitions, variants, IDs, anchors, bounds, interaction capabilities and source/licenses.
- Placement: ray tests from camera, valid surface detection, snapping, transform preview; transactional command stack (create/move/group/delete/color) for undo/redo.
- Camera/input: explicit state machine for build/isometric/top-down/play-first/play-third; normalized touch event handling; pointer capture and gesture arbitration.
- Character: navigation, animation state machine and interactable actions. Optional automation ticks at bounded cadence. Store only meaningful state.
- Persistence: versioned JSON or compact binary via user://, atomic temp+rename, validation and backup; autosave on committed changes with debounce and explicit save before switching worlds. Save ID, template version, instance IDs, catalog IDs, transforms, colors, relationships, character/settings. Unknown assets load placeholders; no code execution from files. Multiple slots limited only by storage; safe delete confirmation.
- Renderer: meshes per prop, shared atlas materials, room visibility and shared/cached original furniture meshes; original Melody has no geometry reduction or LOD switching, baked vertex/AO-style shading or low-cost alternatives, limited shadows, instancing for repeated meshes/materials, disable hidden animations and sleeping physics.
- UI: responsive Godot Control scenes, virtualized catalog, settings, large text, touch gestures and optional reduced motion.
- Audio: original or appropriately licensed soft sound effects, independent volume/mute, no copyrighted tracks.

## Initial measurable budgets (targets, not measured facts)
Balanced preset: sustained 30 FPS (frame time ~33.3 ms), aim 60 on simpler scenes; 15-minute device session no crash, excessive heat or repeated long stutters. Low preset 30 FPS cap, 60–75% render scale, reduced shadows and effects; balanced 80–100%; high optional. Do not enforce the obsolete 120k triangle target by reducing the 142,214-triangle original personal character. Track actual CPU/GPU frame times, draw calls, RAM and thermal behavior; use toggleable rendering quality and optimize scene furniture and materials. RAM target <=600 MiB steady-state, APK target <=150 MiB initial. Use 512–1024 textures for most objects and selective higher resolution. Test 100 placed items and progressively stress larger layouts; unlimited catalog instances subject to device resources with warnings, no arbitrary currency limits. Avoid claiming performance from desktop screenshots.

## QA acceptance
- Unit: placement surface/rotation/snap, collision, invalid transform rejection, undo and redo identity, deterministic save/load, schema migration and recovery, orphaned relationships.
- Integration: place 35 unique items, move stacked groups, resize variants, switch camera, change material, interact with lamp/drawer, character navigates and idles, turn autonomy off, offline restart.
- Device: signed ARM64 APK on actual Tecno, airplane mode, touch controls, 15-minute thermal/FPS run, 100-item room, rotate all cameras, repeated world saves, kill/relaunch, low-storage error, orientation/background/resume.
- Visual: front/back/close/top screenshots, object overlap, UI clarity and 4 styles as delivered; no fake render claims.
- Git: read memo first; each change scoped to a phase, tests before commit, record exact results and blockers, do not mark incomplete tests done.

## Official technical references
- [Godot system requirements](https://docs.godotengine.org/en/stable/about/system_requirements.html)
- [Renderer overview](https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html)
- [3D optimization](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html)
- [Persistent data paths](https://docs.godotengine.org/en/stable/tutorials/io/data_paths.html)

## Phase 1 verified software
- Original catalog 40 actual models; shared meshes and 4 palette variations, two room/prop styles. Full-detail local character is retained independent of graphics/style settings.
- Two bedroom templates; transactional transforms, overlap validation, preserved support graphs and navigation-aware arrangement; 100 actual item host stress fixture, technical layout limit 256. Multiple versioned local worlds, safe recovery and v1 migration when previous data is accessible; no automatic cross-package migration claimed.
- Public source is intentionally asset-excluded. See [authorized setup](../game/docs/LOCAL-ASSETS.md). Tests involving the personal character require the local authorized resources. No public APK or private asset download.

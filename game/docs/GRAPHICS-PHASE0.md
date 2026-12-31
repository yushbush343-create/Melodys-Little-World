# Phase 0 graphics and local measurements

All presets keep the same imported My Melody GLB (SHA-256 e10aedf575db12a1ff6b420532fd8ce97846dc2e524f9cd50cc40057983dbb0a), surface topology and assigned materials. No decimation, hidden features, texture replacement, or mesh removal happens during preset changes. Runtime viewport mesh LOD is explicitly disabled. Room objects likewise are not swapped.

| Preset | FPS cap | 3D linear resolution | Directional shadow | Key light | Optional window dust |
|---|---:|---:|---|---|---|
| High (default) | 60 | 100% | on | on | on |
| Balanced | 60 | 80% | on | on | off |
| Battery | 30 | 65% | off | on | off |
| Custom | 30/60 | 65/80/100% | adjustable | adjustable | adjustable |

The root viewport uses bilinear 3D resolution scaling, leaving the 2D HUD at its original resolution. The expected rendered pixel counts relative to native are 100%, 64%, and 42.25%. This is not a geometry-quality reduction. MSAA 4X is on only in the preset that renders at 100% scale, and disabled in the others because of [a reported Mali memory leak when combining 3D MSAA with reduced scaling](https://github.com/godotengine/godot/issues/124258). Keep it disabled until real target-device evidence justifies changing it. The key light can be turned off independently; ambient fill is increased to preserve readability. A few tiny unlit warm dust flecks near the window are the only added effect; they do not touch the character. Reduced motion freezes the optional dust. Lighting/shadow settings remain separate.

`core/graphics.gd` extends Node. Instantiate, add to tree, `setup(room)` after the room is ready; apply an effective dictionary using `apply(options)` (returns normalized full dictionary). The static `default_options()` and `preset_options(name)` return copies. Individual valid fields override a preset's defaults; invalid values fall back. Audio, volume (0..1, default .7), haptics (off by default) and reduced motion are preserved for their respective runtime owners; graphics handles its own dust motion only.

Diagnostics are opt-in and local. The rolling sample window records up to 180 actual process-callback intervals via a monotonic clock; sample count, average and nearest-rank p95 are whole-loop intervals, not GPU-only or CPU-only execution times, and include frame cap/vsync. Samples reset when the graphics settings change or the application loses focus/pauses. Engine FPS is observed, not the selected cap. Visible viewport draw calls and rendered primitives exclude shadow passes; they are not the authored character triangle count. The engine's tracked static memory monitor is exposed if supported, not OS-wide Android RAM. Unsupported render or memory counters are labelled unavailable rather than reporting zero as a measurement; GPU duration, allocated VRAM and device memory are not claimed. Headless QA cannot prove visual scaling or device frame rate. A physical Tecno Spark 10 Pro run is required for sustained FPS and thermal behavior.

Independent test: `godot --headless --path . --script res://tests/test_graphics_phase0.gd`. 50 assertions passed on Godot 4.8. Test includes preset round trips, same character resource identity/surface vertex and index counts/assigned materials/visibility, source GLB hash, LOD disable, 3D scale assignment, FPS cap, actual light/shadow and dust toggles, custom preference pass-through and reduced-motion dust, measured frame diagnostics and invalid field fallback.

References: [Godot resolution scaling](https://docs.godotengine.org/en/4.8/tutorials/3d/resolution_scaling.html), [Viewport API including LOD threshold](https://docs.godotengine.org/en/stable/classes/class_viewport.html), [Performance monitors](https://docs.godotengine.org/en/stable/classes/class_performance.html).

## Desktop WebGL compatibility evidence

The actual integrated Phase 0 game was exported to loopback Web debug, using verified official Godot 4.8 template and Chromium 158 software WebGL2. Screenshots captured at 1280×720. In Graphics settings, 100%→65% resolution-only control (same FPS cap, shadows/light/effects) changed 75.714% of selected static 3D wall-peak pixels; mean channel-edge strength dropped 2.018→1.738. Corresponding fixed 2D “Settings” title and “Details” button regions had zero changed pixels. Whole-room 65% screenshot clearly shows softened 3D while HUD remains sharp. This confirms genuine compatibility-renderer downscaling without replacing geometry or reducing 2D UI resolution. Battery selection showed 30 FPS cap, 65% resolution and “same model detail.” This is visual evidence, not mobile performance benchmarking.

Source tests validate raw GLB SHA; exported-resource tests validate the imported PackedScene and assert the exact same 119 visible mesh-instance count and 142,214 triangles, plus unchanged resources and material overrides across presets.

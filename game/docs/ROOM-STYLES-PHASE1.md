# Phase 1 — Room art styles

Both styles are real rendered room treatments. Plush is the original Strawberry Notions scene with its hand-painted pink/cream vertex-colored furniture, original picnic fabric and background. Clay miniature changes the static room's appearance to warmer fired rose, terracotta, sage, ivory and clay-like matte grain; it preserves the room geometry, original painted lightness hierarchy and original texture assignments. Character styling remains exactly as supplied by the owner, including the original My Melody model and materials, rather than replacing or recoloring her.

## Implementation

`core/room_style.gd` extends Node. Add to the scene, call `setup(room)` after room construction, then `apply("plush")` or `apply("clay")` (bool return); `get_style()` returns current style. Invalid names are rejected without changing style. The static scene resource paths (strawberry_notions.scn, picnic_plate.scn) form an explicit allowlist, so no traversal of My Melody's subtree, catalog objects, graphics effects or unrelated characters. Catalog styling is handled by its own controller.

The 9 authored bedroom meshes have a shared untextured StandardMaterial3D with per-vertex colors. Picnic has 3 meshes and 3 vertex-color materials, one with its original fabric albedo texture. Clay uses actual `room_clay.gdshader` ShaderMaterial overrides, retaining the original vertex palette/texture assignment as shader inputs. Palette transforms displayed colors; deterministic local-space grain subtly changes the feel without texture allocation, changing geometry, or adding material resources per object. Shader materials are cached per original resource, and original materials and original per-instance override slots are retained. Switching back restores exact reference identity and original background color. No GLB editing, decimation, vertex color rewriting or original resource mutation. Clay changes backdrop only; graphics shadows/lighting/effects/resolution/fps and catalog styling remain independently controlled. No new character assets.

## Tests

`godot --headless --path . --script res://tests/test_room_style_phase1.gd`

36 assertions passed on Godot 4.8: exact imported My Melody subtree (119 mesh nodes, 142,214 triangles and identical mesh/material override references across style changes); exact 12 static meshes and same source mesh/material surface resource identity; real shader material on every eligible static mesh; retained picnic fabric texture; background change/restoration; invalid style rejection; cache reuse; preserved style and hero under High/Balanced/Battery transitions. The actual WebGL compatibility proof is a separate test in a local private harness.

At fixed camera and reduced motion, actual Godot 4.8/WebGL2 isolated room style probe at 800×450 changed 99.539% of frame pixels and 98.939% of selected room pixels in clay. Switching to plush yielded exactly the original PNG bytes (SHA-256 57df44f98dd18a3827a9ea8b6a9f9056859939f9200c6f44f2087ce9d11cb694). The browser reported no shader errors, page errors, or failed requests. The probe was a private QA hotkey scene using the actual game room/camera/style/graphics scripts, not the integrated UI; final game UI verification is separate. Performance evidence still requires Tecno hardware. Blank/furnished template roundtrips use the same static shell and restore source material references.

Sources: [Godot ShaderMaterial](https://docs.godotengine.org/en/stable/classes/class_shadermaterial.html), [Godot spatial shaders](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/spatial_shader.html). The authored shader and palette transforms are original code.

Material chooser previews `assets/catalog/style-plush.png` and `style-clay.png` are identical 550×279 direct crops (x=375..925, y=111..390) from actual 1280×720 integrated room captures. They contain only the authored interior furniture/materials and exclude the personal character and HUD. No external art was sourced for these previews.

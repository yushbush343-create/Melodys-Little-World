# My Melody design collection · QA2.2

Ten distinct selectable personal-use designs of the **same My Melody**. The original 119 mesh nodes and 142,214 triangles are always retained. No additional characters, replacement low-poly actor or hidden detail pass. One design is active per saved world; the original import and full-detail default are unchanged.

| Look | Shape direction | Curated wardrobe |
| --- | --- | --- |
| Original plush | Unchanged original | Original |
| Pocket petals | Short petal ear, small ribbon, generous eye buttons | Tulip tea frock, heart pouch, candy daisy cuff |
| Sugar cloud | Outward ear curl, soft rounded cheeks | Ribbon ballet tutu, butterfly brooch, pearl bracelet |
| Garden ribbon | Long swept tall ear and lifted floppy side | Rain garden coat, flower crown, blossom satchel |
| Sleepy sugar | Short inward curl, lowered floppy ear and little eyes | Cloud sleep set, sleep cap, moon patch |
| Bluebell drop | Narrow face and inward tilt | Sailor day dress, macaron purse, star brooch |
| Teacup bunny | Petite raised ear shape and round buttons | Almond bakery pinafore, biscuit brooch, candy daisy cuff |
| Strawberry kiss | Bouncy inward curl and generous bow | Berry market apron, berry patch, love-letter pouch |
| Moonbeam | Lengthened inward-swept ear and small bow | Moonbeam bed jacket, moon patch, pearl bracelet |
| Blossom bow | Wide petals, lifted floppy ear and bow | Bluebell picnic dress, lace brooch, flower bracelet |

Each non-original look also has six coordinated color roles, editable in the existing wardrobe. The selected look's wardrobe is offered through explicit selection; thereafter user-selected independent garment, dye and geometry controls are unrestricted within existing bounded choices. Changing a shape control never resets dyes or the clothes. Selecting the original model restores the original shaped mesh resources, geometry and authored rest; color/wardrobe data have their own independent state.

## Seven shape controls

- Ear length (.68–1.14): height and proportion of both ear silhouettes.
- Ear tilt (-18°–14°): outward or inward tall ear direction.
- Floppy ear (-28°–34°): independent raised/lowered right-ear pose.
- Face roundness (.92–1.04): horizontal cheek width and complementary height around the original face pivot.
- Ribbon size (.74–1.14).
- Button eye size (.86–1.18).
- Ear curl (-.28–.30 native-model-local length units): bends the actual tall-ear and rear seam vertices together. These are neither a painted image nor an unrelated accessory.

A smooth cubic deformation field and analytical inverse-transpose normal transformation keep seams and original UVs/indices intact. The original orchard pin follows the same field at its anchor, including the local tangent angle, rather than staying behind on the uncurved ear. A bounded curved-ear-only fitted backing offset exposes its stitched badge; the original design uses its exact authored position. Derived arrays exist only for two active ear meshes; their material roles are unchanged, and surface overrides survive mesh replacement. Returning to the original geometry reuses the exact original mesh resources and baseline root transform. No private GLB, texture or rendered model artifact is added to the public source repository.

All profiles and legal slider combinations are framed using original rest-pose mesh bounds, centering and grounding the full actor within the existing 1.10 m maximum plan-axis width/depth and 1.27 m height rest envelope. Only uniform root framing changes; the garment anchors remain the same animated Body/Head/Cuff/Bow descendants. The live animator receives an immutable baseline rest for every control point, so an edit made during a wave or blink cannot permanently become the default pose. The runtime does not create ten concurrent models.

## Developer / save schema

`scene/character_collection.gd` provides `get_presets()`, `get_shape_controls(model)`, `get_palette(id)`, `get_outfit(id)`, `is_valid_state(raw)`, `canonical_state(raw)`, `resolved_shapes(raw)`, `default_state()`. Each design record contains name, description, stable ID, swatch, numeric shape defaults, explicit Wardrobe colors and ensemble choices. The state itself contains only optional `model` and `shapes`; no generated mesh is serialized. Values are checked for numeric type, finiteness, known fields and bounded range before step normalization. Sparse fields identical to preset defaults are omitted. No state means the original profile.

Runtime `setup(model)` binds the real source meshes before animation and wardrobe attachments. `apply(state)` stages validated shape/mesh changes; `get_rest(pivot)` returns the immutable design rest for the animator. A rejected malformed edit cannot mutate the active design.

## Regression

`godot --headless --path . --script res://tests/test_character_collection_phase22.gd` checks all ten real profiles, all 119 original mesh nodes/142,214 triangles, unique silhouette fingerprints, derived ear/seam UV and index equality, normalized deformation normals, model frames at bounded slider extremes, palette/garment validity, immutable motion anchors, existing dye retention, exact reset, and JSON validation/idempotence. These are software acceptance checks, not physical Android FPS, heat or GPU-driver measurements.

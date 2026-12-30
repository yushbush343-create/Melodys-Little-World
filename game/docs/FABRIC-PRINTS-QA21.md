# Furniture fabric studio · QA2.1

Each placed item has its own print map. Paint a 16×16 tile in eight editable opaque colors; the eraser reveals the original surface. Set the repetition to 1, 2, 4 or 8. Four parts on one item can carry completely different drawings, palettes and repeats. Clearing a print does not clear its underlying tint. Changing a furniture palette or switching between plush, clay, anime and toy does not remove the print.

## What is actually rendered

The catalog exposes 260 printable parts from all 40 original models. A shade is printable; its emissive bulb is intentionally not. Geometry receives the tile by its author-assigned vertex region, not by the material color, a screenshot, the item's bounding rectangle or an approximate accessory node. An independently moving drawer takes its print with it.

One small nearest-filtered RGBA atlas (64×16) holds up to four tiles for an instance. Each printed draw section gets an R8 vertex-to-tile lookup. Geometry that isn't selected and transparent tile cells discard the ink pass; existing vertices, indices, normals, vertex tints and the base style's StandardMaterial3D remain unchanged. The ink uses the style's roughness, specularity and clearcoat or its toon model as appropriate. Mesh-local dominant-axis projection places the square tile against each real region's own extents; a narrow drawer panel repeats squares along its length rather than stretching the design. There can be a direction change where a curved surface changes its dominant axis. This is an object-local print, not a hand-authored UV unwrap.

An item without ink has no overlay draw, no lookup and no atlas. A printed body or drawer costs one extra pass regardless of how many of its parts are printed. User drawings never enter a global cache. Only the instance's current per-section projection bounds can be retained during edits.

## API and save contract

- `Catalog.get_pattern_parts(sku, variant=0)` returns printable color-part IDs, labels and default tints.
- `FabricPatterns.default_design()` returns an independent blank design.
- `FabricPatterns.is_valid(sku, map)` requires known part IDs, at most four entries and exactly the three design fields described below.
- `FabricPatterns.canonical(sku, map)` makes a detached, key-sorted copy, uppercases hex and drops erased (all-dot) designs. Always validate first if invalid data must be distinguished from a reset.
- Each design is `{cells, colors, repeat}`: exactly 256 row-major ASCII characters (`.` or `0`–`7`); exactly eight RGB hex strings (`#RRGGBB` canonical); integer repeat in `[1,2,4,8]`. Exactly integral JSON floats are accepted and normalized to an integer.
- `Catalog.create(sku,variant,style,state,part_colors,patterns)` builds the initial live appearance. `Catalog.apply_patterns(node,sku,map)` validates and replaces its whole print map. `{}` clears ink without changing tint, variant, location or interaction.

## Repeatable checks

`godot --headless --path . --script res://tests/test_fabric_patterns_phase21.gd` exercises bounds and rejected inputs, canonical save data, exact atlas pixels, all 260 catalog regions' real vertex masks, per-instance ownership, color mixing with prints, four styles and variants, opening a printed drawer and toggling an independently tinted lamp. Headless resource checks are not a physical-device FPS or driver test.

# QA2 custom appearance persistence

## Data and migration

WorldSave schema **3** preserves all prior fields, plus optional per-item `part_colors` dictionary and optional world-level `wardrobe` dictionary. Empty extensions are omitted; exact prior row/default-state equality does not depend on placeholder fields. A prior version-2 world/active pointer can be loaded without rewriting it. Version 2's original shape (plush/clay, unmodified items, no wardrobe extension) is migrated to the new canonical form in memory; the next successful save writes v3, and explicit world selection writes a v3 marker. Unknown/future versions are still protected against overwrite. A previous v2 client will reject a v3 save rather than read a color/wardrobe state incompletely. Existing version-1 Phase0 migration remains supported. Distinct Android application packages do not share private files automatically.

Every item color entry must be a region ID declared by the specific catalog SKU. Catalog's shared validator canonicalizes valid six-digit `#RRGGBB` hexadecimal to uppercase, rejects invalid keys/values, and bounds the number of supported entries by the SKU's declared parts. The placement engine still checks actual support chains, collision, room dimensions, scale and transform validity before publishing. Save validation and live placement both use the same catalog source, avoiding mismatched names. Wardrobe maps choices and colors through the same static `Wardrobe.validate_state` as the renderer; invalid appearance records are rejected as a unit. New visual styles plush/clay/anime/toy use the same world schema. Camera mode is not persisted.

## Editing and rollback

Per-item part colors belong to one selected ungrouped item, not to its SKU/template or unrelated instances. Explicit multi-selection and effective group selection reject per-part edits/reset. Selecting a supporting item alone does not recolor its supported children. `get_selected_info` exposes selected variant-specific default `color_parts`, actual `part_colors` and `color_editable`. Empty color input resets that exact named region; item-wide reset removes all region overrides from that single item in one undoable action, while retaining its style/palette/position/support/interactive state. Undo, redo, duplicate, selection and grouping retain independent per-item dictionaries. Staged mesh regeneration must succeed before layout/history/visible state commits. Wardrobe and furniture choices are separate; resetting Melody's look does not reset room colors.

Existing per-world temp/backup recovery, atomic save, unknown schema protection and bounded file parsing remain unchanged. World switch validates full data and actual rendering/layout first, with rollback on failure; dirty outgoing changes are saved to their correct slot. Actual model resources are never serialized.

## Measured source QA (Godot 4.8)

- `tests/test_part_colors_phase2.gd`: **69/69**. Two identical catalog SKUs have identical initial actual vertex colors then independent custom colors; malformed inputs rejected; true rendered instance colors verified after change/undo/redo; duplicate recolor isolation; all four styles and variants; group/multiselect guards; two-region item-wide reset and atomic undo/redo; failed restore leaves original layout; actual drawer stays open and stacked lamp stays lit after mesh regeneration.
- `tests/test_custom_save_phase2.gd`: **41/41**. Actual v2 envelope/active pointer fixtures read without byte mutation, v3 persisted on next save/selection, case canonicalization, wardrobe choice and appliqué validation, independent per-slot colors, cross-slot deny, invalid/malicious maps rejected without altering prior bytes, style + independent per-world appearances, truncated primary recovery with exact old custom state, clear normalized to omitted empty fields.
- `tests/test_custom_runtime_phase2.gd`: **32/32**. Actual full main scene boot, same-SKU vertex-color independence, selected-item color and item-wide reset/undo via actual HUD signals, wardrobe choices/colors drive real added accessory meshes (including hood appliqué) and independent hat/bag/sticker vertex palette changes plus original material changes while original 119 mesh resources remain unchanged, toy style persists colors, invalid wardrobe selection and malformed saved world fail atomically, original look remains clean in another world, selected world restore and actual scene recreation retain custom look, reset wardrobe leaves item colors intact.
- Existing regression reruns: **WorldSave 72/72**, **world runtime 27/27**, **sandbox placement 77/77** including 100 actual placed model instances, **QA1.1 saved furniture compatibility 33/33**. One old v2 fixture explicitly stamps version 2 (previously relied on writer's current schema number). No prior assertions removed.

Run each test in its own empty XDG_CONFIG_HOME/XDG_CACHE_HOME/XDG_DATA_HOME, matching Godot headless. Require explicit markers `QA2_COLORS_RESULT checks=69 failed=0`, `QA2_CUSTOM_SAVE_RESULT checks=41 failed=0`, `QA2_RUNTIME_RESULT checks=32 failed=0`, zero exit, no script/engine errors. These are host state and actual-scene geometry/material checks; not physical phone install, screen touch quality or render-performance validation. All test data is isolated, never the user's save.

### QA2.1: four full garments

The **Full outfit** selector is independent of Collars & capes, headwear, bow, bag, both wrists, and hood appliqués. Choose **Original plush** to take only the dress off. Each garment has a fitted front, two open-sided thigh panels, a back with a shaped opening above the cotton tail, and distinct primary/binding dyes. You can use the shared outfit defaults, override those just for the full outfit, or reset to that garment’s own palette. Original clothing and held items are not deleted.

| Garment | Construction |
| --- | --- |
| Berry market apron | Square bib, crossed apron ties, berry-shaped hip pockets with leaf appliqués, seed dots, blanket stitching. |
| Bluebell picnic dress | Overlapping warp/weft check, raised waistband, bound shoulder straps, heart pockets, petal hem. |
| Moonbeam bed jacket | Cropped quilted body, overlapping shawl lapels, three buttons, star appliqués and a stitched crescent at the back. |
| Tulip tea frock | Eight raised tulip petals, curved piping, petal-vein seams and a little flower at each yoke panel. |

The full garments are original deterministic triangle meshes. They attach to the existing animated **Body** pivot, not to the head. No source character mesh, material, skeleton or polygon count is replaced; the dress has its own vertex-colour mesh. The original strawberry and front paw embroidery intentionally remain in front. Turning My Melody around reveals the garment backs and pocket detail. Dress fabrics are authored designs; the free-paint furniture editor does not overwrite wardrobe fabrics.

The sparse wardrobe payload still uses `choices` and `colors`. New stable slot: `dress`; new per-slot controls: `dress_primary`, `dress_trim`. The only new choice IDs are `berry_market_apron`, `picnic_check_dress`, `moonbeam_bed_jacket` and `tulip_tea_frock`. Individual selection, palette changes, JSON round trips, garment coverage, motion and full reset are covered by `tests/test_wardrobe.gd`. All 14 prior choices and 33 prior color controls remain available.

### QA2.2: The little wardrobe expansion

QA2.2 keeps the 18 earlier selectable pieces and adds 19 more (37 equipped
choices across the same 8 slots). The 35 existing dye keys and sparse
`choices` / `colors` structure are unchanged. There are nine distinct full
garments; each one is built to fit the seated plush rather than replacing it.
New accessories have their own suggested dye pairs, which remain overridable
with shared outfit defaults and per-slot primary and trim. The previous 18
choices' default palettes are not changed.

| New category pieces | Original visual treatment |
| --- | --- |
| Cloud sleep cap / lace sunbonnet | Curved between-ear cap, cloud tufts and crescent; lightweight flared lace brim and tied ribbon. |
| Almond biscuit / butterfly bow brooch | Raised sandwich-biscuit scallops and almond glaze; padded overlapping wings with stitched veins. |
| Shell macaron / love-letter pouch | Raised shell ribs and a soft macaroon seam; sewn envelope with crossed flap piping and heart seal. |
| Sailor lace collar / cloud shawl | Short shoulder-fitting layer, double braid or scalloped edging. |
| Candy daisy / ribbon bell cuffs | Independent left and right wrist selections; padded textile bands with a flower or tiny bell charm. |
| Moon felt / berry ribbon hood appliqués | Quilted crescent or hand-sewn fruit badge, lying against existing hood contour. |

| New full garment | Unique cut and sewn details |
| --- | --- |
| Almond bakery pinafore | Cream bib over striped canvas, split lap panels, crossed apron straps, padded cookie pockets with contrast edging. |
| Ribbon ballet tutu | Two added curved overskirt tiers, pleated hem, fitted waistband and sewn heart accents. |
| Rain garden coat | Double-breasted lapels and button rows, short sewn lap panels, contrast hem and leaf/drop-shaped pockets. |
| Sailor day dress | Pleated blue dress, contrast stripes, square rear sailor yoke and tiny star accents. |
| Cloud sleep set | Short plush pajama shirt, piping, ribbed cuffs at the lap, rounded cloud pockets and stitched crescent details. |

**Fitting source and design rationale.** Sanrio's
[official character profile](https://www.sanrio.com/blogs/sanrio/sanrio-friend-of-the-month-my-melody)
describes her home baking and cherished handmade hood. The
[Metropolitan Museum's sewn dress record](https://www.metmuseum.org/art/collection/search/157871)
provides historical inspiration for gathered bodices, bound ruffles and fine
piping. These are broad design references only: no images, garment scans,
patterns, branded secondary characters or third-party mesh data were imported.
The expansion is original procedural authored geometry, with the existing
authorized private character retained as the only actor.

**Geometry QA.** Each new wearable is one bounded vertex-colored mesh. Five
new full garments add 7,134–8,352 triangles each; new accessories add
860–2,680 each. The most detailed garment from QA2.1 remains 10,378 triangles
and its older accessories remain at or below 2,928. The simultaneous maximum of all eight equipped slot meshes is exactly 26,570 triangles, matching QA2.1; new choices did not raise this ceiling. On this host, all 18
previous choice mesh arrays (position, normal, color, index) produced
byte-identical SHA-256 fingerprints when comparing original QA2.1 and QA2.2
at their default colors. The full original model remains exactly 119 meshes
and 142,214 triangles; no base asset file is edited.

The final 890-assertion wardrobe regression exercises all 37 choices, all 35 color roles and
independent dye changes, exact resource restoration, original geometry
budget, attachment parenting, finite normals, winding/index validity, and
individual garment ID JSON round trips. It also exercises all ten character
designs with curated ensembles through 30 successive selections and 480 real
animation sample frames, verifies one wearable per selected slot, a bounded
32-template cache, and no remaining equipped nodes after full reset. The
actual 3D garments were privately checked from front/side/back in five
assembled outfit combinations; fitting tests protect the seated paws and
the shape of the original strawberry while retaining the tail opening.
These desktop software checks are not a phone performance or zero-clipping
guarantee, especially at the most extreme player-edited shape/pose settings.

For a private geometry diagnostic, after importing the authorized local
model use `godot --headless --path . --script scripts/export_wardrobe_fit.gd -- /path/to/private/output expansion`.
This exports five assembled runtime geometry looks. It must not be executed
into the public repository or published as a character asset. All private
render and mesh artifacts are excluded from source publication.

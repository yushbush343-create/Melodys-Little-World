# QA2.1 — complete personalization software scope

The owner asked to finish Phase 2 using six GPT-6.2 Astra agents at ultra effort. This revision builds from the exact verified private QA2 source and keeps the original 119 meshes / 142,214 triangles, all graphics presets, four views, four styles, and the 40 existing catalog models. Personal assets/binaries remain private; code and documentation are public.

## Fabric studio
A native freehand 16×16 repeating tile canvas with eight independently editable RGB ink colors, transparent erasing, tap/drag painting, repeat 1/2/4/8, apply, cancel, and reset. Actual per-part overlay shader prints only the selected authored region while preserving all default mesh buffers and the underlying individual part tint where pixels are transparent. All 260 eligible color-regions can be painted (the three lamp-bulb regions remain dedicated light sources). Up to four simultaneous pattern regions per belonging is a bounded technical limit, not an unlock or cost. Repeat fits the region's shorter visible local face axis. Pattern data is stored as bounded canonical JSON, no external image downloads. See FABRIC-PRINTS-QA21.md.

## Furniture stickers
Six original authored paper/fabric transfer motifs (heart, star, berry, daisy, bow, moon) can be placed by arming a sticker, then tapping the selected item's **actual visible mesh surface**. Geometry is clipped to the edge-connected local face, including curves and the opening dresser drawer; no floating billboard or global image. Supports color, scale, rotation, deletion and undoable clear. A ray miss or a different foreground item does not move or decorate the selected object. Maximum six stickers per item for bounded memory and draw calls. The real surface record remains item/section-local when rotating, scaling, duplicating or switching styles. See FURNITURE-STICKERS-QA21.md.

## Wardrobe
Adds a separate full-outfit slot and four original fitted garment choices: a berry market apron, check-woven picnic dress, cozy moonbeam bed jacket, and tulip tea frock. Each adds separate garment geometry with independent primary/trim dyes, rather than cutting or substituting the personal original model. Existing seven wardrobe slots remain. Authored outfit fabrics are selectable/recolorable; the freehand tile studio applies to **editable catalog furniture**, not arbitrary source character textures.

## Storage and controls
World format version 4 writes bounded pattern/sticker data, supports original v2 and v3 worlds and old accessible Phase 0 data. Invalid/future/malformed data is rejected with prior valid room and undo history retained. New builds install separately when prior key is absent; there is no automatic cross-package migration. User-drawn pixels and actual mapped sticker records remain local. Existing placement, lamp/drawer, custom color, wardrobe, style, Cozy and camera controls retained. No Internet permission, no paywalls, no additional characters.

Physical QA2.1 phone acceptance, sustained FPS/thermal/memory and device IME remain separate from software validation. Phase 3 is room/house template expansion.

## Final native and rendered verification

Official Godot 4.8 stable ARM64 native private package, dev.melodyslittleworld.personal.qa21 v0.3.1-qa21 (7), API 24/36. **19,092 source assertions and 19,091 exact extracted APK assertions**, 31 suites on each, plus 7,970 movement simulation frames each; zero failures. Single source-only raw GLB SHA is separately verified against exact freshly imported packed hero scene/textures. Original catalog atlas and all four style crops retained exact bytes. V2/V3 signature, 16 KiB alignment, ABI, launcher, GLES3, VIBRATE-only permission, no Internet, unchanged production and QA input snapshots verified. Signed private APK 34,894,768 bytes, SHA-256 86f094751505d1597b25617a5c732e37fbee6bca5d3a6d6fbc04204547ab3913.

New source/packed tests: 418 fabric checks; 102 sticker checks on all 40 models; 3,810 studio UI checks; 99 v4 world/rollback/geometry checks; 34 actual Main/HUD tests. Wardrobe 401 checks including 18 choices, eight slots, 35 dye controls, four full outfits; largest separate garment 10,378 triangles, previous accessory geometry and original 119 meshes / 142,214 triangles intact. Full UI 10,684 checks across five landscape dimensions.

Actual frozen Godot WebGL2 single-item render: 2,588–2,589 printed pixels in each of four styles, zero beyond the independent cushion silhouette; erase restored every pixel. All six real ray-placed sticker motifs changed their clipped part only; removing the sticker recovered the printed seat pixel-for-pixel. A separate actual frozen Main/HUD touch-routed WebGL framebuffer run (11 frames, 768×432) drew and applied a repeating heart tile, tapped a real daisy sticker onto the item, changed styles with both designs retained, and rendered all four actual final fitted outfits. Painted frame pixel changes 8,345; sticker changes 1,280; actual outfit pixel changes 1,399/2,156/901/2,018 vs the identical original pose. No script or shader errors observed. Private Blender fitting book shows front, side and rear actual exported garment geometry, not generated concept art. Physical Android installation, GPU behavior, sustained FPS and accessibility/IME remain unmeasured.

Phase 2 software scope is complete. Phase 3 expansion is next.

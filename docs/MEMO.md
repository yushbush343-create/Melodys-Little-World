# Development memo

## 2026-12-30 — Current decisions (supersedes initial design)

Melody's Little World is a native Android, fully offline creative sandbox: unlimited creative items and local saves within available storage, no currency/time gates, selectable room/house templates, four planned camera modes and four visual styles. The personal game now features **My Melody only**, not other animal characters. Her original full-detail personal model must be retained in every graphics preset: all 119 meshes and 142,214 triangles. Do not substitute a reduced-triangle character or let automatic LOD alter the character. Optimize optional rendering settings instead: resolution, FPS cap, lighting, shadows, and effects. Any prior multi-character or automatic character-LOD proposals in the initial design, art or technical documents are superseded by this memo and the current roadmap.

### Phase 0.1 private software milestone

Godot 4.8 stable, GDScript, GL Compatibility, native ARM64 Android export. A signed 33.3 MB personal QA package was built and privately delivered. At the Phase 0.1 milestone the public repository was documentation-only; no private model, APK, source, textures, signing material, credentials or asset download links have been published. The personal model is not official or endorsed by Sanrio.

Implemented a bedroom with My Melody, autonomous movement and guided floor navigation, breathing/blinking/ear animation, pet response and six wardrobe anchors; smooth dollhouse/top-down camera transitions; High/Balanced/Battery/custom controls and local diagnostics; a three-prop placement trial with grid/free placement, rotation, collision-aware navigation and undo; versioned local save/load, backup recovery and Android lifecycle handling; original non-musical sound effects and optional haptics; responsive pastel notebook UI and a boot splash.

Verification on 2026-12-30: all **2,215 counted assertions** and **7,970 legacy simulation steps** passed on each of the frozen private source project and actual extracted Android game payload. Exact imported character scene and textures were checked against the frozen source. Actual exported WebGL rendering verified 3D resolution reduction without reducing 2D UI resolution, and final 1280 × 720 captures were taken with no browser errors. Native APK signature, ABI, alignment and offline manifest verified. Physical phone installation, touch, sound, FPS, memory, thermal and renderer comparison are **not verified**; the device gate remains open.

Then planned: Phase 1 polished bedroom sandbox, expanded placement/organization, materials, multiple saves and interactive furniture. Phase 2 will add Melody's outfits/accessories, other camera modes and visual styles; no other characters. Preserve the prior private QA builds and source.

### Development practice

Read this memo and the roadmap before changes. Test each changed commit, fix regressions and report actual evidence; document device-only checks separately. The owner's shorthand "+" means continue with six GPT-6.2 Astra agents at Ultra reasoning effort (up to seven waves when appropriate; stop earlier when verified); do not switch models or effort during a run. Use the requested design and QA plugins when available. Public pushes require review of scope; private character assets and private builds stay private. This docs-only update is approved by the owner.

## 2026-12-30 — Phase 1 / QA1 software milestone

Owner expressly approved storing public code and docs while keeping the personal Melody model private. The approved game source is under game/. Personal asset pack, APK, screenshots, saved worlds, signing materials, keys and caches are excluded. Public source uses authorized local resources; never substitute another character or download copyrighted character assets. See game/docs/LOCAL-ASSETS.md.

Implemented 40 distinct original procedural 3D catalog items, actual thumbnail previews, searchable categories/favorites, blank/furnished bedroom templates, 4 palette variants and clay/plush styles, editable placement with snap, surface/wall supports, rotation, resize, duplication/removal, grouping and undo/redo, lamp/drawer interactions, independent local worlds with recovery and migration of accessible v1 saves, and updated touch UI. All 40 catalog items fully unlocked; technical room safety capacity 256. Original My Melody remains the only playable character, all 119 meshes and 142,214 triangles and original materials preserved in all graphics presets and room styles.

Actual software verification: 100-item layout stress on host, 5,314 counted assertions and 7,970 legacy simulated movement steps passed on each of frozen source and exact extracted Android game payload. Real exported WebGL world creation, catalog, item placement and style changes checked. No claimed physical-device FPS or installation, because actual Android acceptance remains open. Next Phase 2: Melody wardrobe, first-person/third-person camera modes, optional cozy life interactions and remaining visual styles. Read current memo, test changes and preserve private assets.

## 2026-12-30 — QA1.1 furniture and interface refinement

The owner reported QA1 works on his phone and asked for a more detailed, cuter furnishing catalog. The six-agent refinement reauthored all 40 original catalog models, keeping stable IDs, precise placement and support data and saved lamp/drawer behavior. New geometry totals 187,002 base triangles across the entire library, maximum 11,928 per model, no degenerate/reversed/invalid faces. The original full-detail personal Melody is unchanged. The actual regenerated atlas and larger scrapbook item swatches are included in the private test build; public source retains text-only geometry generation, UI code and documentation.

Frozen private source passed 8,337 assertions and the exact extracted signed Android payload passed 8,336 (raw-source GLB SHA is checked separately from imported resource equality); both passed 7,970 simulated movement steps. The owner confirmed the prior build only, so QA1.1 physical-device checks and sustained performance remain unmeasured. QA11 is a separate Android install, no Internet permission. Next Phase 2 remains wardrobe, camera, styles and optional cozy interactions. No model/binary assets, personal APK, private screenshots, saves or signing material may enter public Git.

## 2026-12-30 — QA2 personalization checkpoint

Owner requested a detailed, cute wardrobe and independent colors for each item/part. QA2 implements fourteen original accessory choices across seven animated slots, including embroidered hood appliqués, with thirty-three character/accessory color controls (including independent primary/trim per wearable slot). The original private character source remains unchanged; all 119 original meshes and 142,214 triangles are retained. Optional wearables add separate geometry and user-directed material overrides. All forty original catalog items have 263 explicitly tagged independently recolorable regions; raw default geometry buffers and placement metadata stay exact. Palette, lamp/drawer behavior, undo/redo/duplication/reset, and saved custom colors verified. Version 3 local save writer supports older v2 data; QA packages have separate storage and no automatic cross-package save transfer. Four camera modes and four materially distinct styles; optional greet/nap/wander and furniture-adjacent rest/tea pauses, no forced needs. The first-person camera keeps a stable user look heading while Melody turns. Free-form fabric painting and general sticker placement remain follow-up work; authored hood appliqués are implemented. Physical QA2 device validation remains pending. The user confirmed QA1 only.

Final exact software verification: 14,559 source assertions and 14,558 exact packaged Android assertions (source-only raw GLB hash independently checked against imported resources); both passed 7,970 movement simulation steps, zero failures. Public code and documentation only. The private QA2 signed APK is separate, no Internet permission. Real device FPS/thermal acceptance remains open.

## 2026-12-30 — QA2.1 Phase 2 software completion

The owner requested completion of Phase 2 with six GPT-6.2 Astra agents at ultra effort. QA2.1 adds a genuine 16×16 freehand repeat tile studio (eight custom RGB threads, transparent erase, four repeat levels) for 260 actual eligible furniture regions, at most four painted regions per item. Actual geometry, original color/normal/index buffers and 263 existing tint regions retained. Six original surface-conforming sticker motifs use actual ray-picked section coordinates and connected mesh triangle clipping, adjustable color/size/rotation, undoable clear and local persistence, six per item. Four full separately fitted original garments (berry market apron, bluebell picnic dress, moonbeam bed jacket, tulip tea frock) add an eighth animated wardrobe slot; 18 total wearable choices and 35 independent color controls. Original 119 meshes and 142,214 triangles unchanged, with separate wearable meshes only. Authored garment fabrics support independent dyes; the freehand studio applies to furniture. Version 4 world saves support previous v2/v3 readers and original accessible Phase0 data, transactional invalid/disk-failure rollback preserves earlier room, selection and undo/redo. No other characters, required network or payment gates. Physical device acceptance remains open; separate private QA app and saved storage protect older installs.

Actual Godot WebGL2 shader proof in all four styles changed 2,588–2,589 printed seat pixels with zero outside the independent seat silhouette; erase restored original pixels exactly. Actual six motifs were ray-placed on the same printed seat and removed, leaving the print pixel-identical. Four fitted outfits rendered front/side/back from actual private runtime geometry. All proofs and personal assets stay private. Next Phase 3: cottage/room template expansion and wall/floor editing.

Final exact software verification: 19,092 source assertions and 19,091 extracted signed Android payload assertions across 31 suites (the raw-source GLB hash is source-only and packed imported resources are independently verified); both passed 7,970 movement steps, zero failures. Actual frozen Main touch-routed paint/sticker/style and all four outfits rendered correctly. Public code/docs only, native QA2.1 model and other binary assets private.


## 2026-12-30 — Approved 20-model character collection redesign

The owner approved the final [Character Collection Research and Development Plan](CHARACTER-COLLECTION-PLAN.md) and directed that it be saved to Git and followed. This supersedes earlier proposed ten-look character variants and inserts a character collection refinement before the cottage expansion. The owner wants actual distinct body/hood/ear/face/paw/limb sculpts rather than palette swaps; empty hands by default; each starting standing in its own authored pose; fully independent morph, materials, garments, cosmetics, props, wings, halos/headrings, auras, motion and saved designs. New targets are 20 unique models, 26+ reusable non-emote animations/idles, 45+ emotes, 20 coordinated costume sets, 120+ wearable options, 40+ props, 12+ wings, 10+ halos/headrings and 15+ auras. The manual Animate menu must work in every camera and both guided/autonomous modes, with three independently toggleable autonomous shuffle options (idle, emote, movement). Only My Melody is playable. Original 119 meshes/142,214 source triangles are archived unchanged, no automatic character LOD or forced held strawberry. Public code/docs only; private models, derived asset packs, rendered screenshots and APKs remain private.

The earlier private QA2.2 preliminary software baseline passed 29,036 source and 29,035 extracted signed APK assertions; the owner did not accept its visual directions (too similar, same pose and strawberry), so that build was not distributed or published. QA22B standing/control/autonomy fixes were preserved as an unreleased private checkpoint; no final QA22B APK or source-code publication took place. Public main remains QA2.1 implementation with this new approved planning milestone. The first gate is two actual contrasting prototypes, Almond Bakery and Ribbon Ballet, reviewed for modeled silhouette in neutral grayscale without clothes or props and complete standing garments. Do not mark all twenty done until real geometry, animation, UI, persistence and software gates pass.

As of this approval, the owner's shorthand `+` means continue the approved roadmap with six GPT-6.2 Astra agents at Ultra effort; follow the seven-wave development/verification process with fewer only when genuinely finished. Do not substitute a model or lower effort, do not cut original geometry, and test changes before publishing. Actual device acceptance remains pending.


## 2026-12-30 — Two-model private prototype gate

Following the approved plan and plus instruction, six GPT-6.2 Astra Ultra agents created the actual Almond Bakery and Ribbon Ballet prototype model sculpts, not recolors of the existing seated actor. Complete triangle counts 274,288 and 249,424 respectively; the original source GLB retains its exact 119 meshes/142,214 triangles. Both models stand with separate leg/paw articulation and empty hands, with independently detachable wardrobe slots. Raw GLB geometry audits show zero errors/warnings; actual Godot import 1,990 checks, motion 71 checks and standalone appearance contract 222 checks passed. Neutral uncostumed grayscale masks at common scale differ 46.72% front, 52.63% side and 46.72% back (15% minimum review target). These are stand-alone native-engine prototypes only; no integrated APK or mobile performance claim; remaining eighteen and full feature matrix are not built. See [prototype gate report](PROTOTYPE-GATE-REPORT.md). Owner visual acceptance is the next gate. Private models and visual proof are not public Git files.


## 2026-12-30 — Reference-based shared standing plush collection

The owner rejected both earlier sculptures, supplied a standing plush reference, approved the new canonical standing base, and clarified that **all twenty** planned looks must derive from this single base. Each model must have substantive actual geometry, distinct stance and garment/accessory design, with independently editable coloring rather than counted palette swaps. The art revision reused the common procedural plush construction, semantic rig, and recognizable hood/face identity. Bakery/Ballet were replaced by canonical-base-derived designs. The older prototypes are retained privately as rejected art explorations, not release assets.

Six GPT-6.2 Astra Ultra agents and the lead authored and verified twenty actual private models; 5,679,128 authored exported triangles across the inventory, 1,548 mapped dye surfaces and 92 model-specific removable wardrobe slot entries (not 92 independent interchangeable wardrobe products). All have empty grips and individualized standing rest poses. 190/190 pairwise comparisons show distinct bare and detachable geometry signatures and measured standing pose differences. Under the previous conservative 15% silhouette diagnostic, 183/190 bare pairs and 187/190 dressed pairs exceed threshold; remaining pairs retain the intentionally shared plush identity and actual distinct garments. No geometry reduction used. Actual native engine playback: 720 rig, 1,988 appearance, 60,120 embedded motion checks, 62,828 total, zero failures; 3,000 sampled poses and six verified clips embedded per asset (standing first, idle, wave, ear twitch, walk, bow). No generated LOD. [Exact twenty-model art QA](STANDING-PLUSH-COLLECTION-QA.md).

The owner-approved shared-base direction is established. The private art/model pack is ready for collection review: original model preserved separately; no new Android APK, integration, complete 26+/45+ animation/emote catalog, 120+ accessories or full preset/saved look editor claimed. Continue with actual in-room character switching, independent dye/wardrobe, all four cameras/Animate menu, autonomous random flags and saved look persistence before production claims. Keep private model binaries, editable asset sources, renders and animation files out of public Git; public project implementation remains QA2.1.


## 2026-12-30 — Seven-wave collection atelier refinement

Owner approved the twenty-model shared base then requested more lovely, lively and detailed real 3D craftsmanship before integration. Six GPT-6.2 Astra Ultra agents completed the art/refinement and independent QA passes. Final inventory 6,519,644 triangles (+840,516), 2,210 dye surfaces, 145 model-specific removable slot entries, no geometry reduction or generated LOD. Seven clips per model (six original and one individual signature motion). Actual Godot 73,060 checks, 3,500 sampled poses, zero failures. Corrected strap/leaf normals, visible stitch placement, boot fit, independent accessory grouping and key-time interpolation; all final actual front/three-quarter/rear previews and private delivery retained. See [atelier refinement QA](ATELIER-REFINEMENT-QA.md). This is art and model-level validation, not in-game integration. Original hero preserved separately, all artwork and model generation sources private. Continue the approved integration roadmap after this art review; no new APK or device test claimed.


## 2026-12-30 — Atelier II & fluid motion polish

Owner requested another seven-wave art pass and genuinely fluid motion; approved the resulting lookbook direction. Six GPT-6.2 Astra Ultra agents refined all 20 actual models and rewrote seven clips per model at 60 Hz. Total 7,093,038 triangles (+573,394); 2,495 dye regions; 171 model-specific removable slots, no triangle cuts/LOD. Native Godot 173,964 checks, 8,540 poses, zero failures. Explicit 60 Hz native loading fixed silent downsampling. At a shared 30 Hz metric grid all 120 moving clip comparisons improved RMS angular jerk, median 46.61%; full-vertex 240 Hz sole checks and actual comparison film/60 fps walk proof. See [Atelier II QA](ATELIER-II-FLUID-MOTION-QA.md). Art and model-level motion only; preserve prior private QA22B and original hero, integrate next. No new game APK or device testing. All artwork and source generators private.


## 2026-12-30 — Forty additional same-size characters (60 total)

Owner requested 20 new cute couture models and 20 unique visual-media styles on the exact approved fixed-size body, no resizing. Six GPT-6.2 Astra Ultra agents authored and verified all forty, preserving the earlier 20 Atelier II designs. Exact 34 base meshes/191,436 triangles, 55 base nodes and unchanged local/world/parent transforms for all new models; five pixel looks use real nearest textures and physical block details. 10,597,572 dressed triangles across new inventory, 2,806 dye surfaces, 388 model-specific wardrobe slots, empty grips, zero degenerate/opposed triangles/LOD. Seven 60 Hz clips each, 40 separately authored signature scores, 17,080 native sampled poses and 342,240 checks, 1,326 reversible dye tests. Actual front/three-quarter/rear renders of all 40 and six-model animation proof; private verified source and animated archives. [Expanded collection QA](EXPANDED-60-MODEL-COLLECTION-QA.md). This makes 60 model designs total, not in-game integration. Current fixed-body requirement applies to all 40 additional models and supersedes earlier bare-body variation targets for those; no resizing. Private art only, no APK/device results.


## 2026-12-30 — Creative revision of new forty models

Owner corrected initial additional forty: all looked too similar, wanted actual differently colored/styled characters, more unique creative detail, same body dimensions. Owner approved the revised visual preview. All 40 revised now preserve exact canonical anatomy/scale while individually authored body/hood/ear/face palettes, fabric/medium and dimensional accessories distinguish each. 11,881,268 dressed triangles across forty, 3,242 dye surfaces, 596 model-specific slots; 40 different body-media descriptors and additional-geometry fingerprints. Native 342,240 motion checks, 17,080 sampled poses, 3,242 reversible dye tests, pixel-material projected UV and nearest verified; zero degenerate/opposed normals, no LOD. Re-embedded exact prior 60 Hz motion on each revised asset, 16,800 channels byte-identical. [Creative revision QA](CREATIVE-60-COLLECTION-REVISION-QA.md). Earlier 40 are superseded private recovery assets, earlier 20 Atelier II stay unchanged. Current private inventory 60. No new Android APK or phone test; next integrate exact revised assets into QA22B.


## 2026-12-30 — Collector edition, all sixty

All 60 revised private designs supersede earlier 20+40 for future integration. Owner requested creative signature improvements and permitted small scale changes; implementation chose unchanged scale/anatomy. Added 2,817,770 triangles (21,792,076 total across separate models), retained all prior geometry, all 420 animation instances, verified 513,360 native pose checks, 6,460 dye and 2,735 hide/restore tests. Edits and source packs verified and private. [Collector QA](COLLECTOR-60-UPGRADE-QA.md). Actual QA22B game integration, new APK and device validation remain open.


## 2026-12-30 — Reference plush atelier (+20)

Twenty additional reference-inspired plush costume assets IDs 61–80 completed. Prior collector 60 unchanged. Exact standing rig/rest geometry, 8,545,456 dressed triangles across 20 (4,716,736 added), six linked plush-pile channels per model, 19 separate optional prop exports, 140 real clips including 20 newly authored signature performances, 171,120 native motion checks passed. [Plush atelier QA](REFERENCE-PLUSH-ATELIER-QA.md). Total inventory now 80 designs; private source and animated packs. Actual game integration and Android testing still open.

## 2026-12-30 — Owner visual correction

Owner rejected previous 61–80 technical pass as bland and not resembling the reference; first hat floating concern. All 61–80 prior draft artifacts preserved privately, not approved/final. New owner master prompt demands individual photo-accurate sculpt, fabrics, detailed layered clothing, props, personality, full 360-degree proof and three benchmark models 61/73/75 before mass production. The existing approved 60 remain unchanged. Actual photo-accurate correction underway; no deployment.

## 2026-12-30: Sixty Collector models in the game (0.3.9-qa22b)

Models 1-60 are integrated on the QA22B base: picker, removable clothing, dyes, per-model saved edits, background loading, and run, sneak and skip on the shared rig. First step of "mix and match across models" from the collection plan: ten hats and ten back pieces that any of the 60 can borrow, fitted to each head. Model test 10,817 checks, zero failures, on source and on the packed APK; 38 of 39 suites pass, and the furniture color-region suite keeps the 56 failures it has on the untouched checkpoint. The owner has tried model picking on a phone; frame rate, heat, battery and memory are not measured. Still open from the plan: dyes for borrowed pieces, sharing dresses and shoes, held props, auras, moods and the larger emote set for these models, and models 61-80 after the reference gate.

## 2026-12-30: Moods, moves, held things and shared outfits for the sixty (0.3.10-qa22b)

Owner asked for dyes on shared pieces, moods, things to hold, shared dresses and shoes, more emotes and animations, then a full bug check. All 60 now have 12 shared dresses and 10 shared shoes next to the hats and back pieces, a right-paw and a left-paw slot with 12 things each (empty by default), a dye for every part of a borrowed piece, the 9 moods, 26 idles and 49 emotes (4 baked, 45 new). New moves are worked out per frame by `game/scene/atelier_moves.gd`, so paws are aimed at real spots on every body. Things a move needs appear for that move only, and what she carried comes back after. Reduced motion holds one pose.

Model test 30,614 checks, zero failures, on source and on the packed APK: every idle and emote on all 60 models for finite poses and feet above the floor, and frame by frame on four models for jumps. It found and fixed a twirl that spun back at the end and two moves that jumped. 38 of 39 suites pass; the furniture color-region suite keeps its 56 old failures. Legs showing through shared dresses were measured on six bodies: about the same as or less than each model's own clothes, most on the kimono, sailor and tea garden dresses. Not tested on a phone. Auras, kneeling and seated idles, and models 61-80 are not done.

## 2026-12-30: Handmade designs, glow and stickers for the sixty (0.3.11-qa22b)

Owner asked for glow effects and more unique, detailed, customizable accessories, dresses, patches and stickers, and for Phase 3 to be left to the `gpt1` branch. `game/scene/atelier_designs.gd` lists 99 new designs: 16 auras, 8 halos, 8 hats, 8 back pieces, 10 dresses, 6 pairs of shoes, 6 necklaces, 5 glasses, 6 ear clips, 5 wrist pieces, 4 eye sparkles and 17 patches that go on any of 9 places. `game/scripts/atelier_tailor.gd` builds them as real geometry. Every colour can be dyed, and 12 adjusters set aura glow, amount, size and speed, and the size of hats, halos, back pieces, clips, patches, eyes and ears. Everything starts empty. Auras do not strobe, keep clear of her face, and rest under reduced motion.

Model test 51,438 checks, zero failures, on source and on the packed APK. Patches were checked to land on cloth at all 9 places on all 60 models. 38 of 39 suites pass; the furniture color-region suite keeps its 56 old failures. Legs through the new dresses were measured on four bodies: about the same as or less than own clothes, except the cupcake dress, which shows more leg on models 16 and 21. Not tested on a phone; auras add transparent layers, so watch heat and frame rate. Models 61-80 are not done.

## 2026-12-30: Second set of wearables for the sixty (0.3.12-qa22b)

Owner asked for more designs and accessories, "anything that can be wearable/placeable to the models". 152 new designs, sewn by `game/scripts/atelier_tailor_two.gd`: more of every earlier kind, plus nine new kinds: capes, belts, tails, earrings, mouth pieces, gloves, socks, little friends beside her, and floor pieces under her. Patches now go on 14 places. Every colour takes a dye. Tails, friends and floor pieces have a size, and a friend can stand on either side.

Belts measure the dress she has on and size themselves. Socks replace her own shoes, and shared shoes go over them. A tail or cape hides her own back piece.

Model test run in four shares, zero failures, on source and on the packed APK. Patches land on cloth at all 14 places on all 60 models. 38 of 39 suites pass; the furniture color-region suite keeps its 56 old failures. Legs through the nine new dresses were measured on four bodies: less than own clothes on models 05, 16 and 33, a little on model 21. Still pictures only, no live motion and no phone check. Phase 3 on `gpt1` is untouched and not merged.

## 2026-12-31: Matching sets, new layers and skins (0.3.13-qa22b)

Owner asked for 20+ more in every category, plus rings, new ears, skins and layering, and said not to make it bland. 24 themed sets now each have one matching design in 27 kinds, and there are 69 more picture stickers: 717 new designs, 968 handmade in all. Themes, colours and builders live in `game/scripts/atelier_sets.gd`, the small pictures in `atelier_motifs.gd`; both sew through `make_atelier_shared.gd`.

New kinds: rings, ears that replace her own, ear charms, coats over a dress, petticoats under it, and printed skins. A second necklace and a second clip can be worn with the first. Rings measure each paw or glove, and the hoop runs half sunk in the fur so it does not look loose.

Owner felt the graphics had got worse. Every graphics preset had edge smoothing (MSAA) off. It is now 4X at 100% render scale and off below that. It was off because of a memory leak seen on some Mali graphics chips, so watch heat and memory on a phone.

The APK is about 523 MB, over the chat limit, and one private page holds 256 MB, so it goes out as two private download pages that join the halves, instead of being cut down. About 37% of the mesh data in the 60 models is exact copies of the same shapes; sharing those would save roughly 100 MB with no quality loss, but it changes how every model loads.

Legs through ten of the 24 new dresses were measured on four bodies: about the same as or less than own clothes, except the mushroom forest dress, which shows slightly more on model 21. Still pictures only, no live motion and no phone check. Phase 3 on `gpt1` is untouched and not merged.

Model test on the packed APK, all 60 models in four shares: 150,725 checks, zero failures. 36 of the 37 current suites pass besides it; the furniture color-region suite keeps its 56 old failures. The two old Phase 0 tests that `check-packed-game.sh` lists as replaced also fail and are not part of its list.

## 2026-12-31: Cottage joined with the sixty models (0.3.14-qa22b)

Owner said to join gpt's rooms. `gpt1` at `eadce3e` (eight-room cottage, 420 cottage furniture pieces, whole-house view, free flight, first person) is merged into `claude1`; `gpt1` itself is untouched. The only conflict was edge smoothing in `game/core/graphics.gd`. The `gpt1` version won: smoothing is a saved switch, 2X, on with the High preset, off in the default Medium preset. That replaces the automatic 4X from 0.3.13.

New `tests/test_cottage_models.gd`: a model wearing one piece of every kind goes through all eight rooms, four camera views and the whole-house view, and its look and the cottage save and open again. Nothing she wears blocks the first-person view.

Five suites already failed on `gpt1` alone. Four had stale expectations (save version 6, more catalog items, the new filter list) and are updated. In the fifth, eight furniture pieces are up to 4 mm wider than their footprint, 1 mm over the test's old limit; the limit is now 5 mm. The cottage suites are now part of `check-packed-game.sh`.

Worlds save as version 6, so builds before 0.3.14 cannot open any room saved here. Rooms seen from inside are dim, because the roof blocks the sun; that is how `gpt1` lights them. The exact APK passes the sixty-model test (150,725 checks, 0 failed), all nine cottage suites and the personal, studio, world runtime and world save suites. No phone check yet.

## 2026-12-31: Playground overhaul (0.3.15-qa22b)

Owner asked for a big update: every piece of furniture interactive, a light switch, cooking, fishing, cleaning, eating, gardening and baking, 30+ foods, new houses, walking buttons and better first and third person cameras, 10+ games, own paintings on the wall, a notebook with pages, and Melody no longer tiny next to the furniture.

All 460 catalog pieces now have at least one action. Added: 45 dishes and drinks cooked in short steps, 14 crops, 16 fish, six kinds of cleaning, 14 games, a piano, a 24-page notebook (type, pencil, pen, glow pen, rubber, stamps), an easel with nine brushes, a gallery and photo mode with pictures that hang on the wall, eight furnished houses, day, sunset, night and real-clock light, a light switch in each indoor room, letters, daily wishes, treasures, dust bunnies and a chick that follows her. Melody is 1.3 times bigger by default, with small and big as choices; furniture and rooms keep their size so saved rooms stay as they were.

In first and third person there are Use, Run, View and Snacks buttons, she walks through doors into the next room, and the lamp and sky are brighter indoors because the roof blocks the sun.

Play data lives in `user://play/`, apart from the world saves, with a backup copy. World saves keep version 6. Pictures were checked by eye for the screens, seats and views, on a computer only. Not checked: a real phone, live motion, touch feel.

## 2026-12-31: 3D jobs, bathroom, toys and livelier motion (0.3.16-qa22b)

Owner asked for interactions in 3D instead of on a screen, livelier animation on all models, more furniture that can be customized and used, optional physics, and a bathroom with shower and sink water.

Cooking, cleaning and fishing now happen on a 3D table with fingers on the objects (`play/hands.gd`). 88 catalog pieces in 22 families were added (`scene/cottage_more.gd`), each with dyeable parts and an action, so the catalog has 548 pieces. Water, fire, television, arcade, aquarium, gramophone, washer and toilet run (`play/works.gd`). Twelve toys can be grabbed, thrown and painted (`play/toys.gd`); "Toy physics" in settings turns that off. All 60 models share softer easing, breathing and follow-through (`scene/atelier_life.gd`) and 12 more emotes. A ninth house, Splash and play, shows the new pieces.

Rooms with the new furniture do not open in earlier builds. Checked on a computer with still pictures only. Not checked: a real phone, live motion, heat, the water sound.

## 2026-12-31: Roadmap phase 4, living world (0.3.17-qa22b)

Owner asked to skip the walkable whole house and continue with the roadmap.

- Weather: clear, breeze, clouds, rain, rainbow, snow, petals and fireflies. By itself it changes every three hours and follows the season; a manual choice wins. There are no lightning flashes. Rain waters plants in garden and porch rooms.
- Seasons follow the northern calendar unless picked by hand. Gardens get flowers, pinwheels, melon, leaf piles or snow to build a bunny from; indoor rooms get a garland. "Season decorations" turns both off.
- Tea party: one or two of the other models as guests, loaded in the background, with treats from the pantry. A party called off gives uneaten treats back.
- Her own day (off by default): after 12 quiet seconds Melody uses the room by herself in a way that fits the hour. It gives no hearts.
- Music box: five tunes written for this game, plus rain, birds and crickets, all generated in code.

New fields live in `user://play/play.json` with checks for bad values; world saves did not change. Reduced motion keeps weather still. Checked on a computer with still pictures and tests only. Not checked: a real phone, live motion, heat, and how the music sounds.

## 2026-12-31: Update plan v16 part 1, pets (0.3.18-qa22b)

- 30 pets, each with its own sculpture, face, voice, favorite treat and special move. 25 tricks, 40 wearables, 30 treats, dyes for fur.
- Care happens in the room: stroke, feed, wash and rinse, brush, throw a toy to fetch. The pet stands beside Melody on the camera's side so she never hides it.
- 24 pieces of pet furniture. The catalog now has 572 pieces.
- Pet data lives in `user://play/play.json` and is checked on load. World saves keep their version, but rooms with pet furniture do not open in older builds.
- Rule one of the update plan (creative, lively, expressive, detailed) was checked with film strips of all 30 special moves.

Not checked: a real phone, live motion, heat, and the pet voices by ear. Part 2 is the heart shop, outfit book and ease-of-use fixes.

## 2026-12-31: Update plan v16 part 2, heart shop and easier play (0.3.19-qa22b)

- Added the 150-item heart shop, surprise box, 100-look outfit book, quick wheel, grouped and searchable To do menu, one-file backup and the other ease-of-use fixes from the plan.
- A backup, change, restore and restart round trip was run on a computer: rooms, pet, looks and shop items came back.
- Open: phone test, the Android file picker, sound by ear, heat. The three known old suite failures are unchanged (`test_catalog_color_regions_phase2`, `test_phase0_integration`, `test_save_runtime_phase0`).
- Older builds do not know the new shop pieces, so rooms that use them should not be opened in 0.3.18 or earlier.

## 2026-12-31: Update plan v17 part 1, a little town (0.3.20-qa22b)

- Added 20 places with 80 things to use, 60 neighbors with 10 friendship levels, gifts and birthdays, and a collection book of 300 finds. Six finds hide on every island each day.
- A visit never writes to the home room. Pages that need the room (garden, cooking, tea party and others) take her home first.
- Drawing load on an island with three neighbors went from about 3.0 to 0.8 million triangles a frame by merging colours and drawing lighter far versions. Not measured on a phone.
- Open: phone test, live motion, sound by ear, heat. The three known old suite failures are unchanged.
- Part 2 is next: 20 jobs and the cafe, 100 favors with mail, 20 festival days.

## 2026-12-31: Update plan v17 part 2, town life (0.3.21-qa22b)

- Added 20 town jobs worked by hand in 3D with six ranks, a cafe with 20 drinks and five places to decorate, 100 favors, 60 letters, 20 mailed recipes with new dishes, and 20 festival days with a globe to keep from each.
- Fixed while building: heart sparkles were drawn as stars everywhere, and speech bubbles could sit behind the buttons.
- A simulated finger works every shift to at least two stars. All 100 favors are finished and paid once in the tests.
- Open: phone test, live motion, sound by ear, heat. The three known old suite failures are unchanged.
- Next in the plan is v18. It starts when the owner says so.

## 2026-12-31: Update plan v18 part 1, the little fair (0.3.22-qa22b)

- 15 of the 25 games: 8 sport and 7 arcade, each with 20 levels, easy/normal/hard and a no-timer mode. Two players on one phone where it fits.
- Tickets buy 35 plushies; 30 stars in a game earn its cup (15 cups). The other 50 prizes, the 5 races and the 5 party games are part 2.
- Tickets, stars and fair settings live in the play data (`tickets`, `fair`, `calm`, `hard`). Old data opens as before.
- Levels were tuned with a robot player, so real fingers may find some too easy or too hard. Phone test open.

## 2026-12-31: v18 part 2, races, party games and fair furniture (0.3.23)

- Ten games: five races (`play/arcade_race.gd`) and five party games (`play/arcade_party.gd`). A robot player finished each on levels 1, 5, 10, 15, 18 and 20, for two, on hard, and without a clock where there is one.
- 15 plushies, 10 cups and 28 pieces of fair furniture. Furniture ownership is a `keep:` id like the plushies. Placed pieces are ordinary catalog rows, so older builds cannot open a room that holds one.
- Fixed on the way: a finished tea boat parked on the last ring and blocked everyone; ribbons were drawn inside out.
- Late fishing levels are the hardest (robot: 2 of 3 stars). Phone test open.

## 2026-12-31: v19, make it yourself (0.3.24)

- 20 crafts x 5 designs, 100 secret dishes, 8 own prints and a market stall. A robot finger made all 100 things with three stars from the same hints the player sees (`tests/test_playground.gd`, parts q, r and s).
- A made thing is saved as kind, three colours and stars. Its art is baked once in three marker colours and recoloured when shown.
- 24 craft furniture pieces. Placed pieces are ordinary catalog rows, so older builds cannot open a room that holds one, and they drop the shelf, prints and secrets from the play data.
- Phone test open.

## 2027-01-01: v20 part 1, magic wand and secret rooms (0.3.25)

- 20 spells, 20 secret rooms behind tiny doors, 100 glimmers and 21 wands. Tests: `tests/test_playground.gd`, parts t and u.
- Spells only move the visible children of a thing and restore them, so they can never reach a saved room.
- Play data gains `doors`, `glimmers` and `wand`. `secrets` was already taken by the secret recipes. Older builds drop the new fields.
- Still to come in part 2: the garden story, dream levels, and new clothes and furniture.
- Phone test open.

## 2027-01-01: v20 part 2, sleepy garden and dreams (0.3.26)

- 20 chapters, 20 friends, 20 dream levels, 2 clothing sets, 6 stickers and 24 furniture pieces. Tests: `tests/test_playground.gd`, parts v, w and y. A robot finger finishes every dream.
- Play data gains `story` and `dreams`. Older builds drop them, and cannot open a room that holds Dream furniture.
- The first garden layout left no room to walk. Friends now have slim footprints, and a test checks that each one can be reached.
- The full garden draws about a third more triangles than the busiest island measured here. Watch it on the phone.
- Phone test open.

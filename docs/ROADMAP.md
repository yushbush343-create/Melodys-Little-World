# Development roadmap

Status updated 2026-12-30. The public repository now contains owner-approved code and documentation; private personal asset files and the personal APK are excluded. Hardware and exported-game verification below refers to the local personal build with authorized assets. Read the [latest development memo](MEMO.md) before relying on the older design documents. Checked items denote completed software work, not physical-device validation.

## Phase 0 — Toolchain, prototype foundations and polish

### Software verified (private QA0.1)
- [x] Pin Godot 4.8 stable, matching export template and ARM64 Android SDK/toolchain; track asset provenance.
- [x] Build and verify a native signed QA APK (33.3 MB, API 24 min / 36 target); verify native manifest, alignment, signature and exact packed resources. Public repository does not contain the private APK.
- [x] Import the full-detail local My Melody character, retaining all 119 meshes and 142,214 triangles in every graphics preset; no character LOD generation or reduced-detail substitution.
- [x] High, Balanced, Battery and individually toggleable custom rendering settings; control resolution, FPS limit, lighting, shadows, optional effects; local FPS/frame-interval diagnostics and reduced motion. Verify real render scale in exported WebGL.
- [x] Autonomous and guided movement, idle/sit, blinking, breathing, ear motion, tap-to-pet response and six wardrobe attachment anchors. My Melody is the sole character in the personal game.
- [x] Dollhouse and top-down views, reframe, orbit, pinch, pan, smooth orientation transitions, reduced-motion option and touch gesture cancellation.
- [x] Three original movable furnishings in a small test layout: stable item definitions, free/grid snap, rotation, undo, collision/route validation and layout roundtrip. Full catalog remains Phase 1.
- [x] Versioned app-local settings/room state, validated save and restore, previous-good backup, safe autosave and pause/resume handling.
- [x] Responsive pastel room notebook, graphics/comfort settings, editable-room controls and boot splash, original non-musical sound effects, volume toggle and optional haptics.
- [x] Source and exact extracted APK game payload each passed 2,215 counted assertions and 7,970 legacy simulated movement steps, zero failures. Final actual WebGL screenshots; no browser errors. Private source backup verified.

### Physical Android gate (still open)
- [ ] Install the native APK on the actual phone; confirm launch and gameplay in airplane mode, touch/gestures, sound/haptics, controls, pet response, furniture placement, save/reopen and background/resume.
- [ ] Record actual FPS/frame times, memory and thermal behavior during a sustained 15-minute session; compare Compatibility vs Mobile on target hardware if feasible. Proposed device targets are not measured results.

Gate: Phase 0 software verified; real Android acceptance pending. Begin Phase 1 software work from the verified private baseline; never claim a phone benchmark or installation without evidence.

## Phase 1 — Polished bedroom vertical slice

### Software verified (private QA1)
- [x] Two bedroom starts: handmade furnished cutaway with fixed base decoration, plus blank shell for genuine free-build layout.
- [x] 40 distinct original 3D catalog items with real rendered thumbnail atlas, category/search/favorites, unlimited unlocked access, 4 palette variants and a technical 256 editable item room limit.
- [x] Geometry-based picking; free/grid/surface snap and adjustable increments; rotation, uniform resize, duplicate/remove, stacking on table/shelves, wall anchors, multi-select/group/ungroup and undo/redo. Validated support graph and collision-aware character navigation.
- [x] Real color/material variants and selectable plush/clay room and catalog styles; preserve exact My Melody mesh and materials across all quality/style choices.
- [x] Isometric dollhouse/top-down camera and responsive mobile touch editing interface, including actual search focus, scroll, palette and local-world controls.
- [x] Extend autonomous/guided My Melody movement, pet response and placement-aware navigation; no other playable characters.
- [x] Working interactive original lamp and drawer; multiple independent versioned local worlds, named creation/rename/select, template/style/favorites/settings/layout persistence, recovery and older accessible save migration.
- [x] 100 actual editable item host layout stress test; real exported runtime visual checks and screenshots; source and exact packed game payload regression checks. Signed offline personal Android package prepared and privately delivered.
- [x] Public owner-approved game code and documentation stored under game/ with required private local asset setup documented; character, private asset pack and personal APK excluded.

### Physical device gate (still open)
- [x] Owner reports QA1 runs and works on his phone (reported 2026-12-30).
- [ ] Install/run QA1.1 on actual Android phone in airplane mode; test touch, placement/organization, both templates/styles, lamp/drawer, save/restart and sustained 15-minute FPS/memory/thermal check.

### QA1.1 requested refinement
- [x] Reauthor all 40 original furnishings with cuter silhouettes, layered trim, embroidery, woven storage, ceramic details and botanical motifs; regenerate actual atlas.
- [x] Independent geometry audit, zero degenerate/reversed/invalid triangles; preserve stable IDs, exact support/placement definitions and compatible QA1 saved interactions.
- [x] Larger scrapbook thumbnails, clearer selection and grouped tools, tested across five landscape sizes.
- [x] Frozen source 8,337 assertions; extracted signed Android payload 8,336 assertions; 7,970 simulated movement steps each, zero failures.

Gate: Phase 1 software verified; owner reports QA1 works. QA1.1 physical acceptance and sustained benchmark remain pending. Next: Phase 2 wardrobe, more camera modes, optional cozy interactions and remaining styles.

## Phase 2 — Complete controls and personalized plush life
- [x] First-person and third-person real perspective follow cameras; smooth transitions, touch orbit/zoom, safe arrangement view, and reduced motion.
- [x] 14 detailed original wearables across seven wardrobe slots, hood appliqués, 33 independent original-character and per-accessory color controls; preserve 119 original meshes and 142,214 triangles.
- [x] 40 catalog items, 263 actual independently configurable geometry-color regions; hex and swatches, individual/all reset, undo/redo, duplicate, save/reopen; exact default geometry and original interactive states preserved.
- [x] Optional autonomy, greeting, nap, reachable furniture-adjacent rest/tea pauses, and original lamps/drawers; no forced needs.
- [x] Additional actual rendering styles (pastel anime and miniature toy) and actual room preview crops; all four styles supported.
- [x] Responsive native touch customization UI, accessibility-friendly labels and reduced-motion regression checks.
- [x] Version 3 local-world saves with explicit version 2 reader, previous recovery and validated rollback.
- [x] Exact frozen source 14,559 and packed APK 14,558 assertions, 7,970 simulation steps each, zero failures; native signed private QA2 package verified.
- [x] Freehand repeating fabric tile painting across 260 eligible furniture regions, eight configurable ink colors, transparent erase and four repeat scales; up to four regions per item.
- [x] Six original surface-conforming furniture stickers; actual geometry ray hit, custom color/size/rotation, persisted and undoable (six per item).
- [x] Four detailed garments on a separate original animated body anchor; 18 wearable choices / eight slots / 35 color controls total, original 119 meshes and 142,214 triangles untouched.
- [x] Version 4 local-world saves with backward v2/v3 reading, patterns and stickers, invalid candidate and undo/redo rollback verified.
- [x] QA2.1 signed native source 19,092 and packed APK 19,091 assertions, 7,970 simulation steps each, zero failures. Actual UI surface painting and sticker render proof.
- [ ] Physical QA2.1 phone acceptance: touch/IME/accessibility, sustained FPS, memory, thermal and camera comfort. The owner reports earlier QA1 works; QA2.1 has not been physically verified.

Phase 2 software scope complete; the owner-approved character collection refinement below comes before Phase 3 room templates. See [Phase 2.1 detailed roadmap](../game/docs/ROADMAP-PHASE2.1.md), [fabric QA](../game/docs/FABRIC-PRINTS-QA21.md), [sticker QA](../game/docs/FURNITURE-STICKERS-QA21.md) and [QA2.1 report](../game/docs/QA-PHASE2.1.md).

## Phase 2.3 — 20-model character collection redesign (approved plan)

The complete [approved research and development plan](CHARACTER-COLLECTION-PLAN.md) defines 20 distinct model briefs, actual mesh design, customization, outfit/prop/fantasy accessories, animation, UI, local saves, seven waves, and acceptance criteria. Development status is planned unless separately verified.

- [x] Research and owner approval of final twenty-model specification (2026-12-30).
- [x] Build two contrasting actual models (Almond Bakery and Ribbon Ballet), neutral grayscale uncostumed/empty-hand front/side/back, full outfits and distinct grounded standing poses: [prototype technical gate](PROTOTYPE-GATE-REPORT.md).
- [x] Owner rejected both earlier prototypes and approved one reference-based canonical standing plush base for all twenty designs. Prior prototypes are superseded.
- [x] Author and independently verify the twenty actual private reference-based plush model assets, six embedded clips each, empty hands and individually modeled stands and wardrobes: [new art QA](STANDING-PLUSH-COLLECTION-QA.md).
- [ ] Full collection visual acceptance and in-game integration; retain all prior art privately for recovery.
- [ ] Complete full in-game morphological editing of the twenty authored distinct full-detail shared-base models (ears, face, body, limbs, materials), preserve original exact model and disable automatic character LOD. Standalone model-specific dye and detachable wardrobe and prototype morphology checks passed; production UI is still open.
- [ ] Modular 20+ curated outfit sets, 120+ independently customizable wearable options, 40+ optional held props, 12+ wings, 10+ halos/headrings and 15+ auras, not palette swaps; default empty hands, real grip/cloth fit and effects quality toggles.
- [ ] 26+ reusable idle/non-emote animations, 45+ distinct emotes, moods, walk/run/sneak/skip/jump, individual default standing pose, correct prop/hand/foot contact; actual in-room Animate menu independent of camera, optional independent random idle/emote/movement in autonomous mode.
- [ ] Private actual-render model catalog, complete body/wardrobe/props/effects customization, separate reusable local named looks, per-world persistence and rollback, backward readers; no internet/purchase requirements.
- [ ] Perform all twenty neutral and fully styled front/side/back review, actual animation and cloth/prop fit matrix, full frozen source and exact signed Android package regressions, public code/docs only and private deliverables. Physical phone test remains open.

## Phase 3 — All room templates and cottage

See the [gpt1 cottage editor guide](../game/docs/PHASE3.md) for controls, save compatibility and test coverage. Headless development checks passed with QA2.1 resources. The checkboxes below remain open for full-bundle visual and Android acceptance.

- [ ] Kitchen, tea nook, bathroom, nursery, hobby room, porch and garden.
- [ ] Household furniture, containers, opening objects, shelf and drawer organization.
- [ ] Room connections, template selection, wall/floor editing and multi-room saves.
- [ ] Expanded catalog and themed sets, item variants, material palettes.
- [ ] Custom house layout with room links, cutaway and garden layout.

## Phase 4 — Living world and cozy activities
- [ ] Weather, time and seasons with manual override. Built in 0.3.17, awaiting visual/Android acceptance.
- [ ] Interactive baking, tea parties, gardening, naps and other cozy solo activities. Built (tea parties in 0.3.17), awaiting visual/Android acceptance.
- [ ] Optional routines, gentle animation and original/cleared audio. Built in 0.3.17, awaiting visual/Android acceptance.
- [ ] Local photography if desired, no required network. Built (Photo page, saved on the device), awaiting visual/Android acceptance.

## Next: updates v16 to v21
The owner chose these over Phase 5 on 2026-12-31. See [UPDATE-PLAN.md](UPDATE-PLAN.md). Each one starts only when the owner says so.

## Phase 5 — Quality and release readiness
On hold, owner decision 2026-12-31.

- [ ] Optimize render settings, repeated furniture, materials, physics and load time; stress tests on the target phone. Do not decrease My Melody’s triangle count.
- [ ] Save migrations, multiple independent worlds, recovery, accessibility and settings.
- [ ] Device acceptance checklist and regression evidence for every build.
- [ ] Rights review before any publicly distributed character assets or fan-game APK; no public personal assets or APK without appropriate rights and owner approval.

## Work policy
No live code, build or test claims without evidence. Keep plan, memo, design and test status synchronized. Before publishing substantial changes, report tests and review state. Progress labels must distinguish planned, implemented, verified and blocked.


## Character collection refinement checkpoint (2026-12-30)
- [x] Seven-wave art refinement of the owner's approved twenty shared-base designs, including geometry depth, expressive sewn facial details, thematic front/rear accessories and materials, independently removable assembly tags and exact geometry checks. Six plus one verified named clips per model; 73,060 native model/rig/playback checks. [Art refinement evidence](ATELIER-REFINEMENT-QA.md).
- [ ] In-game integration and complete wardrobe/appearance/animation menu, local saved looks, gesture catalog, autonomous and all-camera behavior, full software and Android device acceptance remain open. No new APK in this art-only milestone.


## Atelier II + motion gate (2026-12-30)
- [x] Further seven-wave refinement of all twenty approved models, actual detailed new geometry and tailored fit, independently verified 60 Hz clip choreography, 173,964 native checks and 120/120 common-clock improvements. [Atelier II QA](ATELIER-II-FLUID-MOTION-QA.md).
- [ ] Integrate approved polished GLBs and preview adapter into the actual Android game and complete the full wardrobe/appearance/Animate menu/behavior and persistence roadmap. Physical device gate open.


## Expanded collection (2026-12-30)
- [x] Add 40 new actual fixed-base designs (IDs 21–60) in two groups: 20 couture and 20 distinct authored visual styles. All native model/geometry/animation checks, source and private delivery verified. [Expanded-60 collection QA](EXPANDED-60-MODEL-COLLECTION-QA.md).
- [ ] Update actual private game model selector, appearance and wardrobe state/contracts for all 60 assets (20 prior Atelier II + 40 fixed-body additions), 60 Hz playback, manual menu in every camera, independent autonomous flags, named saves. Keep earlier worlds and original hero. Broader emote/wardrobe/prop/morph targets and exact signed Android regressions/device tests still open.


## Creative revision (2026-12-30)
- [x] Rework every added forty look's actual character palettes, visible face/hood/ear details and media treatment, exact fixed-size anatomy; native import, animation/dye, source and archive checks. Owner approved creative direction. [Creative art revision QA](CREATIVE-60-COLLECTION-REVISION-QA.md).
- [ ] Integrate exact revised 40 + prior 20 Atelier II into the Android game and full customization / animation menu persistence. Do not use superseded first-pass 40.


## Collector edition (2026-12-30)
- [x] Upgrade all sixty with individually distinct signature geometry, coordinated palettes and independently removable parts; preserve previous geometry and motion, verify native import and archived editable sources. [Collector QA](COLLECTOR-60-UPGRADE-QA.md).
- [ ] Integrate only these superseding collector assets into actual private QA22B-based game with all customization, wardrobe, animation, autonomy and save contracts; retain earlier saves and original hero, then build/test the APK and verify on Android hardware.


## Reference plush atelier (2026-12-30)
- [x] Build and verify twenty additional reference-inspired private models IDs 61–80 with individually tailored costumes, plush materials, separate optional props and new signature motions. [Plush atelier QA](REFERENCE-PLUSH-ATELIER-QA.md).
- [x] Collector 1-60 in the QA22B game: picker, clothing, dyes, saves, run/sneak/skip, shared hats, back pieces, dresses, shoes and held things, 9 moods, 26 idles, 49 emotes, 968 handmade designs (24 matching sets with rings, new ears, ear charms, skins, coats and petticoats, 69 more stickers, auras, halos, wings, outfits, jewellery, patches, capes, belts, tails, earrings, gloves, socks, little friends, floor pieces) with size, side and glow controls, packed APK 0.3.14, joined with the Phase 3 cottage. Phone check and models 61-80 stay open.
- [x] Playground: every catalog piece interactive, 45 dishes, 14 crops, 16 fish, 14 games, notebook, painting and photos on the wall, eight houses, light switch and time of day, walking buttons (phone check pending)
- [x] 3D jobs and livelier Melody (0.3.16): cooking, cleaning and fishing by hand on a 3D table, 88 more furniture pieces in 22 families with shower, toilet, basin and washer, running water, fire and screens, 12 toys with physics and a settings switch, livelier motion on all 60 models, ninth house. Phone check still open.
- [ ] Integrate all 80 current models (collector IDs 1–60 plus plush atelier IDs 61–80) with optional equipment, wardrobe, all-camera animation/emote controls, autonomy and appearance persistence into private QA22B game. Build and verify Android APK/device.

### Reference reconstruction visual gate (supersedes draft acceptance)
- [ ] Correct and individually review actual hero 61 (chef), 73 (royal), 75 (fairy) against owner reference; verify actual attachment contact and neutral floor.
- [ ] After three representative designs meet the visual benchmark, remake all other 17 with individual anatomy, garments, eyes/expressions and props; real front/three-quarter/side/rear renders, closeups, comparison, turntables, animation and separate master/mobile versions. Prior 61–80 technically verified outputs are rejected visual drafts, not integrated.

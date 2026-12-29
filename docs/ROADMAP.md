# Development roadmap

Status updated 2026-12-30. The public repository contains documentation only; implementation evidence below refers to the separately prepared private personal game. Read the [latest development memo](MEMO.md) before relying on the older design documents. Checked items denote completed software work, not physical-device validation.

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
- [ ] Handmade bedroom template, cutaway camera and cohesive plush art.
- [ ] Catalog: 35+ distinct items, unlimited access, searchable categories/favorites.
- [ ] Raycast placement, free/grid/surface snap, adjustable increments, rotate/resize, duplicate/remove, stacking, group, undo/redo.
- [ ] Color/material customization, plush and clay presets, reusable item variants.
- [ ] Isometric orbit and top-down build; touch gestures and responsive landscape UI.
- [ ] Extend My Melody's existing autonomous/guided navigation and interaction in furnished layouts; no other characters.
- [ ] Working lamp/drawer, stable layout, local saves with backup and crash recovery.
- [ ] Test 100 placed items, offline restart, actual screenshots and 15-minute device run.
Gate: downloadable signed APK; owner can decorate, organize, play and reopen saved bedroom. No promise of other features yet.

## Phase 2 — Complete controls and personalized plush life
- [ ] First-person and third-person camera; smooth transitions.
- [ ] My Melody wardrobe, hood/bow colors, outfits and accessories; preserve her original full-detail model.
- [ ] Optional autonomy, navigation, sleeping, greeting and player interaction; no forced needs.
- [ ] Additional styles (pastel anime, realistic toy), custom fabric/patterns/modules/stickers.
- [ ] Full touch accessibility and reduced motion.

## Phase 3 — All room templates and cottage
- [ ] Kitchen, tea nook, bathroom, nursery, hobby room, porch and garden.
- [ ] Household furniture, containers, opening objects, shelf and drawer organization.
- [ ] Room connections, template selection, wall/floor editing and multi-room saves.
- [ ] Expanded catalog and themed sets, item variants, material palettes.
- [ ] Custom house layout with room links, cutaway and garden layout.

## Phase 4 — Living world and cozy activities
- [ ] Weather, time and seasons with manual override.
- [ ] Interactive baking, tea parties, gardening, naps and other cozy solo activities.
- [ ] Optional routines, gentle animation and original/cleared audio.
- [ ] Local photography if desired, no required network.

## Phase 5 — Quality and release readiness
- [ ] Optimize render settings, repeated furniture, materials, physics and load time; stress tests on the target phone. Do not decrease My Melody’s triangle count.
- [ ] Save migrations, multiple independent worlds, recovery, accessibility and settings.
- [ ] Device acceptance checklist and regression evidence for every build.
- [ ] Rights review before any publicly distributed character assets or fan-game APK; no public personal assets or APK without appropriate rights and owner approval.

## Work policy
No live code, build or test claims without evidence. Keep plan, memo, design and test status synchronized. Before publishing substantial changes, report tests and review state. Progress labels must distinguish planned, implemented, verified and blocked.

# Phase 0 expanded foundation and polish (personal offline edition)
Owner decision 2026-12-30: preserve My Melody's full original isolated model, all 119 meshes and 142,214 triangles. No lower-triangle character asset in any settings preset. Only Melody is a playable character; no other characters. The bedroom and character source remain private. Public repository is still design-only pending separate review.

## Software scope
1. Full-detail import with no generated LOD and no viewport LOD selection. Explicit High/Balanced/Battery/custom settings affect render resolution, lighting, shadows, decorative effects and FPS cap. Full geometry in every preset.
2. User-controlled settings, opt-in haptics, reduced motion, sound on/off and independent volume, local diagnostics. Never auto-reduce character geometry, collect external telemetry or request network.
3. Actual living plush: articulated shuffle, short posed sit/idle, breathing, blinking, ears, tap-to-pet response. Wardrobe attachment points prepared (no complete wardrobe editor until Phase 2).
4. Camera orientation transition, reframe, zoom/pan and cutaway dollhouse/top view. Reduced-motion instant transition. Existing bedroom front cutaway retained.
5. A trial with three original movable props (strawberry cushion, honey basket, ribbon stool), free or snapped floor placement, quarter-turn rotation, bounded undo, collision/route validation and stable definitions.
6. Versioned local state including room layout, settings and guided/autonomous mode. Restore on reopen; previous valid snapshot survives a corrupt primary. Bounded parsing and unsupported schema protection. Save by explicit button, safe interaction debounce and background notification (not a full power-loss fsync guarantee).
7. Polished responsive room notebook, settings and edit tools, accessibility labels, modal input isolation and Android Back handling. No fake shop/disabled equipment.
8. Reproducible offline signed ARM64 personal QA export, exact source GLB hash and packed asset comparison, executable automated regression suite, actual render QA.
9. Preserve source + QA evidence privately. Public plans/code must not include personal assets, private APK, credentials or signing keys. Current public Git memo should be updated only after review.

## Proposed physical acceptance (not yet verified)
- Install isolated package alongside the previous QA0; launch with airplane mode, no sign-in. Confirm room and exact My Melody remain visible.
- Switch High/Balanced/Battery and custom controls; all geometry unchanged, compare resolution/shadows and live diagnostics on actual Tecno. Target sustainable 30 FPS, optional 60; no forced quality reduction. Record frame-times and start/end of a 15-minute run; battery/temperature only if accessible without external telemetry.
- Pet Melody, guide her around furniture, switch back to autonomy; orbit, pinch, reframe and switch cameras. Confirm tap vs drag and modal interaction.
- Arrange a prop, rotate, snap, undo, save and exit/reopen. Background, lock/unlock and resume; no unwanted jump or duplicate movement. Optional audio/haptic checks.
- Compatibility now proven through desktop exported engine and web renderer, not Android runtime; actual Mobile/Vulkan comparison optional and separate target-specific acceptance.
- No native-phone FPS, thermal, battery, install, sound or haptic claims until the owner actually tests.

## Next phase
Phase 1 remains the 35+ item polished bedroom creative sandbox, adjustable placement/resize/color/materials, catalog/favorites/stacking, more local save slots, functional furniture, two visual styles. Phase 2 wardrobe/first- and third-person and other art styles remain later. No phase advancement on test-count alone.

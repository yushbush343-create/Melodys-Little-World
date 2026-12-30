# QA2.2 character collection and personal expression

Owner direction (2026-12-30): ten detailed customizable My Melody looks, an extensive expressive animation and clothing collection, and seven iterative improvement waves with six Astra 6.2 Ultra agents. This is an additional character-focused milestone before the cottage phase. The personal game remains offline, with one active My Melody, and uses the authorized original personal model. It is an unofficial personal prototype; no personal model, derived binary, screenshots or APK are to be published.

## Research-driven design decisions

- The [official character profile](https://corporate.sanrio.co.jp/en/business-info/brands/my_melody/index.html) establishes the signature handmade hood, cheerful temperament, baking and favorite almond cake. Preserve recognizable proportions while exploring individually authored collectible silhouettes, textile detail, pastel dyes and bakery, garden, sleep and tea themes. Do not add other Sanrio characters.
- [Animation Mentor's animation principles](https://www.animationmentor.com/blog/tutorial-12-principles-of-animation/) emphasize anticipation, squash/stretch, follow-through, staging, secondary action and timing. Use distinct visible poses and timing curves; ear and ribbon motion follows the primary action, props are connected to the actual live paw/head, and one-shot actions ease in/out.
- [Godot animation blending guidance](https://docs.godotengine.org/en/stable/tutorials/animation/animation_tree.html) documents why a reference/RESET pose is important to avoid stale channels. Our private imported model already uses named articulated pivots and an established procedural movement controller. Retain a captured rest per pivot and apply deterministic design and procedural pose layers, with no cumulative drift.
- [Godot's Camera3D](https://docs.godotengine.org/en/stable/classes/class_camera3d.html) allows one current camera per viewport. A single live camera frames the actual character in the free portion of the touch layout, not a fake portrait or ten copies of the model.
- Favor readable tactile paper surfaces, high-contrast ink labels, visible current choice, logically grouped controls, one-handed edit actions and safe native touch targets. Maintain the earlier sewing-notebook UI language, no extra currency or progression gates.

## Acceptance gates
1. Ten visibly distinct designs; each keeps the original 119 meshes/142,214 original triangles. Original exact restoration; individual shape controls and colors; no LOD or hidden removal. One active look only.
2. Existing wardrobe and saved selection IDs remain intact. New independently dyeable original accessories and full outfits with genuine geometry, fit checks, and visible front/three-quarter poses.
3. At least ten distinct looped idle motions, at least twenty distinct one-shot emotes, multiple moods with expressions, varied movement and an optional jump. Real visible pivot motion, suitable movement constraints, explicit stop, reduced-motion behavior, no compulsory routines.
4. Actual native Character Studio controls, live fitting preview, save/reopen across independent worlds; explicit validation and safe failure rollback; old v2–v4 data readable.
5. Original furniture, colors, painting, stickers, camera modes, wardrobe and offline save behavior must regress cleanly. Build a separately installable personal ARM64 APK only after frozen source and exact extracted payload checks; private screenshots of actual runtime. Physical phone test and thermal/FPS remain distinct gates.

## Implemented capability overview

| Feature | Actual controls |
| --- | --- |
| Ten looks | Original plush and nine named shape, dye and wardrobe ensembles; actual curved ear vertices and matching seam, original full mesh resolution |
| Shape | Seven bounded independent controls: ear length, tilt, floppy ear elevation, face roundness, ribbon size, button eye size and ear curl |
| Wardrobe | 37 total optional pieces across the existing eight slots, including nine distinct full outfits; 35 independent dye roles |
| Idle | Seated, upright standing, sleepy, ear twitch, look around, grooming, shy, daydream, toe tap, tummy breath, cuddling, listening |
| Emotes | Wave, cheer, twirl, giggle, bow, curtsy, heart paws, shy blush, surprise, pout, sniffle, yawn, ear shake, curiosity, stretch, hop, skip, clap, tea sip, berry bite, teddy hug, reading a letter, kiss, ball play |
| Moods | Neutral, happy, sad, excited, curious, shy, sleepy, grumpy, calm |
| Travel | Walk, run, sneak, skip, jump; actual room pathfinding with safe per-segment collision checks |
| UX | Room → Character, Looks/Shape/Wear/Motion, real one-actor preview camera with display platform and light controls; settings and previous routes retained |
| Persistence | Version 5 per-world state; sparse appearance, wardrobe, idle, mood and travel preferences; emotes/jump transient; v2–v4 reads + accessible v1 migration |

A named look selects its coordinated ensemble and six preset dyes. The other base parts and garment dyes are independently customizable; changing a shape does not reload the look or affect dyes. Only one active My Melody, never ten simultaneously resident heroes. All 119 original mesh nodes and 142,214 original triangles remain; garments and temporary held props are add-on geometry. Original geometry restores exactly. No compulsory care meters, paid unlocks, or networking.

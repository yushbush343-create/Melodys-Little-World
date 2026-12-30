# QA2 native personal customization checkpoint

This builds on QA1.1, which the owner requested to polish before starting wardrobe work. The user explicitly requested detail, cuteness and independent part-level color changing. Code/documentation can be public; personal model, binary assets, screenshots, caches, saves, signing keys and personal APK remain private.

- **Wardrobe:** full original 119 meshes / 142,214 triangles retained. Separate material overrides and optional original accessory meshes; each explicit region and equipped slot supports reset and independent colors, validated bounded saved state. Wardrobe uses animated anchors, does not modify the source GLB. Authored hood appliqués are selectable; free-form pattern/sticker editor is not yet implemented.
- **Furniture customization:** 263 actual individually tagged geometric regions across all 40 existing models; exact default vertex/index/normal buffers and stable dimensions, per-instance custom colors, real lamp light/emission color, four base palettes, undo/redo, reset/duplicate, saved style/interactive state.
- **Explore:** true perspective follow modes, optional cozy actions, existing dollhouse/editing. No other character or needs meters. See [camera and cozy interactions](CAMERA-COZY-QA2.md).
- **Styles:** four actual rendering styles, including new anime and miniature-toy finishes; actual preview renders, unchanged hero unless wearer explicitly customizes. See [room style](ROOM-STYLES-PHASE2.md).
- **Local persistence:** version 3 writer, compatible reader for previous v2 worlds, validated optional look fields; [custom appearance QA](CUSTOM-APPEARANCE-QA2.md).
- **Native build:** official Godot 4.8 ARM64, API 24–36, version 0.3.0-qa2 code 6, VIBRATE-only/no Internet; separate install and local storage from older QA builds. Do not uninstall older games if they hold saved worlds.

Physical Android acceptance remains pending. Never infer target phone FPS or thermal performance from host runtime.

## Final verified native release

Frozen private source passed **14,559 assertions** (including new 159-camera/cozy tests), exact extracted signed APK payload passed **14,558 assertions**. Both passed 7,970 simulated movement steps, with zero failures. The raw source GLB SHA check is intentionally source-only; independent package checks verify exact packed imported original hero scene/textures, source GLB hash, unchanged QA1.1 model-derived catalog atlas and all four fresh style previews. Signature V2/V3, 16 KiB alignment, ARM64, launcher, API and VIBRATE-only permissions verified. Production and QA gate input digests were frozen and unchanged across export.

Measured additional software checks: wardrobe 331 (14 choices, seven simultaneously equipped accessories total 13,968 triangles **in addition to** the original full-detail hero); 3,065 catalog-region checks; style 165; camera/cozy 159; appearance save/selection/runtime 142; native UI contracts 6,874. Actual browser rendering showed the new Wardrobe panel and real user-facing swatch changes for the beret and table legs, and four actual material styles. Browser camera captures were made from a private pre-final camera-only snapshot; final stable heading is independently verified in the exact native source and packed camera regression. No live phone FPS, installation or thermal claim.

SHA-256 of private signed APK: 449b54e2dea702a76c18f71b2ef36224675862a2777579cb3aa5cbe7575331b9; 34,824,105 bytes. The personal build is privately retained, not part of this public repository.

# Phase 2.3 — twenty standing-plush model art review

**2026-12-30 — private art assets, not an integrated game release.**

The owner rejected the two prior independent Bakery/Ballet sculptures, supplied a standing plush photo and specified that the same canonical base must underpin all 20 uniquely shaped designs. This supersedes the older art gate, not the expanded plan. Same recognizable broad hood, inset oval face, simple embroidered eyes/nose/smile, flat standing feet, with actual individually authored proportions, ear rails, poses, fitted costume shapes and separate dyes. No compulsory held prop, palette swap counted as a model, private reference photo texture, automatic character LOD or reduction of original geometry. Artwork is private; only documentation is published.

## Exact final model set

| Model | SHA-256 prefix | Triangles | Dyeable surfaces | Removable model-specific slots |
|---|---|---:|---:|---:|
| Storybook Melody | df4bcad2148e | 192,668 | 31 | 2 |
| Almond Bakery | 858592262b83 | 332,352 | 64 | 5 |
| Daisy Meadow | 2704a8bdcc15 | 319,652 | 103 | 4 |
| Moonbeam Lullaby | 911c2f4924cc | 273,414 | 53 | 4 |
| Puddle Explorer | 1a57287bc911 | 279,652 | 48 | 4 |
| Ribbon Ballet | be6091cb0489 | 272,028 | 138 | 4 |
| Tea Garden Host | 11bf541362a6 | 277,744 | 82 | 4 |
| Little Postkeeper | 424da03cc188 | 235,008 | 49 | 3 |
| Snowberry Cozy | 2c8b4ca0d51e | 277,632 | 62 | 7 |
| Blossom Fairy | 946db1fb7af1 | 303,962 | 111 | 5 |
| Cloud Angel | 0c3ffce2323c | 323,462 | 56 | 4 |
| Pocket Witch | e3cc2ffcd113 | 328,284 | 59 | 5 |
| Candy Streetwear | 3fb4a7f08321 | 276,704 | 68 | 5 |
| Pearl Mermaid | 28638feddd28 | 276,204 | 117 | 5 |
| Honeybee Blossom | b34ede6a843d | 258,452 | 77 | 5 |
| Cottage Crafter | 6bbf65246e4f | 293,756 | 82 | 7 |
| Mini Stargazer | 6ca9dd52c7cd | 332,918 | 53 | 5 |
| Rose Princess | d1ae886c392c | 250,948 | 137 | 4 |
| Mushroom Forager | eba0910f4ece | 361,548 | 106 | 5 |
| Origami Dreamer | 093dedbe0a30 | 212,740 | 52 | 5 |

Total 5,679,128 triangles across twenty inventory assets (not simultaneous rendering); 1,548 individually mapped dye surfaces; 92 removable model-specific slot entries, not 92 cross-model wardrobe products. 20 source hashes exactly match the independently validated animated GLB set. Raw GLB audit: zero errors, warnings, degenerate faces or opposed mean-normal conflicts; 19 articulated child/parent links plus common Body and two empty grip markers per asset. No generated LOD. All 190 possible pairs have distinguishable bare and detachable geometry signature sets (per pair each side includes at least 18 unique bare and 6 unique detachable surface signatures), position/index based, not color. Individual standing poses: all 190 different, minimum max normalized limb-axis angular difference 8.48 degrees. Closest conservative binary silhouette threshold: 183/190 bare and 187/190 dressed exceed 15% in at least one shared-scale neutral view; 7 bare and 3 dressed pairs do not. Same-base look deliberately preserves recognizable My Melody proportions; these figures are diagnostics, not a substitute for owner visual acceptance. Canonical photo proportions approximate, not a scan or exact physical replica.

## Actual playback and appearance checks

- 720 rig checks, 1,988 appearance checks, 60,120 independent imported embedded clip checks, total **62,828 checks passed**, zero failed. Six actual authored clips per model: standing neutral first, idle/blink, wave, ear twitch, planted walk, bow. 3,000 native replay timestamps with worst pivot discrepancy 4.06e-7. Embedding preserves original mesh, texture and index data; articulated GLBs are standalone independently testable.
- Genuine dyes and removable slots are tested on model material/mesh entries. Standalone recipe/morph controls are not yet a complete cross-model game wardrobe or all planned body/face controls. Current phone-specific performance, clipping across all future emotes, appearance switching inside QA22B, UI and local-world persistence are open.
- Original private hero archived separately; not present in this release input set, so not independently re-certified in this art pass; no mutation applied. No Android package built or physical-device performance measured. Public implementation still QA2.1, QA22B remains a separate unreleased private checkpoint.

Next: owner visual review of full actual model set, then room integration / wardrobe and animation feature matrix under the approved plan. Full 26+ non-emote animations, 45+ emotes, 120+ wearables, 40+ props, 12+ wings, 10+ halo/headring, 15+ auras, actual in-room menu and all persistence/device gates remain to be completed. Private GLBs, editable Blender files, animation library, screenshots and APKs are excluded from public repository.

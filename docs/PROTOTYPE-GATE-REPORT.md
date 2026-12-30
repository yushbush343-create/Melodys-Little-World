# Phase 2.3 — first model art gate
**2026-12-30 • Prototype review, not a new integrated Android release**

The owner approved the twenty-model character collection plan on public main at `aba2910d997bb3e476a54aedbbd45486a77a6334`. Six GPT-6.2 Astra Ultra agents authored the first two actual private model prototypes (Almond Bakery and Ribbon Ballet) and performed separate rig, appearance contract, rendering, and independent quality review. The remaining eighteen are planned. Original QA22B game source is retained separately, unchanged and unreleased.

| Prototype | Newly authored bare sculpt triangles | Complete outfit + character triangles | Articulated render batches | Individual mapped dye surfaces |
| --- | ---: | ---: | ---: | ---: |
| Almond Bakery | 190,828 | 274,288 | 63 | 73 |
| Ribbon Ballet | 124,486 | 249,424 | 72 | 72 |

The models were newly authored from scratch with materially different body/hood/ear/paw geometry. Their complete costumes include separately detachable physical pieces. Each has a different grounded standing rest pose and explicitly empty hands, rather than a compulsory strawberry. Mesh batching preserved geometry while reducing the number of separate render instances. The precise prior private My Melody GLB still contains its exact 119 meshes and 142,214 triangles, with byte-identical SHA; no original geometry or production code was altered, no character LOD generated.

Actual aligned, no-costume/no-prop grayscale renders (640 × 640, identical world-space orthographic camera and ground) distinguish the bodies at 46.72% front, 52.63% side and 46.72% back silhouette XOR/union, well above the 15% design-review target. This numerical check supports but does not replace the owner's subjective design assessment. Both actual styled figures were reviewed front/side/back. Independent raw GLB audits: zero errors and warnings on both final models. The first versions had local winding and UV defects, harsh limb segmentation and a downturned smile; these were refined and re-audited against the final exact GLBs.

## Actual prototype software proof

- Fresh Godot 4.8 import checks: 1,990 assertions, zero failures; finite normalized geometry/material and UV attributes, named joint structure, exact face counts, no generated mesh LOD, multiple actual pose samples.
- Articulated motion: 71 assertions, zero failures; real neutral, gentle idle, wave, ear twitch, walk and bow, 150 sampled pose matrices per model, grounded foot support, exact neutral restoration and baked 30fps native animation libraries. Base GLBs carry articulated node hierarchies, animation code and libraries live in the separate prototype project, not embedded GLB clips.
- Standalone appearance contract: 222 assertions, zero failures; actual dyeable material surfaces, eight independent bounded model-specific transform controls, four detachable costume slots per model, explicit None prop and validated independent local appearance snapshots; other eighteen IDs remain unavailable/planned.
- Root independent geometry proof: seven checks, all pass; original unchanged, distinct file and geometry signatures, required joints, no forced strawberry, empty grip markers, full-detail complete mesh totals.

These tests verify the **prototype gate**, not the planned complete model collection, all 45+ emotes, 120+ wearables, character integration, autonomy or mobile performance. Joint seams and costume contact should be further refined as appropriate during full rig integration; no physical device benchmark claimed. Personal art files, model outputs, private renders, actual video, signing material and APKs are excluded from public Git.

Next: owner reviews the two prototypes; after the silhouette direction is accepted, expand the other eighteen models and full customization/animation matrix per approved plan. A public planning/QA status document may record the gate without publishing private assets.

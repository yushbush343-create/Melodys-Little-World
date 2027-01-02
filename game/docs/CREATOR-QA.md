# Creator mode QA — v21 Part 1 (WIP)

**2027-01-02 · gpt2 · source snapshot `727a705` · Godot 4.8 stable**

The following results are from the actual game source and its restored private assets. They are not APK certification, Android performance measurements, or a completed v21 release.

## Verified source gates

| Gate | Passed | Coverage |
|---|---:|---|
| Creator matrix | 31,324 / 31,324 | Original Melody and all 60 Collectors; every model builds all 40 sets, activates all 60 photo poses, then returns to its room. Set props must have real meshes. |
| Studio interaction | 3,916 / 3,916 | All 61 models; generated touch events for orbit and pinch, zoom limits, all 11 sitting poses, face framing, and the asynchronous Done/save flow. |
| Updated scripts | 41 / 41 | Inherited and modified GDScripts compiled; each inspected file matches the exact committed bytes at `727a705`. |
| Focused legacy regression | 229 / 229 | Studio exit and real drift (6), room templates (12), camera and original mesh preservation (159), phase-1 room editing (25), world runtime (27). |

All four shards of both all-model gates finished with zero assertion failures or engine/script errors. The release coverage checker required every distinct model identity exactly once; a partial or repeated shard cannot count as a pass.

Other tested Creator features include 870 catalog checks, 452 reduced-motion checks, 278 share-code data checks, 15 share-page interaction checks, and the 60-model Big heart paw-visibility gate. Album checks passed 60/60 headless and 63/63 with the real WebGL compositor; the first decorated image shown after Done matched the saved image across 1,920,000 RGB pixels. These are separate gate counts, not a tally of unique bugs or test cases.

## Actual photo and menu art

- All 60 pose portraits (160 × 160) and 40 set pictures (224 × 168) were rendered by the real Godot game, decoded from native texture resources, inspected and installed with exact byte readback. No generated replacement imagery or blank headless screenshots were used.
- Ten clipped portraits were corrected and re-rendered: Dab, Story time, Superhero, Blast off, For you, Floating off, Nodding off, Picnic wave, Floor sit and Kicking feet. Before/after inspection confirms the whole balloon, book, flower stem, ear tips and seated paws remain inside their crops. The final 60-card edge scan found no flagged pink-detail clipping. The ten native resource regression cases passed, totaling 111 checks.
- Independent projection checks use actual visible mesh vertices and held props, not just camera targets. The old camera failed nine of ten measured cases; the old flower crop also failed the green-stem pixel test. The corrected geometry passed 20/20 checks.
- All 101 sticker images and 30 frame designs were rebuilt from the existing art sources and inspected. Native texture readback passed for 161 resources, including the frame previews.
- Real runtime screenshots validate selected original and Collector poses and album interactions. The numerical 61-model sweep is not visual inspection of all 6,100 individual model-and-pose or model-and-set cases. The sweep does not form every possible pose/set combination.

## Asset and migration restoration (2027-01-02)

- The owner's five archive parts passed exact Drive SHA-256 and internal ZIP CRC checks; 6,429 unique safe authored paths, no duplicates or symlinks. All 6,429 now exist in the candidate source. Every original/Collector GLB and every PNG/font is byte-identical to the supplied archive, while intentionally regenerated/repacked native scenes, previews, import settings and songs are kept separate. The signed 0.3.27 baseline recovered unchanged legacy art without using its runtime scripts. All 5,733 required authored asset paths pass native readback (2,088 play scenes, 2,110 legacy pictures, 1,249 wardrobe, 261 Creator pictures, 25 songs). The 896 differing untouched newer wardrobe resources were independently decoded and matched all mesh/index/material/joint/transform/bound signatures; newer archive bytes were retained, with 493 protected current differences unchanged. A genuinely empty inherited moon charm was rebuilt as a crescent with 1,290 triangles and a real 192×192 Godot icon; expanded art route tests pass 55/55.
- Backup review no longer arms an import until the player explicitly confirms the reviewed token. Compressed/inflated ZIP entries and supported versioned save data are validated; interruption recovery preserves the previous valid save. Actual native migration 66/66, independent album transfer 26/26, old Playground part e 5,244/5,244. Existing QA22B data remains in its original app; GPT2 is a separately signed side-by-side install. Physical Android picker and actual personal save transfer remain owner device checks.
- Private Creator WIP PCK (before final legacy restoration/migration changes) passed 36,624 targeted packed checks, including 31,324 all-model matrix + 3,916 all-model Studio feel. This is an immutable host game data proof, **not an APK** and not proof of the final candidate after these later changes.

## Follow-up full regression findings

- The inherited classic test expected only the original plus nine dresses and skipped wardrobe attachment coverage when the added Photo gown made eleven choices. The corrected exact test requires all 11 outfit IDs, ten base designs, 27 idles and 90 emotes, including the new gown; actual native suite passes 6,279/6,279, 1,287 pose cases and 3,861 samples. The old test failed on the fixed catalog, rather than a runtime geometry regression.
- The inherited motion suite uncovered two real 60Hz paw speed spikes: Say cheese (0.063191 m) and Photobomb (0.050348 m). Adjusted only their approach keys to 1.60 and 1.00 seconds respectively, keeping final targets, pop/blink and full three-second durations. Representative peak decreased to 0.038791 and 0.037702 m. Strict 0.05 m/frame cap retained; actual all-60 Collector regression passed 544/544, 120 clips and 21,720 frame samples. The classic 6,279-check suite also passed after the timing correction. Actual before/after fitted geometry was visually inspected. Prior candidate was stopped before signing because the code changed.

- The exact inherited 668-model furniture test found one actual triangle budget failure: `home_album_table_2` at 13,072 triangles. Only redundant coplanar middle-row indices on 36 tiny petal beams were merged, retaining the original vertex/normal/color buffers, curvature, support metadata and all detail. New count 11,920, global max 11,936 under the unchanged <12,000 furniture cap. Exact 667/668 other geometries unchanged, all 668 metadata hashes unchanged. 6,971 native downward tabletop rays match exactly, and actual before/after render has identical silhouette. Side BVH hit positions vary under 0.62 mm; analytical geometry delta ≤0.147 μm. Final actual source catalog passed 31,822/31,822 (four added invariant checks), Photo art 217/217, original and Collector interaction 148/148 and 154/154 in isolated corrected production. No Melody geometry changed. The candidate was held before signing while this fix was tested.

- Lighting QA inspected all nine homes and 51 rooms across clear/rain/snow and day/night, plus the shared Beach and Festival scenes: 318 distinct actual Godot WebGL2 color cases, 636 pixel checks, 331 actual readbacks including 13 repeated outdoor images. The outdoor duplicates are equivalent color-mode setups, not a claim of 414 separate ordered transitions. The worst white/black counts were 1,014/13 per 30,000 sampled pixels. Sustained Festival rain revealed a real Compatibility renderer instance-buffer corruption affecting both rain capsules and splash spheres. Replaced only those two emitters with initialized bounded MultiMesh instance transforms, preserving counts, physical sizes, original colors, speeds, lifetimes, still mode and shadows off. The other weather particle types remain unchanged. Standalone native geometry/reduced-motion checks passed 249,648/249,648; inherited native weather 1,517/1,517. Actual corrected WebGL2 weather regression passed 1,194/1,194 across seven readbacks including settled Festival rain-night; splash-color pixels fell from 9,724 in the old paused frame to 15 and 17, longest bright horizontal run from 377 to 6 pixels. Both corrected Festival frames and garden/weather captures were visually inspected. This is not physical Android GPU or sustained FPS proof.

## Release gates still open

- Repeat the exact authored-asset audit inside the final signed APK, with its exact current-source bytes; do not carry forward the WIP PCK acceptance.
- Rerun the full inherited gameplay regressions, including all-model seat/move/ride checks, camera/reach and screen-shape checks, randomized play, and complete game/craft rounds.
- Final source and packed weather/Creator gate reruns remain required; physical Android GPU and full legacy gameplay coverage are still open.
- Candidate preset is now 0.3.29-gpt2 (code 35), separate package identity. Export a signed Android build with that identity, verify all required assets, and run the release gates against the **actual exported package**. Source results cannot substitute for packed results.
- Confirm offline launch, save preservation, physical touch, Android clipboard, sound, latency and sustained thermal performance on the owner's phone. Follow [the five-minute phone checklist](CREATOR-PHONE-CHECK.md); it is not a sustained-performance certification.

Part 1 remains unfinished until its release gates pass. Movie and course-builder work belongs to the subsequent roadmap part.

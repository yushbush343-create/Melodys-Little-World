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

## Signed private QA candidate (2027-01-02)

The exact f585baf7 runtime tree (remote gpt2 commit 137c3bd) was exported as the separate Android QA app: package `dev.melodyslittleworld.personal.gpt2`, version 0.3.29-gpt2, code 35, ARM64, 985,375,635 bytes. APK SHA-256 `73b3e0f8adde92e950b2b7498bd5eb5c97e0925e22b74e38fd9a7c0ccc976e3b`. Official v2/v3 signature verification, alignment, offline permission restrictions, launch manifest, and 5,733 authored assets passed. The new signing identity preserves the original QA22B app and does not reuse its signing key. The candidate was delivered privately in two verified-size parts; no APK, character archives, signing material, or player data were published to Git.

| Exact gate | Frozen source | Actual signed APK data |
| --- | ---: | ---: |
| 18 Creator scopes, all 61 identity-specific matrix/feel cases | 286,816/286,816 | 286,816/286,816 |
| Catalog, 668 actual furniture geometries | 31,822/31,822 | 31,822/31,822 |
| Inherited weather part c | 4,637/4,637 | 4,637/4,637 |

Independent packed album and migrated-backup checks passed 86/86. All 6,810 ZIP names/flags were exact, no duplicates, unsafe paths, symlinks or personal save/gallery data. All 6,712 extracted runtime files matched the actual signed archive bytes; 6,710 declared game payload digests and 6,076 source-bound resource SHA-256 values passed. Info-ZIP 6.00 misdecoded legitimate Unicode local names despite identical raw bytes and UTF-8 flags; the actual packed tests used one strict Python CRC/SHA/path-validated extraction of this exact APK, not a regenerated PCK. Physical phone launch/FPS/thermal/touch and the broad inherited world sweep are still outstanding. This is a targeted private QA build, not a completed production release.

Three inherited legacy cases remain red in this signed candidate: q/r craft reveal (29/13 Material RID diagnostics despite all 3,056 checks passing in each case), and s market queue timing (3,690 checks, one failure, plus teardown leaks). All reproduced on the original 7ec9f22 pre-gpt2 code with the same authorized assets. Distinct private red-to-green fixes are being tested against the next revision; do not credit those changes retroactively to the private QA APK.

## Next-source inherited craft and market fixes

The signed QA candidate remains immutable. In this later source revision, we retain only outgoing per-instance dyed material references for two process-frame boundaries, without delaying the UI or caching shared mutable materials. All 100 exact authored product transitions reproduced 78 diagnostics before the fix; the new strict gate is 700/700, validates correct immediate swatch colors, one exit handler, resource lifetime and eventual release. Exact combined q/r pass 3,056/3,056 each with zero diagnostics. Secret Pot now chooses the empty/single-food fallback before constructing redundant controls. The s test waits for the actual asynchronous three-guest queue with a bounded real-time deadline, checks actual ingredient geometry and frees temporary nodes; added zero/one-food orphan assertions. The corrected actual s passes 3,694/3,694 without errors or teardown leaks. The eight fresh combined native suites passed 11,215/11,215 (lifetime, q, r, s, album, share data, photo art, Collector #21). These source-only fixes are not included in the delivered 0.3.29 APK.

- The host packed gate now uses a strict Python ZIP extractor instead of Info-ZIP. It validates raw Unicode name/flag agreement, CRC for every entry, bounded metadata and inflated bytes, safe unique paths, and atomic single-tree publication. 35/35 host tests passed, including a DOS-made zipaligned UTF-8 fixture that reproduced Info-ZIP failure. The exact signed QA APK read-only audit verified all 6,810 entries/6,712 game files/208 UTF-8 names; APK SHA and size unchanged. This is test tooling only.

- The later native Playground A gate exposed a deliberately malformed JPEG reaching the native decoder. Photo import now rejects zero/negative JPEG/PNG header dimensions before decode and checks each dimension before multiplying, preserving existing error messages, crop/orientation and valid JPG/PNG/WebP paths. Standalone preflight 11/11, unchanged full A 3,223/3,223, album 60, share 278 and Photo art 217: 3,789/3,789 fresh combined native checks, no warnings or errors. This source-only fix is not in the already delivered QA APK.

- Clinic guest loading leaked one threaded loader token per abandoned asynchronous guest request. Full legacy D had 58 zero-reference ObjectDB warnings, isolated to clinic, not waters/naps; 58 still-registered guest paths matched those warnings. The real clinic fast-close and manual arrival bypass were reproduced. Brew now balances only its own successful request, leaves another caller's same-path token intact, and drains an abandoned request on process frames without blocking Back. Actual fresh focused 11/11, full D 7,575/7,575, B 5,776/5,776, C 3,487/3,487, all zero warnings/errors. A shortened synthetic clinic-only fixture that quits immediately can still terminate before a pending async callback; full D and real close while the app continues are clean. Combined photo/Brew nine fresh suites passed 20,638/20,638. These are later source improvements, not a retroactive claim for the delivered 0.3.29 QA APK.

## Release gates still open

- Repeat the exact signed-package gates for the next changed runtime revision; the above QA candidate is an immutable verified artifact.
- Rerun the full inherited gameplay regressions, including all-model seat/move/ride checks, camera/reach and screen-shape checks, randomized play, and complete game/craft rounds.
- Final source and packed weather/Creator gate reruns remain required; physical Android GPU and full legacy gameplay coverage are still open.
- Any subsequent signed build must retain the separate GPT2 package identity and use the same signing identity, an incremented version code and repeat actual exported-package QA. Source results cannot substitute for packed results.
- Confirm offline launch, save preservation, physical touch, Android clipboard, sound, latency and sustained thermal performance on the owner's phone. Follow [the five-minute phone checklist](CREATOR-PHONE-CHECK.md); it is not a sustained-performance certification.

Part 1 remains unfinished until its release gates pass. Movie and course-builder work belongs to the subsequent roadmap part.

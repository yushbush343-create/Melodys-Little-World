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

## Release gates still open

- Complete restoration and audit of the older authored furniture, wardrobe, room scenes and menu pictures; check that no required resources are silently missing or substituted.
- Rerun the full inherited gameplay regressions, including all-model seat/move/ride checks, camera/reach and screen-shape checks, randomized play, and complete game/craft rounds.
- Inspect all remaining new/changed art on a real rendering backend and complete the room/weather lighting gate.
- Export a signed Android build with the correct installation identity, verify all required assets, and run the release gates against the **actual exported package**. Source results cannot substitute for packed results.
- Confirm offline launch, save preservation, physical touch, Android clipboard, sound, latency and sustained thermal performance on the owner's phone. Follow [the five-minute phone checklist](CREATOR-PHONE-CHECK.md); it is not a sustained-performance certification.

Part 1 remains unfinished until its release gates pass. Movie and course-builder work belongs to the subsequent roadmap part.

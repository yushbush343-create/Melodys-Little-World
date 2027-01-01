# Historical My Melody personal QA0 build (pre-QA0.1)

**Scope.** Private, offline Android prototype. The assertions below were run in Godot 4.8.stable.official.6b1d9928d on the host. Synthetic screen events enter the actual game viewport and GUI dispatch; this is not a physical touchscreen, installation, thermal, or frame-rate test.

## What was checked

- **Identity:** the recovered, approved Sculta V4 GLB SHA-256 is `da5ea0d42b23b13b4d02260bd9d6094d997fcce0e1ad93a2ecb059060659994a`. A separate Python walker compared the private asset with only the original `My_Melody` subtree. The isolated asset has one root and 154 of the source's 432 nodes. All 119 meshes, node order, authored transforms, primitive attributes, and index bytes matched. No unreachable node or stray mesh remained. No companion or cottage was imported with her. This does not imply the surrounding bedroom was extracted from the cottage: it is the prior game's Strawberry Notions room.
- **Startup:** the full room, native HUD, active orthographic camera and one V4 actor mounted successfully. All 119 visible character mesh instances are under one controller. The updated HUD says “Walk with Melody” and then “Let Melody wander”.
- **Camera:** 9.2 dollhouse size; 10.6 overhead; unknown view rejected; both zoom bounds and both orbit bounds; pan bounds; reset; round-trip ground picking from three known world points.
- **Input:** native button press via real viewport dispatch toggled guided mode without starting a world gesture. Tested primary touch down, movement below drag threshold, orbit drag/release, two-finger pinch/pan, gesture cancellation and interrupted focus without accidental walking.
- **Character:** stayed in place when guided but given no input. A floor tap moved her from (0.77, 0.045, 0.67) to within 0.02 m of the picked point. Targets inside the bed, beyond the room and with invalid coordinates were rejected. Returning control to Melody produced a 2.90 m autonomous excursion. Head and ear pivots moved while idle and the embroidered eye compressed to about 10% of its open height.
- **Measurements:** 52 integrated assertions passed; 4,970 deterministic 1/60-second simulation steps. The same 52 passed independently against the extracted game payload from the 34,233,453-byte personal APK (SHA-256 `617c7598efa07397bbc4b71d06be21a043241256fea29e4e4651c9eae92005fe`). These are state/geometry checks, not GPU performance measurements.

## Re-run

1. `tests/run-personal.sh`: import and run the full source project, reject logged script errors and require a measured pass marker.
2. `python3 tests/check_figure.py /path/to/My-Melody-V4.glb assets/local/my_melody.glb`: compare with the original private source.
3. `scripts/check-packed-game.sh /path/to/Personal-QA0.apk tests/test_personal.gd`: run against the APK's own unpacked Android game payload using the desktop engine. This does not run the Android OS.
4. On the Tecno Spark 10 Pro, check that the brow, hood, ears and little yellow nose are clear in both views; use Walk with Melody, tap the rug, pinch and orbit; background/resume during a gesture; return to wandering; confirm no extra cast. Actual on-device graphics, touch feel and FPS remain unverified.

## Signed Android QA artifact
- Package: `dev.melodyslittleworld.personal.qa0` (version 0.1.1-qa0, code 2), ARM64 only, min API 24, target API 36.
- APK: 34,233,453 bytes; SHA-256 `617c7598efa07397bbc4b71d06be21a043241256fea29e4e4651c9eae92005fe`. Local QA signer certificate SHA-256 `b99141531cf2480f358329c36aa9158967f5c77af34387bb15b9f6b764f4b4c2`.
- Signed v2/v3; verified launcher, GL Compatibility declaration, ZIP integrity and 16 KiB alignment, no Android permissions, engine/Android notices and both fonts' licenses.
- Exact imported My Melody scene and both embedded texture payloads in APK matched the frozen source cache byte for byte. The desktop engine exercised the *extracted APK payload*: 52 integrated checks, 250 HUD checks and 3,000 room path frames plus 4,970 full-scene simulation steps, zero failures. No second character.
- 213,348 source triangles (142,214 character + restored room/prop 71,134) is above the initial lightweight geometry target. Actual performance must be checked on the user's Tecno. The exact original character is supplied in this build; lower-detail optional mobile LOD is separate and not shipped.

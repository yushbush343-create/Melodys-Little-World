# Expanded Phase 0 — software QA and Android package
Date 2026-12-30; six GPT-6.2 Astra High agents plus root integration. Actual personal project, no private assets published.

## Frozen build
Signed Android ARM64 app package `dev.melodyslittleworld.personal.qa01`, version `0.1.2-qa0`, version code 3, minimum SDK 24, target 36. New isolated package preserves the older QA0 installation. Godot 4.8 stable official `6b1d9928d`, Compatibility GL. No network or dangerous permission; only normal Android VIBRATE permission for optional default-off haptics.

APK: `Melodys-Little-World-Personal-QA01.apk` (33,318,167 bytes), SHA-256 `7bdf39c4305ecea2bf46e1fa874534ebd8b5e10c9a1921f1fff0db33619c0489`. Verified v2/v3 signed, 16 KiB alignment, launcher/manifest/ARM64, all licenses, five WAV streams, boot splash, source and packaged assets. QA signing certificate SHA-256 `4b827b95b86ae2afc00362a042571705ce10b7492aa50b4b5efd184cfacb9d86`. Signing materials deliberately excluded from source archive.

Exact private original hero GLB SHA256 `e10aedf575db12a1ff6b420532fd8ce97846dc2e524f9cd50cc40057983dbb0a` unchanged. Scene/texture bytes in Android pack match frozen imported source. Character-only count 119 meshes and 142,214 triangles under every selectable graphics preset. Import does not generate lower-detail meshes; viewport mesh LOD disabled. The 12 original room meshes + actor = 131 meshes/213,348 triangles before optional effects/trial props. Three lazily spawned trial props add 25 mesh nodes and 5,856 source triangles (excluding temporary selection border).

## Executed checks
All tests ran against frozen source AND exact extracted APK game payload with matching host Godot. Each run is 2,215 counted assertions, zero failures, plus 7,970 legacy simulated movement steps (4,970 full-game, 3,000 room path). This is not physical Android testing or a phone benchmark.

| Test | Source | Packed |
| --- | ---: | ---: |
| Phase 0 integration, settings, frame cap, audio, exact geometry, camera and lifecycle | 33/33 | 33/33 |
| Character motion, pet, six attachment anchors and obstacle update | 44/44 | 44/44 |
| Three props, selection, snap, rotation, undo, bounds and nav | 68/68 | 68/68 |
| Save schema, crash/corruption recovery, bounds and read/write | 41/41 | 41/41 |
| Actual touch-driven room interaction, save/reload/restart | 38/38 | 38/38 |
| Graphics rendering options, unchanged hero across all presets, counters | 50/50 | 50/50 |
| Original personal game regression | 52/52 | 52/52 |
| HUD raw touchscreen dispatch and five landscape sizes | 244/244 | 244/244 |
| Room notebook/settings raw touch and five landscape sizes | 1645/1645 | 1645/1645 |

Root and agent QA found and fixed: stale AStar occupancy after prop layout clear; edit toolbar intercepting overhead cushion taps; headless dummy audio cleanup leak; modal gesture leakage and input capture; packed graphics test now measures exact imported model rather than falsely claiming raw GLB bytes present in APK.

## Actual graphical check
An exported build of this integration was loaded from a private loopback HTTP host into Chromium WebGL 2. The measured wall region changed 75.714% of pixels when custom 65% 3D resolution was selected, while selected title/Details UI regions were byte-identical. This validates the actual rendering setting, not simply the config value. Compared High → custom 65% → Battery → High. Browser console contained zero errors, warnings, failed requests and page errors in that session. The visual agent also created separate captures of the final frozen source. No publicly hosted game. User's Android GPU behavior and audio/haptic/thermal results remain unverified.

## Physical test
Install only the signed personal APK, retain older QA0. Launch offline and try Room → Settings → High, Battery and custom, then Arrange room and guidance. Pet Melody, switch camera and save/reopen. Run a 15-minute steady session with optional diagnostic panel if desired. User's real device install/performance and renderer comparison remain pending; no invented benchmark.

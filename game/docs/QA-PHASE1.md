# Phase 1 — verified software QA1 milestone

Native ARM64 Android QA build created with Godot 4.8 stable official 6b1d9928d. Private version 0.2.0-qa1 code 4, minimum Android API 24, target 36, GL Compatibility renderer. Original 119 My Melody meshes / 142,214 triangles remain unchanged across graphics quality and both room styles; no character LOD generation or substitution. Only normal optional VIBRATE permission, no Internet. The personalized APK and local asset bundle are not public.

## Results
Frozen private project **5,314 assertions passed**; exact extracted Android game payload **5,314 assertions passed**, plus 7,970 legacy movement simulation steps per run, zero failures. Host Godot executed real gameplay and resource logic with isolated user data; this is not physical Android testing.

| Suite | Source | APK payload |
| --- | ---: | ---: |
| Integrated Phase 1 | 25/25 | 25/25 |
| World runtime (touch, load/rollback/migration/reopen) | 27/27 | 27/27 |
| World save/schema/recovery | 72/72 | 72/72 |
| Room templates and collision | 12/12 | 12/12 |
| Room styles, exact hero materials and geometry | 36/36 | 36/36 |
| Sandbox placement/support/group/undo and 100 actual items | 77/77 | 77/77 |
| Original catalog geometry/variants/interaction | 1906/1906 | 1906/1906 |
| Legacy character motion and nav | 44/44 | 44/44 |
| Legacy trial placement component | 68/68 | 68/68 |
| Legacy save decoder | 41/41 | 41/41 |
| Graphics quality and full-detail geometry | 50/50 | 50/50 |
| Original personal input/gameplay | 52/52 | 52/52 |
| HUD responsive touch | 244/244 | 244/244 |
| Room notebook/menu regression | 1750/1750 | 1750/1750 |
| Phase 1 catalog/worlds/tools/style panel | 910/910 | 910/910 |

Verified all 40 distinct catalog models; 84,064 summed base prop triangles, maximum single model 6,912. Actual 100 editable items instantiated in blank room (100 actual mesh nodes); tested desktop/host, not a phone performance benchmark. Current technical capacity 256 editable objects per room; no purchase/unlock gates. Four palette options, two visual styles, original lamp/drawer state, touch pick and supports, geometry bounds and per-instance persistence validated.

Actual exported browser runtime (private loopback, Chromium WebGL2): real world creation, blank shell, catalog (40 of 40), actual placement of Ribbon stool, actual clay/plush changes, real 40-item render atlas and style preview crops. Earlier complete integrated browser sequence had no errors/failed requests. Final frozen captures confirm the usable catalog thumbnails and corrected world controls. No public deployment.

Two old Phase 0 singleton-integration/runtime-save test files are retained as historical, superseded by actual Phase 1 multi-world integration/runtime tests. All other listed compatible legacy regressions passed.

## Acceptance still pending
Physical Android installation/airplane-mode runtime, touch, sound, vibration, actual FPS, RAM and sustained thermal behavior. Install separately from prior QA packages, test both blank/furnished bedroom templates, place catalog furnishings on floor/table/wall, edit, group, undo, toggle lamp/drawer, save two worlds, rename and switch, force-close/reopen, pet Melody. Check graphic and visual style switches. Do not infer mobile performance from host assertions or software renderer.

Public source is code/documentation only and requires the owner's authorized local assets; never publish personal model, texture bundle, APK, signing keys, or private saves.

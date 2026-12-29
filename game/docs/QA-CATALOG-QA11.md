# QA1.1 catalog geometry and stored-world regression

Independent comparison against the archived verified QA1 private source (catalog measured in isolated Godot 4.8 project before any new model edits).

| Geometry statistic | QA1 | QA1.1 final |
|---|---:|---:|
| Stable catalog SKUs | 40 | 40 |
| Changed authored vertex signatures | — | 40/40 |
| Source triangles, one instance each | 84,064 | 187,002 |
| Source vertices, one instance each | 57,237 | 147,972 |
| Max triangles per model | 6,912 | 11,928 |
| Zero-area triangles | 5,472 | 0 |
| Incorrectly oriented triangle/normal alignments | 0 | 0 |
| Nonfinite attributes or non-unit normals | 0 | 0 |
| 100 warm nodes: mesh instances / unique mesh resources | 111 / 44 | 111 / 44 |

Measured 100 warm catalog node creation approximately 3 ms QA1 vs 6 ms on the final QA1.1 host (24 ms in earlier pre-final audit). Single headless process and approximate timing only; not Android rendering FPS, GPU throughput, thermal, or memory evidence. The design has about 2.22× the source triangle count; this is a deliberate detail increase bounded to the existing ≤2 mesh nodes and <12,000 triangles per model. The existing placement regression further commits 100 actual valid small catalog items into room geometry.

`tests/test_catalog_qa11.gd` **1,380/1,380 source assertions** passed. All original placement metadata (footprint, origin, height, mount, usable support size/height/offset, interactive and navigation flags) preserved. Independent vertex/index hashes distinguish geometry changes from palette-only changes or zero-area removal. Every vertex fits the unchanged declared bounds, model bottoms grounded; all vertex/index/color/normal arrays valid with correct normal orientation. All four variants × two styles preserve shape and maintain bounds; maximum actual support-plane deviation is constrained by 9 downward rays across each central usable polygon to 5 mm for flat supporting furniture, 16 mm for the existing upholstered bench's seams. QA1's tea table had a measured 7.47 mm support gap; QA1.1 passes the tighter 5 mm limit. Open drawers remain inside unchanged collision envelope. Lamps illuminate actual light nodes; style changes preserve their on state. The original My Melody GLB file SHA-256 remains `e10aedf575db12a1ff6b420532fd8ce97846dc2e524f9cd50cc40057983dbb0a`; the imported scene's exact 119 meshes / 142,214 triangles are checked in separate character regression. Original GLB source bytes are not available in an Android import-remapped payload; that one source hash assertion is deliberately separate from packed import verification.

During QA, teapot spout lip had 22 incorrect triangle/normal alignments concentrated at the overly tight backward-facing sweep turn; the material/model agent fixed its centerline, and final audit confirms zero. The global catalog batch builder also filters zero-area shared primitive triangles, reducing the 5,472 original artifacts to zero without touching the character model. The final visual pass also adjusted three hatbox/caddy surfaces to eliminate overlaps and supported two lamp finials. The final independent geometry audit passed all 1,380 checks again. No threshold was relaxed to pass the final build.

`tests/test_catalog_saved_qa11.gd` **33/33 source assertions** passed. Actual world initialized from QA1-compatible stored dresser/lamp transforms and palette selections: open dresser, lit lamp stacked on dresser's declared support surface, style changes plush to clay, save, destroy and reopen full main scene all preserve true visible properties and stored state. Isolated fresh XDG_DATA_HOME required. No user save modifications.

Run with matching native Godot and a separate empty per-test XDG config/cache/data. Require zero exit status, no engine/script errors and `QA11_CATALOG_RESULT checks=1380 failed=0` (source) / positive check count and zero failures for packed resource remap; `QA11_SAVED_RESULT checks=33 failed=0`. Package should still pass the prior Phase 1 full suite. Physical Tecno Spark 10 Pro QA1.1 installation, frame performance, visual clarity and touch remain owner acceptance tasks; prior QA1 phone confirmation is not this build's benchmark.

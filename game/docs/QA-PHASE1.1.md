# QA1.1 — furnishing detail and usability

Owner reported QA1 running on the actual phone and requested more detailed, cuter furnishings. QA1.1 reauthors all 40 original catalog meshes with the same IDs, footprints, support planes and per-instance save fields. Original full-detail My Melody remains the only character; her imported 119 meshes and 142,214 triangles remain unchanged. The original furnished template stays available; editable catalog items in both templates use the remodeled models.

- Original geometry: 187,002 total base triangles across 40 designs (84,064 QA1), at most 11,928 per item, no degenerate/reversed/invalid triangles. Cached meshes retain the previous per-item draw-node count. Host 100-item actual placement regression is not a device benchmark.
- Art and UX: carved/scalloped furniture, petal headboards and layered upholstery, embroidered textiles, woven wicker, sealed stationery, ceramic shapes and fluted shades, richer plants and wall decor. Four pastel palettes remain selectable. Actual regenerated 40-cell atlas from Godot meshes; wider catalog has larger sewn swatches, item size and mount metadata, explicit favorites, contextual tools and selection feedback.
- New independent tests: 1,380 source catalog assertions (1,379 packed, because raw GLB is remapped and absent in APK) and 33 saved-upgrade runtime checks. Exact source GLB SHA and packed imported hero scene/textures are separately verified.
- Native private Android package: dev.melodyslittleworld.personal.qa11, v0.2.1-qa11 code 5, Godot 4.8 stable ARM64, API 24–36. No Internet permission, normal VIBRATE only; signed, aligned and verified. Previous QA1 and QA1.1 can coexist; do not uninstall older installs if they have saved worlds. QA packages do not automatically share saves.
- The private model, original binary assets, screenshots and personal signed build are deliberately excluded from public Git. No cloud provider charges or GitHub Actions build.

See [catalog audit](QA-CATALOG-QA11.md), [design](DESIGN-QA1.1.md), [catalog art provenance](CATALOG-ASSETS.md), [prior QA1](QA-PHASE1.md) and [Android build instructions](ANDROID-BUILD.md).

## Verified release checkpoint

Frozen source passed **8,337 assertions**; exact extracted native Android payload passed **8,336 assertions** (the single source-only SHA check is replaced by independent imported-resource equality). Both passed 7,970 movement simulation steps, zero failures. Signature, 16 KiB alignment, APK integrity, launcher, API/ABI, exact imported hero/atlas/material-preview bytes and production input snapshot all passed. Source and APK used the declared full-detail character, no decimation or new character.

The owner confirmed the older QA1 works, not QA1.1. Real QA1.1 phone installation, placement and sustained FPS/memory/thermal acceptance remain unmeasured.

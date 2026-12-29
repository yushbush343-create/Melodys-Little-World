# Development memo

## 2026-12-30 — Current decisions (supersedes initial design)

Melody's Little World is a native Android, fully offline creative sandbox: unlimited creative items and local saves within available storage, no currency/time gates, selectable room/house templates, four planned camera modes and four visual styles. The personal game now features **My Melody only**, not other animal characters. Her original full-detail personal model must be retained in every graphics preset: all 119 meshes and 142,214 triangles. Do not substitute a reduced-triangle character or let automatic LOD alter the character. Optimize optional rendering settings instead: resolution, FPS cap, lighting, shadows, and effects. Any prior multi-character or automatic character-LOD proposals in the initial design, art or technical documents are superseded by this memo and the current roadmap.

### Phase 0.1 private software milestone

Godot 4.8 stable, GDScript, GL Compatibility, native ARM64 Android export. A signed 33.3 MB personal QA package was built and privately delivered. At the Phase 0.1 milestone the public repository was documentation-only; no private model, APK, source, textures, signing material, credentials or asset download links have been published. The personal model is not official or endorsed by Sanrio.

Implemented a bedroom with My Melody, autonomous movement and guided floor navigation, breathing/blinking/ear animation, pet response and six wardrobe anchors; smooth dollhouse/top-down camera transitions; High/Balanced/Battery/custom controls and local diagnostics; a three-prop placement trial with grid/free placement, rotation, collision-aware navigation and undo; versioned local save/load, backup recovery and Android lifecycle handling; original non-musical sound effects and optional haptics; responsive pastel notebook UI and a boot splash.

Verification on 2026-12-30: all **2,215 counted assertions** and **7,970 legacy simulation steps** passed on each of the frozen private source project and actual extracted Android game payload. Exact imported character scene and textures were checked against the frozen source. Actual exported WebGL rendering verified 3D resolution reduction without reducing 2D UI resolution, and final 1280 × 720 captures were taken with no browser errors. Native APK signature, ABI, alignment and offline manifest verified. Physical phone installation, touch, sound, FPS, memory, thermal and renderer comparison are **not verified**; the device gate remains open.

Then planned: Phase 1 polished bedroom sandbox, expanded placement/organization, materials, multiple saves and interactive furniture. Phase 2 will add Melody's outfits/accessories, other camera modes and visual styles; no other characters. Preserve the prior private QA builds and source.

### Development practice

Read this memo and the roadmap before changes. Test each changed commit, fix regressions and report actual evidence; document device-only checks separately. The owner's shorthand "+" means continue with six GPT-6.2 Astra agents at high reasoning effort (up to seven waves when appropriate; stop earlier when verified); do not switch models or effort during a run. Use the requested design and QA plugins when available. Public pushes require review of scope; private character assets and private builds stay private. This docs-only update is approved by the owner.

## 2026-12-30 — Phase 1 / QA1 software milestone

Owner expressly approved storing public code and docs while keeping the personal Melody model private. The approved game source is under game/. Personal asset pack, APK, screenshots, saved worlds, signing materials, keys and caches are excluded. Public source uses authorized local resources; never substitute another character or download copyrighted character assets. See game/docs/LOCAL-ASSETS.md.

Implemented 40 distinct original procedural 3D catalog items, actual thumbnail previews, searchable categories/favorites, blank/furnished bedroom templates, 4 palette variants and clay/plush styles, editable placement with snap, surface/wall supports, rotation, resize, duplication/removal, grouping and undo/redo, lamp/drawer interactions, independent local worlds with recovery and migration of accessible v1 saves, and updated touch UI. All 40 catalog items fully unlocked; technical room safety capacity 256. Original My Melody remains the only playable character, all 119 meshes and 142,214 triangles and original materials preserved in all graphics presets and room styles.

Actual software verification: 100-item layout stress on host, 5,314 counted assertions and 7,970 legacy simulated movement steps passed on each of frozen source and exact extracted Android game payload. Real exported WebGL world creation, catalog, item placement and style changes checked. No claimed physical-device FPS or installation, because actual Android acceptance remains open. Next Phase 2: Melody wardrobe, first-person/third-person camera modes, optional cozy life interactions and remaining visual styles. Read current memo, test changes and preserve private assets.

## 2026-12-30 — QA1.1 furniture and interface refinement

The owner reported QA1 works on his phone and asked for a more detailed, cuter furnishing catalog. The six-agent refinement reauthored all 40 original catalog models, keeping stable IDs, precise placement and support data and saved lamp/drawer behavior. New geometry totals 187,002 base triangles across the entire library, maximum 11,928 per model, no degenerate/reversed/invalid faces. The original full-detail personal Melody is unchanged. The actual regenerated atlas and larger scrapbook item swatches are included in the private test build; public source retains text-only geometry generation, UI code and documentation.

Frozen private source passed 8,337 assertions and the exact extracted signed Android payload passed 8,336 (raw-source GLB SHA is checked separately from imported resource equality); both passed 7,970 simulated movement steps. The owner confirmed the prior build only, so QA1.1 physical-device checks and sustained performance remain unmeasured. QA11 is a separate Android install, no Internet permission. Next Phase 2 remains wardrobe, camera, styles and optional cozy interactions. No model/binary assets, personal APK, private screenshots, saves or signing material may enter public Git.

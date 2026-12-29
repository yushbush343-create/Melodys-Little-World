# Development memo

## 2026-12-30 — Current decisions (supersedes initial design)

Melody's Little World is a native Android, fully offline creative sandbox: unlimited creative items and local saves within available storage, no currency/time gates, selectable room/house templates, four planned camera modes and four visual styles. The personal game now features **My Melody only**, not other animal characters. Her original full-detail personal model must be retained in every graphics preset: all 119 meshes and 142,214 triangles. Do not substitute a reduced-triangle character or let automatic LOD alter the character. Optimize optional rendering settings instead: resolution, FPS cap, lighting, shadows, and effects. Any prior multi-character or automatic character-LOD proposals in the initial design, art or technical documents are superseded by this memo and the current roadmap.

### Phase 0.1 private software milestone

Godot 4.8 stable, GDScript, GL Compatibility, native ARM64 Android export. A signed 33.3 MB personal QA package was built and privately delivered. The public repository remains documentation-only; no private model, APK, source, textures, signing material, credentials or asset download links have been published. The personal model is not official or endorsed by Sanrio.

Implemented a bedroom with My Melody, autonomous movement and guided floor navigation, breathing/blinking/ear animation, pet response and six wardrobe anchors; smooth dollhouse/top-down camera transitions; High/Balanced/Battery/custom controls and local diagnostics; a three-prop placement trial with grid/free placement, rotation, collision-aware navigation and undo; versioned local save/load, backup recovery and Android lifecycle handling; original non-musical sound effects and optional haptics; responsive pastel notebook UI and a boot splash.

Verification on 2026-12-30: all **2,215 counted assertions** and **7,970 legacy simulation steps** passed on each of the frozen private source project and actual extracted Android game payload. Exact imported character scene and textures were checked against the frozen source. Actual exported WebGL rendering verified 3D resolution reduction without reducing 2D UI resolution, and final 1280 × 720 captures were taken with no browser errors. Native APK signature, ABI, alignment and offline manifest verified. Physical phone installation, touch, sound, FPS, memory, thermal and renderer comparison are **not verified**; the device gate remains open.

Next: Phase 1 polished bedroom sandbox, 35+ catalog items, expanded placement/organization, materials, multiple save slots and working furniture. Phase 2 will add Melody's outfits/accessories, other camera modes and visual styles; no other characters. Preserve the prior private QA builds and source.

### Development practice

Read this memo and the roadmap before changes. Test each changed commit, fix regressions and report actual evidence; document device-only checks separately. The owner's shorthand "+" means continue with six GPT-6.2 Astra agents at high reasoning effort (up to seven waves when appropriate; stop earlier when verified); do not switch models or effort during a run. Use the requested design and QA plugins when available. Public pushes require review of scope; private character assets and private builds stay private. This docs-only update is approved by the owner.

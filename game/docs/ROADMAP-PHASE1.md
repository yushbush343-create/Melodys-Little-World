# Phase 1 — polished bedroom sandbox (QA1)

## Owner decisions
- Native Android, fully offline, no account, payment, unlocking gates or advertising; My Melody is the sole character.
- Preserve 119 original meshes / 142,214 triangles at every graphics level and room style. No reduced-detail hero substitution.
- Public GitHub repository receives code and documentation only. The private character model, related binary assets, APK, signing material and private asset bundle are never published.
- Two starting bedroom templates (existing furnished miniature and blank shell). Original fixed decoration is retained in furnished template; blank uses the same shell (floor, cutaway walls, window) with static furniture hidden so the owner can freely design it using catalog items. More templates/house layout are later.

## Software scope
- 40 actual distinct original catalog objects: furniture, textiles, storage, lighting, small decor, plants and wall decoration. Search/category filtering, favorites, full free access; no currency or locks. Current technical validated room capacity 256 editable items, independent of storage-limited world count.
- Stable item and instance IDs, geometry-backed picking, free/grid/surface snap with adjustable increments, rotate, uniform resize, duplicate/remove, group and ungroup, undo/redo, safe support relationships and carried children, wall mounts, tabletop and shelf stacking; collision validation and Melody navigation safety.
- Four appearance variants per item, soft plush and clay miniature room/catalog styles. These are visual options, separate from graphic-quality presets. Melody's original materials and geometry remain intact.
- Genuine lamp on/off emission/light and drawer opening/closing states, persisted in local snapshots. Tap in play or use edit controls.
- Multiple local worlds identified by stable IDs, own layout, template, style, favorites, settings and control mode. Create, rename, select, save and load; safe atomic/backup recovery with bounded validation. Older accessible v1 data supported (no automatic migration across separately installed QA Android packages).
- Responsive notebook/collapsible tools/catalog/search/filter and world management, touch gestural camera, explicit editing and autonomous/direct control separation.
- 100 actual item stress fixture in blank bedroom; no physical benchmark inference. Full software and native package structural QA, actual exported screen captures.

## Follow-on
Physical Android installation, airplane mode, sustained FPS/memory/thermal, touch and haptics/audio acceptance remain open. Phase 2: full My Melody wardrobe, first/third person, expanded optional life interactions and remaining visual styles. Phase 3: room templates beyond the two bedroom starts, connecting rooms, walls/floors and full house layout.

## QA1.1 polish checkpoint

Owner confirmed QA1 runs on his phone; verify all QA1.1 physical controls and sustained performance separately. The requested 40-item model and UI polish is a refinement before Phase 2, not a wardrobe milestone. See DESIGN-QA1.1.md and QA-CATALOG-QA11.md.

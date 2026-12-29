# Melody's Little World — game design v0.1
Status: Phase 1 private software prototype implemented; remaining phases planned. Latest scope recorded 2026-12-30.

## Fantasy and pillars
A cozy offline 3D digital dollhouse: freely design your own adorable rooms, organize items, customize the room and My Melody, and watch your world come to life.
- Creative freedom: every catalog item is unlocked; no currency, energy, timers, ads, paywalls or forced quests.
- Satisfying organization: tactile drag, snap, stack, open drawers, sort shelves and align items.
- Cozy living: autonomous and player-controlled My Melody; no failure penalties.
- Personal expression: fully customizable spaces, My Melody's wardrobe (Phase 2), colors, materials, themes and accessories.
- Android-first: readable touch controls, offline play, responsive rendering.

## Owner-approved scope
Native Android. Fully offline; unlimited local save slots within storage capacity. Selectable templates from single room to linked rooms, complete cottage and custom floorplan/garden. Four camera modes: isometric orbit, top-down build, first person, third person. Multiple visual styles: soft plush, clay miniature, pastel cel shading, realistic miniature toy look. My Melody only in the personal game, no other playable characters. Her full-detail original geometry and materials must remain unchanged across visual and graphics-quality styles. All placement methods, adjustable snapping. Furniture interacts, weather/time/seasons, baking/garden/tea activities, optional autonomy. All material/pattern/module/sticker/accessory customization. Start with a small polished demo and expand.

## Core loop
Select or create a room → choose/place an item → move/rotate/resize/recolor → arrange shelves and storage → interact with character/furniture → admire and save → return or start another room. No mandatory progression.

## Detailed decorating mechanics
Build mode opens searchable category drawer with favorites and recent items. Tap item thumbnail, preview a ghost on a valid support surface, then commit via release or confirm; cancel leaves project unchanged. Touch one-finger drag, long press contextual selection, pinch zoom, two-finger pan/orbit. Explicit move, rotate, scale buttons prevent camera conflicts. Floor, tabletop, wall and shelf anchors. Free and grid modes; snap toggle and adjustable increments (proposed 0.05/0.1/0.25/0.5 m, 15/45/90 degrees). Show green valid/red invalid placement, prevent blocking geometry by default, allow intentional overlap in advanced mode with warning. Duplicate, multi-select, group, hide, lock, copy palette, remove and undo/redo. Realistic optional stack settling; deterministic layout records, physics sleeps after settling. Never simulate all props continuously. Snap-on handles, decals and decorative modules belong to parent item.

## Living characters
Autonomous idle, walk, sit, blink, ear bounce, pet response; later nap, wave and player activities. Direct control via touch joystick with interact prompt. Tap action targets. State machine with optional activity scheduling and manual override; no needs meters requiring attention. Later bake, water plants and sip tea; routines can pause. Clear nav corridors; if no route, stop gently, offer reposition. Phase 2 wardrobe: hood/bow colors, fabric options, outfits and accessories, save presets; preserve the original Melody model and identity. Personal character model remains private; public code and documents require the authorized local asset bundle.

## Room and environment
Template library, wall/floor material swatches, windows and doors, room cutaway visibility, adjustable roof, later wall drawing/connect rooms with door joins, custom garden layout. Day/night manually selectable or automatic; soft rain, falling leaves, snow, seasonal variants. Interactive doors, drawers, lamps, curtains and containers. Optional activities never gate items. Miniature scale consistently maintained.

## UI and UX
Landscape default [proposal]; accessible large text, readable contrast, large touch targets, one-handed catalog access, onboarding in an empty room, nonmodal guidance, undo always visible. Home: new room / continue / my worlds / settings. Build HUD: top save+undo/redo, bottom tools, collapsible catalog, contextual transform controls. Play HUD: camera switch, joystick + interact only when controlling. Pause, reduced motion, optional sound, graphics presets. Photo mode as future offline extra, no online sharing by default.

## First demo
Phase 1 includes 40 original catalog objects, a furnished and blank bedroom, per-item palette variants, room plush/clay visual styles, multi-world local saves, edit/undo/redo, and lamp/drawer interaction. The existing furnished base is fixed decor; the blank room supports free building. Initial technical editable layout capacity 256 items, all catalog items available without unlocks. Device acceptance remains pending.
One cozy bedroom template; all items unlimited; at least 35 distinct items (proposal), colors and essential customization, all placement modes, save/load multiple slots, character autonomous/direct interaction, working lamp and drawer, plush and clay style presets; isometric/top-down at demo start, first/third-person by phase 2. A coherent bespoke environment, not a greybox. Final demo gates in roadmap.

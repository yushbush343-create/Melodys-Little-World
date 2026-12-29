# Melody's Little World · Room notebook and arrangement trial

**Private Phase 0 extension.** This accompanies [the original design book](DESIGNS.md), not a replacement for its visual direction. Prioritize the player's view of Melody and the bedroom. The user-provided character remains private.

## The experience

- The room opens directly. The linen Berry bedroom tag, berry companion action and camera edge controls remain unchanged. The new **Room** button starts the notebook without delaying the world.
- The notebook uses the same original cream paper, rose thread, jam berry, cocoa ink, Fraunces and Nunito. It resembles the pages of the player's sewing notebook, not a store, phone settings clone or generic game dashboard. A dimmed room remains behind it. No persistent sidebar, avatar shop, currency or floating cards.
- The first page is a practical home screen: Return to room, Arrange room, Settings, Save room, Load room. Close and Back are reversible. The curtain consumes room gestures while a page is open; only real actions generate signals. Save/load status comes from the actual persistence path, not an invented success message.
- Settings uses three small pages (Graphics, Details, Comfort), each at most five rows; no scrolling on the short landscape view. Controls describe their current value, use textual On/Off and selected preset states, and retain 48 logical-unit heights, 6–8 unit spacing, keyboard focus and labeled actions. The sheet scales within the device-reported safe area if space is unusually small. Actual device DP and TalkBack still require Tecno checks.
- **Arrange room** exposes a trial of existing movable items only. Tap an item to select; tap a valid spot to move. An edit-only shelf provides **Rotate**, **Snap**, **Undo**, **Done**. Real game-state messages describe selection, movement, grid state and undo results. No catalog placeholders, pretend inventory or "move" button.
- Transient feedback is a readable pale paper caption, not a colored toast racing across the viewport. A separate optional multiline diagnostic readout is off by default.

## True graphics and comfort options

| Profile | Frame cap | Render scale | Shadows | Lighting | Effects |
|---|---:|---:|---|---|---|
| High (initial) | 60 | 100% | on | on | on |
| Balanced | 60 | 80% | on | on | off |
| Battery | 30 | 65% | off | on | off |
| Custom | user selects 30/60 | user selects 65/80/100% | independent | independent | independent |

Presets alter rendering only. **Never reduce character/world geometry, texture assets or animation-content detail to save power without a separate reviewed design.** Altering an individual graphics setting switches profile to Custom; choosing a profile sets those five graphics values without changing independent preferences. Reduced motion defaults off; audio on at 70% and may cycle 0/35/70/100%; haptics off (opt-in); diagnostics off. The two independent audio controls retain chosen volume when audio is toggled. Actual rendering, playback, motion, on-device vibration, and persistence are wired by the application, not inferred from UI labels.

## Research carried forward

The earlier research and applied Taste, UI UX Pro Max, Impeccable, Awesome Claude Design, and author-published Unslop method remain recorded with sources in [DESIGNS.md](DESIGNS.md). Use an experience-first visual hierarchy, preserve contrast and hit areas, avoid card grids, redundant decorative UI and blur. This extension uses a single physical notebook metaphor to keep decisions discoverable. The Unslop plugin was not installed; its published author method informed the original audit. Primary references remain [Android accessibility](https://developer.android.com/guide/topics/ui/accessibility/apps), [W3C minimum contrast](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html) and [Godot safe areas](https://docs.godotengine.org/en/stable/classes/class_displayserver.html#class-displayserver-method-get-display-safe-area).

## Engineering and review

- [HUD](../ui/hud.gd) receives authoritative view, editing, diagnostics, and settings state from game logic. The [notebook](../ui/phase0_menu.gd) emits complete copies of typed settings and requests save/load/edit; no state is durably stored by the UI itself. The menu uses native Button touch events with mouse emulation disabled. A navigation release is explicitly marked handled before its pressed button is removed, preventing that touch leaking through to the 3D world.
- Run `godot --headless -s res://ui/tests/hud_contract.gd` and `godot --headless -s res://ui/tests/phase0_menu_contract.gd`. These check actual touch routing, all actions and preset independence, layout, label fit, focus names, tap isolation and Back behavior at five landscape sizes. Rendered screenshots must be reviewed separately.
- Pending physical acceptance: touch targets and cutout safe area on the actual Tecno device; TalkBack; camera and editor gestures after dismissal; haptics opt-in; audible volume; actual frame pacing, render scale, and battery effects. Headless acceptance does not establish these.

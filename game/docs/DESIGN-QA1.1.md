# QA1.1 · Sewn catalog and clearer arranging

This revision keeps the native Android notebook and room-first interaction from [Phase 0](DESIGN-PHASE0.md), [Phase 1](DESIGN-PHASE1.md) and the original [design book](DESIGNS.md). The scope is polish, not new world/save contracts.

## Audit and visual direction

The previous catalog was essentially a long single-column row of compact buttons, with one small thumbnail, compressed item text, and only a mount tag. On wide landscape, spare panel space was consumed by a second filters row. The arrangement tools were equally weighted in one long collection. Both worked, but they felt more like a generic utilitarian picker than a sewing-room scrapbook.

QA1.1 adopts a **small fabric swatch collection**. Keep opaque vanilla paper around the sheet, original berry/linen notebook branding, cocoa ink, rose thread accents and the two packaged OFL faces. Each item sits on a custom, original stitched blush patch (ui/swatch-paper.svg). The real in-game catalog model atlas is the visual hero of each patch, preserving the underlying item ID. The selected item's real name, mounting surface, footprint in meters, and contextual use (lamp lights up; drawer opens) are separate readable lines. The full description remains available as the accessible label/tooltip if a long name is ellipsized. Decorations do not consume input.

For landscape panel widths ≥572 logical units, search, category and favorites share one row and the catalog uses two clearly separated swatches per row. This presents more browsing options without dense tiny text. Narrower layouts retain two filter rows and one column. The item/favorite targets are physically separate, with 76-unit swatch heights and at least 48-unit control targets. Favorite state uses literal **Fav / Kept** and berry fill, not an unavailable glyph or color alone. Filter state reads **All items / Kept only**. Raw swipe, explicit Up/Down, search, category cycling, and click-to-place semantics are unchanged.

## Arrangement notebook

Keep Move item and Redo immediately reachable, with the actual available action state. Subsequent actions are divided by three quiet rose seam headings:

- **How it moves** — rotation step, snap mode, resize.
- **Make an arrangement** — duplicate, remove, grid increments, multi-select and groups.
- **Finishing touches** — color and actual item interaction; contextual cancel placement when needed.

The active Move action stands out in berry ink; unavailable actions have their own muted paper surface and readable disabled label. The room cue names the selected piece, pending placement, or move destination unless the editor supplies a more specific result. There is no decorative action, new store, fake selection or state update from the UI.

## Applied design references

For this revision, Taste and its design-taste-frontend entry were consulted before styling; existing brand direction and design task take priority over generic design prescriptions. Impeccable's restraint in operational surfaces and visible proof guidance inform the group dividers and shorter browsing path. UI UX Pro Max's navigation, accessible touch and hierarchy guidance supports the responsive two-column catalog and literal favorite state. Awesome Claude Design's reference workflow supports maintaining a defined visual system rather than mixing reference styles (the original reference and source links are in [DESIGNS.md](DESIGNS.md)). The published author-defined Unslop method continues to inform the audit; no installed Unslop plugin execution is claimed.

## Acceptance

Godot headless checks on the restored QA1.1 source: ui/tests/hud_contract.gd (244), ui/tests/phase0_menu_contract.gd (1,750), ui/tests/phase1_panel_contract.gd (2,520), all passing. The latter validates actual catalog texture regions, responsive column count, full detail accessibility, independent item/favorite hit areas, no horizontal clipping, pointer pass-through on item art/text, section headers, existing native touch/scroll/search and world/action dispatch at five landscape sizes. Visual rendering and physical-device accessibility/IME/thermal testing are separate evidence gates. This document does not claim physical Android validation.

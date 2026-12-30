# Phase 2 · Melody’s sewing basket

The personal Android game continues the blush paper, rose thread, vanilla, berry ink and original sewn strawberry visual system from [the design book](DESIGNS.md), [Phase 1](DESIGN-PHASE1.md), and [QA1.1](DESIGN-QA1.1.md). The room and the supplied character are the focus, not a shop or generic settings dashboard.

## Real customization

**Room notes → Wardrobe** is a real wardrobe with seven independently selectable garment slots (Headwear, Bow charms, Bag accessories, Outfit, Left wrist, Right wrist, Hood appliqué). The options and names come from the wardrobe's actual definitions, including the original choice for every slot. The current garment label is authoritative and reflects the wardrobe state after the request; the game does not invent artwork or present unavailable choices as previews.

In wide landscape the notebook slides into a compact side layout (without motion dependence), and the live Godot room is lightly dimmed rather than occluded. The actual character model is the visual preview. On short/narrow landscape the notebook occupies the safe center; Close reveals the fully unobstructed world. The full-size modal shield consumes gestures underneath in both layouts.

**Color threads** organizes the real 33 character and outfit color parts using the metadata groups, with All parts / group cycling and a shortcut to individual accessory slot primary and trim colors. Select a real part, then choose from eight named high-contrast swatches or enter an arbitrary six-digit hex value. The current hexadecimal color and Original/Custom state are visible independent of color perception. A valid value is sent to the actual character material API; invalid input stays in the picker with an explanation. Selecting Original color resets only the chosen part. Reset wardrobe shows a confirmation, then returns every choice and color to default.

**Arrange → Colors** appears when a single selected item has changeable regions and the edge toolbar has room; Tools → Color threads remains the fallback for narrower screens. The selected item exposes its actual authored material part names and defaults (never a blanket whole-object tint). Use the same color picker to recolor individual parts, reset one part, or confirm an all-parts reset. The application responds via its actual atomic reset and undo transaction. The UI does not write item or save data independently.

## Camera and materials

**Room notes → Views** offers Dollhouse, Top view, First person and Third person with current-state emphasis. First and third follow Melody; they are unavailable during arrangement. The legacy edge toggle remains one tap between overhead and dollhouse, and returns to dollhouse from follow cameras. **Cozy** exposes Greet, Take a nap and Let her wander; arranged-mode actions are disabled. There are no punitive timers or fake activity buttons.

The four material finishes (Soft plush, Matte clay, Pastel anime, Miniature toy) present matched, sharp, character-free crops from actual room rendering, in a compact two-row compare layout. Selecting a finish emits its real style ID; sources and scene geometry are retained.

## Accessibility and design review

The original physical scrapbook metaphor avoids a sprawling navigation system, duplicated decorative panels, fake result toasts or a storefront. Touch actions use at least 48 logical units; native raw screen touches, keyboard focus and list scrolling remain supported with mouse emulation disabled. The custom hex field explicitly enters edit mode on touch. Palette text contrast meets the 4.5:1 minimum calculated from actual sRGB luminance; it switches to dark/white text as appropriate. The current hex and explicit state text, plus a contrasting outline, do not rely on hue alone. No preview depends on automatic motion; reduced-motion options remain available.

Taste / design-taste-frontend, Impeccable, UI UX Pro Max and Awesome Claude Design were consulted in the same experience-first context as prior phases. Use authentic assets, honest labels, semantic visual hierarchy, tactile materials, one purposeful motif, legible typography, and restraint in operation panels. Unslop's previously reviewed published author guidance continues to inform design critique; no installed Unslop plugin execution is claimed. Primary design sources and original palette/license details are in [DESIGNS.md](DESIGNS.md).

## Acceptance

The four source-level Godot GUI contracts exercise legacy HUD, notebook, actual catalog regions and four material previews, as well as actual wardrobe definitions, group navigation, real raw touch, custom hex input, swatch contrast, independent color/choice/reset requests, camera IDs, cozy actions, furniture material IDs, modal isolation and restored world touch at five landscape sizes. They are not a substitute for physical Android keyboard, TalkBack, thermal, or performance verification. Visual checks use the actual attached room, not fabricated UI images. Protected character assets and screenshots remain personal/private.

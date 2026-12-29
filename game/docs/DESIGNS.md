# Melody’s Little World · the sewing-room design book

**Design direction v0.1 · Android · Phase 0.** The player should remember the strawberry pincushion, not the toolbar. Make the bedroom look like something a friend sewed; make the controls as easy to read as the label on a workbox.

**First moment:** the room is already open. A little cream fabric label names it. Dragging empty space turns the dollhouse. Tap **Walk with Melody**, then the floor, to go through the room together. **Let Melody wander** gives control back. No splash promotion, currency display, daily reward, tutorial wall or store front.

## Decisions already made

| Owner’s choice | Design consequence |
|---|---|
| Cute pink, personal My Melody-only dollhouse | Strawberry, soft fabric, garden milk-glass and cream paper. The private HUD uses the same original strawberry pincushion, not a character face or Sanrio logo. The playable character is the user-provided My Melody asset. |
| Offline free-build; catalog and local slots have no artificial limits | No prices, lock icons, countdowns or required account prompts. Explain real free-storage limits without guilt. |
| Four visual styles and four cameras in the full game | Keep the same neutral touch controls and saved objects when changing world materials or perspective. Never move controls just to restyle the room. |
| Both autonomous and directly controlled companions | Mode affordance names the next action. The hint describes the current interaction. No pet-deprivation timers. |
| Small polished demo first | Phase 0 exposes only working actions: guide or release Melody, switch dollhouse/top view, zoom, reframe. Detailed catalog, customization, saves and other cameras are later milestones, not buttons today. |

## Materials and palette

The room carries the rich color. Rose bedding, a strawberry accent and a single mint leaf read clearly at arm’s length; the chrome is closer to faded paper. One original product signature: the strawberry pincushion and dashed seam on the room label. Do not repeat the seam on every button. All colors below are **original project tokens**, not copied brand tokens.

| Token | Hex | Use |
|---|---|---|
| Vanilla paper | `#FFF6E8` | Opaque control surface; text on the primary button |
| Cocoa ink | `#47283C` | Button text and title |
| Faded ink | `#705161` | Gesture or activity hint on paper |
| Rose thread | `#845368` | One-unit keyline; not a pink hairline on pink |
| Ribbon blush | `#F5C6CF` | Pressed secondary control |
| Blossom | `#FFE4DF` | Hover/focus-adjacent secondary surface; never a sole focus cue |
| Berry jam | `#943951` | One prominent action: guide/release the companion |
| Dark jam | `#742B45` | Pressed primary state |
| Leaf ink | `#225E52` | 3-unit focus outline distinct from rose, with expansion |

Calculated WCAG relative-luminance contrasts: ink/paper **11.98:1**, faded ink/paper **6.45:1**, paper/berry **6.61:1**, ink/blush **8.47:1**, rose keyline/paper **5.73:1**. Targets: at least 4.5:1 for normal text and 3:1 for large text/control boundaries. Do not infer complete accessibility from these colors: the moving 3D scene and real device still need review. Place text on opaque paper, not directly over a busy room.

## Type, spacing and surfaces

- **Fraunces Bold, 18 logical units** for the room label. Soft serif terminals suit a physical sewing label. One display face, one place. Never use scripts for an action.
- **Nunito Bold, 16** for buttons; **12** for the single redundant scene hint. Zoom signs use 24. Give copy space rather than squeezing the tracking. Both families are packaged offline; licenses live in [ui/type](../ui/type/).
- **Spacing:** 4-unit rhythm, 8 between adjacent controls, 12 inset within the device safe area, 48 minimum control height. One-unit line, 12-unit radius. Opaque flat material over a detailed room needs no glow, fake depth of field, glossy gradient or transparent blur.
- The original [linen label](../ui/linen-label.svg) is a cut-corner paper silhouette, inset seam and strawberry applique. Use the compact 216 × 60 logical-unit tag; its default room name and hints fit without truncation, keeping more of the room visible. Most detail belongs to this label and the room, not the chrome. No emoji used as UI icons.

## Landscape composition and interaction

| Zone | What it contains | Why it stays there |
|---|---|---|
| Upper left | “Berry bedroom” and one context-sensitive hint on the fabric tag | Stable orientation without a persistent tutorial. Tag does not intercept room input. |
| Upper right | Berry action button | Visibly switches between guiding Melody and letting her wander. Fully labeled, not a mystery paw. |
| Lower left | Alternative camera view, labeled **Top view** or **Dollhouse** | Thumb control in a stable location, with the current view obvious from the room itself. |
| Lower right | **−**, **Reframe**, **+** | Camera adjustments adjacent; reframe recovers from a disorienting angle. Zoom signs have programmatic names. |
| Center | Nothing from the HUD | Keep the bed, plush, shelf and touch destinations visible. Only actionable controls consume gestures. |

The [Godot HUD](../ui/hud.gd) sits in its own CanvasLayer. Its title and background ignore pointers; foreground Buttons use STOP. Camera and companion state live outside the UI. The game tells the HUD the actual mode/view after it changes, rather than a button pretending success. The HUD uses Android safe-area data and reported display DPI mapped to viewport units; on unusually narrow layouts it drops the decorative room tag before squeezing the controls. 48 logical hit units are a design target; confirm **actual 48dp** and notch/gesture-bar clearances on the physical Tecno.

**Motion:** immediate press-state ink change; no looping UI pulses, bounce-on-every-tap or extra camera shake. Let the companion and curtains do the moving. In later drawers, use a single short ease-out only to communicate where the object came from. Reduced motion should replace travel with immediate state; no essential information may rely on sound, haptics or animation.

**Accessibility:** readable action names, focus-capable buttons, text attached to appearance, shape + text for future valid/invalid placement. Check TalkBack discovery, Android font scaling, touch cancellation and landscape system insets on a device before an accessibility claim. Future settings: reduce motion, independent SFX volume, text scale and left-handed controls. None is presented as implemented in this slice.

## Designing the next rooms and catalog

- **Small bedroom:** one anchor object (bed), a reachable companion, two secondary stories (e.g. slippers waiting beside the bed; half-put-away fabric swatches on the shelf). Leave open floor around the plush, not a grid of equally spaced props.
- **Catalog drawer:** a single reachable pull at the bottom, not five permanent navigation tabs. First screen uses real item silhouettes at consistent scale: floor objects show feet, shelf objects show their base. Label categories **Furniture**, **Textiles**, **Plush**, **Tiny things**. No decorative category that has no items.
- **Placement:** ghost at the fingertip offset, outline the actual supporting shelf and show text like “On shelf.” If unsupported, show a dashed footprint + “Needs a surface.” Cancel is always one tap. Undo returns the exact previous arrangement. Never use red/green alone.
- **Materials:** plush reads by seams and subdued light, clay by broad matte planes, anime by flat light groups, toy photo by gentle reflections. Keep the world silhouette and interactive mapping identical across styles; never fake a new style by applying a heavy full-screen filter to the HUD.
- **Character customization:** hold the companion on a neutral cloth mat with room to rotate; use named swatches and material previews. Show the actual accessory on the plush, not a giant product card. No shopping/currency metaphors.
- **Saves:** use locally generated room thumbnails and the player’s names. Show the actual save status only after persistence returns; failures offer retry or a different slot. No claims of cloud sync.

## Research translated into decisions

1. [**Witch Beam: Unpacking**](https://www.unpackinggame.com/) shows how domestic items tell a story without scores or timers. Our independent interpretation: show a room that invites arranging, not a task list. No screenshot, UI art, music or layout was copied.
2. [**Android Developers: Make apps more accessible**](https://developer.android.com/guide/topics/ui/accessibility/apps) recommends sufficiently large touch targets and strong text contrast. Use real hitboxes and verify effective dp; a tiny stitched mark is not a button.
3. [**W3C: contrast minimum**](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html) informed the numeric palette checks above. This comparison is not a certification of a 3D game.
4. [**Godot: size and anchors**](https://docs.godotengine.org/en/stable/tutorials/ui/size_and_anchors.html) and [**DisplayServer safe area**](https://docs.godotengine.org/en/stable/classes/class_displayserver.html#class-displayserver-method-get-display-safe-area) inform the separate HUD canvas and viewport/device mapping.
5. **Taste:** inferred the brief before styling. Treated the room as an experience, not a landing page. Set exploratory design dials to variance 6 / motion 2 / density 2.
6. **UI UX Pro Max:** ran its design-system and touch-target queries. Kept its touch, focus and contrast guidance; rejected the generic blue enterprise/CTA layout because the product is a dollhouse, not a storefront.
7. **Impeccable:** applied its craft-floor and anti-card-grid criteria to in-game controls. No eyebrow labels, generic dashboard cards, empty buttons or decorative blur.
8. [**Awesome Claude Design catalogue**](https://github.com/VoltAgent/awesome-claude-design) → [**Notion reference analysis**](https://getdesign.md/notion/design-md): quiet chrome lets a small expressive detail carry personality. Adopted that relationship only. No Notion typography, visual assets or exact palette imported.
9. [**Unslop by Damir Sokolovsky**](https://github.com/heydamir/unslop/blob/main/skills/unslop/SKILL.md) (CC BY 4.0): no installed Unslop plugin was discoverable, so its public author-published method was reviewed and applied manually. Tested whether spacing, color hierarchy, labels and imagery belong to this game. No plugin installed and no Unslop source bundled.

## Release redlines

Reject a build if: the HUD hides the companion at rest; it could pass for a generic mobile dashboard after swapping the logo; an icon has no clearly discoverable action; an affordance promises an unimplemented feature; a control uses a gradient/glow only to look expensive; or touch and camera compete over the same press.

**Repeatable check:** after Godot imports the project, run `godot --headless -s res://ui/tests/hud_contract.gd`. This exercises raw touch events with mouse emulation off, state labels, default room label and hint widths, overlapping targets, hit rectangles and pass-through to the room at five landscape sizes. Follow with a rendered screenshot, screen-reader check and 15-minute physical-device playtest. Mock-ups and desktop frame rate are not substitutes for Tecno results.

**Private asset boundary:** this personal fan-game includes the supplied My Melody model; do not push or distribute the build/source publicly without permission. The original sewing-label UI includes no Sanrio art, logo, proprietary font or music. The two font families retain their original SIL Open Font Licenses.

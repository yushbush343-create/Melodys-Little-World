# Phase 2.1 · the stitch pad and patch tin

The working motif is a small sewing notebook, not an inventory shop. The room still owns every change. From **Arrange → select one piece → Tools**, choose **Patterns** or **Stickers** under Finishing touches. Existing Colors and Wardrobe routes remain unchanged. The furniture color header is shortened to “Item colors” so the title stays legible on the narrow side sheet.

## Sewing a tile

Choose a material actually authored for that piece. Each row distinguishes untouched fabric from your applied tile. Four regions per piece may hold different designs; the other regions stay listed and explain why they cannot accept more until an existing tile is removed. Emissive bulbs are not presented as printable fabric.

The stitch pad shows a 16×16 grid with heavier fourth-stitch seams. Blush linen checks mark transparent cells rather than drawing false pink into the furniture. Dragging connects intermediate cells even when Android batches movement events; a stroke is owned by its first pointer. Erase clears individual cells. The same bytes drive a separate repeat sample; use Repeat to compare 1×, 2×, 4× and 8× tiling. Threads opens eight numbered spools with individual custom hex values. Changing a thread recolors every stitch using that spool in the working sample. Enter also commits valid hex in the editor. Keyboard users can focus the canvas, move its cursor with arrows, paint with Space and erase with Delete.

**Clear pad** clears the draft only. Back/Close abandons an unapplied tile. **Apply** returns to the actual 3D piece; clear pixels reveal its real material. The UI never invents a save confirmation. **Remove tile** requires confirmation, restores only that region, and is an ordinary undoable world edit. Changing the selected furniture instance dismisses a stale editor, including when two instances have identical catalog names.

## Placing a patch

Choose from six small sewn transfers: heart, star, strawberry, daisy, bow and crescent moon. The patch tin and preview use the same original vector silhouettes, ivory stitch paths and sage detail as the 3D surface masks. The paper sample changes size, turns and recolors with the draft. Numbered scale/angle and the hex value supplement the visual controls. “Place on item” closes the modal and **arms** a real surface tap. It does not silently stamp a fake center point. The placement system validates the selected instance and face.

The list is populated only from committed sticker instances. Edit a single patch’s size, angle or color, remove that patch, or confirm a one-item batch clear. At six patches the add action is disabled, but existing patches remain editable. Transfers remain separate from the personal character model and from duplicate furniture instances.

## Design and verification

The Fraunces/Nunito hierarchy, cream paper, original folded swatch, rose thread outlines and berry ink continue [the project design](DESIGN-PHASE2.md). The tactile material is concentrated in the drawing pad and motif, not repeated across unrelated controls. Native Godot buttons keep readable labels and keyboard focus. The screen shield blocks world gestures while the notebook is open. Neither tool adds continuous UI animation or poll-based room writes.

Contract: `res://ui/tests/stitch_studio_contract.gd`. Real raw-touch, drag, owned/canceled pointer, keyboard, custom hex, exact region IDs, color/size/angle, selected identity, placement arming, remove/batch decisions and modal coverage are exercised at 1280×720, 2460×1080, 640×360, 480×320 and 360×240. The original HUD/notebook/Phase 1 and 2 suites remain in place. These checks are not physical-device, performance or TalkBack certification.

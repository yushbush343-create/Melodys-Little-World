# The cottage editor

## First visit

Open **Room → Worlds**, enter a new name, cycle the bedroom template button to **Cottage**, then tap **New**. The cottage opens in a full exterior view with six furnished rooms, a covered veranda and a garden. To design your own floor plan, start with a blank bedroom.

Open **Room → Arrange room → Tools → Cottage map, finishes & storage**. Select a room on the map and tap **Enter**. In play mode you can also tap a visible opening to visit a neighbor. The game saves before switching rooms. Use **Done** to close the panel.

## Whole house

Choose **Room → Views → Whole house** or **Whole house** in the cottage editor. From a standalone bedroom, the Worlds dialog opens with Cottage selected. Choose **New** to open a separate cottage. Your previous world stays available.

The starter house opens on a veranda and a garden with a path into the tea room. The kitchen is beside the veranda, the hobby room occupies the tower corner, and the bedroom, bathroom and nursery sit across the back. Existing saves keep their floor plans. The house view aligns each row and column to its largest room and extends the floor to meet its neighbors. The editor retains the original dimensions.

Choose **Walk** to explore at eye level. Move with the flower stick or WASD and drag to look. You can cross all ten doorways in the starter home in either direction. Furniture and partitions block this camera even when a wall is hidden. The room name updates as you cross a threshold. **Enter** switches to the character and editor in that room.

Drag to orbit. Pinch or use the wheel to zoom. Pan with two fingers or the right mouse button. Tap a floor or use the arrows to select a room, tap its name to focus, and choose **Enter** to play there. **Fly** lets the camera travel across the entire house with the stick or WASD. Use + and − for height. **Fit** returns to the full plan. Character movement and furniture editing take place in the room you enter.

**Roofs** changes all roofs together. **Roof** changes the selected room only. The garden stays open. Each wall button controls one side of the selected room in its own orientation. Each surface cycles through Off, Glass (translucent) and On. Both sides of an interior doorway control the same partition. **Exterior** closes the house and **Open** restores the cutaway. Visibility choices last for the current session and reset when switching worlds or rearranging the plan.

## Graphics

New worlds start on Medium. Desktop requests a 1920 × 1080 window. Android uses the available display. Saved worlds retain their graphics preferences. In **Room → Settings → Graphics**, Low saves power at 65% and 30 FPS. Medium uses native resolution with effects off. High adds effects and 2× MSAA at native resolution. Ultra uses 150% rendering. Cycle the resolution control through 65%, 80%, 100%, 150% and 200%. The target shows internal render dimensions. A 1280 × 720 window can render at 1920 × 1080 or 2560 × 1440 and downsample to its physical size.

In **Details**, toggle shadows, lighting, effects and diagnostics. The 2× MSAA switch is available at 100% scale. Supersampling and large furnished plans can increase memory use and reduce frame rate.

## Furnished rooms

Each starter layout has 12 to 16 editable pieces. Look for the strawberry above the bedroom quilt, the teapot in the tea nook and the bear in the nursery. The wall emblems, curtains and garden borders belong to the room itself. You can rearrange the furniture and small props separately.

Existing saves keep their furniture positions. Create a new cottage or add a furnished room to see the new arrangements. If a saved sticker needs an older surface, the game loads the earlier shape for that piece.

## Building

- Select a map cell, a compass direction and a room type. Choose empty or furnished and check the starter pieces before adding the room. The same type can appear more than once.
- **Move** shifts the selected room one cell. **Rotate** changes the direction its openings face on the plan. Adjacent cells connect automatically. The editor rejects occupied destinations, disconnected plans and blocked thresholds. Removing a room requires a second tap and discards its contents.
- In a custom room, cycle **Room size** through Standard, Large, Grand and Ballroom. Ballroom has a 10 × 8.16 m floor, with 1.6 m of extra space on every side. Move objects in from the edges before shrinking. Use privacy screens as interior partitions.
- Change the floor, paired wall finishes, door trim, window frames and roof. **Exterior** shows the roof and outer walls of the active room. The original prebuilt furnished bedroom retains its fixed shell. Use the cottage bedroom for editable architecture.
- Furnish outdoor cells with paths, hedges, fencing, ponds, mailboxes, bridges and plants. Their boundaries use the same rectangular units as indoor rooms.

## Decorating

The 460 catalog entries include the original 40 and 105 new families with four modeled forms per family. Each form has its own ID. Recoloring a form adds no catalog entries. Browse by category, collection, hue or material, or choose Recent. Hold a piece over the room to check its position and release to place. A second finger cancels the placement gesture.

Use Tools for grouping, locks, mirroring and appearance transfer. A matching model accepts patterns and custom colors. Different models share the base variant and finish. The cottage panel saves up to 12 color palettes per world and offers 24 finishes, including Natural. Whole-room edits skip locked pieces.

Place objects on top of shelves or tables. To store an item, open a container, select a loose tabletop object, then open Storage in the cottage panel. Tap **Store** under the open container. Retrieval finds a free floor position. Empty containers before deleting them. Chests have two to five individually selectable drawers, numbered from the bottom. Tap a drawer number before storing or retrieving a piece. Each container holds up to 12 items in total. Contents appear in the inspector. Wardrobes use general storage and do not have garment hangers.

## Persistence and verification

Version 6 retains the active room in the previous layout and template fields. The cottage holds the other layouts, cell positions, rotation, finishes and storage. Versions 2 through 5 load without a disk rewrite until a save. Furniture transforms remain room-local. The existing backup and temporary-file recovery paths apply to the whole world. The editor supports up to 32 cells, 256 placed objects per room and the existing 2 MiB limit per world. Room transitions start a fresh placement undo history.

Run each check from the game directory in an isolated Godot user-data directory. The runtime and editor tests create disposable worlds. The preview test writes a contact sheet to the test profile.

```sh
for test in cottage cottage_rooms cottage_catalog cottage_previews cottage_editor cottage_runtime cottage_travel whole_house
do
    HOME="$(mktemp -d)" godot --headless --path . --script "res://tests/test_$test.gd" || exit 1
done
```

The development checks used Godot 4.7.2 with local QA2.1 resources and an empty Atelier index in a separate copy. These checks cover the original character path. The full Godot 4.8 build, Collector assets and Android touch and performance checks remain unverified. The editor uses a grid map. Whole house renders the assembled rooms together.

## Development test record

The headless run passed six cottage suites covering save upgrades, eight layouts, catalog geometry, thumbnails, editor actions and room transitions. The runtime suite includes a storage round trip and isolation between drawers in a single chest. The catalog suite passed 22,042 checks across 460 entries. Surface sticker tests exercised all 460 models. The archived geometry, color and pattern baselines cover the original 40. The contact sheet shows the new models from one angle.

Other passing checks included world persistence, world switching, placement, the original integration scenarios, saved furniture, and camera and cozy controls. No signed package was produced. Remaining visual review includes lighting, material appearance and touch ergonomics in the shipping configuration.

## Walking and flying

Finish arranging and open **Room → Views**. In **First person**, move the flower stick with your left thumb and drag elsewhere to look around. You can still tap the floor to walk. The stick takes over from a walking route and stops when released.

In **Free camera**, the stick moves the camera independently of the character. Drag to turn, use **+** to rise and **−** to descend, or pinch to adjust height. This view lets you pass through furniture. Reset returns you to the starting viewpoint. On desktop, WASD works in both views.

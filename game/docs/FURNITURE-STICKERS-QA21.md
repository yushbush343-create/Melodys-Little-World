# Furniture transfers: QA2.1

Choose a die-cut motif, ink colour, size and turn; then tap a visible surface on the selected furniture. The six original shapes are a stitched heart, wishing star, seeded berry, smiling daisy, pleated bow, and crescent with a tiny spark. An item can hold six. Its underlying material and other copies stay untouched.

## Geometry and persistence

- The camera ray is transformed into each catalogue section without normalising the transformed direction; distances are comparable in world metres even on a scaled item. It intersects front-facing clockwise source triangles, not a bounding box or an installed transfer. The placement layer compares other editable furniture hits for obstruction.
- Save only the section name, position and outward geometric normal in that section's local frame. Paint follows the catalogue geometry, not the camera. An opened dresser's decal is a child of its moving Drawer, not the root.
- Restore the anchor by intersecting a 0.5 mm local segment with source triangles of matching orientation (including crease twins). Weld coincident seam vertices for traversal at 1 µm, restrict the patch to the connected front-facing surface, then clip its triangles against a shallow oriented volume. Interpolate texture coordinates/vertex normals on the retained triangles. The mesh is displaced 0.38 mm, increasing by 0.06 mm per layer to avoid flicker. No billboard, screen-space texture, source remesh, physics collider, or global catalogue-material edits.
- A transfer stops at real edges and steep folds. On a very small knob only the part that fits is visible; a paper transfer cannot bridge a gap to a separate slat behind it. A six-plane clip and fixed source/output limits bound work. Fully removable, per-instance colour; masks are shared for six immutable artworks only, never unbounded per-colour textures.
- Record: `id` starts with `_s` followed by 1–12 ASCII letters/digits; `kind` in heart/star/berry/daisy/bow/moon; `section` Body, or Drawer/Bulb on the matching SKU; `p`, `n` are three finite numbers; `angle` is −180…180°; `size` is full width 0.035…0.22 m before item scaling; `color` is #RRGGBB. IDs are unique per item.
- `is_valid` checks the bounded JSON form and SKU envelope; `valid_anchors` additionally checks the actual catalogue mesh before accepting disk recovery. `attach` stages all meshes before replacing old transfers. A rejected replacement leaves the old set untouched.

## Reproduce

Run `godot --headless --path . --script res://tests/test_surface_stickers_phase21.gd`. The suite checks real surfaces for all 40 SKUs, curved and flat geometry, an adjacent rear slat that must remain clean, per-colour rendering parameters, invalid or missing anchors, six distinct artwork silhouettes, changing a real drawer state, rotated/scaled picking, and all-or-nothing rollback. These checks are host geometry/logic tests, not physical phone performance claims.

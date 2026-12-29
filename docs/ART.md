# Art direction and asset catalog
Status: design only. The existing Sculta Gap20 V4 personal model and animated cottage are reference/source candidates, not automatically game-ready. Public repository uses original substitutes; users may supply their own local assets.

## Four selectable styles
| Style | Material and lighting |
|---|---|
| Soft plush | velvet/fleece normal detail, seam accents, soft shadows, pastel colors, rounded silhouettes |
| Clay miniature | matte sculpted surfaces, subtle imperfections, warm bounce impression |
| Pastel anime | simplified cel shading, restrained outlines, soft gradients |
| Toy photography | satin plastic/fabric, rounded bevels, contact shadows, warm photographic palette |

Use consistent topology and modular material variants, not four duplicate scenes. Only variants that work on mobile ship. No copyrighted character audio or art in public assets.

## Palette and visual identity
Strawberry pink, vanilla cream, mint, butter yellow, lavender with cocoa accents. Avoid excessive gradients, empty panels and neon. Favor stitched borders, tiny bow-like handles, scalloped edging, hand-labelled category cards and strong hierarchy. Distinguish UI controls from in-world decor. No unnecessary blur/particles. Every view should feel like a handcrafted miniature.

## Demo catalog target: 35+ recognizable items
Furniture: bed, bedside table, vanity, chair, storage shelf, wardrobe, bench, desk, stool, lamp, drawer cabinet, mirror.
Textiles: gingham rug, heart pillow, blanket, curtains, cushion.
Plushies: original bunny, mouse, lamb, bear, star pillow.
Decor: strawberry ornament, flowers, vase, picture frame, clock, books, basket, jewelry box, ribbon, music-box prop (silent or original audio).
Food and tea: teacup, saucer, teapot, cookie plate, cake slice.
Each item has stable ID, category, search tags, thumbnail, pivot, support surfaces, collision, bounding box, color/material slots, optional interactions, LOD and source/provenance metadata.

## Expansion
Kitchen, tea nook, bathroom, nursery, craft room, greenhouse, porch, garden, picnic area. Interchangeable legs/handles/trim and matching sets. Accessories: satchels, bows, cuff embroidery, hats, collars, slippers, patches.

## Asset pipeline
Sculta/GLB → validate meshes/materials/animation → separate editable gameplay objects → optimize geometry and texture atlases → collision and anchor metadata → import in engine → actual device testing. Preserve high-detail sources offline. The V4 showcase was ~336k triangles/334 meshes/88 material slots; never ship the entire scene as one high-cost gameplay room. Use individual assets, LODs, simplified collisions, pooled repeated props, and test visual fidelity from all camera modes.

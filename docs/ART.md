# Art direction and asset catalog
Status: Phase 1 original prop catalog and room style prototype verified. My Melody is the sole personal character. Her exact full-detail model is local-only; public code/docs do not include private assets.

## Four selectable styles
| Style | Material and lighting |
|---|---|
| Soft plush | velvet/fleece normal detail, seam accents, soft shadows, pastel colors, rounded silhouettes |
| Clay miniature | matte sculpted surfaces, subtle imperfections, warm bounce impression |
| Pastel anime | simplified cel shading, restrained outlines, soft gradients |
| Toy photography | satin plastic/fabric, rounded bevels, contact shadows, warm photographic palette |

Use consistent topology and modular material variants, not four duplicate scenes. Only variants that work on mobile ship. No private character audio or art in public assets. The original character mesh/materials do not change between room styles.

## Palette and visual identity
Strawberry pink, vanilla cream, mint, butter yellow, lavender with cocoa accents. Avoid excessive gradients, empty panels and neon. Favor stitched borders, tiny bow-like handles, scalloped edging, hand-labelled category cards and strong hierarchy. Distinguish UI controls from in-world decor. No unnecessary blur/particles. Every view should feel like a handcrafted miniature.

## Demo catalog target: 35+ recognizable items
Furniture: bed, bedside table, vanity, chair, storage shelf, wardrobe, bench, desk, stool, lamp, drawer cabinet, mirror.
Textiles: gingham rug, heart pillow, blanket, curtains, cushion.
Soft props: berry cushion, star pillow, folded quilt, patchwork rug (no additional playable characters).
Decor: strawberry ornament, flowers, vase, picture frame, clock, books, basket, jewelry box, ribbon, music-box prop (silent or original audio).
Food and tea: teacup, saucer, teapot, cookie plate, cake slice.
Each item has stable ID, category, search tags, thumbnail, pivot, support surfaces, collision, bounding box, color/material slots, optional interactions, LOD and source/provenance metadata.

## Expansion
Kitchen, tea nook, bathroom, nursery, craft room, greenhouse, porch, garden, picnic area. Interchangeable legs/handles/trim and matching sets. Accessories: satchels, bows, cuff embroidery, hats, collars, slippers, patches.

## Asset pipeline
Sculta/GLB → validate meshes/materials/animation → separate editable gameplay objects → optimize original furniture geometry and rendering → collision and anchor metadata → import in engine → actual device testing. Preserve high-detail sources offline. The V4 showcase was ~336k triangles/334 meshes/88 material slots; never ship the entire scene as one high-cost gameplay room. Use individual furnishings, simplified collision, shared mesh/material caches and scalable graphics settings; do not generate or apply reduced meshes for Melody. Test visual fidelity from all camera modes.

## Actual Phase 1 catalog
40 original procedural 3D objects, 4 palette variations, plush/clay material styles, real lamp/drawer actions, support surfaces, and rendered thumbnail atlas. See [catalog documentation](../game/docs/CATALOG-ASSETS.md) and [source](../game/scene/catalog.gd). All 40 previews were rendered from the real generated meshes. Image outputs and private base-room assets are omitted from Git. The model, room assets and APK are provided locally only.

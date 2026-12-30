# Phase 2 — four selectable real room finishes

Room style IDs and API:
- `plush` (default): exact original restored Strawberry Notions vertex-colour room, materials, fabric texture and backdrop.
- `clay`: existing QA1 clay shader and original warm fired-rose/cream/terracotta grain treatment, unchanged.
- `anime`: new `room_anime.gdshader` actual toon diffuse shading and disabled specular, preserving the painted-value hierarchy while shifting berry, lavender, mint and cream toward an animation-cel pastel palette. No mesh expansion or replaced geometry.
- `toy`: new `room_toy.gdshader` physical satin miniature finish, warm wooden surface grain and restrained ceramic lacquer highlights. Existing painted colours and picnic albedo texture are shader inputs. Native 3D diffuse/specular lighting remains controlled by graphics options.

`RoomStyle.STYLES` lists four IDs. `setup(room)`, `apply(style)` (bool), `get_style()` retain the earlier contract. Unknown style IDs reject without side effects. Only explicit static room assets `strawberry_notions.scn` and `picnic_plate.scn` are eligible. Catalog and wardrobe are independent, so custom furniture part colours and the original personal character remain unchanged by room-only style. The shader is applied through per-instance material overrides (cached per original material and style), not source mesh changes. Plush restores the exact original references and backdrop; style changes do not alter graphics shadow/light, resolution, FPS or effects settings. The blank template shares the original shell; style remains when furnished items hide/show.

165/165 Phase 2 room-style assertions passed on Godot 4.8, including all 16 directed style-pair transitions, exact original 119 Melody meshes/142,214 triangles and unchanged materials, same 12 static room+plate meshes/source materials, exact fabric texture, actual shader references, graphics independence, template switches and cached assignment identity. Prior Phase 1 tests remain 36/36. Neither headless test measures physical GPU or sustained phone FPS.

All shaders are original code and use existing authored room materials/texture data. No third-party stock or personal character material is modified. Character-free material previews are cropped directly from actual Godot WebGL runtime captures after verifying visual differences.

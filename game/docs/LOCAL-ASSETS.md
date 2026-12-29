# Authorized local asset pack (not committed)
The public source is intentionally asset-excluded. Use the owner's separately retained QA1.1 source bundle, or owned/licensed equivalents that satisfy the exact personal-build contract. The full private build is not publicly redistributed. Do not fetch the protected character from the internet.

After checking out this repository, work from `game/`. Copy the following authorized local resource files into the matching relative directories. Never commit them. Where present, copy the corresponding `.import` settings (not a `.godot` cache).

- `assets/local/my_melody.glb` and its two local images `my_melody_0.png`, `my_melody_1.png`, plus the existing model import settings with mesh LOD generation disabled. This is the owner's exact 119-mesh / 142,214-triangle model.
- `assets/room/strawberry_notions.scn` and `assets/room/picnic_plate.scn` (private restored room geometry and original dish).
- `assets/audio/{breeze,invalid,pet,place,select}.wav` — reproducible original non-musical foley via `python3 scripts/make-cozy-sfx.py`.
- `assets/catalog/thumbnails.png` — new QA1.1 model-derived atlas (regenerate if you have the older QA1 bundle) via `scripts/render_catalog_thumbnails.sh` with local Godot and Blender; `style-plush.png` and `style-clay.png` — actual rendered room-style previews, in the authorized bundle.
- `ui/boot-splash.png`, `ui/notebook-mark.png` — reproduce via `python3 ui/create_boot_splash.py` or copy authorized local outputs.
- `ui/type/Fraunces_700Bold.ttf`, `ui/type/Nunito_700Bold.ttf` — font license text is provided; install the matching authorized font files.

The text-only repository includes original SVG UI source, procedural catalog code, game logic, test code and licenses. Full original assets and production cache are not committed. Check required files locally, import with official Godot 4.8 stable, then run `scripts/check-packed-game.sh --source`. Android export requires a local signing key and matching official templates/SDK; see ANDROID-BUILD.md. When publishing source changes, check the Git diff for generated assets, private model bytes, personal APK, keys and secrets. Never use a force push to main.

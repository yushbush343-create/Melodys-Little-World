#!/usr/bin/env bash
# Rebuild the original mesh-derived thumbnail atlas entirely offline.
set -euo pipefail
cd "$(dirname "$0")/.."
root="$PWD"
python3 - "$root" <<'PY'
import os, subprocess, sys, tempfile
from pathlib import Path
from PIL import Image
root=Path(sys.argv[1])
with tempfile.TemporaryDirectory(prefix="mlw-catalog-") as temp:
    temp=Path(temp)
    model=temp/"catalog.glb"
    atlas=temp/"thumbnails.png"
    subprocess.run([os.environ.get("GODOT_BIN","godot"),"--headless","--path",str(root),"--script","res://scripts/export_catalog_thumbnails.gd","--",str(model)],check=True)
    subprocess.run([os.environ.get("BLENDER_BIN","blender"),"-b","-t","8","--python",str(root/"scripts/render_catalog_thumbnails_blender.py"),"--",str(model),str(atlas)],check=True)
    im=Image.open(atlas).convert("RGBA")
    assert im.size==(1280,800), im.size
    for i in range(40):
        x,y=(i%8)*160,(i//8)*160
        bbox=im.crop((x,y,x+160,y+160)).getchannel("A").getbbox()
        assert bbox and bbox[0]>1 and bbox[1]>1 and bbox[2]<159 and bbox[3]<159,(i,bbox)
    dest=root/"assets/catalog/thumbnails.png"
    dest.parent.mkdir(parents=True,exist_ok=True)
    stage=dest.with_suffix(".png.tmp")
    stage.write_bytes(atlas.read_bytes())
    os.replace(stage,dest)
    print("Verified 40 nonempty original alpha silhouettes and atomically published ",dest)
PY

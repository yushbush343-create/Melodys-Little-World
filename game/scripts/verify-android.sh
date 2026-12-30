#!/usr/bin/env bash
# Package structure/signature checks, not physical Android runtime tests.
set -euo pipefail
: "${ANDROID_HOME:?Set ANDROID_HOME}"
apk="${1:?Pass personal QA APK}"
project="$(cd "$(dirname "$0")/.." && pwd -P)"
tools="$ANDROID_HOME/build-tools/36.1.0"
sig="$("$tools/apksigner" verify --verbose --print-certs "$apk")"
printf '%s\n' "$sig"
grep -Fxq 'Verified using v2 scheme (APK Signature Scheme v2): true' <<<"$sig"
grep -Fxq 'Verified using v3 scheme (APK Signature Scheme v3): true' <<<"$sig"
"$tools/zipalign" -c -P 16 4 "$apk"
badging="$("$tools/aapt" dump badging "$apk")"
grep -Fq "package: name='dev.melodyslittleworld.personal.qa2' versionCode='6' versionName='0.3.0-qa2'" <<<"$badging"
grep -Fxq "native-code: 'arm64-v8a'" <<<"$badging"
grep -Fxq "targetSdkVersion:'36'" <<<"$badging"
grep -Fxq "sdkVersion:'24'" <<<"$badging"
grep -Fq "uses-gl-es: '0x30000'" <<<"$badging"
permissions="$(grep -E '^uses-permission(-sdk-[0-9]+)?:' <<<"$badging" || true)"
if [[ "$permissions" != "uses-permission: name='android.permission.VIBRATE'" ]]; then
  echo 'Unexpected permission set; only opt-in haptics (VIBRATE) is allowed.' >&2; exit 1
fi
manifest="$("$tools/aapt" dump xmltree "$apk" AndroidManifest.xml)"
for expected in 'android.intent.action.MAIN' 'android.intent.category.LAUNCHER' 'com.godot.game.GodotAppLauncher' 'org.godotengine.rendering.method' 'gl_compatibility'; do
  grep -Fq "$expected" <<<"$manifest" || { echo "Manifest missing: $expected" >&2; exit 1; }
done
# Explicitly prevent device backup of this private QA world's data.
grep -Eq 'android:allowBackup\([^)]*\)=\(type 0x12\)0x0$' <<<"$manifest" || { echo 'Private app backup is not disabled.' >&2; exit 1; }
python3 - "$apk" "$project" <<'PY'
from zipfile import ZipFile
import sys, pathlib, hashlib, re
p=pathlib.Path(sys.argv[1])
project=pathlib.Path(sys.argv[2])
model=project/'assets/local/my_melody.glb'
with model.open('rb') as f:
    assert hashlib.file_digest(f,'sha256').hexdigest()=='e10aedf575db12a1ff6b420532fd8ce97846dc2e524f9cd50cc40057983dbb0a', 'full detail hero GLB mismatch (no LOD permitted)'
print('Source full-detail hero SHA256 verified (no LOD).')
atlas=project/'assets/catalog/thumbnails.png'
with atlas.open('rb') as f:
    atlas_hash=hashlib.file_digest(f,'sha256').hexdigest()
assert atlas_hash!='a31ea855c89ddd9632e56ffa90815a12e957e6718a04c1d3f043a7dc36ff742a','Catalog atlas incorrectly reverted to pre-polish QA1'
print('Current polished catalog atlas SHA256:',atlas_hash)
with ZipFile(p) as z:
    assert z.testzip() is None,'corrupt payload'
    n=z.namelist()
    assert 'assets/project.binary' in n,'missing project'
    assert any(k.startswith('lib/arm64-v8a/') and 'godot' in k for k in n),'missing engine'
    notices=('licenses/Android-RUNTIME-NOTICES.txt','licenses/Apache-2.0.txt','licenses/Godot-LICENSE.txt','licenses/Godot-COPYRIGHT.txt','licenses/Godot-AUTHORS.md')
    for notice in notices:
        assert len(z.read('assets/'+notice))>100,'missing/empty notice '+notice
    assert not any(k.startswith(('assets/tests/','assets/scene/qa_', 'assets/ui/tests/')) for k in n), 'QA source file included'
    assert all(not k.endswith(('.keystore','.jks','.idsig','.apk')) for k in n),'unexpected nested build file'
    assert all('bluebell' not in k.lower() for k in n),'old original character accidentally included'
    def exact_import(rel,suffix):
        src=project/rel
        importer=(project/(rel+'.import')).read_text()
        mapped=re.search(r'^path="res://([^"]+)"$',importer,re.M)
        assert mapped, 'missing import mapping '+rel
        dest=mapped.group(1)
        assert dest.startswith('.godot/imported/') and dest.endswith(suffix),'invalid import path '+rel
        cached=project/dest
        assert src.is_file() and cached.is_file(),'source/cache missing '+rel
        stamp=cached.with_suffix('.md5').read_text()
        expected_source=re.search(r'^source_md5="([a-f0-9]{32})"$',stamp,re.M)
        expected_dest=re.search(r'^dest_md5="([a-f0-9]{32})"$',stamp,re.M)
        assert expected_source and expected_dest,'invalid import cache stamp '+rel
        assert hashlib.md5(src.read_bytes()).hexdigest()==expected_source.group(1),'stale source import '+rel
        data=cached.read_bytes()
        assert hashlib.md5(data).hexdigest()==expected_dest.group(1),'changed cache import '+rel
        assert n.count('assets/'+dest)==1,'missing/duplicate packaged import '+rel
        assert z.read('assets/'+dest)==data,'APK imported resource differs from fresh source cache '+rel
        return 'assets/'+dest
    hero=exact_import('assets/local/my_melody.glb','.scn')
    assert [k for k in n if k.startswith('assets/.godot/imported/my_melody.glb-') and k.endswith('.scn')]==[hero],'unexpected personal character scene'
    for image in ('my_melody_0.png','my_melody_1.png'):
        exact_import('assets/local/'+image,'.ctex')
    print('Exact packed hero scene/textures match verified fresh GLB import.')
    assert not any(k.startswith('assets/assets/local/') and 'my_melody' not in k.lower() for k in n),'unexpected private local asset'
    assert any('boot-splash.png' in k for k in n),'missing custom boot splash'
    for image in ('thumbnails.png','style-plush.png','style-clay.png','style-anime.png','style-toy.png'):
        exact_import('assets/catalog/'+image,'.ctex')
    print('Catalog atlas and all four material previews match fresh source import stamps and packed bytes.')
    for shader in ('room_clay.gdshader','room_anime.gdshader','room_toy.gdshader'):
        assert any(shader in k for k in n),'missing visual style shader '+shader
    for script in ('scene/wardrobe','scene/wardrobe_accessories'):
        assert any('assets/'+script+suffix in n for suffix in ('.gdc','.gd')),'missing wardrobe runtime '+script
    for clip in ('breeze','invalid','pet','place','select'):
        assert any(k.startswith('assets/.godot/imported/'+clip+'.wav-') and k.endswith('.sample') for k in n),'packaged audio missing '+clip
    for font in ('Fraunces','Nunito'):
        assert len(z.read('assets/ui/type/'+font+'-OFL.txt'))>100,'missing font license'
with p.open('rb') as f:
    print(f'{p.name}: {p.stat().st_size:,} bytes; SHA-256 {hashlib.file_digest(f,"sha256").hexdigest()}')
print('Package ID/version, API 24–36, ARM64, signature, alignment, ZIP integrity, launcher, GL Compatibility and VIBRATE-only permission / no network passed.')
PY

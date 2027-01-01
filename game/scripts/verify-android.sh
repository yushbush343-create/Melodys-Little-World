#!/usr/bin/env bash
# Package structure/signature checks, not physical Android runtime tests.
set -euo pipefail
umask 077
: "${ANDROID_HOME:?Set ANDROID_HOME}"
apk="${1:?Pass personal QA APK}"
project="$(cd "$(dirname "$0")/.." && pwd -P)"
tools="$ANDROID_HOME/build-tools/36.1.0"
sig="$("$tools/apksigner" verify --verbose --print-certs "$apk")"
printf '%s\n' "$sig"
if [[ -n "${GODOT_ANDROID_KEYSTORE_DEBUG_PATH:-}" ]]; then
  : "${JAVA_HOME:?Set JAVA_HOME to verify the requested signer}"
  : "${GODOT_ANDROID_KEYSTORE_DEBUG_USER:?Missing local QA signing alias}"
  : "${GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD:?Missing local QA signing password}"
  expected_signer="$("$JAVA_HOME/bin/keytool" -exportcert -keystore "$GODOT_ANDROID_KEYSTORE_DEBUG_PATH" -storepass:env GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD -alias "$GODOT_ANDROID_KEYSTORE_DEBUG_USER" | sha256sum | cut -d' ' -f1)"
  grep -Fxiq "Signer #1 certificate SHA-256 digest: $expected_signer" <<<"$sig" || { echo 'Signed artifact does not match this QA identity.' >&2; exit 1; }
fi
grep -Fxq 'Verified using v2 scheme (APK Signature Scheme v2): true' <<<"$sig"
grep -Fxq 'Verified using v3 scheme (APK Signature Scheme v3): true' <<<"$sig"
"$tools/zipalign" -c -P 16 4 "$apk"
badging="$("$tools/aapt" dump badging "$apk")"
python3 "$project/scripts/check_android_manifest_identity.py" "$project/export_presets.cfg" "Android Personal GPT2" <<<"$badging"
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
# Generate the exact expected inventory from the current selected source,
# never from the APK names or from a caller-supplied allowlist.
audit="$(mktemp -d)"; trap 'rm -rf -- "$audit"' EXIT
godot="${GODOT_BIN:-godot}"
[[ "$("$godot" --version 2>/dev/null)" == '4.8.stable.official.6b1d9928d' ]]
timeout "${MLW_QA_TIMEOUT:-1800}" "$godot" --headless --path "$project" --script res://scripts/audit-authored-assets.gd -- "$audit/catalog.json" 2>&1 | tee "$audit/gate.log"
if grep -Eq 'SCRIPT ERROR|^ERROR:' "$audit/gate.log" || ! grep -Eq '^AUTHORED_ASSET_RESULT total=[1-9][0-9]* failed=0$' "$audit/gate.log"; then exit 1; fi
python3 - "$apk" "$project" "$audit/catalog.json" <<'PY'
from zipfile import ZipFile
import sys, pathlib, hashlib, re, json
p=pathlib.Path(sys.argv[1])
project=pathlib.Path(sys.argv[2])
authored=json.loads(pathlib.Path(sys.argv[3]).read_text())
assert all(not x for x in authored["missing"].values()),"source asset audit incomplete"
model=project/'assets/local/my_melody.glb'
with model.open('rb') as f:
    assert hashlib.file_digest(f,'sha256').hexdigest()=='e10aedf575db12a1ff6b420532fd8ce97846dc2e524f9cd50cc40057983dbb0a', 'full detail hero GLB mismatch (no LOD permitted)'
print('Source full-detail hero SHA256 verified (no LOD).')
# Pin exact author-approved QA11 atlas and QA2 four material preview paintings.
proofs={
 'thumbnails.png':'2c35aec57c924b5bd03e881020ee241a1687fd8418d1a38c179ae8e1b58ef1a8',
 'style-plush.png':'fcfd49c94249516981a271fe2c3b7c2aea07bbe14d3cf233a5da17130cefec01',
 'style-clay.png':'97640642b2e99664e711dfe9d0ae6cdc9c82b8a203d16b921d32b13a51458576',
 'style-anime.png':'b7b6a58197af42bd7326b3617c231660972250f2c5dc172b396bba9a2a832819',
 'style-toy.png':'f0cbe733f0c094c475b983f38a763a346d279da1036b1655256150a625da945d',
}
for name,sha in proofs.items():
    assert hashlib.sha256((project/'assets/catalog'/name).read_bytes()).hexdigest()==sha,'source catalog or style art changed: '+name
print('Original polished QA11 atlas and QA2 four style previews: all five exact SHA256 matched.')
with ZipFile(p) as z:
    assert z.testzip() is None,'corrupt payload'
    n=z.namelist()
    assert len(n)==len(set(n)),'duplicate APK archive entry'
    assert 'assets/project.binary' in n,'missing project'
    assert any(k.startswith('lib/arm64-v8a/') and 'godot' in k for k in n),'missing engine'
    notices=('licenses/Android-RUNTIME-NOTICES.txt','licenses/Apache-2.0.txt','licenses/Godot-LICENSE.txt','licenses/Godot-COPYRIGHT.txt','licenses/Godot-AUTHORS.md')
    for notice in notices:
        assert len(z.read('assets/'+notice))>100,'missing/empty notice '+notice
    assert not any(k.startswith(('assets/tests/','assets/scene/qa_', 'assets/ui/tests/')) for k in n), 'QA source file included'
    assert not any(k.startswith(('assets/scripts/','assets/qa_visual','assets/qa_viewport')) for k in n), 'QA-only harness leaked into production'
    assert all(not k.endswith(('.keystore','.jks','.p12','.pfx','.pem','.idsig','.apk')) for k in n),'unexpected nested build file'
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
    # Copy every expected authored scene/preview/wardrobe/sticker by exact
    # source bytes, not a loose count or presence-only sanity test.
    names=set(n)
    checked=0
    for group, paths in authored['groups'].items():
        assert len(paths)==authored['counts'][group]==len(set(paths)),group
        if group=='songs':
            for relative in paths:exact_import(relative,'.oggvorbisstr')
            print('All authored songs match source import stamps and packed bytes:',len(paths))
            continue
        for relative in paths:
            source=project/relative
            packed='assets/'+relative
            assert packed in names and source.is_file(),'missing authored asset '+relative
            info=z.getinfo(packed)
            assert info.file_size==source.stat().st_size,'authored size differs '+relative
            with source.open('rb') as f:source_hash=hashlib.file_digest(f,'sha256').digest()
            with z.open(info) as f:packed_hash=hashlib.file_digest(f,'sha256').digest()
            assert source_hash==packed_hash,'authored bytes differ '+relative
            checked+=1
        print('Exact authored',group,len(paths),'source/pack byte matches')
    print('Total direct authored resource byte matches:',checked)
    hero=exact_import('assets/local/my_melody.glb','.scn')
    assert [k for k in n if k.startswith('assets/.godot/imported/my_melody.glb-') and k.endswith('.scn')]==[hero],'unexpected personal character scene'
    personal_textures={'my_melody_0.png':'d011028be81f3f7b0c8ba84f55e4745670ab77eb29581b8dbd418dd4e6bd2488','my_melody_1.png':'e72cfd9b3dc73e6371517098082c05ff375da68516bad609994e14d4c2010f08'}
    for image,sha in personal_textures.items():
        assert hashlib.sha256((project/'assets/local'/image).read_bytes()).hexdigest()==sha,'private texture identity mismatch '+image
        exact_import('assets/local/'+image,'.ctex')
    print('Exact packed hero scene/textures match verified fresh GLB import.')
    # A successful boot with the original must not mask an omitted Collector.
    entries=json.loads((project/'assets/atelier/index.json').read_text(encoding='utf-8'))
    assert [row['id'] for row in entries]==[f'atelier_{i:02d}' for i in range(1,61)],'the 60-Collector source index is incomplete'
    seen=set()
    for row in entries:
        name=row['file']
        assert pathlib.PurePosixPath(name).name==name and name.endswith('.glb'),'invalid Collector file in index'
        seen.add(exact_import('assets/atelier/'+name,'.scn'))
    assert len(seen)==60,'Collector imports alias one another'
    print('Exact packed scenes for all 60 Collector GLBs match the imported source.')
    for prefix, count in (('sticker_',101),('photo_',60),('pose_',60),('set_',40),('guest_',60)):
        names=[x for x in n if x.startswith('assets/assets/play/'+prefix) and x.endswith('.res')]
        assert len(names)==len(set(names))==count,(prefix,count,len(names))
        for packed in names:
            src=project/packed.removeprefix('assets/')
            assert src.is_file() and src.stat().st_size>100, 'missing source picture '+packed
            assert z.read(packed)==src.read_bytes(),'packed picture differs from verified source: '+packed
    print('All studio stickers, frames and thumbnails, pose/set menu pictures and guest portraits match their baked source bytes.')
    assert not any(k.startswith('assets/assets/local/') and 'my_melody' not in k.lower() for k in n),'unexpected private local asset'
    assert any('boot-splash.png' in k for k in n),'missing custom boot splash'
    for image in ('thumbnails.png','style-plush.png','style-clay.png','style-anime.png','style-toy.png'):
        exact_import('assets/catalog/'+image,'.ctex')
    print('Catalog atlas and all four material previews match fresh source import stamps and packed bytes.')
    for shader in ('room_clay.gdshader','room_anime.gdshader','room_toy.gdshader','fabric_ink.gdshader','fabric_ink_toon.gdshader','fabric_ink.gdshaderinc'):
        assert any(shader in k for k in n),'missing visual style shader '+shader
    for script in ('play/studio','play/codes','play/album','play/studio_data','ui/play/studio_pages','ui/play/photo_view','scene/atelier_poses','scene/wardrobe','scene/wardrobe_accessories','core/fabric_patterns','scene/surface_stickers','scene/wardrobe_garments','ui/stitch_canvas','ui/stitch_studio','scene/character_motion','scene/character_collection','ui/character_studio'):
        assert any('assets/'+script+suffix in n for suffix in ('.gdc','.gd')),'missing required runtime '+script
    for clip in ('breeze','invalid','pet','place','select'):
        assert any(k.startswith('assets/.godot/imported/'+clip+'.wav-') and k.endswith('.sample') for k in n),'packaged audio missing '+clip
    for font in ('Fraunces','Nunito'):
        assert len(z.read('assets/ui/type/'+font+'-OFL.txt'))>100,'missing font license'
with p.open('rb') as f:
    print(f'{p.name}: {p.stat().st_size:,} bytes; SHA-256 {hashlib.file_digest(f,"sha256").hexdigest()}')
print('Package ID/version, API 24–36, ARM64, signature, alignment, ZIP integrity, launcher, GL Compatibility and VIBRATE-only permission / no network passed.')
PY

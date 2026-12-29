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
grep -Fq "package: name='dev.melodyslittleworld.personal.qa1' versionCode='4' versionName='0.2.0-qa1'" <<<"$badging"
grep -Fxq "native-code: 'arm64-v8a'" <<<"$badging"
grep -Fxq "targetSdkVersion:'36'" <<<"$badging"
grep -Fxq "sdkVersion:'24'" <<<"$badging"
permissions="$(grep -E '^uses-permission(-sdk-[0-9]+)?:' <<<"$badging" || true)"
if [[ "$permissions" != "uses-permission: name='android.permission.VIBRATE'" ]]; then
  echo 'Unexpected permission set; only opt-in haptics (VIBRATE) is allowed.' >&2; exit 1
fi
manifest="$("$tools/aapt" dump xmltree "$apk" AndroidManifest.xml)"
for expected in 'android.intent.action.MAIN' 'android.intent.category.LAUNCHER' 'com.godot.game.GodotAppLauncher' 'org.godotengine.rendering.method' 'gl_compatibility'; do
  grep -Fq "$expected" <<<"$manifest" || { echo "Manifest missing: $expected" >&2; exit 1; }
done
python3 - "$apk" "$project" <<'PY'
from zipfile import ZipFile
import sys, pathlib, hashlib
p=pathlib.Path(sys.argv[1])
project=pathlib.Path(sys.argv[2])
model=project/'assets/local/my_melody.glb'
with model.open('rb') as f:
    assert hashlib.file_digest(f,'sha256').hexdigest()=='e10aedf575db12a1ff6b420532fd8ce97846dc2e524f9cd50cc40057983dbb0a', 'full detail hero GLB mismatch (no LOD permitted)'
print('Source full-detail hero SHA256 verified (no LOD).')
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
    models=[k for k in n if k.startswith('assets/.godot/imported/my_melody.glb-') and k.endswith('.scn')]
    assert len(models)==1,'missing or duplicate imported personal character scene'
    resources=[k for k in n if k.startswith('assets/.godot/imported/my_melody') and k.endswith(('.scn','.ctex'))]
    for k in resources:
        cached=project/k.removeprefix('assets/')
        if cached.is_file():
            assert cached.read_bytes()==z.read(k),'APK model resource differs from source import '+k
    if all((project/k.removeprefix('assets/')).is_file() for k in resources):
        print('Exact packed hero scene/textures match frozen GLB import bytes.')
    else:
        print('Import-cache comparison unavailable; run export from source to verify exact imported resources.')
    assert not any(k.startswith('assets/assets/local/') and 'my_melody' not in k.lower() for k in n),'unexpected private local asset'
    assert any('boot-splash.png' in k for k in n),'missing custom boot splash'
    for image in ('thumbnails.png','style-plush.png','style-clay.png'):
        matches=[k for k in n if k.startswith('assets/.godot/imported/'+image+'-') and k.endswith('.ctex')]
        assert len(matches)==1,'missing/duplicate real catalog/style preview '+image
        k=matches[0]
        cached=project/k.removeprefix('assets/')
        if cached.is_file():
            assert cached.read_bytes()==z.read(k),'packed preview mismatch '+image
    print('Catalog atlas and both materials preview texture resources present.')
    assert any('room_clay.gdshader' in k for k in n),'missing clay visual style shader'
    for clip in ('breeze','invalid','pet','place','select'):
        assert any(k.startswith('assets/.godot/imported/'+clip+'.wav-') and k.endswith('.sample') for k in n),'packaged audio missing '+clip
    for font in ('Fraunces','Nunito'):
        assert len(z.read('assets/ui/type/'+font+'-OFL.txt'))>100,'missing font license'
with p.open('rb') as f:
    print(f'{p.name}: {p.stat().st_size:,} bytes; SHA-256 {hashlib.file_digest(f,"sha256").hexdigest()}')
print('Package ID/version, API 24–36, ARM64, signature, alignment, ZIP integrity, launcher, GL Compatibility and VIBRATE-only permission / no network passed.')
PY

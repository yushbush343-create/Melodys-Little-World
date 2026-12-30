# Personal build — native Android QA

This project is **private personal testing only**. It contains a personal character asset and is not intended for publishing to public GitHub or stores. Do not publicly redistribute the character asset or APK. Original public project and signing identity remain separate.

- Application ID: dev.melodyslittleworld.personal.qa22b, version 0.3.3-qa22b (9). Android 7+ (min API 24), target API 36, ARM64 only, Godot GL Compatibility.
- Official Godot 4.8.stable.official.6b1d9928d editor and [matching standard export templates](https://github.com/godotengine/godot-builds/releases/tag/4.8-stable). Archive SHA-256 b8469c093e25fab3b78c8e3e12474cd962550116ba363eac7bb83adc9c730c78, debug template SHA-256 1814b37b1cb96da6ea6215fefeba2fe48c352f6c1c1a082493dc2bd2031cb023.
- Java 21 tested, Android SDK platform 36 rev 2, build-tools 36.1.0, platform-tools 37.0.4, official CLI tools 17093898, Python 3.11+, Bash, unzip.
- No Gradle build, NDK, release credential, cloud compute service, or Internet permission. The only allowed Android permission is VIBRATE, a normal permission for optional touch feedback. Haptics start disabled and can be enabled in the game.

Install editor, matching Android template at `${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/4.8.stable/android_debug.apk`, JDK and [Android SDK packages](https://developer.android.com/studio#command-tools). On Linux configure JAVA_HOME and ANDROID_HOME. Keep local private signing keys outside project/source archives, and retain the same QA signing key if you wish to update installed personal APKs later.

Example independent QA22 signing setup (run once, outside the project):

```bash
export GODOT_ANDROID_KEYSTORE_DEBUG_PATH="$HOME/.local/share/mlw-personal-qa22/local.keystore"
export GODOT_ANDROID_KEYSTORE_DEBUG_USER=personalqa22
umask 077
mkdir -p "$(dirname "$GODOT_ANDROID_KEYSTORE_DEBUG_PATH")"
read -r -s -p 'QA password: ' GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD; echo
export GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD
"$JAVA_HOME/bin/keytool" -genkeypair -alias "$GODOT_ANDROID_KEYSTORE_DEBUG_USER" \
  -keystore "$GODOT_ANDROID_KEYSTORE_DEBUG_PATH" \
  -storepass:env GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD \
  -keypass:env GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD \
  -keyalg RSA -keysize 3072 -validity 3650 -dname 'CN=Melodys Little World Personal QA'
```

From private project root:

```bash
./scripts/export-android.sh ../builds/Melodys-Little-World-Personal-QA22B.apk
unset GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD
```

Verifier checks the exact APK ID/version, ABI, API, permissions, V2/V3 signing via apksigner, APK alignment, notices, absence of QA files, and absence of old Bluebell asset paths, all five audio resources, polished catalog atlas (must not revert to QA1, with exact packed texture equality), and the exact retained full-detail My Melody GLB SHA-256 e10aedf575db12a1ff6b420532fd8ce97846dc2e524f9cd50cc40057983dbb0a. Then host Godot launches the exact extracted project from APK and executes the current world runtime/store, Phase1 integration, catalog/sandbox placement, room templates/styles, camera modes, all four rendered style previews, wardrobe and underlying model fidelity, independent furniture color regions, appearance save migration/runtime, graphics, and HUD/menu checks in isolated user-data directories. The Phase0 singleton integration and runtime-save test files remain for historical QA only, superseded by Phase1 integration and world runtime tests due to the multi-world storage architecture. Other compatible Phase0 tests still run. This tests real packed resources, not physical phone rendering. Install on the Tecno Spark 10 Pro, test in airplane mode, camera/controls, character animation and foreground/background behavior. Create two named worlds, switch templates, place floor/table/wall-supported objects, adjust rotation and scale, favorite/search the catalog, save both layouts, force-close and reopen, and confirm each world restores separately. Compare all four room styles (character geometry/appearance should stay intact); equip and remove each wardrobe role, adjust character/furniture colors, switch worlds and verify distinct appearance choices survive restart. Try camera transitions and follow modes, ensuring the original hero is not altered. Check 3D scale and haptics in Settings. Confirm no action requires an internet connection. Measure FPS/thermal/memory on the phone; headless host results cannot prove mobile performance. Do not uninstall an existing install casually if it contains saved data. The earlier public and personal QA APKs can coexist because the application IDs differ. The previous local signing key was lost when the environment reset, so QA22 deliberately uses a distinct app ID rather than attempting an incompatible update. Saves are separate.

## QA21 acceptance (retained in QA22)

QA22 deliberately installs beside QA21 and earlier builds; do not uninstall the old app if it holds rooms you want to keep. Private worlds and signing keys are neither exported nor synchronized. The QA21 gate uses schema v4, and reads available v2/v3 rooms *within* its own app storage; this is not a cross-package transfer.

The default gate now includes the 16 × 16 fabric editor/rendering tests, actual furniture-surface patch tests, v2/v3 migration and corruption/restore tests, exact Main + HUD interaction, and phone-layout Stitch Studio tests. Existing wardrobe checks now require all four distinct dresses **in addition** to the 14 prior accessories, without changing the original 119 mesh nodes or 142,214 triangles. The verifier requires exact imported hero/textures, approved catalog atlas and all four preview images, the fabric shaders/shared include, and the runtime scripts for outfits, decals and editor. From source import to final packed acceptance it fingerprints both production inputs and tests to reject concurrent changes.

**Phone smoke test:** Install separately, turn on airplane mode, choose an outfit, then select a Ribbon stool in Arrange. Paint a heart on the *cushion* with Stitch pad and Apply; make sure the frame stays the same. Choose a sticker, press Place on item and tap the visible seat. Rotate, resize, change style and reopen the world. The pattern, sticker and chosen outfit should all remain; test back/cancel and undo too. Only the phone can confirm actual touch placement, native GLES behavior, frame pacing, thermals, and Android suspend/resume.

## QA22 acceptance

QA22 expands the character wardrobe and animation collection; its default appearance must remain the exact private source model, while optional designs are composed on the same original mesh. It uses a separately signed offline ARM64 package and new local room storage. The source/packed regression suite retains every QA21 test; additionally it verifies the 37 accessory/outfit selections, all nine dress choices, ten character design profiles (one original and nine actual silhouette variants over the preserved hero), persisted idle/mood/gait settings, transient emote ownership, and the 360-case live idle/emote matrix, and original art identity. No private model, generated preview, screenshot, signed APK, key or saves should be included in the public repo.

Physical Android testing is not represented by host Godot/WebGL proof. Test selecting a design, changing only its wardrobe dye, choosing an idle loop and an emote, and then restarting the package to ensure the chosen style and idle restore. Verify outfit fit during walk, wave and hop, foreground/background, and native rendering comfort.

## QA22B direct-play revision

QA22B is a separately installable correction to the privately retained QA22 baseline. It uses version 0.3.3-qa22b, code 9, and the same local QA22 signing identity. Previous personal installs and their data remain untouched. The baseline gate remains fully exercised. New checks must verify the initial standing pose and animation buttons actually drive the currently controlled character outside the fitting studio, and verify modal isolation, cancellation, locomotion/jump, save behavior, and return to the desired stance. Actual physical phone test still pending.

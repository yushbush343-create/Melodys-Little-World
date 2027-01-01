"""Host-only tests for the Android package identity gate. No SDK, keys or private assets."""
import tempfile
import unittest
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "scripts"))
from check_android_manifest_identity import verify_identity

class AndroidIdentityTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.preset = Path(self.tmp.name) / "export_presets.cfg"
        self.label = "Android Personal QA22B"
        self.pkg = "dev.melodyslittleworld.personal.qa22b"
        self.write("35", "0.3.29-qa22b")

    def write(self, code, name):
        self.preset.write_text(
            '[preset.0]\nname="Web"\nplatform="Web"\n'
            '[preset.0.options]\nversion/code=1\nversion/name="x"\n'
            f'[preset.1]\nname="{self.label}"\nplatform="Android"\n'
            f'[preset.1.options]\nversion/code={code}\nversion/name="{name}"\n'
            f'package/unique_name="{self.pkg}"\n', encoding="utf-8")

    def badging(self, code="35", name="0.3.29-qa22b", pkg=None):
        return f"package: name='{pkg or self.pkg}' versionCode='{code}' versionName='{name}' platformBuildVersionName='16'\nsdkVersion:'24'\n"

    def test_current_target_and_future_shifts(self):
        verify_identity(self.preset, self.label, self.badging())
        self.write("40", "0.4.0-qa22b")
        verify_identity(self.preset, self.label, self.badging("40", "0.4.0-qa22b"))

    def test_stale_source_version_rejected(self):
        with self.assertRaises(ValueError):
            verify_identity(self.preset, self.label, self.badging("33", "0.3.27-qa22b"))
        with self.assertRaises(ValueError):
            verify_identity(self.preset, self.label, self.badging("35", "0.3.28-qa22b"))
        with self.assertRaises(ValueError):
            verify_identity(self.preset, self.label, self.badging("34"))

    def test_wrong_or_ambiguous_package_rejected(self):
        for raw in (self.badging(pkg="not.melodys.game"), "", self.badging()+self.badging()):
            with self.subTest(raw=raw), self.assertRaises(ValueError):
                verify_identity(self.preset, self.label, raw)

    def test_unapproved_package_in_preset_is_not_a_release_success(self):
        self.pkg = "org.someone.else"
        self.write("35", "0.3.29-qa22b")
        with self.assertRaises(ValueError):
            verify_identity(self.preset, self.label, self.badging())

    def test_gpt2_approved_separate_target(self):
        self.label = "Android Personal GPT2"
        self.pkg = "dev.melodyslittleworld.personal.gpt2"
        self.write("34", "0.3.28-gpt2-wip")
        verify_identity(self.preset, self.label, self.badging("34", "0.3.28-gpt2-wip"))
        self.write("35", "0.3.29-gpt2")
        verify_identity(self.preset, self.label, self.badging("35", "0.3.29-gpt2"))
        with self.assertRaises(ValueError):
            verify_identity(self.preset, self.label, self.badging("35", "0.3.29-gpt2", "dev.melodyslittleworld.personal.qa22b"))

    def test_cross_wired_target_is_rejected_even_when_badging_matches(self):
        old = "dev.melodyslittleworld.personal.qa22b"
        new = "dev.melodyslittleworld.personal.gpt2"
        for self.label, self.pkg in [("Android Personal GPT2", old), ("Android Personal QA22B", new), ("Unreviewed Android", new)]:
            with self.subTest(label=self.label, pkg=self.pkg):
                self.write("35", "0.3.29-gpt2")
                with self.assertRaises(ValueError):
                    verify_identity(self.preset, self.label, self.badging("35", "0.3.29-gpt2"))

    def test_missing_or_non_android_preset_rejected(self):
        for label in ("Android (stale)", "Web"):
            with self.subTest(label=label), self.assertRaises(ValueError):
                verify_identity(self.preset, label, self.badging())

if __name__ == "__main__":
    unittest.main()

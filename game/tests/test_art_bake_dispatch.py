"""Protect runtime string dispatch for finds, secret floors and picture frames."""
from pathlib import Path
import re
import unittest

SCRIPTS = Path(__file__).resolve().parent.parent / "scripts"


class ArtBakeDispatch(unittest.TestCase):
    def test_no_accidental_method_override_in_tailor_chain(self):
        ancestor = SCRIPTS / "brew_tailor.gd"
        lineage = []
        while ancestor:
            source = ancestor.read_text()
            lineage.append((ancestor.name, source))
            base = re.search(r'^extends "res://scripts/([^"]+)"', source, re.M)
            ancestor = SCRIPTS / base[1] if base else None
        owners = {}
        # These are the actual common virtual entry point and two explicitly
        # delegating extensions, not unrelated designs sharing a helper name.
        intentional = {("craft_tailor.gd", "c"), ("brew_tailor.gd", "fish")}
        for name, source in reversed(lineage):
            for method in re.findall(r"^func (\w+)\(", source, re.M):
                if method != "make" and (name, method) not in intentional:
                    self.assertNotIn(method, owners, f"{name}.{method} collides with {owners.get(method)}")
                owners[method] = name
        self.assertIn("frame_design_biscuit", owners)
        self.assertIn("secret_floor_biscuit", owners)
        self.assertIn("f_comb", owners)
        self.assertIn("secret_floor_comb", owners)

    def test_one_prefix_per_dynamic_dispatch_domain(self):
        for script, prefix in [("frame_tailor.gd","frame_design_"),("magic_tailor.gd","secret_floor_"),("find_tailor.gd","f_"),("brew_tailor.gd","drink_glass_")]:
            source=(SCRIPTS / script).read_text()
            self.assertIn(f'call("{prefix}"+',source)
            self.assertRegex(source,rf"(?m)^func {prefix}[a-z]+\(")
        # Prize/race intentionally dispatch zero-argument arcade pieces by g_.
        # A future drink shape must never look like that broad tool handler.
        self.assertNotRegex((SCRIPTS / "brew_tailor.gd").read_text(), r"(?m)^func g_")


if __name__=="__main__":
    unittest.main()

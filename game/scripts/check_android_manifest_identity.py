#!/usr/bin/env python3
"""Check the signed APK's aapt identity against the selected Android export preset."""
import configparser
import json
import re
import sys
from pathlib import Path

def verify_identity(path, label, badging):
    cfg = configparser.ConfigParser(interpolation=None)
    with Path(path).open(encoding="utf-8") as f:
        cfg.read_file(f)
    presets = [name for name in cfg if re.fullmatch(r"preset\.\d+", name)
               and cfg[name].get("platform") == '"Android"'
               and cfg[name].get("name") == json.dumps(label)]
    if len(presets) != 1:
        raise ValueError("Expected exactly one named Android export preset")
    options = cfg[presets[0] + ".options"]
    expected = (json.loads(options["package/unique_name"]), options["version/code"],
                json.loads(options["version/name"]))
    approved = {
        "Android Personal QA22B": "dev.melodyslittleworld.personal.qa22b",
        "Android Personal GPT2": "dev.melodyslittleworld.personal.gpt2",
    }
    if label not in approved or expected[0] != approved[label]:
        raise ValueError("Unexpected personal game package ID for the explicit export target")
    if not re.fullmatch(r"[1-9]\d*", expected[1]) or not all(expected):
        raise ValueError("Invalid package identity in Android export preset")
    pkg_lines = [line for line in badging.splitlines() if line.startswith("package: ")]
    if len(pkg_lines) != 1:
        raise ValueError("aapt did not report exactly one package")
    attrs = dict(re.findall(r"(?:^| )([A-Za-z]+)='([^']*)'", pkg_lines[0]))
    actual = tuple(attrs.get(k) for k in ("name", "versionCode", "versionName"))
    if actual != expected:
        raise ValueError(f"APK identity {actual!r} differs from export preset {expected!r}")

if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit("Usage: check_android_manifest_identity.py export_presets.cfg preset-name < aapt-badging")
    try:
        verify_identity(sys.argv[1], sys.argv[2], sys.stdin.read())
    except (OSError, ValueError, KeyError, configparser.Error) as exc:
        sys.exit(f"Android identity check failed: {exc}")

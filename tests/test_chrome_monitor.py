import json
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import chrome_monitor


class TestChromeMonitor(unittest.TestCase):
    def test_save_and_load_active_profiles_filters_ignored(self):
        with tempfile.TemporaryDirectory() as tmp:
            cfg = Path(tmp) / "active_profiles.json"
            with patch.object(chrome_monitor, "CONFIG_PATH", str(cfg)):
                chrome_monitor.save_active_profiles(["Default", "Profile 2", "System Profile", "Guest Profile"])
                loaded = chrome_monitor.load_active_profiles()
                self.assertEqual(loaded, ["Default", "Profile 2"])

    def test_missing_extension_paths_detects_disabled_or_removed(self):
        with tempfile.TemporaryDirectory() as tmp:
            ext_dir = Path(tmp) / "my_ext"
            ext_dir.mkdir()
            snapshot = {
                "Default": {
                    "ext1": {"path": str(ext_dir), "name": "Source Genius", "enabled": True}
                }
            }
            with patch.object(chrome_monitor, "get_unpacked_extensions", return_value={}):
                missing = chrome_monitor.missing_extension_paths("Default", snapshot)
                self.assertEqual(missing, [str(ext_dir)])


if __name__ == "__main__":
    unittest.main()

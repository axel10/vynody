#!/usr/bin/env python3
"""Unit tests for scripts/update_manifest.py."""

from __future__ import annotations

import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import update_manifest  # noqa: E402


class UpdateManifestTests(unittest.TestCase):
    def test_initializes_manifest_and_updates_only_present_platforms(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            manifest_path = root / "updates.json"
            assets_dir = root / "release_assets"
            assets_dir.mkdir()
            (assets_dir / "vynody-windows-3.11.5-setup.exe").write_text("x")
            (assets_dir / "vynody-android-3.11.5-arm64-v8a.apk").write_text("x")
            (assets_dir / "vynody-ios-3.11.5.zip").write_text("x")  # ignored

            code = update_manifest.main(
                [
                    "--manifest",
                    str(manifest_path),
                    "--assets-dir",
                    str(assets_dir),
                    "--tag",
                    "v3.11.5",
                    "--repo",
                    "axel10/vynody",
                ]
            )
            self.assertEqual(code, 0)

            data = json.loads(manifest_path.read_text(encoding="utf-8"))
            self.assertEqual(data["schemaVersion"], 1)
            self.assertEqual(
                set(data["channels"]["stable"].keys()),
                {"android", "windows"},
            )
            self.assertEqual(data["channels"]["beta"], {})
            self.assertEqual(
                data["channels"]["stable"]["windows"]["version"],
                "3.11.5",
            )
            self.assertEqual(
                data["channels"]["stable"]["windows"]["url"],
                "https://github.com/axel10/vynody/releases/tag/v3.11.5",
            )

    def test_incremental_beta_update_preserves_other_platforms_and_stable(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            manifest_path = root / "updates.json"
            manifest_path.write_text(
                json.dumps(
                    {
                        "schemaVersion": 1,
                        "updatedAt": "2026-12-01T00:00:00Z",
                        "channels": {
                            "stable": {
                                "windows": {
                                    "version": "3.11.5",
                                    "url": "https://github.com/axel10/vynody/releases/tag/v3.11.5",
                                },
                                "macos": {
                                    "version": "3.11.5",
                                    "url": "https://github.com/axel10/vynody/releases/tag/v3.11.5",
                                },
                            },
                            "beta": {
                                "macos": {
                                    "version": "3.12.0-beta.1",
                                    "url": "https://github.com/axel10/vynody/releases/tag/v3.12.0-beta.1",
                                }
                            },
                        },
                    }
                ),
                encoding="utf-8",
            )

            assets_dir = root / "release_assets"
            assets_dir.mkdir()
            (assets_dir / "vynody-windows-3.12.0-beta.2.zip").write_text("x")

            code = update_manifest.main(
                [
                    "--manifest",
                    str(manifest_path),
                    "--assets-dir",
                    str(assets_dir),
                    "--tag",
                    "v3.12.0-beta.2",
                    "--repo",
                    "axel10/vynody",
                ]
            )
            self.assertEqual(code, 0)

            data = json.loads(manifest_path.read_text(encoding="utf-8"))
            # Stable untouched
            self.assertEqual(data["channels"]["stable"]["windows"]["version"], "3.11.5")
            self.assertEqual(data["channels"]["stable"]["macos"]["version"], "3.11.5")
            # Beta macOS preserved, Windows updated, Linux/Android not added
            self.assertEqual(
                set(data["channels"]["beta"].keys()),
                {"macos", "windows"},
            )
            self.assertEqual(
                data["channels"]["beta"]["macos"]["version"],
                "3.12.0-beta.1",
            )
            self.assertEqual(
                data["channels"]["beta"]["windows"]["version"],
                "3.12.0-beta.2",
            )


if __name__ == "__main__":
    unittest.main()

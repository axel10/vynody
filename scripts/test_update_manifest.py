#!/usr/bin/env python3
"""Unit tests for scripts/update_manifest.py."""

from __future__ import annotations

import hashlib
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
            (assets_dir / "vynody-windows-3.11.5.zip").write_bytes(b"zip")
            notes = root / "release_notes.md"
            notes.write_text(
                "## What's New / 更新日志\n### 🇬🇧 English\n#### Added:\n- A\n"
                "### 🇨🇳 中文\n#### 新增：\n- 甲\n---\n## 📦 Downloads / 下载\nold.zip",
                encoding="utf-8",
            )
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
                    "--release-notes",
                    str(notes),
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
            windows = data["channels"]["stable"]["windows"]
            self.assertEqual(windows["releaseNotes"], {"zh": "新增：\n• 甲", "en": "Added:\n• A"})
            self.assertEqual(windows["assets"], {
                "portable": {"size": 3, "sha256": hashlib.sha256(b"zip").hexdigest()},
                "setup": {"size": 1, "sha256": hashlib.sha256(b"x").hexdigest()},
            })
            self.assertNotIn("assets", data["channels"]["stable"]["android"])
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
            (assets_dir / "vynody-windows-3.11.5-setup.exe").write_text("old")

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
            windows = data["channels"]["beta"]["windows"]
            self.assertEqual(list(windows["assets"]), ["portable"])
            self.assertNotIn("releaseNotes", windows)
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

    def test_mismatched_windows_package_does_not_advance_channel(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "vynody-windows-3.11.5.zip").write_bytes(b"old")
            manifest = root / "updates.json"
            update_manifest.main(["--manifest", str(manifest), "--assets-dir", tmp,
                                  "--repo", "axel10/vynody", "--tag", "3.12.0"])
            self.assertFalse(manifest.exists())

    def test_notes_without_translation_or_changelog(self):
        with tempfile.TemporaryDirectory() as tmp:
            notes = Path(tmp) / "notes.md"
            notes.write_text("### 🇨🇳 中文\n#### 修复：\n- 音频\n---\n", encoding="utf-8")
            self.assertEqual(update_manifest.release_notes(notes), {"zh": "修复：\n• 音频"})
            notes.write_text("# Release Notes\n\n## 📦 Downloads / 下载\nlink", encoding="utf-8")
            self.assertEqual(update_manifest.release_notes(notes), {})


if __name__ == "__main__":
    unittest.main()

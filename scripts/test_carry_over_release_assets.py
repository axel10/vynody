#!/usr/bin/env python3
"""Unit tests for scripts/carry_over_release_assets.py."""

from __future__ import annotations

import sys
import tempfile
import unittest
from pathlib import Path
from typing import Any

sys.path.insert(0, str(Path(__file__).resolve().parent))
import carry_over_release_assets as carry_over  # noqa: E402


def _make_asset(name: str, tag: str) -> dict[str, Any]:
    return {
        "name": name,
        "url": f"https://api.github.com/repos/axel10/vynody/releases/assets/{name}",
        "browser_download_url": f"https://github.com/axel10/vynody/releases/download/{tag}/{name}",
    }


class CarryOverReleaseAssetsTests(unittest.TestCase):
    def test_skips_fetch_when_all_platforms_present(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            new_dir = root / "new_assets"
            rel_dir = root / "release_assets"
            new_dir.mkdir()
            rel_dir.mkdir()
            for fname in (
                "vynody-android-3.13.1-arm64-v8a.apk",
                "vynody-windows-3.13.1-setup.exe",
                "vynody-macos-3.13.1.dmg",
                "vynody-linux-3.13.1-amd64.deb",
                "vynody-ios-3.13.1.zip",
            ):
                (new_dir / fname).write_text("new")
                (rel_dir / fname).write_text("new")

            called = False

            def _should_not_fetch(*args: Any, **kwargs: Any) -> list[dict[str, Any]]:
                nonlocal called
                called = True
                return []

            result = carry_over.carry_over_assets(
                new_assets_dir=new_dir,
                release_assets_dir=rel_dir,
                repo="axel10/vynody",
                current_tag="v3.13.1",
                is_prerelease=False,
                releases_fetcher=_should_not_fetch,
            )
            self.assertFalse(called)
            self.assertEqual(result, {})

    def test_stable_windows_only_release_carries_over_only_from_stable(self) -> None:
        releases = [
            # Draft should be ignored
            {
                "tag_name": "v3.13.2",
                "draft": True,
                "prerelease": False,
                "assets": [_make_asset("vynody-macos-3.13.2.dmg", "v3.13.2")],
            },
            # Current tag should be ignored
            {
                "tag_name": "v3.13.1",
                "draft": False,
                "prerelease": False,
                "assets": [_make_asset("vynody-macos-3.13.1.dmg", "v3.13.1")],
            },
            # Prerelease should be ignored for a stable release
            {
                "tag_name": "v3.13.1-beta.1",
                "draft": False,
                "prerelease": True,
                "assets": [
                    _make_asset("vynody-macos-3.13.1-beta.1.dmg", "v3.13.1-beta.1"),
                    _make_asset("vynody-android-3.13.1-beta.1-arm64-v8a.apk", "v3.13.1-beta.1"),
                ],
            },
            # Previous stable (partial: macos + linux only)
            {
                "tag_name": "v3.13.0",
                "draft": False,
                "prerelease": False,
                "assets": [
                    _make_asset("vynody-windows-3.13.0-setup.exe", "v3.13.0"),
                    _make_asset("vynody-macos-3.13.0.dmg", "v3.13.0"),
                    _make_asset("vynody-linux-3.13.0-amd64.deb", "v3.13.0"),
                    _make_asset("vynody-linux-3.13.0.AppImage", "v3.13.0"),
                ],
            },
            # Earlier stable (provides android + ios)
            {
                "tag_name": "v3.12.9",
                "draft": False,
                "prerelease": False,
                "assets": [
                    _make_asset("vynody-android-3.12.9-arm64-v8a.apk", "v3.12.9"),
                    _make_asset("vynody-android-3.12.9-armeabi-v7a.apk", "v3.12.9"),
                    _make_asset("vynody-macos-3.12.9.dmg", "v3.12.9"),
                    _make_asset("vynody-ios-3.12.9.zip", "v3.12.9"),
                ],
            },
        ]

        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            new_dir = root / "new_assets"
            rel_dir = root / "release_assets"
            new_dir.mkdir()
            rel_dir.mkdir()
            (new_dir / "vynody-windows-3.13.1-setup.exe").write_text("win-new")
            (rel_dir / "vynody-windows-3.13.1-setup.exe").write_text("win-new")

            def _fake_download(
                asset: dict[str, Any], dest: Path, **kwargs: Any
            ) -> None:
                dest.write_text(f"downloaded:{asset['name']}")

            carried = carry_over.carry_over_assets(
                new_assets_dir=new_dir,
                release_assets_dir=rel_dir,
                repo="axel10/vynody",
                current_tag="v3.13.1",
                is_prerelease=False,
                releases_fetcher=lambda *a, **kw: releases,
                asset_downloader=_fake_download,
            )

            self.assertEqual(
                carried,
                {
                    "android": (
                        "v3.12.9",
                        [
                            "vynody-android-3.12.9-arm64-v8a.apk",
                            "vynody-android-3.12.9-armeabi-v7a.apk",
                        ],
                    ),
                    "macos": ("v3.13.0", ["vynody-macos-3.13.0.dmg"]),
                    "linux": (
                        "v3.13.0",
                        [
                            "vynody-linux-3.13.0-amd64.deb",
                            "vynody-linux-3.13.0.AppImage",
                        ],
                    ),
                    "ios": ("v3.12.9", ["vynody-ios-3.12.9.zip"]),
                },
            )

            # new_assets must remain untouched (Windows only!)
            self.assertEqual(
                sorted(p.name for p in new_dir.iterdir()),
                ["vynody-windows-3.13.1-setup.exe"],
            )
            # release_assets must have new Windows + carried-over platforms
            self.assertEqual(
                sorted(p.name for p in rel_dir.iterdir()),
                [
                    "vynody-android-3.12.9-arm64-v8a.apk",
                    "vynody-android-3.12.9-armeabi-v7a.apk",
                    "vynody-ios-3.12.9.zip",
                    "vynody-linux-3.13.0-amd64.deb",
                    "vynody-linux-3.13.0.AppImage",
                    "vynody-macos-3.13.0.dmg",
                    "vynody-windows-3.13.1-setup.exe",
                ],
            )

    def test_prerelease_can_carry_over_from_both_prerelease_and_stable(self) -> None:
        releases = [
            {
                "tag_name": "v3.14.0-beta.1",
                "draft": False,
                "prerelease": True,
                "assets": [
                    _make_asset("vynody-macos-3.14.0-beta.1.dmg", "v3.14.0-beta.1"),
                ],
            },
            {
                "tag_name": "v3.13.0",
                "draft": False,
                "prerelease": False,
                "assets": [
                    _make_asset("vynody-android-3.13.0-arm64-v8a.apk", "v3.13.0"),
                    _make_asset("vynody-macos-3.13.0.dmg", "v3.13.0"),
                ],
            },
        ]

        selected = carry_over.select_carry_over_assets(
            releases,
            missing_platforms=["android", "macos", "linux", "ios"],
            current_tag="v3.14.0-beta.2",
            is_prerelease=True,
        )

        self.assertEqual(selected["macos"][0], "v3.14.0-beta.1")
        self.assertEqual(selected["android"][0], "v3.13.0")
        self.assertNotIn("linux", selected)
        self.assertNotIn("ios", selected)


if __name__ == "__main__":
    unittest.main()

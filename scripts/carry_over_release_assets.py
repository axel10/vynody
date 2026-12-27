#!/usr/bin/env python3
"""Carry over release assets from previous GitHub Releases for unbuilt platforms.

When a release only builds a subset of platforms (e.g. a Windows-only hotfix),
this script finds the most recent eligible GitHub Release assets for each
missing platform and downloads them into ``--release-assets-dir`` while leaving
``--new-assets-dir`` untouched.

Because ``update_manifest.py`` and AUR publishing only inspect
``--new-assets-dir``, un-updated platforms will NOT receive update
notifications even though their latest installers are conveniently bundled in
the new GitHub Release.
"""

from __future__ import annotations

import argparse
import json
import os
import shutil
import sys
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path
from typing import Any, Callable

ALL_PLATFORMS = ("android", "windows", "macos", "linux", "ios")
ASSET_PREFIX_TO_PLATFORM = (
    ("vynody-android-", "android"),
    ("vynody-windows-", "windows"),
    ("vynody-macos-", "macos"),
    ("vynody-linux-", "linux"),
    ("vynody-ios-", "ios"),
)


class _StripAuthOnCrossHostRedirect(urllib.request.HTTPRedirectHandler):
    """Strip Authorization/Accept headers when redirected to another host."""

    def redirect_request(
        self,
        req: urllib.request.Request,
        fp: Any,
        code: int,
        msg: str,
        headers: Any,
        newurl: str,
    ) -> urllib.request.Request | None:
        new_req = super().redirect_request(req, fp, code, msg, headers, newurl)
        if new_req is None:
            return None
        old_host = urllib.parse.urlsplit(req.full_url).hostname
        new_host = urllib.parse.urlsplit(newurl).hostname
        if old_host != new_host:
            new_req.remove_header("Authorization")
            new_req.remove_header("Accept")
        return new_req


def detect_platforms(assets_dir: Path) -> set[str]:
    if not assets_dir.exists() or not assets_dir.is_dir():
        return set()

    found: set[str] = set()
    for entry in assets_dir.iterdir():
        if not entry.is_file():
            continue
        platform = classify_asset_platform(entry.name)
        if platform is not None:
            found.add(platform)
    return found


def classify_asset_platform(filename: str) -> str | None:
    lower = filename.lower()
    for prefix, platform in ASSET_PREFIX_TO_PLATFORM:
        if lower.startswith(prefix):
            return platform
    return None


def select_carry_over_assets(
    releases: list[dict[str, Any]],
    *,
    missing_platforms: list[str],
    current_tag: str,
    is_prerelease: bool,
) -> dict[str, tuple[str, list[dict[str, Any]]]]:
    """Select the newest eligible assets for each missing platform.

    Returns a mapping ``platform -> (source_tag, [asset_dicts...])``.
    - Draft releases and the ``current_tag`` release are always skipped.
    - For stable releases (``is_prerelease=False``), prerelease releases are
      skipped so beta artifacts are never carried over into a stable release.
    - For prereleases (``is_prerelease=True``), both prerelease and stable
      releases are eligible (whichever is newer in GitHub's release order).
    """
    remaining = set(missing_platforms)
    selected: dict[str, tuple[str, list[dict[str, Any]]]] = {}

    for release in releases:
        if not remaining:
            break
        if release.get("draft"):
            continue
        tag_name = str(release.get("tag_name") or "").strip()
        if not tag_name or tag_name == current_tag:
            continue
        if not is_prerelease and release.get("prerelease"):
            continue

        assets = release.get("assets") or []
        if not isinstance(assets, list):
            continue

        by_platform: dict[str, list[dict[str, Any]]] = {}
        for asset in assets:
            if not isinstance(asset, dict):
                continue
            name = str(asset.get("name") or "")
            platform = classify_asset_platform(name)
            if platform in remaining:
                by_platform.setdefault(platform, []).append(asset)

        for platform, platform_assets in by_platform.items():
            selected[platform] = (tag_name, platform_assets)
            remaining.discard(platform)

    return selected


def fetch_github_releases(
    repo: str,
    *,
    token: str | None = None,
    per_page: int = 30,
    timeout: int = 30,
) -> list[dict[str, Any]]:
    url = f"https://api.github.com/repos/{repo.strip('/')}/releases?per_page={per_page}"
    headers = {
        "Accept": "application/vnd.github+json",
        "User-Agent": "vynody-release-bot",
    }
    if token:
        headers["Authorization"] = f"Bearer {token}"

    req = urllib.request.Request(url, headers=headers, method="GET")
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        data = json.loads(resp.read().decode("utf-8"))
        if not isinstance(data, list):
            raise ValueError("Unexpected GitHub Releases API response format")
        return data


def download_release_asset(
    asset: dict[str, Any],
    dest_path: Path,
    *,
    token: str | None = None,
    timeout: int = 300,
) -> None:
    api_url = str(asset.get("url") or "").strip()
    browser_url = str(asset.get("browser_download_url") or "").strip()

    headers = {"User-Agent": "vynody-release-bot"}
    if token and api_url:
        url = api_url
        headers["Authorization"] = f"Bearer {token}"
        headers["Accept"] = "application/octet-stream"
    elif browser_url:
        url = browser_url
    elif api_url:
        url = api_url
        headers["Accept"] = "application/octet-stream"
    else:
        raise ValueError(f"Asset {asset.get('name')!r} has no download URL")

    opener = urllib.request.build_opener(_StripAuthOnCrossHostRedirect)
    req = urllib.request.Request(url, headers=headers, method="GET")
    dest_path.parent.mkdir(parents=True, exist_ok=True)
    tmp_path = dest_path.with_suffix(dest_path.suffix + ".part")
    try:
        with opener.open(req, timeout=timeout) as resp, tmp_path.open("wb") as out:
            shutil.copyfileobj(resp, out)
        tmp_path.replace(dest_path)
    except Exception:
        tmp_path.unlink(missing_ok=True)
        raise


def carry_over_assets(
    *,
    new_assets_dir: Path,
    release_assets_dir: Path,
    repo: str,
    current_tag: str,
    is_prerelease: bool,
    token: str | None = None,
    releases_fetcher: Callable[..., list[dict[str, Any]]] = fetch_github_releases,
    asset_downloader: Callable[..., None] = download_release_asset,
) -> dict[str, tuple[str, list[str]]]:
    present = detect_platforms(new_assets_dir)
    missing = [p for p in ALL_PLATFORMS if p not in present]
    if not missing:
        print("All platforms were built in this run; no assets to carry over.")
        return {}

    print(
        f"Newly built platforms: {sorted(present) or ['(none)']}. "
        f"Looking up previous assets for: {', '.join(missing)}"
    )

    releases = releases_fetcher(repo, token=token)
    selected = select_carry_over_assets(
        releases,
        missing_platforms=missing,
        current_tag=current_tag,
        is_prerelease=is_prerelease,
    )

    carried: dict[str, tuple[str, list[str]]] = {}
    for platform in missing:
        if platform not in selected:
            print(f"No previous release assets found for platform '{platform}'.")
            continue

        source_tag, assets = selected[platform]
        downloaded_names: list[str] = []
        for asset in assets:
            name = str(asset["name"])
            dest = release_assets_dir / name
            if dest.exists():
                print(f"Skipping existing file in release_assets: {name}")
                continue
            print(f"Carrying over [{platform}] from {source_tag}: {name}")
            asset_downloader(asset, dest, token=token)
            downloaded_names.append(name)

        if downloaded_names:
            carried[platform] = (source_tag, downloaded_names)

    return carried


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Carry over previous GitHub Release assets for platforms not built in this run."
    )
    parser.add_argument(
        "--new-assets-dir",
        required=True,
        type=Path,
        help="Directory containing only the newly built assets for this run",
    )
    parser.add_argument(
        "--release-assets-dir",
        required=True,
        type=Path,
        help="Directory where carried-over assets will be downloaded",
    )
    parser.add_argument(
        "--repo",
        required=True,
        help="GitHub repository slug (e.g. axel10/vynody)",
    )
    parser.add_argument(
        "--tag",
        required=True,
        help="Current release tag name (skipped when searching previous releases)",
    )
    parser.add_argument(
        "--prerelease",
        default="false",
        help="Whether the current release is a prerelease ('true' or 'false')",
    )
    args = parser.parse_args(argv)

    is_prerelease = str(args.prerelease).strip().lower() == "true"
    token = os.environ.get("GITHUB_TOKEN") or os.environ.get("GH_TOKEN") or None

    carry_over_assets(
        new_assets_dir=args.new_assets_dir,
        release_assets_dir=args.release_assets_dir,
        repo=args.repo,
        current_tag=args.tag.strip(),
        is_prerelease=is_prerelease,
        token=token,
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

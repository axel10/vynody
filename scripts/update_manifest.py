#!/usr/bin/env python3
"""Incrementally update the per-platform update-channel manifest (updates.json).

Only platforms whose release assets actually exist in ``--assets-dir`` are
updated in the target channel (``stable`` or ``beta``). All other platforms and
the other channel are preserved verbatim so that platforms without a build in
this release do not receive invalid update notifications.
"""

from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import json
import re
from pathlib import Path
from typing import Any

SCHEMA_VERSION = 1
SUPPORTED_PLATFORMS = ("android", "windows", "macos", "linux")
ASSET_PREFIX_TO_PLATFORM = (
    ("vynody-android-", "android"),
    ("vynody-windows-", "windows"),
    ("vynody-macos-", "macos"),
    ("vynody-linux-", "linux"),
)


def normalize_version(tag_or_version: str) -> str:
    cleaned = tag_or_version.strip()
    if cleaned.startswith(("v", "V")):
        cleaned = cleaned[1:]
    return cleaned.split("+", 1)[0].strip()


def infer_channel(tag_or_version: str) -> str:
    version = normalize_version(tag_or_version)
    return "beta" if "-" in version else "stable"


def detect_platforms(assets_dir: Path) -> list[str]:
    if not assets_dir.exists() or not assets_dir.is_dir():
        return []

    found: set[str] = set()
    for entry in assets_dir.iterdir():
        if not entry.is_file():
            continue
        name = entry.name.lower()
        for prefix, platform in ASSET_PREFIX_TO_PLATFORM:
            if name.startswith(prefix):
                found.add(platform)
                break

    return [p for p in SUPPORTED_PLATFORMS if p in found]


def windows_assets(directory: Path, tag: str) -> dict[str, Any]:
    """Only advertise exact, newly built packages, never carried-over releases."""
    assets = {}
    for kind, suffix in (("portable", ".zip"), ("setup", "-setup.exe")):
        path = directory / f"vynody-windows-{normalize_version(tag)}{suffix}"
        if not path.is_file():
            continue
        size = path.stat().st_size
        if not 0 < size <= 512 * 1024 * 1024:
            raise ValueError(f"Invalid update size for {path.name}")
        digest = hashlib.sha256()
        with path.open("rb") as source:
            for chunk in iter(lambda: source.read(1024 * 1024), b""):
                digest.update(chunk)
        assets[kind] = {"size": size, "sha256": digest.hexdigest()}
    return assets


def release_notes(path: Path) -> dict[str, str]:
    """Read the bilingual release body without the appended download links."""
    body = path.read_text(encoding="utf-8").partition("## 📦 Downloads")[0]
    sections = re.split(
        r"^### 🇨🇳 中文\s*$|(?=^#### +[\u4e00-\u9fff])", body, maxsplit=1, flags=re.M
    )
    notes = {}
    for lang, text in zip(("en", "zh"), sections):
        text = re.sub(r"^(?:#{1,3} .+|---)\s*$", "", text, flags=re.M)
        text = re.sub(r"^#### +", "", text, flags=re.M)
        text = re.sub(r"^- +", "• ", text, flags=re.M).strip()
        if text:
            notes[lang] = text
    return notes


def load_manifest(manifest_path: Path) -> dict[str, Any]:
    if manifest_path.exists():
        raw = json.loads(manifest_path.read_text(encoding="utf-8"))
        if isinstance(raw, dict):
            channels = raw.get("channels")
            if not isinstance(channels, dict):
                channels = {}
            stable = channels.get("stable")
            beta = channels.get("beta")
            return {
                "schemaVersion": SCHEMA_VERSION,
                "updatedAt": raw.get("updatedAt", ""),
                "channels": {
                    "stable": dict(stable) if isinstance(stable, dict) else {},
                    "beta": dict(beta) if isinstance(beta, dict) else {},
                },
            }

    return {
        "schemaVersion": SCHEMA_VERSION,
        "updatedAt": "",
        "channels": {
            "stable": {},
            "beta": {},
        },
    }


def update_manifest_data(
    manifest: dict[str, Any],
    *,
    tag: str,
    repo: str,
    platforms: list[str],
    channel: str | None = None,
    updated_at: str | None = None,
) -> dict[str, Any]:
    version = normalize_version(tag)
    if not version:
        raise ValueError(f"Invalid tag/version: {tag!r}")

    resolved_channel = channel or infer_channel(tag)
    if resolved_channel not in ("stable", "beta"):
        raise ValueError(f"Unsupported channel: {resolved_channel!r}")

    release_url = f"https://github.com/{repo.strip('/')}/releases/tag/{tag.strip()}"
    timestamp = updated_at or dt.datetime.now(dt.timezone.utc).strftime(
        "%Y-%m-%dT%H:%M:%SZ"
    )

    channels = manifest.setdefault("channels", {})
    channels.setdefault("stable", {})
    channels.setdefault("beta", {})

    channel_entries = channels[resolved_channel]
    for platform in platforms:
        if platform in SUPPORTED_PLATFORMS:
            channel_entries[platform] = {
                "version": version,
                "url": release_url,
            }

    manifest["schemaVersion"] = SCHEMA_VERSION
    manifest["updatedAt"] = timestamp
    return manifest


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Update updates.json for the platforms present in release_assets."
    )
    parser.add_argument(
        "--manifest",
        required=True,
        type=Path,
        help="Path to updates.json",
    )
    parser.add_argument(
        "--assets-dir",
        required=True,
        type=Path,
        help="Directory containing release asset files",
    )
    parser.add_argument(
        "--tag",
        required=True,
        help="GitHub release tag name (e.g. v3.12.0-beta.1)",
    )
    parser.add_argument(
        "--repo",
        required=True,
        help="GitHub repository slug (e.g. axel10/vynody)",
    )
    parser.add_argument(
        "--channel",
        choices=("stable", "beta"),
        default=None,
        help="Target channel (defaults to inferring from tag)",
    )
    parser.add_argument("--release-notes", type=Path, help="Generated release_notes.md")
    args = parser.parse_args(argv)

    platforms = detect_platforms(args.assets_dir)
    assets = windows_assets(args.assets_dir, args.tag)
    if "windows" in platforms and not assets:
        platforms.remove("windows")
    if not platforms:
        print(
            f"No updatable platform assets found in {args.assets_dir}; skipping manifest update."
        )
        return 0

    manifest = load_manifest(args.manifest)
    updated = update_manifest_data(
        manifest,
        tag=args.tag,
        repo=args.repo,
        platforms=platforms,
        channel=args.channel,
    )

    resolved_channel = args.channel or infer_channel(args.tag)
    if assets:
        windows = updated["channels"][resolved_channel]["windows"]
        windows["assets"] = assets
        if args.release_notes and (notes := release_notes(args.release_notes)):
            windows["releaseNotes"] = notes

    args.manifest.parent.mkdir(parents=True, exist_ok=True)
    args.manifest.write_text(
        json.dumps(updated, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )

    print(
        f"Updated {args.manifest} [{resolved_channel}] for platforms: {', '.join(platforms)} -> {normalize_version(args.tag)}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
"""Verify pubspec.lock only changed allowed SDK-pinned packages after `flutter pub get`."""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

ALLOWED_PACKAGES = {"test_api"}


def parse_packages(lockfile_text: str) -> dict[str, str]:
    packages: dict[str, str] = {}
    in_packages = False
    current_name: str | None = None
    current_lines: list[str] = []

    for line in lockfile_text.replace("\r\n", "\n").splitlines():
        if line == "packages:":
            in_packages = True
            continue
        if not in_packages:
            continue
        # End of top-level `packages:` section (e.g. `sdks:`).
        if line and not line[0].isspace():
            break
        if line.startswith("  ") and not line.startswith("    ") and line.endswith(":"):
            if current_name is not None:
                packages[current_name] = "\n".join(current_lines)
            current_name = line.strip()[:-1]
            current_lines = [line]
        elif current_name is not None:
            current_lines.append(line)

    if current_name is not None:
        packages[current_name] = "\n".join(current_lines)

    return packages


def main() -> int:
    lock_path = Path("pubspec.lock")
    if not lock_path.is_file():
        print("::error::pubspec.lock not found.", file=sys.stderr)
        return 1

    try:
        old_text = subprocess.check_output(
            ["git", "show", "HEAD:pubspec.lock"],
            text=True,
            encoding="utf-8",
        )
    except subprocess.CalledProcessError as exc:
        print(f"::error::Failed to read HEAD:pubspec.lock: {exc}", file=sys.stderr)
        return 1

    new_text = lock_path.read_text(encoding="utf-8")
    old_pkgs = parse_packages(old_text)
    new_pkgs = parse_packages(new_text)

    if not old_pkgs or not new_pkgs:
        print("::error::Failed to parse packages section in pubspec.lock.", file=sys.stderr)
        return 1

    changed_pkgs = sorted(
        name
        for name in (set(old_pkgs) | set(new_pkgs))
        if old_pkgs.get(name) != new_pkgs.get(name)
    )

    unexpected = [name for name in changed_pkgs if name not in ALLOWED_PACKAGES]
    allowed_changed = [name for name in changed_pkgs if name in ALLOWED_PACKAGES]

    if unexpected:
        print(
            "::error::pubspec.lock changed unexpected package(s): "
            + ", ".join(unexpected),
            file=sys.stderr,
        )
        print(
            "Run `flutter pub get` locally and commit the updated pubspec.lock.",
            file=sys.stderr,
        )
        subprocess.run(["git", "diff", "--", "pubspec.lock"], check=False)
        return 1

    if allowed_changed:
        print(
            "pubspec.lock verification passed (allowed SDK-pinned change(s): "
            + ", ".join(allowed_changed)
            + ")."
        )
    else:
        print("pubspec.lock verification passed (no package changes).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

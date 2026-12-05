#!/usr/bin/env python3
"""Verify that Android, iOS, and macOS export presets share the same version and build."""

import argparse
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parent.parent
PRESETS = ROOT / "export_presets.cfg"


def parse_presets(text: str) -> dict[str, dict[str, str]]:
    sections: dict[str, dict[str, str]] = {}
    current = ""
    for raw_line in text.splitlines():
        line = raw_line.strip()
        if not line or line.startswith("#"):
            continue
        header = re.match(r"^\[(.+)\]$", line)
        if header:
            current = header.group(1)
            sections.setdefault(current, {})
            continue
        if "=" in line and current:
            key, value = line.split("=", 1)
            sections[current][key.strip()] = value.strip().strip('"')
    return sections


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Verify Android, iOS, and macOS export presets share the same version and build."
    )
    parser.add_argument(
        "--tag",
        help="Optional git tag (e.g. v1.0.4) to verify against the preset version.",
    )
    parser.add_argument(
        "--print-kv",
        action="store_true",
        help="Print key=value lines (version, build, tag) for CI consumption.",
    )
    args = parser.parse_args(argv)

    sections = parse_presets(PRESETS.read_text(encoding="utf-8"))
    platforms = {}
    for section_name, values in sections.items():
        if not re.fullmatch(r"preset\.\d+", section_name):
            continue
        platform = values.get("platform", "")
        opts = sections.get(f"{section_name}.options", {})
        if platform == "Android":
            platforms["Android"] = (opts.get("version/name", ""), opts.get("version/code", ""))
        elif platform in ("iOS", "macOS"):
            platforms[platform] = (
                opts.get("application/short_version", ""),
                opts.get("application/version", ""),
            )

    expected_platforms = ("Android", "iOS", "macOS")
    missing = [p for p in expected_platforms if p not in platforms]
    if missing:
        print(f"ERROR: Missing expected presets in {PRESETS.name}: {', '.join(missing)}", file=sys.stderr)
        return 1

    unique_versions = set(platforms.values())
    if len(unique_versions) != 1:
        print("ERROR: Platform versions in export_presets.cfg are out of sync!", file=sys.stderr)
        for name in expected_platforms:
            ver, build = platforms[name]
            print(f"  {name:8s}: version={ver!r}  build={build!r}", file=sys.stderr)
        print("Update Android, iOS, and macOS presets to the same version and build before exporting.", file=sys.stderr)
        return 1

    ver, build = next(iter(unique_versions))
    if not ver or not build:
        print(f"ERROR: Empty version ({ver!r}) or build ({build!r}) in {PRESETS.name}.", file=sys.stderr)
        return 1

    if args.tag:
        tag_version = args.tag[1:] if args.tag.startswith("v") else args.tag
        if tag_version != ver:
            print(
                f"ERROR: Git tag {args.tag!r} does not match export_presets.cfg version {ver!r}.",
                file=sys.stderr,
            )
            return 1

    if args.print_kv:
        print(f"version={ver}")
        print(f"build={build}")
        print(f"tag=v{ver}")
    else:
        print(f"Release versions in sync: {ver} (build {build}) across Android, iOS, and macOS.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
"""Put the badge line under each plugin README's title (idempotent).

    scripts/dev/readme_badges.py                # dry run: list the READMEs to change
    scripts/dev/readme_badges.py --write        # edit them (files only, no git)
    scripts/dev/readme_badges.py --write sudoku chess

Badges: release CI status (release.yml), latest release, license. The line goes
right after the first "# ..." line; a README that already has the CI badge is
left alone. Then commit and push each plugin (with its GO), e.g. through a loop
like scripts/sync_community_files.sh does. scripts/dev/fleet_audit.py warns about
a README without the badge.
"""
import argparse
import json
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
ORG = "ko-toolbox"


def badges(repo):
    base = f"https://github.com/{ORG}/{repo}"
    return (f"[![Release]({base}/actions/workflows/release.yml/badge.svg)]({base}/actions/workflows/release.yml) "
            f"[![Latest release](https://img.shields.io/github/v/release/{ORG}/{repo}?label=version)]({base}/releases/latest) "
            f"[![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-blue)](LICENSE)")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--write", action="store_true")
    ap.add_argument("ids", nargs="*")
    args = ap.parse_args()
    manifest = json.loads((REPO / "manifest.json").read_text(encoding="utf-8"))
    todo = []
    for p in manifest["plugins"]:
        if args.ids and p["id"] not in args.ids:
            continue
        f = REPO / p["dir"] / "README.md"
        text = f.read_text(encoding="utf-8")
        if f"{ORG}/{p['dir']}/actions/workflows/release.yml/badge.svg" in text:
            continue
        lines = text.split("\n")
        i = next((k for k, line in enumerate(lines) if re.match(r"# \S", line)), None)
        if i is None:
            print(f"skip {p['id']}: no '# Title' line", file=sys.stderr)
            continue
        new = lines[:i + 1] + ["", badges(p["dir"])] + lines[i + 1:]
        todo.append(p["id"])
        if args.write:
            f.write_text("\n".join(new), encoding="utf-8")
    print(f"{'Updated' if args.write else 'Would update'} {len(todo)} README(s)"
          + (f": {' '.join(todo[:10])}{' ...' if len(todo) > 10 else ''}" if todo else ""))


if __name__ == "__main__":
    main()

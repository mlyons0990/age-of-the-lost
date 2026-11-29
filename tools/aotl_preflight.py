#!/usr/bin/env python3
"""Read-only AOTL preflight. Does not download, install, edit or run the game."""
import argparse
import json
import shutil
import subprocess
from pathlib import Path

FILES = [
    "AGENTS.md",
    "CLAUDE.md",
    "docs/production/2026-11-29/AOTL_COMPLETE_GAME_PRODUCTION_BLUEPRINT.md",
    "game/crownsfall_lootslice/project.godot",
    "game/crownsfall_lootslice/docs/IMPLEMENTATION_STATUS.md",
    "game/crownsfall_lootslice/docs/3D_LAB.md",
]

def git(root, *args):
    try:
        p = subprocess.run(["git", "-C", str(root), *args],
                           capture_output=True, text=True, timeout=15, check=False)
        return {"ok": p.returncode == 0,
                "output": (p.stdout if p.returncode == 0 else p.stderr).strip()[:8000]}
    except (OSError, subprocess.TimeoutExpired) as error:
        return {"ok": False, "output": str(error)}

def inspect(root):
    root = root.resolve()
    data = {
        "tool": "aotl_read_only_preflight_v1",
        "root": str(root),
        "root_exists": root.is_dir(),
        "branch": git(root, "branch", "--show-current"),
        "head": git(root, "rev-parse", "HEAD"),
        "changes": git(root, "status", "--short"),
        "executables": {name: shutil.which(name) for name in
                        ("git", "git-lfs", "blender", "godot", "godot4")},
        "project_files": {},
        "warnings": [],
    }
    for name in FILES:
        file = root / name
        data["project_files"][name] = file.is_file()
        if not file.is_file():
            data["warnings"].append("Unverified/missing file: " + name)
    if data["changes"]["ok"] and data["changes"]["output"]:
        data["warnings"].append("Uncommitted work exists: do not overwrite it.")
    if not data["head"]["ok"]:
        data["warnings"].append("Git source baseline is not verified.")
    return data

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", default=".", type=Path, help="Existing AOTL checkout")
    parser.add_argument("--json", action="store_true", help="Machine-readable output")
    args = parser.parse_args()
    report = inspect(args.root)
    if args.json:
        print(json.dumps(report, indent=2))
    else:
        print("AOTL checkout:", report["root"])
        print("Git HEAD:", report["head"]["output"])
        print("Branch:", report["branch"]["output"])
        print("Uncommitted files:", report["changes"]["output"] or "(none)")
        print("Executables:", report["executables"])
        print("File checks:", report["project_files"])
        for message in report["warnings"]:
            print("WARNING:", message)
    return 0 if report["root_exists"] and report["head"]["ok"] else 2

if __name__ == "__main__":
    raise SystemExit(main())

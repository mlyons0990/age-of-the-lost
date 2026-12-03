#!/usr/bin/env python3
"""Read-only AOTL preflight. Does not download, install, edit or run the game."""
import argparse
import json
import os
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
                           capture_output=True, text=True, timeout=15, check=False,
                           env={**os.environ, "GIT_OPTIONAL_LOCKS": "0",
                                "GIT_NO_LAZY_FETCH": "1"})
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
        "changes": git(root, "status", "--short", "--untracked-files=no"),
        "submodules": git(root, "submodule", "status"),
        "lfs_status": git(root, "lfs", "env"),
        "free_space_bytes": shutil.disk_usage(root).free if root.is_dir() else None,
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
    if data["submodules"]["ok"] and any(line.startswith(("-", "+", "U")) for line in data["submodules"]["output"].splitlines()):
        data["warnings"].append("Uninitialized or changed submodule; verify pinned content before use.")
    if not data["lfs_status"]["ok"]:
        data["warnings"].append("Git LFS status unavailable; do not bulk-download until disk budget is checked.")
    if data["free_space_bytes"] is not None and data["free_space_bytes"] < 4 * 1024**3:
        data["warnings"].append("Less than 4 GiB free: avoid broad Git LFS downloads.")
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
        print("Free disk bytes:", report["free_space_bytes"])
        print("Git submodules:", report["submodules"]["output"])
        print("Git LFS:", "available" if report["lfs_status"]["ok"] else "not verified")
        print("File checks:", report["project_files"])
        for message in report["warnings"]:
            print("WARNING:", message)
    return 0 if report["root_exists"] and report["head"]["ok"] else 2

if __name__ == "__main__":
    raise SystemExit(main())

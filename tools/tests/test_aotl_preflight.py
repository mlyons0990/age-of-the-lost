"""Unit tests for the read-only preflight; no Godot/Blender/network required."""
import importlib.util
import json
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

MODULE = Path(__file__).resolve().parents[1] / "aotl_preflight.py"
spec = importlib.util.spec_from_file_location("aotl_preflight", MODULE)
preflight = importlib.util.module_from_spec(spec)
spec.loader.exec_module(preflight)


class PreflightTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        (self.root / ".git").mkdir()
        (self.root / "AGENTS.md").write_text("read prompts first")
        (self.root / "CLAUDE.md").write_text("keep source safe")

    def fake_git(self, root, *arguments):
        key = " ".join(arguments)
        if key == "rev-parse HEAD":
            return {"ok": True, "output": "a" * 40}
        if key == "branch --show-current":
            return {"ok": True, "output": "feature/isolation"}
        if key.startswith("status "):
            return {"ok": True, "output": ""}
        if key == "submodule status":
            return {"ok": True, "output": ""}
        if key == "lfs env":
            return {"ok": False, "output": "git lfs absent"}
        return {"ok": False, "output": key}

    @patch.object(preflight, "git")
    def test_missing_project_and_git_lfs_reported_not_installed(self, command):
        command.side_effect = self.fake_git
        before = sorted(str(p.relative_to(self.root)) for p in self.root.rglob("*"))
        result = preflight.inspect(self.root)
        after = sorted(str(p.relative_to(self.root)) for p in self.root.rglob("*"))
        self.assertEqual(before, after, "Inspection must not modify repo files")
        self.assertEqual(result["head"]["output"], "a" * 40)
        self.assertEqual(result["branch"]["output"], "feature/isolation")
        self.assertFalse(result["project_files"]["game/crownsfall_lootslice/project.godot"])
        self.assertTrue(any("Git LFS" in warning for warning in result["warnings"]))

    @patch.object(preflight, "git")
    def test_changed_submodule_and_worktree_warn(self, command):
        def fake(root, *args):
            result = self.fake_git(root, *args)
            if " ".join(args) == "submodule status":
                return {"ok": True, "output": "+deadbeef art"}
            if args and args[0] == "status":
                return {"ok": True, "output": " M project.godot"}
            return result
        command.side_effect = fake
        report = preflight.inspect(self.root)
        self.assertTrue(any("Uncommitted work" in s for s in report["warnings"]))
        self.assertTrue(any("submodule" in s for s in report["warnings"]))

    @patch.object(preflight, "git")
    def test_unverified_git_sha_not_claimed(self, command):
        def fake(root, *args):
            if args[:1] == ("rev-parse",):
                return {"ok": False, "output": "not a Git repository"}
            return self.fake_git(root, *args)
        command.side_effect = fake
        report = preflight.inspect(self.root)
        self.assertFalse(report["head"]["ok"])
        self.assertTrue(any("not verified" in s for s in report["warnings"]))

    @patch.object(preflight, "git")
    def test_json_serializable(self, command):
        command.side_effect = self.fake_git
        json.dumps(preflight.inspect(self.root))


if __name__ == "__main__":
    unittest.main()

"""Behavior tests for skill-updater, using temporary local Git remotes only."""
from __future__ import annotations

import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
UPDATER = ROOT / "scripts/skill-updater.py"


def git(cwd: Path, *args: str) -> str:
    proc = subprocess.run(["git", *args], cwd=cwd, text=True, capture_output=True)
    if proc.returncode:
        raise AssertionError(f"git {args} failed: {proc.stderr}")
    return proc.stdout.strip()


class SkillUpdaterTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory(prefix="camskills-updater-test-")
        self.addCleanup(temp.cleanup)
        self.base = Path(temp.name)
        self.seed = self.base / "seed"
        self.seed.mkdir()
        git(self.seed, "init", "-b", "main")
        git(self.seed, "config", "user.email", "test@example.invalid")
        git(self.seed, "config", "user.name", "CamSkills Test")
        self.src = self.seed / "upstream/foo/SKILL.md"
        self.src.parent.mkdir(parents=True)
        self.old = (b"---\nname: foo\ndescription: A test skill\n---\n\nFirst.\n"
                    + b"Unchanged reference.\n" * 8 + b"Second.\n")
        self.src.write_bytes(self.old)
        git(self.seed, "add", ".")
        git(self.seed, "commit", "-m", "baseline")
        self.old_sha = git(self.seed, "rev-parse", "HEAD")
        self.remote = self.base / "origin.git"
        git(self.seed, "clone", "--bare", str(self.seed), str(self.remote))
        git(self.seed, "remote", "add", "origin", str(self.remote))
        self.cache = self.base / "cache"
        git(self.seed, "clone", str(self.remote), str(self.cache / "fixture"))

        self.root = self.base / "collection"
        self.local = self.root / "skills/workflow/foo/SKILL.md"
        self.local.parent.mkdir(parents=True)
        self.local.write_bytes(self.old)
        self.manifest = self.base / "sources.json"
        self.lock = self.base / "lock.json"
        self.source = {
            "id": "fixture", "cacheName": "fixture", "url": str(self.remote),
            "mode": "mirror",
            "mappings": [{"from": "upstream", "to": "skills/workflow"}],
        }
        self.save_config()
        self.env = dict(os.environ)
        self.env["XDG_STATE_HOME"] = str(self.base / "state")

    def save_config(self):
        self.manifest.write_text(json.dumps({"schema": 1, "sources": [self.source]}))
        self.lock.write_text(json.dumps({
            "schema": 1, "revisions": {"fixture": self.old_sha}
        }))

    def advance_remote(self, new: bytes | None, extra: dict[str, bytes] | None = None):
        if new is None:
            self.src.unlink()
        else:
            self.src.parent.mkdir(parents=True, exist_ok=True)
            self.src.write_bytes(new)
        for name, data in (extra or {}).items():
            path = self.seed / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(data)
        git(self.seed, "add", "-A")
        git(self.seed, "commit", "-m", "upstream change")
        git(self.seed, "push", "-q", "origin", "main")
        git(self.cache / "fixture", "fetch", "-q", "origin")
        return git(self.seed, "rev-parse", "HEAD")

    def run_updater(self, command="check", *options, expected=0):
        command_line = [
            sys.executable, str(UPDATER), command,
            "--root", str(self.root), "--manifest", str(self.manifest),
            "--lock", str(self.lock), "--cache-dir", str(self.cache),
            "--offline", *options,
        ]
        proc = subprocess.run(command_line, text=True, capture_output=True, env=self.env)
        self.assertEqual(proc.returncode, expected, proc.stdout + "\n" + proc.stderr)
        return proc.stdout + proc.stderr

    def locked_sha(self):
        return json.loads(self.lock.read_text())["revisions"]["fixture"]

    def test_check_does_not_write_then_sync_updates_and_repeated_sync_is_clean(self):
        new = self.old.replace(b"Second.", b"Updated.")
        head = self.advance_remote(new, {"upstream/foo/reference.md": b"extra\n"})
        before = self.lock.read_bytes()
        result = self.run_updater()
        self.assertIn("2 file operations", result)
        self.assertEqual(self.local.read_bytes(), self.old)
        self.assertEqual(self.lock.read_bytes(), before)
        self.run_updater("sync", "--dry-run")
        self.assertFalse((self.local.parent / "reference.md").exists())
        self.run_updater("sync")
        self.assertEqual(self.local.read_bytes(), new)
        self.assertEqual((self.local.parent / "reference.md").read_bytes(), b"extra\n")
        self.assertEqual(self.locked_sha(), head)
        backups = list((self.base / "state/camskills/upstream-backups").glob("*/skills/workflow/foo/SKILL.md"))
        self.assertEqual(len(backups), 1)
        self.assertEqual(backups[0].read_bytes(), self.old)
        self.assertIn("0 file operations", self.run_updater())

    def test_clean_three_way_merge_keeps_local_customization(self):
        self.local.write_bytes(self.old.replace(b"First.", b"Curated."))
        new = self.old.replace(b"Second.", b"Updated.")
        self.advance_remote(new)
        self.run_updater("sync")
        self.assertIn(b"Curated.", self.local.read_bytes())
        self.assertIn(b"Updated.", self.local.read_bytes())

    def test_conflict_blocks_every_write_and_lock_advance(self):
        self.local.write_bytes(self.old.replace(b"Second.", b"Local."))
        new = self.old.replace(b"Second.", b"Remote.")
        self.advance_remote(new, {"upstream/foo/new.md": b"new\n"})
        self.assertIn("manual review", self.run_updater("sync", expected=2))
        self.assertEqual(self.local.read_bytes(), self.old.replace(b"Second.", b"Local."))
        self.assertFalse((self.local.parent / "new.md").exists())
        self.assertEqual(self.locked_sha(), self.old_sha)
        self.assertFalse((self.base / "state").exists())

    def test_review_only_never_overwrites_curated_fork(self):
        self.source["mode"] = "review"
        self.save_config()
        self.local.write_text("custom fork\n")
        head = self.advance_remote(self.old.replace(b"Second.", b"New."))
        output = self.run_updater("check")
        self.assertIn("no automatic writes", output)
        self.assertIn("upstream/foo/SKILL.md", self.run_updater("review", "--source", "fixture"))
        self.assertIn("--confirm", self.run_updater("reviewed", "--source", "fixture",
                                                    "--revision", head, expected=2))
        self.assertEqual(self.local.read_text(), "custom fork\n")
        self.assertEqual(self.locked_sha(), self.old_sha)
        self.run_updater("reviewed", "--source", "fixture", "--revision", head, "--confirm")
        self.assertEqual(self.locked_sha(), head)
        self.assertEqual(self.local.read_text(), "custom fork\n")

    def test_cached_remote_mismatch_is_rejected(self):
        self.source["url"] = str(self.base / "wrong-origin.git")
        self.save_config()
        self.assertIn("cached origin differs", self.run_updater(expected=2))

    def test_symlink_destination_is_rejected(self):
        destination = self.local
        destination.unlink()
        outside = self.base / "outside.md"
        outside.write_bytes(self.old)
        destination.symlink_to(outside)
        self.advance_remote(self.old.replace(b"Second.", b"Updated."))
        self.assertIn("unsafe destination", self.run_updater("sync", expected=2))
        self.assertEqual(outside.read_bytes(), self.old)
        self.assertEqual(self.locked_sha(), self.old_sha)

    def test_removed_upstream_file_only_deletes_if_pristine(self):
        head = self.advance_remote(None)
        self.run_updater("sync")
        self.assertFalse(self.local.exists())
        self.assertEqual(self.locked_sha(), head)


if __name__ == "__main__":
    unittest.main()

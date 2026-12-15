"""Exercise the rebase helpers against a real conflict and both Git diffs."""
import os
from pathlib import Path
import subprocess
import tempfile
import unittest


SCRIPTS = Path(__file__).resolve().parents[2] / "skills/mine/git-rebase/scripts"


class RebaseHelpersTest(unittest.TestCase):
    def setUp(self):
        workspace = tempfile.TemporaryDirectory()
        self.addCleanup(workspace.cleanup)
        self.root = Path(workspace.name)
        self.env = dict(os.environ, GIT_CONFIG_GLOBAL=os.devnull, GIT_EDITOR="true",
                        GIT_AUTHOR_NAME="Test", GIT_COMMITTER_NAME="Test",
                        GIT_AUTHOR_EMAIL="test@example.org", GIT_COMMITTER_EMAIL="test@example.org")
        self.git("init", "-b", "main")
        self.file = self.root / "two words.txt"
        self.file.write_text("original\n")
        self.git("add", self.file.name)
        self.git("commit", "-m", "base")

    def git(self, *args):
        return subprocess.run(["git", *args], cwd=self.root, env=self.env,
                              text=True, capture_output=True, check=True).stdout

    def helper(self, name, success=True):
        result = subprocess.run(["bash", SCRIPTS / name], cwd=self.root, env=self.env,
                                text=True, capture_output=True)
        self.assertEqual(result.returncode, 0 if success else 1, result.stdout + result.stderr)
        return result.stdout

    def test_rebase_requires_resolution_in_the_index_and_preserves_unrelated_work(self):
        with tempfile.TemporaryDirectory() as source:
            self.git("clone", ".", source)
            (Path(source) / self.file.name).write_text("target\n")
            self.git("-C", source, "commit", "-am", "target")
            self.git("fetch", source, "main")
        self.file.write_text("feature\n")
        self.git("commit", "-am", "feature")
        with self.assertRaises(subprocess.CalledProcessError):
            self.git("rebase", "FETCH_HEAD")
        self.assertTrue(self.git("ls-files", "-u"))
        unrelated = self.root / "private.txt"
        unrelated.write_text("local\n")
        self.assertIn("target", self.helper("analyze-conflicts.sh"))
        self.helper("validate-merge.sh", success=False)
        self.file.write_text("target\nfeature\n")
        self.assertIn(self.file.name, self.helper("analyze-conflicts.sh"))
        self.helper("validate-merge.sh", success=False)
        self.git("add", self.file.name)
        self.helper("validate-merge.sh")
        self.git("rebase", "--continue")
        self.assertEqual(self.git("show", "HEAD:" + self.file.name), "target\nfeature\n")
        self.assertEqual(self.git("status", "--porcelain"), "?? private.txt\n")

    def test_validator_checks_staged_and_unstaged_markers_independently(self):
        self.helper("validate-merge.sh")
        self.file.write_text("<<<<<<< HEAD\nleft\n=======\nright\n>>>>>>> replay\n")
        self.helper("validate-merge.sh", success=False)
        self.git("add", self.file.name)
        self.file.write_text("original\n")
        self.helper("validate-merge.sh", success=False)
        self.git("add", self.file.name)
        self.helper("validate-merge.sh")

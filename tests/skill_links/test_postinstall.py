"""Exercise local skill discovery with real directories and symbolic links."""
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


class SkillLinksTest(unittest.TestCase):
    def setUp(self):
        workspace = tempfile.TemporaryDirectory()
        self.addCleanup(workspace.cleanup)
        self.root = Path(workspace.name)
        self.script = self.root / "scripts/postinstall.sh"
        self.script.parent.mkdir()
        scripts = Path(__file__).resolve().parents[2] / "scripts"
        for name in ("postinstall.sh", "upstream-skills.py"):
            shutil.copy(scripts / name, self.script.parent)
        self.targets = [self.root / name / "skills" for name in (".claude", ".agents")]
        self.skill = self.root / "skills/mine/example"
        self.skill.mkdir(parents=True)
        (self.skill / "SKILL.md").write_text("---\nname: example\ndescription: Example.\n---\n")

    def install(self, *args):
        return subprocess.run(["bash", self.script, *args], cwd=self.root.parent, text=True, capture_output=True)

    def test_check_detects_missing_and_stale_links_without_refreshing_either_target(self):
        self.assertNotEqual(self.install("--check").returncode, 0)
        self.assertFalse(any(target.exists() for target in self.targets))
        self.assertEqual(self.install().returncode, 0)
        current, stale = (target / "example" for target in self.targets)
        before = current.lstat().st_mtime_ns
        self.assertEqual(self.install("--check").returncode, 0)
        stale.unlink()
        self.assertNotEqual(self.install("--check").returncode, 0)
        self.assertFalse(stale.is_symlink())
        stale.symlink_to("../../skills/curated/example")
        self.assertNotEqual(self.install("--check").returncode, 0)
        self.assertEqual(str(stale.readlink()), "../../skills/curated/example")
        self.assertEqual(before, current.lstat().st_mtime_ns)
        self.assertEqual(self.install().returncode, 0)
        (self.skill / "SKILL.md").unlink()
        self.assertNotEqual(self.install("--check").returncode, 0)
        self.assertTrue(stale.is_symlink())

    def test_foreign_alias_cannot_duplicate_a_catalogue_package(self):
        alias = self.targets[1] / "old-name"
        alias.parent.mkdir(parents=True)
        alias.symlink_to(self.skill)
        self.assertNotEqual(self.install().returncode, 0)
        self.assertTrue(alias.samefile(self.skill))
        self.assertFalse(self.targets[0].exists())

    def test_source_alias_cannot_duplicate_a_catalogue_package(self):
        (self.skill.parent / "alias").symlink_to(self.skill)
        self.assertNotEqual(self.install().returncode, 0)
        self.assertFalse(any(target.exists() for target in self.targets))

    def test_refresh_tracks_moves_and_removals_without_touching_unrelated_links(self):
        (self.skill.parent / "notes").mkdir()
        self.targets[0].mkdir(parents=True)
        foreign = self.targets[0] / "external"
        foreign.symlink_to("../external")
        for bucket in ("mine", "curated", "marketing"):
            location = self.root / "skills" / bucket / "example"
            if self.skill != location:
                location.parent.mkdir()
                self.skill.rename(location)
                self.skill = location
            result = self.install()
            self.assertEqual(result.returncode, 0, result.stderr)
            for target in self.targets:
                link = target / "example"
                self.assertFalse(link.readlink().is_absolute())
                self.assertTrue(link.samefile(location))
                self.assertFalse((target / "notes").is_symlink())
        self.assertEqual(self.install().returncode, 0)
        self.assertFalse(any(path.is_symlink() for path in self.skill.iterdir()))
        for target in self.targets:
            self.assertTrue((target / "example").samefile(self.skill))
        (self.skill / "SKILL.md").unlink()
        self.assertEqual(self.install().returncode, 0)
        self.assertTrue(foreign.is_symlink())
        for target in self.targets:
            self.assertFalse((target / "example").is_symlink())

    def test_conflicts_leave_both_targets_unchanged(self):
        target = self.targets[1] / "example"
        target.mkdir(parents=True)
        (target / "local").write_text("user work")
        self.assertNotEqual(self.install().returncode, 0)
        self.assertEqual((target / "local").read_text(), "user work")
        target.rename(self.root / "local")
        target.symlink_to("../../local")
        self.assertNotEqual(self.install().returncode, 0)
        self.assertTrue(target.samefile(self.root / "local"))
        self.assertFalse((self.targets[0] / "example").is_symlink())

    def test_duplicate_names_cannot_shadow_another_bucket(self):
        shutil.copytree(self.skill, self.root / "skills/curated/example")
        self.assertNotEqual(self.install().returncode, 0)
        for target in self.targets:
            self.assertFalse((target / "example").is_symlink())

    def test_published_name_collision_leaves_both_targets_intact(self):
        alias = self.root / "skills/curated/local-alias"
        alias.mkdir(parents=True)
        metadata = alias / "SKILL.md"
        metadata.write_text('---\nname: "local-alias"\ndescription: Alias.\n---\n')
        nested = alias / "skills/local-alias"
        nested.mkdir(parents=True)
        shutil.copy(metadata, nested / "SKILL.md")
        self.assertEqual(self.install().returncode, 0)
        self.assertEqual(self.install("--check").returncode, 0)

        def links():
            return {link: (link.readlink(), link.lstat().st_mtime_ns)
                    for target in self.targets for link in target.iterdir()}

        before = links()
        metadata.write_text("---\nname: 'example'\ndescription: Collision.\n---\n")
        for args in (("--check",), ()):
            with self.subTest(args=args):
                self.assertNotEqual(self.install(*args).returncode, 0)
                self.assertEqual(links(), before)

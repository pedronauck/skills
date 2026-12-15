"""Exercise the published tracker tools with real legacy data and scenario files."""
import csv
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


SCRIPTS = Path(__file__).resolve().parents[2] / "skills/mine/qa-report/scripts"


class TrackerTest(unittest.TestCase):
    def setUp(self):
        workspace = tempfile.TemporaryDirectory()
        self.addCleanup(workspace.cleanup)
        self.root = Path(workspace.name)
        self.scenarios = self.root / "scenarios"
        self.scenarios.mkdir()
        self.source = self.root / "legacy.csv"

    def helper(self, script, *args, success=True):
        result = subprocess.run([sys.executable, SCRIPTS / script, *args, self.root],
                                text=True, capture_output=True)
        self.assertEqual(result.returncode, 0 if success else 1, result.stdout + result.stderr)

    def import_ids(self, *ids, success=True):
        with self.source.open("w", newline="", encoding="utf-8") as stream:
            fields = ("id area title persona journey expected entry_points qa_status bug_ids "
                      "fix_status retest_status fix_commits evidence last_report overlaps notes")
            writer = csv.DictWriter(stream, fieldnames=fields.split())
            writer.writeheader()
            for key in ids:
                writer.writerow(dict(id=key, title="Paste --- into a field", qa_status="fail",
                                     bug_ids="BUG-20261214-paste", notes="First || Retry"))
        self.helper("explode_state.py", self.source, success=success)

    def test_round_trip_keeps_the_observation_and_bug_link(self):
        self.import_ids("LP-003")
        self.helper("materialize_state.py")
        with (self.root / "state.csv").open(newline="", encoding="utf-8") as stream:
            row, = csv.DictReader(stream)
        self.assertEqual(row["title"], "Paste --- into a field")
        self.assertEqual(row["qa_status"], "fail")
        self.assertEqual(row["bug_ids"], "BUG-20261214-paste")
        self.assertEqual(row["notes"], "First Retry")

    def test_late_conflict_preserves_existing_scenarios_and_allows_retry(self):
        prior = self.scenarios / "LP-003.md"
        prior.write_text("Previous evidence")
        self.import_ids("LP-002", "LP-003", success=False)
        self.assertEqual(prior.read_text(), "Previous evidence")
        self.assertFalse((self.scenarios / "LP-002.md").exists())
        self.import_ids("LP-002", "LP-004")

    def test_invalid_id_rejects_the_batch_before_writing(self):
        self.import_ids("LP-002", "area/LP-003", success=False)
        self.assertEqual(list(self.scenarios.iterdir()), [])

    def test_duplicate_verdict_preserves_previous_export(self):
        self.import_ids("LP-003")
        self.helper("materialize_state.py")
        tracker = self.root / "state.csv"
        previous = tracker.read_bytes()
        scenario = self.scenarios / "LP-003.md"
        scenario.write_text(scenario.read_text().replace("qa_status: fail", "qa_status: fail\nqa_status: pass"))
        self.helper("materialize_state.py", success=False)
        self.assertEqual(tracker.read_bytes(), previous)

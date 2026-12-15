"""Check review decisions through the published findings validator."""
from pathlib import Path
import subprocess
import tempfile
import unittest


VALIDATOR = Path(__file__).resolve().parents[2] / "skills/mine/spec-peer-review/scripts/validate-findings.sh"
REPORT = """---
schema_version: 1
review_kind: techspec
round: 1
readiness: READY
reviewer_runtime: test
reviewer_model: reviewer
generated_at: 2026-12-14T23:00:00Z
---
# Summary
Review of section 4.
# Blockers
None.
# Nits
None.
# Evidence
spec.md section 4
# Deferred Or Follow-Up
None.
"""


class FindingsTest(unittest.TestCase):
    def validate(self, report, expected):
        with tempfile.TemporaryDirectory() as temp:
            path = Path(temp) / "review.md"
            path.write_text(report)
            result = subprocess.run(["bash", VALIDATOR, "--kind", "techspec", "--round", "1",
                                     "--path", path], capture_output=True, text=True)
            self.assertEqual(result.returncode, expected, result.stdout + result.stderr)

    def test_verdict_requires_consistent_blockers(self):
        self.validate(REPORT, 0)
        self.validate(REPORT.replace("None.", "## B-001 Missing payload", 1), 1)
        self.validate(REPORT.replace("READY", "BLOCKED"), 1)
        self.validate(REPORT.replace("None.", "None.\n## B-001 Missing payload", 1), 1)

    def test_body_cannot_supply_or_override_round_metadata(self):
        self.validate(REPORT.replace("round: 1\n", "") + "round: 1\n", 1)
        self.validate(REPORT.replace("round: 1", "round: 1\nround: 2"), 1)

    def test_readiness_requires_unique_sections_and_evidence(self):
        self.validate(REPORT + "\n# Blockers\n## B-001 Missing payload\n", 1)
        self.validate(REPORT.replace("spec.md section 4", "   "), 1)
        self.validate(REPORT.replace("Review of section 4.", ""), 1)
        self.validate(REPORT.replace("# Evidence", "# Evidence  "), 0)

    def test_cited_incomplete_spec_is_evidence_but_unfilled_slots_are_invalid(self):
        blocked = REPORT.replace("READY", "BLOCKED").replace(
            "None.", "## B-001 Missing payload\n- Issue: Section 4 leaves the payload as TBD.", 1)
        self.validate(blocked, 0)
        self.validate(blocked.replace("Section 4 leaves the payload as TBD.", "<one paragraph>"), 1)
        self.validate(blocked.replace("Section 4 leaves the payload as TBD.", "TODO"), 1)

# Status and Reporting

The run's bookkeeping: one status enum, one incremental report per run, and the write-back that makes the living tree remember. The principle behind all of it: **the loop never closes silently on an open question** — every unresolved thing becomes a Blocked row, a registered bug, or a report section someone else can pick up.

## Contents

- The session status enum
- Report lifecycle
- Tracker write-back
- Round-close checklist
- Anti-patterns

## The session status enum

Every matrix row (one scenario within one session) carries exactly one of seven values:

| Status | Meaning | Terminal? |
|---|---|---|
| `Pending` | Not yet walked in this run | no |
| `Pass` | Walked; expected observable confirmed per the evidence standard | yes |
| `Fail` | The defect remains open until a committed fix passes the retest. Link the bug. | yes |
| `Fixed` | Confirmed fix with a commit and passing retest | yes |
| `Skipped` | Deliberately cut from this run; reasoning recorded | yes |
| `Blocked (needs human verify)` | Missing prerequisite or human-only action. Record the exact prerequisite or verification. | yes — waits on a person |
| `Blocked (human decision)` | Needs a product/design decision; escalated in Decisions for a Human | yes — waits on a person |

No other values, no prose statuses, no `Pass*`-with-asterisk. Nuance goes in the row's Issue link or the report narrative. A run is closeable only when zero rows are `Pending`.

Use the tracker fields in `qa-report`'s `references/state-schema.md`.

| Row | `qa_status` | Additional fields |
|---|---|---|
| Pass | `pass` | Evidence from the session |
| Fail | `fail` | Link `bug_ids`. Set `fix_status: pending` or `deferred` with a reason. For a committed fix awaiting verification, record its SHA, `fix_status: fixed`, and `retest_status: pending`. |
| Fixed | `pass` | Record the real SHA in `fix_commits`, `fix_status: fixed`, and `retest_status: pass`. |
| Skipped | `skipped` | Reason in report |
| Blocked (needs human verify) | `blocked-verify` | Missing verification |
| Blocked (human decision) | `blocked-decision` | Unresolved expected behavior |

If a defect is clear, keep `Fail` even when its repair needs approval.
Use a blocked status when you cannot determine the outcome.
If a retest fails, reopen the bug. Keep `Fail` with `retest_status: fail` and `fix_status: pending` or `deferred`.
If an uncommitted patch passes, keep the bug open, the row at `Fail`, and `fix_status: pending`.
Keep any prior `retest_status: fail`. Otherwise, leave `retest_status` empty.
Attach the replay as provisional evidence. Commit only with authorization. See `fix-loop.md`.
For multiple rows on one scenario, preserve each observation. A later pass in another session cannot clear an unresolved failure.

## Report lifecycle

One report per run at `<qa-docs-path>/reports/<YYYY-MM-DD>-<scope>.md` (`scope` = branch slug or cycle name, lowercased, non-alphanumerics collapsed to `-`). Template: `<qa-docs-path>/templates/report.md`, falling back to `assets/report-template.md`.

- **Created the moment the session matrix exists** (Step 2) — scope, personas, flows, matrix all rows `Pending`. Not at the end.
- **Updated incrementally**: after every session (row statuses, evidence, paper cuts) and after every fix (What Was Fixed, patch or commit). The on-disk report is the source of truth for resume — a run interrupted at session 3 of 7 restarts by reading the report, not by re-running sessions 1-2.
- **Never overwritten across runs.** A new run on the same scope gets a new file. Add a suffix such as `-2` for a same-day collision.
- **Final Status written last**, after the applicable checks: QA outcome, totals by impact tier, coverage, and limitations. For a QA-only request, state whether the scoped round is complete and what findings or blocked items remain. Add ready / not ready / ready-with-blocked-items only for a requested PR or release readiness decision, backed by that workflow's required evidence.

## Tracker write-back

After each session (not batched at the end):

1. Settled scenarios: update each scenario file's `qa_status` per the mapping above, `evidence` paths, and `last_report` set to this report — verdict fields only, one field per line (the state-schema merge convention).
2. Failures: `bug_ids` linked (registry updated first — dedup before mint).
3. Fixes: `fix_status`, `fix_commits`, `retest_status` per the fix loop.
4. Session debrief written to this report's Session Debriefs section, one block per charter run — the charter file itself stays untouched.

## Round-close checklist

Run before writing Final Status; every unmet item is either fixed or disclosed in Final Status — never silently dropped:

1. **Matrix terminal** — zero `Pending` rows; every `Skipped` has reasoning; every Blocked row carries its human instructions or escalation.
2. **Coverage honest** — every in-scope journey was walked by its assigned persona, or its absence is disclosed. No coverage claims without a session behind them.
3. **Bugs consistent** — every `Fail`/`Fixed` row links a registered bug id; bug statuses match reality; no orphan bugs unlinked from the tracker.
4. **Fixes proven** — every fix links its patch/commit and owning-suite or replay evidence; impacted journeys and plausible propagation paths re-walked.
5. **Tracker written** — every settled scenario's file carries the current verdict with valid enums; every session's debrief is in the report.
6. **Evidence lean and linked** — checkpoints/failures captured, paths resolve, oversized evidence pruned per the layout policy.
7. **Applicable checks recorded** — affected checks after fixes and project checks required for the requested work. Include delivery gates and current-head PR CI when delivery is in scope; a QA-only report does not invent a pre-push or PR requirement.
8. **Parity disclosed** — any production-parity deviation (mocked service, missing extension set, wifi-only) stated, since it qualifies every verdict.
9. **Fidelity clean** — no evaluator framing leaked into product surfaces; any violation disclosed with the re-run that replaced the tainted verdicts.
10. **Final Status answers the requested scope** — QA outcome, totals by user-impact tier, and material gaps. Release or PR readiness is a separate claim made only when requested and supported by the applicable checks.

## Anti-patterns

- **Report written at the end** — an interrupted run loses everything; the report exists before the first session or the run has no memory.
- **Prose statuses** — "passed but flaky on retry" is not a status; record the initial failure and the retry separately.
- **Batched write-back** — updating the tracker "later" is how rounds end without updating it at all.
- **Green-by-omission** — an empty report section reads as "nothing found"; it must read as "not run", explicitly.
- **New report file per resume** — resuming a run continues its existing dated report; only a new run gets a new file.

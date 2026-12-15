---
name: qa-execution
description: "Run a requested QA session or dogfooding exercise through public product interfaces. Record journey evidence and verify authorized fixes. Excludes routine code edits and CI-only verification."
disable-model-invocation: true
argument-hint: "[qa-docs-path]"
metadata:
  author: Pedro Nauck
  github: https://github.com/pedronauck
  repository: https://github.com/pedronauck/skills
---
# Real-user QA execution

Run planned sessions through public interfaces. Keep all results in the project's durable QA tree (default `docs/qa/`).
Use `qa-report` to create a missing tree or charter. Its references own planning, tracker fields, and bug IDs.

## 1. Select sessions

Read the tree's README, relevant charters, scenarios, and related open bugs.
Honor an explicit target. For branch QA, cover the user-visible diff and an adjacent canary if shared behavior can regress.
If the diff is the only target and has no user-visible change, report that result without creating a run.
For a release, use the planned journeys.

Check the real build, authentication, data, and required prerequisites for each journey. Use existing current evidence.
Resolve setup problems within authorization. Never mock a missing service or use unrelated checks to delay a focused probe.
Record remaining gaps against affected rows and continue independent work, including public CLI or HTTP journeys.

## 2. Create or resume the report

Use `references/status-and-reporting.md` for matrix statuses, tracker mapping, and closure.
Order charters by risk. Each session has one persona, journey, tour, and time box.
Create a row per scenario in that session.

- **New run** — Create `reports/<YYYY-MM-DD>-<scope>.md` before the first session.
  Use the project's `templates/report.md` or `assets/report-template.md`. Initialize rows to `Pending`. Never replace a previous run.
- **Resume** — Open the existing report. Check the build and scope before reusing evidence.
  Continue pending work. Repeat only interrupted or invalidated observations. Preserve previous findings and explain invalidations.

## 3. Walk the journey

Follow `references/session-protocol.md` for evidence and browser commands. Apply `references/persona-fidelity.md` throughout the session.
Use the persona's device, network, locale, and entry point. Reach the true end state through actions available to that user.
Never use code, internal state, or developer shortcuts to decide the outcome.

Capture direct evidence of the expected behavior. For saved state, confirm it through an independent public read and after refresh.
Capture transient feedback while visible.
Record checkpoints, friction, and divergences. Keep private data out of reports and evidence.
Record a stall as a finding. End the session and retry once from a clean start. Preserve the first failure.
For a human-only action such as a real payment, record the exact verification needed. Never simulate success.

## 4. Probe the selected risk

Run the charter's tour within the same session. Consult `references/tours.md` for tour details and `references/edge-cases.md` for relevant probes.
Record attempted probes, including clean outcomes. If time is limited, prioritize Blocks-Completion, Data-Loss, then Trust-Damage.
Mark omitted rows `Skipped` with reasons.

## 5. Check experience risks

Use `references/lenses.md` for usability reviews, full runs, or unresolved experience risks.
Reuse observations from the walk. Repeat only what needs more evidence.

## 6. Record results after each session

Use `qa-report`'s `references/bug-registry.md` for impact and deduplication.
Search existing symptoms and `bug_ids`. Append `## Re-found` for a repeat. Reopen regressions under `## Regressed`.
For a new symptom, record impact, persona, journey step, reproduction from entry, and evidence under a new bug ID.
Link affected scenarios. Update the matrix, tracker, and Session Debriefs immediately. Leave the charter unchanged.

## 7. Handle fixes between sessions

Respect a report-only request. Before editing, apply the authorization and risk criteria in `references/fix-loop.md`.
Record the cause and patch. Verify the invariant in the owning suite or by replay.
Repeat the affected journey as the original persona from a clean start and check adjacent journeys when the defect could spread.
Update the report after each fix. Reserve `Fixed` for a passing retest with the required commit SHA. Document uncommitted fixes as provisional.
Keep unresolved failures visible. Send actual product choices to Decisions for a Human with options and a recommendation.

## 8. Close the run

Check the tracker against `qa-report`'s `references/state-schema.md` and the round-close checklist in `references/status-and-reporting.md`.
A run with pending rows is incomplete. Leave it resumable.
Report the inspected build, coverage, findings by impact, blocked work, and skipped journeys.
After changes, verify affected behavior and required project checks.
Assess PR or release readiness only on request. Require current evidence for each delivery gate, including current-head CI when applicable.

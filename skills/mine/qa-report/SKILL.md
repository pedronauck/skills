---
name: qa-report
description: "Create or update living QA docs, journey/scenario plans, persona session charters, and the durable bug registry. qa-execution owns live sessions, browser evidence, and fix loops."
disable-model-invocation: true
argument-hint: "[qa-docs-path]"
metadata:
  author: Pedro Nauck
  github: https://github.com/pedronauck
  repository: https://github.com/pedronauck/skills
---
# Real-user QA planning

Maintain one durable QA tree per project. Use the requested path or `docs/qa/` at the repository root.
Plan sessions here. Only `qa-execution` can count a journey as covered after a persona completes it.

## Select the work

- For a specific journey, bug, or tracker repair, change only the affected records. A named target needs no branch diff.
- For a branch review, identify the user-visible changes first. If there are none, report that result without creating a tree.
- For a release, cover the high-value journeys and project personas. Choose smoke, targeted, full, or sanity scope from `references/session-charters.md`.
- Route CI, security, load, and integration checks to the project's technical suites. Record any dependencies on these checks.

## Use the existing records

Start with the tree's README, affected scenarios, open bugs, and related journeys and charters.
Use `references/qa-docs-layout.md` to initialize a missing tree, seed templates, or migrate legacy records.
Migrate only on request. If the durable path is unavailable, report the cause. Never substitute a temporary directory.

Use `references/state-schema.md` for exact fields, enums, and identifiers.
Repair unambiguous frontmatter errors before using the affected records. Report repairs and isolate unresolved conflicts.
After parallel edits, merge duplicate behaviors or symptoms under the older ID. Use the latest applicable `last_report` for verdicts.
Preserve evidence, update references, and record the merge in the cycle report before retiring a duplicate.

## Plan a journey

Reuse valid records. Read each reference only when creating or changing its artifact.

1. Select an existing persona from `personas.md`. Use `references/personas.md` for a missing persona or changed audience.
2. Map the journey before deriving scenarios. Follow `references/journeys-and-flows.md` for `journeys/J-<slug>.md`.
   Include the YAML map and Mermaid flow from entry through decisions and side effects to the true end state.
   Include at least one abandonment path.
3. Use `references/taxonomy.md` to select relevant risks. For full coverage, consider all five dimensions and explain omissions.
   Maintain one `scenarios/<AREA>-<slug>.md` per behavior. Link the journey and record overlaps.
   Set new or changed behaviors to `untested`. Preserve valid verdicts, IDs, evidence, and bug links for unchanged behavior.
4. Assign at least one charter per journey. Prioritize impact and reach.
   Use `templates/charter.md` (seed `assets/charter-template.md`) for new `charters/CH-<slug>.md` files.
   Preserve the headings for mission, persona, journey, one tour, time box, and must-try actions.
   Reuse an existing mission unchanged. Give a different mission its own charter.

## Record a known finding

Use `references/bug-registry.md` for the five impact tiers, deduplication, and IDs.
Search `bugs/` and scenario links for the symptom. Append history to a match.
Create `BUG-<YYYYMMDD>-<slug>` only for a new observed symptom.
Use `templates/bug.md` (seed `assets/bug-template.md`) and preserve its headings.
Link the ID in each affected scenario's `bug_ids`. A risk alone belongs in the plan.

For stable or regression-prone journeys, use `references/automation-backlog.md` to record E2E candidates in `automation-backlog/`.
Keep one file per candidate. Keep automation fields out of scenarios and charters.

## Check the result

Check the affected records, or the whole plan for a full cycle.
Verify that each planned journey has a flow, an assigned persona, and a charter.
Check scenario IDs, journey links, verdicts, and links from scenarios to each open bug.
Report gaps and the planned scope. Keep execution coverage separate from planning completeness.

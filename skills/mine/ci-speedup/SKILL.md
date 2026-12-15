---
name: ci-speedup
description: "Measure or reduce GitHub Actions runtimes for CI, deployment, and release workflows while preserving coverage. Excludes initial setup and individual check failures."
---

# CI speedup

Measure the critical path of an existing GitHub Actions pipeline. Preserve coverage.
For a timing audit, report evidence and estimated savings. For implementation, verify the changed graph.
When delivery is authorized, use one PR to measure the result.

## Invariants

These hold for every change. They exist because each one has broken a real pipeline.

- **Same coverage.** Every check that gated a merge still gates it, or the PR names where it moved (default-branch push, nightly, label opt-in) and why. Never delete or weaken a test, loosen a lint rule, or add blanket retries to buy time.
- **Fail closed.** Scope selection runs everything on an unknown path, a failed diff, a malformed input, and every non-PR event.
- **No trigger-level `paths`/`paths-ignore`** on a workflow that provides a required check or that a deploy listens to: the check stays pending forever and the deploy never fires. Skip inside the workflow instead.
- **Keep contracts by name.** Before renaming anything, find who consumes it: required status checks, `workflow_run` listeners (they match the workflow `name:`), commit-subject prefixes used by release jobs, OIDC trusted-publisher configs (they match the workflow filename), files generated or synced from another repo.
- **One stable gate job** with `if: always()` can aggregate a split workflow. Preserve required check names until the owner migrates them. It must reject `failure`, `cancelled`, and any skip the scope did not ask for.
- **Side effects wait for the whole gate.** A job that publishes, deploys or tags depends on the gate for the exact commit, never on a subset of the split jobs. Letting default-branch runs finish instead of cancelling must not let an older commit deploy last (`references/release-deploy.md` §Ordering).
- **A split proves its own coverage.** Shards and lanes are checked against the inventory of what should have run; a green matrix alone does not show that (`references/tests.md` §Prove the partition).
- **Only the default branch writes caches.** Pull requests restore. This includes implicit writers such as setup actions and Buildx `cache-to`.
- **Runner rule.** In private or internal repos the heavy jobs run on Ubicloud; public repos stay on GitHub-hosted runners. Read `references/runners.md` before touching `runs-on`.
- **Repo settings are the owner's.** Branch protection, required checks, merge queue, GitHub App installs, secrets and variables are listed in the PR as follow-ups, not changed, unless the user asked for them.

## Procedure

1. Measure with `references/audit.md` and `scripts/ci-baseline.sh <owner/repo>`.
   Identify critical steps, fixed setup cost, required checks, and downstream consumers.
   If timings are unavailable, separate static observations from unverified estimates.
2. Select changes from the table by net savings after setup costs. Check the graph, caches, and runner size.
   For a pipeline near three minutes, prefer simple concurrency or timeout changes.
3. For implementation, use an isolated worktree and branch from the current remote default branch.
   Reuse the assigned worktree on resume. Follow repository conventions for action pins, job names, and setup.
4. Validate the workflow and scope selection. For the bundled selector, run `python3 assets/ci-scope.py --self-test` from the skill directory.
   Trace PRs, default-branch pushes, releases, dispatches, and reruns through the gate. Record untested side effects as risks.
5. When authorized, push and open or update the PR. Check job results and durations on its current head.
   Compare similar changes, runner classes, and cache states. Identify cold caches and any change in runner-minutes.
   Investigate queued Ubicloud jobs, including app access. Report the blocker before changing runner policy.
   Without comparable CI results, report estimates and missing evidence. Local test times cannot establish a CI gain.

## What to apply

| Measured symptom | Change | Read |
|---|---|---|
| New pushes pile up runs; title edits restart CI | Cancel superseded PR runs. Keep `edited` for title and body checks in a separate workflow. Exclude it from heavy code jobs. | `references/pipeline.md` §Concurrency |
| Docs-only or single-area PRs pay the full pipeline | `changes` job with a conservative scope script, skips inside the workflow, gate that knows the expected skips | `references/pipeline.md` §Scope, §Gate |
| One serial `verify`/`check` chain dominates | Split into parallel jobs that depend only on `changes`; keep the local script intact | `references/pipeline.md` §Parallel jobs |
| A single test or E2E job is the critical path | Framework-native shards, per-suite jobs, worker settings matched to the runner | `references/tests.md` |
| Install, browser download or toolchain setup repeats in every job | One setup composite, content-addressed dependency cache, version-keyed browser cache, install only what the job needs | `references/caching.md` |
| Turborepo recomputes identical work on every run | Persist `.turbo/cache`, fix task `inputs`/`env`/`outputs` first; remote cache only if the owner provides one | `references/caching.md` §Turborepo |
| The same build runs in several jobs | Build once and pass an artifact, when the artifact is cheaper to move than to rebuild | `references/caching.md` §Build once |
| Docker builds from scratch | Buildx layer cache, one job per image, build only when image inputs changed | `references/caching.md` §Docker |
| Heavy suites gate every PR push | Fast lane on PRs, heavy lane on default-branch push/nightly/label; needs an owner decision | `references/pipeline.md` §Lanes |
| Private repo on 2-vCPU GitHub runners | Ubicloud labels sized to the job | `references/runners.md` |
| Deploy or release redoes CI work, or CI redeploys on cron | Reuse CI results, scope release packaging, non-cancelling publish group | `references/release-deploy.md` |
| Hung jobs hold runners | `timeout-minutes` at about twice the slowest observed duration | `references/pipeline.md` §Hygiene |

Bundled files:

- `scripts/ci-baseline.sh` (read-only): per-job and slowest-step durations for recent runs.
- `assets/ci-scope.py`: fail-closed PR scope selection with a built-in self-test.
- `assets/setup-action.yml`: Bun setup composite with dependency, Turbo and Playwright caches.
- `assets/ci.workflow.yml`: workflow skeleton with `changes`, parallel lanes, shards and `CI gate`.

## PR format

Use the repository template and commit convention. Include the evidence below in matching sections.
Use this outline when no template exists. Omit empty optional sections.

```markdown
## Summary
<What was slow, what changed, and the measured result in one or two sentences.>

## Before / after
| Run | Wall clock | Critical path | Runner-minutes |
|---|---|---|---|
| Before (<run link>) | | | |
| After, cold caches (<run link>) | | | |

## Changes
- <mechanism>: <what and why, with the measured or expected saving>

## Coverage
<Checks that moved, were merged or were skipped by scope, and where each still runs. "Unchanged" when nothing moved.>

## Follow-ups for the owner
- <setting, secret, app install or decision the PR depends on or recommends>

## Risks
- <what could regress and how the gate or a later run catches it>
```

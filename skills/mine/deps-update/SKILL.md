---
name: deps-update
description: "Upgrade all Bun dependencies in an isolated worktree. Adapt breaking changes and compare failures with the baseline. Excludes individual package upgrades."
---

# Deps update

Use this workflow for a full Bun upgrade. Confirm `bun.lock` or `bun.lockb` before changing dependencies.
If neither exists, report the package manager mismatch. Never convert the project implicitly.

## 1. Worktree

Use an isolated worktree. Keep the user's checkout untouched.
On resume, verify the assigned worktree, branch, and base before continuing.
For a new run, fetch the current remote default branch. Use the host worktree tool when available.
Otherwise run `git worktree add ../<repo>-deps-<date> -b chore/deps-latest-<YYYY-MM-DD> origin/<default>`.
Run all remaining commands in that worktree.

## 2. Baseline

Identify the repository's type, lint, test, and build checks from package scripts and CI.
Install the locked baseline with `bun install --frozen-lockfile`. Record the base commit, Bun version, commands, and specific failures.
Resolve setup errors separately. If the baseline remains unavailable, disclose which comparisons are inconclusive.

## 3. Upgrade

```bash
bun update --recursive --latest
```

Compare root and workspace manifests with `git diff -- package.json '**/package.json'`.
Inspect the lockfile for resolved versions, including changes within unchanged ranges.
Separate direct upgrades from transitive changes. Treat major upgrades and minor upgrades below 1.0 as potentially breaking.

## 4. Research what breaks

Read the release notes or migration guides across each breaking version range.
Use official sources, the project's documentation tools, or the upstream changelog.
Inspect callers, configuration, peer dependencies, and runtime requirements for affected usage.
Record required adaptations and explain unaffected breaking changes. Investigate smaller upgrades when checks or runtime evidence implicate them.

## 5. Adapt and verify

Adapt affected callers using repository conventions. Repeat the same checks under equivalent conditions.
Compare failing cases and diagnostics. An unchanged failure count can hide a new regression.
Never suppress failures, skip tests, or weaken lint rules.
If an upgrade remains blocked, isolate that package at the prior version. Regenerate the lockfile and repeat affected checks.
Record why the package remains on hold and what would unblock it.

When the repo has an app, start it and exercise what the breaking upgrades touch; checks alone don't cover runtime behavior.

## 6. Commit and PR

Report the worktree, validation, remaining risks, and held packages even for local-only work.
Commit, push, and create or update a PR only within authorization. Follow repository conventions.
When separate commits fit, isolate manifests and lockfile from each adaptation.
Use the repository PR template and language (English by default). Include the evidence below in matching sections.
Use this outline when no template exists. Omit empty optional sections.

Title: `chore(deps): update all dependencies to latest (<YYYY-MM-DD>)`

```markdown
## Summary
<N> packages updated across <M> workspaces (<X> breaking). <One sentence on adaptations and check status.>

## Updated packages
| Package | Workspace | From | To | Bump |
|---|---|---|---|---|
<breaking bumps first, then minor, then patch>

## Breaking changes and adaptations
### <pkg> <old> → <new>
- **What changed:** <the change that hit us> ([release notes / migration guide](<url>))
- **Impact here:** <files or features affected>
- **Done:** <what was changed>

## Reviewed, no change needed
- **<pkg> <old> → <new>:** <breaking change and why our usage isn't affected>

## Held back
- **<pkg>** kept at <version>: <reason and what unblocks it>

## Validation
| Check | Before | After |
|---|---|---|
| `<command>` | <pass / N failures> | <pass / N failures> |

<Pre-existing failures, and what was exercised in the running app.>

## Risks and follow-ups
- <runtime behavior the checks don't cover, deprecations to address later>
```

For PR delivery, verify the pushed head and include the PR URL.

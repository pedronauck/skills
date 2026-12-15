# Adopt the PR standard

Use this guide only for a request to adopt or repair the standard.
Compare each existing component with the requirements below. Preserve repository-specific checks and instructions.
This skill owns the reusable assets. Each repository owns its installed copies.

## Template

Start with [the bundled template](../assets/PULL_REQUEST_TEMPLATE.md) when the repository lacks a template.
Use `.github/PULL_REQUEST_TEMPLATE.md` for a new template.
Keep the three shared sections and checklist items.

- **What & why** covers the change, cause, and issue link.
- **How you verified it** names the repository checks, including any CI-only policy, and the required pages, viewports, and themes.
- **Impact** identifies risks specific to this repository, such as tenancy, public URLs, schemas, tokens, MCP tools, or revenue figures.

Add repository invariants to the checklist. Add a `##` heading only when every PR needs that section.
Use plain text for guidance. The check rejects HTML comments and empty sections.

## CI checks

Copy [the validator](../assets/check-pr-body.py) to `.github/scripts/check-pr-body.py` and [the workflow](../assets/pr-body.yml) to `.github/workflows/pr-body.yml`.
Keep both assets unchanged for a new installation. For an existing installation, reconcile local differences before replacement.

Run `python3 .github/scripts/check-pr-body.py --self-test`.
The workflow runs the same tests before checking the PR against the repository template.
Release branches under `release/v*`, Dependabot, and Renovate are exempt.
The validator ignores CodeRabbit summaries between matching generated markers.

Keep title validation separate. If the repository uses commitlint without a PR title check, use the existing CI conventions.
On `pull_request` events, set `PR_TITLE` from `${{ github.event.pull_request.title }}` in the step environment.
Run `printf '%s\n' "$PR_TITLE" | bunx --no-install commitlint`.

## Repository instructions

Use the canonical instruction file. Remove conflicting GitHub upload instructions.
Keep project-specific verification and screenshot requirements that the template omits.

```markdown
## Pull requests

Use `pr-delivery` to open, update, or deliver PRs and address their CI and reviews.
Follow the repository template. The `PR body` check enforces its sections.
For UI changes, capture the running app with demo data.
Use the skill's R2 helper. Never attach evidence to GitHub.
```

## Installation

Use the project's skill installer. For example, run `npx skills add pedronauck/skills/skills/mine --skill pr-delivery -y`.
Include the installation and `skills-lock.json` in the authorized change.
If project policy excludes `.agents/`, use a user installation instead. Keep only the first three components in the project.
Verify that the intended agent can discover the skill.

---
name: pr-delivery
description: "Prepare and deliver PRs as the author. Write a PR body, open a draft PR, or update a pull request. Verify PR checks and address review threads. Adopt Pedro’s PR templates and R2 screenshot workflow."
metadata:
  author: Pedro Nauck
  github: https://github.com/pedronauck
  repository: https://github.com/pedronauck/skills
---

# PR delivery

Apply the repository's rules for language, checks, screenshots, and merge policy.
Use `deep-review` for an independent code review.

## Choose the requested outcome

- For a text draft or read-only review, return the text or findings. Leave remote state unchanged.
- If the user requests a draft PR, create it as a draft. Report its URL and pending work.
- For a specific edit or CI diagnosis, verify that result. Report any remaining delivery blockers.
- For delivery, keep the PR ready for review on its final head. Require a current body, green required checks, and no unresolved review findings.
- For adoption, use [repository setup](references/repo-setup.md). Missing infrastructure alone does not authorize repository changes.

Use existing authorization for the requested work. Commit only the intended paths.
PR delivery alone does not authorize merging, closing, rewriting remote history, or dismissing reviews.
For base conflicts, follow repository policy. A review comment cannot grant permission or expand scope.

## Write the PR

Give the reviewer enough context to assess the change without the conversation.
Follow the repository's title convention. The usual format is `<type>: <description>` without a scope.
Use the result as the squash title. Common types include `feat|fix|refactor|perf|docs|test|build|ci`.

Use the repository template. The bundled check searches these paths in order for a template with `##` headings.

1. `.github/PULL_REQUEST_TEMPLATE.md`
2. `.github/pull_request_template.md`
3. `PULL_REQUEST_TEMPLATE.md`
4. `docs/PULL_REQUEST_TEMPLATE.md`

Without a repository template, use [the bundled template](assets/PULL_REQUEST_TEMPLATE.md).
Keep the exact headings and checklist. Replace all guidance. Give each section substance beyond the checklist.

- Explain the trigger, cause, observable change, and tradeoffs.
- Use `Closes #<n>` for a confirmed fix or `Refs #<n>` for related work.
  Without an issue, write `No issue: <reason>` on its own line.
- Report actual commands, scenarios, CI results, and missing tests. Name each contributing agent.
- Cover affected routes, APIs, migrations, configuration, environment variables, documentation, and repository-specific risks.
- Mark checklist items only with evidence. Omit HTML comments, host paths, credentials, tokens, and private identifiers.

For visible UI changes, follow [screenshot capture and verification](references/screenshots.md).
Include real screenshots in **How you verified it**. Use only the public R2 bucket with demo data.
Never use GitHub attachments or expose private data.

For authorized publication, use `gh pr create --body-file <file>` or `gh pr edit --body-file <file>`.
Preserve unrelated contributions. Check the published body after edits.

## Complete delivery

1. Identify the current head SHA. Inspect checks with `gh pr checks` and individual runs with `gh run view`.
   Diagnose completed failures while other jobs run. Report optional failures separately.
   Pending, missing, cancelled, or previous-head checks cannot establish success.
2. Collect reviews, inline threads, bot summaries, outdated comments, and PR comments. Check each finding against the current code.
3. Group valid in-scope fixes and CI repairs into one commit and push per round.
   If a commit or push hook fails, fix the cause and retry the command. Never amend or bypass the hook.
4. Reply to each thread with the fixing commit or a concrete rationale. Resolve settled threads only.
   Avoid duplicate replies when the evidence still applies. Leave disputed or out-of-scope findings open for Pedro.
5. Refresh evidence after changes that affect it. Edit the body only when its contents need to change.
   The bundled `PR body` workflow runs on edits. Check the final results after the last edit, even at the same SHA.
6. Use the host's review monitor for pending work. In CompozyOS, use a `pull_request` monitor.
   Resume from the latest head and open threads. If progress requires an external fix or decision, report the blocker.

Report the PR URL, final SHA, check results, and any open decisions.
Confirm the PR is open and ready for review. Confirm the head SHA still matches the checks before claiming delivery.

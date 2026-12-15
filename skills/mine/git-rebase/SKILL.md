---
name: git-rebase
description: "Rebase branches and resolve cross-commit conflicts while preserving changes. Excludes merge-commit workflows, cherry-picking, and repository setup."
metadata:
  author: Pedro Nauck
  github: https://github.com/pedronauck
  repository: https://github.com/pedronauck/skills
---

# Git rebase

Preserve both sides' intended behavior and unrelated work.
A rebase alone does not authorize publication, global settings changes, or commit edits such as squash, reorder, or drop.
Require explicit permission for `git restore`, `git stash`, `git reset`, `git checkout`, `git clean`, and `git rm`.

## Start or resume

Inspect `git status`, the branch, and the requested target. Reuse current fetch evidence.
For authorized remote updates, record the remote branch SHA before the rebase.

- **Active rebase** — Check the original target and paused step against the request. Resume only the requested operation. Never abort or skip another operation to start yours.
- **New rebase** — Record HEAD. Reuse a verified backup or create one for valuable history.
  On a clean branch, run `bash <skill-dir>/scripts/pre-rebase-backup.sh`. Preserve conflicting work in place.
  Use `git rebase --no-autostash <target>` to prevent implicit stashing. Never move a branch in use by another worktree.
- Preserve the commit sequence. Consult [strategies](references/strategies.md) for shared branches, repeated conflicts, or requested history edits.

## Resolve conflicts

1. Inspect the base and replayed commit. During rebase, `ours` includes the target and prior replays. `theirs` is the replayed commit.
2. Use [index inspection and helpers](references/scripts-tools.md) for unmerged paths or missing sides.
   Consult [semantic patterns](references/resolution-patterns.md) for API changes and [automatic resolution](references/automation.md) for strategy options.
3. Preserve validation, state, and compatibility contracts. Reuse decisions while their assumptions hold. Keep merge history comments out of production code.
4. Stage only resolved paths. Review `git diff --cached` before `git rebase --continue`.
   For an empty change, verify whether the target already contains its behavior. Never skip a commit to bypass a conflict.

Use [troubleshooting](references/troubleshooting.md) for operational failures. A backup does not authorize destructive recovery.

## Verify the result

Verify the new base, patch series, and unrelated work. Run affected tests and the repository's delivery gate.
Avoid repeating the full suite per file. Fix production regressions without weakening tests.

Publish only when authorized. For rewritten history, use `--force-with-lease=refs/heads/<branch>:<observed-remote-sha>`.
Never refresh the expected SHA without reviewing the new commits.
If the lease fails, inspect concurrent changes. Never force unconditionally.
Verify required CI on the published head before declaring delivery.

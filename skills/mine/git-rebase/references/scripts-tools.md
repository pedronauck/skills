# Conflict inspection

Run these commands in the target repository. Resolve helper paths from the installed skill directory.

```bash
git status --short
git diff --name-only --diff-filter=U
git show REBASE_HEAD
git show :1:path/to/file  # merge base
git show :2:path/to/file  # rebased target state (ours)
git show :3:path/to/file  # replayed commit (theirs)
```

A missing stage can mean an addition or deletion. Inspect the available stages with `git ls-files -u -- <path>`.
Check the deletion rationale and current consumers before you restore behavior.

- [Analyze conflicts](../scripts/analyze-conflicts.sh) reports unmerged paths during a rebase. It previews the first standard conflict in regular files.
- [Validate the resolution](../scripts/validate-merge.sh) before continuing. It rejects unmerged paths and checks staged and unstaged diffs separately for new markers.
- [Create a backup](../scripts/pre-rebase-backup.sh) only before a new rebase on a clean branch.

A file can lack markers while its index entries remain unmerged.
Git's `diff --check` can flag a Markdown underline of exactly seven equals signs.
Inspect the reported hunk before editing documentation. Preserve intentional examples and report any repository check that still fails.
These checks cannot establish the correctness of committed changes. Run the repository's behavioral checks.

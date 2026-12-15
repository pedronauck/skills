# Automated conflict resolution

Use automation only when you know the required behavior and can inspect the result.
Prefer Git's default merge strategy. During a rebase, `-X ours` favors the target and previously replayed commits.
`-X theirs` favors the replayed commit. Both options can discard intended behavior in conflicting hunks.

Use `-s` for a strategy and `-X` for a strategy option.
Check the [Git rebase manual](https://git-scm.com/docs/git-rebase) for options compatible with the installed Git version.
Never select a side merely to clear a conflict. Verify the behavior and run the repository checks.

Update the skill catalogue in README.md for $ARGUMENTS.

Use the requested scope or infer it from staged, unstaged, and new packages.
If the change is already committed, inspect the relevant commit.

Compare the affected entries with `skills/{mine,curated,marketing}/*/SKILL.md`.
Ignore nested copies in imported packages.
Use the published description to explain when to choose each skill.
Keep one entry per package in alphabetical order within its bucket.
Correct stale names, links, and removals. Preserve unrelated edits.

Verify that each catalogue link resolves to the intended package.
Report any mismatch between the catalogue and the packages.
This command changes only README.md. Do not run `make update` or install skills.

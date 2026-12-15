# Skill catalogue

Edit published packages in `skills/<bucket>/<directory>/`.
The directories `.agents/skills` and `.claude/skills` mix catalogue links with private installations.
Do not edit through these links or publish private installations.

- `mine` contains original skills. For `curated` and `marketing`, check ownership in `upstream/sources.json`.
- Edit `local` packages here. For `verified` packages, use [the updater](docs/upstream-skills.md). Direct edits block future updates.
- Use `make status` for offline provenance. Use `make check SKILL=<directory>` for a remote comparison.
  Bare `npx skills check` can modify installations. The root lock belongs to the development environment.

Keep catalogue maintenance instructions out of published packages. Bundled prompts, agent guides, and workflow templates apply only within their own scope.
Plans and research record past decisions. They do not define current workflows.

Update the README index when the catalogue changes. Run `make link` after package or discovery metadata changes.
For [discovery changes](README.md#checking-discovery), check a matching request and a similar request that belongs elsewhere.
Use `make help` to find the suite for the affected workflow. Run `make test` for all repository suites.

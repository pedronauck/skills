# External review workers

Use the host's [native dispatch](orchestration.md#engines) by default.
Use an external runner only when authorized. Each invocation can consume paid credits and share review context.
Check that the selected runtime can access the repository and write the assigned draft.
Use its advertised provider, model, and effort options. Preserve explicit selections.

## Dispatch

For a configured command-line reviewer, run the bundled driver from the reviewed repository root.

```bash
python3 <skill-dir>/scripts/run_jobs.py --out <out> [--jobs-file <out>/<stage>-jobs.json] \
  --command "<reviewer executable and flags> <prompt-file flag> {prompt}"
```

Replace the angle brackets with the installed reviewer's arguments. Keep the literal `{prompt}` placeholder.
The driver splits the template into arguments and passes a file path. It does not evaluate shell pipelines.
Use the same compact draft and local submit command as native workers.
Limit `--workers` to available capacity (default 4, maximum 6).

The driver preserves valid results and keeps per-attempt logs and backups in `<out>/runs/`.
It validates drafts even after timeouts or nonzero exits. Logs alone cannot establish a verdict.

## Recover

- **Exit 1** — Inspect job status and `<out>/runs/<label>.*.attempt-*.err`. Use the repair prompt for an invalid artifact.
  Repeat the investigation only for missing results or missing evidence. Preserve other jobs.
- **Exit 2** — Inspect `<out>/run-blocker.json`. Resume the same command when capacity returns.
  The default block pattern is `usageLimitExceeded`. Add `--block-on <pattern>` for other provider messages.
- **Exit 3** — Source or evidence changed. Refresh preparation and reassess applicability before dispatch.
- **Unavailable reviewer** — Report the missing executable, model, or capability and supported options.
  Use a substitute only with authorization. Record any substitution.

Run global validation before merging findings.

---
name: electron-release
description: "Plan or debug Electron releases across CI, production builds, signing, notarization, distribution, and update delivery. Use electron-builder for individual tool settings."
allowed-tools: Read, Grep, Glob, Bash
---

# Electron production releases

Identify the requested outcome, target platforms, release channel, version, and commit.
Inspect the repository's package manager, packaging configuration, and actual CI triggers.
Use `electron-builder` for individual packaging options. Use [patterns](references/patterns.md) for the relevant platform or delivery step.

## Select the work

- **Plan** — Map the path from source to installed update. Identify missing checks, permissions, and recovery steps.
- **Diagnose** — Locate the first failed step using logs and artifacts from the affected build.
  Reproduce that step without publishing. Verify the repair against the same platform and channel.
- **Prepare** — Build and test the requested artifacts. Check whether a build command can also upload or publish.
  Keep publication disabled during local verification.
- **Release** — Tag, push, upload, or expand distribution only within existing authorization.
  Confirm the intended commit, version, channel, and workflow trigger before each external action. Never replace an existing release.

## Production checks

Use the repository's audit, type, lint, test, E2E, and bundle checks. Reuse results for identical inputs.
Check SemVer, release notes, target architectures, production flags, and size budgets.
Keep private source maps, credentials, and sensitive logs out of release artifacts.

Verify IPC validation, CSP, context isolation, disabled renderer Node integration, sandboxing, and HTTPS.
Keep signing credentials in the approved secret store. Never log their values.

| Target | Evidence required for distribution |
|---|---|
| Windows | Verify the trusted signature and expected publisher. Follow the project's EV or managed signing requirements. Never distribute self-signed builds. |
| macOS | Verify Developer ID, hardened runtime, entitlements, and notarization for the distributed artifact. |
| Linux | Generate and verify the GPG signature for each distributed package. |

Install and launch the packaged app. Exercise its essential behavior.
Check the update path from a previous supported version through download, installation, and relaunch.
Confirm the running version and user data after the update.
Use an isolated test feed for rehearsal. Check the actual channel, metadata, and referenced downloads after publication.

## Rollout and recovery

Use the project's staged rollout policy. Check failures and adoption before expanding.
If a release fails, pause expansion within authorization. Preserve the affected artifacts and diagnostics.
Distribute a correction under a higher version, even when restoring earlier behavior.

Report what you verified for each platform. Distinguish local artifacts, signed builds, published releases, and confirmed updates.
Missing evidence prevents the corresponding readiness claim. Continue independent checks.

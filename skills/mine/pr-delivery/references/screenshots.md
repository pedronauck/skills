# Screenshots for UI changes

Use seeded or demo data only. Inspect each capture for customer data, tokens, and secrets before any upload.
The R2 bucket is public.

## Capture the running application

Follow the repository's viewport and theme requirements. Otherwise capture desktop at `1440×900`.
Include mobile at `390×844` and dark mode when the application supports them.
For a visual fix, include the previous state. For interactions, add a short MP4 or WebM recording when useful.

Use the repository's screenshot tools or Playwright configuration first.
For a public page without project tooling, run this command against the development server.

```bash
npx --yes playwright@latest screenshot --viewport-size=1440,900 --wait-for-timeout=2000 <url> <abs-out.png>
```

Use `--color-scheme=dark` or `--full-page` as needed.
For authenticated states, use the project's development login and a Playwright script.
Open every capture. Check the screen, interaction state, theme, and fonts. Reject blank, loading, and error frames.
Repeat the capture if a later commit changes the visible result.

## Publish and verify

Use `wrangler whoami` to check the account that owns the bucket.
The helper accepts `PR_EVIDENCE_BUCKET` and `PR_EVIDENCE_PUBLIC_URL` overrides.

From the PR repository, run the [upload helper](../scripts/upload-evidence.sh) from this skill's directory.

```bash
bash <pr-delivery-dir>/scripts/upload-evidence.sh '<file.png>#<alt text>' ...
```

For detached HEAD, supply `--slug <slug>`.
The helper stores files under `<owner>/<repo>/<slug>/<sha>-<random>/`.
It checks HTTP 200 and the expected content type.
Use the returned Markdown only after a successful exit.
If an upload fails, diagnose the failure. Never substitute `gh pr create --attach`, drag-and-drop, or GitHub uploads.
Report missing evidence in **How you verified it** and to the user. Green CI alone cannot confirm UI evidence.

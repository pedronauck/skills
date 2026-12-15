# Publish to GitHub

Recipes for `--publish`. Everything goes through `gh api`; `R` is `owner/repo`, `N` is the PR number. Bodies come from files (`-F body=@file`) rather than inline shell strings.

## Reviewer identity

GitHub rejects `APPROVE`/`REQUEST_CHANGES` on a PR authored by the authenticated user. Detect identity first:

```bash
AUTHOR=$(gh api repos/$R/pulls/$N --jq .user.login); ME=$(gh api user --jq .login)
```

Default to `EVENT=COMMENT`, including SHIP. Keep COMMENT when the reviewer is the author.
Only a separate bot or machine reviewer with `request_changes_workflow: true` can request changes for open Critical or Major defects.
Never infer approval authority from a SHIP verdict. Verify the remote PR head against the reviewed commit before publishing.

## 1. Upsert the walkthrough comment

One comment per PR, edited in place through its marker:

```bash
set -euo pipefail
IDS=$(gh api "repos/$R/issues/$N/comments" --paginate \
  --jq '.[] | select(.body | contains("<!-- deep-review:walkthrough -->")) | [.user.login, .id] | @tsv')
CID=$(awk -v me="$ME" '$1 == me {print $2; exit}' <<< "$IDS")
if [[ -n "$CID" ]]; then
  gh api "repos/$R/issues/comments/$CID" -X PATCH -F body=@"$OUT/walkthrough.md"
else
  gh api "repos/$R/issues/$N/comments" -F body=@"$OUT/walkthrough.md"
fi
```

## 2. Anchor defects and advisories

Inline comments must land on changed lines. The valid ranges are in manifest.json. Every in-diff defect **and every in-diff advisory** becomes an inline comment; low severity is not a collapse reason. Outside-diff or drifted anchors move to the matching review-body section. On a GitHub 422 despite the precheck, move that result to the body and continue.

## 3. Post the review submission

`comments.json` has one entry per anchorable defect/advisory. Render `body` from the result block template and preserve its fingerprint marker:

```json
[{ "path": "internal/store/queue.go", "line": 42, "side": "RIGHT",
   "start_line": 38, "start_side": "RIGHT", "body": "<rendered result block>" }]
```

Use `start_line`/`start_side` only for multi-line ranges. The review body starts with `**Defects posted: <n> · Advisories posted: <n>**`, includes Outside diff, Duplicates, and results whose anchors were unavailable, then ends with `Reviewing files that changed between <base> and <head>.`:

```bash
jq -n --rawfile body "$OUT/review-body.md" --slurpfile c "$OUT/comments.json" \
  --arg ev "$EVENT" '{event:$ev, body:$body, comments:$c[0]}' > "$OUT/review-payload.json"
gh api repos/$R/pulls/$N/reviews --input "$OUT/review-payload.json"
```

More than 75 inline comments means multiple submissions of at most 75. The first carries the full body; continuations state separate defect/advisory counts.

## 4. Resolve prior-round comments

For each `resolved` result, verify the fix against the prior cause and the current evidence.
Check for a reworded finding before posting a resolution. Never infer a fix from a title change.
Edit only the reviewer's own comments. Preserve the original body and skip an existing resolution marker.

```bash
gh api repos/$R/pulls/comments/$COMMENT_ID -X PATCH \
  -F body=@<(printf '✅ Addressed in commit %s\n\n%s' "$SHORT_SHA" "$ORIGINAL_BODY")
```

Unresolved prior results are not re-posted inline; they appear once under Duplicates.

## 5. Recover state from the PR

For CI or another machine without local state:

```bash
gh api repos/$R/pulls/$N/comments --paginate --jq '.[].body' | grep -o 'deep-review:fp:[a-f0-9]*'
gh api repos/$R/pulls/$N/reviews --paginate --jq '.[].body' | grep -o 'deep-review:fp:[a-f0-9]*'
```

Recover the latest `Reviewing files that changed between <base> and <head>.` line as the prior head. A fingerprint absent from the current defects/advisories is resolved only when its file was re-reviewed or left the diff.

## Order and idempotency

1. Verify `gh auth status` and access; detect identity.
2. Upsert walkthrough.
3. Anchor-check every defect/advisory and render fingerprints.
4. Post submission batches.
5. Apply resolution edits.
6. Cite walkthrough and review URLs.

Before posting, check reviews for the same base/head scope line. One review series per round and head SHA is allowed; a match means the publish step already ran.

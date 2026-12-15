---
name: tweetsmash-api
description: "Integrate TweetSmash REST bookmark retrieval, filtering, pagination, and label management into scripts or tools. Excludes browser automation, other Twitter/X APIs, and marketing copy."
metadata:
  author: Pedro Nauck
  github: https://github.com/pedronauck
  repository: https://github.com/pedronauck/skills
---
# TweetSmash API

Use the endpoint contract in `references/api-reference.md` when you need it. Reuse evidence from the current task. Verify missing, stale, or conflicting details before relying on them.

## Build the request

Generating code, URLs, or sample payloads works offline. It requires no API key or live request.

| Task | Endpoint | Input |
| --- | --- | --- |
| Fetch bookmarks | `GET /bookmarks` | Use `references/bookmarks-filters.md` for filters, search, and pagination. |
| Identify labels | `GET /labels` | Check names, IDs, or usage counts. |
| Add a label | `POST /labels/add` | Use `assets/add-labels-body.json` with `tweet_ids` and either `label_id` or `label_name`. |
| Remove a label | `POST /labels/remove` | Use `assets/remove-labels-body.json` with `tweet_ids` and `label_name`. |

For encoded bookmark URLs, run `python3 <tweetsmash-api-dir>/scripts/build-bookmarks-url.py` with the relevant flags. Use `--help` to check the flags.
For another page, pass the previous `meta.next_cursor` as `--cursor`.

## Execute and verify

- Make live requests only within the authorized scope. Change labels only when authorization covers the action, target bookmarks, and label.
- Before a live request, check that `TWEETSMASH_API_KEY` is available without displaying its value.
- Use `https://api.tweetsmash.com/v1`, `Authorization: Bearer $TWEETSMASH_API_KEY`, and `Content-Type: application/json` with cURL or the caller's runtime.
- For an ambiguous label name, resolve the target before writing. Use `GET /labels` if necessary.
- Check for `"status": true` before reporting success. For writes, verify that the message matches the requested change. If label existence matters and remains uncertain, check `GET /labels`.
- For reads, check the returned data. For pagination, inspect `meta.next_cursor`, `meta.limit`, and `meta.total_count`.
- Report the method, endpoint, effective filters or payload fields, and requested data or summary. Include `meta.next_cursor` when another page is available.

## Recover from errors

- **401** — Check the key and account without exposing the key.
- **402** — Stop and report the plan restriction.
- **429** — Stop requests and respect `Retry-After` or current rate limits. The reference gives a historical limit.
- **Uncertain write result** — Check the affected bookmarks and their tags before retrying. Label counts alone cannot confirm individual assignments. Retry only confirmed missing changes within scope. If you cannot verify the state, report the uncertainty without repeating the write.

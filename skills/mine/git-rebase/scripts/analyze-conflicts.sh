#!/usr/bin/env bash
# Report the unmerged index entries and preview the first conflict in each file.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"
merge=$(git rev-parse --git-path rebase-merge)
apply=$(git rev-parse --git-path rebase-apply)
if [[ ! -d "$merge" && ! -f "$apply/rebasing" ]]; then
  echo "No active rebase. Check git status and the requested target." >&2
  exit 1
fi

if [[ -f "$merge/msgnum" && -f "$merge/end" ]]; then
  printf 'Rebase step %s of %s\n' "$(<"$merge/msgnum")" "$(<"$merge/end")"
fi

# A path remains unmerged until Git records its resolution, even without markers.
git diff --name-only --diff-filter=U -z | {
  count=0
  while IFS= read -r -d '' file; do
    count=$((count + 1))
    printf 'Unmerged path: %s\n' "$file"
    if [[ ! -f "$file" || -L "$file" ]]; then
      echo "Inspect the index stages for this path."
      continue
    fi

    awk '/^<<<<<<< / { if (!first) first = NR; sections++ }
         END { print sections + 0, first + 0, NR }' < "$file" |
    while read -r sections first lines; do
      printf 'Sections: %s, lines: %s, bytes: %s\n' "$sections" "$lines" "$(wc -c < "$file")"
      if (( first > 0 )); then
        start=$((first > 3 ? first - 3 : 1))
        printf 'First conflict at line %s\n' "$first"
        sed -n "${start},$((first + 10))p" < "$file"
      fi
    done
  done
  printf 'Unmerged paths: %s\n' "$count"
}
echo "Review the index and stage only resolved paths. Check the staged diff before continuing."

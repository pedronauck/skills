#!/usr/bin/env bash
# Check the index and working tree without staging files or starting a rebase.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"
unmerged=$(git diff --name-only --diff-filter=U)
if [[ -n "$unmerged" ]]; then
  printf 'Resolve these unmerged paths before continuing:\n%s\n' "$unmerged" >&2
  exit 1
fi

# Git recognizes the conflict marker size for each path. Leave whitespace to project checks.
check_conflicts() {
  git -c core.whitespace=-blank-at-eol,-blank-at-eof,-space-before-tab \
    diff --no-ext-diff --no-textconv --check "$@"
}

# An unstaged edit can hide a staged marker in the combined diff against HEAD.
if ! check_conflicts --cached || ! check_conflicts; then
  echo "Inspect the reported diff before continuing." >&2
  exit 1
fi

git status --short
git diff --cached --stat
git diff --stat
echo "No unmerged paths or new conflict markers. Verify the behavior with the repository checks."

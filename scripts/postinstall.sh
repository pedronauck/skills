#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
shopt -s nullglob

mode=${1:-}
if [[ $# -gt 1 || ( -n "$mode" && "$mode" != --check ) ]]; then
  echo "Usage: $0 [--check]" >&2
  exit 2
fi

if [[ ! -d skills ]]; then
  echo "The skills directory is missing. Local links remain unchanged." >&2
  exit 1
fi

targets=(.claude/skills .agents/skills)

# Only the exact relative links from this script belong to the catalogue.
catalog_link() {
  local name=${1##*/} bucket destination
  [[ -L "$1" ]] || return 1
  destination=$(readlink "$1") || return 1
  for bucket in mine curated marketing; do
    [[ "$destination" == "../../skills/$bucket/$name" ]] && return 0
  done
  # The old installer also linked the retired community bucket.
  [[ "$destination" == "../../skills/community/$name" && ! -e "$1" ]]
}

# Check both destinations before changing either one.
for target in "${targets[@]}"; do
  for dir in "${target%/*}" "$target"; do
    if [[ -L "$dir" || ( -e "$dir" && ! -d "$dir" ) ]]; then
      echo "Expected a local directory at $dir." >&2
      exit 1
    fi
  done
done

files=(skills/{mine,curated,marketing}/*/SKILL.md)
for file in "${files[@]-}"; do
  [[ -f "$file" ]] || continue
  skill=${file%/*}
  name=${skill##*/}
  if [[ -L skills || -L "${skill%/*}" || -L "$skill" || -L "$file" ]]; then
    echo "A symlink in $file prevents local discovery." >&2
    exit 1
  fi
  for other in skills/{mine,curated,marketing}/"$name"; do
    if [[ "$other" != "$skill" && -f "$other/SKILL.md" ]]; then
      echo "Both $skill and $other use the same directory name." >&2
      exit 1
    fi
  done
  for target in "${targets[@]}"; do
    link=$target/$name
    if [[ -e "$link" || -L "$link" ]] && ! catalog_link "$link"; then
      echo "Cannot replace $link. A local installation owns this path." >&2
      exit 1
    fi
    if [[ "$mode" == --check && $(readlink "$link") != "../../$skill" ]]; then
      echo "Expected $link to point to ../../$skill." >&2
      exit 1
    fi
  done
done

# Check published names in one process before changing either destination.
"${PYTHON:-python3}" -B scripts/upstream-skills.py check-names

stale=()
for target in "${targets[@]}"; do
  for link in "$target"/*; do
    [[ -L "$link" ]] || continue
    if catalog_link "$link"; then
      if [[ ! -f "$link/SKILL.md" ]]; then
        stale+=("$link")
      fi
      continue
    fi
    for file in "${files[@]-}"; do
      [[ -f "$file" ]] || continue
      skill=${file%/*}
      if [[ "$link" -ef "$skill" ]]; then
        echo "Local link $link conflicts with $skill." >&2
        exit 1
      fi
    done
  done
done

if [[ "$mode" == --check ]]; then
  if [[ -n "${stale[0]-}" ]]; then
    echo "Stale catalogue link at ${stale[0]}." >&2
    exit 1
  fi
  echo "Both local directories contain the expected catalogue links."
  exit 0
fi

for link in "${stale[@]-}"; do
  [[ -z "$link" ]] || unlink "$link"
done
for target in "${targets[@]}"; do
  mkdir -p "$target"
  linked=0
  for file in "${files[@]-}"; do
    [[ -f "$file" ]] || continue
    skill=${file%/*}
    link=$target/${skill##*/}
    # Agents can cache descriptions until the link itself changes.
    if [[ -L "$link" ]]; then
      ln -sfn "../../$skill" "$link"
    else
      ln -s "../../$skill" "$link"
    fi
    linked=$((linked + 1))
  done
  echo "Linked $linked skills in $target."
done

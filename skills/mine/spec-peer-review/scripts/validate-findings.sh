#!/usr/bin/env bash
set -euo pipefail

usage() {
  printf 'usage: %s --kind implementation|techspec --round N --path FILE\n' "$0" >&2
}

kind=""
round=""
path=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --kind)
      kind="${2:-}"
      shift 2
      ;;
    --round)
      round="${2:-}"
      shift 2
      ;;
    --path)
      path="${2:-}"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'unknown argument: %s\n' "$1" >&2
      usage
      exit 2
      ;;
  esac
done

if [[ -z "$kind" || -z "$round" || -z "$path" ]]; then
  usage
  exit 2
fi

if [[ "$kind" != "implementation" && "$kind" != "techspec" ]]; then
  printf 'invalid --kind: %s\n' "$kind" >&2
  exit 2
fi

if [[ ! "$round" =~ ^[0-9]+$ ]]; then
  printf 'invalid --round: %s\n' "$round" >&2
  exit 2
fi

if [[ ! -s "$path" ]]; then
  printf 'findings file missing or empty: %s\n' "$path" >&2
  exit 1
fi

require_field() {
  local key="$1" value="$2"
  if [[ $(grep -c "^$key:" <<< "$metadata") != 1 ]] ||
     ! grep -Eq "^$key:[[:space:]]*${value}[[:space:]]*$" <<< "$metadata"; then
    printf 'missing, duplicate or invalid %s in %s\n' "$key" "$path" >&2
    exit 1
  fi
}

require_absent() {
  local pattern="$1"
  local description="$2"
  if grep -Eiq "$pattern" "$path"; then
    printf 'forbidden placeholder detected (%s) in %s\n' "$description" "$path" >&2
    exit 1
  fi
}

first_line="$(sed -n '1p' "$path")"
if [[ "$first_line" != "---" ]]; then
  printf 'findings file must start with YAML frontmatter: %s\n' "$path" >&2
  exit 1
fi

frontmatter_delimiter_count="$(grep -c '^---$' "$path")"
if [[ "$frontmatter_delimiter_count" -lt 2 ]]; then
  printf 'findings file must close YAML frontmatter: %s\n' "$path" >&2
  exit 1
fi

metadata=$(sed -n '1d; /^---$/q; p' "$path")

section_body() {
  local heading="$1"
  awk -v heading="$heading" '
    NR == 1 {next}
    !body {if ($0 == "---") body = 1; next}
    /^# / {
      sub(/[[:space:]]+$/, "")
      in_section = ($0 == heading)
      if (in_section) count++
      next
    }
    in_section && /[^[:space:]]/ {found = 1; print}
    END {if (count != 1 || !found) exit 1}
  ' "$path"
}

require_section() {
  if ! section_body "$1" >/dev/null; then
    printf 'missing, empty or duplicate section %s in %s\n' "$1" "$path" >&2
    exit 1
  fi
}

require_section_item_or_none() {
  local heading="$1"
  local prefix="$2"
  local body
  body="$(section_body "$heading")"
  if [[ "$body" =~ ^[[:space:]]*None\.[[:space:]]*$ ]]; then
    return
  fi
  if ! printf '%s\n' "$body" | grep -Eq "^## ${prefix}-[0-9][0-9][0-9][[:space:]]"; then
    printf 'section %s must contain None. or at least one %s-NNN item in %s\n' "$heading" "$prefix" "$path" >&2
    exit 1
  fi
}

require_field schema_version 1
require_field review_kind "$kind"
require_field round "$round"
require_field reviewer_runtime '[^[:space:]].*'
require_field reviewer_model '[^[:space:]].*'
require_field generated_at '[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}(Z|[+-][0-9]{2}:?[0-9]{2})'
require_section '# Summary'
require_section '# Blockers'
require_section '# Nits'
require_section '# Evidence'
require_section '# Deferred Or Follow-Up'

if [[ "$kind" == "implementation" ]]; then
  require_field verdict '(SHIP|FIX_BEFORE_SHIP|REWORK)'
  require_section '# Risks'
  require_section_item_or_none '# Risks' 'R'
else
  require_field readiness '(READY|BLOCKED|NEEDS_REWORK)'
fi

require_section_item_or_none '# Blockers' 'B'
require_section_item_or_none '# Nits' 'N'
blockers=$(section_body '# Blockers')
if [[ "$kind" == techspec ]]; then
  decision=$(sed -n 's/^readiness:[[:space:]]*//p' <<< "$metadata")
else
  decision=$(sed -n 's/^verdict:[[:space:]]*//p' <<< "$metadata")
fi
if [[ "$decision" =~ ^(READY|SHIP)[[:space:]]*$ && ! "$blockers" =~ ^[[:space:]]*None\.[[:space:]]*$ ]]; then
  printf 'a positive verdict requires an empty blocker list in %s\n' "$path" >&2
  exit 1
fi
if [[ "$decision" =~ ^BLOCKED[[:space:]]*$ ]] && ! grep -Eq '^## B-[0-9]{3}[[:space:]]' <<< "$blockers"; then
  printf 'BLOCKED requires a blocker in %s\n' "$path" >&2
  exit 1
fi
require_absent '(^|:[[:space:]]*|^## [BNR]-[0-9]{3} .* )[[:space:]]*(TBD|TODO|PLACEHOLDER)[.!]?[[:space:]]*$' 'empty field'
require_absent '<(short title|one paragraph|one line|concrete change|spec section anchor or file path|why this blocks approval[^>]*)>|\{(round|reviewer_model|reviewer_runtime|findings_path)\}' 'template field'
printf 'findings validation passed: %s\n' "$path"

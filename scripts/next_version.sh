#!/usr/bin/env bash
set -euo pipefail

prefix="${1-v}"
type_scope='(\([^)]*\))?'

last_tag="$(git describe --tags --abbrev=0 --match "${prefix}[0-9]*" 2>/dev/null || true)"
if [ -z "$last_tag" ]; then
  echo "No tag like ${prefix}X.Y.Z is reachable; create the first release by hand." >&2
  exit 1
fi

subjects="$(git log --no-merges --format='%s' "$last_tag..HEAD")"
bodies="$(git log --no-merges --format='%b' "$last_tag..HEAD")"

has() {
  grep -Eq "$2" <<<"$1"
}

IFS=. read -r major minor patch <<<"${last_tag#"$prefix"}"

if has "$subjects" "^[a-z]+${type_scope}!: " || has "$bodies" '^BREAKING[ -]CHANGE: '; then
  echo "$((major + 1)).0.0"
elif has "$subjects" "^feat${type_scope}: "; then
  echo "$major.$((minor + 1)).0"
elif has "$subjects" "^(fix|perf)${type_scope}: "; then
  echo "$major.$minor.$((patch + 1))"
fi

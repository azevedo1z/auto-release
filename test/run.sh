#!/usr/bin/env bash
set -uo pipefail

status=0
for file in "$(dirname "${BASH_SOURCE[0]}")"/*_test.sh; do
  printf '%s\n' "$(basename "$file")"
  bash "$file" || status=1
done
exit "$status"

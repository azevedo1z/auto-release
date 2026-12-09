#!/usr/bin/env bash

scripts_directory="$(cd "$(dirname "${BASH_SOURCE[0]}")/../scripts" && pwd)"
failures=0

new_repository() {
  repository="$(mktemp -d)"
  cd "$repository" || exit
  git init --quiet
  git config user.name Test
  git config user.email test@example.com
}

commit() {
  git commit --quiet --allow-empty --message "$1" ${2:+--message "$2"}
}

expect() {
  local description="$1" expected="$2" actual="$3"
  if [ "$expected" = "$actual" ]; then
    printf 'ok   %s\n' "$description"
  else
    printf 'FAIL %s\n     expected: %q\n     actual:   %q\n' "$description" "$expected" "$actual"
    failures=$((failures + 1))
  fi
}

finish() {
  exit "$((failures > 0))"
}

run_script() {
  bash "$scripts_directory/$1.sh" "${@:2}"
}

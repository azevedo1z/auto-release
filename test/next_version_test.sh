#!/usr/bin/env bash
set -uo pipefail
# shellcheck source=test/support.sh
source "$(dirname "${BASH_SOURCE[0]}")/support.sh"

next_version_after() {
  local tag="$1" prefix="$2"
  shift 2
  new_repository
  commit 'chore: start'
  git tag "$tag"
  while [ "$#" -gt 0 ]; do
    commit "$1"
    shift
  done
  run_script next_version "$prefix"
}

expect 'a fix bumps the patch' '0.13.2' \
  "$(next_version_after v0.13.1 v 'fix: wait longer before rolling the balance')"

expect 'a perf bumps the patch' '0.13.2' \
  "$(next_version_after v0.13.1 v 'perf(db): read the month once')"

expect 'a feat bumps the minor and resets the patch' '0.14.0' \
  "$(next_version_after v0.13.1 v 'fix: one' 'feat(ui): two')"

expect 'a "!" before the colon bumps the major' '1.0.0' \
  "$(next_version_after v0.13.1 v 'feat: one' 'fix(backup)!: reject unknown fields')"

expect 'a "!" after the colon is part of the description' '0.13.2' \
  "$(next_version_after v0.13.1 v 'fix: !important flag ignored')"

expect 'commits of other types release nothing' '' \
  "$(next_version_after v0.13.1 v 'docs: explain the backup' 'chore: upgrade Flutter' 'ci: pin the actions')"

expect 'no commit since the tag releases nothing' '' \
  "$(next_version_after v0.13.1 v)"

expect 'a tag without a prefix is read with an empty prefix' '1.7.0' \
  "$(next_version_after 1.6.0 '' 'feat: add the swipe up detector')"

new_repository
commit 'chore: start'
git tag v2.4.6
commit 'refactor: drop the old backup reader' 'BREAKING CHANGE: version 1 backups are no longer read'
expect 'a BREAKING CHANGE footer bumps the major' '3.0.0' "$(run_script next_version v)"

new_repository
commit 'chore: start'
git tag v0.2.0
git checkout --quiet -b feature
commit 'feat: add the savings box'
git checkout --quiet -
git merge --quiet --no-ff --message 'Merge pull request #1 from owner/feature' feature
expect 'commits merged through a pull request count' '0.3.0' "$(run_script next_version v)"

new_repository
commit 'feat: start'
run_script next_version v >/dev/null 2>&1
expect 'a repository without a tag is rejected' '1' "$?"

finish

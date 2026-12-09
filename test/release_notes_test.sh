#!/usr/bin/env bash
set -uo pipefail
# shellcheck source=test/support.sh
source "$(dirname "${BASH_SOURCE[0]}")/support.sh"
export GITHUB_REPOSITORY=owner/app

first_release_notes() {
  new_repository
  for subject in "$@"; do
    commit "$subject"
  done
  git tag v0.1.0
  run_script release_notes v0.1.0
}

expect 'a "!" before the colon marks a breaking change' \
  "$(printf '## Features\n\n- **Breaking:** drop the version 1 backup\n\n## Fixes\n\n- **Breaking:** reject unknown fields')" \
  "$(first_release_notes 'feat!: drop the version 1 backup' 'fix(backup)!: reject unknown fields')"

expect 'a "!" after the colon is part of the description' \
  "$(printf '## Fixes\n\n- !important flag ignored')" \
  "$(first_release_notes 'fix: !important flag ignored')"

expect 'reverts are listed under other changes' \
  "$(printf '## Other changes\n\n- feat: add the savings box')" \
  "$(first_release_notes 'revert: feat: add the savings box')"

expect 'a first release without notes says so' 'First release.' \
  "$(first_release_notes 'start')"

new_repository
commit 'feat: start'
git tag v0.1.0
commit 'fix: keep the navigation bar visible'
commit 'chore(release): v0.1.1'
git tag v0.1.1

expect 'a later release lists its commits, without the release commit, and links the diff' \
  "$(printf '## Fixes\n\n- keep the navigation bar visible\n\n**Full diff:** https://github.com/owner/app/compare/v0.1.0...v0.1.1')" \
  "$(run_script release_notes v0.1.1)"

expect 'the footer closes the notes' \
  "$(printf '## Fixes\n\n- keep the navigation bar visible\n\n**Full diff:** https://github.com/owner/app/compare/v0.1.0...v0.1.1\n\nInstall: download the APK below.')" \
  "$(run_script release_notes v0.1.1 'Install: download the APK below.')"

finish

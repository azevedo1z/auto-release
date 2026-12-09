#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/support.sh"

workspace="$(mktemp -d)"
cd "$workspace"
mkdir app

printf 'name: app\nversion: 0.13.1+22\n\nenvironment:\n  sdk: ^3.14.0\n' > pubspec.yaml
bash "$scripts/write_version.sh" pubspec 0.14.0
expect 'pubspec gets the version and the next build number' \
  "$(printf 'name: app\nversion: 0.14.0+23\n\nenvironment:\n  sdk: ^3.14.0\n')" "$(cat pubspec.yaml)"

printf 'name: app\nversion: 1.6.0\n' > pubspec.yaml
bash "$scripts/write_version.sh" pubspec 1.7.0
expect 'pubspec without a build number stays without one' \
  "$(printf 'name: app\nversion: 1.7.0\n')" "$(cat pubspec.yaml)"

printf '    defaultConfig {\n        targetSdk = 36\n        versionCode = 3\n        versionName = "0.1.2"\n    }\n' > app/build.gradle.kts
bash "$scripts/write_version.sh" gradle 0.2.0
expect 'gradle gets the versionName and the next versionCode' \
  "$(printf '    defaultConfig {\n        targetSdk = 36\n        versionCode = 4\n        versionName = "0.2.0"\n    }\n')" "$(cat app/build.gradle.kts)"

bash "$scripts/write_version.sh" npm 1.0.0 >/dev/null 2>&1
expect 'an unknown kind is rejected' '1' "$?"

finish

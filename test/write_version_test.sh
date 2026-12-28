#!/usr/bin/env bash
set -uo pipefail
# shellcheck source=test/support.sh
source "$(dirname "${BASH_SOURCE[0]}")/support.sh"

workspace="$(mktemp -d)"
cd "$workspace" || exit
mkdir app

printf 'name: app\nversion: 0.13.1+22\n\nenvironment:\n  sdk: ^3.14.0\n' > pubspec.yaml
run_script write_version pubspec 0.14.0
expect 'pubspec gets the version and the next build number' \
  "$(printf 'name: app\nversion: 0.14.0+23\n\nenvironment:\n  sdk: ^3.14.0\n')" "$(cat pubspec.yaml)"

printf 'name: app\nversion: 1.6.0\n' > pubspec.yaml
run_script write_version pubspec 1.7.0
expect 'pubspec without a build number stays without one' \
  "$(printf 'name: app\nversion: 1.7.0\n')" "$(cat pubspec.yaml)"

printf '    defaultConfig {\n        targetSdk = 36\n        versionCode = 3\n        versionName = "0.1.2"\n    }\n' > app/build.gradle.kts
run_script write_version gradle 0.2.0
expect 'gradle gets the versionName and the next versionCode' \
  "$(printf '    defaultConfig {\n        targetSdk = 36\n        versionCode = 4\n        versionName = "0.2.0"\n    }\n')" "$(cat app/build.gradle.kts)"

printf '<Project>\n  <PropertyGroup>\n    <Version>1.0.0</Version>\n    <LangVersion>latest</LangVersion>\n  </PropertyGroup>\n</Project>\n' > Directory.Build.props
run_script write_version msbuild 1.1.0
expect 'msbuild gets the Version and keeps the other properties' \
  "$(printf '<Project>\n  <PropertyGroup>\n    <Version>1.1.0</Version>\n    <LangVersion>latest</LangVersion>\n  </PropertyGroup>\n</Project>\n')" "$(cat Directory.Build.props)"

run_script write_version npm 1.0.0 >/dev/null 2>&1
expect 'an unknown kind is rejected' '1' "$?"

finish

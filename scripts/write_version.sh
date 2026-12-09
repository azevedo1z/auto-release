#!/usr/bin/env bash
set -euo pipefail

kind="$1"
version="$2"

write_pubspec() {
  local file=pubspec.yaml build
  build="$(sed -nE 's/^version: [^+]+\+([0-9]+)$/\1/p' "$file")"
  if [ -n "$build" ]; then
    version="$version+$((build + 1))"
  fi
  sed -E -i "s/^version: .*/version: $version/" "$file"
}

write_gradle() {
  local file=app/build.gradle.kts code
  code="$(sed -nE 's/^ *versionCode = ([0-9]+).*/\1/p' "$file")"
  sed -E -i \
    -e "s/^( *versionCode = )[0-9]+/\1$((code + 1))/" \
    -e "s/^( *versionName = )\"[^\"]+\"/\1\"$version\"/" \
    "$file"
}

case "$kind" in
  pubspec) write_pubspec ;;
  gradle) write_gradle ;;
  *)
    echo "Unknown version file kind: $kind (expected pubspec or gradle)." >&2
    exit 1
    ;;
esac

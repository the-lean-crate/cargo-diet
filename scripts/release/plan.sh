#!/usr/bin/env bash
# Write the release plan to $GITHUB_OUTPUT: the build matrix, the version, its tag, and
# whether that tag points at this commit and still lacks a published GitHub release.
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname "$0")/lib.sh"

version=$(version)
tag="cargo-diet-v$version"

release=false
if [ "$(tag_commit "$tag")" = "$GITHUB_SHA" ] && [ "$(release_state "$tag")" != published ]; then
  release=true
fi

{
  echo "matrix=$(jq -c '{include: .}' .github/release-targets.json)"
  echo "version=$version"
  echo "tag=$tag"
  echo "release=$release"
} >>"$GITHUB_OUTPUT"

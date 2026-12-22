#!/usr/bin/env bash
# Create the GitHub release for tag $1, attaching every archive in $2.
# Every archive is checked before the release is created, since a release takes its assets once.
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname "$0")/lib.sh"

tag=$1
assets=$2
version=${tag#cargo-diet-v}

failed=false
while read -r target; do
  archive=$(archive_name "$target" "$version")
  for file in "$archive" "$archive.sha256"; do
    [ -e "$assets/$file" ] || { echo "$tag is missing $file" >&2; failed=true; }
  done
done < <(jq -r '.[].target' .github/release-targets.json)
[ "$failed" = false ] || exit 1

notes "$version" >notes.md
[ -s notes.md ] || { echo "CHANGELOG.md has no section for $version" >&2; exit 1; }
(cd "$assets" && cat ./*.sha256 >sha256.sum)

prerelease=()
[[ "$version" == *-* ]] && prerelease=(--prerelease)

state=$(release_state "$tag")
if [ "$state" = draft ]; then gh release delete "$tag" --yes; fi
gh release create "$tag" --verify-tag --title "cargo-diet $version" --notes-file notes.md \
  --latest "${prerelease[@]}" "$assets"/*
echo "released $tag"

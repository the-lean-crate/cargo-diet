# shellcheck shell=bash
# Helpers shared by the release scripts. Source it, do not run it.

version() {
  cargo metadata --no-deps --format-version 1 | jq -r '.packages[] | select(.name == "cargo-diet") | .version'
}

# The archive for target $1 and version $2, named as ci/install.sh expects
archive_name() {
  case $1 in
    *windows*) echo "cargo-diet-v$2-$1.zip" ;;
    *) echo "cargo-diet-v$2-$1.tar.gz" ;;
  esac
}

release_state() {
  case $(gh release view "$1" --json isDraft -q .isDraft 2>/dev/null) in
    false) echo published ;;
    true) echo draft ;;
    *) echo missing ;;
  esac
}

tag_commit() {
  git ls-remote --tags origin "refs/tags/$1" "refs/tags/$1^{}" | awk 'END { print $1 }'
}

# The changelog section for version $1
notes() {
  heading="^## \\[?${1//./\\.}([] ]|$)" awk '
    /^## / { if (found) exit; found = $0 ~ ENVIRON["heading"]; next }
    found
  ' CHANGELOG.md
}

#!/usr/bin/env bash
# Archive the cargo-diet binary built for target $1 into ./out with a .sha256 beside it.
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname "$0")/lib.sh"

target=$1
archive=$(archive_name "$target" "$(version)")
bin=cargo-diet
[[ "$archive" == *.zip ]] && bin=cargo-diet.exe

"$(dirname "$0")/archive.sh" "$archive" LICENSE.md README.md CHANGELOG.md "target/$target/release/$bin"

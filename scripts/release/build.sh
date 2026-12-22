#!/usr/bin/env bash
# Build the cargo-diet release binary for $TARGET, with zigbuild when $ZIG is set,
# against glibc $GLIBC when that is set too.
set -euo pipefail

if [ -n "${ZIG:-}" ]; then
  mise run zigbuild
else
  cargo build --locked --release --target "$TARGET"
fi

#!/usr/bin/env bash
# Build bookokrat with light-themes.patch into ~/.local/bin, which comes before the version of Homebrew in PATH.
# To go back to that version, delete ~/.local/bin/bookokrat.
set -euo pipefail
VERSION=v0.3.14 # the version for which the patch was made
PATCH="$(cd "$(dirname "$0")" && pwd)/light-themes.patch"
SOURCE="$(mktemp -d)"
trap 'rm -rf "$SOURCE"' EXIT
git -c advice.detachedHead=false clone --quiet --depth 1 --branch "$VERSION" https://github.com/bugzmanov/bookokrat "$SOURCE"
git -C "$SOURCE" apply "$PATCH"
cargo install --locked --path "$SOURCE" --bin bookokrat --root "$HOME/.local"

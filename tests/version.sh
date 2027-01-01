#!/usr/bin/env bash
# The version stands in several files. Prints it, or fails when they differ.
set -eu
cd "$(dirname "$0")/.."
version=$(sed -n 's/^    version: "\(.*\)"$/\1/p' package.blood)
check() { if ! grep -qF -- "$2" "$1"; then echo "$1 does not say $2" >&2; exit 1; fi; }
check gui/package.blood "version: \"$version\""
check src/main.blood "VERSION: str = \"$version\""
check src/main.blood "version: \"$version\""
check gui/src/main.blood "version: \"$version\""
check action.yml "default: '$version'"
check CHANGELOG.md "## [$version]"
echo "$version"

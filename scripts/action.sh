#!/usr/bin/env bash
# Gets redtape, checks a README and marks every difference in the pull request.
# Reads README, DIRS, VERSION and PROGRAM, see action.yml.
set -euo pipefail

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

if [ -z "$PROGRAM" ]; then
  case "$RUNNER_OS-$RUNNER_ARCH" in
    Linux-X64) target=linux-x86_64 end=tar.gz ;;
    Linux-ARM64) target=linux-arm64 end=tar.gz ;;
    macOS-ARM64) target=macos-arm64 end=tar.gz ;;
    Windows-X64) target=windows-x86_64 end=zip ;;
    *) echo "::error::redtape has no release for $RUNNER_OS $RUNNER_ARCH"; exit 2 ;;
  esac
  name="redtape-$VERSION-$target"
  from="https://github.com/Joko686/redtape/releases/download/v$VERSION"
  (
    cd "$work"
    curl -fsSL --retry 3 -O "$from/$name.$end" -O "$from/SHA256SUMS"
    want=$(awk -v f="$name.$end" '$2 == f { print $1 }' SHA256SUMS)
    if command -v sha256sum > /dev/null; then got=$(sha256sum "$name.$end"); else got=$(shasum -a 256 "$name.$end"); fi
    if [ -z "$want" ] || [ "${got%% *}" != "$want" ]; then echo "::error::$name.$end does not have the published checksum"; exit 2; fi
    # Git Bash has no unzip on a runner, but the tar of Windows reads zip files.
    if [ $end = zip ]; then "$(cygpath "$SYSTEMROOT")/System32/tar.exe" -xf "$name.$end"; else tar -xzf "$name.$end"; fi
  )
  PROGRAM="$work/$name/redtape"
fi

args=()
while IFS= read -r dir; do
  dir=${dir%$'\r'}
  if [ -n "$dir" ]; then args+=(--path "$dir"); fi
done <<< "$DIRS"

# What a command prints must not be taken for an instruction to the runner.
token=$(od -An -N16 -tx1 /dev/urandom | tr -d ' \n')
echo "::stop-commands::$token"
code=0
"$PROGRAM" check "$README" ${args[@]+"${args[@]}"} --report "$work/report.json" || code=$?
echo "::$token::"

if [ -s "$work/report.json" ] && command -v jq > /dev/null; then
  jq -rf "$(dirname "$0")/notes.jq" "$work/report.json" | tr -d '\r'
fi
# A check without commands passes, which looks the same as a README that is right. Needs no jq.
if [ "$code" = 0 ] && grep -qE '^ *"total": 0,' "$work/report.json"; then
  name=${README//'%'/%25} name=${name//$'\r'/%0D} name=${name//$'\n'/%0A}
  echo "::warning title=redtape::No command in $name is marked, so nothing was checked. Put <!-- redtape --> above a code block."
fi
if [ "$code" = 1 ]; then echo "Run 'redtape update $README' to write the new output."; fi
exit "$code"

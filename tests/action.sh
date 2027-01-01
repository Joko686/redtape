#!/usr/bin/env bash
# Runs the action's script with a built redtape. Usage: tests/action.sh [BUILD_DIR]
set -u
cd "$(dirname "$0")/.."
build=${1:-build}
failed=0
run() { README=$1 DIRS=$build VERSION=none PROGRAM=$build/redtape bash scripts/action.sh > "$build/action.txt" 2>&1; }
run tests/current.md
if [ $? = 0 ] && ! grep -q '^::error' "$build/action.txt"; then echo "ok   a README that matches"; else echo "FAIL a README that matches"; cat "$build/action.txt"; failed=1; fi
run tests/outdated.md
if [ $? = 1 ] && diff <(grep '^::error' "$build/action.txt") tests/outdated.notes; then echo "ok   every difference is marked"; else echo "FAIL the notes changed"; cat "$build/action.txt"; failed=1; fi
run tests/missing.md
if [ $? = 2 ]; then echo "ok   a missing README"; else echo "FAIL a missing README"; cat "$build/action.txt"; failed=1; fi
exit $failed

#!/bin/sh
# Tests the build parts build-repeats left (the change compile-root-cause):
# each of the four parts, make build, the tdd proof, make diagnose, and the
# subsets of tools/workflow_test.sh that make tools-test runs twice, is
# measured as main leaves it, in seconds, and the design says whether main
# gives it already or leaves it; each part left is then changed, and a row
# fails before its change.
# Usage: sh tools/build_wiring_test.sh [GROUP...]   with no group, every group runs;
# groups: measured
# Run from the repository root or anywhere: it finds the repository from its own path.
set -u
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-build-wiring-test.XXXXXX")
trap 'rm -rf "$work"' EXIT

# same NAME WANT GOT: report a difference between two texts.
same() {
  if [ "$2" != "$3" ]; then
    echo "fail: $1"
    printf 'wanted: %s\n' "$2"
    printf 'got:    %s\n' "$3"
    fail=1
  fi
}

# section FILE HEADING: the lines of the section of FILE that HEADING opens,
# its heading line first.
section() {
  awk -v h="## $2" '$0 == h { on = 1; print; next } /^## / { on = 0 } on { print }' "$1"
}

# count TEXT PATTERN: the lines of the text the extended pattern matches.
count() {
  printf '%s\n' "$1" | grep -c -E -e "$2"
}

# design_file: the design of the change compile-root-cause, open or archived.
design_file() {
  d="$repo/openspec/changes/compile-root-cause/design.md"
  [ -f "$d" ] || d=$(ls "$repo"/openspec/changes/archive/*-compile-root-cause/design.md 2> /dev/null | head -1)
  echo "$d"
}

# group_measured: the design holds each of the four parts as main leaves it,
# in seconds of a verify run at the pin, and says for each whether main gives
# it (the tdd proof, memoized by build-repeats) or leaves it (the others); a
# part main gives is recorded and not changed, so the row reads the memo in
# tools/workflow.sh.
group_measured() {
  sec=$(section "$(design_file)" "The build parts as main leaves them")
  same "the design has the section" 1 "$(count "$sec" '^## The build parts as main leaves them$')"
  same "the section names the pin" 1 "$(count "$sec" '^- Pin and load: .*d6d4a5f0')"
  for part in 'make build' 'The tdd proof' 'make diagnose' 'tools-test'; do
    same "the section has the bullet $part" 1 "$(count "$sec" "^- $part [(](given|left)[)]: .{60,}")"
    same "the bullet $part gives its seconds" 1 "$(printf '%s\n' "$sec" | grep -E "^- $part " | head -1 | grep -c -E '[0-9]+(\.[0-9]+)? s')"
  done
  for part in 'make build' 'make diagnose' 'tools-test'; do
    same "main leaves $part" 1 "$(count "$sec" "^- $part [(]left[)]: ")"
  done
  same "main gives the tdd proof" 1 "$(count "$sec" '^- The tdd proof [(]given[)]: ')"
  same "tools/workflow.sh memoizes the tdd verdicts under build/workflow/memo" 1 "$(grep -c -F 'build/workflow/memo/' "$repo/tools/workflow.sh" | awk '{ print ($1 > 0) ? 1 : 0 }')"
}

groups=${*:-measured}
for g in $groups; do
  case $g in
    measured) group_measured ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   build wiring: $g"
done

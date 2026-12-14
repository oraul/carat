#!/bin/sh
# Tests the constructs that balloon the analysis (the change
# compile-root-cause): what the root-cause note names as a cause in carat's
# code is removed or guarded by a row that fails while it stands, and the
# budgets of the analysis are tightened to the figures the pin allows.
# Usage: sh tools/balloon_fixes_test.sh [GROUP...]   with no group, every group runs;
# groups: constructs
# The groups that compile use the toolchain of PATH, as the Makefile does
# (tmp/.toolchain/bin).
# Run from the repository root or anywhere: it finds the repository from its own path.
set -u
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-balloon-fixes-test.XXXXXX")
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

# analysis_ms NAME: the analysis milliseconds of the report $work/NAME.timing.
analysis_ms() {
  sh "$here/analysis_budget.sh" --fields "$work/$1.timing" | awk '{ print $1 }'
}

# group_constructs: the root-cause note says which constructs of carat's code
# balloon the analysis, and a row fails while one stands. After the narrower
# loads and the answered seeds none is left, so the note names what removed
# each cause and the row that keeps it removed: the load budget, the settle
# guard of the analysis budget, and the one construct of the sprint's list that
# was a single method, the use case ShowKeyHints, whose analysis is read against
# the editor test it resembles most: a test that names the editor harness and
# drives a key through it analyzes in about the same time whether it shows the
# hints or moves the cursor, and a method that balloons the analysis (the
# four-line one that ran it past 280 seconds at d6d4a5f0) makes the first take
# several times as long as the second.
group_constructs() {
  notes="$repo/docs/spinel-notes.md"
  sec=$(section "$notes" "The compile root cause")
  same "the note has the section" 1 "$(count "$sec" '^## The compile root cause$')"
  same "the note has the bullet Constructs left" 1 "$(count "$sec" '^- Constructs left: .{80,}')"
  bullet=$(printf '%s\n' "$sec" | grep -E '^- Constructs left: ' | head -1)
  for word in 'tools/load_budget.sh check' 'an_settle_seed_boxes' 'test/editor_key_hints.rb' 'ShowKeyHints'; do
    same "the bullet names $word" 1 "$(printf '%s\n' "$bullet" | grep -c -F -e "$word")"
  done
  # the rows the bullet names exist and hold
  same "tools/load_budget.sh has the check command" 1 "$(grep -c '^        sh tools/load_budget.sh check\|^#        sh tools/load_budget.sh check' "$here/load_budget.sh")"
  same "tools/analysis_budget.sh fails a settled slot" 1 "$(grep -c 'an_settle_seed_boxes changed' "$here/analysis_budget.sh" | awk '{ print ($1 > 0) ? 1 : 0 }')"
  same "the load budget holds" 0 "$(sh "$here/load_budget.sh" check > /dev/null 2>&1; echo $?)"
  if ! command -v spinel > /dev/null 2>&1 || ! command -v spin > /dev/null 2>&1; then
    echo "fail: spinel and spin are not on the PATH"
    fail=1
    return
  fi
  for name in editor_key_hints editor_motions; do
    (
      cd "$repo" || exit 2
      SP_TIMING=1 spinel $(spin flags) --warn-widen --strict-rbs "test/$name.rb" -c -o "$work/$name.c" > "$work/$name.out" 2> "$work/$name.timing"
      echo $? > "$work/$name.status"
    ) &
  done
  wait
  for name in editor_key_hints editor_motions; do
    same "test/$name.rb compiled" 0 "$(cat "$work/$name.status" 2> /dev/null)"
  done
  hints=$(analysis_ms editor_key_hints)
  motions=$(analysis_ms editor_motions)
  case "$hints$motions" in
    *'?'* | '') echo "fail: a report has no analysis figure (hints $hints, motions $motions ms)"; fail=1; return ;;
  esac
  over=$(awk -v h="$hints" -v m="$motions" 'BEGIN { print (h > 1.5 * m) ? 1 : 0 }')
  same "the analysis of test/editor_key_hints.rb ($hints ms) is within 1.5 times test/editor_motions.rb's ($motions ms)" 0 "$over"
}

groups=${*:-constructs}
for g in $groups; do
  case $g in
    constructs) group_constructs ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   balloon fixes: $g"
done

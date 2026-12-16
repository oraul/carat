#!/bin/sh
# Tests the constructs that balloon the analysis (the change
# compile-root-cause): what the root-cause note names as a cause in carat's
# code is removed or guarded by a row that fails while it stands, and the
# budgets of the analysis are tightened to the figures the pin allows.
# Usage: sh tools/balloon_fixes_test.sh [GROUP...]   with no group, every group runs;
# groups: constructs tighten figures
# The groups that compile use the toolchain of PREFIX (tmp/.toolchain when it
# is not set), which this script puts on its own PATH, so it passes run alone
# as well as under make.
# Run from the repository root or anywhere: it finds the repository from its own path.
set -u
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
PATH="${PREFIX:-$repo/tmp/.toolchain}/bin:$PATH"
export PATH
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

# make_var NAME: the default value of the Makefile variable NAME.
make_var() {
  awk -v n="$1" '$1 == n && ($2 == "?=" || $2 == "=") { print $3; exit }' "$repo/Makefile"
}

# group_tighten: the budgets of the analysis are tightened to the figures the
# pin allows and never raised, each by a row that fails at the old value. The
# time that warns was 45000 ms and is 30000: bin/carat.rb analyzes in 22.7 to
# 24.5 s at d6d4a5f0 and the editor tests in 24.0 to 25.7 s, so 30 s leaves a
# fifth over the slowest. The rounds (1) are the least a report can show, and
# the ratio bounds (4.4, the runner 6.2) sit within a fifth of the measured
# 3.5 to 4.1 and 4.5 to 4.8, so they stay; the design says why for each.
group_tighten() {
  ms=$(make_var ANALYSIS_MS)
  same "ANALYSIS_MS is at most 30000" 1 "$(awk -v v="$ms" 'BEGIN { print (v + 0 > 0 && v + 0 <= 30000) ? 1 : 0 }')"
  same "ANALYSIS_ROUNDS stays at 1" 1 "$(make_var ANALYSIS_ROUNDS)"
  same "ANALYSIS_RATIO is not raised above 4.4" 1 "$(awk -v v="$(make_var ANALYSIS_RATIO)" 'BEGIN { print (v + 0 > 0 && v + 0 <= 4.4) ? 1 : 0 }')"
  same "ANALYSIS_RATIO_RUNNER is not raised above 6.2" 1 "$(awk -v v="$(make_var ANALYSIS_RATIO_RUNNER)" 'BEGIN { print (v + 0 > 0 && v + 0 <= 6.2) ? 1 : 0 }')"
  # the figure the Makefile holds warns for a root of 35 s of analysis, and
  # does not warn for one of 25 s: a report of the phases the check reads
  for sec in 25 35; do
    {
      printf 'spinel-timing: phase=an_cls_facts ms=8000.0\n'
      printf 'spinel-timing: phase=analysis_fixpoint ms=9000.0 rounds=7\n'
      printf 'spinel-timing: phase=analysis_renarrow ms=100.0 rounds=1\n'
      printf 'spinel-timing: phase=analysis ms=%s000.0\n' "$sec"
    } > "$work/$sec.timing"
  done
  out=$(sh "$here/analysis_budget.sh" --check 1 "$ms" root "$work/35.timing" 2>&1)
  same "a root of 35 s of analysis warns at the Makefile's figure" 1 "$(count "$out" 'warning: root took 35000.0 ms of analysis, more than ')"
  out=$(sh "$here/analysis_budget.sh" --check 1 "$ms" root "$work/25.timing" 2>&1)
  same "a root of 25 s of analysis does not warn" 0 "$(count "$out" 'warning:')"
  # the figure is the one the docs and the target's help say
  same "docs/conventions.md says the figure in seconds" 1 "$(grep -c "only warns above $((ms / 1000)) seconds" "$repo/docs/conventions.md")"
  same "the target's help says the figure" 1 "$(grep -c "milliseconds (default $ms)" "$repo/Makefile")"
  design="$repo/openspec/changes/compile-root-cause/design.md"
  [ -f "$design" ] || design=$(ls "$repo"/openspec/changes/archive/*-compile-root-cause/design.md 2> /dev/null | head -1)
  sec=$(section "$design" "The budgets, tightened")
  same "the design has the section" 1 "$(count "$sec" '^## The budgets, tightened$')"
  for label in ANALYSIS_MS ANALYSIS_ROUNDS ANALYSIS_RATIO ANALYSIS_RATIO_RUNNER; do
    same "the section has the bullet $label" 1 "$(count "$sec" "^- $label: .{30,}")"
  done
}

# group_figures: the design holds the rows of the roots before and after each
# fix (no fix was left to make, so the rows are one set, taken after tasks 2
# and 3 and read as both), and the note the totals.
group_figures() {
  design="$repo/openspec/changes/compile-root-cause/design.md"
  [ -f "$design" ] || design=$(ls "$repo"/openspec/changes/archive/*-compile-root-cause/design.md 2> /dev/null | head -1)
  sec=$(section "$design" "The constructs left, before and after")
  same "the design has the section" 1 "$(count "$sec" '^## The constructs left, before and after$')"
  same "the table's head" 1 "$(count "$sec" '^[|] root [|] repeat [|] analysis s [|] an_cls_facts s [|] fixpoint s [|] sweeps [|] ratio [|]$')"
  num='[0-9]+[.][0-9]+'
  for root in bin/carat.rb test/editor_key_hints.rb test/editor_hint_columns.rb test/editor_motions.rb test/runner/run_all.rb; do
    for rep in 1 2; do
      same "the row of $root, repeat $rep" 1 "$(count "$sec" "^[|] $(printf '%s' "$root" | sed 's/[.]/[.]/g') [|] $rep [|] $num [|] $num [|] $num [|] [0-9]+ [|] $num [|]\$")"
    done
  done
  for label in Premise Reading Totals; do
    same "the section has the bullet $label" 1 "$(count "$sec" "^- $label: .{40,}")"
  done
  notes="$repo/docs/spinel-notes.md"
  nsec=$(section "$notes" "The compile root cause")
  same "the note has the bullet Balloon fixes" 1 "$(count "$nsec" '^- Balloon fixes: .{80,}')"
  line=$(printf '%s\n' "$nsec" | grep -E '^- Balloon fixes: ' | head -1)
  for word in 'bin/carat.rb' 'the runner' 'test/editor_key_hints.rb' '30000' 'd6d4a5f0'; do
    same "the bullet names $word" 1 "$(printf '%s\n' "$line" | grep -c -F -e "$word")"
  done
}

groups=${*:-constructs tighten figures}
for g in $groups; do
  case $g in
    constructs) group_constructs ;;
    tighten) group_tighten ;;
    figures) group_figures ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   balloon fixes: $g"
done

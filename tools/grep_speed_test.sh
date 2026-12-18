#!/bin/sh
# Tests the change grep-speed: the figures its design records for the grep
# picker and for a paste into the command line, the budgets of the benchmark
# that follow them, and the paste scenario of bench/keys.rb. The carat code of
# the change is checked by make test-one rows.
# Usage: sh tools/grep_speed_test.sh [GROUP...]   with no group, every group runs;
# groups: grep-before grep-after paste-scenario paste-after budget-order usage-groups rows-run budgets-comment conventions-paste deferred-budget closed-change retuned-budget
# Run from anywhere: it finds the repository from its own path.
set -u
here=$(cd "$(dirname "$0")" && pwd)
root=${GREP_SPEED_ROOT:-$(cd "$here/.." && pwd)}
fail=0
# the scratch directories a group made, removed when the script ends, however.
cleanup=
trap 'rm -rf $cleanup' EXIT
trap 'exit 1' INT TERM HUP

# same NAME WANT GOT: report a difference between two texts.
same() {
  if [ "$2" != "$3" ]; then
    echo "fail: $1"
    printf 'wanted: %s\n' "$2"
    printf 'got:    %s\n' "$3"
    fail=1
  fi
}

# design_file: the design.md of the change grep-speed, open or archived.
design_file() {
  for d in "$root/openspec/changes/grep-speed" "$root"/openspec/changes/archive/????-??-??-grep-speed; do
    [ -f "$d/design.md" ] && { printf '%s' "$d/design.md"; return; }
  done
}

# section FILE HEADING: the lines of the section "## HEADING" of FILE.
section() {
  awk -v h="## $2" '$0 == h { on = 1; next } /^## / { on = 0 } on' "$1"
}

# figures NAME SECTION: the design must hold a section whose lines give, each
# with a number, the milliseconds and allocations per key of the grep scenario
# and where a key goes, typing apart from backspaces and each part of a key.
figures() {
  d=$(design_file)
  [ -n "$d" ] || { same "the design of the change is found" yes no; return; }
  sec=$(section "$d" "$2")
  same "the design has the section $2" yes "$([ -n "$sec" ] && echo yes || echo no)"
  lines() { printf '%s\n' "$sec" | grep -c -E "$1"; }
  same "$1: the figures name the pin" 1 "$(lines '^- pin: Spinel 22c7b3d3, four cores, [0-9]+ GB$')"
  same "$1: milliseconds per key, three runs" 1 "$(lines '^- ms per key: [0-9]+[.][0-9]+ [0-9]+[.][0-9]+ [0-9]+[.][0-9]+$')"
  same "$1: allocations per key" 1 "$(lines '^- allocations per key: [0-9]+[.][0-9]+$')"
  same "$1: the typed keys" 1 "$(lines '^- typed keys: handle [0-9]+[.][0-9]+ ms, render [0-9]+[.][0-9]+ ms, allocations [0-9]+$')"
  same "$1: the backspaces that search" 1 "$(lines '^- backspaces that search: handle [0-9]+[.][0-9]+ ms, render [0-9]+[.][0-9]+ ms, allocations [0-9]+$')"
  same "$1: the backspace to the empty query" 1 "$(lines '^- backspace to empty: handle [0-9]+[.][0-9]+ ms, render [0-9]+[.][0-9]+ ms$')"
  for part in scan rank rows render; do
    same "$1: the $part of a key" 1 "$(lines "^- $part: [0-9]+[.][0-9]+ to [0-9]+[.][0-9]+ ms\$")"
  done
}

# group_grep_before: the design names, at the pin, where a key of the grep
# scenario goes and its milliseconds and allocations before the change.
group_grep_before() {
  figures grep-before "Grep figures before"
}


# first_number SECTION LABEL: the first number after "- LABEL: " of a section.
first_number() {
  printf '%s\n' "$1" | sed -n "s/^- $2: \([0-9][0-9]*[.][0-9]*\).*/\1/p" | sed -n '1p'
}

# mean_ms SECTION: the mean of the three runs of the milliseconds per key.
mean_ms() {
  printf '%s\n' "$1" | sed -n 's/^- ms per key: \(.*\)$/\1/p' | awk '{ printf "%.3f\n", ($1 + $2 + $3) / 3 }'
}

# group_grep_after: the design names the milliseconds and allocations per key
# of the grep scenario after the change, the allocations no more than before
# and the milliseconds fewer, and the budget of the scenario in
# SCENARIO_BUDGETS is lowered to the measured figure: the first whole number
# above it, never the 1100 it was, and never under the figure.
group_grep_after() {
  figures grep-after "Grep figures after"
  d=$(design_file)
  [ -n "$d" ] || return
  before=$(section "$d" "Grep figures before")
  after=$(section "$d" "Grep figures after")
  fig_before=$(first_number "$before" "allocations per key")
  fig_after=$(first_number "$after" "allocations per key")
  same "the allocations per key of the grep scenario are no more than before" yes "$(awk -v a="$fig_after" -v b="$fig_before" 'BEGIN { print (a != "" && b != "" && a + 0 <= b + 0) ? "yes" : "no" }')"
  same "the milliseconds per key of the grep scenario are fewer than before" yes "$(awk -v a="$(mean_ms "$after")" -v b="$(mean_ms "$before")" 'BEGIN { print (a != "" && b != "" && a + 0 < b + 0) ? "yes" : "no" }')"
  budget=$(sed -n 's/^SCENARIO_BUDGETS ?= //p' "$root/Makefile" | tr ' ' '\n' | sed -n 's/^grep:\([0-9][0-9]*\)$/\1/p')
  same "the budget of grep in SCENARIO_BUDGETS is the first whole number above the measured figure" yes "$(awk -v n="$budget" -v f="$fig_after" 'BEGIN { print (n != "" && f != "" && n + 0 > f + 0 && n + 0 - f <= 1) ? "yes" : "no" }')"
}

# group_paste_scenario: bench/keys.rb has the scenario grep-paste: the grep
# picker over the same files, one bracketed paste of a string then <C-w>, and
# its encode writes the paste as one bracketed chunk of its own.
group_paste_scenario() {
  keys="$root/bench/keys.rb"
  same "bench/keys.rb has the grep-paste row over the grep picker" 1 "$(grep -c -E '^  \["grep-paste", "paste:[^"<]+<C-w>", 100, 1_000, " fg", "code", "grep"\],?$' "$keys")"
  enc=$(awk '/^def encode\(/ { on = 1 } on { print } on && /^end$/ { exit }' "$keys")
  same "encode reads a paste:TEXT notation" 1 "$(printf '%s\n' "$enc" | grep -c -F 'start_with?("paste:")')"
  same "encode opens the bracket of a paste once" 1 "$(printf '%s\n' "$enc" | grep -c -F '\e[200~')"
  same "encode closes the bracket of a paste once" 1 "$(printf '%s\n' "$enc" | grep -c -F '\e[201~')"
}

# group_paste_after: the design names the milliseconds and allocations per
# key of the grep-paste scenario before and after the paste fix, the
# allocations and the milliseconds fewer after, and SCENARIO_BUDGETS holds
# its allocation budget at the first whole number above the figure after.
group_paste_after() {
  d=$(design_file)
  [ -n "$d" ] || { same "the design of the change is found" yes no; return; }
  for name in "Paste figures before" "Paste figures after"; do
    sec=$(section "$d" "$name")
    same "the design has the section $name" yes "$([ -n "$sec" ] && echo yes || echo no)"
    same "$name: the figures name the pin" 1 "$(printf '%s\n' "$sec" | grep -c -E '^- pin: Spinel 22c7b3d3, four cores, [0-9]+ GB$')"
    same "$name: milliseconds per key, three runs" 1 "$(printf '%s\n' "$sec" | grep -c -E '^- ms per key: [0-9]+[.][0-9]+ [0-9]+[.][0-9]+ [0-9]+[.][0-9]+$')"
    same "$name: allocations per key" 1 "$(printf '%s\n' "$sec" | grep -c -E '^- allocations per key: [0-9]+[.][0-9]+$')"
  done
  before=$(section "$d" "Paste figures before")
  after=$(section "$d" "Paste figures after")
  fig_before=$(first_number "$before" "allocations per key")
  fig_after=$(first_number "$after" "allocations per key")
  same "the allocations per key of the paste scenario are no more than before" yes "$(awk -v a="$fig_after" -v b="$fig_before" 'BEGIN { print (a != "" && b != "" && a + 0 <= b + 0) ? "yes" : "no" }')"
  same "the milliseconds per key of the paste scenario are fewer than before" yes "$(awk -v a="$(mean_ms "$after")" -v b="$(mean_ms "$before")" 'BEGIN { print (a != "" && b != "" && a + 0 < b + 0) ? "yes" : "no" }')"
  budget=$(sed -n 's/^SCENARIO_BUDGETS ?= //p' "$root/Makefile" | tr ' ' '\n' | sed -n 's/^grep-paste:\([0-9][0-9]*\)$/\1/p')
  same "the budget of grep-paste in SCENARIO_BUDGETS is the first whole number above the measured figure" yes "$(awk -v n="$budget" -v f="$fig_after" 'BEGIN { print (n != "" && f != "" && n + 0 > f + 0 && n + 0 - f <= 1) ? "yes" : "no" }')"
}

# group_budget_order: the rows of tools/load_budget.txt stay sorted by path, the
# rows this change adds among them.
group_budget_order() {
  rows=$(grep -v '^#' "$root/tools/load_budget.txt" | awk '{ print $1 }')
  same "the rows of tools/load_budget.txt are sorted by path" "" "$(printf '%s\n' "$rows" | LC_ALL=C sort -c 2>&1)"
}

# group_usage_groups: the usage comment of this script names each group once,
# the same groups its case statement runs.
group_usage_groups() {
  listed=$(sed -n 's/^# groups: //p' "$here/grep_speed_test.sh" | tr ' ' '\n' | grep -v '^$')
  cased=$(sed -n 's/^    \([a-z-]*\)) group_.*/\1/p' "$here/grep_speed_test.sh")
  same "the usage comment names the groups of the case statement once each" "$cased" "$listed"
}

# group_rows_run: tools/tools_test.sh runs each group this script's case
# statement knows, so no group stays out of make check.
group_rows_run() {
  for g in $(sed -n 's/^    \([a-z-]*\)) group_.*/\1/p' "$here/grep_speed_test.sh"); do
    same "tools_test.sh runs the group $g" 1 "$(grep -c -F "sh \"\$here/grep_speed_test.sh\" $g" "$here/tools_test.sh")"
  done
}

# group_budgets_comment: the comment above SCENARIO_BUDGETS in the Makefile
# names grep-paste in its opening sentence, holds no stale grep figure of
# 684.0, and, when it gives a figure for the grep-paste budget, gives one that
# the budget is one above, whatever the budget is tuned to later.
group_budgets_comment() {
  text=$(awk '/^#/ { block = block " " substr($0, 3); next } /^SCENARIO_BUDGETS \?=/ { print block; exit } { block = "" }' "$root/Makefile")
  opening=${text%% may allocate*}
  same "the opening sentence of the SCENARIO_BUDGETS comment names grep-paste" 1 "$(printf '%s\n' "$opening" | grep -c -F 'grep-paste')"
  budget=$(sed -n 's/^SCENARIO_BUDGETS ?= //p' "$root/Makefile" | tr ' ' '\n' | sed -n 's/^grep-paste:\([0-9][0-9]*\)$/\1/p')
  figure=$(printf '%s\n' "$text" | sed -n "s/.*grep-paste's one above its \([0-9][0-9]*\.[0-9]\),.*/\1/p")
  if [ -n "$figure" ]; then
    same "the SCENARIO_BUDGETS comment gives the grep-paste figure its budget is one above" yes "$(awk -v n="$budget" -v f="$figure" 'BEGIN { print (n != "" && n + 0 > f + 0 && n + 0 - f <= 1) ? "yes" : "no" }')"
  fi
  same "the SCENARIO_BUDGETS comment holds no stale grep figure 684.0" 0 "$(printf '%s\n' "$text" | grep -c -F '684.0')"
}

# group_conventions_paste: the benchmark paragraph of docs/conventions.md names
# the grep-paste scenario among those whose budgets CI enforces.
group_conventions_paste() {
  para=$(grep -F 'bench/keys.rb` is the key benchmark' "$root/docs/conventions.md")
  same "the benchmark paragraph names the grep-paste scenario" 1 "$(printf '%s\n' "$para" | grep -c -F 'grep-paste')"
}

# group_deferred_budget: the deferred entry of the finder's stacked preview,
# while it is still work set aside, names grep's allocation budget as
# SCENARIO_BUDGETS holds it, not the budget this change lowered; once a later
# change delivers the entry and removes it, there is nothing to check.
group_deferred_budget() {
  budget=$(sed -n 's/^SCENARIO_BUDGETS ?= //p' "$root/Makefile" | tr ' ' '\n' | sed -n 's/^grep:\([0-9][0-9]*\)$/\1/p')
  line=$(grep -F "the finder's allocation budget (384)" "$root/docs/deferred.md")
  if [ -n "$line" ]; then
    same "the deferred entry names grep's budget as SCENARIO_BUDGETS holds it" 1 "$(printf '%s\n' "$line" | grep -c -F "grep's ($budget)")"
    same "the deferred entry holds no stale grep budget 1100" 0 "$(printf '%s\n' "$line" | grep -c -F "grep's (1100)")"
  fi
}

# group_closed_change: the groups deferred-budget and budgets-comment still pass
# once the change is closed: the deferred entry delivered and gone, and the
# grep-paste budget retuned with its comment, twenty below what the Makefile
# holds. They run on a copy of the Makefile and docs/deferred.md, outside the
# worktree.
group_closed_change() {
  scratch=$(mktemp -d)
  cleanup="$cleanup $scratch"
  mkdir -p "$scratch/docs"
  grep -v -F "the finder's allocation budget (384)" "$root/docs/deferred.md" > "$scratch/docs/deferred.md"
  budget=$(sed -n 's/^SCENARIO_BUDGETS ?= //p' "$root/Makefile" | tr ' ' '\n' | sed -n 's/^grep-paste:\([0-9][0-9]*\)$/\1/p')
  figure=$(awk '/^#/ { block = block " " substr($0, 3); next } /^SCENARIO_BUDGETS \?=/ { print block; exit } { block = "" }' "$root/Makefile" | sed -n "s/.*grep-paste's one above its \([0-9][0-9]*\.[0-9]\),.*/\1/p")
  down=$(awk -v n="$budget" 'BEGIN { print n - 20 }')
  downfigure=$(awk -v f="$figure" 'BEGIN { printf "%.1f", f - 20 }')
  sed -e "s/grep-paste:$budget/grep-paste:$down/" -e "s/its $figure/its $downfigure/" "$root/Makefile" > "$scratch/Makefile"
  same "the copy holds no deferred entry of the finder's stacked preview" 0 "$(grep -c -F "the finder's allocation budget (384)" "$scratch/docs/deferred.md")"
  same "the copy holds the retuned grep-paste budget" 1 "$(grep -c -F "its $downfigure" "$scratch/Makefile")"
  got=$(GREP_SPEED_ROOT=$scratch sh "$here/grep_speed_test.sh" deferred-budget budgets-comment 2>&1)
  same "the deferred-budget and budgets-comment groups pass on the closed change" "ok   grep speed: deferred-budget
ok   grep speed: budgets-comment" "$got"
}

# group_retuned_budget: the closed-change group follows the grep-paste budget
# and its figure wherever a later change tunes them: on a copy of the Makefile
# whose budget and figure are a hundred above, it still passes. The copy lives
# outside the worktree.
group_retuned_budget() {
  scratch=$(mktemp -d)
  cleanup="$cleanup $scratch"
  mkdir -p "$scratch/docs"
  cp "$root/docs/deferred.md" "$scratch/docs/deferred.md"
  budget=$(sed -n 's/^SCENARIO_BUDGETS ?= //p' "$root/Makefile" | tr ' ' '\n' | sed -n 's/^grep-paste:\([0-9][0-9]*\)$/\1/p')
  figure=$(awk '/^#/ { block = block " " substr($0, 3); next } /^SCENARIO_BUDGETS \?=/ { print block; exit } { block = "" }' "$root/Makefile" | sed -n "s/.*grep-paste's one above its \([0-9][0-9]*\.[0-9]\),.*/\1/p")
  up=$(awk -v n="$budget" 'BEGIN { print n + 100 }')
  upfigure=$(awk -v f="$figure" 'BEGIN { printf "%.1f", f + 100 }')
  sed -e "s/grep-paste:$budget/grep-paste:$up/" -e "s/its $figure/its $upfigure/" "$root/Makefile" > "$scratch/Makefile"
  same "the copy holds the budget a hundred above where the Makefile holds the budget" "$(grep -c -F "grep-paste:$budget" "$root/Makefile")" "$(grep -c -F "grep-paste:$up" "$scratch/Makefile")"
  same "the copy holds the figure a hundred above" 1 "$(grep -c -F "its $upfigure" "$scratch/Makefile")"
  got=$(GREP_SPEED_ROOT=$scratch sh "$here/grep_speed_test.sh" closed-change 2>&1)
  same "the closed-change group passes on the budget a hundred above" "ok   grep speed: closed-change" "$got"
}

groups=${*:-grep-before grep-after paste-scenario paste-after budget-order usage-groups rows-run budgets-comment conventions-paste deferred-budget closed-change retuned-budget}
for g in $groups; do
  case $g in
    grep-before) group_grep_before ;;
    grep-after) group_grep_after ;;
    paste-scenario) group_paste_scenario ;;
    paste-after) group_paste_after ;;
    budget-order) group_budget_order ;;
    usage-groups) group_usage_groups ;;
    rows-run) group_rows_run ;;
    budgets-comment) group_budgets_comment ;;
    conventions-paste) group_conventions_paste ;;
    deferred-budget) group_deferred_budget ;;
    closed-change) group_closed_change ;;
    retuned-budget) group_retuned_budget ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   grep speed: $g"
done

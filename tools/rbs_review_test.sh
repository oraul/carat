#!/bin/sh
# Tests what the review of rbs-foundations found: every group of the RBS
# tests that needs no compile has a case in tools/tools_test.sh, which make
# tools-test and CI run; make install and make pack are named in the design
# as the targets that carry no guard, with the reason; and the comments of
# tools/build_baseline.sh and tools/spinel_warnings.sh say what their
# functions do; and the notes name the member of Testing#table as the code does.
# The nesting of Testing#table is test/testing_nested_table.rb.
# Usage: sh tools/rbs_review_test.sh [GROUP...]   with no group, every group runs;
# groups: wired release copy-comment cat-comment baseline gateway-pins guard-wrap notes-row
#         wired-more baseline-wrap helpers-comment testing-wrap round-heads
# Run from the repository root.
set -u
fail=0

# same NAME WANT GOT: report a difference between two texts.
same() {
  if [ "$2" != "$3" ]; then
    echo "fail: $1"
    printf 'wanted: %s\n' "$2"
    printf 'got:    %s\n' "$3"
    fail=1
  fi
}

# dispatched SCRIPT: the groups SCRIPT's final case statement dispatches.
dispatched() {
  sed -n 's/^    \([a-z][a-z-]*\)) group_[a-z_]* ;;$/\1/p' "tools/$1"
}

# group_wired: each group of tools/rbs_guard_test.sh, tools/rbs_helpers_test.sh,
# tools/rbs_adapters_test.sh, and this script has a case of tools/tools_test.sh
# that runs it from the root and expects its ok line with status 0. The groups
# testing and doubles of the helpers test and the groups scopes, strict, and
# use-cases-strict of the adapters test compile with the real toolchain, so
# make tools-test leaves them out.
group_wired() {
  for script in rbs_guard_test.sh rbs_helpers_test.sh rbs_adapters_test.sh rbs_review_test.sh; do
    for g in $(dispatched "$script"); do
      case "$script $g" in
        "rbs_helpers_test.sh testing"|"rbs_helpers_test.sh doubles"|"rbs_adapters_test.sh scopes"|"rbs_adapters_test.sh strict"|"rbs_adapters_test.sh use-cases-strict") continue ;;
      esac
      same "tools/tools_test.sh runs $script $g" 1 "$(grep -c -F -e "sh tools/$script $g' _" tools/tools_test.sh)"
      same "tools/tools_test.sh expects $script $g to pass with an ok line" 1 "$(grep -F -e "sh tools/$script $g' _" tools/tools_test.sh | grep -c '^expect .* 0 "^ok   ')"
    done
  done
}

# change_file NAME: the path of NAME in the change rbs-foundations, open or
# archived.
change_file() {
  for dir in openspec/changes/rbs-foundations openspec/changes/archive/*-rbs-foundations; do
    [ -f "$dir/$1" ] && { echo "$dir/$1"; return 0; }
  done
  echo "openspec/changes/rbs-foundations/$1"
}

# group_release: spin install and spin pack take no compiler flags, so the
# two targets cannot carry RBS_FLAGS; the design lists them with the
# measurements as the targets outside the guard, with that reason, and
# their help lines say so.
group_release() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  same "the design lists make install and make pack as outside the guard" 1 "$(grep -c -E 'make install.*make pack.*(not builds|carry no guard|do not carry the guard)|make pack.*make install.*(not builds|carry no guard|do not carry the guard)' "$design")"
  same "the design says spin install and spin pack take no compiler flags" 1 "$(grep -c -E 'spin install.*spin pack.*take no compiler flags' "$design")"
  for target in install pack; do
    same "the help line of make $target says it carries no RBS checks" 1 "$(grep -c -E "^## $target:.*no RBS checks" Makefile)"
  done
}

# group_copy_comment: the comment of copy_tree in tools/build_baseline.sh
# says once which entries it leaves out, with no repeated word.
group_copy_comment() {
  c=$(grep -B6 '^copy_tree() {' tools/build_baseline.sh | grep '^#')
  same "the comment of copy_tree repeats no phrase of two words" 0 "$(printf '%s\n' "$c" | tr -s ' \n#' '\n\n\n' | awk 'NF { if (prev != "") { n[tolower(prev " " $0)]++ } prev = $0 } END { for (k in n) if (n[k] > 1) d++; print d + 0 }')"
  same "the comment of copy_tree names the entries it leaves out" 1 "$(printf '%s\n' "$c" | grep -c -F 'leaving out')"
  same "the comment of copy_tree ends in a period" 1 "$(printf '%s\n' "$c" | tail -n 1 | grep -c '[.]$')"
}

# group_cat_comment: the comment of cat_all in tools/spinel_warnings.sh
# promises no standard input, which the function never reads.
group_cat_comment() {
  c=$(grep -B4 '^cat_all() {' tools/spinel_warnings.sh | grep '^#')
  same "the comment of cat_all names no standard input" 0 "$(printf '%s\n' "$c" | grep -c -i 'standard input')"
  same "the comment of cat_all says what it prints" 1 "$(printf '%s\n' "$c" | grep -c -E '^# .*files')"
}

# group_baseline: the groups target and design of tools/build_baseline_test.sh
# pass, with the command and the table of the baseline repeated by the
# figures of the typed test helpers.
group_baseline() {
  out=$(sh tools/build_baseline_test.sh target design 2>&1)
  same "tools/build_baseline_test.sh target design" 0 "$?"
  printf '%s\n' "$out" | grep -v '^ok ' | sed 's/^/  | /'
}

# group_gateway_pins: the pins of the gateway and its clients, which carry
# a reason on their line, keep the comment lines of the files within 80
# columns (group gateway-comments of tools/backlog_sweep_test.sh).
group_gateway_pins() {
  out=$(sh tools/backlog_sweep_test.sh gateway-comments 2>&1)
  same "tools/backlog_sweep_test.sh gateway-comments" 0 "$?"
  printf '%s\n' "$out" | grep -v '^ok ' | sed 's/^/  | /'
}

# group_guard_wrap: no comment line added to tools/spinel_warnings.sh runs
# past 76 columns (group added-comment-wrap-76 of tools/tools_backlog_test.sh).
group_guard_wrap() {
  out=$(sh tools/tools_backlog_test.sh added-comment-wrap-76 2>&1)
  same "tools/tools_backlog_test.sh added-comment-wrap-76" 0 "$?"
  printf '%s\n' "$out" | grep -v '^ok ' | sed 's/^/  | /'
}

# group_notes_row: the bullet of docs/spinel-notes.md on the typed test
# helpers names the member that holds the row of Testing#table as
# carat/testing.rb pins it (@table_row), and never the old name @row.
group_notes_row() {
  member=$(sed -n 's/^ *# @rbs \(@[a-z_]*\): Array\[untyped\] # the row of the table.*/\1/p' carat/testing.rb)
  same "the member of carat/testing.rb that holds the row" "@table_row" "$member"
  line=$(grep -F 'so `Testing#table` holds the row in `' docs/spinel-notes.md)
  same "docs/spinel-notes.md names the member of Testing#table" 1 "$(printf '%s\n' "$line" | grep -c -F "holds the row in \`$member\`")"
  same "docs/spinel-notes.md no longer names @row" 0 "$(grep -c -F 'holds the row in `@row`' docs/spinel-notes.md)"
}

# group_wired_more: each group of tools/build_baseline_test.sh,
# tools/widen_origins_test.sh, and tools/untyped_reasons_test.sh has a case
# of tools/tools_test.sh that runs it, from the root or by its own path.
group_wired_more() {
  for script in build_baseline_test.sh widen_origins_test.sh untyped_reasons_test.sh; do
    for g in $(dispatched "$script"); do
      same "tools/tools_test.sh runs $script $g" 1 "$(grep -c -F -e "sh tools/$script $g' _" -e "\"\$here/$script\" $g" tools/tools_test.sh)"
    done
  done
}

# block_wrap FILE FUNCTION: the comment block right above FUNCTION in FILE
# keeps to 76 columns and wraps its sentences: no line but the last is
# shorter than 55 columns, and the last ends in a period. Prints "ok" or
# the lines that break it.
block_wrap() {
  awk -v fn="$2" '
    /^#/ { n++; line[n] = $0; next }
    $0 == fn " {" { for (i = 1; i <= n; i++) {
        if (length(line[i]) > 76) { bad = bad line[i] "\n" }
        else if (i < n && length(line[i]) < 55) { bad = bad line[i] "\n" } }
      if (line[n] !~ /[.]$/) { bad = bad line[n] "\n" }
      found = 1; exit }
    { n = 0 }
    END { if (!found) print "no function " fn; else if (bad == "") print "ok"; else printf "%s", bad }
  ' "$1"
}

# group_baseline_wrap: the comments of the functions of
# tools/build_baseline.sh that check DIR and EDIT, and of the groups and
# helpers of tools/build_baseline_test.sh that test the refusals, keep to
# 76 columns and end in whole sentences.
group_baseline_wrap() {
  for fn in canon refuse real check_values; do
    same "the comment of $fn in tools/build_baseline.sh" ok "$(block_wrap tools/build_baseline.sh "$fn()")"
  done
  for fn in refuse plant_links group_refusals group_bare_dirs group_outside_dirs group_symlink_dirs; do
    same "the comment of $fn in tools/build_baseline_test.sh" ok "$(block_wrap tools/build_baseline_test.sh "$fn()")"
  done
}

# group_helpers_comment: the comment above the cases of
# tools/rbs_helpers_test.sh in tools/tools_test.sh does not say that make
# check runs the groups testing and doubles, which no stage runs; it says
# the guard of every compile holds their rule and that they are run by hand.
group_helpers_comment() {
  block=$(awk '/^# The typed test helpers/ { on = 1 } on && /^#/ { print; next } on { exit }' tools/tools_test.sh | sed 's/^# *//' | tr '\n' ' ')
  same "the comment does not name make check" 0 "$(printf '%s\n' "$block" | grep -c 'make check')"
  same "the comment says the guard of every compile holds the rule" 1 "$(printf '%s\n' "$block" | grep -c 'guard of every compile')"
  same "the comment says the two groups are run by hand" 1 "$(printf '%s\n' "$block" | grep -c 'run by hand')"
  same "no wiring says make check runs them" 0 "$(grep -c 'rbs_helpers_test.sh testing' Makefile tools/gates.sh | grep -vc ':0$')"
}

# group_testing_wrap: the prose comment lines of carat/testing.rb keep to
# 80 columns; the annotation lines (# @rbs and #:) are left out, since a
# signature and its reason are one line.
group_testing_wrap() {
  long=$(awk '/^ *# @rbs / || /^ *#:/ { next } /^ *#/ && length($0) > 80 { print FNR ": " $0 }' carat/testing.rb)
  same "the comment lines of carat/testing.rb within 80 columns" "" "$long"
}

# group_round_heads: the headings of tasks.md that name a round of the
# review ("The findings of the review, round N") name each round once.
group_round_heads() {
  twice=$(grep -o '^## [0-9]*\. The findings of the review, round .*' "$(change_file tasks.md)" | sed 's/^## [0-9]*\. //' | sort | uniq -d)
  same "no round of the review is named by two headings" "" "$twice"
}

groups=${*:-wired release copy-comment cat-comment baseline gateway-pins guard-wrap notes-row wired-more baseline-wrap helpers-comment testing-wrap round-heads}
for g in $groups; do
  case $g in
    wired) group_wired ;;
    release) group_release ;;
    copy-comment) group_copy_comment ;;
    cat-comment) group_cat_comment ;;
    baseline) group_baseline ;;
    gateway-pins) group_gateway_pins ;;
    guard-wrap) group_guard_wrap ;;
    notes-row) group_notes_row ;;
    wired-more) group_wired_more ;;
    baseline-wrap) group_baseline_wrap ;;
    helpers-comment) group_helpers_comment ;;
    testing-wrap) group_testing_wrap ;;
    round-heads) group_round_heads ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   rbs review: $groups"; fi
exit "$fail"

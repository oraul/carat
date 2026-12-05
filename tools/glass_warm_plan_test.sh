#!/bin/sh
# Tests that the Glass warm round 2 plan keeps what its code review found wrong.
# tools/tools_test.sh runs only its refusals, in an empty directory, so a sprint edit needs no tools-test run;
# drop this test once the palette sprint is delivered; its tools_test cases and its docs/codebase-map.md line go with it.
# It reads reading-nav's Decisions line and the palette sprint's Where lines of tasks 1 and 2,
# and the Accepted when line of N8 in docs/sprints/deferred.md only.
# It pins the sprint's wording by design, red before each fix; a reworded sprint updates its anchors.
# Usage: sh tools/glass_warm_plan_test.sh [GROUP...]   with no group, every group runs; groups: planned lines title
set -u
NAV=docs/sprints/sprint.20261204T152749Z.md
PALETTE=docs/sprints/sprint.20261205T113100Z.md
DEFERRED=docs/sprints/deferred.md
fail=0

# says WHERE TEXT HAYSTACK: HAYSTACK says TEXT.
says() {
  case $3 in
    *"$2"*) ;;
    *) echo "fail: $1 does not say: $2"; fail=1 ;;
  esac
}

# unsays WHERE TEXT HAYSTACK: HAYSTACK no longer says TEXT.
unsays() {
  case $3 in
    *"$2"*) echo "fail: $1 still says: $2"; fail=1 ;;
  esac
}

group_planned() {
  decisions=$(grep '^Decisions:' "$NAV" 2>/dev/null)
  says "reading-nav's Decisions" "Glass warm round 2 (planned on 2026-12-05 as docs/sprints/sprint.20261205T113100Z.md to docs/sprints/sprint.20261205T113104Z.md)" "$decisions"
  unsays "reading-nav's Decisions" "Glass warm round 2 (not yet planned)" "$decisions"
}

# where N: the Where line of the palette sprint's task N.
where() {
  awk -v n="$1" '/^## Task /{ on = ($0 ~ ("^## Task " n ":")) } on && /^- Where:/' "$PALETTE" 2>/dev/null
}

group_lines() {
  says "the palette sprint's task 1 Where" "carat/domain/themes.rb:590 (find(name, background)" "$(where 1)"
  unsays "the palette sprint's task 1 Where" "themes.rb:591" "$(where 1)"
  says "the palette sprint's task 2 Where" ":576 (known?), :590 (find)" "$(where 2)"
  unsays "the palette sprint's task 2 Where" ":577 (known?)" "$(where 2)"
  unsays "the palette sprint's task 2 Where" ":591 (find)" "$(where 2)"
}

group_title() {
  n8=$(awk '/^## /{ on = ($0 ~ /\(N8\)$/) } on && /^- Accepted when:/' "$DEFERRED" 2>/dev/null)
  says "N8's Accepted when" "and a row that shows every float and panel title with its control characters stripped" "$n8"
  unsays "N8's Accepted when" "a row that every float and panel title has" "$n8"
}

groups=${*:-planned lines title}
for g in $groups; do
  case $g in
    planned) group_planned ;;
    lines) group_lines ;;
    title) group_title ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   glass warm plan: $groups"; fi
exit "$fail"

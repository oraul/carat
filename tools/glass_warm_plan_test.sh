#!/bin/sh
# Tests that the Glass warm round 2 plan keeps what its code review found wrong.
# tools/tools_test.sh runs only its refusals, in an empty directory, so a sprint edit needs no tools-test run;
# drop this test once the palette sprint is delivered; its tools_test cases and its docs/codebase-map.md line go with it.
# It reads reading-nav's Decisions line only.
# It pins the sprint's wording by design, red before each fix; a reworded sprint updates its anchors.
# Usage: sh tools/glass_warm_plan_test.sh [GROUP...]   with no group, every group runs; groups: planned
set -u
NAV=docs/sprints/sprint.20261204T152749Z.md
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

groups=${*:-planned}
for g in $groups; do
  case $g in
    planned) group_planned ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   glass warm plan: $groups"; fi
exit "$fail"

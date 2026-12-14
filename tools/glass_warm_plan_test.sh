#!/bin/sh
# Tests that the Glass warm round 2 plan keeps what its code review found wrong.
# tools/tools_test.sh runs only its refusals, in an empty directory, so an edit of the list needs no tools-test run;
# drop this test once the palette change is delivered; its tools_test cases and its docs/codebase-map.md line go with it.
# It reads the Accepted when line of N8 in docs/deferred.md only; the planned and lines groups
# went with the finished sprint files they read.
# It pins the list's wording by design, red before each fix; a reworded entry updates its anchors.
# Usage: sh tools/glass_warm_plan_test.sh [GROUP...]   with no group, every group runs; groups: title
set -u
DEFERRED=docs/deferred.md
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

group_title() {
  n8=$(awk '/^## /{ on = ($0 ~ /\(N8\)$/) } on && /^- Accepted when:/' "$DEFERRED" 2>/dev/null)
  says "N8's Accepted when" "and a row that shows every float and panel title with its control characters stripped" "$n8"
  unsays "N8's Accepted when" "a row that every float and panel title has" "$n8"
}

groups=${*:-title}
for g in $groups; do
  case $g in
    title) group_title ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   glass warm plan: $groups"; fi
exit "$fail"

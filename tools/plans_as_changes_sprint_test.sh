#!/bin/sh
# Tests that the plans-as-changes sprint keeps what its code review found wrong.
# tools/tools_test.sh runs only its refusals, in an empty directory, so a sprint edit needs no tools-test run;
# drop this test once the sprint is moved or deleted; its tools_test cases and its docs/codebase-map.md line go with it.
# It reads the Accepted when line of the sprint's task 1 only.
# It pins the sprint's wording by design, red before each fix; a reworded sprint updates its anchors.
# Usage: sh tools/plans_as_changes_sprint_test.sh [GROUP...]   with no group, every group runs; groups: ship
set -u
SPRINT=docs/sprints/sprint.20261214T071526Z.md
fail=0
task1=$(awk '/^## Task /{ on = ($0 ~ /^## Task 1:/) } on && /^- Accepted when:/' "$SPRINT" 2>/dev/null)

# cites TEXT: task 1's Accepted when says TEXT.
cites() {
  case $task1 in
    *"$1"*) ;;
    *) echo "fail: task 1 of the sprint does not say: $1"; fail=1 ;;
  esac
}

# ends TEXT: task 1's Accepted when ends with TEXT.
ends() {
  case $task1 in
    *"$1") ;;
    *) echo "fail: task 1 of the sprint does not end with: $1"; fail=1 ;;
  esac
}

group_ship() {
  cites 'at its Ship step (outcome prints no "deferred N" line)'
  ends '.'
}

groups=${*:-ship}
for g in $groups; do
  case $g in
    ship) group_ship ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   plans as changes sprint: $groups"; fi
exit "$fail"

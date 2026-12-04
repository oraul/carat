#!/bin/sh
# Tests that the reading view's look sprint keeps what its code review found missing.
# tools/tools_test.sh runs only its refusals, in an empty directory, so a sprint edit needs no tools-test run;
# drop this test once the sprint is delivered; its two tools_test cases and its docs/codebase-map.md line go with it.
# It reads the Accepted when line of the sprint's task 6 only.
# It pins the sprint's wording by design, red before each fix; a reworded sprint updates its anchors.
# Usage: sh tools/reading_mermaid_sprint_test.sh [GROUP...]   with no group, every group runs; groups: rows
set -u
SPRINT=docs/sprints/sprint.20261204T152748Z.md
fail=0
task6=$(awk '/^## Task /{ on = ($0 ~ /^## Task 6:/) } on && /^- Accepted when:/' "$SPRINT" 2>/dev/null)

# cites TEXT: task 6's Accepted when says TEXT.
cites() {
  case $task6 in
    *"$1"*) ;;
    *) echo "fail: task 6 of the sprint does not say: $1"; fail=1 ;;
  esac
}

group_rows() {
  cites '`rows` dropped into the test, with the module comment and docs/codebase-map.md corrected'
}

groups=${*:-rows}
for g in $groups; do
  case $g in
    rows) group_rows ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   reading mermaid sprint: $groups"; fi
exit "$fail"

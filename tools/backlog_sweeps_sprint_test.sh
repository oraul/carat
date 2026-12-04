#!/bin/sh
# Tests that the backlog sweep sprints keep what their code review found missing.
# tools/tools_test.sh runs only its refusals, in an empty directory, so a sprint edit needs no tools-test run;
# drop this test once sweep two is delivered; its two tools_test cases and its docs/codebase-map.md line go with it.
# It reads the Accepted when line of sweep two's task 1 and the change's design only.
# It pins the sprint's wording by design, red before each fix; a reworded sprint updates its anchors.
# Usage: sh tools/backlog_sweeps_sprint_test.sh [GROUP...]   with no group, every group runs; groups: path
set -u
SPRINT=docs/sprints/sprint.20261204T215000Z.md
DESIGN=openspec/changes/plan-backlog-sweeps/design.md
fail=0
task1=$(awk '/^## Task /{ on = ($0 ~ /^## Task 1:/) } on && /^- Accepted when:/' "$SPRINT" 2>/dev/null)
design=$(cat "$DESIGN" 2>/dev/null)

# cites TEXT: task 1's Accepted when says TEXT.
cites() {
  case $task1 in
    *"$1"*) ;;
    *) echo "fail: task 1 of the sprint does not say: $1"; fail=1 ;;
  esac
}

# drops TEXT: task 1's Accepted when no longer says TEXT.
drops() {
  case $task1 in
    *"$1"*) echo "fail: task 1 of the sprint still says: $1"; fail=1 ;;
  esac
}

# designs TEXT: the change's design says TEXT.
designs() {
  case $design in
    *"$1"*) ;;
    *) echo "fail: the design does not say: $1"; fail=1 ;;
  esac
}

group_path() {
  cites "the relative PATH entry's runner fix, program_path in carat/drivers/process_runner.rb, made here if it needs no held file, and only its git_signs part, a change to carat/plugins/git_signs/plugin.rb before Glass warm round 2 merges, recorded in docs/sprints/deferred.md"
  drops "a fix that needs carat/plugins/git_signs/plugin.rb before Glass warm round 2 merges recorded in docs/sprints/deferred.md"
  designs "the git_signs part of the PATH entry (its runner fix in carat/drivers/process_runner.rb is made in sweep two)"
}

groups=${*:-path}
for g in $groups; do
  case $g in
    path) group_path ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   backlog sweeps sprint: $groups"; fi
exit "$fail"

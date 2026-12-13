#!/bin/sh
# Tests that the compile-root-cause sprint keeps what its code review found wrong.
# tools/tools_test.sh runs only its refusals, in an empty directory, so a sprint edit needs no tools-test run;
# drop this test once the sprint is delivered; its tools_test cases and its docs/codebase-map.md line go with it.
# It reads the Accepted when line of the sprint's task 3 only.
# It pins the sprint's wording by design, red before each fix; a reworded sprint updates its anchors.
# Usage: sh tools/compile_root_cause_sprint_test.sh [GROUP...]   with no group, every group runs; groups: keyof
set -u
SPRINT=docs/sprints/sprint.20261211T110417Z.md
fail=0
task3=$(awk '/^## Task /{ on = ($0 ~ /^## Task 3:/) } on && /^- Accepted when:/' "$SPRINT" 2>/dev/null)

# cites TEXT: task 3's Accepted when says TEXT.
cites() {
  case $task3 in
    *"$1"*) ;;
    *) echo "fail: task 3 of the sprint does not say: $1"; fail=1 ;;
  esac
}

group_keyof() {
  cites 'test/plugins_git_docs.rb:60 and test/plugins_containers_table.rb:61 are typed'
}

groups=${*:-keyof}
for g in $groups; do
  case $g in
    keyof) group_keyof ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   compile root cause sprint: $groups"; fi
exit "$fail"

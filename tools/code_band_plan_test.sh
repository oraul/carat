#!/bin/sh
# Tests that the code band sprint keeps what its code review found wrong.
# tools/tools_test.sh runs only its refusals, in an empty directory, so a sprint edit needs no tools-test run;
# drop this test once the code band sprint is delivered; its tools_test cases and its docs/codebase-map.md line go with it.
# It reads the Where line of task 3 and the Accepted when line of task 4 of the sprint only.
# It pins the sprint's wording by design, red before each fix; a reworded sprint updates its anchors.
# Usage: sh tools/code_band_plan_test.sh [GROUP...]   with no group, every group runs; groups: where step
set -u
SPRINT=docs/sprints/sprint.20261207T171431Z.md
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

# field N NAME: the NAME line ("Where", "Accepted when") of the sprint's task N.
field() {
  awk -v n="$1" -v f="- $2:" '/^## Task /{ on = ($0 ~ ("^## Task " n ":")) } on && index($0, f) == 1' "$SPRINT" 2>/dev/null
}

group_where() {
  where=$(field 3 Where)
  says "task 3's Where" "test/domain_reading_code.rb:113 (\"a band has no padding row above or below it\")" "$where"
  says "task 3's Where" "and the band rows it pins at :70, :82, :88, :92, :102, and :108" "$where"
  says "task 3's Where" "test/domain_reading_diagram.rb:83 to :90" "$where"
  says "task 3's Where" "test/domain_reading_hang.rb:57" "$where"
}

group_step() {
  accepted=$(field 4 "Accepted when")
  says "task 4's Accepted when" "233 is a step darker than the page where today's 235 is a step lighter" "$accepted"
  unsays "task 4's Accepted when" "and a step darker than the page instead of lighter" "$accepted"
}

groups=${*:-where step}
for g in $groups; do
  case $g in
    where) group_where ;;
    step) group_step ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   code band plan: $groups"; fi
exit "$fail"

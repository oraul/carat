#!/bin/sh
# Tests that the backlog sweep sprints keep what their code review found missing.
# tools/tools_test.sh runs only its refusals, in an empty directory, so a sprint edit needs no tools-test run;
# drop this test once sweep two is delivered; its two tools_test cases and its docs/codebase-map.md line go with it.
# It reads the Accepted when lines of sweep two's tasks 1 and 9 and the change's design only.
# It pins the sprint's wording by design, red before each fix; a reworded sprint updates its anchors.
# Usage: sh tools/backlog_sweeps_sprint_test.sh [GROUP...]   with no group, every group runs; groups: path capture
set -u
SPRINT=openspec/changes/backlog-sweep-two/plan.md
DESIGN=openspec/changes/archive/2026-12-04-plan-backlog-sweeps/design.md
# The sprint quotes the old path of the deferred list, which moved to docs/deferred.md.
OLD_LIST="docs/deferred.md"
fail=0
design=$(cat "$DESIGN" 2>/dev/null)

# accepted N: the Accepted when line of the sprint's task N.
accepted() {
  awk -v n="$1" '/^## Task /{ on = ($0 ~ ("^## Task " n ":")) } on && /^- Accepted when:/' "$SPRINT" 2>/dev/null
}

# cites N TEXT: task N's Accepted when says TEXT.
cites() {
  case $(accepted "$1") in
    *"$2"*) ;;
    *) echo "fail: task $1 of the sprint does not say: $2"; fail=1 ;;
  esac
}

# drops N TEXT: task N's Accepted when no longer says TEXT.
drops() {
  case $(accepted "$1") in
    *"$2"*) echo "fail: task $1 of the sprint still says: $2"; fail=1 ;;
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
  cites 1 "the relative PATH entry's runner fix, program_path in carat/drivers/process_runner.rb, made here if it needs no held file, and only its git_signs part, a change to carat/plugins/git_signs/plugin.rb before Glass warm round 2 merges, recorded in $OLD_LIST"
  drops 1 "a fix that needs carat/plugins/git_signs/plugin.rb before Glass warm round 2 merges recorded in $OLD_LIST"
  designs "the git_signs part of the PATH entry (its runner fix in carat/drivers/process_runner.rb is made in sweep two)"
}

group_capture() {
  cites 9 "only file_requests.rb's message made from the runner's deadline (through a domain constant or the process port, as the layer rule allows), keeping the text git_signs matches (\"ran past 2 seconds\" while the deadline is 2 seconds)"
  cites 9 "the capture-deadline entries' git_signs and plugin_api.rb parts (git_signs reading a TextResponse timed_out flag or a PluginApi constant, a change to carat/plugins/git_signs/plugin.rb or carat/plugin_api.rb), while Glass warm round 2 has not merged, recorded in $OLD_LIST"
  drops 9 "the capture deadline told once from the runner's constant (four headings), the others closed as duplicates"
  designs "the git_signs and plugin_api.rb parts of the capture-deadline entries (file_requests.rb's message is made from the runner's deadline in sweep two)"
}

groups=${*:-path capture}
for g in $groups; do
  case $g in
    path) group_path ;;
    capture) group_capture ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   backlog sweeps sprint: $groups"; fi
exit "$fail"

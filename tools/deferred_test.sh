#!/bin/sh
# Tests the deferred change (sprint 20261203T220602Z): what tools/agent_guard.sh
# refuses of the directories above the merger's message file, and the lines of
# the docs the change edits. tools/tools_test.sh runs every group as a case.
# Usage: sh tools/deferred_test.sh [GROUP...]   with no group, every group runs;
# groups: guard-message-parents, guard-message-docs, guard-tmp-ancestor, tasks-docs, controller-tasks-opened, tasks-test-pertask,
# concurrency-clause, fiber-comments
# Run from anywhere; paths come from this file's place.
set -u
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)
fail=0
proj=$(mktemp -d "${TMPDIR:-/tmp}/carat-deferred.XXXXXX")
trap 'rm -rf "$proj"' EXIT

# check NAME WANT PATTERN COMMAND...: COMMAND exits with WANT and its
# output matches the extended regular expression PATTERN.
check() {
  name=$1 want=$2 pattern=$3
  shift 3
  out=$("$@" 2>&1)
  got=$?
  if [ "$got" = "$want" ] && printf '%s\n' "$out" | grep -q -E -- "$pattern"; then
    [ "${TOOLS_TEST_VERBOSE:-}" = 1 ] && echo "ok   $name"
  else
    echo "FAIL $name (exit $got, wanted $want and /$pattern/)"
    printf '%s\n' "$out" | sed 's/^/  | /'
    fail=1
  fi
}

# cguard PROJECT TOOL INPUT: tools/agent_guard.sh contributor on a tool call
# whose input is the JSON object INPUT, in the project PROJECT.
cguard() {
  printf '{"tool_name":"%s","tool_input":%s}' "$2" "$3" | CLAUDE_PROJECT_DIR=$1 sh "$here/agent_guard.sh" contributor
}

# bash PROJECT COMMAND: the guard on a Bash call of COMMAND.
bash_call() {
  cguard "$1" Bash "{\"command\":\"$2\"}"
}

group_guard_message_parents() {
  w=/w
  why="a parent directory of the merger's message file"
  for d in build/workflow build/workflow/c tmp/.deliver-c/build tmp/.deliver-c/build/workflow tmp/.deliver-c/build/workflow/c; do
    check "guard-message-parents: it cannot remove $d" 2 "$why" bash_call $w "rm -r $d"
    check "guard-message-parents: it cannot move a directory onto $d" 2 "$why" bash_call $w "mv other $d"
    check "guard-message-parents: it cannot redirect into $d" 2 "$why" bash_call $w "echo x > $d"
    check "guard-message-parents: it cannot write $d with the Write tool" 2 "$why" cguard $w Write "{\"file_path\":\"/w/$d\",\"content\":\"x\"}"
    check "guard-message-parents: it cannot make $d" 2 "$why" bash_call $w "mkdir -p $d"
  done
  check "guard-message-parents: it cannot remove the directory by a path with a trailing slash" 2 "$why" bash_call $w 'rm -r build/workflow/c/'
  check "guard-message-parents: it cannot remove the directory by a path with a step into itself" 2 "$why" bash_call $w 'rm -r build/./workflow/c'
  check "guard-message-parents: it cannot remove the directory of another delivery" 2 "$why" bash_call $w 'rm -r tmp/.deliver-d/build/workflow/d'
  check "guard-message-parents: it names the build directory itself as before" 2 'a write of the build directory itself' bash_call $w 'rm -r build'

  # a link whose real path is one of the directories
  mkdir -p "$proj/build/workflow/c" "$proj/tmp/.deliver-c/build/workflow/c"
  ln -s build/workflow/c "$proj/lk"
  ln -s ../tmp/.deliver-c/build/workflow "$proj/build/lk"
  check "guard-message-parents: it cannot remove the directory by a link to it" 2 "$why" bash_call "$proj" 'rm -r lk'
  check "guard-message-parents: it cannot remove a worktree's directory by a link to it" 2 "$why" bash_call "$proj" 'rm -r build/lk'

  check "guard-message-parents: it still writes the body next to the message" 0 '^$' bash_call $w 'echo x > build/workflow/c/body.md'
  check "guard-message-parents: it still writes the title of a worktree" 0 '^$' cguard $w Write '{"file_path":"/w/tmp/.deliver-c/build/workflow/c/title","content":"x"}'
  check "guard-message-parents: it still makes a directory below the change's" 0 '^$' bash_call $w 'mkdir -p build/workflow/c/sub'
  check "guard-message-parents: it still removes a file of the change's directory" 0 '^$' bash_call $w 'rm build/workflow/c/body.md'
  check "guard-message-parents: it still writes a build directory elsewhere" 0 '^$' bash_call $w 'mkdir -p docs/build/workflow/c'
  check "guard-message-parents: it still writes a directory named build in a worktree's tools" 0 '^$' bash_call $w 'mkdir -p tmp/.deliver-c/tools/build'
}

group_guard_tmp_ancestor() {
  w=/w
  why="the directory of a worktree or tmp, the ancestor of the merger's message file"
  for d in tmp tmp/.deliver-c; do
    check "guard-tmp-ancestor: it cannot remove $d" 2 "$why" bash_call $w "rm -r $d"
    check "guard-tmp-ancestor: it cannot move $d away" 2 "$why" bash_call $w "mv $d x"
    check "guard-tmp-ancestor: it cannot move a directory onto $d" 2 "$why" bash_call $w "mv other $d"
    check "guard-tmp-ancestor: it cannot redirect into $d" 2 "$why" bash_call $w "echo x > $d"
    check "guard-tmp-ancestor: it cannot write $d with the Write tool" 2 "$why" cguard $w Write "{\"file_path\":\"/w/$d\",\"content\":\"x\"}"
    check "guard-tmp-ancestor: it cannot make $d" 2 "$why" bash_call $w "mkdir -p $d"
  done
  check "guard-tmp-ancestor: it cannot remove the directory by a path with a trailing slash" 2 "$why" bash_call $w 'rm -r tmp/.deliver-c/'
  check "guard-tmp-ancestor: it cannot remove the directory by a path with a step into itself" 2 "$why" bash_call $w 'rm -r tmp/./.deliver-c'
  check "guard-tmp-ancestor: it cannot remove tmp by a path with a step into itself" 2 "$why" bash_call $w 'rm -r ./tmp/'

  # a link whose real path is one of the directories
  mkdir -p "$proj/tmp/.deliver-c"
  ln -s tmp/.deliver-c "$proj/lw"
  ln -s tmp "$proj/lt"
  check "guard-tmp-ancestor: it cannot remove a worktree's directory by a link to it" 2 "$why" bash_call "$proj" 'rm -r lw'
  check "guard-tmp-ancestor: it cannot remove tmp by a link to it" 2 "$why" bash_call "$proj" 'rm -r lt'

  check "guard-tmp-ancestor: it still removes a worktree through git" 0 '^$' bash_call $w 'git worktree remove tmp/.deliver-c'
  check "guard-tmp-ancestor: it still writes a file of a worktree" 0 '^$' bash_call $w 'echo x > tmp/.deliver-c/notes.txt'
  check "guard-tmp-ancestor: it still makes a directory in a worktree" 0 '^$' bash_call $w 'mkdir -p tmp/.deliver-c/scratch'
  check "guard-tmp-ancestor: it still writes a file of tmp" 0 '^$' bash_call $w 'echo x > tmp/notes.txt'
  check "guard-tmp-ancestor: it still writes a directory named tmp elsewhere" 0 '^$' bash_call $w 'mkdir -p docs/tmp'
  check "guard-tmp-ancestor: it still writes a directory of tmp not named for a worktree" 0 '^$' bash_call $w 'mkdir -p tmp/scratch'

  w="$root/docs/workflow.md"
  check "guard-tmp-ancestor: workflow.md names the directory of a worktree and tmp among the refused writes" 0 '^ok$' has "$w" 'It refuses the same writes of the directory of a worktree tmp/.deliver-CHANGE and of tmp'
  check "guard-tmp-ancestor: workflow.md says a worktree goes only through git worktree remove" 0 '^ok$' has "$w" 'a worktree is removed only through `git worktree remove`, which stays allowed'
  check "guard-tmp-ancestor: the guard header names tmp" 0 '^ok$' has "$here/agent_guard.sh" 'nor tmp or tmp/.deliver-NAME'
}

# has FILE TEXT: FILE holds TEXT, a fixed string.
has() {
  grep -q -F -- "$2" "$1" && echo ok
}

group_guard_message_docs() {
  w="$root/docs/workflow.md"
  check "guard-message-docs: workflow.md still says the profile refuses every write of the message file" 0 '^ok$' has "$w" 'refuses every write of that message file'
  check "guard-message-docs: workflow.md names the parent directories the profile refuses" 0 '^ok$' has "$w" 'refuses every write of that message file and of its parent directories build/workflow/CHANGE, build/workflow, and the build directory of a worktree'
  check "guard-message-docs: workflow.md says why, the swap of the directory between the comparison and the read" 0 '^ok$' has "$w" 'so no removal and move of a directory can swap it in'
  check "guard-message-docs: the guard header names the parent directories" 0 '^ok$' has "$here/agent_guard.sh" 'nor build/workflow/NAME,'
}

# in_section FILE HEADING TEXT: the section of FILE under the heading (a
# line "## HEADING") holds TEXT, a fixed string.
in_section() {
  awk -v head="## $2" '$0 == head { on = 1; next } /^## / { on = 0 } on' "$1" | grep -q -F -- "$3" && echo ok
}

# after_line FILE LINE-PREFIX NEXT-PREFIX: the line of FILE that starts with
# NEXT-PREFIX follows directly the line that starts with LINE-PREFIX.
after_line() {
  awk -v a="$2" -v b="$3" 'index($0, a) == 1 { seen = NR } seen && NR == seen + 1 && index($0, b) == 1 { found = 1 } END { if (found) print "ok" }' "$1"
}

group_tasks_docs() {
  d="$root/docs/design.md"
  check "tasks-docs: design.md puts the background tasks rule after Messages and prompts" 0 '^ok$' after_line "$d" '- Messages and prompts.' '- Background tasks. Nothing in the chrome counts them.'
  check "tasks-docs: design.md names the failure notification and its label rule" 0 '^ok$' has "$d" 'A background task that fails raises one error notification, `<task> failed: <first line of the reason>` (`A background task failed: ...` when it has no label)'
  check "tasks-docs: design.md says it is raised once until :tasks is opened" 0 '^ok$' has "$d" 'once per task until `:tasks` is opened and never twice with the same text; it is kept in `:messages`'
  check "tasks-docs: design.md says a task that tells the user itself raises none" 0 '^ok$' has "$d" 'a task whose own surface already reports its failure (a plugin task, the container list) raises none'
  check "tasks-docs: design.md describes the :tasks listing" 0 '^ok$' has "$d" '`:tasks` lists the background work as a listing like `:messages`'
  check "tasks-docs: design.md says the idle work is never listed and nothing reads No background tasks" 0 '^ok$' has "$d" 'the editor'"'"'s idle work is never listed as running; an empty section is left out, and nothing at all reads `No background tasks` on the message row'
  check "tasks-docs: design.md says :tasks clear forgets the failures and the slowest step" 0 '^ok$' has "$d" '`:tasks clear` forgets the failures and the slowest step'
  a="$root/docs/architecture.md"
  check "tasks-docs: the AsyncPort row names take_failure, report, and clear_report" 0 '^ok$' has "$a" '`take_failure`, `report`, `clear_report`, `overrun`'
  check "tasks-docs: the Concurrency section has the bullet on the failure and the report" 0 '^ok$' in_section "$a" Concurrency '- review: a failed task is told once and counted nowhere in the chrome'
  check "tasks-docs: the Concurrency bullet says the report is built only on demand" 0 '^ok$' in_section "$a" Concurrency 'and `report` builds the listing of `:tasks` only when it is asked'
  c="$root/docs/compatibility.md"
  check "tasks-docs: compatibility.md has the :tasks row" 0 '^ok$' has "$c" '| `:tasks`, `:tasks clear` | Show the background tasks'
}

# lacks FILE TEXT: FILE holds no TEXT, a fixed string.
lacks() {
  grep -q -F -- "$2" "$1" || echo ok
}

# The controller keeps no tasks_opened: the handler of :tasks calls
# Notices#reopen_failures itself, so the two tests that simulated opening
# :tasks call it on the notices, and the change's design says no more that
# the controller's method stays.
group_controller_tasks_opened() {
  c="$root/carat/adapters/input_controller.rb"
  check "controller-tasks-opened: InputController holds no tasks_opened" 0 '^ok$' lacks "$c" 'def tasks_opened'
  for t in adapters_task_failure_notice adapters_task_failure_pertask; do
    check "controller-tasks-opened: test/$t.rb does not call the controller's tasks_opened" 0 '^ok$' lacks "$root/test/$t.rb" 'controller.tasks_opened'
    check "controller-tasks-opened: test/$t.rb reopens through the notices" 0 '^ok$' has "$root/test/$t.rb" 'notices.reopen_failures'
  done
  d=$(ls "$root/openspec/changes/deferred/design.md" "$root"/openspec/changes/archive/????-??-??-deferred/design.md 2>/dev/null | head -1)
  check "controller-tasks-opened: the design no longer says tasks_opened stays" 0 '^ok$' lacks "$d" 'InputController#tasks_opened` stays'
  check "controller-tasks-opened: the design says the handler calls reopen_failures" 0 '^ok$' has "$d" 'the handler calls `Notices#reopen_failures` itself'
}

# The :tasks test tells each task once until :tasks is opened (Notices#admit_failure?):
# its second failure before the opening belongs to the first task, so the
# once-per-task rule is what it tests, and the failure after the opening
# comes from that same task.
group_tasks_test_pertask() {
  t="$root/test/use_cases_ex_tasks.rb"
  check "tasks-test-pertask: the second failure belongs to the first task" 0 '^ok$' has "$t" 'fail_with("Format buffer failed: disk full")'
  check "tasks-test-pertask: no other task fails in the opening scenario" 0 '^ok$' lacks "$t" 'Index files failed'
}

# The Concurrency paragraph of docs/architecture.md still says the loop polls
# the language services and presents what is dirty (review round 1.4), the
# document keeps its byte budget, and the design names the trims that pay it.
group_concurrency_clause() {
  a="$root/docs/architecture.md"
  check "concurrency-clause: the paragraph says what MainLoop does each iteration" 0 '^ok$' has "$a" 'before it handles the ready keys or polls the language services and presents what is dirty'
  size=$(wc -c < "$a" | tr -d ' ')
  check "concurrency-clause: docs/architecture.md is within 30000 bytes ($size)" 0 '^ok$' sh -c "[ $size -le 30000 ] && echo ok"
  d=$(ls "$root/openspec/changes/deferred/design.md" "$root"/openspec/changes/archive/????-??-??-deferred/design.md 2>/dev/null | head -1)
  check "concurrency-clause: the design counts four shortened phrases" 0 '^ok$' has "$d" 'by shortening four phrases of rationale'
}

# The header comments of the fiber runner and its task keep the wrap of their
# neighbours: none past 83 columns (the widest neighbour), the task's past 80.
group_fiber_comments() {
  for f in fiber_task fiber_runner; do
    limit=83
    [ "$f" = fiber_task ] && limit=80
    wide=$(awk -v n="$limit" '/^ *#/ && length($0) > n { c++ } END { print c + 0 }' "$root/carat/drivers/$f.rb")
    check "fiber-comments: no comment of carat/drivers/$f.rb is wider than $limit columns ($wide are)" 0 '^ok$' sh -c "[ $wide -eq 0 ] && echo ok"
  done
}

groups=${*:-guard-message-parents guard-message-docs guard-tmp-ancestor tasks-docs controller-tasks-opened tasks-test-pertask concurrency-clause fiber-comments}
for g in $groups; do
  case $g in
    guard-message-parents) group_guard_message_parents ;;
    guard-message-docs) group_guard_message_docs ;;
    guard-tmp-ancestor) group_guard_tmp_ancestor ;;
    tasks-docs) group_tasks_docs ;;
    controller-tasks-opened) group_controller_tasks_opened ;;
    tasks-test-pertask) group_tasks_test_pertask ;;
    concurrency-clause) group_concurrency_clause ;;
    fiber-comments) group_fiber_comments ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   deferred: $g"
done

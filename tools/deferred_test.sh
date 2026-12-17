#!/bin/sh
# Tests the deferred change (sprint 20261203T220602Z): what tools/agent_guard.sh
# refuses of the directories above the merger's message file, and the lines of
# the docs the change edits. tools/tools_test.sh runs every group as a case.
# Usage: sh tools/deferred_test.sh [GROUP...]   with no group, every group runs;
# groups: guard-message-parents, guard-message-docs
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

groups=${*:-guard-message-parents guard-message-docs}
for g in $groups; do
  case $g in
    guard-message-parents) group_guard_message_parents ;;
    guard-message-docs) group_guard_message_docs ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   deferred: $g"
done

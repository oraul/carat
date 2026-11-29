#!/bin/sh
# Tests of tools/v2.sh and of the pure functions of
# .claude/workflows/deliver-v2.js, each group in a throwaway directory.
# Usage: sh tools/v2_test.sh [GROUP...]   with no group, every group runs;
# a group named that has no tests fails, so a task's test is red until
# its group exists.
set -u
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)
v2="$here/v2.sh"
wf="$root/.claude/workflows/deliver-v2.js"
work=$(mktemp -d "${TMPDIR:-/tmp}/v2test.XXXXXX") || exit 2
trap 'rm -rf "$work"' EXIT
total=0
passed=0

# expect NAME EXIT PATTERN COMMAND...: the command exits EXIT and its
# output matches the extended regular expression PATTERN.
expect() {
  name=$1 want=$2 pattern=$3
  shift 3
  total=$((total + 1))
  out=$("$@" 2>&1)
  got=$?
  if [ "$got" = "$want" ] && printf '%s\n' "$out" | grep -q -E -- "$pattern"; then
    passed=$((passed + 1))
    echo "ok   $name"
  else
    echo "FAIL $name (exit $got, wanted $want and /$pattern/)"
    printf '%s\n' "$out" | sed 's/^/  | /'
  fi
}

v2() { sh "$v2" "$@"; }

# sprint FILE: a valid sprint file of two tasks.
sprint() {
  cat > "$1" <<'EOF'
# Sprint 20261129T120000Z

Decisions: one delivery, no split; ceiling 10 starts

## Task 1: The parser drops a trailing comma

- Source: docs/backlog/carat/a.rb.md
- Heading: ### The parser drops a trailing comma
- Where: carat/a.rb:12
- Accepted when: test/a.rb row for a trailing comma fails before
- Entry: the whole entry text

## Task 2: Add the count command

- Source: docs/queue-feature.md
- Heading: count-command
- Where: carat/b.rb:3
- Accepted when: test/b.rb row for count fails before
- Entry: the whole item text
EOF
}

group_sprint_check() {
  sprint "$work/s.md"
  expect "sprint-check: a valid sprint file passes and counts its tasks" 0 '^sprint: ok, 2 tasks$' v2 sprint-check "$work/s.md"
  sed '1d' "$work/s.md" > "$work/notitle.md"
  expect "sprint-check: refuses a file with no title" 1 'refused: no "# Sprint TIMESTAMP" title' v2 sprint-check "$work/notitle.md"
  grep -v '^Decisions:' "$work/s.md" > "$work/nodec.md"
  expect "sprint-check: refuses a file with no Decisions line" 1 'refused: no "Decisions:" line' v2 sprint-check "$work/nodec.md"
  sed '/^## Task/,$d' "$work/s.md" > "$work/notask.md"
  expect "sprint-check: refuses a file with no task" 1 'refused: no "## Task N: TITLE" section' v2 sprint-check "$work/notask.md"
  awk '!(/^- Accepted when:/ && !seen++)' "$work/s.md" > "$work/nofield.md"
  expect "sprint-check: refuses a task missing a field, naming it" 1 'refused: task 1 has no "- Accepted when:" line' v2 sprint-check "$work/nofield.md"
  expect "sprint-check: refuses a missing file" 1 'refused: no sprint file' v2 sprint-check "$work/none.md"
}

group_open() {
  printf '# Tasks\n\n- [x] 1.1 done (test: a)\n- [ ] 1.2 open (test: b)\n  - [ ] not a task, indented\n- [ ] 2.1 open (test: c)\n' > "$work/tasks.md"
  expect "open: counts the open task lines" 0 '^2$' v2 open "$work/tasks.md"
  printf '# Tasks\n\n- [x] 1.1 done (test: a)\n' > "$work/done.md"
  expect "open: prints 0 when every task is done" 0 '^0$' v2 open "$work/done.md"
  expect "open: refuses a missing tasks file" 1 'refused: no tasks file' v2 open "$work/none.md"
}

for g in ${*:-sprint-check open}; do
  fn="group_$(printf '%s' "$g" | tr '-' '_')"
  before=$total
  if command -v "$fn" > /dev/null 2>&1; then
    "$fn"
  fi
  if [ "$total" -eq "$before" ]; then
    total=$((total + 1))
    echo "FAIL $g: no tests for this group"
  fi
done

echo "$passed/$total passed"
test "$passed" -eq "$total"

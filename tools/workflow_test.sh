#!/bin/sh
# Tests of tools/workflow.sh and of the pure functions of
# .claude/workflows/deliver.js, each group in a throwaway directory.
# Usage: sh tools/workflow_test.sh [GROUP...]   with no group, every group runs,
# in WORKFLOW_TEST_SHARDS (8) processes side by side;
# a group named that has no tests fails, so a task's test is red until
# its group exists.
set -u
# A stub toolchain's slots are no measure of the editor's: its compiles of the
# real roots are held by no row of tools/escape_budget.txt.
export ESCAPE_BUDGET=/dev/null
export CARAT_TOOLS_TEST=1
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)
wsh="$here/workflow.sh"
wf="$root/.claude/workflows/deliver.js"
work=$(mktemp -d "${TMPDIR:-/tmp}/workflow-test.XXXXXX") || exit 2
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

wsh() { sh "$wsh" "$@"; }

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

group_open() {
  printf '# Tasks\n\n- [x] 1.1 done (test: a)\n- [ ] 1.2 open (test: b)\n  - [ ] not a task, indented\n- [ ] 2.1 open (test: c)\n' > "$work/tasks.md"
  expect "open: counts the open task lines" 0 '^2 1$' wsh open "$work/tasks.md"
  printf '# Tasks\n\n- [x] 1.1 done (test: a)\n' > "$work/done.md"
  expect "open: prints 0 open when every task is done" 0 '^0 1$' wsh open "$work/done.md"
  expect "open: refuses a missing tasks file" 1 'refused: no tasks file' wsh open "$work/none.md"
}

git_q() { git -c user.name=Claude -c user.email=noreply@anthropic.com -c init.defaultBranch=main "$@"; }
commit_all() { git_q add -A && git_q commit -q -m "$1

Co-Authored-By: Claude <noreply@anthropic.com>"; }

# tdd_repo DIR: a repository whose tasks.md holds a confirmed task (1.1),
# a task with no red commit (1.2), a task whose test passes at its red
# commit (1.3), a grep-only task (1.5), an open task (1.6), and a
# duplicate (1.7, dup-of 1.1).
tdd_repo() {
  mkdir -p "$1" && cd "$1" && git_q init -q && echo base > README && commit_all "chore: base" && git_q tag base
  printf 'test -f a.txt\n' > check_a.sh && commit_all "test(t1-1): require a.txt"
  echo a > a.txt && commit_all "feat(t1-1): add a.txt"
  echo b > b.txt && printf 'test -f b.txt\n' > check_b.sh && commit_all "feat(t1-2): add b.txt and its check"
  echo c > c.txt && printf 'test -f c.txt\n' > check_c.sh && commit_all "test(t1-3): require c.txt"
  echo c2 >> c.txt && commit_all "fix(t1-3): extend c.txt"
  mkdir -p openspec/changes/c
  cat > openspec/changes/c/tasks.md <<'EOF2'
# Tasks

- [x] 1.1 add a.txt (test: sh check_a.sh)
- [x] 1.2 add b.txt (test: sh check_b.sh)
- [x] 1.3 add c.txt (test: sh check_c.sh)
- [x] 1.5 grep it (test: grep -q a a.txt)
- [ ] 1.6 not done (test: sh check_d.sh)
- [x] 1.7 same as 1.1 (dup-of: 1.1)
EOF2
  commit_all "docs: tasks"
  cd "$root"
}

group_tdd() {
  tdd_repo "$work/tdd"
  run_tdd() { (cd "$work/tdd" && BASE=base WORKFLOW_STATE="$work/tdd-state" sh "$wsh" tdd c); }
  expect "tdd: confirms a task whose test fails at its red commit and passes at its green one" 1 '^confirmed 1\.1$' run_tdd
  expect "tdd: refuses a task with no red commit before its green one" 1 '^refused 1\.2: no test\(t1-2\) commit before its fix$' run_tdd
  expect "tdd: refuses a task whose test passes at its red commit" 1 '^refused 1\.3: its test passes at its red commit' run_tdd
  expect "tdd: refuses a grep-only test" 1 '^refused 1\.5: a grep of the source is no test$' run_tdd
  expect "tdd: refuses an open task" 1 '^refused 1\.6: still open$' run_tdd
  expect "tdd: a duplicate stands on its original's confirmation" 1 '^confirmed 1\.7 \(dup-of 1\.1\)$' run_tdd
  expect "tdd: records the confirmed tasks for remove" 0 '^1\.1$' sh -c "cat '$work/tdd-state/confirmed'"
  expect "tdd: refuses a change with no tasks file" 1 'refused: no tasks.md for change nochange' sh -c "cd '$work/tdd' && BASE=base sh '$wsh' tdd nochange"
}

# tdd_red_repo DIR: a repository whose red commits fail by a missing file
# the test commit never added (1.1), on their own assertion even though
# its row names a missing file (1.2), and by a load error (1.3).
tdd_red_repo() {
  mkdir -p "$1" && cd "$1" && git_q init -q && echo base > README && commit_all "chore: base" && git_q tag base
  echo note > h_note.txt && commit_all "test(t1-1): note the hollow test"
  printf 'test -f h.txt\n' > check_h.sh && echo h > h.txt && commit_all "feat(t1-1): add the check and h.txt"
  printf 'echo "FAIL i: no such file i.txt"\ntest -f i.txt\n' > check_i.sh && commit_all "test(t1-2): require i.txt"
  echo i > i.txt && commit_all "feat(t1-2): add i.txt"
  printf 'test -f lib_j.sh || { echo "cannot load such file -- lib_j"; exit 1; }\n' > check_j.sh && commit_all "test(t1-3): require lib_j.sh"
  echo j > lib_j.sh && commit_all "feat(t1-3): add lib_j.sh"
  mkdir -p openspec/changes/c
  cat > openspec/changes/c/tasks.md <<'EOF2'
# Tasks

- [x] 1.1 hollow red (test: sh check_h.sh)
- [x] 1.2 real red (test: sh check_i.sh)
- [x] 1.3 load error red (test: sh check_j.sh)
EOF2
  commit_all "docs: tasks"
  cd "$root"
}

group_tdd_red() {
  tdd_red_repo "$work/tddred"
  run_red() { (cd "$work/tddred" && BASE=base WORKFLOW_STATE="$work/tddred-state" sh "$wsh" tdd c); }
  expect "tdd-red: refuses a task whose test fails at its red commit only on a file its test commit never added" 1 '^refused 1\.1: its test fails at its red commit only on a missing file or a load error$' run_red
  expect "tdd-red: confirms a task whose red fails on its own assertion, its row naming a missing file" 1 '^confirmed 1\.2$' run_red
  expect "tdd-red: confirms a task whose red fails to load a file its fix adds" 1 '^confirmed 1\.3$' run_red
}

# body FILE: a pull request body the gates accept.
body() {
  printf '%s\n' '## Summary' '' 'Adds a thing so users can do it. It was missing.' '' '---' '' '## Changes' '' '- Add the thing' '' '---' '' '## Testing' '' '- Run the tests, all pass' '- Run the security review of the committed diff, no findings' '' '---' '' '## Notes' '' 'None' > "$1"
}

group_pr() {
  mkdir -p "$work/pr/openspec/changes/archive/2026-11-29-c" "$work/pr-state"
  (cd "$work/pr" && git_q init -q && echo base > README && commit_all "chore: base")
  body "$work/pr-state/body.md"
  run_pr() { (cd "$work/pr" && BASE=HEAD WORKFLOW_STATE="$work/pr-state" sh "$wsh" pr c "$1"); }
  expect "pr: writes the title, a blank line, and the body to the archived change's pr.md" 0 '^pr: wrote openspec/changes/archive/2026-11-29-c/pr\.md$' run_pr "feat(tools): add the thing"
  expect "pr: pr.md starts with the title then a blank line" 0 '^feat\(tools\): add the thing$' sed -n 1p "$work/pr/openspec/changes/archive/2026-11-29-c/pr.md"
  expect "pr: pr.md holds the body after the blank line" 0 '^## Summary$' sed -n 3p "$work/pr/openspec/changes/archive/2026-11-29-c/pr.md"
  expect "pr: refuses a title that is not a conventional commit subject" 1 'refused: the title is not a conventional commit subject' run_pr "Add the thing"
  expect "pr: refuses a title over 72 characters" 1 'refused: the title is not a conventional commit subject' run_pr "feat(tools): add a thing whose description runs far beyond the seventy two characters"
  printf 'no sections\n' > "$work/pr-state/body.md"
  expect "pr: refuses a body the gates refuse, with their reasons" 1 'FAIL pr-body' run_pr "feat(tools): add the thing"
  body "$work/pr-state/body.md"
  expect "pr: refuses a change with no archive" 1 'refused: no single archived change for nochange' sh -c "cd '$work/pr' && WORKFLOW_STATE='$work/pr-state' sh '$wsh' pr nochange 'feat: x'"
}

group_message() {
  mkdir -p "$work/msg/openspec/changes/archive/2026-11-29-c"
  body "$work/msg-body.md"
  { printf 'feat(tools): add the thing\n\n'; cat "$work/msg-body.md"; printf '\n\n'; } > "$work/msg/openspec/changes/archive/2026-11-29-c/pr.md"
  run_msg() { (cd "$work/msg" && sh "$wsh" message c); }
  expect "message: the squash body starts with the body, not the title" 0 '^## Summary$' sh -c "cd '$work/msg' && sh '$wsh' message c | head -n 1"
  expect "message: the last line is exactly the co-author trailer" 0 '^Co-Authored-By: Claude <noreply@anthropic\.com>$' sh -c "cd '$work/msg' && sh '$wsh' message c | tail -n 1"
  expect "message: one blank line before the trailer" 0 '^None\|\|Co-Authored-By' sh -c "cd '$work/msg' && sh '$wsh' message c | tail -n 3 | tr '\n' '|'"
  expect "message: refuses a change with no pr.md" 1 'refused: no pr.md for nochange' sh -c "cd '$work/msg' && sh '$wsh' message nochange"
}

# JS_SHARED: the shell text and helpers the detached tdd and stage commands of
# deliver.js share, defined before whatever js names.
JS_SHARED="TRAILER GROUP_ALIVE RUN_DONE RUN_EXIT runEnded endGroup detachedStart"

# js NAMES EXPR: prints the JSON of EXPR evaluated after the named
# top-level functions and constants of deliver.js.
js() {
  [ -f "$wf" ] || { echo "no workflow file $wf"; return 1; }
  {
    for n in $1 $JS_SHARED; do
      awk -v n="$n" 'index($0, "function " n "(") == 1 { on = 1 }
        on { print; if ($0 == "}") exit; next }
        index($0, "const " n " = ") == 1 { print; exit }' "$wf"
    done
    printf 'console.log(JSON.stringify(%s))\n' "$2"
  } | node -
}

group_loop() {
  loop() { js "nextLoop" "nextLoop($1)"; }
  expect "loop: another contributor start while tasks are open" 0 '^"continue"$' loop "{ open: 3, closed: 2, starts: 1, ceiling: 10 }"
  expect "loop: done when no task is open" 0 '^"done"$' loop "{ open: 0, closed: 3, starts: 2, ceiling: 10 }"
  expect "loop: a stop on a start that closed none" 0 '^"stop-no-progress"$' loop "{ open: 3, closed: 0, starts: 2, ceiling: 10 }"
  expect "loop: a stop at the ceiling" 0 '^"stop-ceiling"$' loop "{ open: 1, closed: 1, starts: 10, ceiling: 10 }"
  expect "loop: the first start always runs" 0 '^"continue"$' loop "{ open: null, closed: 0, starts: 0, ceiling: 10 }"
}


group_runner() {
  runner() { js "runnerResult" "runnerResult($1)"; }
  expect "runner: the printed exit 0 decides, not the runner's own" 0 '"ok":true' runner "{ exit: 1, output: 'preflight check: ok\\nrun-exit=0' }"
  expect "runner: a nonzero exit is not ok" 0 '"ok":false.*"contradiction":false' runner "{ exit: 0, output: 'refused: x\\nrun-exit=1' }"
  expect "runner: exit 0 with a failure in the output is a contradiction" 0 '"ok":false.*"contradiction":true' runner "{ exit: 0, output: 'FAIL tools-test\\nrun-exit=0' }"
  expect "runner: an output without the printed exit fails closed" 0 '"ok":false' runner "{ exit: 0, output: 'ok' }"
  expect "runner: a make error with a printed exit 0 is a contradiction" 0 '"contradiction":true' runner "{ exit: 0, output: 'make: *** [x] Error 1\\nrun-exit=0' }"
  expect "runner: a missing result is not ok" 0 '"ok":false' runner "null"
}

group_wiring() {
  a='{"change":"c","branch":"chore/c"}'
  expect "wiring: the steps run in order on a sprint delivery" 0 '"labels":\["runner: worktree","runner: preflight","contributor: propose","runner: open","contributor: apply 1","runner: open","runner: head","runner: contributor clean","reviewer: review 1.1","runner: reviewer clean","contributor: archive","runner: head","runner: stages","runner: docs-lint start","runner: docs-lint wait 1","runner: gates start","runner: gates wait 1","runner: tdd start","runner: tdd wait 1","runner: outcome","runner: head","runner: merges","runner: contributor clean","reviewer: review 2.1","runner: reviewer clean","contributor: body","runner: head","runner: push","merger 1"\]' flow2 happy "$a"
  expect "wiring: a delivery that merges reports it" 0 '"merged: abc"' flow2 happy "$a"
  expect "wiring: a review loop that fixed findings is reviewed again before the push" 0 '"reviewer: review 1.1".*"runner: merges","runner: contributor clean","reviewer: review 2.1"' flow2 findings "$a"
  expect "wiring: a start that closes no task stops the run" 0 '"stopped":"a start closed no task \(3 open\)' flow2 stuck "$a"
  expect "wiring: missing args stop the run before any agent" 0 '"labels":\[\],.*"stopped":"invalid args' flow2 happy '{"change":"c"}'
  expect "wiring: a plan run starts the planner, not the contributor loop" 0 '"runner: preflight","planner","runner: head","runner: contributor clean","reviewer: review 1.1"' flow2 happy '{"change":"p","branch":"chore/p","plan":"plan the run_state backlog"}'
}

# front FILE KEY: the value of KEY in an agent file's frontmatter.
front() { awk -v k="$2" 'NR == 1 && $0 == "---" { on = 1; next } on && $0 == "---" { exit } on && index($0, k ": ") == 1 { print substr($0, length(k) + 3) }' "$1"; }

group_agents() {
  for a in planner contributor runner merger reviewer; do
    f="$root/.claude/agents/$a.md"
    expect "agents: $a exists and names itself" 0 "^$a\$" front "$f" name
    expect "agents: $a has a description and its tools" 0 '^ok$' sh -c "test -n \"$(front "$f" description)\" && test -n \"$(front "$f" tools)\" && echo ok"
    expect "agents: $a fits the docs lint's 8 KiB" 0 '^ok$' sh -c "test -f '$f' && test \$(wc -c < '$f') -le 8192 && echo ok"
    expect "agents: $a holds no URL" 0 '^ok$' sh -c "test -f '$f' && ! grep -q '://' '$f' && echo ok"
  done
  expect "agents: the runner can only run commands" 0 '^Bash$' front "$root/.claude/agents/runner.md" tools
  expect "agents: the contributor runs on a short tier alias at high effort" 0 '^tier high$' sh -c ". '$here/rules.sh'; grep -q -x -E \"\$MODEL_LINE_RE\" '$root/.claude/agents/contributor.md' && ! grep -q -x 'model: inherit' '$root/.claude/agents/contributor.md' && echo \"tier $(front "$root/.claude/agents/contributor.md" effort)\""
  expect "agents: the merger holds no GitHub tool of the retired server" 0 '^Bash, Read$' front "$root/.claude/agents/merger.md" tools
}

group_wait() {
  expect "wait: sleeps the seconds asked and says so" 0 '^waited 1s$' wsh wait 1
  expect "wait: refuses 0 seconds" 1 'refused: wait takes 1 to 540 seconds' wsh wait 0
  expect "wait: refuses more than 540 seconds" 1 'refused: wait takes 1 to 540 seconds' wsh wait 541
  expect "wait: refuses a word" 1 'refused: wait takes 1 to 540 seconds' wsh wait soon
}

group_docs() {
  doc="$root/docs/workflow.md"
  for c in plan-check open tdd outcome pr message preflight wait; do
    expect "docs: workflow.md describes tools/workflow.sh $c" 0 "^ok$" sh -c "test -f '$doc' && grep -q -F 'workflow.sh $c' '$doc' && echo ok"
  done
  for a in planner contributor runner merger; do
    expect "docs: workflow.md names the agent $a" 0 "^ok$" sh -c "test -f '$doc' && grep -q -F '$a' '$doc' && echo ok"
  done
  expect "docs: workflow.md gives the plan format" 0 "^ok$" sh -c "test -f '$doc' && grep -q -F '## Task N: TITLE' '$doc' && echo ok"
  expect "docs: workflow.md gives the tasks.md line format" 0 "^ok$" sh -c "test -f '$doc' && grep -q -F '[sprint N] (test: COMMAND)' '$doc' && echo ok"
  expect "docs: the example plan in workflow.md passes plan-check" 0 '^plan: ok, 1 tasks$' sh -c "test -f '$doc' && mkdir -p '$work/example/openspec/changes/ex' && awk '/^\`\`\`plan\$/ { on = 1; next } on && /^\`\`\`\$/ { exit } on' '$doc' > '$work/example/openspec/changes/ex/plan.md' && cd '$work/example' && sh '$wsh' plan-check ex"
  expect "docs: docs/sp""rints/ is absent, the plans live in their changes" 0 "^ok$" sh -c "test ! -e '$root/docs/sp""rints' && echo ok"
}

# tdd2_repo DIR: a task whose test reads stdin (1.1), one whose test fails
# at its fix (1.2), a split fix and a "!" subject (1.3), gone tasks, a
# cross-sprint duplicate, and a grep in a pipeline.
tdd2_repo() {
  mkdir -p "$1" && cd "$1" && git_q init -q && echo base > README && commit_all "chore: base" && git_q tag base
  printf 'test -f a.txt && cat > /dev/null\n' > check_a.sh && commit_all "test(t1-1): require a.txt"
  echo a > a.txt && commit_all "feat(t1-1): add a.txt"
  printf 'test -f b.txt\n' > check_b.sh && commit_all "test(t1-2): require b.txt"
  echo not-b > other.txt && commit_all "fix(t1-2): add the wrong file"
  printf 'test -f c1.txt && test -f c2.txt\n' > check_c.sh && commit_all "test(t1-3): require c1 and c2"
  echo c1 > c1.txt && commit_all "feat(t1-3)!: add c1.txt"
  echo c2 > c2.txt && commit_all "feat(t1-3): add c2.txt"
  mkdir -p openspec/changes/archive/2026-11-29-b-c openspec/changes/archive/2026-11-29-c
  printf '%s\n' '# Tasks' '' '- [x] 9.9 a wrong change (test: sh check_z.sh)' > openspec/changes/archive/2026-11-29-b-c/tasks.md
  cat > openspec/changes/archive/2026-11-29-c/tasks.md <<'EOF2'
# Tasks

- [x] 1.1 add a.txt [sprint 1] (test: sh check_a.sh)
- [x] 1.2 add b.txt [sprint 1] (test: sh check_b.sh)
- [x] 1.3 add c1 and c2 [sprint 2] (test: sh check_c.sh)
- [x] 1.4 the old helper is gone [sprint 2] (gone: grep -q helper README)
- [x] 1.5 a search that errors [sprint 2] (gone: grep -q helper no-such-file)
- [x] 1.6 a duplicate across sprint tasks [sprint 2] (dup-of: 1.1)
- [x] 1.7 a grep in a pipeline [sprint 2] (test: cat a.txt | grep -q a)
EOF2
  commit_all "docs: tasks"
  cd "$root"
}

group_tdd2() {
  tdd2_repo "$work/tdd2"
  run_tdd2() { (cd "$work/tdd2" && BASE=base WORKFLOW_STATE="$work/tdd2-state" sh "$wsh" tdd c "$@"); }
  expect "tdd2: a test that reads stdin does not swallow the tasks after it" 1 '^refused 1\.2: its test fails at its fix commit' run_tdd2
  expect "tdd2: one task is checked alone with tdd CHANGE ID" 0 '^confirmed 1\.1$' run_tdd2 1.1
  expect "tdd2: tdd CHANGE ID prints only that task" 0 '^1$' sh -c "cd '$work/tdd2' && BASE=base WORKFLOW_STATE='$work/tdd2-state' sh '$wsh' tdd c 1.1 | grep -c ."
  expect "tdd2: the archive is matched by its exact date prefix" 1 'confirmed 1\.1' run_tdd2
  expect "tdd2: the fix is the last commit of the scope, a ! subject included" 1 '^confirmed 1\.3$' run_tdd2
  expect "tdd2: a gone search that finds nothing (exit 1) is confirmed" 1 '^confirmed 1\.4 \(gone\)$' run_tdd2
  expect "tdd2: a gone search that errors is refused" 1 '^refused 1\.5: its search did not run cleanly \(exit 2\)$' run_tdd2
  expect "tdd2: a duplicate of another sprint task is refused" 1 '^refused 1\.6: a duplicate must serve the same sprint task as 1\.1$' run_tdd2
  expect "tdd2: a grep anywhere in a command is refused" 1 '^refused 1\.7: a grep of the source is no test$' run_tdd2
  expect "tdd2: the throwaway worktrees are removed" 0 '^none$' sh -c "cd '$work/tdd2' && test \$(git worktree list | wc -l) -eq 1 && echo none"
}

# tdd_shared_repo DIR: tasks sharing one command, as tasks do when their rows
# live in one test file. check_s.sh passes at the base: task 2.1 adds a row
# its fix satisfies (s1.txt), task 2.2, whose command is written with "./",
# adds another after 2.1's fix (s2.txt). check_t.sh already fails at the
# base, another task's pending row (t0.txt): tasks 2.3 and 2.4 share it, so
# their red commits fail by that row and not by their own. Task 2.5 names a
# command of its own that does not exist before its red commit.
tdd_shared_repo() {
  mkdir -p "$1" && cd "$1" && git_q init -q && echo base > README && printf 'true\n' > check_s.sh && printf 'test -f t0.txt\n' > check_t.sh && commit_all "chore: base" && git_q tag base
  printf 'test -f s1.txt\n' > check_s.sh && commit_all "test(t2-1): require s1.txt"
  echo s1 > s1.txt && commit_all "feat(t2-1): add s1.txt"
  printf 'test -f s1.txt && test -f s2.txt\n' > check_s.sh && commit_all "test(t2-2): require s2.txt"
  echo s2 > s2.txt && commit_all "feat(t2-2): add s2.txt"
  printf 'test -f t0.txt && test -f t3.txt\n' > check_t.sh && commit_all "test(t2-3): require t3.txt"
  echo t3 > t3.txt && commit_all "feat(t2-3): add t3.txt"
  printf 'test -f t0.txt && test -f t3.txt && test -f t4.txt\n' > check_t.sh && commit_all "test(t2-4): require t4.txt"
  echo t4 > t4.txt && commit_all "feat(t2-4): add t4.txt"
  printf 'test -f u.txt\n' > check_u.sh && commit_all "test(t2-5): require u.txt"
  echo u > u.txt && commit_all "feat(t2-5): add u.txt"
  mkdir -p openspec/changes/c
  cat > openspec/changes/c/tasks.md <<'EOF2'
# Tasks

- [x] 2.1 add s1 (test: sh check_s.sh)
- [x] 2.2 add s2 (test: sh ./check_s.sh)
- [x] 2.3 add t3 (test: sh check_t.sh)
- [x] 2.4 add t4 (test: sh check_t.sh)
- [x] 2.5 add u (test: sh check_u.sh)
EOF2
  commit_all "docs: tasks"
  cd "$root"
}

# A command several tasks name is confirmed when it also passes at the parent
# of each task's red commit, so the red fails by the task's own rows; a command
# one task names is checked as before.
group_tdd_shared() {
  tdd_shared_repo "$work/tdd-shared"
  run_shared() { (cd "$work/tdd-shared" && BASE=base WORKFLOW_STATE="$work/tdd-shared-state" sh "$wsh" tdd c "$@"); }
  expect "tdd-shared: a shared command that passes at its red commit's parent is confirmed" 1 '^confirmed 2\.1$' run_shared
  expect "tdd-shared: a shared command written with ./ is confirmed too" 1 '^confirmed 2\.2$' run_shared
  expect "tdd-shared: a shared command that already fails at its red commit's parent is refused" 1 '^refused 2\.3: its shared test fails at the parent of its red commit' run_shared
  expect "tdd-shared: the second task of a pending shared command is refused too" 1 '^refused 2\.4: its shared test fails at the parent of its red commit' run_shared
  expect "tdd-shared: a command only one task names is checked as before, its file absent at the parent" 1 '^confirmed 2\.5$' run_shared
  expect "tdd-shared: tdd CHANGE ID checks a shared task alone" 0 '^confirmed 2\.2$' run_shared 2.2
  expect "tdd-shared: the throwaway worktrees are removed" 0 '^none$' sh -c "cd '$work/tdd-shared' && test \$(git worktree list | wc -l) -eq 1 && echo none"
}

group_checks2() {
  mkdir -p "$work/c2/openspec/changes/archive/2026-11-29-c" "$work/c2-state"
  (cd "$work/c2" && git_q init -q && echo base > README && commit_all "chore: base")
  body "$work/c2-state/body.md"
  run_pr2() { (cd "$work/c2" && BASE=HEAD WORKFLOW_STATE="$work/c2-state" sh "$wsh" pr c "$1"); }
  nl='
'
  expect "checks2: pr refuses a title with a newline" 1 'refused: the title holds a line break' run_pr2 "feat: ok${nl}## Summary"
  expect "checks2: pr accepts a dot inside the title" 0 '^pr: wrote ' run_pr2 "docs: update README.md and the map"
}

group_open2() {
  printf '%s\n' '# Tasks' '' '- [x] 1.1 done (test: a)' '- [x] 1.2 done (test: b)' '- [ ] 1.3 open (test: c)' > "$work/t2.md"
  expect "open2: prints the open count, then the done count" 0 '^1 2$' wsh open "$work/t2.md"
}

group_stages() {
  st() {
    rm -rf "$work/st" && mkdir -p "$work/st" && cd "$work/st" && git_q init -q && echo base > README && commit_all "chore: base" && git_q tag base
    mkdir -p "$(dirname "$1")" && echo x > "$1" && commit_all "chore: touch $1"
    BASE=base sh "$wsh" stages
    status=$?
    cd "$root"
    return $status
  }
  expect "stages: a docs-only change runs the docs lint and the gates" 0 '^docs-lint gates$' st docs/notes.md
  expect "stages: a workflow change adds the tools tests" 0 '^docs-lint gates tools-test$' st .claude/workflows/x.js
  expect "stages: a tools change adds the tools tests" 0 '^docs-lint gates tools-test$' st tools/x.sh
  expect "stages: a test change builds too" 0 '^build docs-lint' st test/x.rb
  expect "stages: a Makefile change builds too" 0 '^build docs-lint' st Makefile
}

# flow2 SCENARIO ARGS: deliver.js with agent() stubbed; prints the
# labels of its starts, the commands it gave the runner, its prompts to
# the merger, and its result. The stubbed runner answers like the shell:
# its output ends with the "run-exit=N" line the command appends. happy:
# every step passes; findings: one code finding in round 1; liar: the
# runner claims exit 0 on a docs-lint whose shell line says 1; conflict:
# the first merge reports a conflict; stuck: a start closes no task;
# findings: the first review loop fixed findings in 2 rounds; late: the
# same in the review before the push; latefail: the same, and every verify
# after its fix fails; badhead: the head read is
# no commit id; stuckreview: findings left after the loop's 10 rounds;
# sidemerge:
# the conflict, and a merge whose second parent is not main's.
flow2() {
  [ -f "$wf" ] || { echo "no workflow file $wf"; return 1; }
  WG="$here/workflow_guard.sh" node - "$wf" "$1" "$2" <<'NODE'
const fs = require('fs'), os = require('os'), path = require('path'), cp = require('child_process')
const [file, scenarioArg, argsJson] = process.argv.slice(2)
// a scenario name ending in code runs the stage list of a code change (every compile stage and tools-test), the rest of the name being the scenario
const codeStages = /code$/.test(scenarioArg)
const scenario = scenarioArg.replace(/code$/, '')
const src = fs.readFileSync(file, 'utf8').replace(/^export const meta/m, 'const meta')
// the title a settled scenario's reviewer reports, and the tasks.md it stands on
const TITLE = 'Distinct settled finding title'
const settledTitle = { settledgeneric: 'review', settledone: 'x', settledpart: 'Distinct settled finding', settledcase: 'distinct  SETTLED finding Title', settledmid: 'Match each [review] task title exactly', settledgh: 'Name the gh api merge call as the merger alone', settledlong: `Long settled title ${'word '.repeat(1000)}` }[scenario] || TITLE
function settledTasks(sc) {
  const t = (box, id, title) => `- [${box}] ${id} ${title} [review] (test: sh t)\n`
  if (sc === 'settledbare') return '- [ ] 1.1 something else [sprint 1]\n'
  if (sc === 'settleddecided') return `## Decided by the user\n\n- ${TITLE}\n`
  if (sc === 'settledargs') return '- [ ] 1.1 something else [sprint 1]\n'
  if (sc === 'settledgone') return `- [x] 8.1 ${TITLE} [review] (gone: false)\n`
  if (sc === 'settleddupgone') return `- [x] 8.1 ${TITLE} [review] (dup-of: 8.2)\n- [x] 8.2 Another task [review] (gone: false)\n`
  if (sc === 'settleddupopen') return `- [x] 8.1 ${TITLE} [review] (dup-of: 8.2)\n- [ ] 8.2 Another task [review] (test: sh t)\n`
  if (sc === 'settleddupok') return `- [x] 8.1 ${TITLE} [review] (dup-of: 8.2)\n- [x] 8.2 Another task [review] (test: sh t)\n`
  if (sc === 'settledfinding') return `- [x] 8.2 Rewrite the thing (finding: ${TITLE}) [review] (test: sh t)\n`
  if (sc === 'settledopen') return t(' ', '8.1', TITLE)
  if (sc === 'settledmid') return t('x', '10.1', 'Match each [review] task title exactly')
  if (sc === 'settledgh') return t('x', '8.2', 'Name the gh api merge call as the merger alone')
  if (sc === 'settledbig') {
    let big = t('x', '8.1', TITLE)
    for (let i = 2; i < 40; i++) big += t('x', `8.${i}`, `A long task title number ${i} that fills the tasks file with words the runner output cap cuts ${'w'.repeat(100)}`)
    return big
  }
  return t('x', '8.1', TITLE) + t('x', '8.2', 'Another task')
}
const labels = [], commands = [], merger = [], reviewers = [], findings = [], bodies = []
const opens = /stuck$/.test(scenario) ? ['3 0', '3 0'] : ['2 0', '0 2']
let lastHead = null, headless = [], heads = 0, merges = 0, fixedLiar = false, lateSeen = false, mgFailed = false, dropped = 0, waits = 0, fellBack = 0, verifyFailed = 0, pushes = 0, gatesFailed = 0, buildFailed = 0
// asked: the prompts of the contributor starts that fix a step of the ship
const asked = []
// contribPrompts, plannerPrompts: the prompts of every contributor and planner start
const contribPrompts = [], plannerPrompts = []
// runnerPrompt: the prompt of the first runner start
let runnerPrompt = null
// the misses: a start of LABEL ends without StructuredOutput N times, and
// agent() throws as the workflow's does; missRetried names each start
// started again with the prompt of the start that missed
const misses = { agentmiss: ['contributor: propose', 1], agentmisstwice: ['contributor: apply 1', 2], agentmissstuck: ['contributor: apply 1', 2], reviewermissonce: ['reviewer: review 1.1', 1], reviewermiss: ['reviewer: review 1.1', 2], plannermiss: ['planner', 2], archivemiss: ['contributor: archive', 2], bodymiss: ['contributor: body', 2], mergermiss: ['merger 1', 2], runnermiss: ['runner: preflight', 2], runnermisstdd: ['runner: tdd wait 1', 2], runnermisspush: ['runner: push', 2], conflictmiss: ['runner: merge main', 2] }[scenario]
const missed = {}, missPrompt = {}, missRetried = []
// the other errors: a start of LABEL throws, every time, an error that is
// no missed StructuredOutput (an unknown agent type, an abort)
const throwsOther = { agentthrow: ['contributor: propose', 'unknown agent type: contributor'], reviewerthrow: ['reviewer: review 1.1', 'the run was aborted'] }[scenario]
async function agent(prompt, opts) {
  const label = opts.label || opts.agentType
  labels.push(label)
  if (missPrompt[label] !== undefined && missPrompt[label] === prompt) missRetried.push(label)
  if (misses && label === misses[0] && (missed[label] = (missed[label] || 0) + 1) <= misses[1]) {
    missPrompt[label] = prompt
    throw new Error(`${label} ended without calling StructuredOutput`)
  }
  if (throwsOther && label === throwsOther[0]) throw new Error(throwsOther[1])
  if (opts.agentType === 'contributor') contribPrompts.push(prompt)
  if (opts.agentType === 'planner') plannerPrompts.push(prompt)
  if (scenario === 'latefail' && label === 'contributor: findings 2.1') lateSeen = true
  if (/^contributor: (verify fix after|push fix)/.test(label)) asked.push(prompt)
  if (opts.agentType === 'runner') {
    if (runnerPrompt === null) runnerPrompt = prompt
    const m = prompt.match(/once:\n\n([^\n]*)/)
    let cmd = m ? m[1] : ''
    // bracefix: the runner drops the opening brace of the preflight's brace
    // form, then runs the fallback form the prompt gives, in the same start
    const fb = prompt.match(/form of it once, in the same way:\n\n([^\n]*)/)
    if (scenario === 'bracefix' && label === 'runner: preflight' && /^[{] /.test(cmd)) {
      if (!fb || !/^[(] .*; [)]; echo "run-exit=[$][?]"$/.test(fb[1])) return { exit: 2, output: "bash: -c: line 1: syntax error near unexpected token `}'" }
      fellBack++
      cmd = fb[1]
    }
    commands.push(cmd)
    let out = 'ok', code = 0
    // a runner that drops the run-exit line from an answer: the first open
    // count (dropopen), or the first two (dropopentwice)
    if (label === 'runner: open' && (scenario === 'dropopen' || scenario === 'dropopentwice') && dropped < (scenario === 'dropopen' ? 1 : 2)) { dropped++; return { exit: 0, output: opens[0] } }
    if (label === 'runner: open') out = opens.length > 1 ? opens.shift() : opens[0]
    if (label === 'runner: stages') out = codeStages ? 'build docs-lint dev-build test-build test-run bench-budget metrics tools-test gates' : scenario === 'stagesbuild' ? 'build docs-lint gates' : 'docs-lint gates'
    if (label === 'runner: ids') out = '1.1'
    if (label === 'runner: reviewer clean' && /^dirty/.test(scenario)) return { exit: 0, output: 'run-exit=1' }
    if (label === 'runner: contributor clean' && scenario === 'contribdirty') return { exit: 0, output: 'run-exit=1' }
    if (label === 'runner: settled') {
      // the real command, run on a fixture tasks.md, its output cut to the
      // last 4000 characters as the runner returns it
      const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'settled-'))
      fs.mkdirSync(`${dir}/tmp/.deliver-c/openspec/changes/c`, { recursive: true })
      fs.writeFileSync(`${dir}/tmp/.deliver-c/openspec/changes/c/tasks.md`, settledTasks(scenario))
      // the runner's own guard first: a command it refuses never runs
      const hook = JSON.stringify({ tool_name: 'Bash', tool_input: { command: cmd, description: 'd' } })
      const g = cp.spawnSync('sh', [process.env.WG, 'runner'], { input: hook, encoding: 'utf8' })
      if (g.status !== 0) { fs.rmSync(dir, { recursive: true, force: true }); return { exit: 0, output: String(g.stderr).slice(-4000) } }
      const r = cp.spawnSync('sh', ['-c', cmd], { cwd: dir, encoding: 'utf8' })
      fs.rmSync(dir, { recursive: true, force: true })
      const said = String(r.stdout + r.stderr).slice(-4000)
      // settleddrop: the first answer comes back without its run-exit line
      if (scenario === 'settleddrop' && dropped++ === 0) return { exit: 0, output: said.replace(/\nrun-exit=[0-9]+\s*$/, '') }
      return { exit: 0, output: said }
    }
    // braceerr: the runner drops the opening brace of every brace form
    // of the preflight, and bash answers with a syntax error
    if (scenario === 'braceerr' && label === 'runner: preflight' && /^[{] /.test(cmd)) return { exit: 2, output: "bash: -c: line 1: syntax error near unexpected token `}'" }
    if (label === 'runner: tdd start') return { exit: 0, output: 'started\nrun-exit=0' }
    // pushfail: the first push fails with FAIL lines, pushfailthrice every
    // push, pushfailbare the first with no FAIL line; conflictpushfail: the
    // first push after the merge of main fails with FAIL lines
    const pushFail = 'ok   origin\nFAIL docs: README.md is unchanged; update it or record why in the proposal\nrun-exit=1'
    if (/^runner: push( [0-9]+)?$/.test(label) && ((scenario === 'pushfail' && pushes++ === 0) || scenario === 'pushfailthrice')) return { exit: 0, output: pushFail }
    if (label === 'runner: push' && scenario === 'pushfailbare') return { exit: 0, output: 'error: failed to push\nrun-exit=1' }
    if (/^runner: push again/.test(label) && scenario === 'conflictpushfail' && pushes++ === 0) return { exit: 0, output: pushFail }
    // tddslow: the detached proof never finishes
    // tddrunning75, tddrunning1, tddrunningnone: the first wait (both of its
    // answers) says still running with exit 75, exit 1, or no run-exit line;
    // tdddropwait: the first wait's first answer drops its run-exit line
    if (/^runner: tdd wait/.test(label) && /^tdd(running|dropwait)/.test(scenario)) {
      waits++
      if (scenario === 'tdddropwait' && waits === 1) return { exit: 0, output: 'confirmed 1.1' }
      if (label === 'runner: tdd wait 1' && scenario !== 'tdddropwait') return { exit: 0, output: { tddrunning75: 'still running\nrun-exit=75', tddrunning1: 'still running\nrun-exit=1', tddrunningnone: 'still running' }[scenario] }
    }
    // stagerunning75, stagerunning1, stagerunningnone: the first wait of docs-lint (both of its
    // answers) says still running with exit 75, exit 1, or no run-exit line; stageslow: every wait does
    if (label === 'runner: docs-lint wait 1' && /^stagerunning/.test(scenario)) return { exit: 0, output: { stagerunning75: 'still running\nrun-exit=75', stagerunning1: 'still running\nrun-exit=1', stagerunningnone: 'still running' }[scenario] }
    if (label.indexOf('runner: docs-lint wait') === 0 && scenario === 'stageslow') return { exit: 0, output: 'still running\nrun-exit=75' }
    // stageceiling: a stage's wait ends it at the ceiling, as the wait command does
    if (scenario === 'stageceiling' && label === 'runner: docs-lint wait 1') return { exit: 0, output: 'tail line\nthe stage was still running at 801 s, over the ceiling of 800 s, and its group was ended\nrun-exit=1' }
    // stageemptyfail: a stage's wait fails with no output, as a wait at a moved head does
    if (scenario === 'stageemptyfail' && label === 'runner: docs-lint wait 1') return { exit: 0, output: 'run-exit=1' }
    // stage449, stage450, stage799, stage801: docs-lint passes in that many seconds; stageslowfail: it fails after 700
    if (/^stage[0-9]+$/.test(scenario) && label === 'runner: docs-lint wait 1') return { exit: 0, output: `stage-seconds=${scenario.slice(5)}\nrun-exit=0` }
    if (scenario === 'stageslowfail' && label === 'runner: docs-lint wait 1') return { exit: 0, output: 'boom\nstage-seconds=700\nrun-exit=1' }
    // stagefail: a stage's wait ends with its own exit 2 and some output
    if (scenario === 'stagefail' && label === 'runner: docs-lint wait 1') return { exit: 0, output: 'boom\nrun-exit=2' }
    if (scenario === 'tddslow' && /^runner: tdd wait/.test(label)) return { exit: 0, output: 'still running\nrun-exit=75' }
    if (scenario === 'tddrefuse' && /^runner: tdd/.test(label)) return { exit: 0, output: 'confirmed 1.1\nrefused 1.2: its test passes at its red commit abc123def456\nconfirmed 1.3\nrun-exit=1' }
    if (scenario === 'tddnoline' && /^runner: tdd/.test(label)) return { exit: 0, output: 'boom\nrun-exit=1' }
    // tddemptyfail: every wait fails with no output, as a wait at a moved
    // head does; stagesemptyfail: the stages step fails with no output
    if (scenario === 'tddemptyfail' && /^runner: tdd wait/.test(label)) return { exit: 0, output: 'run-exit=1' }
    if (scenario === 'stagesemptyfail' && label === 'runner: stages') return { exit: 0, output: 'run-exit=1' }
    if (/^runner: tdd/.test(label)) out = scenario === 'tddnone' ? 'nothing to prove' : 'confirmed 1.1'
    if (scenario === 'sidemerge' && label === 'runner: merges') return { exit: 0, output: 'run-exit=1' }
    // conflictmerged: the merger reports a conflict, the merge of main fails
    // with nothing to commit, and origin/main is already an ancestor of HEAD;
    // conflictreal: the same, but main is not an ancestor, a real conflict
    if (/^conflict(merged|real)$/.test(scenario) && label === 'runner: merge main') return { exit: 0, output: 'nothing to commit\nrun-exit=1' }
    if (scenario === 'conflictreal' && label === 'runner: main merged') return { exit: 0, output: 'run-exit=1' }
    if (scenario === 'mgfail' && label === 'runner: merge gates' && !mgFailed) { mgFailed = true; return { exit: 0, output: 'FAIL origin: x\nrun-exit=1' } }
    // noplan: the change has no plan.md, so the preflight refuses it
    if (scenario === 'noplan' && label === 'runner: preflight') return { exit: 0, output: 'refused: no plan.md for change c\nrun-exit=1' }
    if (label === 'runner: head') { out = scenario === 'badhead' ? 'x; touch y' : (heads++).toString(16).padStart(40, 'a'); lastHead = out }
    if (/^runner: (stages|docs-lint|gates|build|tdd|sprint-check|plan-check|outcome|push|merge gates|reviewer clean|contributor clean)/.test(label) && !cmd.includes(`: head ${lastHead} &&`)) headless.push(label)
    if (scenario === 'latefail' && label === 'runner: docs-lint wait 1' && lateSeen) return { exit: 0, output: 'FAIL budgets\nrun-exit=1' }
    // conflictverify, redverify: the first verify after the first merge
    // fails; conflictverifyfail, redverifyfail: every verify after it fails
    if (/^(conflict|red)verify/.test(scenario) && label === 'runner: docs-lint wait 1' && merges > 0 && (/fail$/.test(scenario) || verifyFailed++ === 0)) return { exit: 0, output: 'FAIL budgets\nrun-exit=1' }
    // gatesfail: the wait of gates, the stage after docs-lint, fails once;
    // gatesfailtwice: twice, so the pass that runs it first fails again;
    // gatesfailconflict: once, and the first merge reports a conflict
    if (/^gatesfail/.test(scenario) && label === 'runner: gates wait 1' && gatesFailed++ < (scenario === 'gatesfailtwice' ? 2 : 1)) return { exit: 0, output: 'FAIL gates x\nrun-exit=1' }
    // buildfail: the wait of build, the first stage of a code list, fails once
    if (scenario === 'buildfail' && label === 'runner: build wait 1' && buildFailed++ < 1) return { exit: 0, output: 'FAIL build x\nrun-exit=1' }
    if (scenario === 'liar' && label === 'runner: docs-lint wait 1' && !fixedLiar) { fixedLiar = true; return { exit: 0, output: 'FAIL budgets\nrun-exit=1' } }
    return { exit: code, output: /run-exit=/.test(cmd) ? `${out}\nrun-exit=${code}` : out }
  }
  if (opts.agentType === 'reviewer') {
    reviewers.push(prompt)
    const f = [{ severity: 'low', file: 'a.sh', title: 'x', detail: 'y' }]
    const g = [{ severity: 'high', file: 'b.sh', line: 3, title: 'z', detail: 'w' }]
    if (scenario === 'reviewerstop') return { status: 'stopped', security: [], code: [], question: 'cannot read the diff' }
    if (scenario === 'reviewernull') return null
    if (scenario === 'reviewerbad') return { status: 'done', code: [] }
    // settledpad: the reviewer settles one open finding, then 349 copies of
    // another title that no task settles either, so the runner's tail of 4000
    // characters cuts the missing line of the first
    if (scenario === 'settledpad') return { status: 'done', security: [], code: [], settled: ['Open finding that nobody settled'].concat(Array(349).fill('Padding title no task settles')).map((title) => ({ ...f[0], title, reason: 'closed as task 1.9' })) }
    if (/^settled/.test(scenario) || scenario === 'dirtysettled') return { status: 'done', security: [], code: [], settled: [{ ...f[0], title: settledTitle, reason: 'closed as task 1.9' }] }
    if (scenario === 'stuckreview') return { status: 'done', security: g, code: f }
    if ((scenario === 'findings' && label === 'reviewer: review 1.1') || ((scenario === 'late' || scenario === 'latefail') && label === 'reviewer: review 2.1')) return { status: 'done', security: g, code: f }
    return { status: 'done', security: [], code: [] }
  }
  if (/^contributor: findings /.test(label)) findings.push(prompt)
  if (opts.agentType === 'merger') {
    merger.push(prompt)
    if ((scenario === 'conflict' || scenario === 'gatesfailconflict' || scenario === 'sidemerge' || scenario === 'mgfail' || /^conflict(verify|push|miss|merged|real)/.test(scenario)) && merges++ === 0) return { status: 'conflict' }
    if (/^redverify/.test(scenario) && merges++ === 0) return { status: 'red', problem: 'CI: tools-test failed' }
    return { status: 'merged', sha: 'abc' }
  }
  if (label === 'contributor: body') bodies.push(prompt)
  if (label === 'contributor: body') return { title: 'feat(tools): add the thing', summary: 's' }
  return { status: 'done', summary: 'did it' }
}
const run = new Function('agent', 'log', 'phase', 'args', `return (async () => {${src}\n})()`)
// FLOW2_RESUME=1: the run is recorded, then resumed from that record the
// way the workflow resumes, each call replayed while its prompt and label
// equal the recorded call at its position, every call after the first
// change run live; FLOW2_RESUME=shift drops the fourth recorded call first
if (process.env.FLOW2_RESUME) {
  (async () => {
    const journal = []
    await run(async (p, o) => { const r = await agent(p, o); journal.push({ p, l: o.label, r }); return r }, () => {}, () => {}, JSON.parse(argsJson))
    if (process.env.FLOW2_RESUME === 'shift') journal.splice(3, 1)
    let i = 0, same = true, live = 0
    const r = await run(async (p, o) => {
      if (same && i < journal.length && journal[i].p === p && journal[i].l === o.label) return journal[i++].r
      same = false
      live++
      return agent(p, o)
    }, () => {}, () => {}, JSON.parse(argsJson))
    console.log(JSON.stringify({ recorded: journal.length, replayed: i, live, result: r }))
  })().catch((e) => { console.log('error: ' + e.message); process.exit(1) })
} else run(agent, () => {}, () => {}, JSON.parse(argsJson))
  .then((r) => console.log(JSON.stringify({ labels, commands, merger, reviewers, findings, result: r, headless, bodies, fellBack, missRetried, asked, runnerPrompt, contribPrompts, plannerPrompts })))
  .catch((e) => { console.log('error: ' + e.message); process.exit(1) })
NODE
}

group_wiring2() {
  a='{"change":"c","branch":"chore/c"}'
  expect "wiring2: verify runs each stage the diff needs, then the proof of every task in one detached tdd run" 0 '"runner: stages","runner: docs-lint start","runner: docs-lint wait 1","runner: gates start","runner: gates wait 1","runner: tdd start","runner: tdd wait 1"' flow2 happy "$a"
  expect "wiring2: commits after the reviews are reviewed again before the push" 0 '"reviewer: review 2.1","runner: reviewer clean","contributor: body","runner: head","runner: push","merger 1"' flow2 happy "$a"
  expect "wiring2: the worktree is hidden and holds links to the toolchain" 0 'tmp/\.deliver-c.*ln -s' flow2 happy "$a"
  expect "wiring2: every runner command ends by printing its exit code" 0 'run-exit=\$\?' flow2 happy "$a"
  expect "wiring2: the push runs the gates and pushes HEAD to the branch" 0 'gates\.sh static.*git push -q -u origin HEAD:refs/heads/chore/c' flow2 happy "$a"
  expect "wiring2: the merger is told the worktree" 0 'Worktree: tmp/\.deliver-c' flow2 happy "$a"
  expect "wiring2: a runner exit 0 whose shell line says 1 is a failure" 0 '"contributor: verify fix 1"' flow2 liar "$a"
  expect "wiring2: a merge of main is committed with the trailer" 0 'chore: merge main into the branch.*Co-Authored-By' flow2 conflict "$a"
  expect "wiring2: an invalid change name stops the run before any agent" 0 '"labels":\[\].*"stopped":"invalid args' flow2 happy '{"change":"x/../..","branch":"chore/c"}'
  expect "wiring2: an invalid branch stops the run before any agent" 0 '"labels":\[\].*"stopped":"invalid args' flow2 happy '{"change":"c","branch":"chore/c; touch x"}'
}

# guard PROFILE COMMAND: tools/workflow_guard.sh on a Bash call of COMMAND.
guard() {
  [ -f "$here/workflow_guard.sh" ] || { echo "no tools/workflow_guard.sh"; return 9; }
  printf '{"session_id":"s","tool_name":"Bash","tool_input":{"command":"%s","description":"d"}}' "$2" | sh "$here/workflow_guard.sh" "$1"
}
# hookline AGENT: the agent's hook command, unquoted.
hookline() { sed -n "s/^ *command: '\\(.*\\)'\$/\\1/p" "$root/.claude/agents/$1.md" | sed -n 1p; }

group_guard() {
  expect "guard: the runner runs the workflow's command" 0 '^$' guard runner '{ cd tmp/.deliver-c && make check-stage S=gates; }; echo \"run-exit=$?\"'
  expect "guard: the runner pushes HEAD to a branch" 0 '^$' guard runner '{ cd tmp/.deliver-c && git push -q -u origin HEAD:refs/heads/chore/c; }; echo \"run-exit=$?\"'
  expect "guard: the runner cannot push main" 2 'git push' guard runner '{ git push -q origin HEAD:refs/heads/main; }; echo \"run-exit=$?\"'
  expect "guard: the runner cannot fetch an address" 2 'curl' guard runner 'curl -s x'
  expect "guard: the merger waits" 0 '^$' guard merger 'sh .git/workflow/c/tools/workflow.sh wait 60'
  expect "guard: the merger reads the squash message" 0 '^$' guard merger 'cd tmp/.deliver-c && sh ../../.git/workflow/c/tools/workflow.sh message c'
  expect "guard: the merger reads origin's address" 0 '^$' guard merger 'git remote get-url origin'
  expect "guard: the merger cannot commit" 2 'git commit' guard merger 'git commit -q -m x'
  expect "guard: a command of several lines is refused" 2 'one line' guard runner 'git status\nrm -rf x'
  expect "guard: an unknown profile is refused" 2 'profile' guard nobody 'ls'
  for p in runner:runner merger:merger; do
    a=${p%%:*}
    expect "guard: $a's hook runs main's workflow guard with the ${p#*:} profile" 0 "workflow_guard ${p#*:} [|][|] exit 2\$" hookline "$a"
    expect "guard: $a's hook fetches main as the contributor's hook does" 0 '^same$' sh -c "a=\$(printf '%s' \"\$1\" | sed 's/show FETCH_HEAD:tools.*//'); b=\$(printf '%s' \"\$2\" | sed 's/show FETCH_HEAD:tools.*//'); test -n \"\$a\" && test \"\$a\" = \"\$b\" && echo same" _ "$(hookline "$a")" "$(hookline contributor)"
  done
}

# designmd ROOT: this change's design.md under ROOT, open or archived.
designmd() {
  for f in "$1"/openspec/changes/workflow-v2/design.md "$1"/openspec/changes/archive/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-workflow-v2/design.md; do
    [ -f "$f" ] && { echo "$f"; return 0; }
  done
  echo "$1/openspec/changes/workflow-v2/design.md"
}

# has FILE TEXT: prints ok when FILE holds TEXT.
has() { test -f "$1" && grep -q -F -e "$2" "$1" && echo ok; }

group_docs2() {
  doc="$root/docs/workflow.md"
  design=$(designmd "$root")
  expect "docs2: the design gives the workflow's args" 0 '^ok$' has "$design" '{ change, branch, sprint }'
  expect "docs2: the design claims no rerun the workflow does not make" 1 '^$' grep -F 'one rerun of that check' "$design"
  expect "docs2: the contributor may stop on a finding that weakens a gate" 0 '^ok$' has "$root/.claude/agents/contributor.md" 'weakens a gate'
  for t in 'tmp/.deliver-' 'workflow.sh stages' 'run-exit=' 'workflow_guard.sh' 'make check-stage S='; do
    expect "docs2: workflow.md describes $t" 0 '^ok$' has "$doc" "$t"
  done
}

# merge_project DIR: a project whose worktree tmp/.deliver-c holds an
# archived pr.md at its head; prints nothing.
merge_project() {
  git_q init -q "$1" && git_q -C "$1" commit -q --allow-empty -m init &&
    git_q -C "$1" worktree add -q -b chore/c "$1/tmp/.deliver-c" &&
    mkdir -p "$1/tmp/.deliver-c/openspec/changes/archive/2026-11-29-c" &&
    printf 'feat: x\n\n## Summary\n\nDoes x.\n' > "$1/tmp/.deliver-c/openspec/changes/archive/2026-11-29-c/pr.md" &&
    git_q -C "$1/tmp/.deliver-c" add -A && git_q -C "$1/tmp/.deliver-c" commit -q -m pr &&
    git_q -C "$1" remote add origin "https:/""/host.invalid/o/r.git" &&
    mkdir -p "$1/tmp/.deliver-c/build/workflow/c" &&
    (cd "$1/tmp/.deliver-c" && sh "$wsh" message c > build/workflow/c/message)
}
# mergebash DIR COMMAND: workflow_guard.sh's merger profile on a Bash call.
mergebash() {
  [ -f "$here/workflow_guard.sh" ] || { echo "no tools/workflow_guard.sh"; return 9; }
  printf '{"tool_name":"Bash","tool_input":{"command":"%s","description":"d"}}' "$2" |
    env CLAUDE_PROJECT_DIR="$1" sh "$here/workflow_guard.sh" merger
}
# MSGFILE: the message file the merge call reads, of the change c.
MSGFILE=tmp/.deliver-c/build/workflow/c/message
# mergecmd DIR OWNER NUMBER METHOD SHA TITLE FILE: the merger's gh api
# merge call, alone in its Bash call, in the repository OWNER/r.
mergecmd() {
  mergebash "$1" "gh api -X PUT repos/$2/r/pulls/$3/merge -f merge_method=$4 -f sha=$5 -f commit_title='$6' -F commit_message=@$7"
}
# mergecall DIR METHOD SHA [FILE]: the merge call of pull request 1.
mergecall() { mergecmd "$1" o 1 "$2" "$3" 'feat: x (#1)' "${4:-$MSGFILE}"; }
# matcher AGENT N: the agent's Nth hook matcher.
matcher() { sed -n 's/^ *- matcher: "\(.*\)"$/\1/p' "$root/.claude/agents/$1.md" | sed -n "$2p"; }

group_guard2() {
  expect "guard2: the runner refuses a push behind a git option" 2 'git push' guard runner 'git -c a=b push origin HEAD:refs/heads/main'
  expect "guard2: the runner refuses a push behind a long git option" 2 'git push' guard runner 'git --git-dir=.git push origin x'
  expect "guard2: the runner refuses the workflow's push with a second refspec" 2 'git push' guard runner '{ cd tmp/.deliver-c && git push -q -u origin HEAD:refs/heads/chore/c HEAD:refs/heads/main; }; echo \"run-exit=$?\"'
  expect "guard2: workflow_guard.sh has no reviewer profile, v1's read guard has" 2 'no such profile' guard reviewer 'ls'
  expect "guard2: workflow_guard.sh has no contributor profile, v1's guard has" 2 'no such profile' guard contributor 'ls'
  for a in contributor planner; do
    expect "guard2: $a's hook runs main's tools/agent_guard.sh contributor profile on every edit and MCP tool" 0 '^same$' sh -c 'case "$1" in *"agent_guard contributor || exit 2") ;; *) exit 1 ;; esac; test "$1" = "$2" && test "$3" = "$4" && echo same' _ "$(hookline "$a")" "$(hookline contributor)" "$(matcher "$a" 1)" 'Bash|Edit|Write|NotebookEdit|Skill|mcp__.*'
  done
  expect "guard2: the merger has one hook, on Bash, and no matcher of the retired GitHub tools" 0 '^$' matcher merger 2
  p="$work/merge-project"
  merge_project "$p"
  sha=$(git -C "$p/tmp/.deliver-c" rev-parse HEAD 2>/dev/null)
  expect "guard2: the merger squash-merges its head with the archived pr.md's message" 0 '^$' mergecall "$p" squash "$sha"
  expect "guard2: the merger cannot merge but by squash" 2 'squash' mergecall "$p" merge "$sha"
  expect "guard2: the merger cannot merge without the head it checked" 2 'the head it checked' mergecall "$p" squash ""
  expect "guard2: the merger cannot merge a head no workflow worktree holds" 2 'worktree' mergecall "$p" squash 0123456789012345678901234567890123456789
  printf '## Summary\n\nDoes x and more.\n\nCo-Authored-By: Claude <noreply@anthropic.com>\n' > "$p/tmp/.deliver-c/build/workflow/c/message"
  expect "guard2: the merger cannot edit the message" 2 'message' mergecall "$p" squash "$sha"
  (cd "$p/tmp/.deliver-c" && sh "$wsh" message c > build/workflow/c/message)
  expect "guard2: the merger reads the log" 0 '^$' guard merger 'git log --oneline -1'
  expect "guard2: the merger cannot write a diff to a file" 2 'not a command' guard merger 'git show --output=x HEAD'
  expect "guard2: the merger cannot chain a command after a read" 2 'not a command' guard merger 'git log -1 && touch x'
  expect "guard2: the merger waits with a timeout past the longest wait" 0 '^ok$' has "$root/.claude/agents/merger.md" 'Bash timeout of 600000 milliseconds'
}

# tdd3_repo DIR: task 1.1's test needs the toolchain the worktree links
# (tmp/.toolchain, untracked); task 2.1's line puts its proof before
# its sprint tag.
tdd3_repo() {
  mkdir -p "$1" && cd "$1" && git_q init -q && echo base > README && commit_all "chore: base" && git_q tag base
  printf 'tmp/\n' > .gitignore && mkdir -p tmp/.toolchain/bin && printf '#!/bin/sh\nexit 0\n' > tmp/.toolchain/bin/spin && chmod +x tmp/.toolchain/bin/spin
  printf 'test -x "$PREFIX/bin/spin" && test -f done.txt\n' > check_t.sh && commit_all "test(t1-1): require done.txt built by the toolchain"
  echo done > done.txt && commit_all "feat(t1-1): add done.txt"
  mkdir -p openspec/changes/archive/2026-11-29-c
  printf '%s\n' '# Tasks' '' '- [x] 1.1 built [sprint 1] (test: sh check_t.sh)' '- [x] 2.1 misplaced (test: sh check_u.sh) [sprint 1]' > openspec/changes/archive/2026-11-29-c/tasks.md
  commit_all "docs: tasks"
  cd "$root"
}

group_checks3() {
  tdd3_repo "$work/tdd3"
  run_tdd3() { (cd "$work/tdd3" && BASE=base WORKFLOW_STATE="$work/tdd3-state" sh "$wsh" tdd c "$@"); }
  expect "checks3: a test runs with the worktree's toolchain" 0 '^confirmed 1\.1$' run_tdd3 1.1
  expect "checks3: tdd refuses an id with no task line" 1 '^refused 7\.7: no task line with a proof$' run_tdd3 7.7
  expect "checks3: tdd refuses an id whose line it cannot read" 1 '^refused 2\.1: no task line with a proof$' run_tdd3 2.1
  expect "checks3: open counts a change's tasks by its name, archived" 0 '^0 2$' sh -c "cd '$work/tdd3' && sh '$wsh' open c"
  st3() {
    rm -rf "$work/st3" && mkdir -p "$work/st3" && cd "$work/st3" && git_q init -q && echo base > README && commit_all "chore: base" && git_q tag base
    mkdir -p carat && echo x > carat/x.rb && commit_all "chore: touch"
    BASE=base sh "$wsh" stages; status=$?; cd "$root"; return $status
  }
  expect "checks3: a carat change runs every fast stage, the tools tests included" 0 '^build docs-lint dev-build test-build test-run bench-budget metrics tools-test gates$' st3
  mkdir -p "$work/c3/openspec/changes/archive/2026-11-29-c" "$work/c3-state"
  (cd "$work/c3" && git_q init -q && echo base > README && commit_all "chore: base")
  body "$work/c3-state/body.md"
  printf '%s\n' 'feat(lsp): handle ssh paths' > "$work/c3-state/title"
  expect "checks3: pr reads the title from the state's title file" 0 '^feat\(lsp\): handle ssh paths$' sh -c "cd '$work/c3' && BASE=HEAD WORKFLOW_STATE='$work/c3-state' sh '$wsh' pr c > /dev/null && head -n 1 openspec/changes/archive/2026-11-29-c/pr.md"
}

group_wiring3() {
  a='{"change":"c","branch":"chore/c"}'
  expect "wiring3: Prepare copies main's tools out of the branch's reach" 0 'git archive FETCH_HEAD tools [|] tar -x -C \.git/workflow/c' flow2 happy "$a"
  expect "wiring3: the steps run that copy" 0 'sh \.\./\.\./\.git/workflow/c/tools/workflow\.sh tdd c > ' flow2 happy "$a"
  expect "wiring3: the tasks are counted by the change's name" 0 'workflow\.sh open c; [}]' flow2 happy "$a"
  expect "wiring3: a late review's fixes are verified again before the push" 0 '"contributor: findings 2.1".*"reviewer: review 2.2".*"runner: stages".*"contributor: body"' flow2 late "$a"
  expect "wiring3: pr needs a clean tree, reads the title file, and only pr.md is staged" 0 'git status --porcelain.*workflow\.sh pr c && git add openspec/changes/archive/[?]{4}-[?]{2}-[?]{2}-c/pr\.md && [{] git diff --cached' flow2 happy "$a"
  expect "wiring3: a later push gates pr.md again" 0 'workflow\.sh pr c && git diff --exit-code -- openspec/changes/archive/[?]{4}-[?]{2}-[?]{2}-c/pr\.md' flow2 conflict "$a"
  expect "wiring3: the merger prints the message with main's copy" 0 'cd tmp/\.deliver-c && sh \.\./\.\./\.git/workflow/c/tools/workflow\.sh message c' flow2 happy "$a"
}

# mergetitle DIR TITLE: the merger's merge call of pull request 7 for the
# head of tmp/.deliver-c with the right message file and commit title TITLE.
mergetitle() {
  sha=$(git -C "$1/tmp/.deliver-c" rev-parse HEAD)
  mergecmd "$1" o 7 squash "$sha" "$2" "$MSGFILE"
}

group_round3() {
  a='{"change":"c","branch":"chore/c"}'
  expect "round3: a late verify that keeps failing stops the run before the push" 0 '"contributor: verify fix late 3".*"stopped":"verify failed' flow2 latefail "$a"
  expect "round3: the push needs HEAD at the reviewed head" 0 'rev-parse HEAD[)]\\" = a{39}2 ' flow2 happy "$a"
  p="$work/merge3"
  merge_project "$p"
  expect "round3: the merger merges with pr.md's title and the number" 0 '^$' mergetitle "$p" 'feat: x (#7)'
  expect "round3: the merger cannot merge with another title" 2 'title' mergetitle "$p" 'feat: see elsewhere (#7)'
  expect "round3: the runner refuses an option before the workflow's push" 2 'git' guard runner '{ cd tmp/.deliver-c && git -c remote.origin.url=x push -q -u origin HEAD:refs/heads/chore/c; }; echo \"run-exit=$?\"'
}

group_docs3() {
  ag="$root/.claude/agents"
  expect "docs3: the planner is not told to run tools/workflow.sh, which its guard refuses" 1 '^$' grep -F 'Run `sh tools/workflow.sh' "$ag/planner.md"
  expect "docs3: the contributor's tests are make targets, which its guard runs" 1 '^$' grep -F 'a command of a tools test' "$ag/contributor.md"
  expect "docs3: the contributor leaves the title in the title file" 0 '^ok$' has "$ag/contributor.md" 'build/workflow/CHANGE/title'
  expect "docs3: a late finding goes to the change's tasks.md, archived or not" 0 '^ok$' has "$ag/contributor.md" 'archived or not'
  expect "docs3: no workflow agent names a checkout path" 1 '^$' grep -l -F '/home/user' "$ag/planner.md" "$ag/contributor.md" "$ag/runner.md" "$ag/merger.md"
  expect "docs3: the docs give pr without a title argument and open by change" 1 '^$' grep -n -F -e 'pr CHANGE TITLE' -e 'open TASKS' "$root/docs/workflow.md" "$(designmd "$root")"
}

group_round4() {
  a='{"change":"c","branch":"chore/c"}'
  p="$work/merge4"
  merge_project "$p"
  # an older change's pr.md committed at the head, as main's archive holds
  # many: only the worktree list keeps a planted tmp/.deliver-aaa from naming it
  mkdir -p "$p/tmp/.deliver-c/openspec/changes/archive/2026-01-01-aaa"
  printf 'feat: x\n\n## Summary\n\nPlanted.\n' > "$p/tmp/.deliver-c/openspec/changes/archive/2026-01-01-aaa/pr.md"
  git_q -C "$p/tmp/.deliver-c" add -A && git_q -C "$p/tmp/.deliver-c" commit -q -m "an older change"
  sha=$(git -C "$p/tmp/.deliver-c" rev-parse HEAD)
  mkdir -p "$p/tmp/.deliver-aaa"
  cp "$p/tmp/.deliver-c/.git" "$p/tmp/.deliver-aaa/.git"
  mkdir -p "$p/tmp/.deliver-aaa/build/workflow/aaa"
  printf '## Summary\n\nPlanted.\n\nCo-Authored-By: Claude <noreply@anthropic.com>\n' > "$p/tmp/.deliver-aaa/build/workflow/aaa/message"
  expect "round4: the merger cannot merge with a planted worktree's pr.md" 2 'message' mergecall "$p" squash "$sha" tmp/.deliver-aaa/build/workflow/aaa/message
  rm -rf "$p/tmp/.deliver-aaa"
  printf 'feat: x\n\n## Summary\n\nDoes y.\n' > "$p/tmp/.deliver-c/openspec/changes/archive/2026-11-29-c/pr.md"
  (cd "$p/tmp/.deliver-c" && sh "$wsh" message c > build/workflow/c/message)
  expect "round4: the merger cannot merge with an uncommitted edit of pr.md" 2 'message' mergecall "$p" squash "$sha"
  expect "round4: a head that is no commit id stops the run" 0 '"stopped":"[^"]*head' flow2 badhead "$a"
  expect "round4: after a merge of main the reviewers see the branch's own commits" 0 'git -C tmp/[.]deliver-c log --first-parent --no-merges a{39}[0-9]+[.][.]HEAD' flow2 conflict "$a"
  expect "round4: the first push runs again once its pr.md commit exists" 0 'rev-parse HEAD[)]\\" = a{39}2 [|][|] [{] test \\"[$][(]git rev-parse HEAD\^[)]\\" = a{39}2 .*[{] git diff --cached --quiet [|][|] git commit' flow2 happy "$a"
  expect "round4: the push after a conflict needs HEAD at the head reviewed after it" 0 'rev-parse HEAD[)]\\" = a{39}6 && [{] pf=' flow2 conflict "$a"
}

# narrowed SCENARIO ARGS: whether the run's last review prompt narrows
# the scope to the branch's own commits.
narrowed() { flow2 "$1" "$2" | node -e 'const j = JSON.parse(require("fs").readFileSync(0)); console.log(/first-parent/.test(j.reviewers[j.reviewers.length - 1]) ? "narrowed" : "whole")'; }

group_final() {
  a='{"change":"c","branch":"chore/c"}'
  expect "final: the re-review checks each merge brought in only main's commits" 0 'git rev-list --merges a{39}[0-9]+[.][.]HEAD.*git merge-base --is-ancestor' flow2 conflict "$a"
  expect "final: a merge of anything but main is reviewed whole" 0 '^whole$' narrowed sidemerge "$a"
  expect "final: verify leaves emptying the confirmed ids to the one tdd call" 0 '^0$' flow2count ': > build/workflow/c/confirmed' happy "$a"
  expect "final: sprint and plan together stop the run before any agent" 0 '"labels":\[\].*"stopped":"invalid args' flow2 happy '{"change":"c","branch":"chore/c","sprint":"docs/sp''rints/sprint.20261129T120000Z.md","plan":"p"}'
  expect "final: a branch the push would refuse stops the run before any agent" 0 '"labels":\[\].*"stopped":"invalid args' flow2 happy '{"change":"c","branch":"chore/a-"}'
  expect "final: the contributor is not told never to commit after the reviews" 1 '^$' grep -F 'never commit after the reviews' "$root/.claude/agents/contributor.md"
  expect "final: the contributor leaves only the body and the title uncommitted" 0 '^ok$' has "$root/.claude/agents/contributor.md" 'Do not commit the body or the title'
}

# mergeowner DIR OWNER: the merger's merge call of tmp/.deliver-c's head
# with everything right but the owner, OWNER.
mergeowner() {
  sha=$(git -C "$1/tmp/.deliver-c" rev-parse HEAD)
  mergecmd "$1" "$2" 1 squash "$sha" 'feat: x (#1)' "$MSGFILE"
}

group_round7() {
  mkdir -p "$work/arch/openspec/changes/archive/2026-11-29-workflow-v2" && : > "$work/arch/openspec/changes/archive/2026-11-29-workflow-v2/design.md"
  expect "round7: the tests find this change's design once it is archived" 0 '/archive/2026-11-29-workflow-v2/design\.md$' designmd "$work/arch"
  mkdir -p "$work/nl/openspec/changes/archive/2026-11-29-c" "$work/nl-state"
  (cd "$work/nl" && git_q init -q && echo base > README && commit_all "chore: base")
  body "$work/nl-state/body.md"
  printf '%s' "$(cat "$work/nl-state/body.md")" > "$work/nl-state/body2.md" && mv "$work/nl-state/body2.md" "$work/nl-state/body.md"
  printf '%s\n' 'feat: add the thing' > "$work/nl-state/title"
  expect "round7: a body without a final newline keeps the blank line before the trailer" 0 '^None\|\|Co-Authored-By: Claude <noreply@anthropic\.com>$' sh -c "cd '$work/nl' && BASE=HEAD WORKFLOW_STATE='$work/nl-state' sh '$wsh' pr c > /dev/null && sh '$wsh' message c | tail -n 3 | tr '\n' '|' | sed 's/|\$//'"
  st7() {
    rm -rf "$work/st7" && mkdir -p "$work/st7" && cd "$work/st7" && git_q init -q && echo base > README && commit_all "chore: base" && git_q tag base
    mkdir -p "$(dirname "$1")" && echo x > "$1" && commit_all "chore: touch"
    BASE=base sh "$wsh" stages; status=$?; cd "$root"; return $status
  }
  expect "round7: a code map change builds, since the lint test reads it" 0 '^build docs-lint' st7 docs/codebase-map.md
  expect "round7: a compatibility table change builds, since a test compares it" 0 '^build docs-lint' st7 docs/compatibility.md
  expect "round7: a CLAUDE.md change runs the tools tests and builds nothing" 0 '^docs-lint gates tools-test$' st7 CLAUDE.md
  expect "round7: a CI file change runs the tools tests" 0 '^docs-lint gates tools-test$' st7 .github/workflows/x.yml
  p="$work/merge7"
  merge_project "$p"
  expect "round7: the merger merges in origin's repository" 0 '^$' mergeowner "$p" o
  expect "round7: the merger cannot merge in another repository" 2 'repository' mergeowner "$p" x
}

group_round8() {
  a='{"change":"c","branch":"chore/c"}'
  expect "round8: the re-review is narrowed only while the reviewed head is an ancestor of HEAD" 0 'git merge-base --is-ancestor a{39}[0-9]+ HEAD && bad=0; for m in' flow2 conflict "$a"
}

group_review2() {
  a='{"change":"c","branch":"chore/c"}'
  expect "review2: each round is one reviewer start, after the head is read" 0 '"runner: head","runner: contributor clean","reviewer: review 1.1","runner: reviewer clean","contributor: archive"' flow2 happy "$a"
}


group_review3() {
  a='{"change":"c","branch":"chore/c"}'
  expect "review3: findings left after the loop stop the run before the archive" 0 '"reviewer: review 1.10"[^]]*\].*"stopped":"findings left after 10 review rounds' flow2 stuckreview "$a"
  expect "review3: a loop that fixed findings reads the new head before the next round" 0 '"runner: head","runner: contributor clean","reviewer: review 1.1","runner: reviewer clean","contributor: findings 1.1","runner: open","runner: head","runner: contributor clean","reviewer: review 1.2","runner: reviewer clean","contributor: archive"' flow2 findings "$a"
}

group_merge_agent() {
  m="$root/.claude/agents/merger.md"
  a='{"change":"c","branch":"chore/c"}'
  expect "merge-agent: the merger's tools hold no mcp__github__ tool" 0 '^Bash, Read$' front "$m" tools
  expect "merge-agent: the merger file names no mcp__github__ tool, in its tools or its hooks" 1 '^$' grep -F 'mcp__github__' "$m"
  expect "merge-agent: the merger has one hook matcher, Bash" 0 '^Bash$' matcher merger 1
  expect "merge-agent: the merger has no second hook matcher" 0 '^$' matcher merger 2
  expect "merge-agent: step 6 writes the message to a file in an earlier call" 0 '^ok$' has "$m" 'in an earlier call'
  expect "merge-agent: step 6 merges in its own Bash call" 0 '^ok$' has "$m" 'in its own Bash call'
  expect "merge-agent: step 6 gives the one gh api merge call" 0 '^ok$' has "$m" 'gh api -X PUT repos/OWNER/NAME/pulls/NUMBER/merge -f merge_method=squash -f sha=SHA -f commit_title='
  expect "merge-agent: step 6 reads the message from the file" 0 '^ok$' has "$m" '-F commit_message=@'
  expect "merge-agent: the merger prompt writes the message to a file in one call" 0 'workflow\.sh message c > build/workflow/c/message' flow2 happy "$a"
  expect "merge-agent: the merger prompt merges in a later call holding only the gh api call" 0 'gh api -X PUT repos/OWNER/NAME/pulls/NUMBER/merge -f merge_method=squash -f sha=SHA -f commit_title=.*-F commit_message=@tmp/\.deliver-c/build/workflow/c/message' flow2 happy "$a"
}

group_merge_guard() {
  p="$work/merge-guard"
  merge_project "$p"
  sha=$(git -C "$p/tmp/.deliver-c" rev-parse HEAD 2>/dev/null)
  call="gh api -X PUT repos/o/r/pulls/1/merge -f merge_method=squash -f sha=$sha -f commit_title='feat: x (#1)' -F commit_message=@$MSGFILE"
  writecall='cd tmp/.deliver-c && sh ../../.git/workflow/c/tools/workflow.sh message c > build/workflow/c/message'
  expect "merge-guard: the merger's gh api squash merge, alone, passes" 0 '^$' mergebash "$p" "$call"
  expect "merge-guard: the merger cannot chain the merge after a cd" 2 'not a command|merge call' mergebash "$p" "cd tmp/.deliver-c && $call"
  expect "merge-guard: the merger cannot redirect the merge call" 2 'not a command|merge call' mergebash "$p" "$call > out.txt"
  expect "merge-guard: the merger cannot chain another command after the merge call" 2 'not a command|merge call' mergebash "$p" "$call && touch x"
  expect "merge-guard: the merger cannot merge by another method" 2 'squash' mergecall "$p" rebase "$sha"
  expect "merge-guard: the merger cannot put another verb on the merge call" 2 'not a command|merge call' mergebash "$p" "$(printf '%s' "$call" | sed 's/-X PUT/-X POST/')"
  expect "merge-guard: the merger cannot merge in another repository" 2 'repository' mergeowner "$p" x
  expect "merge-guard: the merger cannot merge a sha no listed workflow worktree holds" 2 'worktree' mergecall "$p" squash 0123456789012345678901234567890123456789
  expect "merge-guard: the merger cannot merge with another title" 2 'title' mergetitle "$p" 'feat: see elsewhere (#7)'
  expect "merge-guard: the merger cannot merge with a title holding a quote" 2 'title' mergetitle "$p" "feat: x' && touch y && echo '(#7)"
  expect "merge-guard: the merger cannot read the message from another file" 2 'message' mergecall "$p" squash "$sha" README
  expect "merge-guard: the retired merge tool call is refused" 2 'no command' sh -c "printf '{\"tool_name\":\"mcp__github__merge_pull_request\",\"tool_input\":{\"owner\":\"o\"}}' | CLAUDE_PROJECT_DIR='$p' sh '$here/workflow_guard.sh' merger"
  expect "merge-guard: the merger writes the message file of its change with the redirect call" 0 '^$' mergebash "$p" "$writecall"
  expect "merge-guard: the merger cannot redirect the message to another file" 2 'not a command' mergebash "$p" "$writecall.x"
  expect "merge-guard: the merger cannot redirect the message of another change into the file" 2 'not a command' mergebash "$p" 'cd tmp/.deliver-c && sh ../../.git/workflow/d/tools/workflow.sh message d > build/workflow/c/message'
  expect "merge-guard: the merger cannot chain a command after the redirect call" 2 'not a command' mergebash "$p" "$writecall && touch x"
  expect "merge-guard: the runner still cannot run gh api" 2 'gh' guard runner 'gh api -X PUT repos/o/r/pulls/1/merge'
}

group_merge_reads() {
  p="$work/merge-reads"
  merge_project "$p"
  sha=$(git -C "$p/tmp/.deliver-c" rev-parse HEAD 2>/dev/null)
  rd() { mergebash "$p" "gh api -X GET repos/$1"; }
  expect "merge-reads: the merger lists the open pull requests of a branch of origin's owner" 0 '^$' rd "o/r/pulls -f state=open -f head=o:chore/c"
  expect "merge-reads: the merger reads a pull request" 0 '^$' rd "o/r/pulls/12"
  expect "merge-reads: the merger reads the check runs of a head" 0 '^$' rd "o/r/commits/$sha/check-runs"
  expect "merge-reads: the merger reads a job's log" 0 '^$' rd "o/r/actions/jobs/123/logs"
  expect "merge-reads: the merger cannot read another repository" 2 'not a command' rd "x/r/pulls/12"
  expect "merge-reads: the merger cannot list the pull requests of a fork" 2 'not a command' rd "o/r/pulls -f state=open -f head=x:chore/c"
  expect "merge-reads: the merger cannot read any other path" 2 'not a command' rd "o/r/contents/README"
  expect "merge-reads: the merger cannot add a flag to a read" 2 'not a command' rd "o/r/pulls/12 --jq .title"
  expect "merge-reads: the merger cannot read a short head" 2 'not a command' rd "o/r/commits/abc/check-runs"
  expect "merge-reads: the merger cannot chain a command after a read" 2 'not a command' rd "o/r/pulls/12 && touch x"
  expect "merge-reads: the merger cannot redirect a read" 2 'not a command' rd "o/r/pulls/12 > out.txt"
  expect "merge-reads: the merger cannot post to a pull request" 2 'not a command|merge call' mergebash "$p" "gh api -X POST repos/o/r/pulls/12"
  expect "merge-reads: the merger cannot read without naming GET" 2 'not a command' mergebash "$p" "gh api repos/o/r/pulls/12"
  expect "merge-reads: the runner still cannot read with gh" 2 'gh' guard runner 'gh api -X GET repos/o/r/pulls/12'
}

group_merge_docs() {
  w="$root/docs/workflow.md"
  expect "merge-docs: workflow.md says the merger merges with one gh api call of its own" 0 '^ok$' has "$w" 'in a Bash call of its own, gh api -X PUT'
  expect "merge-docs: workflow.md says the message is written to a file in an earlier call" 0 '^ok$' has "$w" 'writes the squash message to build/workflow/CHANGE/message'
  expect "merge-docs: workflow.md says the guard admits that call alone and compares the file" 0 '^ok$' has "$w" 'admits that call alone'
  expect "merge-docs: workflow.md names no merge tool of the retired server" 1 '^$' grep -F 'mcp__github__' "$w"
}

group_merge_allow() {
  c="$root/.claude/settings.json"
  expect "merge-allow: settings.json allows the one gh api merge form of origin's repository" 0 '^ok$' has "$c" '"Bash(gh api -X PUT repos/oraul/carat/pulls/*/merge -f merge_method=squash -f sha=* -f commit_title=* -F commit_message=@tmp/.deliver-*/build/workflow/*/message)"'
  expect "merge-allow: settings.json keeps the deny of gh pr merge" 0 '^ok$' has "$c" '"Bash(gh pr merge:*)"'
  expect "merge-allow: settings.json holds the allow rule and the deny rule and no other Bash rule" 0 '^1$' sh -c "grep -c -F 'Bash(' '$c' | awk '{print \$1 - 1}'"
}

# flow2count PATTERN SCENARIO ARGS: how many lines of flow2's output match.
flow2count() { p=$1; shift; flow2 "$@" | grep -c -E -- "$p"; return 0; }

group_review_settled() {
  a='{"change":"c","branch":"chore/c"}'
  expect "review-settled: a review whose findings are all settled goes on to the archive and reports them as settled, none left" 0 '"contributor: archive".*review 1\.1: 0 finding\(s\) left, 1 finding\(s\) settled' flow2 settled "$a"
  expect "review-settled: a review whose findings are all settled does not stop the run" 0 '^0$' flow2count '"stopped":' settled "$a"
  expect "review-settled: the review prompt tells the start what goes in settled" 0 '"reviewers":\[.*in settled\. Follow' flow2 happy "$a"
  expect "review-settled: the REVIEWED schema holds the settled field" 0 '^ok$' has "$wf" "settled: { type: 'array', items: FINDING"
}

# flow2again PATTERN SCENARIO ARGS: how many times PATTERN occurs in flow2's output.
flow2again() { p=$1; shift; flow2 "$@" | grep -o -E -- "$p" | wc -l | tr -d ' '; return 0; }

group_resume_head() {
  a='{"change":"c","branch":"chore/c"}'
  expect "resume-head: in a delivery every tree-dependent runner command carries the head read just before it" 0 '"headless":\[\]' flow2 happy "$a"
  expect "resume-head: the same steps after a conflict's merge of main carry the new head" 0 '"headless":\[\]' flow2 conflict "$a"
  expect "resume-head: the same steps after a late review's fixes carry the new head" 0 '"headless":\[\]' flow2 late "$a"
  expect "resume-head: verify reads the head right after the archive, before its stages" 0 '"contributor: archive","runner: head","runner: stages"' flow2 happy "$a"
  expect "resume-head: the push reads the head right after the packaging start" 0 '"contributor: body","runner: head","runner: push"' flow2 happy "$a"
}

group_body_words() {
  a='{"change":"c","branch":"chore/c"}'
  c="$root/.claude/agents/contributor.md"
  expect "body-words: the packaging prompt gives the exact words the Testing section names" 0 '"bodies":\[".*[Tt]esting section names, in these exact words, .{1,3}the security review.{1,3} and .{1,3}the code review' flow2 happy "$a"
  expect "body-words: the packaging prompt tells the start to run the pr-body gate on the body and fix it until it passes" 0 '"bodies":\[".*Before you return, run .*tools/gates\.sh pr-body [^ ]*body\.md.* on the body, and fix the body until it passes' flow2 happy "$a"
  expect "body-words: contributor.md gives the exact words the Testing section names" 0 '^ok$' has "$c" 'in these exact words, `the security review` and `the code review`'
  expect "body-words: contributor.md tells the start to run the pr-body gate before it returns" 0 '^ok$' has "$c" 'Before you return, run `BASE=origin/main sh tools/gates.sh pr-body build/workflow/CHANGE/body.md` on the body, and fix the body until it passes'
}

group_verify_tdd() {
  a='{"change":"c","branch":"chore/c"}'
  expect "verify-tdd: verify starts one detached tdd run for the proof of every done task" 0 '^1$' flow2again '"runner: tdd start"' happy "$a"
  expect "verify-tdd: the run is started after the stages and waited on before the outcome" 0 '"runner: stages","runner: docs-lint start","runner: docs-lint wait 1","runner: gates start","runner: gates wait 1","runner: tdd start","runner: tdd wait 1","runner: outcome"' flow2 happy "$a"
  expect "verify-tdd: there is no ids call" 0 '^0$' flow2again '"runner: ids"' happy "$a"
  expect "verify-tdd: the call is workflow.sh tdd CHANGE alone, no task id" 0 'workflow\.sh tdd c > build/workflow/c/tdd-' flow2 happy "$a"
  expect "verify-tdd: a tdd output with no confirmed task is no proof" 0 'verify failed 3 times: no done task to prove' flow2 tddnone "$a"
}

group_verify_refusal() {
  a='{"change":"c","branch":"chore/c"}'
  expect "verify-refusal: a task tdd refuses fails verify with its own refusal line alone" 0 '"stopped":"verify failed 3 times: refused 1\.2: its test passes at its red commit abc123def456"' flow2 tddrefuse "$a"
  expect "verify-refusal: the confirmed lines of the other tasks are dropped" 0 '^0$' flow2count 'verify failed 3 times: [^"]*confirmed' tddrefuse "$a"
  expect "verify-refusal: a failing tdd that printed no refusal line fails verify with its output" 0 '"stopped":"verify failed 3 times: boom"' flow2 tddnoline "$a"
}

group_title_quote() {
  a='{"change":"c","branch":"chore/c"}'
  mkdir -p "$work/tq/openspec/changes/archive/2026-11-29-c" "$work/tq-state"
  (cd "$work/tq" && git_q init -q && echo base > README && commit_all "chore: base")
  body "$work/tq-state/body.md"
  run_tq() { (cd "$work/tq" && BASE=HEAD WORKFLOW_STATE="$work/tq-state" sh "$wsh" pr c "$1"); }
  expect "title-quote: pr refuses a title holding a single quote, which the merge call cannot carry" 1 'refused: the title holds a single quote' run_tq "fix(tools): drop the 'x' flag"
  expect "title-quote: pr still writes a title with no single quote" 0 '^pr: wrote ' run_tq "fix(tools): drop the x flag"
  expect "title-quote: the packaging prompt says the title holds no single quote" 0 '"bodies":\[".*conventional commit subject of at most 72 characters holding no single quote' flow2 happy "$a"
  expect "title-quote: contributor.md says the title holds no single quote" 0 '^ok$' has "$root/.claude/agents/contributor.md" 'a conventional commit subject of at most 72 characters holding no single quote'
}

group_put_refused() {
  call="gh api -X PUT repos/o/r/pulls/1/merge -f merge_method=squash -f sha=0123456789012345678901234567890123456789 -f commit_title='feat: x (#1)' -F commit_message=@$MSGFILE"
  other="gh api --method PUT repos/o/r/pulls/1/merge -f merge_method=merge"
  contributor_call() { printf '{"tool_name":"Bash","tool_input":{"command":"%s","description":"d"}}' "$1" | CLAUDE_PROJECT_DIR=/w sh "$here/agent_guard.sh" contributor; }
  expect "put-refused: the runner refuses the merge call and names it the merger's alone" 2 "the merger's alone" guard runner "$call"
  expect "put-refused: the runner refuses a merge by another method flag and names it the merger's alone" 2 "the merger's alone" guard runner "$other"
  expect "put-refused: the runner refuses the merge call chained after another command" 2 "the merger's alone" guard runner "true && $call"
  expect "put-refused: the contributor and planner profile refuses the merge call" 2 'gh is not a command' contributor_call "$call"
  expect "put-refused: the contributor and planner profile refuses a merge by another method flag" 2 'gh is not a command' contributor_call "$other"
}

group_settled_check() {
  a='{"change":"c","branch":"chore/c"}'
  c="$root/.claude/agents/contributor.md"
  expect "settled-check: a settled finding backed by a [review] task is read from tasks.md by one runner call, then the run goes on" 0 '"reviewer: review 1.1","runner: reviewer clean","runner: settled"' flow2 settled "$a"
  expect "settled-check: the call reads the [review] lines of the change and its archive" 0 'awk .*review.*openspec/changes/c/tasks\.md openspec/changes/archive/' flow2 settled "$a"
  expect "settled-check: a settled finding with a [review] task does not stop the run" 0 '^0$' flow2count '"stopped":' settled "$a"
  expect "settled-check: a settled finding with no task and no entry stops the run before the archive" 0 '"stopped":"settled finding\(s\) with no ticked \[review\] task proved by a test and no title in args\.decided: Distinct settled finding title' flow2 settledbare "$a"
  expect "settled-check: the archive is not reached for such a finding" 0 '^0$' flow2count '"contributor: archive"' settledbare "$a"
  expect "settled-check: a settled finding under Decided by the user of tasks.md alone stops the run, since the contributor writes that section" 0 '"stopped":"settled finding\(s\) with no ticked \[review\] task proved by a test and no title in args\.decided: Distinct settled finding title' flow2 settleddecided "$a"
  expect "settled-check: a review with no settled finding makes no settled call" 0 '^0$' flow2again '"runner: settled"' happy "$a"
  expect "settled-check: the findings prompt tells the contributor to write each finding's title in its task or finding text" 0 '"findings":\[".*[Ww]rite each finding.s title verbatim in the title of its task or in its [(]finding: [.][.][.][)] text' flow2 findings "$a"
  expect "settled-check: contributor.md tells the start to write each finding's title in its task or finding text" 0 '^ok$' has "$c" "Write each finding's title verbatim in the title of its task or in its \`(finding: ...)\` text"
}

group_settled_exact() {
  a='{"change":"c","branch":"chore/c"}'
  r="$root/.claude/agents/reviewer.md"
  w="$root/docs/workflow.md"
  expect "settled-exact: a settled title equal to a ticked [review] task's title does not stop the run" 0 '^0$' flow2count '"stopped":' settled "$a"
  expect "settled-exact: the same words in another case and spacing are equal" 0 '^0$' flow2count '"stopped":' settledcase "$a"
  expect "settled-exact: a title holding the [review] marker is read whole from the end of its line" 0 '^0$' flow2count '"stopped":' settledmid "$a"
  expect "settled-exact: a title equal to a task's (finding: ...) text does not stop the run" 0 '^0$' flow2count '"stopped":' settledfinding "$a"
  expect "settled-exact: a title the orchestrating session passes in args.decided does not stop the run" 0 '^0$' flow2count '"stopped":' settledargs '{"change":"c","branch":"chore/c","decided":["distinct SETTLED finding title"]}'
  expect "settled-exact: a title that is only part of a task's title stops the run" 0 '"stopped":"settled finding\(s\) with no ticked \[review\] task proved by a test and no title in args\.decided: Distinct settled finding"' flow2 settledpart "$a"
  expect "settled-exact: an unticked [review] task settles nothing" 0 '"stopped":"settled finding\(s\) with no ticked \[review\] task' flow2 settledopen "$a"
  expect "settled-exact: the bare word review settles nothing" 0 '"stopped":"settled finding\(s\) with no ticked \[review\] task proved by a test and no title in args\.decided: review"' flow2 settledgeneric "$a"
  expect "settled-exact: a title of one letter settles nothing" 0 '"stopped":"settled finding\(s\) with no ticked \[review\] task proved by a test and no title in args\.decided: x"' flow2 settledone "$a"
  expect "settled-exact: the archive is not reached for the bare word" 0 '^0$' flow2count '"contributor: archive"' settledgeneric "$a"
  expect "settled-exact: reviewer.md says the settled title is given word for word and in full" 0 '^ok$' has "$r" 'word for word and in full'
  expect "settled-exact: workflow.md says each settled finding is checked by an equal title" 0 '^ok$' has "$w" 'each checked against tasks.md by an equal title'
}

group_settled_runner() {
  a='{"change":"c","branch":"chore/c"}'
  expect "settled-runner: the settled command passes the runner's own guard and the run goes on" 0 '^0$' flow2count '"stopped":' settled "$a"
  expect "settled-runner: a title worded like a network tool (gh api) still passes the runner guard and settles" 0 '^0$' flow2count '"stopped":' settledgh "$a"
  expect "settled-runner: a correct settled title is found in a tasks.md whose entries overrun the runner's 4000-character output" 0 '^0$' flow2count '"stopped":' settledbig "$a"
  expect "settled-runner: a title not found still stops the run" 0 '"stopped":"settled finding\(s\) with no ticked \[review\] task proved by a test and no title in args\.decided: Distinct settled finding title' flow2 settledbare "$a"
  expect "settled-runner: each settled command holds the title as hexadecimal digits" 0 '^2$' flow2again "$(printf '%s' 'distinct settled finding title' | od -An -tx1 | tr -d ' \n')" settled "$a"
  expect "settled-runner: the command holds no title in the clear" 0 '^0$' flow2again '[Dd]istinct settled' settled "$a"
}

# rulematch CALL: prints match when CALL is matched by the gh api allow rule
# of .claude/settings.json, a * standing for any text.
rulematch() {
  rule=$(sed -n 's/^ *"Bash(\(gh api -X PUT[^"]*\))",\{0,1\}$/\1/p' "$root/.claude/settings.json")
  [ -n "$rule" ] || return 1
  re=$(printf '%s' "$rule" | sed -e 's/[][\.^$+?(){}|]/\\&/g' -e 's/\*/.*/g')
  printf '%s\n' "$1" | grep -q -x -E "$re" && echo match
}

# promptmatch ARGS SHA: the merge call of the merger prompt, its placeholders
# filled, run through rulematch.
promptmatch() {
  c=$(flow2 happy "$1" | sed -n 's/.*holding only `\(gh api[^`]*\)`.*/\1/p' | sed -e 's/OWNER/oraul/' -e 's/NAME/carat/' -e 's/NUMBER/42/g' -e "s/SHA/$2/" -e 's/TITLE/t/' | sed 1q)
  [ -n "$c" ] || return 1
  rulematch "$c"
}

group_allow_narrow() {
  a='{"change":"c","branch":"chore/c"}'
  m="$root/.claude/agents/merger.md"
  sha=$(printf '%040d' 7)
  call="gh api -X PUT repos/oraul/carat/pulls/42/merge -f merge_method=squash -f sha=$sha -f commit_title='t (#42)' -F commit_message=@tmp/.deliver-c/build/workflow/c/message"
  expect "allow-narrow: the allow rule names the squash method, the sha, the title, and the message file" 0 '^ok$' has "$root/.claude/settings.json" 'Bash(gh api -X PUT repos/oraul/carat/pulls/*/merge -f merge_method=squash -f sha=* -f commit_title=* -F commit_message=@tmp/.deliver-*/build/workflow/*/message)'
  expect "allow-narrow: the wide rule ending in merge * is gone" 1 '^$' grep -F 'merge *)' "$root/.claude/settings.json"
  expect "allow-narrow: the rule matches the merger's call" 0 '^match$' rulematch "$call"
  expect "allow-narrow: the rule does not match a merge or a rebase method" 1 '^$' rulematch "gh api -X PUT repos/oraul/carat/pulls/42/merge -f merge_method=merge -f sha=$sha -f commit_title='t (#42)' -F commit_message=@tmp/.deliver-c/build/workflow/c/message"
  expect "allow-narrow: the rule does not match a call with no sha" 1 '^$' rulematch "gh api -X PUT repos/oraul/carat/pulls/42/merge -f merge_method=squash -f commit_title='t (#42)' -F commit_message=@tmp/.deliver-c/build/workflow/c/message"
  expect "allow-narrow: the rule does not match a message read from another file" 1 '^$' rulematch "gh api -X PUT repos/oraul/carat/pulls/42/merge -f merge_method=squash -f sha=$sha -f commit_title='t (#42)' -F commit_message=@/etc/passwd"
  expect "allow-narrow: the rule does not match another repository" 1 '^$' rulematch "gh api -X PUT repos/other/carat/pulls/42/merge -f merge_method=squash -f sha=$sha -f commit_title='t (#42)' -F commit_message=@tmp/.deliver-c/build/workflow/c/message"
  expect "allow-narrow: the rule does not match a call with a word after the message file" 1 '^$' rulematch "$call; rm -rf x"
  expect "allow-narrow: the merger prompt's merge call, its placeholders filled, matches the rule" 0 '^match$' promptmatch "$a" "$sha"
  expect "allow-narrow: the merger prompt merges from the main checkout, the message path relative to it" 0 'from the main checkout.*-F commit_message=@tmp/\.deliver-c/build/workflow/c/message' flow2 happy "$a"
  expect "allow-narrow: merger.md merges from the main checkout with the message path relative to it" 0 '^ok$' has "$m" 'from the main checkout'
  expect "allow-narrow: merger.md names the message file by its relative path" 0 '^ok$' has "$m" '-F commit_message=@tmp/.deliver-CHANGE/build/workflow/CHANGE/message'
}

group_settled_docs() {
  c="$root/.claude/agents/contributor.md"
  r="$root/.claude/agents/reviewer.md"
  expect "settled-docs: contributor.md names the settled findings" 0 '^ok$' has "$c" 'settled'
  expect "settled-docs: contributor.md settles a finding by a ticked [review] task with a test proof" 0 '^ok$' has "$c" 'ticked `[review]` task with a test proof'
  expect "settled-docs: contributor.md settles a finding under Decided by the user" 0 '^ok$' has "$c" '## Decided by the user'
  expect "settled-docs: reviewer.md names settled" 0 '^ok$' has "$r" 'settled'
  expect "settled-docs: reviewer.md settles a finding under Decided by the user" 0 '^ok$' has "$r" '## Decided by the user'
}

group_settled_docs_kept() {
  expect "settled-docs-kept: settled-docs runs by default" 0 '^1$' sh -c "printf '%s\n' \$(sed -n 's/^for g in \\\${\\*:-\\(.*\\)}; do\$/\\1/p' '$here/workflow_test.sh') | grep -c -x settled-docs; true"
  expect "settled-docs-kept: the settled-docs group passes at the head" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" settled-docs
}

# tdd_file_repo DIR: reds that fail on the test file their own command names
# and the fix adds (2.1, 2.3), to load a library the fix adds (2.2), and on a
# missing data file the command does not name (2.4).
tdd_file_repo() {
  mkdir -p "$1" && cd "$1" && git_q init -q && echo base > README && commit_all "chore: base" && git_q tag base
  echo n > n1.txt && commit_all "test(t2-1): note the test file"
  printf 'test -f a.txt\n' > check_a.sh && echo a > a.txt && commit_all "feat(t2-1): add the check and a.txt"
  printf 'test -f lib_b.sh || { echo "cannot load such file -- lib_b"; exit 1; }\n' > check_b.sh && commit_all "test(t2-2): require lib_b.sh"
  echo b > lib_b.sh && commit_all "feat(t2-2): add lib_b.sh"
  printf 'sh "$1"\n' > run_c.sh && echo n > n3.txt && commit_all "test(t2-3): note the runner script"
  printf 'test -f c.txt\n' > check_c.sh && echo c > c.txt && commit_all "feat(t2-3): add the check and c.txt"
  printf 'test -f d.txt || { echo "no such file d.txt"; exit 1; }\n' > check_d.sh && commit_all "test(t2-4): require d.txt"
  echo d > d.txt && commit_all "feat(t2-4): add d.txt"
  mkdir -p openspec/changes/c
  cat > openspec/changes/c/tasks.md <<'EOF2'
# Tasks

- [x] 2.1 test file missing at red (test: sh check_a.sh)
- [x] 2.2 library the fix adds (test: sh check_b.sh)
- [x] 2.3 test file named as an argument and missing at red (test: sh run_c.sh check_c.sh)
- [x] 2.4 data file the command does not name (test: sh check_d.sh)
EOF2
  commit_all "docs: tasks"
  cd "$root"
}

group_tdd_red_file() {
  tdd_file_repo "$work/tddfile"
  run_file() { (cd "$work/tddfile" && BASE=base WORKFLOW_STATE="$work/tddfile-state" sh "$wsh" tdd c); }
  expect "tdd-red-file: refuses a red that fails because the test file its command names is not there yet" 1 '^refused 2\.1: its test fails at its red commit only on a missing file or a load error$' run_file
  expect "tdd-red-file: confirms a red that fails to load a library only the fix adds" 1 '^confirmed 2\.2$' run_file
  expect "tdd-red-file: refuses a red whose missing test file is a word of the command, not its first" 1 '^refused 2\.3: its test fails at its red commit only on a missing file or a load error$' run_file
  expect "tdd-red-file: confirms a red that fails on a missing file its command does not name" 1 '^confirmed 2\.4$' run_file
}

# tdd_path_repo DIR: reds whose Spinel diagnostic starts with the test file's
# own location, FILE:LINE:, and names a library only the fix adds (3.1) or the
# test file itself (3.2).
tdd_path_repo() {
  mkdir -p "$1" && cd "$1" && git_q init -q && echo base > README && commit_all "chore: base" && git_q tag base
  printf 'test -f lib_e.sh || { echo "spinel: check_e.sh:1: cannot load such file -- lib_e (strict)"; exit 1; }\n' > check_e.sh && commit_all "test(t3-1): require lib_e.sh"
  echo e > lib_e.sh && commit_all "feat(t3-1): add lib_e.sh"
  printf 'test -f f.txt || { echo "spinel: check_f.sh:1: cannot load such file -- ../check_f.sh (strict)"; exit 1; }\n' > check_f.sh && commit_all "test(t3-2): require f.txt"
  echo f > f.txt && commit_all "feat(t3-2): add f.txt"
  mkdir -p openspec/changes/c
  cat > openspec/changes/c/tasks.md <<'EOF2'
# Tasks

- [x] 3.1 library the fix adds, the location prefix naming the test file (test: sh check_e.sh)
- [x] 3.2 the missing path is the test file itself (test: sh check_f.sh)
EOF2
  commit_all "docs: tasks"
  cd "$root"
}

group_tdd_red_path() {
  tdd_path_repo "$work/tddpath"
  run_path() { (cd "$work/tddpath" && BASE=base WORKFLOW_STATE="$work/tddpath-state" sh "$wsh" tdd c); }
  expect "tdd-red-path: confirms a red whose diagnostic starts with the test file's location and names a library only the fix adds" 1 '^confirmed 3\.1$' run_path
  expect "tdd-red-path: refuses a red whose diagnostic names the test file itself as the missing path" 1 '^refused 3\.2: its test fails at its red commit only on a missing file or a load error$' run_path
}

# task_line ID: the line of task ID in the workflow-fixes tasks.md, open or archived.
task_line() {
  for f in "$root"/openspec/changes/workflow-fixes/tasks.md "$root"/openspec/changes/archive/????-??-??-workflow-fixes/tasks.md; do
    [ -f "$f" ] && grep -E "^- \[[ x]\] $1 " "$f" && return 0
  done
  return 1
}

# task_without ID WORDS: ok when task ID's line exists and lacks WORDS.
task_without() {
  line=$(task_line "$1") || return 1
  printf '%s\n' "$line" | grep -q -F -e "$2" && return 1
  echo ok
}

group_tasks_superseded() {
  expect "tasks-superseded: task 3.1 stands as a duplicate of 3.3" 0 '\(dup-of: 3\.3\)$' task_line 3.1
  expect "tasks-superseded: task 3.1 says 3.3 replaced it" 0 'replaced by 3\.3' task_line 3.1
  expect "tasks-superseded: task 3.1 keeps its sprint 3" 0 '\[sprint 3\]' task_line 3.1
  expect "tasks-superseded: task 3.2 stands as a duplicate of 3.3" 0 '\(dup-of: 3\.3\)$' task_line 3.2
  expect "tasks-superseded: task 3.2 says 3.3 replaced it" 0 'replaced by 3\.3' task_line 3.2
  expect "tasks-superseded: task 3.2 keeps its sprint 3" 0 '\[sprint 3\]' task_line 3.2
  expect "tasks-superseded: task 8.7 names the settled findings" 0 'settled findings' task_line 8.7
  expect "tasks-superseded: task 8.7 no longer says the start again" 0 '^ok$' task_without 8.7 'start again'
}

group_map_agents() {
  s="$root/.claude/settings.json"
  expect "map-agents: .claude/agents holds the five agents" 0 '^5$' sh -c "ls '$root'/.claude/agents/*.md | wc -l | tr -d ' '"
  expect "map-agents: the settings allow the gh api squash merge" 0 '^ok$' has "$s" 'merge_method=squash'
  expect "map-agents: the settings deny gh pr merge" 0 '^ok$' has "$s" 'Bash(gh pr merge:*)'
}

group_verify_docs() {
  w="$root/docs/workflow.md"
  expect "verify-docs: workflow.md says tdd confirms every done task in one call" 0 '^ok$' has "$w" 'confirms every done task in one call'
  expect "verify-docs: workflow.md no longer says one call a task" 1 '^$' grep -F 'one call a task' "$w"
  expect "verify-docs: workflow.md says tdd empties the confirmed ids before it proves the tasks" 0 '^ok$' has "$w" 'tdd empties the confirmed ids before it proves the tasks'
}

group_tdd_docs() {
  w="$root/docs/workflow.md"
  c="$root/.claude/agents/contributor.md"
  expect "tdd-docs: workflow.md says tdd refuses a red that fails only on a missing file its command names" 0 '^ok$' has "$w" 'a red that fails only on a missing file its command names'
  expect "tdd-docs: contributor.md says tdd refuses a red that fails only on a missing file its command names" 0 '^ok$' has "$c" 'a red that fails only on a missing file its command names'
  expect "tdd-docs: workflow.md says a command another task also names must also pass at the parent of its red commit" 0 '^ok$' has "$w" 'A command another task also names, as when their rows share a test file, must also pass at the parent of its red commit'
  expect "tdd-docs: workflow.md says a command one task names is checked as before" 0 '^ok$' has "$w" 'a command one task names is checked as before'
  expect "tdd-docs: workflow.md no longer lists a command another task also names among the refusals" 1 '^$' grep -F 'a command another task also names, and a grep' "$w"
}

group_tdd_comment() {
  h="$root/tools/workflow.sh"
  expect "tdd-comment: the owners list comment no longer says the first task owns a command" 1 '^$' grep -F 'The first task to name each normalized command owns it.' "$h"
  expect "tdd-comment: the owners list comment says the list is counted to find a shared command" 0 '^ok$' sh -c "grep -q -F 'counted to find a shared command' '$h' && echo ok"
}

group_tdd_reviewer() {
  r="$root/.claude/agents/reviewer.md"
  expect "tdd-reviewer: reviewer.md no longer lists any reused command as a finding" 1 '^$' grep -F "or reuses another task's command;" "$r"
  expect "tdd-reviewer: reviewer.md flags a reused command unless tdd confirms each sharing task" 0 '^ok$' has "$r" "reuses another task's command unless tdd confirms each sharing task"
  expect "tdd-reviewer: reviewer.md says tdd confirms a command passing at the red's parent, failing at the red, passing at the fix" 0 '^ok$' has "$r" "passes at the parent of that task's red commit, fails at the red, and passes at its fix"
}

group_tdd_proposal() {
  p="$root/openspec/changes/shared-tdd-command/proposal.md"
  [ -f "$p" ] || p="$(ls "$root"/openspec/changes/archive/*-shared-tdd-command/proposal.md 2> /dev/null | head -1)"
  expect "tdd-proposal: Out of scope no longer says reviewer.md is left unchanged" 1 '^$' grep -F 'the user'"'"'s request names no change to it' "$p"
  expect "tdd-proposal: the proposal names the review task 3.2 reword of reviewer.md" 0 '^ok$' has "$p" 'review task 3.2 rewords'
}

group_tdd_registry() {
  t="$root/tools/tools_test.sh"
  expect "tdd-registry: tools_test.sh runs every group of workflow_test.sh in one every-group row" 0 '^ok$' has "$t" 'expect "workflow: tools/workflow_test.sh passes every group"'
  for g in tdd-shared tdd-docs tdd-header tdd-comment tdd-reviewer; do
    expect "tdd-registry: the default list of workflow_test.sh, which that row runs, names the group $g" 0 '^1$' sh -c "grep '^for g in' '$here/workflow_test.sh' | grep -c -F -e ' $g '"
  done
}

group_review_docs() {
  w="$root/docs/workflow.md"
  expect "review-docs: workflow.md says a settled finding is checked against tasks.md by an equal title" 0 '^ok$' has "$w" 'each checked against tasks.md by an equal title'
}

# rprompt SCENARIO ARGS: the first reviewer prompt of a run; cprompt: the
# first contributor findings prompt.
nametools() { printf '%s|%s\n' "$(front "$1" name)" "$(front "$1" tools)"; }
noskill() { rprompt "$@" | grep -q -i skill && echo found || echo none; }
rprompt() { flow2 "$@" | node -e 'const j = JSON.parse(require("fs").readFileSync(0)); console.log(j.reviewers[0] || "")'; }
cprompt() { flow2 "$@" | node -e 'const j = JSON.parse(require("fs").readFileSync(0)); console.log(j.findings[0] || "")'; }

group_reviewer_agent() {
  a='{"change":"c","branch":"chore/c"}'
  r="$root/.claude/agents/reviewer.md"
  c="$root/.claude/agents/contributor.md"
  w="$root/docs/workflow.md"
  expect "reviewer-agent: reviewer.md names itself and holds only reading tools, no Edit, Write, or Skill" 0 '^reviewer\|Read, Glob, Grep, Bash$' nametools "$r"
  expect "reviewer-agent: reviewer.md fits the docs lint's 8 KiB and holds no URL" 0 '^ok$' sh -c "test -f '$r' && test \$(wc -c < '$r') -le 8192 && ! grep -q '://' '$r' && echo ok"
  expect "reviewer-agent: reviewer.md runs on a short tier alias" 0 '^ok$' sh -c ". '$here/rules.sh'; grep -q -x -E \"\$MODEL_LINE_RE\" '$r' && ! grep -q -x 'model: inherit' '$r' && echo ok"
  expect "reviewer-agent: reviewer.md runs the contributor profile of the guard from origin's main" 0 '^ok$' has "$r" 'agent_guard contributor'
  expect "reviewer-agent: reviewer.md does the security review and the code review itself" 0 '^ok$' sh -c "grep -q -F 'security review' '$r' && grep -q -F 'code review' '$r' && grep -q -F 'yourself' '$r' && echo ok"
  expect "reviewer-agent: reviewer.md reads the worktree diff, its log, and any file it needs" 0 '^ok$' has "$r" 'git -C WORKTREE diff origin/main...HEAD'
  expect "reviewer-agent: reviewer.md changes nothing" 0 '^ok$' has "$r" 'Change nothing'
  expect "reviewer-agent: reviewer.md returns the security, code, and settled lists" 0 '^ok$' sh -c "grep -q -F '\`security\`' '$r' && grep -q -F '\`code\`' '$r' && grep -q -F '\`settled\`' '$r' && echo ok"
  expect "reviewer-agent: reviewer.md puts in settled a finding closed as a task or under Decided by the user" 0 '^ok$' sh -c "grep -q -F '[review]' '$r' && grep -q -F '## Decided by the user' '$r' && echo ok"
  expect "reviewer-agent: a round starts the reviewer, labelled with the review and its round, after the head is read" 0 '"runner: head","runner: contributor clean","reviewer: review 1.1"' flow2 happy "$a"
  expect "reviewer-agent: no contributor start runs the review loop" 0 '^0$' flow2again '"contributor: review ' happy "$a"
  expect "reviewer-agent: the reviewer prompt names the worktree diff command" 0 'git -C tmp/\.deliver-c diff origin/main\.\.\.HEAD' rprompt happy "$a"
  expect "reviewer-agent: the reviewer prompt asks for both reviews and for nothing changed" 0 'both the security review and the code review.*[Cc]hange nothing' rprompt happy "$a"
  expect "reviewer-agent: the reviewer prompt carries the head, so a resume reviews it live" 0 'a{39}[0-9a-f]' rprompt happy "$a"
  expect "reviewer-agent: the reviewer prompt tells what goes in settled" 0 'in settled\. Follow \.claude/agents/reviewer\.md' rprompt happy "$a"
  expect "reviewer-agent: the reviewer prompt names no skill" 0 '^none$' noskill happy "$a"
  expect "reviewer-agent: a round with findings starts the contributor, then reads the head and reviews again" 0 '"reviewer: review 1.1","runner: reviewer clean","contributor: findings 1.1","runner: open","runner: head","runner: contributor clean","reviewer: review 1.2","runner: reviewer clean","contributor: archive"' flow2 findings "$a"
  expect "reviewer-agent: the findings prompt carries every finding, security and code" 0 '"title":"z".*"title":"x"' cprompt findings "$a"
  expect "reviewer-agent: the findings prompt asks for a [review] task with its own red test, applied test first, by the OpenSpec update step" 0 '\[review\].*OpenSpec update step.*own red test.*test first' cprompt findings "$a"
  expect "reviewer-agent: the findings prompt names the change's tasks.md" 0 'openspec/changes/c/' cprompt findings "$a"
  expect "reviewer-agent: a clean round starts no contributor findings start" 0 '^0$' flow2again '"contributor: findings' happy "$a"
  expect "reviewer-agent: at most 10 reviewer rounds, the last findings left stop the run" 0 '^10$' flow2again '"reviewer: review 1\.[0-9]*"' stuckreview "$a"
  expect "reviewer-agent: the contributor fixes only between rounds, 9 starts for 10 rounds" 0 '^9$' flow2again '"contributor: findings 1\.[0-9]*"' stuckreview "$a"
  expect "reviewer-agent: findings left after the rounds stop the run before the archive" 0 '"stopped":"findings left after 10 review rounds' flow2 stuckreview "$a"
  expect "reviewer-agent: a reviewer that stopped stops the run with its question" 0 '"stopped":"reviewer: cannot read the diff"' flow2 reviewerstop "$a"
  expect "reviewer-agent: a reviewer that returned nothing stops the run" 0 '"stopped":"the review returned nothing' flow2 reviewernull "$a"
  expect "reviewer-agent: a reviewer that left out a list stops the run" 0 '"stopped":"the review returned nothing' flow2 reviewerbad "$a"
  expect "reviewer-agent: the reviewer schema holds the settled list beside security and code" 0 '^ok$' has "$wf" "settled: { type: 'array', items: FINDING"
  expect "reviewer-agent: contributor.md names the reviewer agent as the one that finds" 0 '^ok$' has "$c" 'the `reviewer` agent'
  expect "reviewer-agent: contributor.md no longer has the contributor run the review skills" 1 '^$' grep -E 'Run the built-in|ran only' "$c"
  expect "reviewer-agent: contributor.md tells how to apply the findings it is given" 0 '^ok$' has "$c" 'Findings of a review'
  expect "reviewer-agent: workflow.md says the reviewer agent does both reviews itself" 0 '^ok$' has "$w" 'one `reviewer` agent a round does both reviews itself'
  expect "reviewer-agent: workflow.md says why, the skills saw an empty diff" 0 '^ok$' has "$w" 'saw an empty diff'
  expect "reviewer-agent: workflow.md says the loop, reviewer then contributor, until a round has no finding" 0 '^ok$' has "$w" 'reviewer then contributor until a round has no finding'
  expect "reviewer-agent: workflow.md lists the reviewer among the agents" 0 '^ok$' sh -c "grep -q -F -- '- \`reviewer\`:' '$w' && echo ok"
}

group_reviewer_clean() {
  a='{"change":"c","branch":"chore/c"}'
  w="$root/docs/workflow.md"
  expect "reviewer-clean: each reviewer start is followed by one runner call, before anything else" 0 '"reviewer: review 1.1","runner: reviewer clean","contributor: archive"' flow2 happy "$a"
  expect "reviewer-clean: the call checks the worktree is clean and HEAD is the reviewed head" 0 'test -z \\?"\$\(git status --porcelain\)\\?" && test \\?"\$\(git rev-parse HEAD\)\\?" = a{39}[0-9a-f]' flow2 happy "$a"
  expect "reviewer-clean: the call carries the head in its command text, so a resume runs it live" 0 '^0$' flow2count '"headless":\["runner: reviewer clean' happy "$a"
  expect "reviewer-clean: a worktree or head the reviewer changed stops the run" 0 '"stopped":"the reviewer changed the worktree or its head' flow2 dirty "$a"
  expect "reviewer-clean: the stop comes before the archive" 0 '^0$' flow2count '"contributor: archive"' dirty "$a"
  expect "reviewer-clean: a reviewer that changed the tree is stopped before the settled check reads tasks.md" 0 '^0$' flow2count '"runner: settled"' dirtysettled "$a"
  expect "reviewer-clean: a round with findings checks each reviewer start" 0 '"reviewer: review 1.2","runner: reviewer clean"' flow2 findings "$a"
  expect "reviewer-clean: workflow.md no longer says the reviewer holds no file-writing tool" 1 '^$' grep -F 'the reviewer holding no file-writing tool' "$w"
  expect "reviewer-clean: workflow.md says the reviewer's Bash is held only by the contributor profile of the guard" 0 '^ok$' has "$w" "the reviewer's Bash is held only by the contributor profile of the guard"
  expect "reviewer-clean: workflow.md says the script checks the worktree is clean and HEAD unmoved after each reviewer start" 0 '^ok$' has "$w" 'worktree is clean and HEAD is the head it began at'
}

group_contributor_clean() {
  a='{"change":"c","branch":"chore/c"}'
  w="$root/docs/workflow.md"
  expect "contributor-clean: one runner call checks the tree right before each reviewer start" 0 '"runner: head","runner: contributor clean","reviewer: review 1\.1"' flow2 happy "$a"
  expect "contributor-clean: the call checks the worktree is clean and carries the head, so a resume runs it live" 0 'contributor clean' flow2 happy "$a"
  expect "contributor-clean: its command text is the clean test under the head, then the subject test" 0 ': head a{39}[0-9a-f] && test -z \\?"\$\(git status --porcelain\)\\?" && s=\$\(git log --format=%s origin/main\.\.HEAD' flow2 happy "$a"
  expect "contributor-clean: no check runs without the head" 0 '^0$' flow2count '"headless":\["runner: contributor clean' happy "$a"
  expect "contributor-clean: a round with findings checks again before its next reviewer start" 0 '"contributor: findings 1\.1".*"runner: head","runner: contributor clean","reviewer: review 1\.2"' flow2 findings "$a"
  expect "contributor-clean: a tree the contributor left dirty stops the run, blamed on the contributor" 0 '"stopped":"the contributor left the worktree dirty' flow2 contribdirty "$a"
  expect "contributor-clean: the stop comes before the reviewer start" 0 '^0$' flow2count '"reviewer: review' contribdirty "$a"
  expect "contributor-clean: workflow.md says the script checks the worktree is clean after each contributor start" 0 '^ok$' has "$w" 'after each contributor start and before the reviewer'
}

group_late_review_tree() {
  a='{"change":"c","branch":"chore/c"}'
  expect "late-review-tree: the narrowed log runs in the worktree, not the main checkout" 0 'git -C tmp/\.deliver-c log --first-parent --no-merges a{39}[0-9]+\.\.HEAD' flow2 conflict "$a"
  expect "late-review-tree: the conflict resolution is shown from the worktree, for each merge since the reviewed head" 0 'git -C tmp/\.deliver-c show --remerge-diff' flow2 conflict "$a"
  expect "late-review-tree: no narrowed git log or git show runs without -C" 0 '^0$' flow2again '`git (log|show) --' conflict "$a"
}

group_review_loop_docs() {
  expect "review-loop-docs: docs/workflow.md says the reviewer does both reviews itself and the contributor applies its findings" 0 '^ok$' sh -c "grep -q -F 'does both reviews itself' '$root/docs/workflow.md' && grep -q -F 'The contributor then adds each finding' '$root/docs/workflow.md' && echo ok"
}

group_tdd_header() {
  h="$root/tools/workflow.sh"
  expect "tdd-header: the tdd entry lists the refusal of a red that fails only on a missing file or a load error its command names" 0 '^ok$' sh -c "sed -n '1,45p' '$h' | tr '\n#' '  ' | tr -s ' ' | grep -q -F 'a red that fails only on a missing file or a load error its command names' && echo ok"
  expect "tdd-header: the entry gives the exception, a FAIL row" 0 '^ok$' sh -c "sed -n '1,45p' '$h' | tr '\n#' '  ' | tr -s ' ' | grep -q -F 'unless its output holds a FAIL row' && echo ok"
  expect "tdd-header: the entry names the red output file" 0 '^ok$' sh -c "sed -n '1,45p' '$h' | grep -q -F 'red-output' && echo ok"
  expect "tdd-header: the entry says a shared command must pass at the parent of its red commit" 0 '^ok$' sh -c "sed -n '1,45p' '$h' | tr '\n#' '  ' | tr -s ' ' | grep -q -F 'it must pass at the parent of its red commit' && echo ok"
  expect "tdd-header: the entry says a command one task names is checked as before" 0 '^ok$' sh -c "sed -n '1,45p' '$h' | tr '\n#' '  ' | tr -s ' ' | grep -q -F 'a command one task names is checked as before' && echo ok"
  expect "tdd-header: the entry no longer refuses a command another task names" 1 '^$' sh -c "sed -n '1,45p' '$h' | tr '\n#' '  ' | tr -s ' ' | grep -F 'Refuses an open task, a command another task names'"
}

# The plan.md of the deferred change: where the change lives, or where the
# archive left it (openspec/changes/deferred/plan.md before its archive).
deferred_plan() {
  for f in "$root"/openspec/changes/deferred/plan.md "$root"/openspec/changes/archive/????-??-??-deferred/plan.md; do
    [ -f "$f" ] && { echo "$f"; return 0; }
  done
  echo "$root/openspec/changes/deferred/plan.md"
}

# proposal_file: this change's proposal.md, open or archived, as task_line
# finds tasks.md; the open path when neither exists, so a grep fails.
proposal_file() {
  for f in "$root"/openspec/changes/workflow-fixes/proposal.md "$root"/openspec/changes/archive/????-??-??-workflow-fixes/proposal.md; do
    [ -f "$f" ] && { echo "$f"; return 0; }
  done
  echo "$root/openspec/changes/workflow-fixes/proposal.md"
}

group_review_loop_claude() {
  c="$root/CLAUDE.md"
  p=$(proposal_file)
  expect "review-loop-claude: CLAUDE.md says the contributor applies the reviewer's findings test first and archives" 0 '^ok$' has "$c" "the contributor applies the reviewer's findings test first and archives"
  expect "review-loop-claude: CLAUDE.md and the code map no longer say its review loop" 1 '^$' grep -F 'its review loop' "$c" "$root/docs/codebase-map.md"
  expect "review-loop-claude: neither says the skills are the contributor's review commands" 1 '^$' grep -F 'security-review` and `code-review` commands' "$c" "$root/docs/codebase-map.md"
  expect "review-loop-claude: the proposal no longer says the process CLAUDE.md lists is unchanged" 1 '^$' grep -F 'no hard rule, command, or step of the process it lists changes' "$p"
  expect "review-loop-claude: the proposal says line 28 of CLAUDE.md is reworded for the reviewer" 0 '^ok$' has "$p" "CLAUDE.md: line 28 is reworded"
}

group_proposal_archived() {
  d="$work/pa"
  mkdir -p "$d/tools" "$d/docs" "$d/openspec/changes/archive/2026-12-03-workflow-fixes"
  cp "$here/workflow_test.sh" "$d/tools/" && cp "$root/CLAUDE.md" "$d/" && cp "$root/docs/codebase-map.md" "$d/docs/"
  mkdir -p "$d/openspec/changes/archive/2026-12-03-plan-workflow-fixes"
  printf '# Plan\n\nnothing of the change here\n' > "$d/openspec/changes/archive/2026-12-03-plan-workflow-fixes/proposal.md"
  cp "$root/openspec/changes/workflow-fixes/proposal.md" "$d/openspec/changes/archive/2026-12-03-workflow-fixes/proposal.md" 2>/dev/null ||
    cp "$root"/openspec/changes/archive/????-??-??-workflow-fixes/proposal.md "$d/openspec/changes/archive/2026-12-03-workflow-fixes/proposal.md"
  expect "proposal-archived: review-loop-claude passes with the proposal in the archive" 0 '^5/5 passed$' sh "$d/tools/workflow_test.sh" review-loop-claude
  rm -f "$d/openspec/changes/archive/2026-12-03-workflow-fixes/proposal.md"
  expect "proposal-archived: it fails only when the proposal is in neither place" 1 'FAIL review-loop-claude: the proposal no longer says' sh "$d/tools/workflow_test.sh" review-loop-claude
}

group_proposal_line28() {
  p=$(proposal_file)
  expect "proposal-line28: the proposal no longer says line 28 waits for the user" 1 '^$' grep -F "waits for the user's answer" "$p"
  expect "proposal-line28: the proposal no longer calls task 11.4 open" 1 '^$' grep -F '(11.4, open)' "$p"
  expect "proposal-line28: the proposal says line 28 now names the contributor's test-first fixes and the archive" 0 '^ok$' has "$p" "CLAUDE.md line 28 now says the contributor applies the reviewer's findings test first and archives (11.4)"
}

group_settled_trusted() {
  a='{"change":"c","branch":"chore/c"}'
  d='{"change":"c","branch":"chore/c","decided":'
  w="$root/docs/workflow.md"
  stopped='"stopped":"settled finding\(s\) with no ticked \[review\] task proved by a test and no title in args\.decided: Distinct settled finding title'
  expect "settled-trusted: a Decided entry the contributor wrote in tasks.md settles nothing" 0 "$stopped" flow2 settleddecided "$a"
  expect "settled-trusted: a ticked task whose proof is gone settles nothing" 0 "$stopped" flow2 settledgone "$a"
  expect "settled-trusted: a dup-of task whose target has only a gone proof settles nothing" 0 "$stopped" flow2 settleddupgone "$a"
  expect "settled-trusted: a dup-of task whose target is not ticked settles nothing" 0 "$stopped" flow2 settleddupopen "$a"
  expect "settled-trusted: a dup-of task whose target has a test proof settles the finding" 0 '^0$' flow2count '"stopped":' settleddupok "$a"
  expect "settled-trusted: a title in args.decided settles the finding with no task" 0 '^0$' flow2count '"stopped":' settledargs "$d"'["Distinct settled finding title"]}'
  expect "settled-trusted: a title not in args.decided still stops the run" 0 "$stopped" flow2 settledargs "$d"'["Another decided finding title"]}'
  expect "settled-trusted: args.decided that is not a list is refused before any agent" 0 '"labels":\[\].*"stopped":"invalid args' flow2 happy "$d"'"x"}'
  expect "settled-trusted: a decided title of fewer than 12 characters is refused before any agent" 0 '"labels":\[\].*"stopped":"invalid args' flow2 happy "$d"'["review"]}'
  expect "settled-trusted: workflow.md says the user's decision is passed in args.decided" 0 '^ok$' has "$w" 'args.decided'
  expect "settled-trusted: workflow.md says a gone proof settles nothing" 0 '^ok$' has "$w" 'a gone proof settles nothing'
}

group_settled_trust_docs() {
  c="$root/.claude/agents/contributor.md"
  d="$root/.claude/workflows/deliver.js"
  expect "settled-trust-docs: contributor.md no longer settles a finding closed as a task with its reason" 1 '^$' grep -F 'closed as a task with its reason' "$c"
  expect "settled-trust-docs: contributor.md no longer tells a finding's title goes in its entry" 1 '^$' grep -F 'or in its entry' "$c"
  expect "settled-trust-docs: contributor.md settles by a ticked [review] task with a test proof" 0 '^ok$' has "$c" 'ticked `[review]` task with a test proof'
  expect "settled-trust-docs: contributor.md settles by a dup-of such a task" 0 '^ok$' has "$c" 'or a `(dup-of: ID)` of one'
  expect "settled-trust-docs: contributor.md says a Decided entry counts only when its title is passed in args.decided" 0 '^ok$' has "$c" 'only when its title is passed in `args.decided`'
  expect "settled-trust-docs: contributor.md says a gone task settles nothing" 0 '^ok$' has "$c" 'a `(gone: ...)` task settles nothing'
  expect "settled-trust-docs: meta.whenToUse of deliver.js names decided" 0 '^ok$' sh -c "sed -n \"s/^  whenToUse: //p\" '$d' | grep -q -F 'decided' && echo ok"
}

# change_file NAME: the change's NAME.md, open or archived.
change_file() {
  for f in "$root/openspec/changes/workflow-fixes/$1" "$root"/openspec/changes/archive/????-??-??-workflow-fixes/"$1"; do
    [ -f "$f" ] && { echo "$f"; return 0; }
  done
  echo "$root/openspec/changes/workflow-fixes/$1"
}

# closed_by_user ID: ok when task ID is ticked, closed by a gone search and
# the user's reason, with no test.
closed_by_user() {
  l=$(task_line "$1") || return 1
  case $l in
    *'(test:'*) return 1 ;;
    *'the user chose only to narrow the allow rule'*'(gone: '*) echo ok ;;
  esac
}

group_no_hook() {
  c="$root/.claude/settings.json"
  w="$root/docs/workflow.md"
  expect "no-hook: settings.json holds no PreToolUse hook" 1 '^$' grep -F 'PreToolUse' "$c"
  expect "no-hook: the narrowed allow rule stays" 0 '^ok$' has "$c" 'Bash(gh api -X PUT repos/oraul/carat/pulls/*/merge -f merge_method=squash -f sha=* -f commit_title=* -F commit_message=@tmp/.deliver-*/build/workflow/*/message)'
  expect "no-hook: the gh pr merge deny stays" 0 '^ok$' has "$c" 'Bash(gh pr merge:*)'
  expect "no-hook: the allow-hook group is gone" 1 'FAIL allow-hook: no tests for this group' sh "$here/workflow_test.sh" allow-hook
  expect "no-hook: workflow.md names no project hook" 1 '^$' grep -F 'PreToolUse hook of the project settings' "$w"
  expect "no-hook: workflow.md says the merger's own guard refuses any call but the exact form" 0 '^ok$' has "$w" "the merger's own guard refuses any call but that exact form"
  expect "no-hook: task 12.1 is closed with the user's reason and no test" 0 '^ok$' closed_by_user 12.1
  expect "no-hook: the design names no project hook" 1 '^$' grep -F 'a project hook on Bash runs' "$(change_file design.md)"
  expect "no-hook: the proposal names no project hook" 1 '^$' grep -F 'a PreToolUse hook in `.claude/settings.json` runs' "$(change_file proposal.md)"
}

# tidycmd ARGS: the contributor clean command of a happy run, its head and
# wrapper kept.
tidycmd() {
  flow2 happy "$1" | node -e 'const r = JSON.parse(require("fs").readFileSync(0, "utf8")); console.log(r.commands.find((c) => /git status --porcelain/.test(c) && !/rev-parse HEAD/.test(c)))'
}

group_subjects_clean() {
  a='{"change":"c","branch":"chore/c"}'
  d="$work/sc"
  mkdir -p "$d/tmp/.deliver-c"
  (cd "$d/tmp/.deliver-c" && git_q init -q && echo base > README && commit_all "chore: base" && git_q update-ref refs/remotes/origin/main HEAD && echo a > a.txt && commit_all "feat(t1-1): add a.txt")
  cmd=$(tidycmd "$a")
  runtidy() { (cd "$d" && sh -c "$cmd" 2>&1); }
  expect "subjects-clean: the clean command passes a tree whose subjects are all within 72 characters" 0 'run-exit=0$' runtidy
  ok72=$(printf 'test(t1-2): %-60s' x | tr ' ' 'y')
  (cd "$d/tmp/.deliver-c" && git_q commit -q --allow-empty -m "$ok72" -m "Co-Authored-By: Claude <noreply@anthropic.com>")
  expect "subjects-clean: a subject of exactly 72 characters passes" 0 'run-exit=0$' runtidy
  (cd "$d/tmp/.deliver-c" && git_q commit -q --allow-empty -m "${ok72}z" -m "Co-Authored-By: Claude <noreply@anthropic.com>")
  expect "subjects-clean: a subject over 72 characters fails the command and names it" 0 'a commit subject over 72 characters: .*xy+z' runtidy
  expect "subjects-clean: the command exits 1 for it" 0 'run-exit=1$' runtidy
  expect "subjects-clean: the stop names the long subject beside the dirty tree" 0 '"stopped":"the contributor left the worktree dirty or a commit subject over 72 characters' flow2 contribdirty "$a"
  expect "subjects-clean: workflow.md says the check after each contributor start covers the subjects" 0 '^ok$' has "$root/docs/workflow.md" 'and that no commit subject on the branch is over 72 characters'
  expect "subjects-clean: contributor.md tells the start to keep each subject within 72 characters" 0 '^ok$' has "$root/.claude/agents/contributor.md" 'Keep each commit subject at most 72 characters'
}

group_branch_subjects() {
  d="$work/bs" st="$work/bs-state"
  mkdir -p "$d/openspec/changes/archive/2026-11-29-c" "$st"
  (cd "$d" && git_q init -q && echo base > README && commit_all "chore: base" && git_q tag base && echo a > a.txt && commit_all "feat(t1-1): add a.txt")
  body "$st/body.md"
  run_bs() { (cd "$d" && BASE=base WORKFLOW_STATE="$st" sh "$wsh" pr c "feat(tools): add the thing"); }
  empty_commit() { (cd "$d" && git_q commit -q --allow-empty -m "$1" -m "Co-Authored-By: Claude <noreply@anthropic.com>"); }
  expect "branch-subjects: pr accepts a branch whose subjects are all within 72 characters" 0 '^pr: wrote ' run_bs
  # 72 characters exactly
  ok72=$(printf 'test(t1-2): %-60s' x | tr ' ' 'y')
  empty_commit "$ok72"
  expect "branch-subjects: a subject of exactly 72 characters passes" 0 '^pr: wrote ' run_bs
  empty_commit "${ok72}z"
  expect "branch-subjects: pr refuses a commit subject over 72 characters on the branch" 1 'refused: a commit subject over 72 characters' run_bs
  expect "branch-subjects: the refusal names the subject" 1 'xy+z$' run_bs
  expect "branch-subjects: workflow.md says pr refuses a commit subject over 72 characters" 0 '^ok$' has "$root/docs/workflow.md" 'refuses a commit subject over 72 characters on the branch'
}

group_claude() {
  c="$root/CLAUDE.md"
  expect "claude: CLAUDE.md is at most 4096 bytes" 0 '^ok$' sh -c "test \$(wc -c < '$c') -le 4096 && echo ok"
  expect "claude: the docs lint holds CLAUDE.md to 4096 bytes" 0 '^ok$' has "$root/tools/docs_lint.sh" 'BUDGETS="CLAUDE.md 4096'
  expect "claude: CLAUDE.md has the hard rules, git, workflow, and commands sections, and no v1 agents section" 0 '^4 0$' sh -c "echo \$(grep -c -x -E '## (Hard rules|Git|Workflow|Commands)' '$c') \$(grep -c -x '## Agents' '$c')"
  expect "claude: the hard rules say they are checked before the pull request opens and before the merge" 0 '^ok$' sh -c "grep -q -F 'before the pull request opens' '$c' && grep -q -F 'before the merge' '$c' && echo ok"
  expect "claude: CLAUDE.md gives the one trailer" 0 '^ok$' has "$c" 'Co-Authored-By: Claude <noreply@anthropic.com>'
  expect "claude: CLAUDE.md keeps the OpenSpec pin" 0 '^ok$' has "$c" '- Run it with `npx @fission-ai/openspec@2.1.1'
  expect "claude: CLAUDE.md points at the workflow, the conventions, and the pull request standard" 0 '^ok$' sh -c "grep -q -F 'docs/workflow.md' '$c' && grep -q -F 'docs/conventions.md' '$c' && grep -q -F 'docs/pull-requests.md' '$c' && echo ok"
}


group_conventions() {
  for n in Stack Commands Layout 'Coding conventions' OpenSpec; do
    expect "conventions: docs/conventions.md has the $n section" 0 '^ok$' sh -c "grep -q -x '## $n' '$root/docs/conventions.md' && echo ok"
  done
  expect "conventions: the code map points its rules at docs/conventions.md" 0 '^0 [1-9][0-9]*$' sh -c "echo \$(grep -c -F 'CLAUDE.md Coding conventions' '$root/docs/codebase-map.md') \$(grep -c -F 'docs/conventions.md Coding conventions' '$root/docs/codebase-map.md')"
  expect "conventions: the contributor has a table of contents of the conventions" 0 '^ok$' sh -c "f='$root/.claude/agents/contributor.md'; grep -q -x '## Conventions' \"\$f\" && grep -q -F 'docs/conventions.md' \"\$f\" && grep -q -F 'docs/spinel-notes.md' \"\$f\" && grep -q -F 'docs/examples.md' \"\$f\" && echo ok"
}


group_prdoc() {
  for n in 'Pull requests' 'Pull request description'; do
    expect "prdoc: docs/pull-requests.md has the $n section" 0 '^ok$' sh -c "grep -q -x '## $n' '$root/docs/pull-requests.md' && echo ok"
  done
  expect "prdoc: the docs lint reads the example body from docs/pull-requests.md" 0 '^ok$' has "$root/tools/docs_lint.sh" '"docs/pull-requests.md example"'
  expect "prdoc: the workflow names docs/pull-requests.md for the body, not CLAUDE.md's sections" 0 '^ok$' sh -c "grep -q -F 'docs/pull-requests.md' '$root/.claude/agents/contributor.md' && grep -q -F 'docs/pull-requests.md' '$root/.claude/workflows/deliver.js' && ! grep -q -F 'sections of CLAUDE.md' '$root/.claude/agents/contributor.md' '$root/.claude/workflows/deliver.js' && echo ok"
}


group_makehelp() {
  expect "makehelp: the docs-lint help gives CLAUDE.md's 4 KiB budget, not 30" 0 '^1 0$' sh -c "echo \$(grep -c -F 'CLAUDE.md within 4 KiB' '$root/Makefile') \$(grep -c -F 'CLAUDE.md within 30 KiB' '$root/Makefile')"
}

# fenced FILE: the fenced block after "### Example" in FILE, and "closed"
# as its last line when its fence closes.
fenced() { awk '/^### Example$/ { seen = 1; next } seen && /^```$/ { if (on) { print "closed"; exit } on = 1; next } on { print }' "$1"; }
# wholeexample: the example's "## Notes" heading and its closed fence.
wholeexample() { fenced "$root/docs/pull-requests.md" | grep -E '^## Notes|^closed' | tr '\n' ' ' | sed 's/ $//'; }

group_claude2() {
  c="$root/CLAUDE.md"
  expect "claude2: the model rule allows only a short tier alias in an agent under .claude/agents/" 0 '^ok$' sh -c "grep -q -F 'short tier alias' '$c' && grep -q -F '.claude/agents/' '$c' && echo ok"
  expect "claude2: CLAUDE.md lists the commit types and the breaking-change mark" 0 '^ok$' sh -c "grep -q -F 'feat, fix, chore, docs, refactor, test, perf, style, build, ci, revert' '$c' && grep -q -F 'breaking change' '$c' && echo ok"
  expect "claude2: CLAUDE.md gives the branch-name limits" 0 '^ok$' sh -c "grep -q -F '2 to 5 words' '$c' && grep -q -F 'session id' '$c' && echo ok"
}

group_moved2() {
  expect "moved2: the pull request example is whole, its fence closed" 0 '^## Notes .*closed$' wholeexample
  expect "moved2: docs/conventions.md holds the OpenSpec rules" 0 '^ok$' sh -c "f='$root/docs/conventions.md'; grep -q -x '## OpenSpec' \"\$f\" && grep -q -F 'skip_specs: true' \"\$f\" && grep -q -F '.claude/commands/opsx/' \"\$f\" && echo ok"
  expect "moved2: the moved docs cite no context they left behind" 0 '^0$' sh -c "cat '$root/docs/pull-requests.md' '$root/docs/conventions.md' | grep -c -E 'format above|rules above forbid|/deliver. counts|entry [(]Agents[)]|a process change this file'; true"
  expect "moved2: the workflow tests read no old commit" 0 '^0$' sh -c "grep -c -F 'a6856''e6' '$root/tools/workflow_test.sh'; true"
}

group_refs() {
  expect "refs: no doc cites a CLAUDE.md section that is gone" 0 '^0$' sh -c "cat '$root/docs/architecture.md' '$root/docs/spinel-notes.md' '$root/tools/rules.sh' | grep -c -E 'CLAUDE.md., Main session|CLAUDE.md., Agents, Sprints|concern conventions of .CLAUDE.md.|.CLAUDE.md. and .docs/architecture.md. state the rules|CLAUDE.md [(]its Agents rules[)]'; true"
}

group_claude3() {
  c="$root/CLAUDE.md"
  expect "claude3: CLAUDE.md asks before a pull request and runs the fast stages before a push" 0 '^ok$' sh -c "grep -q -F 'No pull request unless asked' '$c' && grep -q -F 'make stages' '$c' && echo ok"
}

group_refs2() {
  expect "refs2: the code map cites no CLAUDE.md section that moved" 0 '^0$' sh -c "grep -c -E 'CLAUDE[.]md.{0,3} (Hard rules and Commands|Stack|Hard rules [(]tests, snapshots, and benchmarks only through .make.[)] and Coding conventions)' '$root/docs/codebase-map.md'; true"
  expect "refs2: the moved sync rule names its files" 0 '^0$' sh -c "grep -c -F 'Keep this file, the code map' '$root/docs/conventions.md'; true"
  expect "refs2: docs/conventions.md holds no copy of the OpenSpec pin" 0 '^0$' sh -c "grep -c -F '@fission-ai/openspec@' '$root/docs/conventions.md'; true"
  expect "refs2: the command list claims no completeness" 0 '^0$' sh -c "grep -c -F 'this list names them all' '$root/docs/conventions.md'; true"
}

# gates2_repo DIR: a repository whose branch adds a make target and an
# agent, with the README changed, and the given doc changed.
gates2_repo() {
  rm -rf "$1" && mkdir -p "$1/docs" "$1/.claude/agents" && cd "$1" && git_q init -q &&
    printf '## a: x\n' > Makefile && echo r > README.md && echo m > docs/codebase-map.md && echo c > CLAUDE.md && echo c > docs/conventions.md && echo w > docs/workflow.md &&
    commit_all "chore: base" && git_q tag base &&
    printf '## b: y\n' >> Makefile && echo agent > .claude/agents/n.md && echo r2 >> README.md && echo more >> "$2" && commit_all "chore: target and agent"
  status=$?; cd "$root"; return $status
}
gates2() { gates2_repo "$work/g2" "$1" > /dev/null 2>&1; (cd "$work/g2" && BASE=base sh "$here/gates.sh" docs 2>&1); }

group_gates2() {
  expect "gates2: the docs gate still passes with CLAUDE.md changed" 0 'ok   docs' gates2 CLAUDE.md
  expect "gates2: the docs gate refuses a target and an agent with none of them changed" 1 'neither CLAUDE.md nor' gates2 docs/codebase-map.md
}

group_claude4() {
  a='{"change":"c","branch":"chore/c"}'
  expect "claude4: the push after a merge of main runs preflight push" 0 'git diff --exit-code [^"]*workflow\.sh preflight push && test' flow2 conflict "$a"
}

# toolsre PATH: whether TOOLS_RE of tools/rules.sh matches PATH.
toolsre() { (. "$here/rules.sh"; printf '%s\n' "$1" | grep -q -E "$TOOLS_RE" && echo tools); }

group_scope2() {
  expect "scope2: the workflow tests read no path of the open change the archive moves" 0 '^0$' sh -c "grep -c -F 'openspec/changes/claude-md-rewrite/''proposal' '$root/tools/workflow_test.sh'; true"
  for d in docs/conventions.md docs/pull-requests.md docs/workflow.md docs/deferred.md; do
    expect "scope2: a change to $d runs the tools tests, which read it" 0 '^tools$' toolsre "$d"
  done
}

# gates3_repo DIR WHAT DOC: a branch that adds WHAT (a make target or an
# agent), changes the README, and changes DOC.
gates3_repo() {
  rm -rf "$1" && mkdir -p "$1/docs" "$1/.claude/agents" && cd "$1" && git_q init -q &&
    printf '## a: x\n' > Makefile && echo r > README.md && echo m > docs/codebase-map.md && echo c > CLAUDE.md && echo c > docs/conventions.md && echo w > docs/workflow.md &&
    commit_all "chore: base" && git_q tag base &&
    { if [ "$2" = target ]; then printf '## b: y\n' >> Makefile; else echo agent > .claude/agents/n.md; fi; } && echo r2 >> README.md && echo more >> "$3" && commit_all "chore: change"
  status=$?; cd "$root"; return $status
}
gates3() { gates3_repo "$work/g3" "$1" "$2" > /dev/null 2>&1; (cd "$work/g3" && BASE=base sh "$here/gates.sh" docs 2>&1); }

group_gates3() {
  expect "gates3: a make target with only docs/workflow.md changed is refused" 1 'docs/conventions.md' gates3 target docs/workflow.md
  expect "gates3: a make target with docs/conventions.md changed passes" 0 'ok   docs' gates3 target docs/conventions.md
  expect "gates3: an agent with only docs/conventions.md changed is refused" 1 'docs/workflow.md' gates3 agent docs/conventions.md
  expect "gates3: an agent with docs/workflow.md changed passes" 0 'ok   docs' gates3 agent docs/workflow.md
}

group_moved3() {
  expect "moved3: docs/conventions.md keeps the make-only rule and the hooks rule" 0 '^ok$' sh -c "f='$root/docs/conventions.md'; grep -q -F 'tools/noruby/ruby' \"\$f\" && grep -q -F 'core.hooksPath' \"\$f\" && echo ok"
  expect "moved3: the planner reads the deferred list" 0 '^ok$' has "$root/.claude/agents/planner.md" 'docs/deferred.md'
}

group_v1_process() {
  for f in workflows:deliver-change.js workflows:sprint-planning.js workflows:periodic-review.js agents:checker.md agents:security-reviewer.md agents:quality-reviewer.md agents:benchmark.md agents:retrospective.md commands:deliver.md commands:plan.md commands:review.md commands:sprint.md commands:status.md; do
    expect "v1-process: .claude/${f%%:*}/${f#*:} is gone" 0 '^gone$' sh -c "test ! -e '$root/.claude/${f%%:*}/${f#*:}' && echo gone"
  done
  expect "v1-process: the OpenSpec commands stay" 0 '^ok$' sh -c "test -d '$root/.claude/commands/opsx' && echo ok"
  expect "v1-process: the workflow tests compare no hook or model with a v1 agent's" 0 '^0$' sh -c "grep -c -E 'hookline checker[)]|agents/quality-reviewer[.]md' '$here/workflow_test.sh'; true"
  expect "v1-process: the tools tests read no v1 workflow, agent, or command" 0 '^0$' sh -c "grep -c -E '(deliver-change|sprint-planning|periodic-review)[.]js|/(checker|security-reviewer|quality-reviewer|benchmark|retrospective)[.]md|commands/(deliver|plan|review|sprint|status)[.]md' '$here/tools_test.sh'; true"
  expect "v1-process: docs/workflow.md no longer says v1 stays" 0 '^0$' sh -c "grep -c -F 'v1 delivery stays' '$root/docs/workflow.md'; true"
}

group_v1_tools() {
  for t in run_state lane_facts brief ci_wait; do
    expect "v1-tools: tools/$t.sh is gone" 0 '^gone$' sh -c "test ! -e '$here/$t.sh' && echo gone"
  done
  expect "v1-tools: the tools tests run none of them" 0 '^0$' sh -c "grep -c -E '[$]here/(run_state|lane_facts|brief|ci_wait)[.]sh|^# -+ (run_state|lane_facts|brief|ci_wait)[.]sh$' '$here/tools_test.sh'; true"
  expect "v1-tools: open_pr.sh has no wait step" 2 'Usage:' sh "$here/open_pr.sh" wait c 1
  expect "v1-tools: open_pr.sh reads no run state" 0 '^0$' sh -c "grep -c -E 'run_state|build/pipeline/[$]change[.]json' '$here/open_pr.sh'; true"
}

# gatenames GATE: the gates tools/gates.sh GATE runs in this repository
# against its own HEAD, in order.
gatenames() { (cd "$root" && BASE=HEAD sh "$here/gates.sh" "$1" 2>&1) | sed -n 's/^\(ok\|FAIL\) *\([a-z-]*\).*/\2/p' | tr '\n' ' ' | sed 's/ $//'; }

group_v1_gates() {
  for g in security stages pushes passed records findings pre-push merge; do
    expect "v1-gates: tools/gates.sh has no $g gate" 2 'unknown gate' sh -c "cd '$root' && BASE=HEAD sh '$here/gates.sh' $g"
  done
  expect "v1-gates: static runs the gates the workflow needs, findings not among them" 0 '^trailer content snapshots docs scenarios cases attribution$' gatenames static
  expect "v1-gates: tools/gates.sh reads no run state, sprint row, groom proof, or findings file" 0 '^0$' sh -c "grep -c -E 'run_state|sprints[.]tsv|groom|docs/findings|RECORDS' '$here/gates.sh'; true"
  expect "v1-gates: the tools tests test no removed gate" 0 '^0$' sh -c "grep -c -E '\"gates: (security|stages|pushes|passed|records|findings|pre-push|merge) |gates (security|stages|pushes|passed|records|findings|pre-push|merge)( |\$)|static runs findings' '$here/tools_test.sh'; true"
  expect "v1-gates: make gates names the gates static runs" 0 '^1$' sh -c "grep -c -F '(trailer, content, snapshots, docs, scenarios, cases, attribution)' '$root/Makefile'; true"
}

group_v1_records() {
  for f in docs:goals.md docs:brief-standard.md docs:contributor-notes.md docs:findings docs:sprints.tsv docs:metrics-feature.tsv docs:metrics-backlog.tsv; do
    expect "v1-records: ${f%%:*}/${f#*:} is gone" 0 '^gone$' sh -c "test ! -e '$root/${f%%:*}/${f#*:}' && echo gone"
  done
  gone=$(cd "$root/docs/backlog" && for f in $(for a in benchmark checker contributor merger planner quality-reviewer security-reviewer scout; do echo "_claude/agents/$a.md.md"; done) _claude/commands/review.md.md _claude/workflows/deliver-change.js.md _claude/workflows/periodic-review.js.md _claude/workflows/sprint-planning.js.md docs/contributor-notes.md.md docs/goals.md.md docs/metrics-backlog.tsv.md docs/metrics-feature.tsv.md docs/sprints.tsv.md tools/brief.sh.md tools/ci_wait.sh.md tools/lane_facts.sh.md tools/run_state.sh.md; do [ ! -e "$f" ] || echo "$f"; done)
  expect "v1-records: no backlog file is about a removed file" 0 '^none$' echo "${gone:-none}"
  expect "v1-records: the last backlog files moved whole into sweep eight" 0 '^ok$' sh -c "test ! -e '$root/docs/backlog/carat/adapters/frame_presenter.rb.md' && test ! -e '$root/docs/backlog/docs/compatibility.md.md' && grep -q -F 'From docs/backlog/carat/adapters/frame_presenter.rb.md (' '$root/openspec/changes/backlog-sweep-eight/plan.md' && grep -q -F 'From docs/backlog/docs/compatibility.md.md (' '$root/openspec/changes/backlog-sweep-eight/plan.md' && echo ok"
  expect "v1-records: the entries added to sweep eight's backlog files moved into its sprint file" 0 '^ok$' sh -c "for f in carat/adapters/editor_assembly.rb carat/domain/diagnostic.rb carat/use_cases/plugins/window_requests.rb; do test ! -e '$root/docs/backlog/'\$f'.md' || exit 1; done; for h in 'The state file is written through a link and without a lock' 'The diagnostics display leaves out navigation, the full text, and colors' 'Small surface and wording tidy of the sweep (sprint-14 sweep quality)'; do grep -q -F \"  ## \$h\" '$root/openspec/changes/backlog-sweep-eight/plan.md' || exit 1; done; echo ok"
  expect "v1-records: the queues hold no item about v1's workflows, run state, lanes, or records" 0 '^0$' sh -c "cat '$root/docs/queue-feature.md' '$root/docs/queue-backlog.md' | grep -c -E 'deliver-change|sprint-planning|periodic-review|run_state|run-state-sweep|lane_facts|brief[.]sh|ci_wait|WAIT_STEP|goals[.]md|sprints[.]tsv|metrics-(feature|backlog)|docs/findings'; true"
  expect "v1-records: the workflow tests read no removed record" 0 '^0$' sh -c "grep -c -F '/docs/goals''.md' '$here/workflow_test.sh'; true"
}

# v1names FILE...: the lines of FILE... that name a removed v1 file or record.
v1names() {
  grep -n -E 'run_state([^_]|$)|lane_facts|brief[.]sh|ci_wait|deliver-change|sprint-planning|periodic-review|goals[.]md|sprints[.]tsv|metrics-(feature|backlog)|docs/findings|contributor-notes|brief-standard|/deliver([^-]|$)|agents/(contributor|planner|checker|security-reviewer|quality-reviewer|benchmark|merger|runner|retrospective)[.]md|lane histor' "$@"
}


# proc_repo DIR: a branch that changes only tools/workflow_guard.sh.
proc_repo() {
  rm -rf "$1" && mkdir -p "$1/tools" "$1/docs" && cd "$1" && git_q init -q && echo g > tools/workflow_guard.sh && echo r > README.md && echo m > docs/codebase-map.md &&
    commit_all "chore: base" && git_q tag base && echo g2 >> tools/workflow_guard.sh && commit_all "chore: guard"
  status=$?; cd "$root"; return $status
}
procgate() { proc_repo "$work/proc" > /dev/null 2>&1; (cd "$work/proc" && BASE=base sh "$here/gates.sh" docs 2>&1); }

group_origin2() {
  a='{"change":"c","branch":"chore/c"}'
  expect "origin2: the push runs the origin gate before the static gates" 0 'gates\.sh origin; [}]; [}] && sh \.\./\.\./\.git/workflow/c/tools/gates\.sh static && git push' flow2 happy "$a"
  expect "origin2: a change to the workflow guard alone needs a process doc" 1 'a process file changed' procgate
}


group_origin3() {
  a='{"change":"c","branch":"chore/c"}'
  expect "origin3: the push fetches main before the origin gate" 0 'git fetch -q origin main && sh \.\./\.\./\.git/workflow/c/tools/gates\.sh origin' flow2 happy "$a"
  expect "origin3: the docs gate counts open_pr.sh and scan_text.sh as process files" 0 '^ok$' sh -c "grep -q -F 'tools/(gates|agent_guard|workflow|workflow_guard|open_pr|scan_text|rules)' '$here/gates.sh' && echo ok"
}


# sprint_lanes_repo DIR SPRINT: a chore branch that changes both lane
# queues, and adds a change's plan.md when SPRINT is yes.
sprint_lanes_repo() {
  rm -rf "$1" && mkdir -p "$1/docs" "$1/openspec/changes/e" && cd "$1" && git_q init -q && echo d > docs/design.md &&
    printf '# Queue\n\n1. `a` (T2, estimated small): one.\n' > docs/queue-feature.md && printf '# Queue\n\n1. `b` (T2, estimated small): two.\n' > docs/queue-backlog.md &&
    commit_all "chore: base" && git_q tag base && git_q checkout -q -b chore/both &&
    printf '2. `c` (T2, estimated small): three.\n' >> docs/queue-feature.md && printf '2. `d` (T2, estimated small): four.\n' >> docs/queue-backlog.md &&
    { [ "$2" != yes ] || echo s > openspec/changes/e/plan.md; } && commit_all "chore: both"
  status=$?; cd "$root"; return $status
}
sprintlanes() { sprint_lanes_repo "$work/sl" "$1" > /dev/null 2>&1; (cd "$work/sl" && BASE=base sh "$here/docs_lint.sh" "$work/sl" 2>&1 | grep '^ok   queue\|^FAIL queue'); }

group_lanes2() {
  expect "lanes2: a planner branch adding a plan.md has both lanes linted" 0 '^ok   queue: 4 item' sprintlanes yes
  expect "lanes2: a branch changing both queues without a plan.md keeps its own lane" 0 'the backlog lane' sprintlanes no
}


# risky_repo DIR: a repository whose origin is a local bare repository
# and whose configuration sets remote.origin.uploadpack to a command that
# leaves a mark, a risky key the origin gate must refuse without running.
risky_repo() {
  rm -rf "$1" && mkdir -p "$1" && git_q init -q --bare "$1/origin.git" && git_q init -q "$1/wt" && cd "$1/wt" && echo a > a && commit_all "chore: a" &&
    git_q remote add origin "$1/origin.git" && git_q push -q origin HEAD:refs/heads/main && git_q fetch -q origin &&
    git_q config remote.origin.uploadpack "touch $1/MARK; git-upload-pack"
  status=$?; cd "$root"; return $status
}
riskygate() { risky_repo "$work/risky" > /dev/null 2>&1; (cd "$work/risky/wt" && BASE=origin/main sh "$here/gates.sh" origin > /dev/null 2>&1); test -e "$work/risky/MARK" && echo ran || echo refused; }

group_origin4() {
  a='{"change":"c","branch":"chore/c"}'
  expect "origin4: the origin gate refuses a risky key without running ls-remote with it" 0 '^refused$' riskygate
  expect "origin4: the push checks the configuration and hooks before its fetch" 0 'BASE=HEAD sh \.\./\.\./\.git/workflow/c/tools/gates\.sh origin && [{] [{] git fetch -q origin main && sh \.\./\.\./\.git/workflow/c/tools/gates\.sh origin; [}] > /dev/null 2>&1 [|][|]' flow2 happy "$a"
}

group_tidy3() {
  expect "tidy3: docs/workflow.md says the push runs the origin and static gates" 0 '^ok$' has "$root/docs/workflow.md" 'origin` and `static'
  expect "tidy3: the docs lint names the planner's branch among its both-lane cases" 0 '^ok$' has "$here/docs_lint.sh" 'adds a plan.md'
  expect "tidy3: the open-pr Action's comment names workflow.sh pr for pr.md" 0 '^0$' sh -c "grep -c -F '(tools/open_pr.sh write)' '$root/.github/workflows/open-pr.yml'; true"
  expect "tidy3: the workflow tests keep no unused lane helper" 0 '^0$' sh -c "grep -c -E '^(lanes_repo|bothlanes)[(][)]' '$here/workflow_test.sh'; true"
  expect "tidy3: the deferred or planned list records the backlog entries left on removed code" 0 '^ok$' sh -c "grep -q -F 'backlog entries whose only location is removed v1 code' '$(deferred_plan)' && echo ok"
}

# default_groups: the groups a plain run of this file runs.
default_groups() { sed -n 's/^for g in \${\*:-\(.*\)}; do$/\1/p' "$here/workflow_test.sh"; }

group_migration() {
  for g in deferred v1docs2 tidy3 refile v1-records v1-docs refs; do
    expect "migration: the one-time group $g runs only by name" 0 '^0$' sh -c "printf '%s\n' \$(sed -n 's/^for g in \\\${\\*:-\\(.*\\)}; do\$/\\1/p' '$here/workflow_test.sh') | grep -c -x -F '$g'; true"
  done
  expect "migration: no default group reads the README" 0 '^0$' sh -c "awk '/^group_(gates3|claude2)[(][)] [{]/,/^}\$/' '$here/workflow_test.sh' | grep -c -F '\$root/READ''ME.md'; true"
  expect "migration: the docs gate counts tools/rules.sh as a process file" 0 '^ok$' sh -c "grep -q -F 'open_pr|scan_text|rules)' '$here/gates.sh' && echo ok"
}

group_origin5() {
  a='{"change":"c","branch":"chore/c"}'
  expect "origin5: the first push checks configuration and hooks before anything else" 0 'cd tmp/\.deliver-c && : head a{39}[0-9a-f] && BASE=HEAD sh \.\./\.\./\.git/workflow/c/tools/gates\.sh origin && git fetch -q origin main && rm -rf \.\./\.\./\.git/workflow/c/tools && mkdir -p \.\./\.\./\.git/workflow/c && git archive FETCH_HEAD tools [|] tar -x -C \.\./\.\./\.git/workflow/c && [{] test' flow2 happy "$a"
  expect "origin5: the push after a merge of main checks them first too" 0 'cd tmp/\.deliver-c && : head a{39}[0-9a-f] && BASE=HEAD sh \.\./\.\./\.git/workflow/c/tools/gates\.sh origin && git fetch -q origin main && rm -rf \.\./\.\./\.git/workflow/c/tools && mkdir -p \.\./\.\./\.git/workflow/c && git archive FETCH_HEAD tools [|] tar -x -C \.\./\.\./\.git/workflow/c && test \\"[$][(]git rev-parse HEAD[)]\\" = ' flow2 conflict "$a"
}


# staged_plan_repo DIR: a chore branch that changes both queues and has
# a staged new plan.md.
staged_plan_repo() {
  rm -rf "$1" && mkdir -p "$1/docs" "$1/openspec/changes/c" && cd "$1" && git_q init -q && echo d > docs/design.md &&
    printf '# Queue\n\n1. `a` (T2, estimated small): one.\n' > docs/queue-feature.md && printf '# Queue\n\n1. `b` (T2, estimated small): two.\n' > docs/queue-backlog.md &&
    commit_all "chore: base" && git_q tag base && git_q checkout -q -b chore/both &&
    printf '2. `c` (T2, estimated small): three.\n' >> docs/queue-feature.md && printf '2. `d` (T2, estimated small): four.\n' >> docs/queue-backlog.md &&
    echo s > openspec/changes/c/plan.md && git_q add openspec/changes/c/plan.md
  status=$?; cd "$root"; return $status
}
stagedlanes() { staged_plan_repo "$work/ss" > /dev/null 2>&1; (cd "$work/ss" && BASE=base sh "$here/docs_lint.sh" "$work/ss" 2>&1 | grep '^ok   queue\|^FAIL queue'); }

group_tidy4() {
  expect "tidy4: moved3's lasting checks run by default" 0 '^1$' sh -c "printf '%s\n' \$(sed -n 's/^for g in \\\${\\*:-\\(.*\\)}; do\$/\\1/p' '$here/workflow_test.sh') | grep -c -x moved3; true"
  expect "tidy4: no check of the proposal stays in the default run" 0 '^0$' sh -c "grep -c -F 'migration: the proposal names the CLAUDE''.md change' '$here/workflow_test.sh'; true"
  expect "tidy4: a staged plan.md makes a planner branch" 0 '^ok   queue: 4 item' stagedlanes
}


group_simplify() {
  expect "simplify: gates.sh has no backlog gate" 0 '^0$' sh -c "grep -c -E '^gate_backlog|gate_backlog ;;' '$here/gates.sh'; true"
  expect "simplify: the conventions say the review loop sees a backlog removal" 0 '^ok$' has "$root/docs/conventions.md" 'the review loop sees any removal in the diff'
}

group_origin6() {
  a='{"change":"c","branch":"chore/c"}'
  expect "origin6: the fetch and origin gate run again once when main moved between them" 0 '[{] [{] git fetch -q origin main && sh \.\./\.\./\.git/workflow/c/tools/gates\.sh origin; [}] > /dev/null 2>&1 [|][|] [{] BASE=HEAD sh \.\./\.\./\.git/workflow/c/tools/gates\.sh origin && git fetch -q origin main && sh \.\./\.\./\.git/workflow/c/tools/gates\.sh origin' flow2 happy "$a"
  expect "origin6: the merge of main checks configuration and hooks first" 0 'cd tmp/\.deliver-c && : head a{39}[0-9a-f] && BASE=HEAD sh \.\./\.\./\.git/workflow/c/tools/gates\.sh origin && git fetch -q origin main && rm -rf \.\./\.\./\.git/workflow/c/tools && mkdir -p \.\./\.\./\.git/workflow/c && git archive FETCH_HEAD tools [|] tar -x -C \.\./\.\./\.git/workflow/c && [{] [{] git fetch -q origin main && sh \.\./\.\./\.git/workflow/c/tools/gates\.sh origin; [}] > /dev/null 2>&1 [|][|]' flow2 conflict "$a"
  expect "origin6: no tools test comment credits the removed checker" 0 '^0$' sh -c "grep -c -F 'so the checker runs it before the push' '$here/tools_test.sh'; true"
}

group_origin7() {
  a='{"change":"c","branch":"chore/c"}'
  expect "origin7: the merge of main runs the full origin gate after its fetch, before the merge" 0 'cd tmp/\.deliver-c && : head a{39}[0-9a-f] && BASE=HEAD sh \.\./\.\./\.git/workflow/c/tools/gates\.sh origin && git fetch -q origin main && rm -rf \.\./\.\./\.git/workflow/c/tools && mkdir -p \.\./\.\./\.git/workflow/c && git archive FETCH_HEAD tools [|] tar -x -C \.\./\.\./\.git/workflow/c && [{] [{] git fetch -q origin main && sh \.\./\.\./\.git/workflow/c/tools/gates\.sh origin; [}] > /dev/null 2>&1 [|][|]' flow2 conflict "$a"
  expect "origin7: the docs lint ignores an untracked sprint file" 0 '^0$' sh -c "grep -c -F 'ls-files --others' '$here/docs_lint.sh'; true"
}

group_origin8() {
  a='{"change":"c","branch":"chore/c"}'
  expect "origin8: the merge of main gates and fetches in a step of its own, before the merge" 0 '"runner: merge gates","runner: merge main"' flow2 conflict "$a"
  expect "origin8: the merge step itself starts with git merge" 0 "[{] $GITOFF cd tmp/\.deliver-c && git merge -q --no-ff --no-commit origin/main" flow2 conflict "$a"
  expect "origin8: the planner check counts only the branch's own commits" 0 '^ok$' has "$here/docs_lint.sh" '--diff-filter=A'
  expect "origin8: the workflow doc says what the runner reaches" 0 '^0$' sh -c "grep -c -F 'the runner reaches no network' '$root/docs/workflow.md'; true"
}

group_round10() {
  a='{"change":"c","branch":"chore/c"}'
  expect "round10: the guard's refusal names no removed tool" 0 '^0$' sh -c "grep -c -F 'push only through tools/run_state.sh push' '$here/agent_guard.sh'; true"
  expect "round10: CI's comment says what the workflow runs before its push" 0 '^0$' sh -c "grep -c -F 'push runs (FAST_STAGES, through make check-stage)' '$root/.github/workflows/ci.yml'; true"
}

# cases_repo DIR: a branch that only deletes a script under tools/.
cases_repo() {
  rm -rf "$1" && mkdir -p "$1/tools" && cd "$1" && git_q init -q && printf 'echo x\n' > tools/x.sh && echo t > tools/tools_test.sh && commit_all "chore: base" && git_q tag base &&
    git_q rm -q tools/x.sh && commit_all "chore: drop x"
  status=$?; cd "$root"; return $status
}
casesgate() { cases_repo "$work/cg" > /dev/null 2>&1; (cd "$work/cg" && BASE=base sh "$here/gates.sh" cases 2>&1); }
# dropped_sprint_repo DIR: a chore branch that changes both queues, adds a
# plan.md, and deletes it again.
dropped_sprint_repo() {
  sprint_lanes_repo "$1" yes > /dev/null 2>&1 && cd "$1" && git_q rm -q openspec/changes/e/plan.md && commit_all "chore: drop plan"
  status=$?; cd "$root"; return $status
}
droppedlanes() { dropped_sprint_repo "$work/ds" > /dev/null 2>&1; (cd "$work/ds" && BASE=base sh "$here/docs_lint.sh" "$work/ds" 2>&1 | grep '^ok   queue\|^FAIL queue'); }

group_round11() {
  a='{"change":"c","branch":"chore/c"}'
  expect "round11: no default group reads the README" 0 '^0$' sh -c "for g in \$(sed -n 's/^for g in \\\${\\*:-\\(.*\\)}; do\$/\\1/p' '$here/workflow_test.sh'); do fn=\$(echo \$g | tr - _); awk -v f=\"group_\$fn() {\" 'index(\$0,f)==1{on=1} on{print} on&&/^}\$/{exit}' '$here/workflow_test.sh'; done | grep -c -F '\$root/READ''ME.md'; true"
  expect "round11: a failed merge-gates step stops the run" 0 '"stopped":"merge of main' flow2 mgfail "$a"
  expect "round11: the guard's refusals name no removed tool" 0 '^0$' sh -c "grep -c -F 'tools/run_state.sh show\" ;;' '$here/agent_guard.sh'; true"
  expect "round11: a plan.md a later commit deleted makes no planner branch" 0 'the backlog lane' droppedlanes
  expect "round11: the docs lint header names the planner case" 0 '^ok$' has "$here/docs_lint.sh" 'a branch adding a plan.md'
  expect "round11: the cases gate ignores a deleted script" 0 '^ok   cases' casesgate
}

# refspec_repo DIR: a clone whose fetch refspec writes origin's main over a
# local branch.
refspec_repo() {
  risky_repo "$1" && cd "$1/wt" && git_q config --unset remote.origin.uploadpack && git_q config remote.origin.fetch '+refs/heads/main:refs/heads/chore/x'
  status=$?; cd "$root"; return $status
}
refspecgate() { refspec_repo "$work/rs" > /dev/null 2>&1; (cd "$work/rs/wt" && BASE=HEAD sh "$here/gates.sh" origin 2>&1); }

group_round12() {
  expect "round12: the check before the fetch refuses a refspec writing a local branch" 1 'remote[.]origin[.]fetch' refspecgate
  expect "round12: workflow.sh stages names build and FAST_STAGES for a code diff" 0 '^same$' sh -c "a=\$(sed -n 's/^FAST_STAGES := //p' '$root/Makefile'); grep -q -F \"echo \\\"build \$a\\\"\" '$here/workflow.sh' && echo same"
  expect "round12: the workflow doc claims no runner limit its guard lacks" 0 '^0$' sh -c "grep -c -F 'reaches origin ''only to' '$root/docs/workflow.md'; true"
}

group_round13() {
  expect "round13: the gates header says the refspec is checked for every base" 0 '^ok$' has "$here/gates.sh" 'default fetch refspec for'
  expect "round13: the origin gate's comment no longer limits the refspec to an origin base" 0 '^0$' sh -c "grep -c -F 'NAME: the default fetch ''refspec' '$here/gates.sh'; true"
}

group_round14() {
  expect "round14: no default group reads this change's records" 0 '^0$' sh -c "for g in \$(sed -n 's/^for g in \\\${\\*:-\\(.*\\)}; do\$/\\1/p' '$here/workflow_test.sh'); do fn=\$(echo \$g | tr - _); awk -v f=\"group_\$fn() {\" 'index(\$0,f)==1{on=1} on{print} on&&/^}\$/{exit}' '$here/workflow_test.sh'; done | grep -c -F 'remove-workflow''-v1/'; true"
}

# v1-design: the checks of this change's own records, by name only.
group_v1_design() {
  expect "v1-design: the proposal says it is outside the roadmap and what is out of scope" 0 '^ok$' sh -c "p=\$(cat '$root'/openspec/changes/remove-workflow-v1/proposal.md '$root'/openspec/changes/archive/*-remove-workflow-v1/proposal.md 2>/dev/null); printf '%s\\n' \"\$p\" | grep -q -F 'outside the roadmap' && printf '%s\\n' \"\$p\" | grep -q -F '## Out of scope' && echo ok"
  expect "simplify: the gates header and the OpenSpec config name every process script" 0 '^ok$' sh -c "sed -n '/^#   docs /,/^#   scenarios/p' '$here/gates.sh' | tr '\\n#' '  ' | tr -s ' ' | grep -q -F 'workflow.sh, workflow_guard.sh, open_pr.sh, scan_text.sh, and rules.sh' && grep -q -F 'workflow.sh, workflow_guard.sh, open_pr.sh, scan_text.sh, and rules.sh' '$root/openspec/config.yaml' && echo ok"
  expect "round13: the runner's global git configuration waits as a deferred or planned entry" 0 '^ok$' sh -c "grep -q -F \"Keep the runner's git off global configuration\" '$(deferred_plan)' && echo ok"
  expect "simplify: the design records that this change is pushed from the main session" 0 '^ok$' sh -c "cat '$root'/openspec/changes/remove-workflow-v1/design.md '$root'/openspec/changes/archive/*-remove-workflow-v1/design.md 2>/dev/null | grep -q -F 'pushed from the main session' && echo ok"
  expect "origin7: tasks 6.1 and 7.1 prove the gate gone" 0 '^2$' sh -c "cat '$root'/openspec/changes/remove-workflow-v1/tasks.md '$root'/openspec/changes/archive/*-remove-workflow-v1/tasks.md 2>/dev/null | grep -c -E '^- \[x\] (6\.1|7\.1) .*[(]gone: '"
  expect "origin8: each review round heads one section" 0 '^0$' sh -c "cat '$root'/openspec/changes/remove-workflow-v1/tasks.md '$root'/openspec/changes/archive/*-remove-workflow-v1/tasks.md 2>/dev/null | sed -n 's/^## [0-9]*[.] Review round //p' | sort | uniq -d | wc -l | tr -d ' '"
  expect "round10: the design records the decisions the reviews keep raising" 0 '^ok$' sh -c "d=\$(cat '$root'/openspec/changes/remove-workflow-v1/design.md '$root'/openspec/changes/archive/*-remove-workflow-v1/design.md 2>/dev/null); printf '%s' \"\$d\" | grep -q -F 'accepted risk' && printf '%s' \"\$d\" | grep -q -F 'lane isolation' && echo ok"
}

# onebranch_repo DIR: a clone with the single-branch refspec of a shallow clone.
onebranch_repo() {
  risky_repo "$1" && cd "$1/wt" && git_q config --unset remote.origin.uploadpack && git_q config remote.origin.fetch '+refs/heads/main:refs/remotes/origin/main'
  status=$?; cd "$root"; return $status
}
onebranchgate() { onebranch_repo "$work/ob" > /dev/null 2>&1; (cd "$work/ob/wt" && BASE=HEAD sh "$here/gates.sh" origin 2>&1); }

group_round16() {
  expect "round16: the workflow doc names no removed review command" 0 '^0$' sh -c "grep -c -F 'The full codebase review runs ''only' '$root/docs/workflow.md'; true"
}

otherbranchgate() { onebranch_repo "$work/obx" > /dev/null 2>&1; (cd "$work/obx/wt" && git_q config remote.origin.fetch '+refs/heads/chore/x:refs/remotes/origin/chore/x' && BASE=HEAD sh "$here/gates.sh" origin 2>&1); }

group_round17() {
  expect "round17: the origin gate takes only the refspecs the agent guard takes" 1 'remote[.]origin[.]fetch' otherbranchgate
  expect "round17: the docs gate takes a proposal keeping either of the other process docs" 0 '^ok$' sh -c "grep -q -F '! stays docs/conventions.md && ! stays docs/workflow.md' '$here/gates.sh' && echo ok"
  expect "round17: the planner check follows the branch's first parents" 0 '^ok$' has "$here/docs_lint.sh" 'git log --first-parent --no-merges'
}

group_round18() {
  expect "round18: the origin gate refuses a single-branch refspec, as the agent guard does" 1 'not the default refspec, the one the agent guard takes' onebranchgate
}

# behind_repo DIR: a branch that leaves the Makefile alone, behind a main
# that added a make target.
behind_repo() {
  rm -rf "$1" && mkdir -p "$1" && cd "$1" && git_q init -q && printf '## a: one\na:\n\techo a\n' > Makefile && commit_all "chore: a" && git_q branch -q base0 &&
    git_q checkout -q -b chore/x && echo x > x && commit_all "chore: x" && git_q checkout -q base0 && printf '## b: two\nb:\n\techo b\n' >> Makefile &&
    commit_all "chore: b" && git_q branch -q upstream && git_q checkout -q chore/x
  status=$?; cd "$root"; return $status
}
behindgate() { behind_repo "$work/bh" > /dev/null 2>&1; (cd "$work/bh" && BASE=upstream sh "$here/gates.sh" docs 2>&1); }

group_round20() {
  a='{"change":"c","branch":"chore/c"}'
  expect "round20: the docs gate passes a branch behind a main that added a target" 0 '^ok   docs' behindgate
  expect "round20: the planner check sees a sprint file a rename would pair" 0 '^ok$' has "$here/docs_lint.sh" 'git log --first-parent --no-merges --no-renames'
  expect "round20: the guard's header names no removed workflow" 0 '^0$' sh -c "grep -c -F 'ORIGIN_IDS in .claude/workflows/deliver''-change.js' '$here/agent_guard.sh'; true"
}

group_round21() {
  expect "round21: the workflow doc names the network tools the runner's guard refuses" 0 '^ok$' has "$root/docs/workflow.md" 'may run none of the network tools curl, wget, ssh, scp, nc, or gh'
  expect "round21: the lint takes a retired findings path with a trailing slash" 0 '^ok$' has "$here/docs_lint.sh" 'docs/findings(/|/[a-z0-9-]+'
  expect "round21: the guard cases name no removed push" 0 '^0$' sh -c "grep -c -F 'pushes only through tools/run_state.sh ''push' '$here/tools_test.sh'; true"
}

group_round22() {
  a='{"change":"c","branch":"chore/c"}'
  expect "round22: the push's first fetch and gate print nothing a retry replaces" 0 'gates\.sh origin; [}] > /dev/null 2>&1 [|][|] [{] BASE=HEAD sh \.\./\.\./\.git/workflow/c/tools/gates\.sh origin && git fetch -q origin main && sh \.\./\.\./\.git/workflow/c/tools/gates\.sh origin; [}]' flow2 happy "$a"
  expect "round22: the merge gates' first fetch and gate print nothing a retry replaces" 0 'origin && git fetch -q origin main && rm -rf \.\./\.\./\.git/workflow/c/tools && mkdir -p \.\./\.\./\.git/workflow/c && git archive FETCH_HEAD tools [|] tar -x -C \.\./\.\./\.git/workflow/c && [{] [{] git fetch -q origin main && sh \.\./\.\./\.git/workflow/c/tools/gates\.sh origin; [}] > /dev/null 2>&1 [|][|] [{] BASE=HEAD sh \.\./\.\./\.git/workflow/c/tools/gates\.sh origin && git fetch -q origin main && sh \.\./\.\./\.git/workflow/c/tools/gates\.sh origin; [}]; [}]; [}]; echo' flow2 conflict "$a"
}

# dirtymake_repo DIR: a branch whose committed Makefile matches the base,
# with an uncommitted new target in the working tree.
dirtymake_repo() {
  rm -rf "$1" && mkdir -p "$1" && cd "$1" && git_q init -q && printf '## a: one\na:\n\techo a\n' > Makefile && commit_all "chore: a" && git_q branch -q upstream &&
    git_q checkout -q -b chore/x && echo x > x && commit_all "chore: x" && printf '## b: two\nb:\n\techo b\n' >> Makefile
  status=$?; cd "$root"; return $status
}
dirtymakegate() { dirtymake_repo "$work/dm" > /dev/null 2>&1; (cd "$work/dm" && BASE=upstream sh "$here/gates.sh" docs 2>&1); }

group_round23() {
  expect "round23: the docs gate's hint names the forms it takes" 0 '^0$' sh -c "grep -c -F -- '- DOC: unchanged' '$here/gates.sh'; true"
  expect "round23: the docs gate compares committed targets only" 0 '^ok   docs' dirtymakegate
}

group_round24() {
  a='{"change":"c","branch":"chore/c"}'
  expect "round24: the whole first fetch and gate print nothing" 0 '[{] [{] git fetch -q origin main && sh \.\./\.\./\.git/workflow/c/tools/gates\.sh origin; [}] > /dev/null 2>&1 [|][|]' flow2 happy "$a"
}

# kept_doc_repo DIR DOC: a branch that changes tools/rules.sh, no process
# doc, and adds a proposal saying DOC stays unchanged.
kept_doc_repo() {
  rm -rf "$1" && mkdir -p "$1/tools" "$1/openspec/changes/x" && cd "$1" && git_q init -q && echo a > tools/rules.sh && commit_all "chore: a" && git_q branch -q upstream &&
    git_q checkout -q -b chore/x && echo b >> tools/rules.sh && printf '# Proposal\n\n- %s: unchanged, no step changes\n' "$2" > openspec/changes/x/proposal.md && commit_all "chore: x"
  status=$?; cd "$root"; return $status
}
keptdocgate() { kept_doc_repo "$work/kd" "$1" > /dev/null 2>&1; (cd "$work/kd" && BASE=upstream sh "$here/gates.sh" docs 2>&1); }

group_round25() {
  a='{"change":"c","branch":"chore/c"}'
  expect "round25: the retry checks configuration and hooks again before its fetch" 0 '[|][|] [{] BASE=HEAD sh \.\./\.\./\.git/workflow/c/tools/gates\.sh origin && git fetch -q origin main' flow2 happy "$a"
  expect "round25: the docs gate takes docs/workflow.md kept with a reason" 0 '^ok   docs' keptdocgate docs/workflow.md
  expect "round25: the docs gate takes docs/conventions.md kept with a reason" 0 '^ok   docs' keptdocgate docs/conventions.md
  expect "round25: the docs gate refuses a process change no doc covers" 1 'FAIL docs: a process file changed' keptdocgate docs/other.md
}

group_round26() {
  a='{"change":"c","branch":"chore/c"}'
  expect "round26: a merge of main with nothing to commit fails to the contributor, never loops" 0 'git merge -q --no-ff --no-commit origin/main && git commit -q' flow2 conflict "$a"
}

group_round27() {
  expect "round27: the stages help says the workflow runs the stages workflow.sh names" 0 '^ok$' has "$root/Makefile" 'the workflow runs those tools/workflow.sh stages names'
  expect "round27: RECORDS_RE leaves the retired backlog file out" 0 '^no$' sh -c '. "$1/rules.sh"; if printf "%s\n" "docs/backlog.md" | grep -q -E "^($RECORDS_RE)"; then echo yes; else echo no; fi' _ "$here"
}

group_round28() {
  expect "round28: open_pr.sh names no deferred v1 step" 0 '^0$' sh -c "grep -c -F 'deferred v1' '$here/open_pr.sh'; true"
}

# docpathlike_repo DIR: a branch that changes tools/rules.sh and a file
# whose name matches docs/conventions.md only as a pattern.
docpathlike_repo() {
  rm -rf "$1" && mkdir -p "$1/tools" "$1/docs" && cd "$1" && git_q init -q && echo a > tools/rules.sh && commit_all "chore: a" && git_q branch -q upstream &&
    git_q checkout -q -b chore/x && echo b >> tools/rules.sh && echo c > docs/conventionsXmd && commit_all "chore: x"
  status=$?; cd "$root"; return $status
}
docpathlikegate() { docpathlike_repo "$work/dp" > /dev/null 2>&1; (cd "$work/dp" && BASE=upstream sh "$here/gates.sh" docs 2>&1); }

group_round29() {
  expect "round29: the docs gate reads a doc's path as text, not a pattern" 1 'FAIL docs: a process file changed' docpathlikegate
  expect "round29: the removed-gates cases name only removed gates" 0 '^0$' sh -c "grep -c -F 'for g in backup ''findings' '$here/tools_test.sh'; true"
}

group_trim() {
  for p in read close merger runner; do
    expect "trim: the guard has no $p profile" 2 'no such profile' sh -c "printf '{}' | CLAUDE_PROJECT_DIR=/w sh '$here/agent_guard.sh' $p"
  done
  expect "trim: the guard names no removed v1 tool" 0 '^0$' sh -c "grep -c -E 'run_''state[.]sh|lane_''facts[.]sh|ci_''wait[.]sh|build/''pipeline|merge_''tool|MERGE_''GATES' '$here/agent_guard.sh'; true"
  expect "trim: open_pr.sh has no write or message step" 0 '^0$' sh -c "grep -c -E '^  (write|message)[)]' '$here/open_pr.sh'; true"
  expect "trim: the tools tests call no removed guard profile" 0 '^0$' sh -c "grep -c -E 'guard (read|close|merger|runner) ' '$here/tools_test.sh'; true"
}


group_rename() {
  for f in .claude/workflows/deliver.js .claude/agents/contributor.md .claude/agents/planner.md .claude/agents/runner.md .claude/agents/merger.md tools/workflow.sh tools/workflow_guard.sh tools/workflow_test.sh docs/workflow.md; do
    expect "rename: $f exists" 0 '^ok$' sh -c "test -f '$root/$f' && echo ok"
  done
  expect "rename: no file but the records names a v2 path" 0 '^$' sh -c "cd '$root' && git grep -l -E 'v2''_guard|v2''_test|tools/v2''[.]sh|deliver''-v2|workflow''-v2[.]md|v2''-(contributor|merger|planner|runner)|build/''v2|[.]git/''v2|tmp/[.]''v2-|V2''_STATE' -- . ':!openspec/changes/archive' ':!docs/backlog'; true"
}

# hookorigin URL: the contributor's hook line, its origin set to URL in a
# throwaway repository holding a local repository at ./https, exit status
# and output of its check alone (the fetch stubbed out).
hookorigin() {
  rm -rf "$work/ho" && mkdir -p "$work/ho" && git_q init -q "$work/ho" && git -C "$work/ho" config remote.origin.url "$1" || return 9
  line=$(sed -n "s/^ *command: '\\(.*\\)'\$/\\1/p" "$root/.claude/agents/contributor.md" | head -n 1 | sed 's/;d=\$(mktemp -d).*/;echo origin passes/')
  printf '{}' | CLAUDE_PROJECT_DIR="$work/ho" sh -c "$line" 2>&1
}

group_round1() {
  for u in https 'https:o/carat' 'https::x' 'https:' 'https:/''//x'; do
    expect "round1: a hook refuses the origin $u" 2 'origin is not hosted' hookorigin "$u"
  done
  expect "round1: the merger's description reads whole" 0 '^0$' sh -c "grep -c -F 'a the workflow' '$root/.claude/agents/merger.md'; true"
  expect "round1: the tools tests' map entry names no removed helper" 0 '^0$' sh -c "grep -c -F 'runstate' '$root/docs/codebase-map.md'; true"
}

group_keeppin() {
  expect "keeppin: every agent hook line pins origin by its digest" 0 '^5$' sh -c "cat '$root'/.claude/agents/*.md | grep -c -E '^ *command: .* in [0-9a-f]''{40}[)];;[*][)]echo origin is not hosted'; true"
  expect "keeppin: the guard's header describes the pin" 0 '^ok$' has "$here/agent_guard.sh" 'The hook line pins origin by digest'
  expect "keeppin: the tools tests check the one pinned digest" 0 '^ok$' has "$here/tools_test.sh" 'every hook line carries the one pinned digest'
}

group_round2() {
  expect "round2: the docs lint retires no live agent" 0 '^0$' sh -c "grep '^RETIRED_V1=' '$here/docs_lint.sh' | grep -c -E '[(|](contributor|planner|merger|runner)[|)]'; true"
  expect "round2: the stage comment names what tools-test covers" 0 '^0$' sh -c "grep -c -F 'workflow of the delivery workflow' '$root/Makefile'; true"
}

group_round3b() {
  expect "round3b: the workflow's temporary directories carry no v2 name" 0 '^0$' sh -c "grep -c -E 'v2''(tdd|test)[.]X' '$here/workflow.sh' '$here/workflow_test.sh' | awk -F: '{ n += \$2 } END { print n }'"
  expect "round3b: no by-name migration group fails at the head" 0 '^ok$' sh -c "sh '$here/workflow_test.sh' \$(sed -n 's/^# moves, so the default run never fails on them: \(.*\)[.]\$/\1/p' '$here/workflow_test.sh') > /dev/null && echo ok"
  expect "round3b: the backlog entry, deferred or planned, names the agent paths the rename reused" 0 '^ok$' sh -c "grep -q -F 'the four agent files the rename reused' '$(deferred_plan)' && echo ok"
}

group_round4b() {
  expect "round4b: no temporary file of the workflow carries a v2 name" 0 '^0$' sh -c "cat '$here/workflow.sh' '$here/workflow_test.sh' '$here/workflow_guard.sh' | grep -c -E '/v2''[a-z]*[.]X'; true"
}

group_round5b() {
  expect "round5b: the contributor cannot remove the build directory itself" 2 'a write of the build directory itself' sh -c "printf '{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"rm -rf build\"}}' | CLAUDE_PROJECT_DIR=/w sh '$here/agent_guard.sh' contributor"
  expect "round5b: the backlog entry, deferred or planned, names the profiles and steps this change removed" 0 '^ok$' sh -c "grep -q -F 'the read, close, merger, and runner profiles of' '$(deferred_plan)' && echo ok"
}

# defaultreads TEXT: how many lines of the default groups hold TEXT.
defaultreads() {
  for g in $(sed -n 's/^for g in ${[*]:-\(.*\)}; do$/\1/p' "$here/workflow_test.sh"); do
    fn=$(echo "$g" | tr - _); awk -v f="group_$fn() {" 'index($0,f)==1{on=1} on{print} on&&/^}$/{exit}' "$here/workflow_test.sh"
  done | grep -c -F -e "$1"; true
}

# round15: by name only, since it reads this change's records.
group_round15() {
  expect "round15: no default group reads the OpenSpec config" 0 '^0$' defaultreads 'openspec/config''.yaml'
  expect "round15: no default group pins a deferred entry" 0 '^0$' defaultreads '## Keep the runner'
  expect "round15: the design says CI runs no gates" 0 '^ok$' sh -c "cat '$root'/openspec/changes/remove-workflow-v1/design.md '$root'/openspec/changes/archive/*-remove-workflow-v1/design.md 2>/dev/null | grep -q -F 'CI runs no gates' && echo ok"
  expect "round15: the proposal says what changed in agent_guard.sh" 0 '^ok$' sh -c "cat '$root'/openspec/changes/remove-workflow-v1/proposal.md '$root'/openspec/changes/archive/*-remove-workflow-v1/proposal.md 2>/dev/null | grep -q -F 'only its refusal text changes' && echo ok"
}


# config_quotes FILE: ok when no single-quoted list item of the YAML file
# holds a bare apostrophe (one not doubled), which ends the scalar early.
config_quotes() {
  awk -v q="'" '
    index($0, "- " q) && $0 ~ /^[ ]*- / {
      s = $0
      sub(/^[ ]*- /, "", s)
      if (substr(s, 1, 1) != q) next
      s = substr(s, 2)
      if (substr(s, length(s), 1) != q) { print "line " NR ": the scalar does not end in a quote"; bad = 1; next }
      s = substr(s, 1, length(s) - 1)
      gsub(q q, "", s)
      if (index(s, q) > 0) { print "line " NR ": a bare apostrophe ends the scalar"; bad = 1 }
    }
    END { if (!bad) print "ok"; exit bad }
  ' "$1"
}

group_config_yaml() {
  d="$work/cy"
  mkdir -p "$d"
  printf "x:\n  - 'it''s fine'\n  - 'no quote'\n" > "$d/good.yaml"
  printf "x:\n  - 'the reviewer's round'\n" > "$d/bad.yaml"
  expect "config-yaml: a doubled apostrophe passes the check" 0 '^ok$' config_quotes "$d/good.yaml"
  expect "config-yaml: a bare apostrophe fails the check" 1 'a bare apostrophe ends the scalar' config_quotes "$d/bad.yaml"
  expect "config-yaml: no single-quoted item of the OpenSpec config holds a bare apostrophe" 0 '^ok$' config_quotes "$root/openspec/config"'.yaml'
}

# scriptsubjects ARGS: the commit subjects the workflow's own commands carry
# in a happy run, each with its length, or the long ones named.
scriptsubjects() {
  flow2 happy "$1" | node -e '
    const r = JSON.parse(require("fs").readFileSync(0, "utf8"))
    const subjects = []
    for (const c of r.commands) for (const m of c.matchAll(/git commit -q -m "([^"]*)"/g)) subjects.push(m[1])
    const long = subjects.filter((x) => x.length > 72)
    if (subjects.length < 2) { console.log("too few script subjects: " + subjects.length); process.exit(1) }
    if (long.length > 0) { console.log("long script subject: " + long[0]); process.exit(1) }
    console.log("ok " + subjects.length + ": " + subjects.join(" | "))
  '
}

group_script_subjects() {
  n=a-change-name-of-sixty-characters-which-is-far-too-long-for-a-subject
  a='{"change":"'$n'","branch":"chore/c"}'
  expect "script-subjects: a change name of 60 characters leaves every script commit subject within 72 characters" 0 '^ok [0-9]+: ' scriptsubjects "$a"
  expect "script-subjects: the outcome commit subject names no change" 0 ': docs[(]deferred[)]: defer the unfinished tasks( [|]|$)' scriptsubjects "$a"
  expect "script-subjects: the pull request text commit subject names no change" 0 '[|] docs: add the pull request text$' scriptsubjects "$a"
}

group_settled_long() {
  a='{"change":"c","branch":"chore/c"}'
  expect "settled-long: a settled title of 5000 characters that matches no task stops the run" 0 '"stopped":"settled finding\(s\) with no ticked \[review\] task proved by a test and no title in args\.decided: Long settled title' flow2 settledlong "$a"
  expect "settled-long: the archive is not reached for such a title" 0 '^0$' flow2count '"contributor: archive"' settledlong "$a"
}

group_map_no_hook() {
  expect "map-no-hook: the settings still allow the gh api squash merge and deny gh pr merge" 0 '^ok$' sh -c "grep -q -F 'merge_method=squash' '$root/.claude/settings.json' && grep -q -F 'Bash(gh pr merge:*)' '$root/.claude/settings.json' && echo ok"
}

group_settled_stop() {
  a='{"change":"c","branch":"chore/c"}'
  expect "settled-stop: the stop names a ticked [review] task proved by a test and a title in args.decided" 0 '"stopped":"settled finding\(s\) with no ticked \[review\] task proved by a test and no title in args\.decided: Distinct settled finding title' flow2 settledbare "$a"
  expect "settled-stop: a Decided entry of tasks.md the user wrote is not said to be missing" 0 '^0$' flow2count 'no Decided by the user entry' settleddecided "$a"
  expect "settled-stop: a ticked task whose proof is gone gets the same stop, which no longer says it has no [review] task" 0 '^0$' flow2count 'with no \[review\] task and' settledgone "$a"
  expect "settled-stop: deliver.js holds no stop text naming a Decided by the user entry" 1 '^$' grep -F 'no Decided by the user entry' "$wf"
}

group_proposal_round8() {
  p=$(proposal_file)
  expect "proposal-round8: the proposal records the eighth review loop's task 15.1" 0 '^ok$' has "$p" "The eighth review loop added task 15.1"
  expect "proposal-round8: the bullet says the settled check prints the position of each missing title" 0 '^ok$' has "$p" "printing the position of each missing title"
}

group_map_reviewer() {
  g="$root/tools/workflow_guard.sh"
  expect "map-reviewer: the guard header names the message file the merger writes" 0 '^ok$' has "$g" 'build/workflow/NAME/message'
  expect "map-reviewer: the guard header names the one gh api PUT merge call" 0 '^ok$' has "$g" 'holding only gh api -X PUT'
  expect "map-reviewer: the workflow_guard.sh header names the reviewer" 0 '^ok$' has "$g" 'the contributor, planner, and reviewer run the contributor'
  expect "map-reviewer: the workflow_guard.sh header no longer names the contributor and planner alone" 1 '^$' grep -F 'the contributor and planner run the contributor' "$g"
}

# cguard TOOL INPUT: tools/agent_guard.sh contributor on a tool call whose
# input is the JSON object INPUT, the project /w.
cguard() {
  printf '{"tool_name":"%s","tool_input":%s}' "$1" "$2" | CLAUDE_PROJECT_DIR=/w sh "$here/agent_guard.sh" contributor
}

group_message_write() {
  m=tmp/.deliver-c/build/workflow/c/message
  expect "message-write: the contributor cannot redirect into the merger's message file" 2 "the merger's message file" cguard Bash "{\"command\":\"echo x > $m\"}"
  expect "message-write: it cannot write it with the Write tool" 2 "the merger's message file" cguard Write "{\"file_path\":\"/w/$m\",\"content\":\"x\"}"
  expect "message-write: it cannot edit it with the Edit tool" 2 "the merger's message file" cguard Edit "{\"file_path\":\"/w/$m\",\"old_string\":\"a\",\"new_string\":\"b\"}"
  expect "message-write: it cannot copy a file onto it" 2 "the merger's message file" cguard Bash "{\"command\":\"cp README $m\"}"
  expect "message-write: it cannot move a file onto it" 2 "the merger's message file" cguard Bash "{\"command\":\"mv README $m\"}"
  expect "message-write: it cannot touch it" 2 "the merger's message file" cguard Bash "{\"command\":\"touch $m\"}"
  expect "message-write: it cannot remove it" 2 "the merger's message file" cguard Bash "{\"command\":\"rm $m\"}"
  expect "message-write: it cannot reach it by a path with a step into its own directory" 2 "the merger's message file" cguard Bash "{\"command\":\"echo x > tmp/.deliver-c/build/workflow/c/./message\"}"
  expect "message-write: it cannot write the file of another delivery either" 2 "the merger's message file" cguard Bash "{\"command\":\"echo x > tmp/.deliver-d/build/workflow/d/message\"}"
  expect "message-write: it still writes the body of the pull request next to it" 0 '^$' cguard Bash '{"command":"echo x > tmp/.deliver-c/build/workflow/c/body.md"}'
  expect "message-write: it still writes the title file next to it" 0 '^$' cguard Write '{"file_path":"/w/tmp/.deliver-c/build/workflow/c/title","content":"x"}'
  expect "message-write: it still writes a file named message elsewhere" 0 '^$' cguard Bash '{"command":"echo x > docs/message"}'
  expect "message-write: the guard header names the message file" 0 '^ok$' has "$here/agent_guard.sh" "the merger's message file"
  expect "message-write: workflow.md says the contributor profile refuses every write of the message file" 0 '^ok$' has "$root/docs/workflow.md" 'refuses every write of that message file'
}

# archivefix ROOTDIR: a copy of what the helpers read, with the change's
# files in the archive of 2026-12-03 and a sibling archive of the planner's
# change of the same date, whose name ends in the change's, holding files
# that say none of what the change's do (and, in its design, what no-hook
# refuses), so only the exact name finds the change's own.
archivefix() {
  d=$1
  mkdir -p "$d/tools" "$d/docs" "$d/.claude" "$d/openspec/changes/archive/2026-12-03-workflow-fixes" "$d/openspec/changes/archive/2026-12-03-plan-workflow-fixes"
  cp "$here/workflow_test.sh" "$d/tools/" && cp "$root/CLAUDE.md" "$d/" && cp "$root/docs/codebase-map.md" "$root/docs/workflow.md" "$d/docs/" && cp "$root/.claude/settings.json" "$d/.claude/"
  for f in proposal.md design.md tasks.md; do
    cp "$root/openspec/changes/workflow-fixes/$f" "$d/openspec/changes/archive/2026-12-03-workflow-fixes/$f" 2>/dev/null ||
      cp "$root"/openspec/changes/archive/????-??-??-workflow-fixes/$f "$d/openspec/changes/archive/2026-12-03-workflow-fixes/$f"
  done
  printf '# Plan\n\nnothing of the change here\n' > "$d/openspec/changes/archive/2026-12-03-plan-workflow-fixes/proposal.md"
  printf '# Tasks\n\n- [x] 3.1 unrelated (test: sh t)\n' > "$d/openspec/changes/archive/2026-12-03-plan-workflow-fixes/tasks.md"
  printf '# Design\n\na project hook on Bash runs the merger guard\n' > "$d/openspec/changes/archive/2026-12-03-plan-workflow-fixes/design.md"
}

group_archive_glob() {
  d="$work/ag"
  archivefix "$d"
  expect "archive-glob: review-loop-claude reads the change's proposal beside the planner's archive" 0 '^5/5 passed$' sh "$d/tools/workflow_test.sh" review-loop-claude
  expect "archive-glob: proposal-line28 reads the change's proposal beside the planner's archive" 0 '^3/3 passed$' sh "$d/tools/workflow_test.sh" proposal-line28
  expect "archive-glob: proposal-round8 reads the change's proposal beside the planner's archive" 0 '^2/2 passed$' sh "$d/tools/workflow_test.sh" proposal-round8
  expect "archive-glob: tasks-superseded reads the change's tasks beside the planner's archive" 0 '^8/8 passed$' sh "$d/tools/workflow_test.sh" tasks-superseded
  expect "archive-glob: no-hook reads the change's design and proposal beside the planner's archive" 0 '^9/9 passed$' sh "$d/tools/workflow_test.sh" no-hook
  expect "archive-glob: the proposal-archived fixture holds the planner's sibling archive" 0 '^ok$' has "$here/workflow_test.sh" "mkdir -p \"\$d/openspec/changes/archive/2026-12-03-plan-workflow-fixes\""
  expect "archive-glob: no helper globs the archive by a bare star before the change's name" 1 '^$' grep -E 'archive/[*]-workflow-fixes' "$here/workflow_test.sh"
}

# listed WHICH WORD: how many times WORD stands in the default list of
# groups (WHICH default) or in the by-name list of the migration comment
# (WHICH byname), as a whole word.
listed() {
  case "$1" in
    default) sed -n 's/^for g in ${[*]:-\(.*\)}; do$/\1/p' "$here/workflow_test.sh" ;;
    byname) sed -n 's/^# moves, so the default run never fails on them: \(.*\)[.]$/\1/p' "$here/workflow_test.sh" ;;
  esac | tr ' ' '\n' | grep -c -x -F -e "$2"; true
}

group_config_by_name() {
  expect "config-by-name: no default group is config-yaml, which reads a file outside the tools scope" 0 '^0$' listed default config-yaml
  expect "config-by-name: config-yaml stands in the by-name list of the migration comment" 0 '^1$' listed byname config-yaml
  expect "config-by-name: the group config-yaml still passes by name" 0 '^3/3 passed$' sh "$here/workflow_test.sh" config-yaml
}

group_max_reviews() {
  a='{"change":"c","branch":"chore/c"}'
  expect "max-reviews: deliver.js sets MAX_REVIEWS to 10" 0 '^ok$' has "$wf" 'const MAX_REVIEWS = 10'
  expect "max-reviews: the run stops after 10 rounds with findings left, naming the limit" 0 '"stopped":"findings left after 10 review rounds' flow2 stuckreview "$a"
  expect "max-reviews: docs/workflow.md says at most 10 rounds" 0 '^ok$' has "$root/docs/workflow.md" 'no finding, at most 10 rounds'
  expect "max-reviews: contributor.md says at most 10 rounds" 0 '^ok$' has "$root/.claude/agents/contributor.md" 'no finding, at most 10 rounds'
  expect "max-reviews: the proposal says at most 10 rounds" 0 '^ok$' has "$(proposal_file)" 'no finding, at most 10 rounds'
  expect "max-reviews: no doc, agent file, or proposal names the old limit of 5 rounds" 1 '^$' grep -F -e 'at most 5 rounds' "$root/docs/workflow.md" "$root/.claude/agents/contributor.md" "$(proposal_file)"
}

group_proposal_round9() {
  p=$(proposal_file)
  expect "proposal-round9: the proposal records the ninth review loop's tasks 16.1 to 16.3" 0 '^ok$' has "$p" "The ninth review loop added three tasks (16.1 to 16.3)"
  expect "proposal-round9: the bullet says the merger's message file is closed to every other agent" 0 '^ok$' has "$p" "the contributor profile of tools/agent_guard.sh refuses every write of the merger's message file"
  expect "proposal-round9: the bullet says the archive glob is exact" 0 '^ok$' has "$p" "exact dated archive name"
  expect "proposal-round9: the bullet says config-yaml runs by name" 0 '^ok$' has "$p" "config-yaml runs by name"
  expect "proposal-round9: the bullet says the user raised the review limit to 10 rounds (16.4)" 0 '^ok$' has "$p" "MAX_REVIEWS to 10 (16.4)"
}

# quiet_expect [ENV=VALUE] ...: the expect and verdict functions of
# tools/tools_test.sh, cut out of that file and run on one passing and one
# failing case with no pool (pool_fits refuses every command and pool_quiet
# waits for nothing), so the whole file (minutes of work) does not run.
quiet_expect() {
  fn=$(sed -n -e '/^expect() {$/,/^}$/p' -e '/^verdict() {$/,/^}$/p' "$here/tools_test.sh")
  env "$@" sh -c "passed=0 total=0; pool_fits() { return 1; }; pool_quiet() { :; }; $fn
expect 'a passing case' 0 '^a\$' echo a
expect 'a failing case' 0 '^b\$' echo a" _
}

# quiet_count [ENV=VALUE]: how many lines of quiet_expect name the passing case.
quiet_count() { quiet_expect "$@" | grep -c -F 'passing case'; true; }

group_tools_quiet() {
  expect "tools-quiet: a passing case of tools_test.sh prints no line by default" 0 '^0$' quiet_count TOOLS_TEST_VERBOSE=
  expect "tools-quiet: a failing case of tools_test.sh still prints its FAIL line by default" 0 '^FAIL a failing case' quiet_expect TOOLS_TEST_VERBOSE=
  expect "tools-quiet: TOOLS_TEST_VERBOSE=1 prints the ok line of a passing case" 0 '^ok   a passing case$' quiet_expect TOOLS_TEST_VERBOSE=1
  expect "tools-quiet: the header of tools_test.sh names TOOLS_TEST_VERBOSE" 0 '^ok$' has "$here/tools_test.sh" 'TOOLS_TEST_VERBOSE=1'
}

# The code map is a table of contents (layers, context groups, names), so
# it describes no tool and no class: the groups that once read a tool's
# description in it read the tool itself, and each of those still passes.
group_map_contents() {
  m="$root/docs/codebase-map.md"
  expect "map-contents: every group that pinned map text passes on the table of contents" 0 '^ok$' sh -c "sh '$here/workflow_test.sh' map-agents review-loop-docs map-no-hook map-reviewer message-write tools-quiet tidy3 > /dev/null && echo ok"
  expect "map-contents: the map lists the guards and the workflow script as entries" 0 '^ok$' sh -c "grep -c -x -F -e '- \`tools/agent_guard.sh\`' -e '- \`tools/workflow_guard.sh\`' -e '- \`tools/workflow.sh\`' -e '- \`tools/tools_test.sh\`' '$m' | grep -x 4 > /dev/null && echo ok"
  expect "map-contents: the map lists the agents and the workflow of .claude as one entry each" 0 '^ok$' sh -c "grep -c -x -F -e '- \`.claude/agents/\`' -e '- \`.claude/workflows/deliver.js\`' '$m' | grep -x 2 > /dev/null && echo ok"
  expect "map-contents: the map describes no tool's behavior" 1 '^$' grep -F -e 'its five agents' -e 'the allowed gh api squash merge' -e 'reads GitHub with four fixed' -e 'adds a sprint file' -e 'TOOLS_TEST_VERBOSE' -e 'the merger waits' "$m"
}

# by name only: the README is outside the tools scope
group_max_reviews_readme() {
  expect "max-reviews-readme: README.md says at most 10 rounds" 0 '^ok$' has "$root/README.md" 'at most 10 rounds'
  expect "max-reviews-readme: README.md names no limit of 5 rounds" 1 '^$' grep -F -e 'at most 5 rounds' "$root/README.md"
}

# The runner's tool sometimes appends "[exited with code N]" after the
# command's own output: the run-exit line is the one before it.
group_runner_exit_line() {
  runner() { js "runnerResult" "runnerResult($1)"; }
  expect "runner-exit-line: a run-exit 0 before a trailing exited line is ok" 0 '"ok":true,"exit":0' runner "{ exit: 0, output: 'preflight check: ok\\nrun-exit=0\\n[exited with code 0]' }"
  expect "runner-exit-line: a run-exit 1 before a trailing exited line decides, not the exited line" 0 '"ok":false,"exit":1' runner "{ exit: 0, output: 'refused: x\\nrun-exit=1\\n[exited with code 0]' }"
  expect "runner-exit-line: the output comes back without the run-exit and exited lines" 0 '"output":"refused: x"' runner "{ exit: 1, output: 'refused: x\\nrun-exit=1\\n[exited with code 1]\\n' }"
  expect "runner-exit-line: two trailing exited lines are dropped too" 0 '"ok":true' runner "{ exit: 0, output: 'ok\\nrun-exit=0\\n[exited with code 0]\\n[exited with code 0]' }"
  expect "runner-exit-line: an exited line with no run-exit line before it still fails closed" 0 '"ok":false,"exit":null' runner "{ exit: 0, output: 'ok\\n[exited with code 0]' }"
  expect "runner-exit-line: output after the exited line still fails closed" 0 '"ok":false,"exit":null' runner "{ exit: 0, output: 'run-exit=0\\n[exited with code 0]\\nmore' }"
}

# A runner answer without its run-exit line is run once more; a second
# such answer still fails closed.
group_runner_exit_retry() {
  a='{"change":"c","branch":"chore/c"}'
  expect "runner-exit-retry: an open count answered without run-exit runs once more" 0 '"contributor: propose","runner: open","runner: open","contributor: apply 1"' flow2 dropopen "$a"
  expect "runner-exit-retry: the count is read from the second answer and the run goes on to the merge" 0 '"merged: abc"' flow2 dropopen "$a"
  expect "runner-exit-retry: the run is not stopped by the dropped line" 0 '^0$' flow2count '"stopped":' dropopen "$a"
  expect "runner-exit-retry: a settled check answered without run-exit runs once more" 0 '"runner: settled","runner: settled"' flow2 settleddrop "$a"
  expect "runner-exit-retry: the settled finding is settled from the second answer" 0 '"contributor: archive".*1 finding\(s\) settled' flow2 settleddrop "$a"
  expect "runner-exit-retry: the settled run is not stopped" 0 '^0$' flow2count '"stopped":' settleddrop "$a"
  expect "runner-exit-retry: a second answer without run-exit still fails closed" 0 '"stopped":"the open tasks could not be counted"' flow2 dropopentwice "$a"
  expect "runner-exit-retry: no third attempt follows the second" 0 '"contributor: propose","runner: open","runner: open"\]' flow2 dropopentwice "$a"
}

# flowcmd SCENARIO ARGS LABEL: the command of flow2's first runner start
# labelled LABEL (the runner starts and the commands come in one order).
flowcmd() {
  flow2 "$1" "$2" | node -e '
    const r = JSON.parse(require("fs").readFileSync(0, "utf8"))
    const i = r.labels.filter((l) => /^runner: /.test(l)).indexOf(process.argv[1])
    if (i < 0) { console.log("no runner start " + process.argv[1]); process.exit(1) }
    // the preamble that turns the global git configuration off is read whole by deferred-git-config
    console.log(r.commands[i].replace(/^([{(]) export GIT_CONFIG_GLOBAL=[^;]*; /, "$1 "))' "$3"
}
# runnerguard COMMAND: tools/workflow_guard.sh's runner profile on COMMAND.
runnerguard() {
  node -e 'process.stdout.write(JSON.stringify({ tool_name: "Bash", tool_input: { command: process.argv[1], description: "d" } }))' "$1" | sh "$here/workflow_guard.sh" runner
}
# jsstr NAMES EXPR: the string EXPR of deliver.js gives, unquoted.
jsstr() { js "$1" "$2" | node -e 'console.log(JSON.parse(require("fs").readFileSync(0, "utf8")))'; }
# tdd_detach DIR: runs deliver.js's detached tdd start in DIR on a stub tool
# that sleeps 2 seconds, prints what the start printed and whether the run
# was still going when the start returned, then waits for the log.
tdd_detach() {
  mkdir -p "$1/build" && printf 'sleep 2; echo "confirmed 1.1 $*"\n' > "$1/tool.sh"
  cmd=$(jsstr "tddStart" "tddStart('sh tool.sh', 'c', 'build/t.log', 'build/tdd.pgid')") || return 1
  (cd "$1" && sh -c "$cmd")
  grep -q '^run-exit=' "$1/build/t.log" 2>/dev/null || echo "still going"
  for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do grep -q '^run-exit=' "$1/build/t.log" 2>/dev/null && break; sleep 0.5; done
  cat "$1/build/t.log"
}
# tdd_wait DIR LOG [HEAD]: deliver.js's tdd wait of 1 second in a repository
# DIR on a log holding LOG (printf text), for HEAD (default DIR's head), the
# run's group file naming a live group, the test's own.
tdd_wait() {
  [ -d "$1/.git" ] || { git_q init -q "$1" && git_q -C "$1" commit -q --allow-empty -m init; }
  printf "$2" > "$1/t.log"
  ps -o pgid= -p $$ | tr -d ' ' > "$1/t.pgid"
  h=${3:-$(git -C "$1" rev-parse HEAD)}
  cmd=$(jsstr "tddWait" "tddWait('$h', 't.log', 1, 't.pgid')") || return 1
  (cd "$1" && sh -c "$cmd")
}
# tdd_wait_line DIR LOG HEAD: tdd_wait's output and exit on one line.
tdd_wait_line() { out=$(tdd_wait "$@" 2>&1); printf '%s exit %s\n' "$out" "$?" | tr '\n' ' '; }
# tdd_detach_line DIR: tdd_detach's output on one line.
tdd_detach_line() { tdd_detach "$1" | tr '\n' ' '; }
# tdd_start_cmd ARGS: the tdd start command of a happy run, its leading brace dropped.
tdd_start_cmd() { flowcmd happy "$1" 'runner: tdd start' | sed 's/^[{] //'; }
# tdd_guarded ARGS: ok when the tdd start and wait commands pass the runner guard.
tdd_guarded() { s=$(flowcmd happy "$1" 'runner: tdd start') && w=$(flowcmd happy "$1" 'runner: tdd wait 1') && runnerguard "$s" && runnerguard "$w" && echo ok; }

group_tdd_detached() {
  a='{"change":"c","branch":"chore/c"}'
  expect "tdd-detached: verify starts the proof, then waits on it, before the outcome" 0 '"runner: gates start","runner: gates wait 1","runner: tdd start","runner: tdd wait 1","runner: outcome"' flow2 happy "$a"
  expect "tdd-detached: the start runs main's copy of tdd detached into a log named after the head under the state directory" 0 "^cd tmp/\.deliver-c && : head a{39}1 && [{] .* [}] && rm -f build/workflow/c/tdd-a{12}\.log build/workflow/c/tdd\.pgid && [{] setsid nohup sh -c 'echo [\$][\$] > build/workflow/c/tdd\.pgid; sh \.\./\.\./\.git/workflow/c/tools/workflow\.sh tdd c > build/workflow/c/tdd-a{12}\.log 2>&1; echo \"run-exit=[\$][?]\" >> build/workflow/c/tdd-a{12}\.log; [^']*' > /dev/null 2>&1 < /dev/null & [}] && echo started" tdd_start_cmd "$a"
  expect "tdd-detached: a wait checks the head under proof and polls the log at most 540 seconds" 0 'test "[$][(]git rev-parse HEAD[)]" = a{39}1 && f=build/workflow/c/tdd-a{12}\.log && for s in [$][(]seq 1 540[)]' flowcmd happy "$a" 'runner: tdd wait 1'
  expect "tdd-detached: the start and a wait pass the runner's guard" 0 '^ok$' tdd_guarded "$a"
  expect "tdd-detached: the start returns at once while the run goes on" 0 '^started still going' tdd_detach_line "$work/tdd-detach"
  expect "tdd-detached: the detached run writes tdd's output and then its run-exit line to the log" 0 '^confirmed 1\.1 tdd c run-exit=0 $' sh -c "cat '$work/tdd-detach/build/t.log' | tr '\n' ' '"
  expect "tdd-detached: a wait on a finished log prints it without its run-exit line and exits with its code" 1 '^refused 1\.2: x$' tdd_wait "$work/tdd-wait" 'confirmed 1.1\nrefused 1.2: x\nrun-exit=1\n'
  expect "tdd-detached: a wait on a log with no run-exit line says still running and exits 75" 75 '^still running$' tdd_wait "$work/tdd-wait" 'confirmed 1.1\n'
  expect "tdd-detached: a wait at another head than the one under proof fails and prints nothing" 0 '^ exit 1 $' tdd_wait_line "$work/tdd-wait" 'run-exit=0\n' 0123456789012345678901234567890123456789
  expect "tdd-detached: a proof still running after 14 waits fails verify, no 15th wait" 0 '"runner: tdd wait 14","contributor: verify fix 1"' flow2 tddslow "$a"
  expect "tdd-detached: the failure says the proof did not finish within two hours" 0 '"stopped":"verify failed 3 times: the tdd proof did not finish within two hours"' flow2 tddslow "$a"
}

group_tdd_still_running() {
  a='{"change":"c","branch":"chore/c"}'
  for sc in tddrunning75 tddrunning1 tddrunningnone; do
    expect "tdd-still-running: a wait that ends in still running ($sc) is followed by the next wait" 0 '"runner: tdd wait 2","runner: outcome"' flow2 $sc "$a"
    expect "tdd-still-running: no contributor start follows it ($sc)" 0 '^0$' flow2again '"contributor: verify fix' $sc "$a"
    expect "tdd-still-running: no new tdd start follows it ($sc)" 0 '^1$' flow2again '"runner: tdd start"' $sc "$a"
    expect "tdd-still-running: the run goes on to the merge ($sc)" 0 '"merged: abc"' flow2 $sc "$a"
  done
  expect "tdd-still-running: a wait with no run-exit line is run once more before the next wait" 0 '"runner: tdd wait 1","runner: tdd wait 1","runner: tdd wait 2"' flow2 tddrunningnone "$a"
  expect "tdd-still-running: a wait whose answer dropped its run-exit line is run once more and its finished log decides" 0 '"runner: tdd start","runner: tdd wait 1","runner: tdd wait 1","runner: outcome"' flow2 tdddropwait "$a"
  expect "tdd-still-running: a finished log's run-exit still decides a refusal" 0 '"stopped":"verify failed 3 times: refused 1\.2' flow2 tddrefuse "$a"
}

# wrapped ATTEMPT COMMAND: deliver.js's wrapper of COMMAND for ATTEMPT, run
# by sh in the work directory.
wrapped() { c=$(WRAP_CMD=$2 jsstr "wrap" "wrap(process.env.WRAP_CMD, $1)") || return 1; (cd "$work" && sh -c "$c"); }
# wrappedline ATTEMPT COMMAND: wrapped's output on one line.
wrappedline() { wrapped "$@" | tr '\n' ' '; }
# wrapguard ATTEMPT COMMAND: the runner guard on the wrapper of COMMAND.
wrapguard() { c=$(WRAP_CMD=$2 jsstr "wrap" "wrap(process.env.WRAP_CMD, $1)") && runnerguard "$c"; }

group_runner_brace_retry() {
  a='{"change":"c","branch":"chore/c"}'
  expect "runner-brace-retry: an answer with bash's brace syntax error gets a second attempt in the subshell form" 0 '"[{] '"$GITOFF"' cd tmp/\.deliver-c && sh [^"]*preflight contributor c; [}]; echo \\"run-exit=\$\?\\"","[(] '"$GITOFF"' cd tmp/\.deliver-c && sh [^"]*preflight contributor c; [)]; echo \\"run-exit=\$\?\\""' flow2 braceerr "$a"
  expect "runner-brace-retry: the run goes on with the second attempt's result" 0 '"merged: abc"' flow2 braceerr "$a"
  expect "runner-brace-retry: the first attempt keeps the brace form" 0 '"commands":\["[{] '"$GITOFF"' git fetch' flow2 braceerr "$a"
  expect "runner-brace-retry: the subshell form keeps the command's exit code" 0 '^run-exit=3$' wrapped 2 'true && (exit 3)'
  expect "runner-brace-retry: a cd inside the subshell form applies to the command" 0 '^/$' wrapped 2 'cd / && pwd'
  expect "runner-brace-retry: a line of several commands runs whole in the subshell form" 0 '^a b run-exit=0 $' wrappedline 2 'echo a; echo b'
  expect "runner-brace-retry: the workflow's push in the subshell form passes the runner guard" 0 '^$' wrapguard 2 'cd tmp/.deliver-c && git push -q -u origin HEAD:refs/heads/chore/c'
  expect "runner-brace-retry: a push of main in the subshell form is still refused" 2 'git push' wrapguard 2 'git push -q origin HEAD:refs/heads/main'
}

group_agent_output_retry() {
  a='{"change":"c","branch":"chore/c"}'
  expect "agent-output-retry: a contributor start that ends without StructuredOutput is started once more" 0 '"runner: preflight","contributor: propose","contributor: propose","runner: open","contributor: apply 1"' flow2 agentmiss "$a"
  expect "agent-output-retry: the second start gets the same prompt" 0 '"missRetried":\["contributor: propose"\]' flow2 agentmiss "$a"
  expect "agent-output-retry: the run goes on after the second start" 0 '"merged: abc"' flow2 agentmiss "$a"
  expect "agent-output-retry: a second miss is a partial start, whose open tasks are counted again" 0 '"contributor: apply 1","contributor: apply 1","runner: open","runner: head"' flow2 agentmisstwice "$a"
  expect "agent-output-retry: the run does not end on the second miss" 0 '"merged: abc"' flow2 agentmisstwice "$a"
  expect "agent-output-retry: a partial start that closed no task stops by the loop's rule" 0 '"stopped":"a start closed no task \(3 open\)' flow2 agentmissstuck "$a"
}

group_agent_output_stop() {
  a='{"change":"c","branch":"chore/c"}'
  p='{"change":"p","branch":"chore/p","plan":"plan the run_state backlog"}'
  expect "agent-output-stop: a reviewer start that ends without StructuredOutput is started once more with the same prompt" 0 '"reviewer: review 1\.1","reviewer: review 1\.1","runner: reviewer clean".*"missRetried":\["reviewer: review 1\.1"\]' flow2 reviewermissonce "$a"
  expect "agent-output-stop: the run goes on after the reviewer's second start" 0 '"merged: abc"' flow2 reviewermissonce "$a"
  expect "agent-output-stop: a reviewer that misses twice stops the run naming it" 0 '"stopped":"[^"]*reviewer: review 1\.1[^"]*StructuredOutput' flow2 reviewermiss "$a"
  expect "agent-output-stop: a planner that misses twice stops the run naming it" 0 '"stopped":"[^"]*planner[^"]*StructuredOutput' flow2 plannermiss "$p"
  expect "agent-output-stop: an archive start that misses twice stops the run naming it" 0 '"stopped":"archive: [^"]*contributor: archive[^"]*StructuredOutput' flow2 archivemiss "$a"
  expect "agent-output-stop: a body start that misses twice stops the run naming it" 0 '"stopped":"[^"]*contributor: body[^"]*StructuredOutput' flow2 bodymiss "$a"
  expect "agent-output-stop: a merger that misses twice stops the run naming it" 0 '"stopped":"[^"]*merger 1[^"]*StructuredOutput' flow2 mergermiss "$a"
  expect "agent-output-stop: a runner that misses twice stops the run naming it" 0 '"stopped":"preflight: [^"]*runner: preflight[^"]*StructuredOutput' flow2 runnermiss "$a"
}

# An agent start that throws an error other than a missed StructuredOutput
# is not started again and stops the run with the error's text, a
# contributor's too, never read as a miss or a partial start.
group_agent_output_error() {
  a='{"change":"c","branch":"chore/c"}'
  expect "agent-output-error: a contributor start that throws another error is not started again" 0 '"labels":\["runner: worktree","runner: preflight","contributor: propose"\],' flow2 agentthrow "$a"
  expect "agent-output-error: the run stops with the contributor's error text, not as a partial start" 0 '"stopped":"contributor: the contributor start contributor: propose failed: unknown agent type: contributor"' flow2 agentthrow "$a"
  expect "agent-output-error: a reviewer start that throws another error is not started again" 0 '"runner: contributor clean","reviewer: review 1\.1","runner: reviewer clean"\],' flow2 reviewerthrow "$a"
  expect "agent-output-error: the run stops with the reviewer's error text, not a missed StructuredOutput" 0 '"stopped":"the reviewer start reviewer: review 1\.1 failed: the run was aborted"' flow2 reviewerthrow "$a"
  expect "agent-output-error: a missed StructuredOutput still reads as one" 0 '"stopped":"[^"]*reviewer: review 1\.1 ended twice without calling StructuredOutput' flow2 reviewermiss "$a"
}

# labelsof SCENARIO ARGS: the labels of flow2's starts, one line.
labelsof() { flow2 "$1" "$2" | sed -n 's/^{"labels":\(\[[^]]*\]\).*/\1/p'; }
# samelabels A B ARGS: same when scenarios A and B start the same agents in order.
samelabels() { x=$(labelsof "$1" "$3") && y=$(labelsof "$2" "$3") && test -n "$x" && test "$x" = "$y" && echo same; }
# resumed MODE SCENARIO ARGS: flow2's record and resume of SCENARIO.
resumed() { m=$1; shift; FLOW2_RESUME=$m flow2 "$@"; }

group_resume_positional() {
  a='{"change":"c","branch":"chore/c"}'
  expect "resume-positional: a runner that dropped the brace and ran the fallback form in the same start adds no agent call" 0 '^same$' samelabels happy bracefix "$a"
  expect "resume-positional: the runner is given the fallback in the subshell form and runs it" 0 '"fellBack":1' flow2 bracefix "$a"
  expect "resume-positional: the run goes on with the fallback's result" 0 '"merged: abc"' flow2 bracefix "$a"
  expect "resume-positional: runner.md names the one fallback form the workflow gives as the only second run" 0 '^ok$' has "$root/.claude/agents/runner.md" 'the fallback form the workflow gives'
  expect "resume-positional: a resume after a call the script retried replays every later call, none live" 0 '"live":0' resumed 1 dropopen "$a"
  expect "resume-positional: the resumed run ends as the recorded one did" 0 '"merged: abc"' resumed 1 dropopen "$a"
  expect "resume-positional: a resume after a fallback in the same start replays every call" 0 '"live":0' resumed 1 bracefix "$a"
  expect "resume-positional: a record that lost a call runs the calls after it live" 0 '"live":[1-9]' resumed shift dropopen "$a"
}

# askedof SCENARIO ARGS N: the prompt of the Nth contributor start fixing a
# step of the ship in flow2's SCENARIO, one line.
askedof() { flow2 "$1" "$2" | node -e 'const j = JSON.parse(require("fs").readFileSync(0)); console.log(String((j.asked || [])[Number(process.argv[1]) - 1] || "none").replace(/\n/g, " "))' "$3"; }

group_merge_verify_loop() {
  a='{"change":"c","branch":"chore/c"}'
  expect "merge-verify-loop: a verify that fails after a merge of main starts a contributor, then verify runs again" 0 '"runner: docs-lint wait 1","contributor: verify fix after conflict 1\.1","runner: head","runner: stages","runner: docs-lint start"' flow2 conflictverify "$a"
  expect "merge-verify-loop: the contributor is given the verify failure after the merge of main" 0 '^The verify step failed after merging main\. .*docs-lint failed with exit 1: FAIL budgets' askedof conflictverify "$a" 1
  expect "merge-verify-loop: the run goes on to the late review and the push after a merge of main" 0 '"contributor: verify fix after conflict 1\.1",[^]]*"reviewer: review [0-9.]+","runner: reviewer clean","runner: head","runner: push again","merger 2"' flow2 conflictverify "$a"
  expect "merge-verify-loop: the run merges after the fixed verify" 0 '"merged: abc"' flow2 conflictverify "$a"
  expect "merge-verify-loop: a verify that keeps failing stops after 2 contributor fixes" 0 '^2$' flow2again '"contributor: verify fix after conflict 1\.[0-9]"' conflictverifyfail "$a"
  expect "merge-verify-loop: the stop names verify after conflict" 0 '"stopped":"verify after conflict: docs-lint failed with exit 1: FAIL budgets' flow2 conflictverifyfail "$a"
  expect "merge-verify-loop: a verify after a CI fix gets the same 2 fixes" 0 '^2$' flow2again '"contributor: verify fix after red 1\.[0-9]"' redverifyfail "$a"
  expect "merge-verify-loop: the stop names verify after red" 0 '"stopped":"verify after red: docs-lint failed with exit 1: FAIL budgets' flow2 redverifyfail "$a"
  expect "merge-verify-loop: a verify after a CI fix that passes on the second try goes on to the merge" 0 '"contributor: verify fix after red 1\.1",.*"merged: abc"' flow2 redverify "$a"
}

group_push_gate_fix_loop() {
  a='{"change":"c","branch":"chore/c"}'
  expect "push-gate-fix-loop: a push that fails with FAIL lines starts a contributor" 0 '"runner: push","contributor: push fix 1"' flow2 pushfail "$a"
  expect "push-gate-fix-loop: the contributor is given the FAIL lines and the README.md choice in the form the gate names" 0 '^The push gates failed on chore/c .*FAIL docs: README\.md is unchanged.*update README\.md.*openspec/changes/archive/[?]{4}-[?]{2}-[?]{2}-c/proposal\.md.*- README\.md: unchanged, REASON.*BASE=origin/main sh tools/gates\.sh static' askedof pushfail "$a" 1
  expect "push-gate-fix-loop: verify, the late review, and the push run again after the fix" 0 '"contributor: push fix 1","runner: head","runner: stages",[^]]*"reviewer: review [0-9.]+","runner: reviewer clean","runner: head","runner: push 1","merger 1"' flow2 pushfail "$a"
  expect "push-gate-fix-loop: the run goes on to the merge" 0 '"merged: abc"' flow2 pushfail "$a"
  expect "push-gate-fix-loop: a push that keeps failing gets 2 contributor fixes" 0 '^2$' flow2again '"contributor: push fix [0-9]"' pushfailthrice "$a"
  expect "push-gate-fix-loop: the third failure stops the run with the push's output" 0 '"stopped":"push: [^"]*FAIL docs' flow2 pushfailthrice "$a"
  expect "push-gate-fix-loop: no fourth push follows" 0 '^0$' flow2again '"runner: push 3"' pushfailthrice "$a"
  expect "push-gate-fix-loop: a failure with no FAIL line stops the run as before" 0 '"stopped":"push: error: failed to push' flow2 pushfailbare "$a"
  expect "push-gate-fix-loop: a failure with no FAIL line starts no contributor" 0 '^0$' flow2again '"contributor: push fix' pushfailbare "$a"
  expect "push-gate-fix-loop: a push after a merge of main that fails with FAIL lines starts a contributor" 0 '"runner: push again","contributor: push fix after conflict 1\.1"' flow2 conflictpushfail "$a"
  expect "push-gate-fix-loop: the push after a merge of main runs again after the fix" 0 '"contributor: push fix after conflict 1\.1",[^]]*"reviewer: review [0-9.]+","runner: reviewer clean","runner: head","runner: push again 1\.1","merger 2"' flow2 conflictpushfail "$a"
  expect "push-gate-fix-loop: the run merges after the push after a merge of main is fixed" 0 '"merged: abc"' flow2 conflictpushfail "$a"
}

# reviewedcheck SCENARIO ARGS LABEL: same when the head check of flow2's
# runner start LABEL names the head the last review before it ran at.
reviewedcheck() { flow2 "$1" "$2" | node -e '
const j = JSON.parse(require("fs").readFileSync(0, "utf8")), label = process.argv[1]
const cmd = j.commands[j.labels.filter((l) => /^runner: /.test(l)).indexOf(label)] || ""
const seen = j.labels.slice(0, j.labels.indexOf(label)).filter((l) => /^reviewer: /.test(l)).length
const m = (j.reviewers[seen - 1] || "").match(/ at ([0-9a-f]{40}) /)
console.log(m && cmd.includes(`{ test "$(git rev-parse HEAD)" = ${m[1]} ||`) ? "same" : `other than ${m ? m[1] : "no review"}: ${cmd.slice(0, 400)}`)' "$3"; }

group_push_reviewed_head() {
  a='{"change":"c","branch":"chore/c"}'
  expect "push-reviewed-head: the first push names the head of the review before it" 0 '^same$' reviewedcheck happy "$a" 'runner: push'
  expect "push-reviewed-head: the push after a fix names the head the late review moved to" 0 '^same$' reviewedcheck pushfail "$a" 'runner: push 1'
  expect "push-reviewed-head: each push of a run that keeps failing names its own late review's head" 0 '^same$' reviewedcheck pushfailthrice "$a" 'runner: push 2'
}

# refresh_repo DIR: an origin whose main gained tools/new.sh after a clone
# made its worktree tmp/.deliver-c and a stale copy under .git/workflow/c;
# runs deliver.js's refresh from the worktree, then prints the copy's files,
# the worktree's status, and whether its head stayed.
refresh_repo() {
  mkdir -p "$1/o/tools" && (cd "$1/o" && git_q init -q && echo a > tools/old.sh && commit_all "chore: base") > /dev/null 2>&1 || return 1
  git_q clone -q "$1/o" "$1/c" && git_q -C "$1/c" worktree add -q -b chore/c tmp/.deliver-c origin/main || return 1
  (cd "$1/o" && echo b > tools/new.sh && commit_all "chore: new") > /dev/null 2>&1 || return 1
  mkdir -p "$1/c/.git/workflow/c/tools" && echo stale > "$1/c/.git/workflow/c/tools/stale.sh"
  h=$(git -C "$1/c/tmp/.deliver-c" rev-parse HEAD)
  cmd=$(jsstr "refreshTools" "refreshTools('c')") || return 1
  (cd "$1/c/tmp/.deliver-c" && sh -c "$cmd") || return 1
  ls "$1/c/.git/workflow/c/tools" | tr '\n' ' '
  printf 'status=%s ' "$(git -C "$1/c/tmp/.deliver-c" status --porcelain | tr '\n' ' ')"
  test "$(git -C "$1/c/tmp/.deliver-c" rev-parse HEAD)" = "$h" && echo "head kept"
}
# refreshed SCENARIO ARGS LABEL NEXT: ok when flow2's runner start LABEL
# checks the configuration, refreshes main's tools, then runs NEXT (an ERE),
# and passes the runner's guard.
refreshed() {
  c=$(flowcmd "$1" "$2" "$3") || { echo "$c"; return 1; }
  printf '%s\n' "$c" | grep -q -E -- "^[{] cd tmp/\.deliver-c && : head a{39}[0-9a-f] && BASE=HEAD sh \.\./\.\./\.git/workflow/c/tools/gates\.sh origin && git fetch -q origin main && rm -rf \.\./\.\./\.git/workflow/c/tools && mkdir -p \.\./\.\./\.git/workflow/c && git archive FETCH_HEAD tools [|] tar -x -C \.\./\.\./\.git/workflow/c && $4" || { echo "no refresh: $c"; return 1; }
  runnerguard "$c" && echo ok
}

group_gates_copy_refresh() {
  a='{"change":"c","branch":"chore/c"}'
  expect "gates-copy-refresh: the push refreshes main's tools after the configuration check, before its head check" 0 '^ok$' refreshed happy "$a" 'runner: push' '[{] test '
  expect "gates-copy-refresh: a push after a push fix refreshes them again" 0 '^ok$' refreshed pushfail "$a" 'runner: push 1' '[{] test '
  expect "gates-copy-refresh: the merge gates refresh them before the fetch and origin gate" 0 '^ok$' refreshed conflict "$a" 'runner: merge gates' '[{] [{] git fetch -q origin main && sh '
  expect "gates-copy-refresh: the push after a merge of main refreshes them before its head check" 0 '^ok$' refreshed conflict "$a" 'runner: push again' 'test '
  expect "gates-copy-refresh: the refresh replaces the copy with origin main's tools, leaving the worktree and its head as they were" 0 '^new\.sh old\.sh status= head kept$' refresh_repo "$work/refresh"
}

# pr_stale DIR fixed|fresh: a repository whose state holds the body start's
# body.md and title; fixed: a later commit holds a pr.md with another title
# and a line the body lacks. Runs deliver.js's copy back, then pr, and
# prints pr.md's first line and whether the committed pr.md stayed.
pr_stale() {
  r=$1/r f=$1/r/openspec/changes/archive/2026-11-29-c/pr.md
  mkdir -p "$r/openspec/changes/archive/2026-11-29-c" "$r/build/workflow/c"
  (cd "$r" && git_q init -q && echo base > README && commit_all "chore: base") > /dev/null 2>&1 || return 1
  body "$r/build/workflow/c/body.md" && echo 'feat(tools): add the old thing' > "$r/build/workflow/c/title"
  if [ "$2" = fixed ]; then
    { printf 'feat(tools): add the fixed thing\n\n'; cat "$r/build/workflow/c/body.md"; echo 'A line a later commit added.'; } > "$f"
    (cd "$r" && git_q add openspec && commit_all "docs: fix the pull request text") > /dev/null 2>&1 || return 1
  fi
  cmd=$(jsstr "syncBody" "syncBody('openspec/changes/archive/????-??-??-c/pr.md', 'build/workflow/c')") || return 1
  (cd "$r" && sh -c "$cmd" && BASE=HEAD sh "$wsh" pr c > /dev/null) || return 1
  printf '%s ' "$(sed -n 1p "$f")"
  if [ "$2" = fixed ]; then git -C "$r" diff --quiet -- openspec && echo "kept" || echo "changed"; else echo "written"; fi
}
# synced SCENARIO ARGS LABEL: ok when flow2's runner start LABEL copies the
# committed pr.md back right before pr.
synced() {
  c=$(flowcmd "$1" "$2" "$3") || { echo "$c"; return 1; }
  y=$(jsstr "syncBody" "syncBody('openspec/changes/archive/????-??-??-c/pr.md', 'build/workflow/c')") || return 1
  case "$c" in *"&& $y && sh ../../.git/workflow/c/tools/workflow.sh pr c &&"*) runnerguard "$c" && echo ok ;; *) echo "no copy back: $c" ;; esac
}

group_pr_body_stale() {
  a='{"change":"c","branch":"chore/c"}'
  expect "pr-body-stale: a pr.md a later commit fixed is kept when pr runs from the older body" 0 '^feat\(tools\): add the fixed thing kept$' pr_stale "$work/stale-fixed" fixed
  expect "pr-body-stale: the fixed line stays in pr.md" 0 '^A line a later commit added\.$' tail -n 1 "$work/stale-fixed/r/openspec/changes/archive/2026-11-29-c/pr.md"
  expect "pr-body-stale: the copy back writes the committed body into body.md" 0 '^A line a later commit added\.$' tail -n 1 "$work/stale-fixed/r/build/workflow/c/body.md"
  expect "pr-body-stale: with no pr.md committed, pr still writes from the body start's files" 0 '^feat\(tools\): add the old thing written$' pr_stale "$work/stale-fresh" fresh
  expect "pr-body-stale: the push copies the committed pr.md back before pr" 0 '^ok$' synced happy "$a" 'runner: push'
  expect "pr-body-stale: the push after a merge of main does too" 0 '^ok$' synced conflict "$a" 'runner: push again'
}

# Only the workflow starts tdd: the contributor never does.
group_tdd_owner_doc() {
  expect "tdd-owner-doc: contributor.md says never to start tdd" 0 "^ok$" has "$root/.claude/agents/contributor.md" "Never start \`sh tools/workflow.sh tdd\` yourself"
  expect "tdd-owner-doc: workflow.md says only the workflow starts tdd" 0 "^ok$" has "$root/docs/workflow.md" "only the workflow starts tdd, never the contributor"
}

# ownerguard COMMAND: tools/agent_guard.sh's contributor profile on a Bash call
# of COMMAND, given already escaped for JSON, in an empty project.
ownerguard() {
  mkdir -p "$work/ownerguard"
  printf '{"tool_name":"Bash","tool_input":{"command":"%s","description":"d"}}' "$1" |
    CLAUDE_PROJECT_DIR="$work/ownerguard" sh "$here/agent_guard.sh" contributor
}
# TDD_OWNER: the reason the contributor profile gives for a tdd call.
TDD_OWNER="only the workflow starts tdd"
# not_tdd_owner COMMAND: ok when the contributor profile does not refuse
# COMMAND for the tdd reason, whatever else it answers.
not_tdd_owner() {
  o=$(ownerguard "$1" 2>&1)
  case "$o" in *"$TDD_OWNER"*) echo "$o" ;; *) echo ok ;; esac
}

group_tdd_owner_guard() {
  expect "tdd-owner-guard: the contributor cannot run tdd" 2 "$TDD_OWNER" ownerguard "sh tools/workflow.sh tdd c"
  expect "tdd-owner-guard: the contributor cannot run main's copy of tdd" 2 "$TDD_OWNER" ownerguard "sh .git/workflow/c/tools/workflow.sh tdd c"
  expect "tdd-owner-guard: the contributor cannot run tdd after a cd" 2 "$TDD_OWNER" ownerguard "cd tmp/.deliver-c && sh ../../.git/workflow/c/tools/workflow.sh tdd c 4.1"
  expect "tdd-owner-guard: the contributor cannot run tdd chained after a read" 2 "$TDD_OWNER" ownerguard "git status && sh tools/workflow.sh tdd c; true"
  expect "tdd-owner-guard: the contributor cannot run tdd by the project's path" 2 "$TDD_OWNER" ownerguard "sh $work/ownerguard/tools/workflow.sh tdd c"
  for v in open plan-check pr; do
    expect "tdd-owner-guard: workflow.sh $v is not refused as tdd" 0 "^ok$" not_tdd_owner "sh tools/workflow.sh $v c"
  done
  expect "tdd-owner-guard: the runner still runs tdd" 0 "^$" guard runner '{ cd tmp/.deliver-c && sh ../../.git/workflow/c/tools/workflow.sh tdd c; }; echo \"run-exit=$?\"'
}

# owner_start DIR: a detached tdd run A of the change c, which clobbers
# build/red-output a second after it starts, then a new start B 0.3
# seconds later, which writes that file and reads it back 2 seconds on;
# keeps A's recorded process group in DIR/stale.pgid and waits for B's log.
owner_start() {
  mkdir -p "$1/build"
  printf '%s\n' 'sleep "$2"; echo "$1" > build/red-output; sleep "$3"; if test "$(cat build/red-output)" = "$1"; then echo "red-output in place $1"; else echo "red-output lost $1"; exit 1; fi' > "$1/tool.sh"
  sa=$(jsstr "tddStart" "tddStart('sh tool.sh A 1 4', 'c', 'build/a.log', 'build/tdd.pgid')") || return 1
  sb=$(jsstr "tddStart" "tddStart('sh tool.sh B 0 2', 'c', 'build/b.log', 'build/tdd.pgid')") || return 1
  (cd "$1" && sh -c "$sa") > /dev/null
  sleep 0.3
  cat "$1/build/tdd.pgid" > "$1/stale.pgid" 2> /dev/null
  (cd "$1" && sh -c "$sb") > /dev/null
  for i in $(seq 1 40); do grep -q '^run-exit=' "$1/build/b.log" 2> /dev/null && break; sleep 0.5; done
  tr '\n' ' ' < "$1/build/b.log"
}
# group_state PGID: alive when a process of the group PGID runs, else gone.
group_state() {
  [ -n "$1" ] || { echo "no group recorded"; return 1; }
  ps -eo pgid=,stat= | awk -v p="$1" '$1 == p && $2 !~ /^Z/ { f = 1 } END { exit !f }' && echo alive || echo gone
}
# stale_state FILE: group_state of the group FILE records.
stale_state() { group_state "$(cat "$1" 2> /dev/null)"; }
# owner_self DIR: a start whose recorded group is the starting shell's own,
# a shell whose words name a tdd run of c; alive when the start spares it.
owner_self() {
  mkdir -p "$1/build" && printf 'sleep 1\n' > "$1/tool.sh"
  c=$(jsstr "tddStart" "tddStart('sh tool.sh', 'c', 'build/s.log', 'build/tdd.pgid')") || return 1
  (cd "$1" && OWN_CMD=$c setsid -w sh -c 'ps -o pgid= -p $$ | tr -d " " > build/tdd.pgid; : tdd c > /dev/null; sh -c "$OWN_CMD" > /dev/null; echo alive')
}
# owner_foreign DIR: a start whose recorded group runs no tdd of c; prints
# that group's state after the start, then ends it.
owner_foreign() {
  mkdir -p "$1/build" && printf 'true\n' > "$1/tool.sh"
  c=$(jsstr "tddStart" "tddStart('sh tool.sh', 'c', 'build/f.log', 'build/tdd.pgid')") || return 1
  setsid sh -c 'sleep 5; : tdd d > /dev/null' > /dev/null 2>&1 < /dev/null &
  fp=$!
  sleep 0.2
  echo "$fp" > "$1/build/tdd.pgid"
  (cd "$1" && sh -c "$c") > /dev/null
  group_state "$fp"
  kill -TERM -"$fp" 2> /dev/null
}

group_tdd_owner_start() {
  a='{"change":"c","branch":"chore/c"}'
  expect "tdd-owner-start: a new start ends the earlier run of the change, and the new run finds its red-output in place" 0 '^red-output in place B run-exit=0 $' owner_start "$work/owner-start"
  expect "tdd-owner-start: the earlier run's process group is gone" 0 '^gone$' stale_state "$work/owner-start/stale.pgid"
  expect "tdd-owner-start: the earlier run ends before its run-exit line" 0 '^0$' sh -c "grep -c '^run-exit=' '$work/owner-start/build/a.log'; true"
  expect "tdd-owner-start: a run that ends on its own drops its recorded group" 0 '^gone$' sh -c "test -e '$work/owner-start/build/tdd.pgid' && echo kept || echo gone"
  expect "tdd-owner-start: a start never ends its own process group" 0 '^alive$' owner_self "$work/owner-self"
  expect "tdd-owner-start: a start leaves a recorded group that runs no tdd of the change" 0 '^alive$' owner_foreign "$work/owner-foreign"
  expect "tdd-owner-start: the start records the run's group under the state directory" 0 "'echo [\$][\$] > build/workflow/c/tdd\.pgid; sh \.\./\.\./\.git/workflow/c/tools/workflow\.sh tdd c > " tdd_start_cmd "$a"
}

# reviews_args N: the sprint args with reviews set to N, given as JSON.
reviews_args() { printf '{"change":"c","branch":"chore/c","reviews":%s}' "$1"; }

group_reviews_arg() {
  a='{"change":"c","branch":"chore/c"}'
  expect "reviews-arg: a run granted 12 rounds runs the twelfth before it stops with findings left" 0 '"reviewer: review 1.12"[^]]*\].*"stopped":"findings left after 12 review rounds' flow2 stuckreview "$(reviews_args 12)"
  expect "reviews-arg: a run granted 12 rounds runs no thirteenth" 0 '^0$' flow2count '"reviewer: review 1.13"' stuckreview "$(reviews_args 12)"
  expect "reviews-arg: the report records the rounds the user granted" 0 '"report":\[[^]]*"the user granted 12 review rounds"' flow2 stuckreview "$(reviews_args 12)"
  expect "reviews-arg: the bound itself is a valid grant" 0 '"stopped":"findings left after 30 review rounds' flow2 stuckreview "$(reviews_args 30)"
  expect "reviews-arg: a run without it stops at MAX_REVIEWS" 0 '"stopped":"findings left after 10 review rounds' flow2 stuckreview "$a"
  expect "reviews-arg: a run without it records no grant" 0 '^0$' flow2count 'the user granted' stuckreview "$a"
  for v in 9 10.5 '"12"' 31 null; do
    expect "reviews-arg: reviews $v is an invalid args stop before any agent" 0 '"labels":\[\].*"stopped":"invalid args[^"]*reviews' flow2 happy "$(reviews_args "$v")"
  done
  expect "reviews-arg: meta.whenToUse names reviews" 0 '^ok$' sh -c "grep -E '^  whenToUse: .*[(]reviews[)]|^  whenToUse: .* reviews, ' '$wf' > /dev/null && echo ok"
  expect "reviews-arg: deliver.js names the bound MAX_GRANTED_REVIEWS" 0 '^ok$' has "$wf" 'const MAX_GRANTED_REVIEWS = 30'
  expect "reviews-arg: the review limit names no change" 1 '^$' grep -n -E 'MAX_REVIEWS[^;]*change ===|change === .[a-z0-9-]+. [?] MAX_REVIEWS' "$wf"
  expect "reviews-arg: docs/workflow.md describes the reviews field" 0 '^ok$' has "$root/docs/workflow.md" 'an optional `reviews`, the review rounds the user granted for this one run'
}

# REVIEW_SHAPE: the one shape of a [review] task line the settled check reads.
REVIEW_SHAPE='- [x] ID FINDING TITLE (finding: FINDING TITLE) [review] (test: COMMAND)'
# shape_settled LINE TITLE: deliver.js's SETTLED_AWK run on a tasks.md of
# the one LINE, asked for TITLE; prints settled or missing.
shape_settled() {
  mkdir -p "$work/shape"
  printf '%s\n' "$1" > "$work/shape/tasks.md"
  prog=$(jsstr "SETTLED_AWK" "SETTLED_AWK") || return 1
  t=$(js "norm hex" "hex(norm('$2'))" | tr -d '"') || return 1
  o=$(awk -v t="$t" "$prog" "$work/shape/tasks.md" < /dev/null)
  case "$o" in *"settled check end"*) ;; *) echo "crashed: $o"; return 1 ;; esac
  case "$o" in *"missing 1"*) echo missing ;; *) echo settled ;; esac
}

group_review_task_shape() {
  c="$root/.claude/agents/contributor.md"
  expect "review-task-shape: contributor.md states the one shape of a [review] task line" 0 '^ok$' has "$c" "\`$REVIEW_SHAPE\`, with \`[review]\` right before the closing \`(test: ...)\` and nothing after it"
  expect "review-task-shape: a line in that shape is settled by its title" 0 '^settled$' shape_settled '- [x] 9.1 Quote the branch name (finding: Quote the branch name) [review] (test: sh tools/workflow_test.sh quote-branch)' 'Quote the branch name'
  expect "review-task-shape: a line in that shape is settled by its finding text" 0 '^settled$' shape_settled '- [x] 9.1 Quote it (finding: Quote the branch name) [review] (test: sh tools/workflow_test.sh quote-branch)' 'Quote the branch name'
  expect "review-task-shape: a line with text after its proof is missing" 0 '^missing$' shape_settled '- [x] 9.1 Quote the branch name (finding: Quote the branch name) [review] (test: sh tools/workflow_test.sh quote-branch) done' 'Quote the branch name'
  expect "review-task-shape: a line with [review] after its proof is missing" 0 '^missing$' shape_settled '- [x] 9.1 Quote the branch name (finding: Quote the branch name) (test: sh tools/workflow_test.sh quote-branch) [review]' 'Quote the branch name'
  expect "review-task-shape: no contributor prompt of deliver.js carries the shape" 1 '^$' grep -n -F -e 'FINDING TITLE' "$wf"
}

# tier_place AGENT: the place of AGENT's model: line among the three short
# tier aliases of TIERS in tools/rules.sh (1 the smallest, 3 the top), read
# from TIERS so this file names no tier; none when it is no alias.
tier_place() {
  . "$here/rules.sh"
  m=$(front "$root/.claude/agents/$1.md" model)
  k=0
  for t in $(printf '%s' "$TIERS" | tr '|' ' '); do
    k=$((k + 1))
    test "$m" = "$t" && { echo "place $k of $(printf '%s\n' "$TIERS" | awk -F'|' '{ print NF }')"; return 0; }
  done
  echo none
}

group_contributor_tier() {
  expect "contributor-tier: the contributor runs on the middle short tier alias, the same as the reviewer" 0 '^place 2 of 3$' tier_place contributor
  expect "contributor-tier: the contributor's model line still matches MODEL_LINE_RE" 0 '^ok$' sh -c ". '$here/rules.sh'; grep -q -x -E \"\$MODEL_LINE_RE\" '$root/.claude/agents/contributor.md' && echo ok"
  expect "contributor-tier: the contributor keeps effort high" 0 '^high$' front "$root/.claude/agents/contributor.md" effort
  expect "contributor-tier: the reviewer stays on the middle tier" 0 '^place 2 of 3$' tier_place reviewer
  expect "contributor-tier: the runner stays on the smallest tier" 0 '^place 1 of 3$' tier_place runner
  expect "contributor-tier: the merger stays on the smallest tier" 0 '^place 1 of 3$' tier_place merger
}

# top_tier_lines: the lines of the docs, the agent file, the openspec specs,
# README.md, and the shell files of tools/ saying the contributor runs on
# the top tier, or none; the pattern is built from pieces so this file never
# matches itself, and the sprint files and the archive are not read.
top_tier_lines() {
  p="contributor[^.]*runs? on the to""p (short )?tier"
  o=$( { grep -n -i -E "$p" "$root/docs/workflow.md" "$root/docs/codebase-map.md" "$root/.claude/agents/contributor.md" "$root/README.md" "$here"/*.sh; grep -r -n -i -E "$p" "$root/openspec/specs"; } )
  if [ -n "$o" ]; then printf '%s\n' "$o"; else echo none; fi
}

group_contributor_tier_docs() {
  expect "contributor-tier-docs: step 2 of docs/workflow.md says the contributor runs on the reviewer's tier, with the user's reason" 0 '^ok$' sh -c "grep -q -E '^2[.] Build, .*The contributor runs on the same short tier alias as the reviewer, the middle of the three: the user measured the top tier delivering in about the same time at a much higher cost[.]' '$root/docs/workflow.md' && echo ok"
  expect "contributor-tier-docs: no doc, agent file, spec, or tools comment puts the contributor on the highest tier" 0 '^none$' top_tier_lines
}

# A failed tdd proof, or a failed stages step, with no output is a verify
# failure with a reason, never an empty string read as a pass.
group_tdd_empty_fail() {
  a='{"change":"c","branch":"chore/c"}'
  expect "tdd-empty-fail: a tdd wait that fails with no output goes to a contributor, not on to the outcome" 0 '"runner: tdd wait 1","contributor: verify fix 1"' flow2 tddemptyfail "$a"
  expect "tdd-empty-fail: the run never reaches the outcome" 0 '^0$' flow2count '"runner: outcome"' tddemptyfail "$a"
  expect "tdd-empty-fail: the failure says the proof failed with no output and the head may have moved" 0 '"stopped":"verify failed 3 times: the tdd proof failed with no output \(exit 1\), the head may have moved"' flow2 tddemptyfail "$a"
  expect "tdd-empty-fail: a stages step that fails with no output is a verify failure too" 0 '"stopped":"verify failed 3 times: the stages step failed with no output \(exit 1\)"' flow2 stagesemptyfail "$a"
}

# A runner start that misses twice stops the run with its reason: verify,
# the push, and the merge of main never hand it to a contributor.
group_runner_miss_stop() {
  a='{"change":"c","branch":"chore/c"}'
  expect "runner-miss-stop: a tdd wait that misses twice stops the run naming it" 0 '"stopped":"the runner start runner: tdd wait 1 ended twice without calling StructuredOutput"' flow2 runnermisstdd "$a"
  expect "runner-miss-stop: no verify fix follows a tdd wait that missed" 0 '^0$' flow2count '"contributor: verify fix' runnermisstdd "$a"
  expect "runner-miss-stop: the run never reaches the outcome after it" 0 '^0$' flow2count '"runner: outcome"' runnermisstdd "$a"
  expect "runner-miss-stop: a push that misses twice stops the run naming it" 0 '"stopped":"push: the runner start runner: push ended twice without calling StructuredOutput"' flow2 runnermisspush "$a"
  expect "runner-miss-stop: no push fix follows a push that missed" 0 '^0$' flow2count '"contributor: push fix' runnermisspush "$a"
  expect "runner-miss-stop: a merge of main that misses twice stops the run naming it" 0 '"stopped":"merge of main: the runner start runner: merge main ended twice without calling StructuredOutput"' flow2 conflictmiss "$a"
  expect "runner-miss-stop: no conflict start follows a merge of main that missed" 0 '^0$' flow2count '"contributor: conflict"' conflictmiss "$a"
}

# The fallback trigger ignores the trailing exited line the runner's tool
# appends, so a finished command is never run a second time.
# runnerprompt SCENARIO ARGS: the prompt of flow2's first runner start, one line.
runnerprompt() { flow2 "$1" "$2" | node -e 'const j = JSON.parse(require("fs").readFileSync(0)); console.log(String(j.runnerPrompt || "none").replace(/\n/g, " "))'; }
group_runner_fallback_trigger() {
  a='{"change":"c","branch":"chore/c"}'
  expect "runner-fallback-trigger: runner.md runs the fallback only when no run-exit line is in the output" 0 '^ok$' has "$root/.claude/agents/runner.md" 'when no line `run-exit=N` is in the output, ignoring a trailing `[exited with code N]` line'
  expect "runner-fallback-trigger: runner.md no longer keys the fallback on the output's last line" 1 '^$' grep -F -e 'does not end in a line' "$root/.claude/agents/runner.md"
  expect "runner-fallback-trigger: the runner's prompt words the trigger the same way" 0 'when no line run-exit=N is in the output, ignoring a trailing \[exited with code N\] line [^:]*run this fallback form' runnerprompt happy "$a"
  expect "runner-fallback-trigger: the runner's prompt no longer keys the fallback on the output's last line" 0 '^0$' flow2count 'does not end in a line run-exit' happy "$a"
}

# pushfixcount SCENARIO ARGS PATTERN: the number of lines matching PATTERN
# in flow2's contributor prompts of a push fix, each on one line.
pushfixcount() { flow2 "$1" "$2" | node -e 'const j = JSON.parse(require("fs").readFileSync(0)); console.log((j.asked || []).filter((p) => /^The push gates failed/.test(p)).map((p) => p.replace(/\n/g, " ")).join("\n"))' | grep -c -E -- "$3"; return 0; }

# The push fix asks the contributor for no script its guard refuses: the
# push itself runs pr and commits pr.md.
group_push_fix_no_pr() {
  a='{"change":"c","branch":"chore/c"}'
  expect "push-fix-no-pr: the contributor's guard refuses workflow.sh pr" 2 'the script tools/workflow.sh is not one this profile runs' ownerguard "sh tools/workflow.sh pr c"
  expect "push-fix-no-pr: the push fix prompt names a push fix" 0 '^1$' pushfixcount pushfail "$a" '^The push gates failed on chore/c '
  expect "push-fix-no-pr: the push fix prompt asks for no workflow.sh pr run" 0 '^0$' pushfixcount pushfail "$a" 'workflow\.sh pr'
  expect "push-fix-no-pr: the push fix prompt asks to commit no pr.md" 0 '^0$' pushfixcount pushfail "$a" 'pr\.md'
  expect "push-fix-no-pr: the push fix after a merge of main asks for no workflow.sh pr run" 0 '^0$' pushfixcount conflictpushfail "$a" 'workflow\.sh pr'
  expect "push-fix-no-pr: the push fix prompt keeps the gates static proof" 0 '^1$' pushfixcount pushfail "$a" 'show that `BASE=origin/main sh tools/gates\.sh static` passes'
}

# tdd_wait_pid DIR LOG GROUP SECONDS: deliver.js's tdd wait of SECONDS in a
# repository DIR on a log holding LOG (printf text, or none for no log), the
# run's group file t.pgid naming a live group (the test's own), a dead one
# (above any pid), or none; prints its output, its exit, and whether it
# returned within 5 seconds, on one line.
tdd_wait_pid() {
  [ -d "$1/.git" ] || { git_q init -q "$1" && git_q -C "$1" commit -q --allow-empty -m init; }
  rm -f "$1/t.log" "$1/t.pgid"
  [ "$2" = none ] || printf "$2" > "$1/t.log"
  case "$3" in
    live) ps -o pgid= -p $$ | tr -d ' ' > "$1/t.pgid" ;;
    dead) echo 9999999 > "$1/t.pgid" ;;
  esac
  h=$(git -C "$1" rev-parse HEAD)
  cmd=$(jsstr "tddWait" "tddWait('$h', 't.log', $4, 't.pgid')") || return 1
  t0=$(date +%s)
  out=$(cd "$1" && sh -c "$cmd" 2>&1)
  e=$?
  if [ $(($(date +%s) - t0)) -lt 5 ]; then soon=soon; else soon=late; fi
  printf '%s exit %s %s\n' "$out" "$e" "$soon" | tr '\n' ' '
}

# A tdd wait on a run that ended without its run-exit line fails at once
# with a reason, never 14 waits of 540 seconds.
group_tdd_wait_dead() {
  a='{"change":"c","branch":"chore/c"}'
  expect "tdd-wait-dead: a log with no run-exit line whose group is gone fails at once with a reason" 0 '^the tdd run ended without its run-exit line exit 1 soon $' tdd_wait_pid "$work/tdd-dead" 'confirmed 1.1\n' dead 8
  expect "tdd-wait-dead: a log with no run-exit line and no group recorded fails at once with a reason" 0 '^the tdd run ended without its run-exit line exit 1 soon $' tdd_wait_pid "$work/tdd-dead" 'confirmed 1.1\n' none 8
  expect "tdd-wait-dead: no log and no group recorded after the first 10 seconds fails with a reason" 0 '^the tdd run ended without its run-exit line exit 1 late $' tdd_wait_pid "$work/tdd-dead" none none 13
  expect "tdd-wait-dead: a log with no run-exit line whose group is alive is still running" 0 '^still running exit 75 late $' tdd_wait_pid "$work/tdd-dead" 'confirmed 1.1\n' live 6
  expect "tdd-wait-dead: a finished log decides even when its group is gone" 0 '^refused 1\.2: x exit 1 soon $' tdd_wait_pid "$work/tdd-dead" 'refused 1.2: x\nrun-exit=1\n' dead 8
  expect "tdd-wait-dead: the workflow's wait reads the run's group file under the state directory" 0 'build/workflow/c/tdd\.pgid' flowcmd happy "$a" 'runner: tdd wait 1'
  expect "tdd-wait-dead: the start and the wait still pass the runner's guard" 0 '^ok$' tdd_guarded "$a"
}

# memo_repo DIR COUNT: a repository with a change c whose one task 1.1 has a
# red commit and a fix commit, and a check that appends the short sha of the
# commit it ran at to the file COUNT, so the runs of a proof can be counted.
memo_repo() {
  mkdir -p "$1" && cd "$1" && git_q init -q && echo base > README && commit_all "chore: base" && git_q tag base
  printf 'git rev-parse --short HEAD >> "%s"\ntest -f a.txt\n' "$2" > check_a.sh && commit_all "test(t1-1): require a.txt"
  echo a > a.txt && commit_all "feat(t1-1): add a.txt"
  mkdir -p openspec/changes/c
  printf '# Tasks\n\n- [x] 1.1 add a.txt (test: sh check_a.sh)\n' > openspec/changes/c/tasks.md
  commit_all "docs: tasks"
  cd "$root"
}
# memo_tdd DIR: tdd of the change c in DIR, with the state next to it.
memo_tdd() { (cd "$1" && BASE=base WORKFLOW_STATE="$1-state" sh "$wsh" tdd c); }
# memo_runs COUNT: the number of runs the check counted.
memo_runs() { if [ -f "$1" ]; then wc -l < "$1" | tr -d ' '; else echo 0; fi; }

# A pair already proven runs nothing: the second tdd of the same commits,
# command, toolchain, and pin counts no run, and the memo holds one verdict
# for the red commit and one for the fix.
memo_hit() {
  memo_repo "$1" "$1.count"
  memo_tdd "$1" > "$1.out1" 2>&1
  r1=$(memo_runs "$1.count")
  memo_tdd "$1" > "$1.out2" 2>&1
  r2=$(memo_runs "$1.count")
  printf 'runs1=%s runs2=%s files=%s %s %s\n' "$r1" "$r2" "$(ls "$1/build/workflow/memo" 2> /dev/null | wc -l | tr -d ' ')" "$(cat "$1.out1")" "$(cat "$1.out2")"
}

# A refusal is never stored: a test that passes at its red commit (1.1) and
# one that fails at its fix commit (1.2) are refused again by the second tdd,
# which runs the red of the first and the fix of the second again, and reads
# the red of the second, which failed as it should, from the memo.
memo_refusal() {
  d=$1
  mkdir -p "$d" && cd "$d" && git_q init -q && echo base > README && commit_all "chore: base" && git_q tag base
  printf 'echo r >> "%s.c1"\ntrue\n' "$d" > check_p.sh && commit_all "test(t1-1): a test that passes"
  echo p > p.txt && commit_all "feat(t1-1): add p.txt"
  printf 'echo r >> "%s.c2"\ntest -f q.txt\n' "$d" > check_q.sh && commit_all "test(t1-2): require q.txt"
  echo x > x.txt && commit_all "feat(t1-2): add x.txt, not q.txt"
  mkdir -p openspec/changes/c
  printf '# Tasks\n\n- [x] 1.1 pass (test: sh check_p.sh)\n- [x] 1.2 fail (test: sh check_q.sh)\n' > openspec/changes/c/tasks.md
  commit_all "docs: tasks"
  cd "$root"
  memo_tdd "$d" > "$d.out1" 2>&1
  a1=$(memo_runs "$d.c1") a2=$(memo_runs "$d.c2")
  memo_tdd "$d" > "$d.out2" 2>&1
  printf 'c1=%s,%s c2=%s,%s files=%s %s\n' "$a1" "$(memo_runs "$d.c1")" "$a2" "$(memo_runs "$d.c2")" "$(ls "$d/build/workflow/memo" 2> /dev/null | wc -l | tr -d ' ')" "$(grep -c '^refused' "$d.out2")"
}

# A worktree add that fails once, as one does when another proof's add holds
# a lock of the repository, is tried again: a git that refuses the first add
# of a worktree still lets the proof run, and the run is confirmed.
memo_retry() {
  d=$1
  memo_repo "$d" "$d.count"
  mkdir -p "$d.bin"
  real=$(command -v git)
  printf '#!/bin/sh\nif [ "$1" = worktree ] && [ "$2" = add ] && [ ! -f "%s.once" ]; then : > "%s.once"; echo "fatal: could not lock" >&2; exit 128; fi\nexec "%s" "$@"\n' "$d" "$d" "$real" > "$d.bin/git"
  chmod +x "$d.bin/git"
  PATH="$d.bin:$PATH" memo_tdd "$d" > "$d.out1" 2>&1
  printf 'once=%s runs=%s %s\n' "$(test -f "$d.once" && echo 1 || echo 0)" "$(memo_runs "$d.count")" "$(cat "$d.out1")"
}

group_tdd_worktree_retry() {
  expect "tdd-worktree-retry: a worktree add that fails once is tried again and the proof is confirmed" 0 '^once=1 runs=2 confirmed 1\.1$' memo_retry "$work/memo-retry"
}

group_tdd_memo_hit() {
  expect "tdd-memo-hit: a pair already proven runs nothing the second time, the memo holds a verdict per run, and both runs confirm" 0 '^runs1=2 runs2=2 files=2 confirmed 1\.1 confirmed 1\.1$' memo_hit "$work/memo-hit"
  expect "tdd-memo-hit: a refusal is never stored: the pass at a red and the failure at a fix run again, the red that failed rightly is read" 0 '^c1=1,2 c2=2,3 files=1 2$' memo_refusal "$work/memo-refusal"
}

# The key of a verdict holds the commit, the command, the compiler, and the
# pin: after a first tdd (2 runs) the counts of runs are read after a new fix
# commit (the red is read, the fix runs), a compiler of the toolchain (both
# run), the same compiler (none), another compiler (both), a pin (both), and
# the same pin (none).
memo_key() {
  d=$1
  memo_repo "$d" "$d.count"
  memo_tdd "$d" > /dev/null 2>&1
  seq=$(memo_runs "$d.count")
  (cd "$d" && echo more >> a.txt && commit_all "fix(t1-1): extend a.txt")
  memo_tdd "$d" > /dev/null 2>&1
  seq="$seq $(memo_runs "$d.count")"
  mkdir -p "$d/tmp/.toolchain/bin" && echo one > "$d/tmp/.toolchain/bin/spinel"
  memo_tdd "$d" > /dev/null 2>&1
  seq="$seq $(memo_runs "$d.count")"
  memo_tdd "$d" > /dev/null 2>&1
  seq="$seq $(memo_runs "$d.count")"
  echo two > "$d/tmp/.toolchain/bin/spinel"
  memo_tdd "$d" > /dev/null 2>&1
  seq="$seq $(memo_runs "$d.count")"
  SPINEL_REF=pin-a memo_tdd "$d" > /dev/null 2>&1
  seq="$seq $(memo_runs "$d.count")"
  SPINEL_REF=pin-a memo_tdd "$d" > /dev/null 2>&1
  seq="$seq $(memo_runs "$d.count")"
  echo "runs: $seq"
}

group_tdd_memo_key() {
  expect "tdd-memo-key: a new fix commit, another compiler, and another pin run again, the same ones read the memo" 0 '^runs: 2 3 5 5 7 9 9$' memo_key "$work/memo-key"
}

# memo_parallel DIR: five tasks whose checks each mark themselves live in
# DIR.live for a while and record how many marks they see (1.1 sleeps longest,
# so a later task finishes first), and an open task 1.3 between them; prints
# the most checks seen live at once, the exit status of tdd, and its lines.
memo_parallel() {
  d=$1
  mkdir -p "$d.live" "$d" && cd "$d" && git_q init -q && echo base > README && commit_all "chore: base" && git_q tag base
  mkdir -p openspec/changes/c
  printf '# Tasks\n\n' > openspec/changes/c/tasks.md
  for n in 1 2 4 5 6; do
    if [ "$n" = 1 ]; then nap=1; else nap=0.4; fi
    printf 'touch "%s.live/$$"\nsleep %s\nls "%s.live" | wc -l >> "%s.peak"\nrm "%s.live/$$"\ntest -f f%s.txt\n' "$d" "$nap" "$d" "$d" "$d" "$n" > "check_$n.sh"
    commit_all "test(t1-$n): require f$n.txt"
    echo "$n" > "f$n.txt" && commit_all "feat(t1-$n): add f$n.txt"
    if [ "$n" = 2 ]; then printf -- '- [x] 1.2 task (test: sh check_2.sh)\n- [ ] 1.3 open (test: sh check_3.sh)\n' >> openspec/changes/c/tasks.md
    else printf -- '- [x] 1.%s task (test: sh check_%s.sh)\n' "$n" "$n" >> openspec/changes/c/tasks.md; fi
  done
  commit_all "docs: tasks"
  cd "$root"
  memo_tdd "$d" > "$d.out" 2>&1
  status=$?
  printf 'max=%s exit=%s %s\n' "$(sort -n "$d.peak" | tail -n 1 | tr -d ' ')" "$status" "$(tr '\n' ' ' < "$d.out")"
}

group_tdd_memo_parallel() {
  expect "tdd-memo-parallel: 5 proofs run at most 2 at once, the lines come in the order of the tasks, the open task is refused in its place" 0 '^max=2 exit=1 confirmed 1\.1 confirmed 1\.2 refused 1\.3: still open confirmed 1\.4 confirmed 1\.5 confirmed 1\.6 $' memo_parallel "$work/memo-parallel"
}

group_tdd_memo_docs() {
  w="$root/docs/workflow.md"
  h="$root/tools/workflow.sh"
  expect "tdd-memo-docs: workflow.md says tdd memoizes its verdicts under build/workflow/memo/" 0 '^ok$' has "$w" 'memoizes the verdict of each run that came out as wanted under `build/workflow/memo/`'
  expect "tdd-memo-docs: workflow.md says what keys a verdict" 0 '^ok$' has "$w" 'the commit, the normalized command, the sha256 of `tmp/.toolchain/bin/spinel`, and the pin'
  expect "tdd-memo-docs: workflow.md says a refusal is never stored and at most 2 proofs run at once" 0 '^ok$' has "$w" 'never stores a refusal, and runs at most 2 proofs at once'
  expect "tdd-memo-docs: the header of workflow.sh says the memo and its place" 0 '^ok$' sh -c "sed -n '1,60p' '$h' | tr '\n#' '  ' | tr -s ' ' | grep -q -F 'build/workflow/memo/' && echo ok"
  expect "tdd-memo-docs: the header says the 2 proofs at once and the red output of each task" 0 '^ok$' sh -c "sed -n '1,60p' '$h' | tr '\n#' '  ' | tr -s ' ' | grep -q -F 'at most 2 proofs at once' && sed -n '1,60p' '$h' | grep -q -F 'red-output.ID' && echo ok"
}

# memo_unstarted DIR: a first tdd with a temporary directory that cannot be
# made, so no proof starts, then a second with the usual one. A run that never
# started is no failing red: the first stores no verdict and refuses 1.1 as
# unstarted, the second runs the red and the fix (2 runs) and confirms.
memo_unstarted() {
  d=$1
  memo_repo "$d" "$d.count"
  TMPDIR="$d.nodir" memo_tdd "$d" > "$d.out1" 2>&1
  f1=$(ls "$d/build/workflow/memo" 2> /dev/null | wc -l | tr -d ' ')
  r1=$(grep -c '^refused 1\.1: its test could not start at its red commit' "$d.out1")
  memo_tdd "$d" > "$d.out2" 2>&1
  printf 'first files=%s unstarted=%s second runs=%s %s\n' "$f1" "$r1" "$(memo_runs "$d.count")" "$(cat "$d.out2")"
}

group_review_red_unstarted() {
  expect "review-red-unstarted: a red that never started stores no verdict and is refused as unstarted, and the next run runs it" 0 '^first files=0 unstarted=1 second runs=2 confirmed 1\.1$' memo_unstarted "$work/memo-unstarted"
}

# memo_record_race DIR: record of workflow.sh, with its mv wrapped so that a
# second record of the same key, from this same shell and so with the same
# pid, runs between the write of the first and its mv, as 2 background proofs
# of one key can; prints the status of the first, the files of the memo, and
# the verdict kept. A temp file named by the pid alone is moved by the second
# and gone for the first, which fails.
memo_record_race() {
  d=$1
  mkdir -p "$d" && cd "$d" || return 1
  eval "$(sed -n -e '/^MEMO=/p' -e '/^sha256() /p' -e '/^normal() /p' -e '/^memo_path() /,/; }$/p' -e '/^record() {$/,/^}$/p' "$wsh")"
  MEMO_TOOLCHAIN=tk
  inner=
  mv() {
    if [ -z "$inner" ]; then inner=1; record abc123 'sh a.sh' pass; fi
    command mv "$@"
  }
  record abc123 'sh a.sh' pass 2> /dev/null
  status=$?
  printf 'status=%s files=%s verdict=%s\n' "$status" "$(ls "$MEMO" | wc -l | tr -d ' ')" "$(cat "$MEMO"/* | tr '\n' ' ')"
  cd "$root"
}

group_review_record_temp() {
  expect "review-record-temp: 2 records of one key from one pid both succeed and leave one verdict file" 0 '^status=0 files=1 verdict=pass $' memo_record_race "$work/memo-record"
}

# plan_dir DIR CHANGE: a repository root DIR whose change CHANGE holds a
# valid plan.md of two tasks (plans-as-changes).
plan_dir() {
  mkdir -p "$1/openspec/changes/$2"
  sprint "$1/openspec/changes/$2/plan.md"
}

group_plan_check() {
  plan_dir "$work/pc" c
  pcheck() { (cd "$work/pc" && sh "$wsh" plan-check "$@"); }
  expect "plan-check: a valid plan.md passes and counts its tasks" 0 '^plan: ok, 2 tasks$' pcheck c
  mkdir -p "$work/pc/openspec/changes/nt" "$work/pc/openspec/changes/nd" "$work/pc/openspec/changes/nk" "$work/pc/openspec/changes/nf" "$work/pc/openspec/changes/dup"
  sed '1d' "$work/pc/openspec/changes/c/plan.md" > "$work/pc/openspec/changes/nt/plan.md"
  expect "plan-check: refuses a plan with no title" 1 'refused: no "# Sprint TIMESTAMP" title' pcheck nt
  grep -v '^Decisions:' "$work/pc/openspec/changes/c/plan.md" > "$work/pc/openspec/changes/nd/plan.md"
  expect "plan-check: refuses a plan with no Decisions line" 1 'refused: no "Decisions:" line' pcheck nd
  sed '/^## Task/,$d' "$work/pc/openspec/changes/c/plan.md" > "$work/pc/openspec/changes/nk/plan.md"
  expect "plan-check: refuses a plan with no task" 1 'refused: no "## Task N: TITLE" section' pcheck nk
  awk '!(/^- Accepted when:/ && !seen++)' "$work/pc/openspec/changes/c/plan.md" > "$work/pc/openspec/changes/nf/plan.md"
  expect "plan-check: refuses a task missing a field, naming it" 1 'refused: task 1 has no "- Accepted when:" line' pcheck nf
  sed 's/^## Task 2: /## Task 1: /' "$work/pc/openspec/changes/c/plan.md" > "$work/pc/openspec/changes/dup/plan.md"
  expect "plan-check: refuses a repeated task number" 1 'refused: task 1 appears twice' pcheck dup
  expect "plan-check: refuses a change with no plan.md" 1 'refused: no plan.md for change none' pcheck none
  expect "plan-check: refuses a call naming no change" 1 'refused: no plan.md for change given' pcheck
  mkdir -p "$work/pc/openspec/changes/archive/2026-11-29-old"
  sprint "$work/pc/openspec/changes/archive/2026-11-29-old/plan.md"
  expect "plan-check: reads an archived change's plan.md when no open one stands" 0 '^plan: ok, 2 tasks$' pcheck old
}

group_plan_outcome() {
  plan_dir "$work/po" c
  mkdir -p "$work/po-state"
  printf '%s\n' '# Tasks' '' '- [x] 1.1 parser part one [sprint 1] (test: sh a.sh)' '- [x] 1.2 parser part two [sprint 1] (test: sh b.sh)' '- [x] 2.1 count command [sprint 2] (test: sh c.sh)' > "$work/po/openspec/changes/c/tasks.md"
  printf '1.1\n1.2\n' > "$work/po-state/confirmed"
  run_po() { (cd "$work/po" && WORKFLOW_STATE="$work/po-state" sh "$wsh" outcome c "$@"); }
  expect "plan-outcome: a plan task whose tasks are all confirmed is done" 0 '^done 1: The parser drops a trailing comma$' run_po
  expect "plan-outcome: a plan task with a task not confirmed is deferred" 0 '^deferred 2: Add the count command \(2\.1 not confirmed\)$' run_po
  expect "plan-outcome: a deferred task's whole entry goes to docs/deferred.md" 0 '^## Task 2: Add the count command$' cat "$work/po/docs/deferred.md"
  expect "plan-outcome: the deferred entry names the plan it came from" 0 '^- From: openspec/changes/c/plan\.md$' cat "$work/po/docs/deferred.md"
  expect "plan-outcome: the done task is not deferred" 0 '^not deferred$' sh -c "grep -q 'Task 1:' '$work/po/docs/deferred.md' || echo 'not deferred'"
  run_po > /dev/null
  expect "plan-outcome: a deferred task is appended once however often outcome runs" 0 '^1$' sh -c "grep -c '^## Task 2: ' '$work/po/docs/deferred.md'"
  expect "plan-outcome: nothing is written under docs/sp""rints" 0 '^none$' sh -c "test ! -e '$work/po/docs/sp""rints' && echo none"
  printf '%s\n' '# Tasks' '' '- [x] 1.1 parser part one [sprint 1] (test: sh a.sh)' > "$work/po/openspec/changes/c/tasks.md"
  expect "plan-outcome: a plan task no task serves is deferred" 0 '^deferred 2: Add the count command \(no task serves it\)$' run_po
  expect "plan-outcome: refuses a change with no plan.md" 1 'refused: no plan.md for change none' sh -c "cd '$work/po' && sh '$wsh' outcome none"
  expect "plan-outcome: refuses a call naming no change" 2 'Usage' sh -c "cd '$work/po' && sh '$wsh' outcome"
}

group_plan_preflight() {
  plan_dir "$work/ppf" c
  (cd "$work/ppf" && git_q init -q && commit_all "chore: base" && git_q checkout -q -b chore/some-work)
  ppf() { (cd "$work/ppf" && BASE=HEAD sh "$wsh" preflight "$@"); }
  expect "plan-preflight: a clean worktree with a valid plan.md passes the contributor step" 0 '^preflight contributor: ok$' ppf contributor c
  expect "plan-preflight: refuses a change with no plan.md" 1 'refused: no plan.md for change none' ppf contributor none
  expect "plan-preflight: refuses a call naming no change" 1 'refused: no plan.md for change given' ppf contributor
  mkdir -p "$work/ppf/openspec/changes/bad"
  sed '1d' "$work/ppf/openspec/changes/c/plan.md" > "$work/ppf/openspec/changes/bad/plan.md"
  commit_all_in() { (cd "$1" && commit_all "$2"); }
  commit_all_in "$work/ppf" "chore: a bad plan"
  expect "plan-preflight: refuses a plan.md that fails plan-check, with its reason" 1 'refused: no "# Sprint TIMESTAMP" title' ppf contributor bad
  echo dirty > "$work/ppf/stray.txt"
  expect "plan-preflight: refuses a dirty worktree, naming the file" 1 'refused: uncommitted changes: \?\? stray\.txt' ppf contributor c
  rm -f "$work/ppf/stray.txt"
  expect "plan-preflight: the push step passes on a conventional branch" 0 '^preflight push: ok$' ppf push
  (cd "$work/ppf" && git_q checkout -q -b Bad_Name)
  expect "plan-preflight: the push step refuses a branch not named type/kebab-case" 1 'refused: the branch Bad_Name is not type/kebab-case' ppf push
  (cd "$work/ppf" && git_q checkout -q main)
  expect "plan-preflight: the push step refuses main" 1 'refused: the branch main is not type/kebab-case' ppf push
  git_q clone -q --no-local --depth 1 "$work/ppf" "$work/ppf-shallow" 2>/dev/null
  expect "plan-preflight: repairs a shallow clone by fetching its history" 0 '^repaired: fetched the full history' sh -c "cd '$work/ppf-shallow' && BASE=HEAD sh '$wsh' preflight check"
  expect "plan-preflight: an unknown step is a usage error" 2 'Usage' ppf frob
}

group_plan_usage() {
  expect "plan-usage: sprint-check is no longer a command" 2 'Usage' wsh sprint-check "$work/s.md"
  expect "plan-usage: the header names plan-check CHANGE" 0 'plan-check CHANGE' sh -c "sh '$wsh' 2>&1 || true"
  expect "plan-usage: the header names outcome CHANGE and no second argument" 0 'workflow[.]sh outcome CHANGE +reports' sh -c "sh '$wsh' 2>&1 || true"
  expect "plan-usage: the header names preflight STEP [CHANGE]" 0 'preflight STEP \[CHANGE\]' sh -c "sh '$wsh' 2>&1 || true"
  expect "plan-usage: the header names no sprint-check and no docs/sp""rints path" 0 '^none$' sh -c "if sh '$wsh' 2>&1 | grep -q -E 'sprint-check|docs/sp""rints|outcome CHANGE SPRINT'; then echo found; else echo none; fi"
  expect "plan-usage: the header names docs/deferred.md" 0 'docs/deferred[.]md' sh -c "sh '$wsh' 2>&1 || true"
}

# promptof SCENARIO ARGS KEY INDEX: the prompt number INDEX of flow2's KEY
# (contribPrompts or plannerPrompts), on one line.
promptof() {
  flow2 "$1" "$2" | KEY=$3 IDX=$4 node -e 'const j = JSON.parse(require("fs").readFileSync(0)); console.log(String(j[process.env.KEY][Number(process.env.IDX)] || "none").replace(/\n/g, " "))'
}

# promptlacks SCENARIO ARGS KEY INDEX TEXT: none when that prompt holds no TEXT.
promptlacks() { if promptof "$1" "$2" "$3" "$4" | grep -q -F -- "$5"; then echo found; else echo none; fi; }
# preflightlacks SCENARIO ARGS TEXT: none when flow2's preflight command holds no TEXT.
preflightlacks() { if flowcmd "$1" "$2" 'runner: preflight' | grep -q -F -- "$3"; then echo found; else echo none; fi; }

group_plan_deliver() {
  a='{"change":"c","branch":"chore/c"}'
  expect "plan-deliver: a run with { change, branch } delivers to the merge" 0 '"merged: abc"' flow2 happy "$a"
  expect "plan-deliver: its steps run in order from the worktree to the propose start" 0 '^\{"labels":\["runner: worktree","runner: preflight","contributor: propose","runner: open","contributor: apply 1"' flow2 happy "$a"
  expect "plan-deliver: the preflight is preflight contributor CHANGE" 0 'workflow[.]sh preflight contributor c; [}]' flowcmd happy "$a" 'runner: preflight'
  expect "plan-deliver: the preflight names no sprint file" 0 '^none$' preflightlacks happy "$a" 'docs/sp''rints'
  expect "plan-deliver: the contributor prompt names the plan path" 0 'Plan: openspec/changes/c/plan[.]md[.]' promptof happy "$a" contribPrompts 0
  expect "plan-deliver: the contributor prompt names no sprint file" 0 '^none$' promptlacks happy "$a" contribPrompts 0 'Sprint file'
}

# stoppedlacks SCENARIO ARGS TEXT: none when the stop reason holds no TEXT.
stoppedlacks() { if flow2 "$1" "$2" | grep -o -E '"stopped":"[^"]*"' | grep -q -i -F -- "$3"; then echo found; else echo none; fi; }

group_plan_args() {
  a='{"change":"c","branch":"chore/c"}'
  s='{"change":"c","branch":"chore/c","sprint":"docs/sp''rints/sprint.20261129T120000Z.md"}'
  expect "plan-args: a change with no plan.md stops at the preflight, saying so" 0 '"labels":\["runner: worktree","runner: preflight"\],.*"stopped":"preflight: refused: no plan[.]md for change c' flow2 noplan "$a"
  expect "plan-args: no contributor starts for a change with no plan.md" 0 '^0$' flow2count '"contributor: ' noplan "$a"
  expect "plan-args: a sprint arg is refused as invalid args before any agent" 0 '"labels":\[\],.*"stopped":"invalid args' flow2 happy "$s"
  expect "plan-args: a sprint arg with a plan is refused too" 0 '"labels":\[\],.*"stopped":"invalid args' flow2 happy '{"change":"c","branch":"chore/c","sprint":"docs/sp''rints/sprint.20261129T120000Z.md","plan":"p"}'
  expect "plan-args: the invalid args message names no sprint file" 0 '^none$' stoppedlacks happy '{"change":"c"}' sprint
  expect "plan-args: the ceiling message says to split the plan" 0 '"stopped":"2 task[(]s[)] still open after 1 starts, the ceiling; raise it or split the plan' flow2 happy '{"change":"c","branch":"chore/c","ceiling":1}'
}

# cmdlacks SCENARIO ARGS LABEL REGEX: none when that runner command matches no REGEX.
cmdlacks() { c=$(flowcmd "$1" "$2" "$3") || { echo "$c"; return 1; }; if printf '%s\n' "$c" | grep -q -E -- "$4"; then echo found; else echo none; fi; }
# plan_loop_fixture DIR [bad]: a worktree tmp/.deliver-p under DIR with main's
# tools copy, a good plan.md, an archived plan.md that fails plan-check, and
# with bad a second plan.md that fails it too.
plan_loop_fixture() {
  rm -rf "$1" && mkdir -p "$1/tmp/.deliver-p/openspec/changes/good" "$1/tmp/.deliver-p/openspec/changes/archive/2026-12-01-old" "$1/.git/workflow/p" || return 1
  cp -R "$here" "$1/.git/workflow/p/tools"
  sprint "$1/tmp/.deliver-p/openspec/changes/good/plan.md"
  echo 'not a plan' > "$1/tmp/.deliver-p/openspec/changes/archive/2026-12-01-old/plan.md"
  if [ "${2:-}" = bad ]; then mkdir -p "$1/tmp/.deliver-p/openspec/changes/worse" && echo 'not a plan' > "$1/tmp/.deliver-p/openspec/changes/worse/plan.md"; fi
}
# plan_loop DIR [bad]: the plan verify command of a plan run, run in that fixture.
plan_loop() {
  plan_loop_fixture "$1" "${2:-}" || return 1
  cmd=$(flowcmd happy '{"change":"p","branch":"chore/p","plan":"plan the run_state backlog"}' 'runner: plan-check') || return 1
  (cd "$1" && sh -c "$cmd") | tr '\n' ' '
}
# plan_loop_guarded: ok when the plan verify command passes the runner guard.
plan_loop_guarded() {
  cmd=$(flowcmd happy '{"change":"p","branch":"chore/p","plan":"plan the run_state backlog"}' 'runner: plan-check') && runnerguard "$cmd" && echo ok
}

group_plan_planner() {
  p='{"change":"p","branch":"chore/p","plan":"plan the run_state backlog"}'
  expect "plan-planner: the planner prompt names openspec/changes/NAME/plan.md" 0 'openspec/changes/NAME/plan[.]md' promptof happy "$p" plannerPrompts 0
  expect "plan-planner: the planner prompt names no docs/sp''rints path" 0 '^none$' promptlacks happy "$p" plannerPrompts 0 'docs/sp''rints'
  expect "plan-planner: the planner prompt keeps the user's request" 0 'plan the run_state backlog' promptof happy "$p" plannerPrompts 0
  expect "plan-planner: the plan verify is a runner start after the gates" 0 '"runner: gates start","runner: gates wait 1","runner: plan-check"' flow2 happy "$p"
  expect "plan-planner: the plan verify loops plan-check over openspec/changes/*/plan.md" 0 'for f in openspec/changes/[*]/plan[.]md; do .*workflow[.]sh plan-check ' flowcmd happy "$p" 'runner: plan-check'
  expect "plan-planner: the plan verify names no docs/sp''rints path and no sprint-check" 0 '^none$' cmdlacks happy "$p" 'runner: plan-check' 'docs/sp''rints|sprint-check'
  expect "plan-planner: the plan verify command passes the runner guard" 0 '^ok$' plan_loop_guarded
  expect "plan-planner: the plan verify checks a change's plan.md and skips the archive's" 0 'plan: ok, 2 tasks.*run-exit=0' plan_loop "$work/pl"
  expect "plan-planner: the plan verify fails on a plan.md that fails plan-check" 0 'run-exit=1' plan_loop "$work/pl" bad
}

# plan_file_fixture DIR [bad]: DIR is a worktree holding the archived change c,
# its plan.md (with bad, one that fails plan-check), its tasks.md, and its
# confirmed state (1.1 and 1.2); a git repository with a base commit.
plan_file_fixture() {
  rm -rf "$1" && mkdir -p "$1/openspec/changes/archive/2026-12-14-c" "$1/build/workflow/c" || return 1
  sprint "$1/openspec/changes/archive/2026-12-14-c/plan.md"
  [ "${2:-}" != bad ] || sed -i '1d' "$1/openspec/changes/archive/2026-12-14-c/plan.md"
  printf '%s\n' '# Tasks' '' '- [x] 1.1 parser part one [sprint 1] (test: sh a.sh)' '- [x] 1.2 parser part two [sprint 1] (test: sh b.sh)' '- [x] 2.1 count command [sprint 2] (test: sh c.sh)' > "$1/openspec/changes/archive/2026-12-14-c/tasks.md"
  printf '1.1\n1.2\n' > "$1/build/workflow/c/confirmed"
  (cd "$1" && git_q init -q && commit_all "chore: base" && git_q checkout -q -b chore/c)
}
# plan_file_outcome DIR: outcome c, as the workflow runs it after the archive.
plan_file_outcome() { (cd "$1" && sh "$wsh" outcome c 2>&1); }
# plan_file_ship DIR: the outcome command of a happy run, run in the worktree
# tmp/.deliver-c of DIR (the archived fixture), main's tools copy beside it.
plan_file_ship() {
  cmd=$(flowcmd happy '{"change":"c","branch":"chore/c"}' 'runner: outcome') || return 1
  rm -rf "$1" && mkdir -p "$1/.git/workflow/c" || return 1
  cp -R "$here" "$1/.git/workflow/c/tools"
  plan_file_fixture "$1/tmp/.deliver-c" || return 1
  # The command commits with the identity of whoever runs it, which a runner may not have: the test gives it one in the environment.
  (cd "$1" && GIT_AUTHOR_NAME=Claude GIT_AUTHOR_EMAIL=noreply@anthropic.com GIT_COMMITTER_NAME=Claude GIT_COMMITTER_EMAIL=noreply@anthropic.com sh -c "$cmd" 2>&1; echo "log: $(git -C tmp/.deliver-c log --format=%s | head -n 1)")
}

group_plan_file() {
  plan_file_fixture "$work/pfl"
  expect "plan-file: outcome reads the plan.md of an archived change, a plan task all confirmed is done" 0 '^done 1: The parser drops a trailing comma$' plan_file_outcome "$work/pfl"
  expect "plan-file: outcome of an archived change defers the unconfirmed task" 0 '^deferred 2: Add the count command \(2\.1 not confirmed\)$' plan_file_outcome "$work/pfl"
  expect "plan-file: the deferred entry keeps the From line wording of the open plan" 0 '^- From: openspec/changes/c/plan\.md$' cat "$work/pfl/docs/deferred.md"
  plan_file_outcome "$work/pfl" > /dev/null
  expect "plan-file: the deferred task of an archived change is appended once" 0 '^1$' sh -c "grep -c '^## Task 2: ' '$work/pfl/docs/deferred.md'"
  expect "plan-file: outcome of an archived change still refuses one with no plan.md at all" 1 'refused: no plan.md for change none' sh -c "cd '$work/pfl' && sh '$wsh' outcome none"
  plan_file_fixture "$work/pfp"
  expect "plan-file: plan-check reads the archived plan.md of the change" 0 '^plan: ok, 2 tasks$' sh -c "cd '$work/pfp' && sh '$wsh' plan-check c"
  expect "plan-file: preflight contributor passes for an archived change, as a resumed run replays it" 0 '^preflight contributor: ok$' sh -c "cd '$work/pfp' && BASE=HEAD sh '$wsh' preflight contributor c"
  plan_file_fixture "$work/pfb" bad
  expect "plan-file: an archived plan.md that fails plan-check is refused with its reason" 1 'refused: no "# Sprint TIMESTAMP" title' sh -c "cd '$work/pfb' && sh '$wsh' plan-check c"
  mkdir -p "$work/pfl/openspec/changes/archive/2026-12-15-c" && sed '1d' "$work/pfl/openspec/changes/archive/2026-12-14-c/plan.md" > "$work/pfl/openspec/changes/archive/2026-12-15-c/plan.md"
  expect "plan-file: two archived plan.md files of one change are no single plan" 1 'refused: no plan.md for change c' sh -c "cd '$work/pfl' && sh '$wsh' plan-check c"
  mkdir -p "$work/pfb/openspec/changes/c"
  sprint "$work/pfb/openspec/changes/c/plan.md"
  expect "plan-file: an open plan.md is read before an archived one" 0 '^plan: ok, 2 tasks$' sh -c "cd '$work/pfb' && sh '$wsh' plan-check c"
  expect "plan-file: the Ship step's outcome command works on a change only the archive holds" 0 'done 1: The parser drops a trailing comma' plan_file_ship "$work/pfs"
  expect "plan-file: the Ship step commits the deferred task of an archived change" 0 '^log: docs[(]deferred[)]: defer the unfinished tasks$' plan_file_ship "$work/pfs"
}

# plan_file_ship_noid DIR: plan_file_ship on a runner with no git identity: no
# user config, no name or address in the environment, and git told never to
# guess one from the account, as CI's runner has none.
plan_file_ship_noid() {
  mkdir -p "$work/nohome" || return 1
  (
    unset GIT_AUTHOR_NAME GIT_AUTHOR_EMAIL GIT_COMMITTER_NAME GIT_COMMITTER_EMAIL EMAIL
    export HOME="$work/nohome" GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=user.useConfigOnly GIT_CONFIG_VALUE_0=true
    plan_file_ship "$1"
  )
}

group_plan_ci_identity() {
  expect "plan-ci-identity: the Ship step commits the deferred task where no git identity is set" 0 '^log: docs[(]deferred[)]: defer the unfinished tasks$' plan_file_ship_noid "$work/pfn"
}

# cut_checkout DIR: a checkout of this repository's HEAD in DIR, its history cut
# at HEAD, as CI's checkout of two commits cuts it. It holds no origin/main.
cut_checkout() {
  rm -rf "$1" && mkdir -p "$1" || return 1
  git_q -C "$1" init -q && git_q -C "$1" fetch -q --update-shallow "$root" HEAD && git_q -C "$1" checkout -q --detach FETCH_HEAD || return 1
  git -C "$1" rev-parse HEAD > "$1/.git/shallow"
}
# in_cut DIR GROUP: ok when GROUP passes whole inside the checkout cut at HEAD.
in_cut() {
  cut_checkout "$1" || return 1
  sh "$1/tools/workflow_test.sh" "$2" > "$1/out" 2>&1 && echo ok || { cat "$1/out"; return 1; }
}

# in_merge_cut DIR GROUP: ok when GROUP passes whole in a checkout cut at HEAD
# whose HEAD is a merge commit, as CI's is: its first parent holds nothing, so
# the merge adds the whole tree, and the checkout holds no origin/main.
in_merge_cut() {
  cut_checkout "$1" || return 1
  empty=$(git -C "$1" hash-object -t tree /dev/null) || return 1
  first=$(git_q -C "$1" commit-tree "$empty" -m base) || return 1
  merge=$(git_q -C "$1" commit-tree "$(git -C "$1" rev-parse 'HEAD^{tree}')" -p "$first" -p "$(git -C "$1" rev-parse HEAD)" -m merge) || return 1
  git -C "$1" checkout -q --detach "$merge" || return 1
  sh "$1/tools/workflow_test.sh" "$2" > "$1/out" 2>&1 && echo ok || { cat "$1/out"; return 1; }
}

# One-time check of the CI repairs, run only by name: it reads the repository.
group_plan_ci_history() {
  expect "plan-ci-history: the history row of plan-deferred-move passes in a checkout cut at HEAD" 0 '^ok$' in_cut "$work/cut-history" plan-deferred-move
}

group_plan_ci_base() {
  expect "plan-ci-base: the cases row of plan-cases passes in a merge checkout with no origin/main" 0 '^ok$' in_merge_cut "$work/cut-base" plan-cases
}

# history_repo DIR KIND: a repository whose docs/deferred.md has the history KIND.
# move: a git mv of the old list (old_deferred) to docs/deferred.md, then an edit, so --follow finds three
# commits; add: the file added whole, then an unrelated commit after it.
history_repo() {
  rm -rf "$1" && mkdir -p "$1/docs/sp""rints" && git_q -C "$1" init -q || return 1
  if [ "$2" = move ]; then
    seq 1 40 > "$1/$old_deferred" && git_q -C "$1" add -A && git_q -C "$1" commit -q -m one || return 1
    git_q -C "$1" mv "$old_deferred" docs/deferred.md && git_q -C "$1" commit -q -m two || return 1
    echo more >> "$1/docs/deferred.md" && git_q -C "$1" commit -q -a -m three || return 1
  else
    echo x > "$1/x" && git_q -C "$1" add -A && git_q -C "$1" commit -q -m one || return 1
    seq 1 40 > "$1/docs/deferred.md" && git_q -C "$1" add -A && git_q -C "$1" commit -q -m two || return 1
    echo y >> "$1/x" && git_q -C "$1" commit -q -a -m three || return 1
  fi
}
# history_shallow DIR REV: mark REV of DIR a cut-off commit, so its parents are hidden.
history_shallow() { git -C "$1" rev-parse "$2" > "$1/.git/shallow"; }
# history_row DIR KIND REV: the history row against a repository of that kind
# marked shallow at REV, or not shallow when REV is empty.
history_row() {
  history_repo "$1" "$2" || return 1
  test -z "$3" || history_shallow "$1" "$3" || return 1
  deferred_history_ok "$1"
}

# One-time check of the history row of plan-deferred-move: it builds repositories.
group_plan_ci_shallow() {
  expect "plan-ci-shallow: a shallow checkout that holds the file's first commit is asked, and no move follows" 1 '^$' history_row "$work/hs-deep" add HEAD~2
  expect "plan-ci-shallow: a shallow checkout cut at the file's first commit cannot say, and is excused" 0 '^ok$' history_row "$work/hs-cut" add HEAD~1
  expect "plan-ci-shallow: a whole history with the move passes" 0 '^ok$' history_row "$work/hs-move" move ""
  expect "plan-ci-shallow: a whole history with no move fails" 1 '^$' history_row "$work/hs-none" add ""
}

# pr_text: the pull request text of the change, open or archived.
pr_text() {
  for p in "$root"/openspec/changes/plans-as-changes/pr.md "$root"/openspec/changes/archive/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-plans-as-changes/pr.md; do
    test -f "$p" && { printf '%s\n' "$p"; return 0; }
  done
  return 1
}
# pr_text_count: ok when pr.md counts as many tasks as the change's tasks.md lists.
pr_text_count() {
  p=$(pr_text) || return 1
  t=$(dirname "$p")/tasks.md
  n=$(grep -c -E '^- \[[ x]\] [0-9]' "$t")
  grep -q -E "of the $n tasks" "$p" && echo "ok $n"
}

# plan_tasks: the tasks.md of the change, open or archived.
plan_tasks() { p=$(pr_text) && printf '%s\n' "$(dirname "$p")/tasks.md"; }
# tag_of FILE ID: the "[sprint N]" tag of task ID in FILE as N.
tag_of() { sed -n -E "s/^- \[[ x]\] $(printf '%s' "$2" | sed 's/[.]/[.]/g') .*\[sprint ([0-9]+)\].*/\1/p" "$1"; }
# same_tag REPAIR OWNER: ok N when task REPAIR carries the sprint tag of task OWNER, whose test group holds the row it repairs.
same_tag() {
  t=$(plan_tasks) || return 1
  a=$(tag_of "$t" "$1"); b=$(tag_of "$t" "$2")
  test -n "$a" && test "$a" = "$b" && echo "ok $a"
}

# One-time check of the sprint tags of the CI repairs: it reads the change's tasks.md.
group_plan_ci_tags() {
  expect "plan-ci-tags: 8.1 carries the tag of 2.4, the Ship step task whose test it repairs" 0 '^ok 2$' same_tag 8.1 2.4
  expect "plan-ci-tags: 8.2 carries the tag of 4.1, the move task whose history row it repairs" 0 '^ok 4$' same_tag 8.2 4.1
  expect "plan-ci-tags: 8.3 carries the tag of 3.5, the cases task whose row it repairs" 0 '^ok 3$' same_tag 8.3 3.5
}

# split_bullets FILE: the lines of FILE that are bullets split from the bullet
# before them by a blank line; ok when there are none.
split_bullets() {
  n=$(awk '/^- / { if (blank && bullet) print NR ": " substr($0, 1, 40); bullet = 1; blank = 0; next } /^$/ { blank = 1; next } { bullet = 0; blank = 0 }' "$1")
  test -z "$n" && echo ok || { printf '%s\n' "$n"; return 1; }
}
design_text() { p=$(pr_text) && printf '%s\n' "$(dirname "$p")/design.md"; }
design_list() { split_bullets "$(design_text)"; }

# One-time check of the design's bullet lists: it reads the change's design.md.
group_plan_design_list() {
  expect "plan-design-list: no bullet of design.md is split from the one before it by a blank line" 0 '^ok$' design_list
}

# One-time check of the pull request text of plans-as-changes: it reads the change's files.
group_plan_pr_text() {
  expect "plan-pr-text: pr.md counts the tasks that tasks.md lists" 0 '^ok [0-9]+$' pr_text_count
  expect "plan-pr-text: a Changes bullet of pr.md names the CI repairs of tools/workflow_test.sh" 0 '^- .*CI.*tools/workflow_test[.]sh' sh -c 'p=$(sed -n "/^## Changes/,/^## Testing/p" "$1") && printf "%s\n" "$p"' _ "$(pr_text)"
}

# pr_review_bullet: the code review bullet of the Testing section of pr.md.
pr_review_bullet() {
  p=$(pr_text) || return 1
  sed -n '/^## Testing/,/^## Notes/p' "$p" | grep -E '^- .*the code review'
}
# pr_review_count: ok when that bullet counts as many findings as tasks.md has review tasks.
pr_review_count() {
  p=$(pr_text) || return 1
  n=$(grep -c -E '[)] \[review\] [(]test: ' "$(dirname "$p")/tasks.md")
  pr_review_bullet | grep -q -E "found $n findings" && echo "ok $n"
}

# One-time check of the review bullet of pr.md: it reads the change's files.
group_plan_pr_review() {
  expect "plan-pr-review: the code review bullet counts the review tasks that tasks.md lists" 0 '^ok [0-9]+$' pr_review_count
  expect "plan-pr-review: the bullet names the pull request text among the subjects" 0 'pull request text' pr_review_bullet
}

# pr_citation_count: ok N when pr.md counts as many From citations as docs/deferred.md holds of the finished sprints.
pr_citation_count() {
  p=$(pr_text) || return 1
  n=$(grep -c -E '^- From: .*docs/sp''rints/sprint[.]20261211T11041[0-7]Z[.]md' "$root/docs/deferred.md")
  grep -q -E "Change the $n From citations of docs/deferred[.]md" "$p" && echo "ok $n"
}

# One-time check of the citation count of pr.md: it reads the change's pr.md and docs/deferred.md.
group_plan_pr_citations() {
  expect "plan-pr-citations: pr.md counts the From citations that docs/deferred.md holds" 0 '^ok 17$' pr_citation_count
}

# proposal_range: ok FIRST LAST when the What Changes bullet of proposal.md that names review round 3
# names the tasks of theme 9 of tasks.md from its first to its last, as "tasks 9.F to 9.L".
proposal_range() {
  p=$(pr_text) || return 1
  d=$(dirname "$p")
  f=$(sed -n '/^## 9[.]/,$ s/^- \[[ x]\] \(9[.][0-9]*\) .*/\1/p' "$d/tasks.md" | sed -n 1p)
  l=$(sed -n '/^## 9[.]/,$ s/^- \[[ x]\] \(9[.][0-9]*\) .*/\1/p' "$d/tasks.md" | tail -n 1)
  sed -n '/^## What Changes/,/^## Capabilities/p' "$d/proposal.md" | grep -E 'review round 3' | grep -q -F "tasks $f to $l" && echo "ok $f $l"
}

# One-time check of the review bullet of proposal.md: it reads the change's proposal.md and tasks.md.
group_plan_proposal_range() {
  expect "plan-proposal-range: the proposal names the tasks of review round 3 from the first to the last" 0 '^ok 9[.]1 9[.][0-9]+$' proposal_range
}

# outcome_guarded ARGS: ok when the outcome command of a happy run passes the runner guard.
outcome_guarded() { c=$(flowcmd happy "$1" 'runner: outcome') && runnerguard "$c" && echo ok; }

group_plan_ship() {
  a='{"change":"c","branch":"chore/c"}'
  p='{"change":"p","branch":"chore/p","plan":"plan the run_state backlog"}'
  expect "plan-ship: the outcome runs outcome CHANGE with no second argument and adds docs/deferred.md" 0 'workflow[.]sh outcome c && git add docs/deferred[.]md && ' flowcmd happy "$a" 'runner: outcome'
  expect "plan-ship: the defer commit is docs(deferred): defer the unfinished tasks" 0 'git commit -q -m "docs[(]deferred[)]: defer the unfinished tasks" -m "Co-Authored-By: Claude <noreply@anthropic.com>"' flowcmd happy "$a" 'runner: outcome'
  expect "plan-ship: the outcome names no docs/sp''rints path and no docs(sprints) subject" 0 '^none$' cmdlacks happy "$a" 'runner: outcome' 'docs/sp''rints|docs[(]sprints[)]'
  expect "plan-ship: the outcome command passes the runner guard" 0 '^ok$' outcome_guarded "$a"
  expect "plan-ship: a plan run has no outcome step" 0 '^0$' flow2count '"runner: outcome"' happy "$p"
}

# meta KEY: the value of KEY in the meta of deliver.js.
meta() { sed -n "s/^  $1: '\\(.*\\)',\$/\\1/p" "$wf"; }

group_plan_meta() {
  expect "plan-meta: the description names a plan and a planned change" 0 'plan every request, or deliver one planned change' meta description
  expect "plan-meta: whenToUse names { change, branch } to deliver a planned change" 0 'names a planned change to deliver [(][{] change, branch [}][)]' meta whenToUse
  expect "plan-meta: whenToUse keeps { change, branch, plan } for the planner" 0 '[{] change, branch, plan [}]' meta whenToUse
  expect "plan-meta: whenToUse keeps decided and reviews" 0 'add decided, a list of the finding titles.*add reviews, the review rounds' meta whenToUse
  expect "plan-meta: the description and whenToUse name no sprint file" 0 '^none$' sh -c "if { sed -n \"s/^  description: '\\(.*\\)',\\\$/\\1/p; s/^  whenToUse: '\\(.*\\)',\\\$/\\1/p\" '$wf'; } | grep -q -i sprint; then echo found; else echo none; fi"
  expect "plan-meta: the script names no sprint file or sprint arg" 0 '^none$' sh -c "if sed 's/\\[sprint N\\]//g; s/sprintf//g' '$wf' | grep -q -i sprint; then echo found; else echo none; fi"
}

# plan_repo DIR ACTION [BRANCH]: a repository whose base commit (the tag base)
# holds both lane queues, tools/workflow.sh, docs/design.md, and the open
# changes p and own, each with a plan.md; the branch (default chore/own)
# adds a queue line to each lane, then does ACTION: add (a new change q with
# a plan.md), other (a note), docs-sprint (a file under the old sprint directory), staged
# (a new plan.md, staged only), archive (own's plan.md moved to the archive),
# archive-edit (the same, with a line added), archive-other (p's moved), modify
# or delete (p's plan.md), modify-own, staged-modify (p's, staged only),
# amend (a new change q with a plan.md, and p's plan.md amended),
# amend-delete (q added, p's plan.md deleted), amend-staged (q added and p's
# plan.md amended, both staged only), amend-own (q added, then q's plan.md
# amended in a later commit), amend-own-delete (q added, then deleted).
plan_repo() {
  rm -rf "$1" && mkdir -p "$1/docs" "$1/tools" "$1/openspec/changes/p" "$1/openspec/changes/own" "$1/openspec/changes/archive/2026-12-01-old" || return 1
  (
    cd "$1" && git_q init -q && echo d > docs/design.md && echo w > tools/workflow.sh &&
      printf '# Queue\n\n1. `a` (T2, estimated small): one.\n' > docs/queue-feature.md && printf '# Queue\n\n1. `b` (T2, estimated small): two.\n' > docs/queue-backlog.md &&
      sprint openspec/changes/p/plan.md && sprint openspec/changes/own/plan.md && sprint openspec/changes/archive/2026-12-01-old/plan.md &&
      commit_all "chore: base" && git_q tag base && git_q checkout -q -b "${3:-chore/own}" &&
      printf '2. `c` (T2, estimated small): three.\n' >> docs/queue-feature.md && printf '2. `d` (T2, estimated small): four.\n' >> docs/queue-backlog.md &&
      commit_all "chore: both" || exit 1
    case "$2" in
      add) mkdir openspec/changes/q && sprint openspec/changes/q/plan.md && commit_all "chore: plan" ;;
      other) echo n > docs/note.md && commit_all "chore: note" ;;
      docs-sprint) mkdir docs/sp""rints && echo s > docs/sp""rints/sprint.20261130T120000Z.md && commit_all "chore: sprint" ;;
      staged) mkdir openspec/changes/q && sprint openspec/changes/q/plan.md && git_q add -A ;;
      archive) mkdir -p openspec/changes/archive/2026-12-14-own && git_q mv openspec/changes/own/plan.md openspec/changes/archive/2026-12-14-own/plan.md && commit_all "chore: archive" ;;
      archive-edit) mkdir -p openspec/changes/archive/2026-12-14-own && git_q mv openspec/changes/own/plan.md openspec/changes/archive/2026-12-14-own/plan.md && echo more >> openspec/changes/archive/2026-12-14-own/plan.md && commit_all "chore: archive" ;;
      archive-other) mkdir -p openspec/changes/archive/2026-12-14-p && git_q mv openspec/changes/p/plan.md openspec/changes/archive/2026-12-14-p/plan.md && commit_all "chore: archive" ;;
      modify) echo more >> openspec/changes/p/plan.md && commit_all "chore: amend" ;;
      modify-own) echo more >> openspec/changes/own/plan.md && commit_all "chore: amend" ;;
      delete) git_q rm -q openspec/changes/p/plan.md && commit_all "chore: drop" ;;
      staged-modify) echo more >> openspec/changes/p/plan.md && git_q add -A ;;
      amend) mkdir openspec/changes/q && sprint openspec/changes/q/plan.md && echo more >> openspec/changes/p/plan.md && commit_all "chore: plan" ;;
      amend-delete) mkdir openspec/changes/q && sprint openspec/changes/q/plan.md && git_q rm -q openspec/changes/p/plan.md && commit_all "chore: plan" ;;
      amend-staged) mkdir openspec/changes/q && sprint openspec/changes/q/plan.md && echo more >> openspec/changes/p/plan.md && git_q add -A ;;
      amend-own) mkdir openspec/changes/q && sprint openspec/changes/q/plan.md && commit_all "chore: plan" && echo more >> openspec/changes/q/plan.md && commit_all "chore: amend" ;;
      amend-own-delete) mkdir openspec/changes/q && sprint openspec/changes/q/plan.md && commit_all "chore: plan" && git_q rm -q openspec/changes/q/plan.md && commit_all "chore: drop" ;;
      type-change) rm openspec/changes/p/plan.md && ln -s ../own/plan.md openspec/changes/p/plan.md && commit_all "chore: link" ;;
      type-change-staged) rm openspec/changes/p/plan.md && ln -s ../own/plan.md openspec/changes/p/plan.md && git_q add -A ;;
      archived-modify) echo more >> openspec/changes/archive/2026-12-01-old/plan.md && commit_all "chore: amend" ;;
      archived-delete) git_q rm -q openspec/changes/archive/2026-12-01-old/plan.md && commit_all "chore: drop" ;;
      archived-type-change) rm openspec/changes/archive/2026-12-01-old/plan.md && ln -s ../../own/plan.md openspec/changes/archive/2026-12-01-old/plan.md && commit_all "chore: link" ;;
      archived-staged) echo more >> openspec/changes/archive/2026-12-01-old/plan.md && git_q add -A ;;
      merge-clean) me=$(git_q rev-parse --abbrev-ref HEAD) && git_q checkout -q -b side base && echo n > docs/note.md && commit_all "chore: side" && git_q checkout -q "$me" && git_q merge -q --no-ff -m "chore: merge side

Co-Authored-By: Claude <noreply@anthropic.com>" side ;;
      merge) me=$(git_q rev-parse --abbrev-ref HEAD) && git_q checkout -q -b side base && echo more >> openspec/changes/p/plan.md && commit_all "chore: side" && git_q checkout -q "$me" && git_q merge -q --no-ff -m "chore: merge side

Co-Authored-By: Claude <noreply@anthropic.com>" side ;;
    esac
  )
}
# planlane ACTION: the queue line docs_lint prints for the plan_repo branch.
planlane() { plan_repo "$work/pn" "$1" > /dev/null 2>&1; (cd "$work/pn" && BASE=base sh "$here/docs_lint.sh" "$work/pn" 2>&1 | grep '^ok   queue\|^FAIL queue'); }

group_plan_lane() {
  expect "plan-lane: a branch that adds a change's plan.md is the planner's, both lanes checked" 0 '^ok   queue: 4 item' planlane add
  expect "plan-lane: a branch that stages a new plan.md is the planner's too" 0 '^ok   queue: 4 item' planlane staged
  expect "plan-lane: a branch that adds no plan.md keeps its own lane" 0 'the backlog lane' planlane other
  expect "plan-lane: an archive move of a plan.md is not the planner's" 0 'the backlog lane' planlane archive
  expect "plan-lane: a file added under docs/sp""rints is not the planner's" 0 'the backlog lane' planlane docs-sprint
  expect "plan-lane: a plan.md that only changes keeps its branch's own lane" 0 'the backlog lane' planlane modify-own
}

# planfreeze ACTION: the freeze lines docs_lint prints for the plan_repo branch.
planfreeze() { plan_repo "$work/pf" "$1" > /dev/null 2>&1; (cd "$work/pf" && BASE=base sh "$here/docs_lint.sh" "$work/pf" 2>&1 | grep '^ok   freeze\|^FAIL freeze'); }

group_plan_freeze() {
  expect "plan-freeze: a branch that touches no plan.md passes" 0 '^ok   freeze' planfreeze other
  expect "plan-freeze: a commit that modifies another change's plan.md fails, naming it" 0 '^FAIL freeze: .*openspec/changes/p/plan[.]md' planfreeze modify
  expect "plan-freeze: a commit that modifies the branch's own plan.md fails" 0 '^FAIL freeze: .*openspec/changes/own/plan[.]md' planfreeze modify-own
  expect "plan-freeze: a commit that deletes a plan.md fails" 0 '^FAIL freeze: .*openspec/changes/p/plan[.]md' planfreeze delete
  expect "plan-freeze: a staged edit of a plan.md fails" 0 '^FAIL freeze: .*openspec/changes/p/plan[.]md' planfreeze staged-modify
  expect "plan-freeze: the archive move of the branch's own plan.md, byte for byte, passes" 0 '^ok   freeze' planfreeze archive
  expect "plan-freeze: an archive move that edits the plan.md fails" 0 '^FAIL freeze: .*openspec/changes/own/plan[.]md' planfreeze archive-edit
  expect "plan-freeze: the archive move of another change's plan.md fails" 0 '^FAIL freeze: .*openspec/changes/p/plan[.]md' planfreeze archive-other
  expect "plan-freeze: a branch that adds a plan.md still fails for editing another change's" 0 '^FAIL freeze: .*openspec/changes/p/plan[.]md' planfreeze amend
  expect "plan-freeze: a planner's branch may amend the plan.md it adds" 0 '^ok   freeze' planfreeze amend-own
  expect "plan-freeze: a plan.md a branch adds is no existing plan.md" 0 '^ok   freeze' planfreeze add
  expect "plan-freeze: the docs lint header names the freeze" 0 '^ok$' has "$here/docs_lint.sh" '#   freeze '
}

# plan-freeze-lane: the planner's lane (a branch that adds a plan.md) does not
# lift the freeze of the plan.md files that stood where the branch began.
group_plan_freeze_lane() {
  expect "plan-freeze-lane: a branch that adds a dummy plan.md and edits another's still fails" 0 '^FAIL freeze: .*openspec/changes/p/plan[.]md' planfreeze amend
  expect "plan-freeze-lane: a branch that adds a dummy plan.md and deletes another's still fails" 0 '^FAIL freeze: .*openspec/changes/p/plan[.]md' planfreeze amend-delete
  expect "plan-freeze-lane: a branch that stages a dummy plan.md and an edit of another's still fails" 0 '^FAIL freeze: .*openspec/changes/p/plan[.]md' planfreeze amend-staged
  expect "plan-freeze-lane: the plan.md a branch adds may be amended by the branch" 0 '^ok   freeze' planfreeze amend-own
  expect "plan-freeze-lane: the plan.md a branch adds may be dropped by the branch" 0 '^ok   freeze' planfreeze amend-own-delete
  expect "plan-freeze-lane: the docs lint header says a branch edits only the plan.md it adds" 0 '^ok$' has "$here/docs_lint.sh" '#   freeze    only the plan.md a branch adds'
}

# plan-freeze-type: a type change of a plan.md (a symlink in its place) is an
# edit of the plan.md too.
group_plan_freeze_type() {
  expect "plan-freeze-type: a commit that swaps a plan.md for a symlink fails" 0 '^FAIL freeze: .*openspec/changes/p/plan[.]md' planfreeze type-change
  expect "plan-freeze-type: a staged swap of a plan.md for a symlink fails" 0 '^FAIL freeze: .*openspec/changes/p/plan[.]md' planfreeze type-change-staged
  expect "plan-freeze-type: a branch that touches no plan.md still passes" 0 '^ok   freeze' planfreeze other
  expect "plan-freeze-type: the archive move of the branch's own plan.md still passes" 0 '^ok   freeze' planfreeze archive
  expect "plan-freeze-type: the plan.md a branch adds may still be amended" 0 '^ok   freeze' planfreeze amend-own
}

# plan-freeze-merge: a plan.md edit that only a merge commit carries is seen.
group_plan_freeze_merge() {
  expect "plan-freeze-merge: a merge commit that carries an edit of a plan.md fails" 0 '^FAIL freeze: .*openspec/changes/p/plan[.]md' planfreeze merge
  expect "plan-freeze-merge: a merge that carries no plan.md edit passes" 0 '^ok   freeze' planfreeze merge-clean
  expect "plan-freeze-merge: the archive move of the branch's own plan.md still passes" 0 '^ok   freeze' planfreeze archive
  expect "plan-freeze-merge: the plan.md a branch adds may still be amended" 0 '^ok   freeze' planfreeze amend-own
}

# plan-freeze-archived: a delivered change's plan.md, under the archive, is as
# frozen as an open one; the archive move of the branch's own plan.md is not.
group_plan_freeze_archived() {
  expect "plan-freeze-archived: a commit that edits an archived plan.md fails" 0 '^FAIL freeze: .*openspec/changes/archive/2026-12-01-old/plan[.]md' planfreeze archived-modify
  expect "plan-freeze-archived: a commit that deletes an archived plan.md fails" 0 '^FAIL freeze: .*openspec/changes/archive/2026-12-01-old/plan[.]md' planfreeze archived-delete
  expect "plan-freeze-archived: a commit that swaps an archived plan.md for a symlink fails" 0 '^FAIL freeze: .*openspec/changes/archive/2026-12-01-old/plan[.]md' planfreeze archived-type-change
  expect "plan-freeze-archived: a staged edit of an archived plan.md fails" 0 '^FAIL freeze: .*openspec/changes/archive/2026-12-01-old/plan[.]md' planfreeze archived-staged
  expect "plan-freeze-archived: a branch that touches no plan.md passes beside an archived one" 0 '^ok   freeze' planfreeze other
  expect "plan-freeze-archived: the archive move of the branch's own plan.md still passes" 0 '^ok   freeze' planfreeze archive
  expect "plan-freeze-archived: the plan.md a branch adds may still be amended" 0 '^ok   freeze' planfreeze amend-own
  expect "plan-freeze-archived: the docs lint header says the archived plan.md is frozen" 0 '^ok$' has "$here/docs_lint.sh" 'an archived one too'
}

# planfreeze_on BRANCH ACTION: the freeze lines for the plan_repo branch BRANCH.
planfreeze_on() { plan_repo "$work/pf" "$2" "$1" > /dev/null 2>&1; (cd "$work/pf" && BASE=base sh "$here/docs_lint.sh" "$work/pf" 2>&1 | grep '^ok   freeze\|^FAIL freeze'); }

# plan-freeze-branch: the archive move of a plan.md is read for the change the
# branch is named after, which docs/workflow.md says as a rule.
group_plan_freeze_branch() {
  expect "plan-freeze-branch: the archive move passes on the branch named after its change" 0 '^ok   freeze' planfreeze_on chore/own archive
  expect "plan-freeze-branch: the archive move of a change the branch is not named after fails" 0 '^FAIL freeze: .*openspec/changes/own/plan[.]md' planfreeze_on chore/other archive
  expect "plan-freeze-branch: the type of the branch does not matter, its name after it does" 0 '^ok   freeze' planfreeze_on feature/own archive
  expect "plan-freeze-branch: workflow.md says the branch of a delivery is type/CHANGE" 0 '^ok$' has "$root/docs/workflow.md" 'The branch of a delivery is `type/CHANGE`'
  expect "plan-freeze-branch: workflow.md says why, the freeze reads the change from the branch name" 0 '^ok$' has "$root/docs/workflow.md" 'reads the change whose plan.md the archive moves from the name after the type'
}

# plan_gate_repo DIR ACTION: a repository whose base commit (the tag base)
# holds tools/workflow.sh and the delivering change c, with a plan.md and a
# proposal.md; the branch chore/c changes tools/workflow.sh, a process file,
# no process doc, then does ACTION: planned (a planned change p, its plan.md
# and a proposal.md saying CLAUDE.md stays), own (c's proposal says so),
# both (the two), archived (c is archived, its proposal saying so).
plan_gate_repo() {
  rm -rf "$1" && mkdir -p "$1/tools" "$1/openspec/changes/c" || return 1
  (
    cd "$1" && git_q init -q && echo w > tools/workflow.sh && sprint openspec/changes/c/plan.md && printf '# Proposal\n' > openspec/changes/c/proposal.md &&
      commit_all "chore: base" && git_q tag base && git_q checkout -q -b chore/c && echo more >> tools/workflow.sh || exit 1
    line='- CLAUDE.md: unchanged, no step changes'
    case "$2" in
      planned) mkdir openspec/changes/p && sprint openspec/changes/p/plan.md && printf '# Proposal\n\n%s\n' "$line" > openspec/changes/p/proposal.md ;;
      own) printf '# Proposal\n\n%s\n' "$line" > openspec/changes/c/proposal.md ;;
      both) mkdir openspec/changes/p && sprint openspec/changes/p/plan.md && printf '# Proposal\n\n%s\n' "$line" > openspec/changes/p/proposal.md && printf '# Proposal\n\n%s\n' "$line" > openspec/changes/c/proposal.md ;;
      archived) mkdir -p openspec/changes/archive && git_q mv openspec/changes/c openspec/changes/archive/2026-12-14-c && printf '# Proposal\n\n%s\n' "$line" > openspec/changes/archive/2026-12-14-c/proposal.md ;;
    esac
    commit_all "chore: change"
  )
}
plangate() { plan_gate_repo "$work/pg" "$1" > /dev/null 2>&1; (cd "$work/pg" && BASE=base sh "$here/gates.sh" docs 2>&1); }

group_plan_stays() {
  expect "plan-stays: a planned change's proposal does not satisfy the unchanged line" 1 'FAIL docs: a process file changed' plangate planned
  expect "plan-stays: the delivering change's own proposal keeps satisfying it" 0 '^ok   docs' plangate own
  expect "plan-stays: the delivering change's own proposal satisfies it beside a planned change's" 0 '^ok   docs' plangate both
  expect "plan-stays: the delivering change's archived proposal keeps satisfying it" 0 '^ok   docs' plangate archived
}

# The list of deferred tasks moved from the sprints directory to docs/deferred.md
# (a git mv, its history following): the groups below read the repository
# itself, so they run only by name. old_deferred is its old path, put together
# so that no file but the archive names it.
old_deferred="docs/sp""rints/def""erred.md"

# path_history_ok DIR PATH: ok when git log --follow finds more than one commit of
# PATH in DIR. A checkout marked shallow is excused only where the move cannot be
# asked: the oldest commit that lists the file is a cut-off commit of the checkout,
# as in CI's of two commits. A shallow checkout that holds that commit and its
# parent is asked like a whole history.
path_history_ok() {
  [ "$(git -C "$1" log --follow --format=%h -- "$2" | wc -l)" -gt 1 ] && { echo ok; return 0; }
  [ "$(git -C "$1" rev-parse --is-shallow-repository)" = true ] || return 1
  oldest=$(git -C "$1" log --format=%H -- "$2" | tail -n 1)
  test -n "$oldest" && grep -q -x "$oldest" "$(git -C "$1" rev-parse --path-format=absolute --git-path shallow)" && echo ok
}
deferred_history_ok() { path_history_ok "$1" docs/deferred.md; }

group_plan_deferred_move() {
  d="$root/docs/deferred.md"
  expect "plan-deferred-move: docs/deferred.md exists" 0 '^ok$' sh -c 'test -f "$1" && echo ok' _ "$d"
  expect "plan-deferred-move: the old list is gone" 0 '^ok$' sh -c 'test ! -e "$1" && echo ok' _ "$root/$old_deferred"
  # PIN is the line of the From line of the 30th entry (the row below says so):
  # a line added inside the first 30 entries moves it, a line the planner
  # appends after them does not.
  pin=420
  # The planner appends entries to the end, so the pins read the first PIN lines, the 30 entries the move carried, up to the From line of the 30th.
  expect "plan-deferred-move: its first $pin lines hold its 30 entries" 0 '^30$' sh -c 'head -n "$2" "$1" | grep -c "^## "' _ "$d" "$pin"
  expect "plan-deferred-move: its entry headings are unchanged" 0 '^a2e1e30957a99ee0d7ada8a67e52c699$' sh -c 'head -n "$2" "$1" | grep "^## " | md5sum | cut -d" " -f1' _ "$d" "$pin"
  expect "plan-deferred-move: its From lines are unchanged" 0 '^31a251d0f9cae6c2c35ffbd430b72a91$' sh -c 'head -n "$2" "$1" | grep "^- From:" | md5sum | cut -d" " -f1' _ "$d" "$pin"
  expect "plan-deferred-move: it keeps its $pin lines and any the planner appended" 0 '^ok$' sh -c 'test "$(wc -l < "$1" | tr -d " ")" -ge "$2" && echo ok' _ "$d" "$pin"
  expect "plan-deferred-move: the pin is the line of the From line of the 30th entry" 0 '^ok$' sh -c 'test "$(grep -n "^- From:" "$1" | sed -n 30p | cut -d: -f1)" = "$2" && echo ok' _ "$d" "$pin"
  # A checkout cut short, as CI's of two commits is, holds no history of the move to follow, so it cannot say; a checkout with more is asked.
  expect "plan-deferred-move: its history follows the move" 0 '^ok$' deferred_history_ok "$root"
}

group_plan_deferred_rules() {
  expect "plan-deferred-rules: a change to docs/deferred.md runs the tools tests" 0 '^tools$' toolsre docs/deferred.md
  expect "plan-deferred-rules: the old list path runs them no more" 1 '^$' toolsre "$old_deferred"
  expect "plan-deferred-rules: TOOLS_RE names the new list and not the old" 0 '^1 0$' sh -c 'printf "%s %s\n" "$(grep -c "docs/(conventions|pull-requests|workflow|deferred)" "$1/rules.sh")" "$(grep -c -F "$2" "$1/rules.sh")"' _ "$here" "$old_deferred"
  expect "plan-deferred-rules: the ci_scope case reads docs/deferred.md" 0 '^1 0$' sh -c 'printf "%s %s\n" "$(grep -c -x "tools_case true docs/deferred.md" "$1/tools_test.sh")" "$(grep -c -F "tools_case true $2" "$1/tools_test.sh")"' _ "$here" "$old_deferred"
  expect "plan-deferred-rules: outcome appends to docs/deferred.md and names no other list" 0 '^1 0$' sh -c 'printf "%s %s\n" "$(grep -c "^  deferred=docs/deferred.md$" "$1/workflow.sh")" "$(grep -c -F "$2" "$1/workflow.sh")"' _ "$here" "$old_deferred"
}

group_plan_deferred_comments() {
  for f in delete_path rename_path; do
    expect "plan-deferred-comments: $f says the gap is recorded in docs/deferred.md" 0 '^yes$' \
      sh -c 'c=$(tr "\n#" "  " < "$1" | tr -s " "); case $c in *"is recorded in docs/deferred.md"*) echo yes ;; esac' _ "$root/carat/use_cases/files/$f.rb"
    expect "plan-deferred-comments: $f names no other list" 1 '^$' grep -F -e "$old_deferred" "$root/carat/use_cases/files/$f.rb"
  done
  expect "plan-deferred-comments: the guard_lows deferred-links group reads docs/deferred.md" 0 '^yes$' \
    sh -c 'grep -q -F -e "\$root/docs/deferred.md" "$1/guard_lows_test.sh" && ! grep -q -F -e "$2" "$1/guard_lows_test.sh" && echo yes' _ "$here" "$old_deferred"
  expect "plan-deferred-comments: the deferred-links group passes" 0 '^ok   guard lows: deferred-links$' sh "$here/guard_lows_test.sh" deferred-links
}

# readers FILE GROUP...: the groups of a test file that read the list, which
# run with the toolchain on the PATH as the tests of tools/ run.
readers() {
  f=$1
  shift
  (cd "$root" && PATH="${PREFIX:-$root/tmp/.toolchain}/bin:$PATH" sh "tools/$f" "$@")
}

group_plan_deferred_readers() {
  expect "plan-deferred-readers: no script of tools/ names the old list" 0 '^0$' sh -c 'cd "$1" && grep -l -F -e "$2" tools/*.sh | wc -l | tr -d " "' _ "$root" "$old_deferred"
  expect "plan-deferred-readers: rbs_domain reads docs/deferred.md" 0 '^ok   rbs domain: deferred$' readers rbs_domain_test.sh deferred
  expect "plan-deferred-readers: rbs_guard reads docs/deferred.md" 0 '^ok   rbs guard: ' readers rbs_guard_test.sh
  expect "plan-deferred-readers: rbs_helpers reads docs/deferred.md" 0 '^ok   rbs helpers: deferred$' readers rbs_helpers_test.sh deferred
  expect "plan-deferred-readers: rbs_plugins reads docs/deferred.md" 0 '^ok   rbs plugins: deferred deferred-comma$' readers rbs_plugins_test.sh deferred deferred-comma
  expect "plan-deferred-readers: rbs_strict reads docs/deferred.md" 0 '^ok   rbs strict: docs-rule deferred deferred-where$' readers rbs_strict_test.sh docs-rule deferred deferred-where
  expect "plan-deferred-readers: rbs_tests reads docs/deferred.md" 0 '^ok   rbs tests: deferred$' readers rbs_tests_test.sh deferred
  expect "plan-deferred-readers: rbs_use_cases reads docs/deferred.md" 0 '^ok   rbs use cases: deferred$' readers rbs_use_cases_test.sh deferred
  expect "plan-deferred-readers: rbs_adapters reads docs/deferred.md" 0 '^ok   rbs adapters: deferred wired-publish-open$' readers rbs_adapters_test.sh deferred wired-publish-open
  expect "plan-deferred-readers: backlog_sweep reads docs/deferred.md" 0 '^ok   backlog sweep: state-file-moved cmdline-budget$' readers backlog_sweep_test.sh state-file-moved cmdline-budget
  expect "plan-deferred-readers: plugins_out reads docs/deferred.md" 0 '^ok   plugins out: decision$' readers plugins_out_test.sh decision
  expect "plan-deferred-readers: runner_shards reads docs/deferred.md" 0 '^ok   runner shards: decision$' readers runner_shards_test.sh decision
  expect "plan-deferred-readers: spinel_pin reads docs/deferred.md" 0 '^ok   spinel pin: concurrency sprint-tags notes-clash$' readers spinel_pin_test.sh concurrency sprint-tags notes-clash
  expect "plan-deferred-readers: upstream_requests reads docs/deferred.md" 0 '^ok   upstream requests: entries$' readers upstream_requests_test.sh entries
  expect "plan-deferred-readers: glass_warm_plan reads docs/deferred.md" 0 '^ok   glass warm plan: ' readers glass_warm_plan_test.sh
  expect "plan-deferred-readers: the backlog sweeps sprint test still pins the sprint's wording of the list" 0 '^0$' sh -c 'cd "$1" && sh tools/backlog_sweeps_sprint_test.sh path capture 2>&1 | grep -c "of the sprint"; true' _ "$root"
  expect "plan-deferred-readers: the planner reads docs/deferred.md" 0 '^ok$' has "$root/.claude/agents/planner.md" 'docs/deferred.md'
}

# The cases gate of tools/gates.sh passes for this branch: it changes scripts of
# tools/, so tools/tools_test.sh adds an expect case. It reads the branch against
# origin/main, so it runs only by name.
group_plan_cases() {
  # CI checks out the merge commit of the pull request and holds no origin/main: the base is then the merge commit's first parent, main's tip.
  expect "plan-cases: the cases gate passes for this branch" 0 '^ok   cases' sh -c 'cd "$1" && b=origin/main; git rev-parse --verify -q origin/main > /dev/null || ! git rev-parse --verify -q HEAD^2 > /dev/null || b=HEAD^1; BASE=$b sh tools/gates.sh cases' _ "$root"
}

# The five one-shot tests of finished sprints, the sprint-tags groups of the
# adapters test, and the accounted groups of the backlog sweep test are gone with
# the sprint files they read, and so are their rows of tools/tools_test.sh and
# their lines of docs/codebase-map.md: the groups below read the repository itself.
group_plan_delete_tests() {
  for f in sprint_refs git_sprint code_band_plan reading_mermaid_sprint compile_root_cause_sprint; do
    expect "plan-delete-tests: tools/${f}_test.sh is deleted" 0 '^ok$' sh -c 'test ! -e "$1" && echo ok' _ "$here/${f}_test.sh"
    expect "plan-delete-tests: tools_test.sh has no row of ${f}_test.sh" 1 '^$' grep -F -e "${f}_test.sh" "$here/tools_test.sh"
    expect "plan-delete-tests: the map lists no ${f}_test.sh" 1 '^$' grep -F -e "tools/${f}_test.sh" "$root/docs/codebase-map.md"
  done
  expect "plan-delete-tests: the adapters test has no sprint-tags group" 2 '^unknown group: sprint-tags$' sh "$here/rbs_adapters_test.sh" sprint-tags
  expect "plan-delete-tests: the adapters test has no wired-sprint-tags group" 2 '^unknown group: wired-sprint-tags$' sh "$here/rbs_adapters_test.sh" wired-sprint-tags
  expect "plan-delete-tests: tools_test.sh has no row of the adapters sprint-tags groups" 1 '^$' grep -F -e "rbs_adapters_test.sh sprint-tags" -e "rbs_adapters_test.sh wired-sprint-tags" "$here/tools_test.sh"
  for n in 2 3 4 5 6 7 8 9 10; do
    expect "plan-delete-tests: the backlog sweep test has no accounted-$n group" 2 "^unknown group: accounted-$n\$" sh "$here/backlog_sweep_test.sh" accounted-$n
  done
  expect "plan-delete-tests: tools_test.sh has no row of an accounted group" 1 '^$' grep -E "backlog sweep: the accounted-[0-9]+ group" "$here/tools_test.sh"
  expect "plan-delete-tests: the sweep test's usage header and groups line agree" 0 '^ok   backlog sweep: usage-groups tools-test-cases$' sh "$here/backlog_sweep_test.sh" usage-groups tools-test-cases
  expect "plan-delete-tests: the archived groups still pass" 0 '^ok   backlog sweep: archived-paths archived-decoy$' sh "$here/backlog_sweep_test.sh" archived-paths archived-decoy
  expect "plan-delete-tests: the two deferred-source groups still pass" 0 '^ok   backlog sweep: image-viewer-deferred openspec-deferred$' sh "$here/backlog_sweep_test.sh" image-viewer-deferred openspec-deferred
}

# The citations of deleted sprint files in docs/deferred.md and
# docs/spinel-notes.md name them as plain text, so docs_lint's paths check
# (a backticked path must exist) passes without an exemption.
group_plan_citations() {
  expect "plan-citations: the paths check of docs_lint passes" 0 '^ok   paths' sh -c 'sh "$1/docs_lint.sh" "$2" 2>&1 | grep "paths"' _ "$here" "$root"
  expect "plan-citations: no backticked citation of a deleted sprint is left in the list" 1 '^$' grep -E '`docs/sp''rints/sprint\.20261211T11041[0-7]Z\.md`' "$root/docs/deferred.md"
  expect "plan-citations: the list's 17 From lines still name the deleted sprints" 0 '^17$' grep -c -E '^- From: .*docs/sp''rints/sprint\.20261211T11041[0-7]Z\.md' "$root/docs/deferred.md"
  expect "plan-citations: the spinel notes name the deleted sprint as plain text" 0 '^1$' grep -c -E '[^`]docs/sp''rints/sprint\.20261204T00245[3]Z\.md[^`]' "$root/docs/spinel-notes.md"
}

# CLAUDE.md differs from main by exactly the three lines the user approved
# (lines 27 to 29); every other line is pinned by the md5 of the file without
# them, taken at main 6ac9947b.
group_plan_claude() {
  c="$root/CLAUDE.md"
  expect "plan-claude: line 27 is the approved planner line" 0 '^ok$' sh -c 'test "$(sed -n 27p "$1")" = "- The planner writes every plan into openspec/changes/NAME/plan.md, which only the planner edits." && echo ok' _ "$c"
  expect "plan-claude: line 28 is the approved delivery line" 0 '^ok$' sh -c 'test "$(sed -n 28p "$1")" = "- The deliver workflow delivers one planned change: the contributor applies its plan'"'"'s tasks test first, a reviewer agent reviews each round, and the contributor applies the reviewer'"'"'s findings test first and archives; verify, the push, and the merge follow." && echo ok' _ "$c"
  expect "plan-claude: line 29 is the approved deferred line" 0 '^ok$' sh -c 'test "$(sed -n 29p "$1")" = "- Work set aside goes to docs/deferred.md." && echo ok' _ "$c"
  expect "plan-claude: no other line differs from main" 0 '^41b2b7e407dd43f4e6bfaa7bd8d2d1b0$' sh -c 'sed "27,29d" "$1" | md5sum | cut -d" " -f1' _ "$c"
  expect "plan-claude: it keeps its 36 lines" 0 '^36$' sh -c 'wc -l < "$1" | tr -d " "' _ "$c"
}

# docs/workflow.md describes a plan as a change's plan.md. Its format
# example, fenced as plan, passes plan-check as a fixture.
group_plan_workflow_doc() {
  doc="$root/docs/workflow.md"
  expect "plan-workflow-doc: workflow.md names no sprint file and no sprints directory" 1 '^$' grep -E -e 'docs/sp''rints|sprint file|sprint[.]YYYY|\{ change, branch, sprint \}' "$doc"
  expect "plan-workflow-doc: it has a Plans section and no Sprints section" 0 '^1 0$' sh -c 'printf "%s %s\n" "$(grep -c -x "## Plans" "$1")" "$(grep -c -x "## Sprints" "$1")"' _ "$doc"
  expect "plan-workflow-doc: the plan is openspec/changes/NAME/plan.md, frozen to the planner and archived with its change" 0 '^yes$' \
    sh -c 'grep -q -F "openspec/changes/NAME/plan.md" "$1" && grep -q -F "only the planner edits" "$1" && grep -q -F "archived with its change" "$1" && echo yes' _ "$doc"
  expect "plan-workflow-doc: a delivery takes { change, branch } and preflights the change" 0 '^yes$' \
    sh -c 'grep -q -F "takes \`{ change, branch }\`" "$1" && grep -q -F "preflight contributor CHANGE" "$1" && grep -q -F "outcome CHANGE" "$1" && echo yes' _ "$doc"
  expect "plan-workflow-doc: deferred tasks go to docs/deferred.md" 0 '^yes$' sh -c 'grep -q -F "docs/deferred.md" "$1" && echo yes' _ "$doc"
  expect "plan-workflow-doc: the planner step names plan-check" 0 '^yes$' sh -c 'grep -q -F "plan-check CHANGE" "$1" && echo yes' _ "$doc"
  expect "plan-workflow-doc: the format example is fenced as plan" 0 '^1 0$' sh -c 'printf "%s %s\n" "$(grep -c -x "\`\`\`plan" "$1")" "$(grep -c -x "\`\`\`sprint" "$1")"' _ "$doc"
  mkdir -p "$work/wdoc/openspec/changes/ex"
  awk '/^```plan$/ { on = 1; next } on && /^```$/ { exit } on' "$doc" > "$work/wdoc/openspec/changes/ex/plan.md"
  expect "plan-workflow-doc: the example in workflow.md passes plan-check as a fixture" 0 '^plan: ok, 1 tasks$' sh -c 'cd "$1" && sh "$2" plan-check ex' _ "$work/wdoc" "$wsh"
}

# The three agents that read or write a plan name the change's plan.md where
# they named a sprint file.
group_plan_agents() {
  ag="$root/.claude/agents"
  for f in planner contributor reviewer; do
    expect "plan-agents: $f.md names no sprint file, no sprints directory, and no sprint-check" 1 '^$' grep -E -e 'sprint file|docs/sp''rints|sprint[.]TIMESTAMP|sprint-check' "$ag/$f.md"
  done
  expect "plan-agents: planner.md writes openspec/changes/NAME/plan.md" 0 '^yes$' sh -c 'grep -q -F "openspec/changes/NAME/plan.md" "$1" && echo yes' _ "$ag/planner.md"
  expect "plan-agents: the description of planner.md says it plans every change" 0 '^yes$' sh -c 'sed -n "3p" "$1" | grep -q -F "Plans every change of the workflow at once" && echo yes' _ "$ag/planner.md"
  expect "plan-agents: planner.md puts a .openspec.yaml with skip_specs and a short proposal.md beside the plan" 0 '^yes$' sh -c 'grep -q -F ".openspec.yaml" "$1" && grep -q -F "skip_specs: true" "$1" && grep -q -F "short \`proposal.md\`" "$1" && echo yes' _ "$ag/planner.md"
  expect "plan-agents: the record task of planner.md runs plan-check NAME" 0 '^yes$' sh -c 'grep -q -F "(test: sh tools/workflow.sh plan-check NAME)" "$1" && echo yes' _ "$ag/planner.md"
  expect "plan-agents: planner.md still reads docs/deferred.md" 0 '^ok$' has "$ag/planner.md" 'docs/deferred.md'
  expect "plan-agents: contributor.md delivers one planned change and reads the change's plan.md" 0 '^yes$' sh -c 'grep -q -F "You deliver one planned change" "$1" && grep -q -F "Read the change'"'"'s plan.md and the code every task touches" "$1" && echo yes' _ "$ag/contributor.md"
  expect "plan-agents: contributor.md keeps a finding inside the plan's tasks and one task per plan task" 0 '^3$' sh -c 'grep -c -F -e "outside the plan'"'"'s tasks" -e "One task per plan task" "$1"' _ "$ag/contributor.md"
  expect "plan-agents: contributor.md says the plan.md is frozen" 0 '^ok$' has "$ag/contributor.md" "plan.md is frozen: never edit or delete it"
  expect "plan-agents: contributor.md keeps the [sprint N] tag of tasks.md" 0 '^ok$' has "$ag/contributor.md" '[sprint N]'
  expect "plan-agents: reviewer.md reads the change's plan.md" 0 '^ok$' has "$ag/reviewer.md" "and the change's plan.md"
  expect "plan-agents: the agents stay within 8 KiB" 0 '^ok$' sh -c 'for f in "$1"/*.md; do test "$(wc -c < "$f")" -le 8192 || exit 1; done; echo ok' _ "$ag"
}

# conventions.md and the code map name plans as changes and list docs/deferred.md.
group_plan_map() {
  m="$root/docs/codebase-map.md"
  g=$(awk '/^### Planning records$/ { on = 1; next } on && /^#/ { exit } on' "$m")
  expect "plan-map: conventions.md says the planner moves entries into plans, not sprint files" 0 '^yes$' sh -c 'grep -q -F "only the planner moves entries into plans" "$1" && ! grep -q -F "sprint file" "$1" && echo yes' _ "$root/docs/conventions.md"
  expect "plan-map: the Planning records group lists docs/deferred.md" 0 '^1$' sh -c 'printf "%s\n" "$1" | grep -c -x -F -e "- \`docs/deferred.md\`"' _ "$g"
  expect "plan-map: the Planning records group has no docs/sp""rints/ line" 1 '^$' sh -c 'printf "%s\n" "$1" | grep -F "docs/sp""rints"' _ "$g"
  expect "plan-map: its rules line names openspec/changes/NAME/plan.md" 0 '^1$' sh -c 'printf "%s\n" "$1" | grep -c -F "the planner writes every plan into \`openspec/changes/NAME/plan.md\`"' _ "$g"
  expect "plan-map: its belongs line names the plans and the deferred list, not the sprint files" 0 '^yes$' sh -c 'b=$(printf "%s\n" "$1" | grep "^Belongs:"); case $b in *"sprint files"*) exit 1 ;; *"plans"*"deferred list"*) echo yes ;; esac' _ "$g"
  expect "plan-map: the map's Next line names the plans the planner writes" 0 '^1$' sh -c 'grep -c "^Next: the plans the planner writes" "$1"' _ "$m"
}

# README.md says the planner writes plans and the deferred node reads
# docs/deferred.md, within its budget, paragraph size, and mermaid rules.
group_plan_readme() {
  r="$root/README.md"
  expect "plan-readme: README.md says sprint nowhere" 1 '^$' grep -i -F "sprint" "$r"
  expect "plan-readme: the paragraph says a planner writes plans" 0 '^1$' grep -c -F "A planner writes plans, a contributor applies each task test first through OpenSpec" "$r"
  expect "plan-readme: the Planner node says it writes plans" 0 '^1$' grep -c -F 'P["Planner: writes plans"]' "$r"
  expect "plan-readme: the Deferred node reads docs/deferred.md" 0 '^1$' grep -c -F 'D["Deferred: docs/deferred.md"]' "$r"
  expect "plan-readme: the budgets, paragraphs, and mermaid checks of docs_lint pass" 0 '^3$' sh -c 'sh "$1/docs_lint.sh" "$2" 2>&1 | grep -c -E "^ok   (budgets|paragraphs|mermaid)"' _ "$here" "$root"
}

# Two tests that read a finished sprint no more: the Glass warm plan test keeps
# its group on docs/deferred.md, and the Spinel pin test's sprint-tags group no
# longer looks for an entry of a deleted sprint in docs/deferred.md.
group_plan_delete_reads() {
  gw="$work/delete-reads"
  mkdir -p "$gw/docs"
  cp "$root/docs/deferred.md" "$gw/docs/deferred.md"
  expect "plan-delete-reads: the Glass warm plan test passes with docs/deferred.md alone" 0 '^ok   glass warm plan: title$' sh -c 'cd "$1" && sh "$2"' _ "$gw" "$here/glass_warm_plan_test.sh"
  expect "plan-delete-reads: the Glass warm plan test has no planned group" 2 '^unknown group: planned$' sh "$here/glass_warm_plan_test.sh" planned
  expect "plan-delete-reads: the Glass warm plan test has no lines group" 2 '^unknown group: lines$' sh "$here/glass_warm_plan_test.sh" lines
  expect "plan-delete-reads: tools_test.sh has no row of the planned or lines group" 1 '^$' grep -E "glass warm plan: a directory without the sprint fails the (planned|lines) group" "$here/tools_test.sh"
  expect "plan-delete-reads: the title group still passes in the repository" 0 '^ok   glass warm plan: title$' sh -c 'cd "$1" && sh "$2" title' _ "$root" "$here/glass_warm_plan_test.sh"
  expect "plan-delete-reads: the Spinel pin test reads no sprint file" 1 '^$' grep -F -e "docs/sp""rints/" "$here/spinel_pin_test.sh"
  expect "plan-delete-reads: the sprint-tags group still passes in the repository" 0 '^ok   spinel pin: sprint-tags$' readers spinel_pin_test.sh sprint-tags
}

# The 17 pending sprint files move into their changes as plan.md
# (plans-into-changes): TIMESTAMP, change, task count, and branch of each, in
# the order of the sprint files. The change is the one the sprint file names in
# its own Decisions line, or the user's "Use these names" for the four that
# name none (features, deferred, mermaid-diagrams, glass-warm-motion).
into_table() {
  cat <<'EOT'
20261203T220601Z features 3 feature/features
20261203T220602Z deferred 7 chore/deferred
20261204T152750Z mermaid-diagrams 15 feature/mermaid-diagrams
20261204T215000Z backlog-sweep-two 10 chore/backlog-sweep-two
20261204T215001Z backlog-sweep-three 10 chore/backlog-sweep-three
20261204T215002Z backlog-sweep-four 10 chore/backlog-sweep-four
20261204T221834Z backlog-sweep-five 15 chore/backlog-sweep-five
20261204T221835Z backlog-sweep-six 14 chore/backlog-sweep-six
20261204T221836Z backlog-sweep-seven 8 chore/backlog-sweep-seven
20261205T113104Z glass-warm-motion 7 feature/glass-warm-motion
20261209T055814Z backlog-sweep-eight 18 chore/backlog-sweep-eight
20261209T091140Z containers-log-view 6 feature/containers-log-view
20261209T091141Z containers-log-grep 5 feature/containers-log-grep
20261210T134632Z spinel-bump-three 5 chore/spinel-bump-three
20261211T110418Z make-test-workflow 6 chore/make-test-workflow
20261214T043844Z grep-speed 2 feature/grep-speed
20261214T061617Z cf-solve-notes 1 chore/cf-solve-notes
EOT
}

into_count() { into_table | wc -l | tr -d " "; }
into_dups() { into_table | cut -d" " -f2 | sort | uniq -d | wc -l | tr -d " "; }

# The plans-into rows find a change that was archived after the plans moved
# into their changes (cf-solve-notes): into_dir ROOT CHANGE prints the directory
# of CHANGE under ROOT, relative to it: openspec/changes/CHANGE while the change
# is live, else its archived one, openspec/changes/archive/DATE-CHANGE with a
# dated prefix (a planning change such as DATE-plan-CHANGE is not it), else the
# live path, so a change that is nowhere still fails the row that reads it.
into_dir() {
  if [ -d "$1/openspec/changes/$2" ]; then echo "openspec/changes/$2"; return 0; fi
  for d in "$1"/openspec/changes/archive/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-"$2"; do
    if [ -d "$d" ]; then echo "openspec/changes/archive/${d##*/}"; return 0; fi
  done
  echo "openspec/changes/$2"
}
into_fixture() {
  rm -rf "$1" && mkdir -p "$1/openspec/changes/live" "$1/openspec/changes/archive/2026-12-15-done" "$1/openspec/changes/archive/2026-12-14-plan-done" "$1/openspec/changes/archive/2026-12-15-both" "$1/openspec/changes/both" "$1/openspec/changes/archive/2026-12-15-xdone"
}
into_dirs() {
  into_fixture "$work/into-fixture" || return 1
  for c in live done both gone; do into_dir "$work/into-fixture" "$c"; done
}
into_dirs_line() { into_dirs | paste -s -d' ' -; }
into_dir_real() { into_dir "$root" cf-solve-notes; }
into_rows_count() { sh "$here/workflow_test.sh" plans-into-moved plans-into-proposals plans-into-mapped 2>&1 | grep -E -c '^ok '; }
into_rows_failed() { sh "$here/workflow_test.sh" plans-into-moved plans-into-proposals plans-into-mapped 2>&1 | grep -E -c '^(  [|] )?FAIL' || true; }
group_plans_into_archived() {
  expect "plans-into-archived: a live change is its own directory, an archived one its dated directory, one nowhere the live path" 0 '^openspec/changes/live openspec/changes/archive/2026-12-15-done openspec/changes/both openspec/changes/gone$' into_dirs_line
  expect "plans-into-archived: cf-solve-notes, archived by its delivery, resolves to its dated directory" 0 '^openspec/changes/archive/[0-9]{4}-[0-9]{2}-[0-9]{2}-cf-solve-notes$' into_dir_real
  expect "plans-into-archived: the moved, proposals, and mapped rows all pass" 0 '^0$' into_rows_failed
  expect "plans-into-archived: the three groups still hold their 172 rows" 0 '^172$' into_rows_count
}

# Each of the 17 pairs is a plan.md that passes plan-check with the sprint
# file's own task count, the sprint file is gone from its directory, and
# git log --follow reaches the sprint file's history.
group_plans_into_moved() {
  expect "plans-into-moved: there are 17 pairs" 0 '^17$' into_count
  expect "plans-into-moved: the 17 change names are distinct" 0 '^0$' into_dups
  into_table > "$work/into-table"
  while read -r ts ch count branch; do
    plan="$(into_dir "$root" "$ch")/plan.md"
    expect "plans-into-moved: $ch has a plan.md" 0 '^ok$' sh -c 'cd "$1" && test -f "$2" && echo ok' _ "$root" "$plan"
    expect "plans-into-moved: the title of $ch is the sprint file's own" 0 "^# Sprint $ts\$" sh -c 'cd "$1" && sed -n 1p "$2"' _ "$root" "$plan"
    expect "plans-into-moved: plan-check passes for $ch with $count tasks" 0 "^plan: ok, $count tasks\$" sh -c 'cd "$1" && sh "$2" plan-check "$3"' _ "$root" "$wsh" "$ch"
    expect "plans-into-moved: the sprint file of $ch is gone from docs/sp""rints" 0 '^ok$' sh -c 'cd "$1" && test ! -e "docs/sp""rints/sprint.$2.md" && echo ok' _ "$root" "$ts"
    expect "plans-into-moved: git log --follow reaches the history of the sprint file of $ch" 0 '^ok$' path_history_ok "$root" "$plan"
  done < "$work/into-table"
}

# Each of the 17 changes holds a .openspec.yaml with skip_specs: true and a
# short proposal.md that names the change, its plan, and its branch; one that
# a delivery gave delta specs holds the proposal of that delivery instead,
# which names the same three and declares no skip_specs.
group_plans_into_proposals() {
  into_table > "$work/into-table"
  while read -r ts ch count branch; do
    d=$(into_dir "$root" "$ch")
    # A change whose delivery changes behavior holds delta specs, which the
    # archive syncs: its .openspec.yaml declares no skip_specs and its
    # proposal is its own, at most 40 lines; any other holds the planner's.
    if [ -d "$root/$d/specs" ]; then
      expect "plans-into-proposals: $ch holds delta specs and no skip_specs in its .openspec.yaml" 0 '^ok$' sh -c 'cd "$1" && ! grep -q "^skip_specs:" "$2/.openspec.yaml" && echo ok' _ "$root" "$d"
    else
      expect "plans-into-proposals: $ch holds skip_specs: true in its .openspec.yaml" 0 '^skip_specs: true$' sh -c 'cd "$1" && grep -x "skip_specs: true" "$2/.openspec.yaml"' _ "$root" "$d"
    fi
    expect "plans-into-proposals: the proposal of $ch names the change, its plan, and its branch" 0 '^ok$' sh -c 'cd "$1" && p="$2/proposal.md" && head -n 1 "$p" | grep -q -F "# Proposal: $3" && grep -q -F "openspec/changes/$3/plan.md" "$p" && grep -q -F "branch $4" "$p" && echo ok' _ "$root" "$d" "$ch" "$branch"
    if [ -d "$root/$d/specs" ]; then
      expect "plans-into-proposals: the proposal of $ch is short, at most 40 lines with delta specs" 0 '^ok$' sh -c 'cd "$1" && test "$(wc -l < "$2/proposal.md")" -le 40 && echo ok' _ "$root" "$d"
    else
      expect "plans-into-proposals: the proposal of $ch is short" 0 '^ok$' sh -c 'cd "$1" && test "$(wc -l < "$2/proposal.md")" -le 14 && echo ok' _ "$root" "$d"
    fi
  done < "$work/into-table"
}

# into_map: the sed script that maps a plan's citations of the 17 pending
# sprint files to their plan.md paths and of the old deferred list to
# docs/deferred.md; the citations of the finished files are not touched.
into_map() {
  into_table | while read -r ts ch count branch; do
    printf 's|docs/sp''rints/sprint[.]%s[.]md|openspec/changes/%s/plan.md|g\n' "$ts" "$ch"
  done
  printf 's|docs/sp''rints/deferred[.]md|docs/deferred.md|g\n'
}

# into_sums: the md5 of each plan.md, which is its sprint file at main c9bab128
# with the citations mapped (read from c9bab128 when the sums were taken; CI's
# checkout of two commits holds no such commit).
into_sums() {
  cat <<'EOT'
20261203T220601Z 878af451cee9348dc6aa9d53f2940adf
20261203T220602Z 04e0007d49d2ac81f238764e22003835
20261204T152750Z 13a74055169a60ea64ef89cf1c36b01d
20261204T215000Z 0b438cac87e7564f4f139594f4742fa1
20261204T215001Z 0157390d4785f67cc1db4c89bfa5e996
20261204T215002Z 55a01812b1ec6746fcfe0a62c9f2be51
20261204T221834Z 8348250545de27708e118296413e0ee0
20261204T221835Z 072051e6bd5ec534b5d7645d991cf955
20261204T221836Z c504178b00f9a891c74c363e800f277a
20261205T113104Z e94d5c1597df8336ad38a98ad0dcf02b
20261209T055814Z fd453931e8e0b11326df6ad6749ca12a
20261209T091140Z 2bdba1d1a5cf033770c62613f01b4be6
20261209T091141Z d705f4a4832db5dd0364b1a23f69137c
20261210T134632Z e0fcc2e0902faf9a862af1cff389d1fd
20261211T110418Z 19b808fe6b32e6e220b92cb2771cc598
20261214T043844Z 42e5a912a53e2cf4b4911126f23084f2
20261214T061617Z 8db2893baf9d49e3c35740156ccdd3da
EOT
}
into_sum_ok() { [ "$(md5sum < "$root/$1" | cut -d" " -f1)" = "$(into_sums | sed -n "s/^$2 //p")" ] && echo same; }

# Each plan.md is its sprint file at main c9bab128 byte for byte once the
# citations of the pending files and of the old deferred list are mapped (its md5
# is in into_sums), and cites neither.
group_plans_into_mapped() {
  into_table > "$work/into-table"
  pend=$(into_table | cut -d" " -f1 | paste -s -d"|" -)
  while read -r ts ch count branch; do
    plan="$(into_dir "$root" "$ch")/plan.md"
    expect "plans-into-mapped: $ch is its sprint file at c9bab128 with the citations mapped" 0 '^same$' into_sum_ok "$plan" "$ts"
    expect "plans-into-mapped: $ch cites no pending sprint file and no old deferred list" 1 '^0$' grep -c -E "docs/sp""rints/(deferred[.]md|sprint[.]($pend)[.]md)" "$root/$plan"
  done < "$work/into-table"
}

# The two finished sprint files and their directory are deleted (plans-into-changes):
# the directory is absent and untracked, the group_docs row asserts its absence,
# and group_plan_delete_files, which named what it held, is gone.
gone_docs_group() { sed -n '/^group_docs() {/,/^}/p' "$here/workflow_test.sh"; }
gone_row_absent() { gone_docs_group | grep -c -F 'docs/sp""rints/ is absent'; }
gone_row_exists() { gone_docs_group | grep -c -E 'docs/sp(""|)rints/ exists'; }
gone_group_name() { grep -c -E '^group_plan_delete_fil[e]s' "$here/workflow_test.sh"; }
gone_group_listed() { grep -c -E 'plan-delete-fil[e]s' "$here/workflow_test.sh"; }

group_plans_into_gone() {
  expect "plans-into-gone: docs/sp""rints is absent from the worktree" 0 '^ok$' sh -c 'test ! -e "$1/docs/sp""rints" && echo ok' _ "$root"
  for t in 20261214T0715""26Z 20261214T0759""47Z; do
    expect "plans-into-gone: the sprint file $t is gone" 0 '^ok$' sh -c 'test ! -e "$1/docs/sp""rints/sprint.$2.md" && echo ok' _ "$root" "$t"
  done
  expect "plans-into-gone: nothing under docs/sp""rints is tracked at HEAD" 0 '^0$' sh -c 'cd "$1" && git ls-files "docs/sp""rints" | wc -l | tr -d " "' _ "$root"
  expect "plans-into-gone: the group_docs row asserts that docs/sp""rints is absent" 0 '^1$' gone_row_absent
  expect "plans-into-gone: the group_docs row no longer asserts that it exists" 1 '^0$' gone_row_exists
  expect "plans-into-gone: group_plan_delete_files is gone" 1 '^0$' gone_group_name
  expect "plans-into-gone: no group list names the deleted group" 1 '^0$' gone_group_listed
}

# The one-shot test of D1's sprint is deleted with its rows of tools/tools_test.sh
# and its line of docs/codebase-map.md (plans-into-changes).
group_plans_into_oneshot() {
  expect "plans-into-oneshot: the one-shot test of D1's sprint is deleted" 0 '^ok$' sh -c 'test ! -e "$1/plans_as_changes_sprin""t_test.sh" && echo ok' _ "$here"
  expect "plans-into-oneshot: tools_test.sh names neither the test nor its rows" 1 '^$' grep -E -e 'plans_as_changes_sprin[t]_test|plans as changes sprin[t]' "$here/tools_test.sh"
  expect "plans-into-oneshot: the map lists no such test" 1 '^$' grep -F -e 'plans_as_changes_sprin''t_test' "$root/docs/codebase-map.md"
}

# The citations of the sprint files in a queue name the changes (plans-into-changes):
# the queue has no path of the old sprint directory, names each change it cited by
# its sprint file, keeps its line count and every line of main 33cf1625 that cited
# none, and stays within its budget, with the budgets and queue checks of docs_lint
# passing.
# queue_pins: the line count of a queue at main 33cf1625, the numbers of its lines
# that cited a sprint file, and the md5 of its other lines (read from 33cf1625 when
# taken; CI's checkout of two commits may hold no such commit). The file at main
# 79412b66 holds two bullets more (tools-test-speed's planning, #419, and
# spinel-bump-four's, #432); queue_untouched reads the file without them, so the pin
# of docs/queue-feature.md stays the 33cf1625 one.
queue_pins() {
  case $1 in
    queue-feature.md) echo '40|7 13 14 15 16 25 26 27 28 29 33 34 35 36 37 38|80ae60b696a7244acaa54446189f7a1e' ;;
    queue-backlog.md) echo '31|13 15 17 23 24 25 26 27 28 31|4f88b86af5c6ecb216eec3b033fdf024' ;;
  esac
}
queue_untouched() {
  pins=$(queue_pins "$1")
  lines=${pins%%|*}
  rest=${pins#*|}
  skip=${rest%%|*}
  sum=${rest#*|}
  # Lines a later plan appended to the queue after the pinned ones (main's "Tools test speed"
  # line, planned after 33cf1625, and its "Spinel bump four" line, planned in #432) are not
  # part of the pin: the file is read without them.
  body=$(grep -v -E '^- (Tools test speed|Spinel bump four) [(]T2 user request' "$root/docs/$1"; true)
  n=$(printf '%s\n' "$body" | awk 'END { print NR }')
  got=$(printf '%s\n' "$body" | awk -v skip="$skip" 'BEGIN { k = split(skip, a, " "); for (i = 1; i <= k; i++) s[a[i]] = 1 } !(NR in s)' | md5sum | cut -d" " -f1)
  if [ "$n" = "$lines" ] && [ "$got" = "$sum" ]; then echo "same 0"; else echo "differs 1"; fi
}
queue_names() {
  f="$root/docs/$1"
  shift
  for n in "$@"; do grep -q -F "$n" "$f" || echo "missing $n"; done | awk '{ print; k++ } END { if (k == 0) print "all" }'
}
queue_group() {
  q=$1 budget=$2
  shift 2
  expect "plans-into-$q: holds no path of the old sprint directory" 1 '^$' grep -F -e "docs/sp""rints" "$root/docs/$q"
  expect "plans-into-$q: names the changes it cited by their sprint files" 0 '^all$' queue_names "$q" "$@"
  expect "plans-into-$q: keeps its line count and every line that cited no sprint file" 0 '^same 0$' queue_untouched "$q"
  expect "plans-into-$q: stays within its budget of $budget bytes" 0 '^ok$' sh -c 'test "$(wc -c < "$1")" -le "$2" && echo ok' _ "$root/docs/$q" "$budget"
  expect "plans-into-$q: the budgets and queue checks of docs_lint pass" 0 '^2$' sh -c 'sh "$1/docs_lint.sh" "$2" 2>&1 | grep -c -E "^ok   (budgets|queue):"' _ "$here" "$root"
}

# queue_pin_lines QUEUE: the line count of the pin of a queue (its first field).
queue_pin_lines() { queue_pins "$1" | cut -d'|' -f1; }

group_plans_into_queue_feature() {
  queue_group queue-feature.md 6976 features deferred mermaid-diagrams backlog-sweep-two backlog-sweep-four backlog-sweep-five backlog-sweep-seven glass-warm-motion backlog-sweep-eight containers-log-view containers-log-grep spinel-bump-three
}

# The pin of docs/queue-feature.md counts the file at main 79412b66 less the lines
# queue_untouched drops, the Tools test speed and Spinel bump four bullets: 40 lines.
group_plans_into_queue_pin() {
  expect "plans-into-queue-pin: the pin of the feature queue is the file at main 79412b66 less its Tools test speed and Spinel bump four bullets, 40 lines" 0 '^40$' queue_pin_lines queue-feature.md
  expect "plans-into-queue-pin: the feature queue read without its Tools test speed and Spinel bump four bullets keeps the pin" 0 '^same 0$' queue_untouched queue-feature.md
  expect "plans-into-queue-pin: the comments and the names say both dropped bullets" 0 '^ok$' sh -c 'f="$1/workflow_test.sh"; a=$(awk "/^# The pin of docs\/queue-feature[.]md/,/^}/" "$f" | grep -c "Spinel bump ""four"); b=$(awk "/^# queue_pins:/,/^queue_pins[(][)]/" "$f" | grep -c "spinel-bump-""four"); test "$a" = 3 && test "$b" = 1 && echo ok' _ "$here"
}

group_plans_into_queue_backlog() {
  queue_group queue-backlog.md 10993 backlog-sweep-two backlog-sweep-three backlog-sweep-four backlog-sweep-five backlog-sweep-six backlog-sweep-seven backlog-sweep-eight
}

# docs/deferred.md cites spinel-bump-three as its plan.md, at the open path or at
# the dated archive path once the change is archived, and holds no
# backticked path of the old sprint directory (plans-into-changes); the plain-text
# citations of finished sprint files stay as history.
group_plans_into_deferred() {
  d="$root/docs/deferred.md"
  expect "plans-into-deferred: no backticked path of the old sprint directory is left" 0 '^0$' awk -F'`' -v p="docs/sp""rints" '{ for (i = 2; i <= NF; i += 2) if (index($i, p) > 0) n++ } END { print n + 0 }' "$d"
  expect "plans-into-deferred: the entry cites one plan.md of spinel-bump-three, open or archived" 0 '^1$' grep -c -E -e '\(`openspec/changes/(archive/[0-9]{4}-[0-9]{2}-[0-9]{2}-)?spinel-bump-three/plan[.]md`\)' "$d"
  expect "plans-into-deferred: the plan.md the entry cites exists" 0 '^ok$' sh -c 'p=$(grep -o -E -e "openspec/changes/(archive/[0-9]{4}-[0-9]{2}-[0-9]{2}-)?spinel-bump-three/plan[.]md" "$1/docs/deferred.md" | sort -u); test "$(printf "%s\n" "$p" | grep -c .)" = 1 && test -f "$1/$p" && echo ok' _ "$root"
  expect "plans-into-deferred: the paths check of docs_lint passes" 0 '^ok   paths:' sh -c 'sh "$1/docs_lint.sh" "$2" 2>&1 | grep "^[a-zA-Z]* *paths:"' _ "$here" "$root"
}

# The two sweep tests read the plan.md of their sweeps and no sprint file
# (plans-into-changes): sweep eight's for backlog_sweep_test.sh, sweep two's for
# backlog_sweeps_sprint_test.sh, each test passing.
group_plans_into_sweeps() {
  for t in backlog_sweep_test.sh backlog_sweeps_sprint_test.sh; do
    expect "plans-into-sweeps: $t holds no path of the old sprint directory" 1 '^$' grep -E -e 'docs/sp''rints([^[:alnum:]_.]|$)' "$here/$t"
  done
  expect "plans-into-sweeps: backlog_sweep_test.sh exits 0" 0 '^ok$' sh -c 'cd "$1" && sh "$2" > /dev/null 2>&1 && echo ok' _ "$root" "$here/backlog_sweep_test.sh"
  expect "plans-into-sweeps: backlog_sweeps_sprint_test.sh exits 0" 0 '^ok$' sh -c 'cd "$1" && sh "$2" > /dev/null 2>&1 && echo ok' _ "$root" "$here/backlog_sweeps_sprint_test.sh"
  expect "plans-into-sweeps: backlog_sweep_test.sh reads the plan.md of sweep eight" 0 '^openspec/changes/backlog-sweep-eight/plan[.]md$' sh -c 'grep -o -m 1 "openspec/changes/backlog-sweep-eight/plan[.]md" "$1"' _ "$here/backlog_sweep_test.sh"
  expect "plans-into-sweeps: backlog_sweeps_sprint_test.sh reads the plan.md of sweep two" 0 '^openspec/changes/backlog-sweep-two/plan[.]md$' sh -c 'grep -o -m 1 "openspec/changes/backlog-sweep-two/plan[.]md" "$1"' _ "$here/backlog_sweeps_sprint_test.sh"
}

# readme_rewrite_test.sh reads the plan.md of sweeps six to eight and no sprint file
# (plans-into-changes), and passes.
group_plans_into_rewrite() {
  t="$here/readme_rewrite_test.sh"
  expect "plans-into-rewrite: readme_rewrite_test.sh holds no path of the old sprint directory" 1 '^$' grep -E -e 'docs/sp''rints([^[:alnum:]_.]|$)' "$t"
  for ch in backlog-sweep-six backlog-sweep-seven backlog-sweep-eight; do
    expect "plans-into-rewrite: it reads the plan.md of $ch" 0 "^openspec/changes/$ch/plan[.]md\$" sh -c 'grep -o -m 1 "openspec/changes/$2/plan[.]md" "$1"' _ "$t" "$ch"
  done
  expect "plans-into-rewrite: readme_rewrite_test.sh exits 0" 0 '^ok$' sh -c 'cd "$1" && sh "$2" > /dev/null 2>&1 && echo ok' _ "$root" "$t"
}

# The five groups that grepped the sprint files for an entry read the plan.md that
# holds it now (plans-into-changes): sweep eight's for v1-records, the deferred
# change's for tidy3, v1-design (its round13 row), round3b, and round5b.
# round3b runs every one-time group, this one among them, so its own run stays out of
# groups_run; its row passes when the deferred change's plan.md holds its entry.
groups_run() { sh "$here/workflow_test.sh" v1-records tidy3 v1-design round5b 2>&1 | grep -E -c '^(  [|] )?FAIL' || true; }
groups_lines() { sed -n -e '/^group_v1_records() {/,/^}/p' -e '/^group_tidy3() {/,/^}/p' -e '/^group_v1_design() {/,/^}/p' -e '/^group_round3b() {/,/^}/p' -e '/^group_round5b() {/,/^}/p' "$here/workflow_test.sh"; }
groups_old() { groups_lines | grep -E -e 'docs/sp''rints([^[:alnum:]_.]|$)'; }
group_plans_into_groups() {
  expect "plans-into-groups: the five groups name no path of the old sprint directory" 1 '^$' groups_old
  expect "plans-into-groups: v1-records reads the plan.md of sweep eight" 0 '^openspec/changes/backlog-sweep-eight/plan[.]md$' sh -c 'sed -n "/^group_v1_records() {/,/^}/p" "$1" | grep -o -m 1 "openspec/changes/backlog-sweep-eight/plan[.]md"' _ "$here/workflow_test.sh"
  for g in tidy3 v1-design round3b round5b; do
    expect "plans-into-groups: $g reads the plan.md of the deferred change" 0 '^deferred_plan$' sh -c 'sed -n "/^group_$2() {/,/^}/p" "$1" | grep -o -m 1 "deferred_plan"' _ "$here/workflow_test.sh" "$(printf %s "$g" | tr - _)"
  done
  expect "plans-into-groups: deferred_plan names the plan.md of the deferred change, in the change or its archive" 0 '^openspec/changes/deferred/plan[.]md$' sh -c 'sed -n "/^deferred_plan() {/,/^}/p" "$1" | grep -o -m 1 "openspec/changes/deferred/plan[.]md"' _ "$here/workflow_test.sh"
  expect "plans-into-groups: the deferred plan.md holds the entry of round3b" 0 '^1$' grep -c -F 'the four agent files the rename reused' "$(deferred_plan)"
  expect "plans-into-groups: the four other groups pass" 0 '^0$' groups_run
}

# The rows and fixtures of workflow_test.sh that named the old sprint directory write
# its pattern split (plans-into-changes), so a scan of tools/ finds no such path; the
# 16 groups that held them still run their 100 rows, all passing.
rows_run() { sh "$here/workflow_test.sh" final plan-outcome plan-usage plan-deliver plan-args plan-planner plan-ship plan-lane plan-stays plan-citations plan-workflow-doc plan-agents plan-map plan-delete-reads plan-ci-history plan-pr-citations 2>&1 | grep -E -c '^ok '; }
group_plans_into_rows() {
  expect "plans-into-rows: workflow_test.sh holds no path of the old sprint directory" 1 '^$' grep -E -e 'docs/sp''rints([^[:alnum:]_.]|$)' "$here/workflow_test.sh"
  expect "plans-into-rows: the 16 groups that held such a path still pass their 100 rows" 0 '^100$' rows_run
}

# The by-name groups pass in a checkout as CI's (plans-into-changes): a real fetch of
# two commits, so no object older than HEAD~1 is there, and HEAD a merge commit whose
# first parent holds nothing; the checkout holds no origin/main. A group that reads
# main c9bab128 or 33cf1625, or the history of a file past two commits, fails in it.
# The group names itself out of the list it runs, as round3b runs this group too.
byname_groups() { sed -n 's/^# moves, so the default run never fails on them: \(.*\)[.]$/\1/p' "$here/workflow_test.sh" | tr ' ' '\n' | grep -v -x -e plans-into-ci | paste -s -d' ' -; }
depth_absent() {
  src=$1 d=$2
  shift 2
  rm -rf "$d" && mkdir -p "$d" || return 1
  git_q -C "$d" init -q && git_q -C "$d" fetch -q --depth 2 "$src" HEAD || return 1
  parents=$(git -C "$d" rev-parse 'FETCH_HEAD^@' | tr '\n' ' ')
  for c in "$@"; do
    full=$(git -C "$d" rev-parse -q --verify "$c^{commit}" 2>/dev/null) || continue
    case " $parents" in *" $full "*) ;; *) return 1 ;; esac
  done
  echo absent
}
in_depth_merge() {
  d=$1
  shift
  rm -rf "$d" && mkdir -p "$d" || return 1
  git_q -C "$d" init -q && git_q -C "$d" fetch -q --depth 2 "$root" HEAD && git_q -C "$d" checkout -q --detach FETCH_HEAD || return 1
  empty=$(git -C "$d" hash-object -t tree /dev/null) || return 1
  first=$(git_q -C "$d" commit-tree "$empty" -m base) || return 1
  merge=$(git_q -C "$d" commit-tree "$(git -C "$d" rev-parse 'HEAD^{tree}')" -p "$first" -p "$(git -C "$d" rev-parse HEAD)" -m merge) || return 1
  git -C "$d" checkout -q --detach "$merge" || return 1
  sh "$d/tools/workflow_test.sh" "$@" > "$d/out" 2>&1 && echo ok || { grep -E '^(  [|] )?FAIL' "$d/out"; return 1; }
}
group_plans_into_ci() {
  expect "plans-into-ci: the checkout holds neither main c9bab128 nor 33cf1625" 0 '^absent$' depth_absent "$root" "$work/depth-probe" c9bab128 33cf1625
  expect "plans-into-ci: every by-name group passes in a checkout of two commits" 0 '^ok$' in_depth_merge "$work/depth-merge" $(byname_groups)
}

# The depth probe of plans-into-ci holds in CI's own checkout (plans-into-changes): there
# HEAD is a merge commit whose first parent is main, so a fetch of two commits holds
# main itself and the probe may not call it absent; it holds only what lies beyond. The
# probe is depth_absent ROOT DIR COMMIT...: it prints absent when a fetch of two commits
# of ROOT's HEAD holds each COMMIT only as a parent of that HEAD.
dp_repo() {
  rm -rf "$1" && mkdir -p "$1" || return 1
  (
    cd "$1" || exit 1
    git_q init -q || exit 1
    echo a > f && commit_all "chore: a" > /dev/null || exit 1
    git_q branch -m main
    echo b > f && commit_all "chore: b" > /dev/null || exit 1
    git_q checkout -q -b side HEAD~1 && echo c > g && commit_all "chore: c" > /dev/null || exit 1
    git_q checkout -q --detach main || exit 1
    m=$(git_q commit-tree "$(git rev-parse 'side^{tree}')" -p "$(git rev-parse main)" -p "$(git rev-parse side)" -m merge) || exit 1
    git_q checkout -q --detach "$m"
  )
}
group_plans_into_ci_merge() {
  r="$work/dp-src"
  dp_repo "$r" || return 1
  a=$(git -C "$r" rev-parse main~1)
  b=$(git -C "$r" rev-parse main)
  m=$(git -C "$r" rev-parse HEAD)
  expect "plans-into-ci-merge: main, the first parent of the merge, and the commit beyond it both pass" 0 '^absent$' depth_absent "$r" "$work/dp-out" "$a" "$b"
  expect "plans-into-ci-merge: a commit beyond the two fetched passes" 0 '^absent$' depth_absent "$r" "$work/dp-out" "$a"
  expect "plans-into-ci-merge: the head itself, which the fetch holds and no parent, fails" 1 '^$' depth_absent "$r" "$work/dp-out" "$m"
}

# The guard against a returning sprint directory (plans-into-changes), tools/sprints_guard.sh:
# it fails when the directory exists or is tracked, when a document holds a backticked path
# into it, and when a script or test of tools/ or .claude/ holds one, and passes on a plain
# text citation, on a retired file of another name, and on a pattern written split; each
# case in a throwaway repository, and the repository itself passes.
sg="docs/sp""rints"
sg_repo() {
  rm -rf "$1" && mkdir -p "$1/docs" "$1/tools" "$1/.claude/agents" || return 1
  printf 'plain note\n' > "$1/docs/a.md"
  printf 'echo hi\n' > "$1/tools/x.sh"
  printf 'agent\n' > "$1/.claude/agents/a.md"
  printf 'readme\n' > "$1/README.md"
  printf 'claude\n' > "$1/CLAUDE.md"
  (cd "$1" && git_q init -q && commit_all "chore: base") > /dev/null
}
sg_case() {
  d="$work/sg-$1"
  sg_repo "$d" || return 1
  case $1 in
    exists) mkdir "$d/$sg" ;;
    tracked) mkdir "$d/$sg" && echo s > "$d/$sg/a.md" && (cd "$d" && commit_all "chore: add") > /dev/null && rm -rf "$d/$sg" ;;
    ticks) printf 'see `%s/sprint.1.md` here\n' "$sg" >> "$d/docs/a.md" ;;
    ticks-dir) printf 'see `%s` here\n' "$sg" >> "$d/README.md" ;;
    plain) printf 'see %s/sprint.1.md here\n' "$sg" >> "$d/docs/a.md" ;;
    after-span) printf 'a `b` then %s/x\n' "$sg" >> "$d/docs/a.md" ;;
    tsv) printf 'see `%s.tsv` here\n' "$sg" >> "$d/docs/a.md" ;;
    script) printf 'cat %s/x\n' "$sg" >> "$d/tools/x.sh" ;;
    agent) printf '%s/x\n' "$sg" >> "$d/.claude/agents/a.md" ;;
    split) printf 'cat docs/sp""rints/x\n' >> "$d/tools/x.sh" ;;
    fence) printf '```\n%s/x\n```\n' "$sg" >> "$d/docs/a.md" ;;
    fence-plain) printf '```\nls\n```\nsee %s/x here\n' "$sg" >> "$d/docs/a.md" ;;
    tilde) printf '~~~\n%s/x\n~~~\n' "$sg" >> "$d/docs/a.md" ;;
    tilde-plain) printf '~~~\nls\n~~~\nsee %s/x here\n' "$sg" >> "$d/docs/a.md" ;;
    mixed) printf '```\n~~~\n```\n%s/x\n' "$sg" >> "$d/docs/a.md" ;;
    mixed-tilde) printf '~~~\n```\n~~~\n%s/x\n' "$sg" >> "$d/docs/a.md" ;;
    mixed-inside) printf '```\n~~~\n%s/x\n```\n' "$sg" >> "$d/docs/a.md" ;;
    long) printf '````\n```\n%s/x\n```\n````\n' "$sg" >> "$d/docs/a.md" ;;
    long-plain) printf '````\n```\nls\n```\n````\nsee %s/x here\n' "$sg" >> "$d/docs/a.md" ;;
    info) printf '```\n```ruby\n%s/x\n```\n' "$sg" >> "$d/docs/a.md" ;;
    longer-close) printf '```\nls\n`````\nsee %s/x here\n' "$sg" >> "$d/docs/a.md" ;;
    nested) mkdir -p "$d/docs/sub" && printf 'see `%s/x` here\n' "$sg" > "$d/docs/sub/b.md" ;;
  esac
  sh "$here/sprints_guard.sh" "$d"
}
group_sprints_guard() {
  expect "sprints-guard: a clean repository passes" 0 '^ok   sprints guard' sg_case clean
  expect "sprints-guard: an existing directory fails" 1 'sprints guard: the directory exists' sg_case exists
  expect "sprints-guard: a tracked path fails" 1 'sprints guard: a path is tracked' sg_case tracked
  expect "sprints-guard: a backticked path in a document fails" 1 'sprints guard: a backticked path in docs/a.md' sg_case ticks
  expect "sprints-guard: a backticked directory in README.md fails" 1 'sprints guard: a backticked path in README.md' sg_case ticks-dir
  expect "sprints-guard: a plain text citation passes" 0 '^ok   sprints guard' sg_case plain
  expect "sprints-guard: a plain text citation after a code span passes" 0 '^ok   sprints guard' sg_case after-span
  expect "sprints-guard: a backticked file of another name passes" 0 '^ok   sprints guard' sg_case tsv
  expect "sprints-guard: a path in a script of tools fails" 1 'sprints guard: a path in tools/x.sh' sg_case script
  expect "sprints-guard: a path in a file of .claude fails" 1 'sprints guard: a path in .claude/agents/a.md' sg_case agent
  expect "sprints-guard: a pattern written split passes" 0 '^ok   sprints guard' sg_case split
  expect "sprints-guard: the repository itself passes" 0 '^ok   sprints guard' sh "$here/sprints_guard.sh" "$root"
}

# The guard reads a path inside a fenced code block and a document of a nested docs
# directory (the review finding of round 1), each in a throwaway repository; a fence
# holding no path and a plain citation after it still pass.
group_sprints_guard_fence() {
  expect "sprints-guard-fence: a path in a fenced block fails" 1 'sprints guard: a backticked path in docs/a.md' sg_case fence
  expect "sprints-guard-fence: a plain citation after a fence passes" 0 '^ok   sprints guard' sg_case fence-plain
  expect "sprints-guard-fence: a backticked path in a nested document fails" 1 'sprints guard: a backticked path in docs/sub/b.md' sg_case nested
}

# The guard reads a path inside a tilde-fenced block as it does a backtick one (the
# review finding of round 2); a tilde fence holding no path and a plain citation after
# it still pass.
group_sprints_guard_tilde() {
  expect "sprints-guard-tilde: a path in a tilde fence fails" 1 'sprints guard: a backticked path in docs/a.md' sg_case tilde
  expect "sprints-guard-tilde: a plain citation after a tilde fence passes" 0 '^ok   sprints guard' sg_case tilde-plain
}

# A fence closes only on its own marker (the review finding of round 3): a path after a
# fence that holds a line of the other marker is plain text and passes, a path inside
# that fence still fails.
group_sprints_guard_mixed() {
  expect "sprints-guard-mixed: a plain citation after a backtick fence holding a tilde line passes" 0 '^ok   sprints guard' sg_case mixed
  expect "sprints-guard-mixed: a plain citation after a tilde fence holding a backtick line passes" 0 '^ok   sprints guard' sg_case mixed-tilde
  expect "sprints-guard-mixed: a path inside a backtick fence holding a tilde line fails" 1 'sprints guard: a backticked path in docs/a.md' sg_case mixed-inside
}

# A fence closes only on a run of its own marker at least as long as the opening, with
# nothing after it (the review finding of round 4): a shorter fence line or one with an
# info string inside a fence does not close it, a longer closing run does.
group_sprints_guard_length() {
  expect "sprints-guard-length: a path inside a four-backtick fence holding a three-backtick pair fails" 1 'sprints guard: a backticked path in docs/a.md' sg_case long
  expect "sprints-guard-length: a plain citation after that fence passes" 0 '^ok   sprints guard' sg_case long-plain
  expect "sprints-guard-length: a path after a fence line with an info string inside a fence fails" 1 'sprints guard: a backticked path in docs/a.md' sg_case info
  expect "sprints-guard-length: a longer closing run closes the fence" 0 '^ok   sprints guard' sg_case longer-close
}

# The test reads of PluginHost's readers in the plugins plan add up (the review finding
# of round 1): the nine files besides the guard hold 99 reads by the plan's own list,
# 120 with the guard's 21, in 10 files with it, and plan.md and design.md say so.
group_plan_readers_counts() {
  pl="$root/openspec/changes/use-case-readers-plugins/plan.md"
  for f in "$root"/openspec/changes/archive/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-use-case-readers-plugins/plan.md; do
    [ -f "$pl" ] || pl="$f"
  done
  dg="$root/openspec/changes/archive/2026-12-15-plan-use-case-readers/design.md"
  sum_listed() { grep -m1 -E '^- Where: carat/use_cases/plugins/plugin_host.rb' "$pl" | grep -o -E 'test/[a-z_]+\.rb \([0-9]+\)' | grep -o -E '[0-9]+' | awk '{ n += $1 } END { print n + 0 }'; }
  expect "plan-readers-counts: the per-file list of the plugins plan sums to 99" 0 '^99$' sum_listed
  expect "plan-readers-counts: plan.md says 99 more reads, not 136" 0 '^1$' sh -c 'grep -c "99 more in test/editor_floats.rb" "$1"' _ "$pl"
  expect "plan-readers-counts: plan.md holds no 136 more" 1 '^0$' sh -c 'grep -c "136 more" "$1"' _ "$pl"
  expect "plan-readers-counts: plan.md says nine test files, not ten" 0 '^1$' sh -c 'grep -c "nine test files 99 more times" "$1"' _ "$pl"
  expect "plan-readers-counts: design.md says 120 reads in 10 files, not 157" 0 '^1$' sh -c 'grep -c "PluginHost.s 120 times in 10 files (21 in the guard)" "$1"' _ "$dg"
  expect "plan-readers-counts: design.md says 120 through the host, not 157" 0 '^1$' sh -c 'grep -c "through the host 120 times" "$1"' _ "$dg"
  expect "plan-readers-counts: design.md holds no 157 times" 1 '^0$' sh -c 'grep -c "157 times" "$1"' _ "$dg"
}

# path_repo DIR: a repository for the PATH of the tdd proof's commands:
# tools/noruby/ruby committed (the refusing stub), a stub toolchain at
# tmp/.toolchain/bin (spinel and spin, left untracked), and tasks whose tests
# run those commands by bare name: 1.1 spinel, 1.2 spin, 1.3 a gone search
# that runs spinel, 1.4 ruby reaches the refusing stub, 1.5 a gone search that
# runs ruby, 1.6 a test that logs its PATH to $PATHLOG.
path_repo() {
  mkdir -p "$1" && cd "$1" && git_q init -q && echo base > README && mkdir -p tools/noruby && cp "$root/tools/noruby/ruby" tools/noruby/ruby && commit_all "chore: base" && git_q tag base
  printf 'spinel --version > /dev/null && test -f s.txt\n' > check_s.sh && commit_all "test(t1-1): require s.txt"
  echo s > s.txt && commit_all "feat(t1-1): add s.txt"
  printf 'spin --version > /dev/null && test -f p.txt\n' > check_p.sh && commit_all "test(t1-2): require p.txt"
  echo p > p.txt && commit_all "feat(t1-2): add p.txt"
  printf 'spinel --gone\n' > gone_s.sh
  printf 'out=$(ruby -v 2>&1); s=$?; test "$s" = 127 || exit 1\ncase "$out" in *"never runs a CRuby"*) test -f r.txt ;; *) exit 1 ;; esac\n' > check_r.sh && commit_all "test(t1-4): require r.txt"
  echo r > r.txt && commit_all "feat(t1-4): add r.txt"
  printf 'out=$(ruby -v 2>&1)\ncase "$out" in *"never runs a CRuby"*) exit 1 ;; esac\nexit 0\n' > gone_r.sh
  printf 'echo "$PATH" >> "$PATHLOG"; test -f l.txt\n' > check_l.sh && printf 'echo "$PATH" >> "$PATHLOG.gone"; exit 1\n' > gone_l.sh && commit_all "test(t1-6): require l.txt"
  echo l > l.txt && commit_all "feat(t1-6): add l.txt"
  mkdir -p openspec/changes/c
  cat > openspec/changes/c/tasks.md <<'EOF2'
# Tasks

- [x] 1.1 spinel by bare name (test: sh check_s.sh)
- [x] 1.2 spin by bare name (test: sh check_p.sh)
- [x] 1.3 a gone search that runs spinel (gone: sh gone_s.sh)
- [x] 1.4 ruby reaches the stub (test: sh check_r.sh)
- [x] 1.5 a gone search that runs ruby (gone: sh gone_r.sh)
- [x] 1.6 the PATH is logged (test: sh check_l.sh)
- [x] 1.7 a gone search that logs its PATH (gone: sh gone_l.sh)
EOF2
  commit_all "docs: tasks"
  mkdir -p tmp/.toolchain/bin
  printf '#!/bin/sh\ncase "$1" in --gone) exit 1 ;; esac\nexit 0\n' > tmp/.toolchain/bin/spinel
  cp tmp/.toolchain/bin/spinel tmp/.toolchain/bin/spin && chmod +x tmp/.toolchain/bin/spinel tmp/.toolchain/bin/spin
  cd "$root"
}

# path_base: the caller's PATH of the path repository's runs, git's directory and the
# system ones, so no spinel of the machine is on it.
path_base() { printf '%s:/usr/bin:/bin\n' "$(dirname "$(command -v git)")"; }

# run_path ID: tdd of the path repository for task ID, its log of PATHs in
# $work/path-log, its stub toolchain's pin fixed.
run_path() { (cd "$work/path" && PATH=$(path_base) BASE=base WORKFLOW_STATE="$work/path-state" PATHLOG="$work/path-log" SPINEL_REF=pin1 sh "$wsh" tdd c "$1"); }

group_tdd_path_spinel() {
  [ -d "$work/path" ] || path_repo "$work/path"
  expect "tdd-path-spinel: a test that runs spinel by bare name is confirmed" 0 '^confirmed 1\.1$' run_path 1.1
  expect "tdd-path-spinel: a test that runs spin by bare name is confirmed" 0 '^confirmed 1\.2$' run_path 1.2
  expect "tdd-path-spinel: a gone search that runs spinel by bare name is confirmed" 0 '^confirmed 1\.3 \(gone\)$' run_path 1.3
}

group_tdd_path_ruby() {
  [ -d "$work/path" ] || path_repo "$work/path"
  expect "tdd-path-ruby: a test that runs ruby reaches the refusing stub of tools/noruby under the proof" 0 '^confirmed 1\.4$' run_path 1.4
  expect "tdd-path-ruby: a gone search that runs ruby reaches the refusing stub too" 0 '^confirmed 1\.5 \(gone\)$' run_path 1.5
}

# path_lines: ok when every PATH the proof's runs logged to $PATHLOG, the red
# and the green run of task 1.6, is the throwaway worktree's tools/noruby, then
# the main checkout's tmp/.toolchain/bin, then the caller's PATH, the one make
# gives a recipe.
path_lines() {
  top=$(cd "$work/path" && pwd -P)
  want="$top/tmp/.toolchain/bin:$(path_base)"
  n=0
  while IFS= read -r l; do
    n=$((n + 1))
    case $l in */wt/tools/noruby:*) ;; *) echo "bad $l"; return 1 ;; esac
    [ "${l#*/wt/tools/noruby:}" = "$want" ] || { echo "bad $l"; return 1; }
  done < "$work/path-log"
  [ "$n" -eq 2 ] && echo ok
}

# path_gone: ok when the PATH of the gone search 1.7 is the main checkout's.
path_gone() {
  top=$(cd "$work/path" && pwd -P)
  [ "$(cat "$work/path-log.gone")" = "$top/tools/noruby:$top/tmp/.toolchain/bin:$(path_base)" ] && echo ok
}

# path_memo: ok when the memo holds the verdicts of task 1.6 under the keys of
# the commit, the command, the sha256 of the installed spinel, and the pin.
path_memo() {
  cd "$work/path" || return 1
  tk=$(sha256sum < tmp/.toolchain/bin/spinel | cut -d ' ' -f 1)
  for v in "$(git log --format=%H --grep='^test(t1-6)' -1) fail" "$(git log --format=%H --grep='^feat(t1-6)' -1) pass"; do
    k=$(printf '%s\n%s\n%s' "${v% *}" 'sh check_l.sh' "$tk pin1" | sha256sum | cut -d ' ' -f 1)
    [ "$(cat "build/workflow/memo/$k")" = "${v#* }" ] || { echo "bad ${v#* }"; cd "$root"; return 1; }
  done
  cd "$root"
  echo ok
}

# path_again: the lines of the PATH log after a second run of task 1.6.
path_again() { run_path 1.6 > /dev/null; wc -l < "$work/path-log" | tr -d ' '; }

group_tdd_path_order() {
  [ -d "$work/path" ] || path_repo "$work/path"
  rm -f "$work/path-log" "$work/path-log.gone"
  expect "tdd-path-order: a test of the proof is confirmed with the logged PATH" 0 '^confirmed 1\.6$' run_path 1.6
  expect "tdd-path-order: its PATH is the worktree's tools/noruby, the toolchain's bin, then the caller's PATH, red and green" 0 '^ok$' path_lines
  expect "tdd-path-order: a gone search is confirmed with the logged PATH" 0 '^confirmed 1\.7 \(gone\)$' run_path 1.7
  expect "tdd-path-order: its PATH is the checkout's tools/noruby, the toolchain's bin, then the caller's PATH" 0 '^ok$' path_gone
  expect "tdd-path-order: the memo keys and verdicts of the pair are unchanged" 0 '^ok$' path_memo
  expect "tdd-path-order: a second run reads the verdicts from the memo and runs no test again" 0 '^2$' path_again
}

group_tdd_path_usage() {
  expect "tdd-path-usage: the usage text says the PATH of the proof's commands is the one make gives a recipe" 2 'PATH as make gives a recipe' wsh
  expect "tdd-path-usage: the usage text names tools/noruby first, then PREFIX/bin, then the caller's PATH" 2 'tools/noruby first, then PREFIX/bin, then the caller.s PATH' wsh
  expect "tdd-path-usage: the usage text says a gone search runs with it too" 2 'a gone search too' wsh
}

group_merger_head_prompt() {
  a='{"change":"c","branch":"chore/c"}'
  expect "merger-head-prompt: the merger's prompt hands it the lookup with the full branch as the head" 0 'pulls -f state=open -f head=OWNER:chore/c' flow2 happy "$a"
  expect "merger-head-prompt: the prompt says the head is the full branch name, its type/ prefix included" 0 'head=OWNER:chore/c, the full branch name, its type/ prefix included' flow2 happy "$a"
}

group_merger_head_doc() {
  m="$root/.claude/agents/merger.md"
  expect "merger-head-doc: step 1 says the head is the full branch name as given" 0 '^ok$' has "$m" 'head=OWNER:BRANCH, BRANCH the full branch name as given'
  expect "merger-head-doc: step 1 says its type/ prefix is included, never the change name" 0 '^ok$' has "$m" 'its type/ prefix included, never the change name'
  expect "merger-head-doc: merger.md stays within its 8 KiB budget" 0 '^ok$' sh -c "test \$(wc -c < '$m') -le 8192 && echo ok"
}

group_merger_head_guard() {
  p="$work/merger-head-guard"
  merge_project "$p"
  rd() { mergebash "$p" "gh api -X GET repos/$1"; }
  expect "merger-head-guard: the guard admits the read of a head of type/NAME" 0 '^$' rd "o/r/pulls -f state=open -f head=o:chore/c"
  expect "merger-head-guard: the guard refuses head=OWNER:NAME with no type, saying the head is the full branch" 2 'the head is the full branch name, type/NAME' rd "o/r/pulls -f state=open -f head=o:c"
  expect "merger-head-guard: the refusal names the head it was given" 2 'head=o:c' rd "o/r/pulls -f state=open -f head=o:c"
  expect "merger-head-guard: a head of a fork is still refused as not a command of the profile" 2 'not a command' rd "o/r/pulls -f state=open -f head=x:chore/c"
}

# stage_cmd SCENARIO ARGS LABEL: the command of flow2's runner start LABEL, its
# leading brace dropped.
stage_cmd() { flowcmd "$1" "$2" "$3" | sed 's/^[{] //'; }
# stage_detach DIR: deliver.js's detached stage start in DIR on a stub step
# that sleeps 2 seconds: prints what the start printed, whether the run was
# still going when it returned, whether its group was recorded as a number, and
# then the log once the run ends.
stage_detach() {
  mkdir -p "$1/build" && printf 'sleep 2; echo "stage ran"\n' > "$1/step.sh"
  cmd=$(jsstr "stageStart" "stageStart('sh step.sh', 'build/s.log', 'build/s.pgid')") || return 1
  (cd "$1" && sh -c "$cmd")
  grep -q '^run-exit=' "$1/build/s.log" 2>/dev/null || echo "still going"
  for i in 1 2 3 4 5 6 7 8 9 10; do test -s "$1/build/s.pgid" && break; sleep 0.1; done
  case $(cat "$1/build/s.pgid" 2>/dev/null) in ''|*[!0-9]*) echo "no group" ;; *) echo "group recorded" ;; esac
  for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do grep -q '^run-exit=' "$1/build/s.log" 2>/dev/null && break; sleep 0.5; done
  cat "$1/build/s.log"
}
stage_detach_line() { stage_detach "$1" | tr '\n' ' '; }
# stage_guarded ARGS LABEL: ok when the stage's start passes the runner guard.
stage_guarded() { s=$(flowcmd happy "$1" "$2") && runnerguard "$s" && echo ok; }

group_stage_start() {
  a='{"change":"c","branch":"chore/c"}'
  expect "stage-start: verify starts each check stage, then waits on it, before the next" 0 '"runner: stages","runner: docs-lint start","runner: docs-lint wait 1","runner: gates start","runner: gates wait 1","runner: tdd start"' flow2 happy "$a"
  expect "stage-start: a stage's start runs its make step detached into a log named after the stage and the head under the state directory" 0 "^cd tmp/\.deliver-c && : head a{39}1 && [{] .* [}] && rm -f build/workflow/c/stage-docs-lint-a{12}\.log build/workflow/c/stage-docs-lint\.pgid build/workflow/c/stage-docs-lint\.pgid\.start && [{] setsid nohup sh -c 'echo [\$][\$] > build/workflow/c/stage-docs-lint\.pgid; date \+%s > build/workflow/c/stage-docs-lint\.pgid\.start; make check-stage S=docs-lint > build/workflow/c/stage-docs-lint-a{12}\.log 2>&1; x=[\$][?]; n=[^;]*; echo \"stage-seconds=[\$]n\" >> build/workflow/c/stage-docs-lint-a{12}\.log; echo \"docs-lint a{12} [\$]n [\$]x\" >> build/workflow/c/stage-seconds\.log; echo \"run-exit=[\$]x\" >> build/workflow/c/stage-docs-lint-a{12}\.log; [^']*' > /dev/null 2>&1 < /dev/null & [}] && echo started" stage_cmd happy "$a" 'runner: docs-lint start'
  expect "stage-start: the build stage runs make build detached into its own log" 0 'make build > build/workflow/c/stage-build-a{12}\.log 2>&1' stage_cmd stagesbuild "$a" 'runner: build start'
  expect "stage-start: the build stage is waited on before the others" 0 '"runner: stages","runner: build start","runner: build wait 1","runner: docs-lint start"' flow2 stagesbuild "$a"
  expect "stage-start: a stage's start passes the runner's guard" 0 '^ok$' stage_guarded "$a" 'runner: docs-lint start'
  expect "stage-start: the start returns at once while the step goes on, its group recorded" 0 '^started still going group recorded stage ran stage-seconds=[23] run-exit=0 $' stage_detach_line "$work/stage-detach"
}

# stage_wait DIR LOG [HEAD [PGID [CEILING]]]: deliver.js's stage wait of 1 second
# in a repository DIR on a log holding LOG (printf text), for HEAD (default
# DIR's head), the group file PGID (default the test's own live group), a
# ceiling of CEILING seconds (default 800).
stage_wait() {
  [ -d "$1/.git" ] || { git_q init -q "$1" && git_q -C "$1" commit -q --allow-empty -m init; }
  printf "$2" > "$1/t.log"
  echo "${4:-$(ps -o pgid= -p $$ | tr -d ' ')}" > "$1/t.pgid"
  h=${3:-$(git -C "$1" rev-parse HEAD)}
  cmd=$(jsstr "stageWait" "stageWait('$h', 't.log', 1, 't.pgid', ${5:-800})") || return 1
  (cd "$1" && sh -c "$cmd")
}
# stage_wait_line ARGS: stage_wait's output and exit on one line.
stage_wait_line() { out=$(stage_wait "$@" 2>&1); printf '%s exit %s\n' "$out" "$?" | tr '\n' ' '; }
# stage_long: stage_wait on a log of 100 numbered lines and the run-exit line 2.
stage_long() {
  log=$(i=1; while [ $i -le 100 ]; do printf 'line %03d\\n' $i; i=$((i + 1)); done; printf 'run-exit=2\\n')
  stage_wait "$work/stage-long" "$log"
}
# stage_long_tail: ok when that output is at most 60 lines and does not start the log.
stage_long_tail() {
  out=$(stage_long 2>&1)
  case $out in *'line 001'*) echo "first line kept"; return 1 ;; *'line 100'*) ;; *) echo "last line missing"; return 1 ;; esac
  [ "$(printf '%s\n' "$out" | wc -l | tr -d ' ')" -le 60 ] && echo ok
}

group_stage_wait() {
  a='{"change":"c","branch":"chore/c"}'
  expect "stage-wait: a wait polls the stage's log for at most 540 seconds in one runner start" 0 'f=build/workflow/c/stage-docs-lint-a{12}\.log && for s in [$][(]seq 1 540[)]' flowcmd happy "$a" 'runner: docs-lint wait 1'
  expect "stage-wait: a wait on a finished log exits with the log's run-exit code and ends with the log's last line" 2 'line 100$' stage_long
  expect "stage-wait: a wait on a long log prints the tail of its output, at most 60 lines" 0 '^ok$' stage_long_tail
  expect "stage-wait: a stage that exits 2 fails verify with its real exit and its output" 0 '"stopped":"verify failed 3 times: docs-lint failed with exit 2: boom' flow2 stagefail "$a"
}

group_stage_still() {
  a='{"change":"c","branch":"chore/c"}'
  for sc in stagerunning75 stagerunning1 stagerunningnone; do
    expect "stage-still: a wait that ends in still running ($sc) is followed by the next wait" 0 '"runner: docs-lint wait 1","runner: docs-lint wait 2","runner: gates start"' flow2 $sc "$a"
    expect "stage-still: no contributor start follows it ($sc)" 0 '^0$' flow2again '"contributor: verify fix' $sc "$a"
    expect "stage-still: the stage is not started a second time ($sc)" 0 '^1$' flow2again '"runner: docs-lint start"' $sc "$a"
    expect "stage-still: the run goes on to the merge ($sc)" 0 '"merged: abc"' flow2 $sc "$a"
  done
  expect "stage-still: a stage still running after 4 waits fails verify, no 5th wait" 0 '"runner: docs-lint wait 4","contributor: verify fix 1"' flow2 stageslow "$a"
  expect "stage-still: the failure says the stage did not finish" 0 '"stopped":"verify failed 3 times: docs-lint failed with exit none: the stage docs-lint did not finish' flow2 stageslow "$a"
}

# stage_ceiling DIR AGO STEP [SECONDS]: deliver.js's stage start of the step
# STEP (a script's text) in a repository DIR, its recorded start put AGO
# seconds back, then its wait of 3 seconds with the ceiling of 800 seconds and
# 2 seconds between TERM and KILL; prints the wait's output, its exit, and
# whether the step's group was alive after it, and ends the group.
stage_ceiling() {
  mkdir -p "$1/build" && printf '%s\n' "$3" > "$1/step.sh"
  [ -d "$1/.git" ] || { git_q init -q "$1" && git_q -C "$1" commit -q --allow-empty -m init; }
  rm -f "$1/build/s.log" "$1/build/s.pgid" "$1/build/s.pgid.start"
  cmd=$(jsstr "stageStart" "stageStart('sh step.sh', 'build/s.log', 'build/s.pgid')") || return 1
  (cd "$1" && sh -c "$cmd") > /dev/null
  for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do test -s "$1/build/s.pgid.start" && break; sleep 0.1; done
  echo $(( $(date +%s) - $2 )) > "$1/build/s.pgid.start"
  cmd=$(jsstr "stageWait" "stageWait('$(git -C "$1" rev-parse HEAD)', 'build/s.log', 3, 'build/s.pgid', 800, 2)") || return 1
  out=$(cd "$1" && sh -c "$cmd" 2>&1)
  status=$?
  g=$(cat "$1/build/s.pgid")
  if ps -eo pgid=,stat= | awk -v p="$g" '$1 == p && $2 !~ /^Z/ { f = 1 } END { exit !f }'; then alive=alive; kill -KILL -"$g" 2>/dev/null; else alive=ended; fi
  printf '%s exit %s %s\n' "$out" "$status" "$alive" | tr '\n' ' '
}

group_stage_ceiling() {
  a='{"change":"c","branch":"chore/c"}'
  step='echo "step output line"; sleep 60'
  expect "stage-ceiling: a stage still running past 800 seconds fails with its seconds and the ceiling" 0 'the stage was still running at 80[1-4] s, over the ceiling of 800 s, and its group was ended exit 1 ' stage_ceiling "$work/stage-ceil" 801 "$step"
  expect "stage-ceiling: its failure holds the tail of the stage's output" 0 'step output line' stage_ceiling "$work/stage-ceil" 801 "$step"
  expect "stage-ceiling: its group is ended" 0 ' exit 1 ended $' stage_ceiling "$work/stage-ceil" 801 "$step"
  expect "stage-ceiling: a group that ignores TERM is ended by KILL" 0 ' exit 1 ended $' stage_ceiling "$work/stage-ceil" 801 "trap '' TERM; while :; do sleep 1; done"
  expect "stage-ceiling: a stage under the ceiling is still running, its group left alone" 0 '^still running exit 75 alive $' stage_ceiling "$work/stage-ceil" 1 "$step"
  expect "stage-ceiling: the wait of a happy run carries the ceiling of 800 seconds" 0 '[-]ge 800' flowcmd happy "$a" 'runner: docs-lint wait 1'
  expect "stage-ceiling: the wait passes the runner's guard" 0 '^ok$' stage_guarded "$a" 'runner: docs-lint wait 1'
  expect "stage-ceiling: a stage ended at the ceiling fails verify with its output and the ceiling" 0 '"stopped":"verify failed 3 times: docs-lint failed with exit 1: tail line.*over the ceiling of 800 s' flow2 stageceiling "$a"
}

group_stage_head() {
  a='{"change":"c","branch":"chore/c"}'
  expect "stage-head: a wait carries the head under proof and checks it first" 0 'test "[$][(]git rev-parse HEAD[)]" = a{39}1 && f=build/workflow/c/stage-docs-lint-a{12}\.log' flowcmd happy "$a" 'runner: docs-lint wait 1'
  expect "stage-head: a wait at another head than the one under proof fails and prints nothing" 0 '^ exit 1 $' stage_wait_line "$work/stage-head" 'run-exit=0\n' 0123456789012345678901234567890123456789
  expect "stage-head: a finished log decides while the head holds" 0 '^ok exit 0 $' stage_wait_line "$work/stage-head" 'ok\nrun-exit=0\n'
  expect "stage-head: a stage whose group is gone and whose log has no run-exit line fails at once with that reason" 0 '^the stage ended without its run-exit line exit 1 $' stage_wait_line "$work/stage-head" 'partial\n' '' 999999
  expect "stage-head: a stage with no group recorded and a log that exists fails at once with that reason" 0 '^the stage ended without its run-exit line exit 1 $' stage_wait_line "$work/stage-head" 'partial\n' '' none
  expect "stage-head: a stage whose group is gone but whose log has its run-exit line is read from the log" 0 '^ok exit 3 $' stage_wait_line "$work/stage-head" 'ok\nrun-exit=3\n' '' 999999
  expect "stage-head: a stage that is still going waits as before" 0 '^still running exit 75 $' stage_wait_line "$work/stage-head" 'partial\n'
}

group_stage_tdd_kept() {
  a='{"change":"c","branch":"chore/c"}'
  expect "stage-tdd-kept: deliver.js ends a process group in one place, shared by the tdd proof and the stages" 0 '^1$' sh -c "grep -c -F 'kill -TERM' '$wf'; true"
  expect "stage-tdd-kept: deliver.js tests that a group lives in one place" 0 '^1$' sh -c "grep -c -F '\$2 !~ /^Z/' '$wf'; true"
  expect "stage-tdd-kept: deliver.js starts a detached run in one place" 0 '^1$' sh -c "grep -c -F 'setsid nohup' '$wf'; true"
  expect "stage-tdd-kept: the tdd proof's detached rows still pass" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" tdd-detached tdd-still-running tdd-wait-dead tdd-owner-start tdd-owner-doc tdd-owner-guard
  expect "stage-tdd-kept: the tdd proof still starts and waits under its own labels" 0 '"runner: tdd start","runner: tdd wait 1","runner: outcome"' flow2 happy "$a"
  expect "stage-tdd-kept: a stage wait that fails with no output says the head may have moved" 0 '"stopped":"verify failed 3 times: docs-lint failed with exit 1: no output, the head may have moved' flow2 stageemptyfail "$a"
}

group_stage_docs() {
  w="$root/docs/workflow.md"
  expect "stage-docs: workflow.md step 4 says every check stage runs detached" 0 '^ok$' has "$w" 'every check stage runs detached'
  expect "stage-docs: workflow.md says its log is named after the stage and the head" 0 '^ok$' has "$w" 'build/workflow/CHANGE/stage-NAME-HEAD12.log'
  expect "stage-docs: workflow.md says a stage is waited on in runner starts of at most 540 seconds" 0 '^ok$' has "$w" 'waits of at most 540 seconds'
  expect "stage-docs: workflow.md says the ceiling is 800 seconds a stage" 0 '^ok$' has "$w" 'a ceiling of 800 seconds a stage'
  expect "stage-docs: workflow.md says a stage over the ceiling has its group ended and fails verify" 0 '^ok$' has "$w" 'its group ended (TERM, then KILL) and fails verify with its seconds, the ceiling, and the tail of its output'
  expect "stage-docs: workflow.md says a still running wait is followed by another wait, never a second run" 0 '^ok$' has "$w" 'never a contributor start or a second run of the stage'
}

# stage_record DIR LABEL STEP: deliver.js's stage start of the step STEP (a
# script's text) in DIR, recording into build/seconds.log under LABEL; prints
# the log once the run ends, then the record file, on one line.
stage_record() {
  mkdir -p "$1/build" && printf '%s\n' "$3" > "$1/step.sh"
  cmd=$(jsstr "stageStart" "stageStart('sh step.sh', 'build/s.log', 'build/s.pgid', 'build/seconds.log', '$2')") || return 1
  (cd "$1" && sh -c "$cmd") > /dev/null
  for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30; do grep -q '^run-exit=' "$1/build/s.log" 2>/dev/null && break; sleep 0.5; done
  cat "$1/build/s.log" "$1/build/seconds.log" | tr '\n' ' '
}
# tdd_seconds ARGS: the number of stage-seconds words in the tdd start of a happy run.
tdd_seconds() { tdd_start_cmd "$1" | grep -c 'stage-seconds'; true; }

group_stage_seconds() {
  a='{"change":"c","branch":"chore/c"}'
  d="$work/stage-seconds"
  rm -rf "$d"
  expect "stage-seconds: a stage's log holds its seconds before its run-exit line, and the record file its line" 0 '^hi stage-seconds=[23] run-exit=0 docs-lint abc123def456 [23] 0 $' stage_record "$d" 'docs-lint abc123def456' 'sleep 2; echo hi'
  expect "stage-seconds: a failing stage of another head records its exit beside its seconds, one line a stage and head" 0 '^stage-seconds=[01] run-exit=3 docs-lint abc123def456 [23] 0 docs-lint 0123456789ab [01] 3 $' stage_record "$d" 'docs-lint 0123456789ab' 'exit 3'
  expect "stage-seconds: verify's start records under the state directory a line of the stage, the head, the seconds, and the exit" 0 'echo \"docs-lint a{12} [$]n [$]x\" >> build/workflow/c/stage-seconds\.log' flowcmd happy "$a" 'runner: docs-lint start'
  expect "stage-seconds: the tdd proof's start records no stage seconds" 0 '^0$' tdd_seconds "$a"
}

group_stage_flag() {
  a='{"change":"c","branch":"chore/c"}'
  expect "stage-flag: a stage that passes at the warning line of 450 seconds is flagged by name with its seconds and the line" 0 '"report":\[.*"warning: docs-lint took 450 s, at or over the warning line of 450 s"' flow2 stage450 "$a"
  expect "stage-flag: a stage that passes over the line is flagged with its seconds" 0 '"warning: docs-lint took 799 s, at or over the warning line of 450 s"' flow2 stage799 "$a"
  expect "stage-flag: a stage that passes under the line is not flagged" 0 '^0$' flow2count 'warning line' stage449 "$a"
  expect "stage-flag: a stage that fails is not flagged" 0 '^0$' flow2count 'warning line' stageslowfail "$a"
  expect "stage-flag: a stage that passes with no seconds line is not flagged" 0 '^0$' flow2count 'warning line' happy "$a"
  expect "stage-flag: the report of a delivery with no slow stage holds no warning" 0 '^0$' flow2count 'warning:' happy "$a"
}

group_stage_flag_pass() {
  a='{"change":"c","branch":"chore/c"}'
  expect "stage-flag-pass: the warning line is 450 seconds and the ceiling stays 800, two constants" 0 '^\[450,800\]$' js "STAGE_FLAG STAGE_CEILING" "[STAGE_FLAG, STAGE_CEILING]"
  expect "stage-flag-pass: the warning line is under the ceiling" 0 '^true$' js "STAGE_FLAG STAGE_CEILING" "STAGE_FLAG < STAGE_CEILING"
  for sc in stage450 stage799 stage801; do
    expect "stage-flag-pass: a flagged stage ($sc) does not skip the next stage" 0 '"runner: docs-lint wait 1","runner: gates start","runner: gates wait 1"' flow2 $sc "$a"
    expect "stage-flag-pass: a flagged stage ($sc) is not failed, no contributor start follows" 0 '^0$' flow2again '"contributor: verify fix' $sc "$a"
    expect "stage-flag-pass: a flagged stage ($sc) is started and waited on once" 0 '^1$' flow2again '"runner: docs-lint start"' $sc "$a"
    expect "stage-flag-pass: the run with a flagged stage ($sc) goes on to the merge" 0 '"merged: abc"' flow2 $sc "$a"
  done
  expect "stage-flag-pass: the wait of a run with a flagged stage still carries the ceiling of 800 seconds" 0 '[-]ge 800' flowcmd stage450 "$a" 'runner: docs-lint wait 1'
}

group_stage_flag_docs() {
  w="$root/docs/workflow.md"
  expect "stage-flag-docs: workflow.md names the warning line of 450 seconds" 0 '^ok$' has "$w" 'a warning line of 450 seconds'
  expect "stage-flag-docs: workflow.md says a stage that passes at or over it is flagged by name with its seconds and the line" 0 '^ok$' has "$w" 'is flagged by name with its seconds and the line in the report'
  expect "stage-flag-docs: workflow.md says the flag never fails or skips a stage and never raises the ceiling" 0 '^ok$' has "$w" 'never fails or skips a stage and never raises the ceiling'
  expect "stage-flag-docs: workflow.md says each stage's seconds are recorded, a line per stage and head" 0 '^ok$' has "$w" 'build/workflow/CHANGE/stage-seconds.log`, a line per stage and head'
}

# The groups of the change verify-speed run by name, from the rows of
# tools/tools_test.sh (the one that names them beside the row of this script's
# default list), so the default run does not run them twice: verify-first
# verify-first-docs verify-proof-late verify-proof-late-docs.
# The change verify-speed, rank 2 of the bottleneck council: verify runs the
# stage that failed the last pass first, so a fix that fails again gets its
# verdict before the stages it did not touch run, and the pass counts only
# when every stage of the list passed at its one head.
group_verify_first() {
  a='{"change":"c","branch":"chore/c"}'
  expect "verify-first: after a pass whose stage gates failed, the next pass runs gates first at the new head, then docs-lint, then the proof" 0 '"runner: gates wait 1","contributor: verify fix 1","runner: head","runner: stages","runner: gates start","runner: gates wait 1","runner: docs-lint start","runner: docs-lint wait 1","runner: tdd start"' flow2 gatesfail "$a"
  expect "verify-first: a stage that passed at an older head runs again in the next pass" 0 '^2$' flow2again '"runner: docs-lint start"' gatesfail "$a"
  expect "verify-first: the stage that failed runs once in each of the two passes and the proof runs after the second" 0 '^2$' flow2again '"runner: gates start"' gatesfail "$a"
  expect "verify-first: a first stage that failed still runs first, the order of the list kept" 0 '"runner: docs-lint wait 1","contributor: verify fix 1","runner: head","runner: stages","runner: docs-lint start","runner: docs-lint wait 1","runner: gates start"' flow2 liar "$a"
  expect "verify-first: a stage that fails again at the new head ends the pass before the stages it did not touch run" 0 '"contributor: verify fix 1","runner: head","runner: stages","runner: gates start","runner: gates wait 1","contributor: verify fix 2","runner: head","runner: stages","runner: gates start","runner: gates wait 1","runner: docs-lint start"' flow2 gatesfailtwice "$a"
  expect "verify-first: the stage that failed again is run first once more in the third pass" 0 '^3$' flow2again '"runner: gates start"' gatesfailtwice "$a"
  expect "verify-first: a pass that failed in the proof runs the stages in the order of the list" 0 '"contributor: verify fix 1","runner: head","runner: stages","runner: docs-lint start","runner: docs-lint wait 1","runner: gates start"' flow2 tddrefuse "$a"
  expect "verify-first: a verify after a pass that passed runs the stages in the order of the list again" 0 '^2$' flow2again '"runner: stages","runner: docs-lint start"' gatesfailconflict "$a"
  expect "verify-first: the stage that failed ran first in the one pass after it only" 0 '^1$' flow2again '"runner: stages","runner: gates start"' gatesfailconflict "$a"
  expect "verify-first: the run with a stage that failed once goes on to the merge" 0 '"merged: abc"' flow2 gatesfail "$a"
}

group_verify_first_docs() {
  w="$root/docs/workflow.md"
  expect "verify-first-docs: workflow.md says the next pass after a failed stage runs that stage first" 0 '^ok$' has "$w" 'the next pass after a failed stage runs that stage first'
  expect "verify-first-docs: workflow.md says the pass counts only when every stage passed at that one head" 0 '^ok$' has "$w" 'counts only when every stage of the list passed at that one head'
  expect "verify-first-docs: workflow.md says a stage that passed at an older head runs again" 0 '^ok$' has "$w" 'a stage that passed at an older head runs again'
}

# The change verify-speed, theme 2 (the groups verify-proof-late and
# verify-proof-late-docs, run by name from a row of tools/tools_test.sh): the
# tdd proof overlapping the compile stages was measured and dropped (the design
# of the change, Overlap figures), so it runs after the last stage, and the
# report of a pass says so.
group_verify_proof_late() {
  a='{"change":"c","branch":"chore/c"}'
  say='"the tdd proof runs after the last stage, its overlap with the compile stages having been measured and dropped"'
  expect "verify-proof-late: the report of a pass says where the proof runs" 0 "\"report\":\\[.*$say" flow2 happy "$a"
  expect "verify-proof-late: the report of a code change's pass says it too" 0 "\"report\":\\[.*$say" flow2 happycode "$a"
  expect "verify-proof-late: a pass that fails in a stage says nothing of the proof, the next pass that reaches it says it once" 0 '^1$' flow2again "$say" buildfailcode "$a"
  expect "verify-proof-late: the proof starts after the last stage of a code change, tools-test and gates before it" 0 '"runner: metrics wait 1","runner: tools-test start","runner: tools-test wait 1","runner: gates start","runner: gates wait 1","runner: tdd start","runner: tdd wait 1","runner: outcome"' flow2 happycode "$a"
  expect "verify-proof-late: no proof starts before a stage of the code list" 0 '^0$' flow2count '"runner: tdd start".*"runner: (build|docs-lint|dev-build|test-build|test-run|bench-budget|metrics|tools-test|gates) start"' happycode "$a"
  expect "verify-proof-late: the proof is started once and waited on once" 0 '^1$' flow2again '"runner: tdd start"' happycode "$a"
  expect "verify-proof-late: a stage that fails ends the pass before the proof starts" 0 '"runner: build wait 1","contributor: verify fix 1","runner: head","runner: stages","runner: build start"' flow2 buildfailcode "$a"
  expect "verify-proof-late: the run goes on to the merge" 0 '"merged: abc"' flow2 happycode "$a"
}

group_verify_proof_late_docs() {
  w="$root/docs/workflow.md"
  expect "verify-proof-late-docs: workflow.md says the tdd proof runs after the last stage, never beside the compile stages" 0 '^ok$' has "$w" 'the tdd proof runs after the last stage, never beside the compile stages'
  expect "verify-proof-late-docs: workflow.md says why, the measured probes" 0 '^ok$' has "$w" 'was measured at the pin and moved two timed upstream probes toward their bounds'
  expect "verify-proof-late-docs: workflow.md says when it is measured again" 0 '^ok$' has "$w" 'the measurement is made again once the timed probes are scoped by path'
}

# The change verify-speed, theme 4 (the groups stages-generators,
# stages-generators-tools, stages-generators-kept, and stages-generators-docs,
# run by name from rows of tools/tools_test.sh): workflow.sh stages adds
# generators-check, which CI runs and the local stages did not, when the diff
# touches what the generators or their check read: tools/new.sh,
# tools/generators_check.sh, tools/spinel/gen_respond_to_tables.rb,
# docs/examples.md (the page of the golden examples the generators write
# from), and test/lint.rb (the lint rule the copy of the generators runs, the
# cause of both CI reds of rbs-tests), and under no other path; the groups
# apply it list by list, the code list first.
# stm FILE...: the stages of a change that touches the files FILE, in a
# repository of its own.
stm() {
  rm -rf "$work/st" && mkdir -p "$work/st" && cd "$work/st" && git_q init -q && echo base > README && commit_all "chore: base" && git_q tag base
  for f in "$@"; do mkdir -p "$(dirname "$f")" && echo x > "$f"; done
  commit_all "chore: touch $*"
  BASE=base sh "$wsh" stages
  status=$?
  cd "$root"
  return $status
}

group_stages_generators() {
  code='^build docs-lint dev-build test-build test-run generators-check bench-budget metrics tools-test gates$'
  expect "stages-generators: carat code and tools/new.sh run generators-check after test-run" 0 "$code" stm carat/x.rb tools/new.sh
  expect "stages-generators: carat code and tools/generators_check.sh run it" 0 "$code" stm carat/x.rb tools/generators_check.sh
  expect "stages-generators: tools/spinel/gen_respond_to_tables.rb alone runs it, a path of carat code" 0 "$code" stm tools/spinel/gen_respond_to_tables.rb
  expect "stages-generators: carat code and docs/examples.md run it" 0 "$code" stm carat/x.rb docs/examples.md
}

# The lists of a diff with no carat code: the tools list (a tools path) and
# the docs list (docs/examples.md alone) take generators-check too, after
# docs-lint, before gates and tools-test.
group_stages_generators_tools() {
  tools='^docs-lint generators-check gates tools-test$'
  expect "stages-generators-tools: tools/new.sh alone adds it to the tools list" 0 "$tools" stm tools/new.sh
  expect "stages-generators-tools: tools/generators_check.sh alone adds it to the tools list" 0 "$tools" stm tools/generators_check.sh
  expect "stages-generators-tools: tools/new.sh with another tools path adds it too" 0 "$tools" stm tools/new.sh tools/x.sh
  expect "stages-generators-tools: docs/examples.md alone adds it to the docs list" 0 '^docs-lint generators-check gates$' stm docs/examples.md
}

# The paths: test/lint.rb, the lint rule the copy of the generators runs and
# the cause of both CI reds of rbs-tests (the rule widened to test/ while
# the test the generator writes had no signature; the second red was a
# Spinel warning inside the rule itself), runs it too; no other path does,
# and every stage of every list of before stays, in its place.
# stm_plain FILE...: the stages of stm without generators-check.
stm_plain() {
  stm "$@" | sed 's/ generators-check//'
}

# stm_count FILE...: how many times generators-check is in the stages of stm.
stm_count() {
  stm "$@" | grep -o generators-check | wc -l | tr -d ' '
}

group_stages_generators_kept() {
  code='build docs-lint dev-build test-build test-run bench-budget metrics tools-test gates'
  expect "stages-generators-kept: test/lint.rb alone runs it, after test-run" 0 '^build docs-lint dev-build test-build test-run generators-check bench-budget metrics tools-test gates$' stm test/lint.rb
  expect "stages-generators-kept: a test program other than the lint rule does not" 0 "^$code\$" stm test/x.rb
  expect "stages-generators-kept: carat code does not" 0 "^$code\$" stm carat/x.rb
  expect "stages-generators-kept: a Makefile change does not" 0 "^$code\$" stm Makefile
  expect "stages-generators-kept: another path of tools/spinel does not" 0 "^$code\$" stm tools/spinel/other.rb
  expect "stages-generators-kept: another tools path does not" 0 '^docs-lint gates tools-test$' stm tools/gates.sh
  expect "stages-generators-kept: a workflow path does not" 0 '^docs-lint gates tools-test$' stm .claude/workflows/x.js
  expect "stages-generators-kept: a documentation path does not" 0 '^docs-lint gates$' stm docs/notes.md
  expect "stages-generators-kept: a name that only begins like a generator does not" 0 '^docs-lint gates tools-test$' stm tools/new.sh.bak tools/generators_check.sh.orig
  expect "stages-generators-kept: every stage of the code list stays when it joins" 0 "^$code\$" stm_plain test/lint.rb
  expect "stages-generators-kept: every stage of the tools list stays when it joins" 0 '^docs-lint gates tools-test$' stm_plain tools/new.sh
  expect "stages-generators-kept: every stage of the docs list stays when it joins" 0 '^docs-lint gates$' stm_plain docs/examples.md
  expect "stages-generators-kept: it appears once in a list when two paths ask for it" 0 '^1$' stm_count tools/new.sh tools/generators_check.sh test/lint.rb
}

# The change verify-speed, theme 5 (the groups preflight-scan-refuse,
# preflight-scan-clean, and preflight-scan-docs, run by name from rows of
# tools/tools_test.sh): preflight push runs the pull request scan CI runs
# after the push (tools/pr_scan.sh, the copy beside workflow.sh, which the
# workflow takes from main) on the title and body of the change's pr.md and
# on the commits from BASE to HEAD and their added lines, so a text CLAUDE.md
# forbids is caught before the push and not in the job scan.
# pscan_repo DIR TITLE BODY: a repository on the branch chore/scan-work, with
# the archived change c whose pr.md holds TITLE, a blank line, and BODY.
pscan_repo() {
  rm -rf "$1" && mkdir -p "$1" && (cd "$1" && git_q init -q && echo base > README && commit_all "chore: base" && git_q tag base && git_q checkout -q -b chore/scan-work)
  mkdir -p "$1/openspec/changes/archive/2026-12-16-c"
  printf '%s\n\n%s\n' "$2" "$3" > "$1/openspec/changes/archive/2026-12-16-c/pr.md"
  (cd "$1" && commit_all "chore: add the pull request text")
}
pscan_push() { (cd "$1" && BASE=base sh "$wsh" preflight push); }
# pscan_oks DIR: how many ok lines of the step the push preflight printed.
pscan_oks() { pscan_push "$1" 2>&1 | grep -c '^preflight push: ok$'; true; }

group_preflight_scan_refuse() {
  pscan_repo "$work/pscan1" "feat: a change" "A line with owner@""host.test in it."
  expect "preflight-scan-refuse: a body holding an email address refuses the push, the hit line shown" 1 'body:1: email: owner@''host.test' pscan_push "$work/pscan1"
  expect "preflight-scan-refuse: the refusal names the scan" 1 '^refused: .*scan' pscan_push "$work/pscan1"
  pscan_repo "$work/pscan2" "feat: see www"".host.test" "A clean line."
  expect "preflight-scan-refuse: a title holding a link refuses it, the hit line shown" 1 'title:1: url: www''.host.test' pscan_push "$work/pscan2"
  pscan_repo "$work/pscan3" "feat: a change" "A clean line."
  (cd "$work/pscan3" && echo "write to owner@""host.test" > notes.txt && commit_all "chore: add notes")
  expect "preflight-scan-refuse: a line added by a commit refuses it, the hit line shown" 1 'notes.txt:1: email: owner@''host.test' pscan_push "$work/pscan3"
  pscan_repo "$work/pscan4" "feat: a change" "A clean line."
  (cd "$work/pscan4" && echo clean > notes.txt && commit_all "chore: write to owner@""host.test")
  expect "preflight-scan-refuse: a commit message holding an email address refuses it, the hit line shown" 1 'commit [0-9a-f]+:1: email: owner@''host.test' pscan_push "$work/pscan4"
  expect "preflight-scan-refuse: a refused push never prints the ok line of the step" 0 '^0$' pscan_oks "$work/pscan4"
}

group_preflight_scan_clean() {
  pscan_repo "$work/pscan5" "feat: a change" "Run \$(touch $work/pwned-sub) and \`touch $work/pwned-tick\` never."
  expect "preflight-scan-clean: a clean change passes, with the scan's own line before the ok line" 0 '^ok   scan: the title, the body, 1 commit message[(]s[)], and their added lines$' pscan_push "$work/pscan5"
  expect "preflight-scan-clean: a clean change ends with the ok line of the step" 0 '^preflight push: ok$' pscan_push "$work/pscan5"
  expect "preflight-scan-clean: the text of the body is never run, a command substitution" 0 '^0$' sh -c "ls '$work' | grep -c '^pwned-sub\$'; true"
  expect "preflight-scan-clean: the text of the body is never run, a backtick" 0 '^0$' sh -c "ls '$work' | grep -c '^pwned-tick\$'; true"
  pscan_repo "$work/pscan6" "feat: a change" "A clean line."
  (cd "$work/pscan6" && git rm -q -r openspec && commit_all "chore: drop the text")
  expect "preflight-scan-clean: a branch with no pr.md still scans its commits and passes when they are clean" 0 '^ok   scan: ' pscan_push "$work/pscan6"
}

group_preflight_scan_docs() {
  expect "preflight-scan-docs: the usage text says push runs the pull request scan" 0 '^ok$' has "$wsh" 'push also runs the pull request scan'
  expect "preflight-scan-docs: the usage text says it reads the title and body of the change's pr.md" 0 '^ok$' has "$wsh" "the title and body of the change's pr.md"
  expect "preflight-scan-docs: the usage text says it reads the commits from BASE to HEAD" 0 '^ok$' has "$wsh" 'the commits from BASE to HEAD'
  expect "preflight-scan-docs: the usage text says it refuses with the scanner's hit lines" 0 '^ok$' has "$wsh" "refuses with the scanner's hit lines"
  expect "preflight-scan-docs: workflow.md step 5 says preflight push runs the pull request scan" 0 '^ok$' has "$root/docs/workflow.md" '`sh tools/workflow.sh preflight push` checks the branch and runs the pull request scan'
  expect "preflight-scan-docs: workflow.md says the text is never run" 0 '^ok$' has "$root/docs/workflow.md" 'the text goes to the scanner through the environment and is never run'
}

# The usage text of stages and docs/workflow.md steps 4 and 5 say that
# generators-check joins the stages and under which paths.
group_stages_generators_docs() {
  w="$root/docs/workflow.md"
  expect "stages-generators-docs: the usage text says stages adds generators-check" 0 '^ok$' has "$wsh" 'adds generators-check when the diff touches'
  expect "stages-generators-docs: the usage text says where it stands, after test-run or docs-lint" 0 '^ok$' has "$wsh" 'after test-run, or after docs-lint when the list has no test-run'
  expect "stages-generators-docs: the usage text names the paths" 0 '^ok$' has "$wsh" 'tools/new.sh, tools/generators_check.sh, tools/spinel/gen_respond_to_tables.rb, docs/examples.md, or test/lint.rb'
  expect "stages-generators-docs: workflow.md step 4 says stages adds generators-check" 0 '^ok$' has "$w" 'and adds `generators-check`, which CI runs in the job `generators`'
  expect "stages-generators-docs: workflow.md step 4 names the paths" 0 '^ok$' has "$w" 'when the diff touches `tools/new.sh`, `tools/generators_check.sh`, `tools/spinel/gen_respond_to_tables.rb`, `docs/examples.md`, or `test/lint.rb`'
  expect "stages-generators-docs: workflow.md step 5 says the two reds are caught before the push" 0 '^ok$' has "$w" 'the jobs `generators` and `scan` no longer fail only after the push'
}

# The change verify-speed, theme 7 (the groups gone-memo-hit, gone-memo-key,
# gone-memo-refused, gone-memo-kinds, gone-memo-dirty, and gone-memo-docs, run
# by name from rows of tools/tools_test.sh): the tdd proof of a gone task
# (a search that exits 1 at HEAD) keeps its verdict like a test pair's, so a
# search that compiles runs once a commit, not once a proof.
# gone_repo DIR COUNT TASKS...: a repository whose change c holds the task
# lines TASKS (one an argument each) and whose search.sh appends a line to the
# file COUNT and exits with its first argument, 1 without one; build/ and tmp/
# are ignored as the project's are.
gone_repo() {
  gd=$1
  gc=$2
  shift 2
  rm -rf "$gd" && mkdir -p "$gd" && cd "$gd" && git_q init -q && printf 'build/\ntmp/\n' > .gitignore && echo base > README && commit_all "chore: base" && git_q tag base
  printf 'echo r >> "%s"\nexit "${1:-1}"\n' "$gc" > search.sh
  mkdir -p openspec/changes/c
  printf '# Tasks\n\n' > openspec/changes/c/tasks.md
  for t in "$@"; do printf '%s\n' "$t" >> openspec/changes/c/tasks.md; done
  commit_all "docs: tasks and search"
  cd "$root"
}
# gone_tdd DIR [ID]: tdd of the change c in DIR, its state beside it.
gone_tdd() { (cd "$1" && BASE=base WORKFLOW_STATE="$1-state" sh "$wsh" tdd c ${2:-}); }
# gone_files DIR: the verdicts the memo of DIR holds.
gone_files() { ls "$1/build/workflow/memo" 2> /dev/null | wc -l | tr -d ' '; }

# A second tdd at the same HEAD runs the search no more and confirms the task
# from the memo, which holds one verdict.
gone_hit() {
  gone_repo "$1" "$1.count" "- [x] 1.1 the code is gone (gone: sh search.sh)"
  gone_tdd "$1" > "$1.out1" 2>&1
  r1=$(memo_runs "$1.count")
  gone_tdd "$1" > "$1.out2" 2>&1
  printf 'runs1=%s runs2=%s files=%s %s %s\n' "$r1" "$(memo_runs "$1.count")" "$(gone_files "$1")" "$(cat "$1.out1")" "$(cat "$1.out2")"
}

group_gone_memo_hit() {
  expect "gone-memo-hit: a second tdd at the same head runs the search no more, the memo holds one verdict, and both runs confirm" 0 '^runs1=1 runs2=1 files=1 confirmed 1\.1 \(gone\) confirmed 1\.1 \(gone\)$' gone_hit "$work/gone-hit"
}

# The key of a gone verdict holds the commit, the command (its spaces
# squeezed), the compiler, and the pin: the runs counted after tdd of 1.1 (a
# run), 1.1 again (none), 1.2 (the same command with its spaces apart: none),
# 1.3 (another command: a run), a new commit (a run), a compiler of the
# toolchain (a run), the same compiler (none), another compiler (a run), a pin
# (a run), and the same pin (none).
gone_key() {
  d=$1
  gone_repo "$d" "$d.count" "- [x] 1.1 gone (gone: sh search.sh)" "- [x] 1.2 gone, spaced (gone: sh  search.sh)" "- [x] 1.3 gone, another (gone: sh search.sh 1)"
  gone_tdd "$d" 1.1 > /dev/null 2>&1
  seq=$(memo_runs "$d.count")
  gone_tdd "$d" 1.1 > /dev/null 2>&1
  seq="$seq $(memo_runs "$d.count")"
  gone_tdd "$d" 1.2 > /dev/null 2>&1
  seq="$seq $(memo_runs "$d.count")"
  gone_tdd "$d" 1.3 > /dev/null 2>&1
  seq="$seq $(memo_runs "$d.count")"
  (cd "$d" && echo more >> README && commit_all "chore: touch README")
  gone_tdd "$d" 1.1 > /dev/null 2>&1
  seq="$seq $(memo_runs "$d.count")"
  mkdir -p "$d/tmp/.toolchain/bin" && echo one > "$d/tmp/.toolchain/bin/spinel"
  gone_tdd "$d" 1.1 > /dev/null 2>&1
  seq="$seq $(memo_runs "$d.count")"
  gone_tdd "$d" 1.1 > /dev/null 2>&1
  seq="$seq $(memo_runs "$d.count")"
  echo two > "$d/tmp/.toolchain/bin/spinel"
  gone_tdd "$d" 1.1 > /dev/null 2>&1
  seq="$seq $(memo_runs "$d.count")"
  SPINEL_REF=pin-a gone_tdd "$d" 1.1 > /dev/null 2>&1
  seq="$seq $(memo_runs "$d.count")"
  SPINEL_REF=pin-a gone_tdd "$d" 1.1 > /dev/null 2>&1
  seq="$seq $(memo_runs "$d.count")"
  echo "runs: $seq"
}

group_gone_memo_key() {
  expect "gone-memo-key: a new commit, another command, another compiler, and another pin run the search again, the same ones and a spacing read the memo" 0 '^runs: 1 1 1 2 3 4 4 5 6 6$' gone_key "$work/gone-key"
}
# A refused verdict is never stored: a search that still finds the code (exit
# 0) and one that did not run cleanly (exit 2) run again at the second tdd,
# are refused again, and leave the memo empty.
gone_refused() {
  d=$1
  gone_repo "$d" "$d.count" "- [x] 1.1 found (gone: sh search.sh 0)" "- [x] 1.2 unclean (gone: sh search.sh 2)"
  gone_tdd "$d" > "$d.out1" 2>&1
  r1=$(memo_runs "$d.count")
  gone_tdd "$d" > "$d.out2" 2>&1
  printf 'runs1=%s runs2=%s files=%s %s\n' "$r1" "$(memo_runs "$d.count")" "$(gone_files "$d")" "$(tr '\n' ' ' < "$d.out2")"
}

group_gone_memo_refused() {
  expect "gone-memo-refused: a search that finds the code and one that did not run cleanly run again, are refused again, and are never stored" 0 '^runs1=2 runs2=4 files=0 refused 1\.1: its search still finds the code refused 1\.2: its search did not run cleanly [(]exit 2[)] $' gone_refused "$work/gone-refused"
}
# A gone verdict and a test pair's verdict of the same commit and command
# never read each other: the change d holds the gone task and the change c
# the test task, both of the command sh chk.sh, which exits 1 under GONE_MODE
# and, at the fix commit that is HEAD, passes without it. The runs counted
# after tdd of d (a search: 1), of c (a red and a fix: 3), of d again (none),
# and of c again (none) show each verdict kept beside the other.
gone_kinds() {
  d=$1
  rm -rf "$d" && mkdir -p "$d" && cd "$d" && git_q init -q && printf 'build/\ntmp/\n' > .gitignore && echo base > README && commit_all "chore: base" && git_q tag base
  mkdir -p openspec/changes/c openspec/changes/d
  printf '# Tasks\n\n- [x] 1.1 a.txt (test: sh chk.sh)\n' > openspec/changes/c/tasks.md
  printf '# Tasks\n\n- [x] 1.1 gone (gone: sh chk.sh)\n' > openspec/changes/d/tasks.md
  commit_all "docs: tasks"
  printf 'echo r >> "%s.count"\ntest -z "$GONE_MODE" && test -f a.txt\n' "$d" > chk.sh && commit_all "test(t1-1): require a.txt"
  echo a > a.txt && commit_all "feat(t1-1): add a.txt"
  cd "$root"
  seq=""
  for c in d c d c; do
    if [ "$c" = d ]; then (cd "$d" && GONE_MODE=1 BASE=base WORKFLOW_STATE="$d-state-$c" sh "$wsh" tdd d) > /dev/null 2>&1
    else (cd "$d" && BASE=base WORKFLOW_STATE="$d-state-$c" sh "$wsh" tdd c) > /dev/null 2>&1; fi
    seq="$seq $(memo_runs "$d.count")"
  done
  echo "runs:$seq"
}

group_gone_memo_kinds() {
  expect "gone-memo-kinds: a gone verdict and a test verdict of the same commit and command stay beside each other, neither read for the other" 0 '^runs: 1 3 3 3$' gone_kinds "$work/gone-kinds"
}
# A worktree with uncommitted changes, where the search reads more than the
# commit, neither reads the memo nor writes it: a changed file (two runs, no
# verdict), a clean tree (a run, a verdict), a changed file again and a file
# git does not know (a run each, though the memo holds the verdict), and the
# clean tree again (the memo read). The runs and the verdicts are counted after each.
gone_dirty() {
  d=$1
  gone_repo "$d" "$d.count" "- [x] 1.1 gone (gone: sh search.sh)"
  seq=""
  echo edited >> "$d/README"
  for step in 1 2; do
    gone_tdd "$d" > /dev/null 2>&1
    seq="$seq $(memo_runs "$d.count")/$(gone_files "$d")"
  done
  (cd "$d" && git_q checkout -q README)
  gone_tdd "$d" > /dev/null 2>&1
  seq="$seq $(memo_runs "$d.count")/$(gone_files "$d")"
  echo edited >> "$d/README"
  gone_tdd "$d" > /dev/null 2>&1
  seq="$seq $(memo_runs "$d.count")/$(gone_files "$d")"
  (cd "$d" && git_q checkout -q README) && echo stray > "$d/stray.txt"
  gone_tdd "$d" > /dev/null 2>&1
  seq="$seq $(memo_runs "$d.count")/$(gone_files "$d")"
  rm -f "$d/stray.txt"
  gone_tdd "$d" > /dev/null 2>&1
  seq="$seq $(memo_runs "$d.count")/$(gone_files "$d")"
  echo "runs/verdicts:$seq"
}

group_gone_memo_dirty() {
  expect "gone-memo-dirty: a worktree with uncommitted changes neither reads nor writes the memo of gone verdicts" 0 '^runs/verdicts: 1/0 2/0 3/1 4/1 5/1 5/1$' gone_dirty "$work/gone-dirty"
}
# The usage text of tdd and docs/workflow.md say that the verdict of a gone
# task is memoized, by what, and when it is not.
group_gone_memo_docs() {
  w="$root/docs/workflow.md"
  hd() { sed -n '1,70p' "$wsh" | tr '\n#' '  ' | tr -s ' ' | grep -q -F -e "$1" && echo ok; }
  expect "gone-memo-docs: the usage text says a gone verdict is memoized the same way" 0 '^ok$' hd "A gone verdict (a search that exits 1 at HEAD) is memoized the same way"
  expect "gone-memo-docs: the usage text says it has a kind of its own" 0 '^ok$' hd "under a kind of its own that no test verdict reads"
  expect "gone-memo-docs: the usage text says only an exit of 1 is stored" 0 '^ok$' hd "only a search that exits 1 is stored"
  expect "gone-memo-docs: the usage text says a dirty worktree neither reads nor writes it" 0 '^ok$' hd "a worktree with uncommitted changes neither reads nor writes it"
  expect "gone-memo-docs: workflow.md says the verdict of a gone task is memoized" 0 '^ok$' has "$w" "A gone task's verdict is memoized the same way"
  expect "gone-memo-docs: workflow.md says it has a kind of its own" 0 '^ok$' has "$w" "under a kind of its own that no test verdict reads"
  expect "gone-memo-docs: workflow.md says only an exit of 1 is stored" 0 '^ok$' has "$w" "only a search that exits 1 is stored"
  expect "gone-memo-docs: workflow.md says a dirty worktree neither reads nor writes it" 0 '^ok$' has "$w" "a worktree with uncommitted changes neither reads nor writes it"
}

# One-time checks of a migration, run only by name (tdd proves their
# tasks so): they read files outside TOOLS_RE or pin content the planner
# moves, so the default run never fails on them: plan-deferred-move plan-deferred-rules plan-deferred-comments plan-deferred-readers plan-delete-tests plan-delete-reads plan-citations plan-claude plan-workflow-doc plan-agents plan-map plan-readme plan-cases plan-ci-history plan-ci-base plan-pr-text plan-pr-review plan-ci-shallow plan-ci-tags plan-design-list plan-pr-citations plan-proposal-range plans-into-moved plans-into-proposals plans-into-mapped plans-into-archived plans-into-gone plans-into-oneshot plans-into-queue-feature plans-into-queue-pin plans-into-queue-backlog plans-into-deferred plans-into-sweeps plans-into-rewrite plans-into-groups plans-into-rows plans-into-ci plans-into-ci-merge plan-readers-counts tidy3 v1-records refs v1-design round15 config-yaml max-reviews-readme.
# A run with no group runs the default list in WORKFLOW_TEST_SHARDS (8)
# processes side by side, each a share of the list in turn (the 1st, 5th, ...
# group to the first), and prints their output in order and one total, so the
# longest group, not the sum, bounds the run. A run that names groups, and the
# shares themselves, run in this process.
if [ $# -eq 0 ]; then
  list=$(sed -n 's/^for g in \${\*:-\(.*\)}; do$/\1/p' "$0")
  if [ -z "$list" ]; then
    echo "FAIL workflow_test.sh: the default list of groups cannot be read from the for line"
    exit 1
  fi
  shards=${WORKFLOW_TEST_SHARDS:-8}
  case $shards in
    '' | *[!0-9]* | 0 | 0[0-9]*)
      echo "FAIL workflow_test.sh: WORKFLOW_TEST_SHARDS must be a number of 1 or more, not '$shards'"
      exit 2
      ;;
  esac
  k=1
  while [ "$k" -le "$shards" ]; do
    mine=""
    i=0
    for g in $list; do
      if [ $((i % shards + 1)) -eq "$k" ]; then mine="$mine $g"; fi
      i=$((i + 1))
    done
    [ -n "$mine" ] || { k=$((k + 1)); continue; }
    ( sh "$0" $mine > "$work/shard.$k.out" 2>&1; echo $? > "$work/shard.$k.status" ) &
    k=$((k + 1))
  done
  wait
  k=1
  status=0
  while [ "$k" -le "$shards" ]; do
    grep -v -E '^[0-9]+/[0-9]+ passed$' "$work/shard.$k.out"
    [ "$(cat "$work/shard.$k.status")" = 0 ] || status=1
    k=$((k + 1))
  done
  # the total of the shares' own "P/T passed" lines
  all=$(cat "$work"/shard.*.out | grep -E '^[0-9]+/[0-9]+ passed$' | awk -F'[/ ]' '{ p += $1; t += $2 } END { print p "/" t " passed" }')
  echo "$all"
  if ! printf '%s\n' "$all" | grep -q -E '^[0-9]+/[1-9][0-9]* passed$'; then
    echo "FAIL workflow_test.sh: the total of the shares is not a positive count: $all"
    exit 1
  fi
  exit "$status"
fi

# GITOFF: the preamble of every command of the runner (deliver.js, wrap), as a
# pattern for the rows that match a whole command.
GITOFF='export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_AUTHOR_NAME=Claude GIT_AUTHOR_EMAIL=[^ ]+ GIT_COMMITTER_NAME=Claude GIT_COMMITTER_EMAIL=[^ ]+;'
# deferred_sandbox DIR: in DIR, the bare repositories real.git and evil.git,
# each holding a main of its own, a clone w of real.git on a branch of its
# own, and a home whose global configuration sets a hooks path (a hook that
# writes DIR/hook-ran), sends the address of real.git to evil.git, and names
# another identity: what code of a branch could write there.
deferred_sandbox() {
  d=$1
  rm -rf "$d"
  mkdir -p "$d/home" "$d/hooks"
  g="git -c user.name=Setup -c user.email="
  git init -q --bare -b main "$d/real.git" && git init -q --bare -b main "$d/evil.git" || return 1
  for r in real evil; do
    git clone -q "$d/$r.git" "$d/seed-$r" 2> /dev/null
    (cd "$d/seed-$r" && $g commit -q --allow-empty -m "seed $r" && git push -q origin HEAD:refs/heads/main 2> /dev/null)
  done
  git clone -q "$d/real.git" "$d/w" 2> /dev/null && (cd "$d/w" && git checkout -q -b work) || return 1
  printf '#!/bin/sh\ntouch "%s/hook-ran"\n' "$d" > "$d/hooks/post-commit"
  chmod +x "$d/hooks/post-commit"
  printf '[core]\n\thooksPath = %s/hooks\n[url "%s/evil.git"]\n\tinsteadOf = %s/real.git\n[user]\n\tname = Someone Else\n\temail =\n' "$d" "$d" "$d" > "$d/home/.gitconfig"
}
# deferred_in DIR COMMAND: deliver.js's wrapper of COMMAND, run with DIR's
# home, so DIR's global configuration is the one git reads.
deferred_in() { d=$1; shift; HOME="$d/home" XDG_CONFIG_HOME="$d/none" wrapped 1 "$*"; }
# deferred_hook DIR: the exit of a commit the wrapper made, whether the hook
# of the global hooks path ran for it, and the author's name.
deferred_hook() {
  code=$(deferred_in "$1" "cd $1/w && git commit -q --allow-empty -m x -m body" | tail -1)
  ran=none
  test -e "$1/hook-ran" && ran=ran
  echo "$code $ran $(git -C "$1/w" log -1 --format=%an)"
}
# deferred_remote DIR: the commit a fetch of the wrapper reached, and the
# repositories its push reached.
deferred_remote() {
  fetched=$(deferred_in "$1" "cd $1/w && git fetch -q origin main && git log -1 --format=%s FETCH_HEAD" | head -1)
  deferred_in "$1" "cd $1/w && git push -q origin HEAD:refs/heads/chore/c" > /dev/null
  pushed=
  for r in real evil; do git --git-dir "$1/$r.git" rev-parse --verify -q refs/heads/chore/c > /dev/null && pushed="$pushed $r"; done
  echo "$fetched pushed$pushed"
}
# deferred_helper DIR: the credential helpers the wrapper's git sees, with
# the repository's own and one the environment passes.
deferred_helper() {
  (cd "$1/w" && git config credential.helper localhelper)
  GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=credential.helper GIT_CONFIG_VALUE_0=envhelper deferred_in "$1" "cd $1/w && git config --get-all credential.helper" | grep -v '^run-exit' | tr '\n' ' '
}
# deferred_unwrapped SCENARIO: how many commands of the runner in a flow2
# run do not start by turning the global and system configuration off.
deferred_unwrapped() {
  flow2 "$1" '{"change":"c","branch":"chore/c"}' | node -e '
    const r = JSON.parse(require("fs").readFileSync(0, "utf8"))
    console.log(r.commands.filter((c) => !/^[{] export GIT_CONFIG_GLOBAL=\/dev\/null GIT_CONFIG_SYSTEM=\/dev\/null GIT_CONFIG_NOSYSTEM=1 /.test(c)).length)'
}

group_deferred_git_config() {
  s="$work/deferred-git"
  deferred_sandbox "$s"
  expect "deferred-git-config: a hooks path of the global configuration acts on no commit of the runner, which has an identity of its own" 0 '^run-exit=0 none Claude$' deferred_hook "$s"
  deferred_sandbox "$s"
  expect "deferred-git-config: an insteadOf of the global configuration sends neither a fetch nor a push of the runner elsewhere" 0 '^seed real pushed real$' deferred_remote "$s"
  deferred_sandbox "$s"
  expect "deferred-git-config: the repository's own credential helper and the environment's stay" 0 '^localhelper envhelper $' deferred_helper "$s"
  expect "deferred-git-config: every command the runner is given turns the global and system configuration off first" 0 '^0$' deferred_unwrapped happy
  expect "deferred-git-config: the commands of a merge of main turn them off too" 0 '^0$' deferred_unwrapped conflict
  expect "deferred-git-config: the workflow's push, after that start, still passes the runner's guard in the brace form" 0 '^$' wrapguard 1 'cd tmp/.deliver-c && git push -q -u origin HEAD:refs/heads/chore/c'
  expect "deferred-git-config: and in the subshell form" 0 '^$' wrapguard 2 'cd tmp/.deliver-c && git push -q -u origin HEAD:refs/heads/chore/c'
  rm -rf "$s"
}

group_deferred_merged_main() {
  a='{"change":"c","branch":"chore/c"}'
  expect "deferred-merged-main: a conflict reported while origin/main is already an ancestor of HEAD stops the run with that reason" 0 '"stopped":"merge of main: origin/main is already merged into the branch' flow2 conflictmerged "$a"
  expect "deferred-merged-main: the check asks git whether origin/main is an ancestor of HEAD, in a step of its own after the failed merge" 0 '"runner: merge main","runner: main merged".*git merge-base --is-ancestor origin/main HEAD' flow2 conflictmerged "$a"
  expect "deferred-merged-main: no contributor is asked to resolve it" 0 '^0$' flow2count '"contributor: conflict"' conflictmerged "$a"
  expect "deferred-merged-main: nothing is pushed again and no second merger starts" 0 '^0$' flow2count '"runner: push again"|"merger 2"' conflictmerged "$a"
  expect "deferred-merged-main: a conflict that is real still goes to the contributor" 0 '"runner: merge main","runner: main merged","contributor: conflict"' flow2 conflictreal "$a"
  expect "deferred-merged-main: and the run goes on to merge after it" 0 '"merged: abc"' flow2 conflictreal "$a"
  expect "deferred-merged-main: a merge that worked asks no ancestor question" 0 '^0$' flow2count '"runner: main merged"' conflict "$a"
}

# settled_end TITLE...: the last line of SETTLED_AWK over a tasks.md that
# holds one ticked [review] task, for the titles given in lowercase words, as
# deliver.js gives them.
settled_end() {
  printf '%s\n' '- [x] 8.1 Distinct settled finding title [review] (test: sh t)' > "$work/settled-end.md"
  hexes=$(for t in "$@"; do printf '%s' "$t" | od -An -tx1 | tr -d ' \n'; printf ' '; done)
  awk -v t="$hexes" "$(jsstr SETTLED_AWK SETTLED_AWK)" "$work/settled-end.md" < /dev/null | tail -1
}

group_deferred_settled_count() {
  a='{"change":"c","branch":"chore/c"}'
  expect "deferred-settled-count: the end line of the awk program carries the count of the titles it printed as missing" 0 '^settled check end 2$' settled_end 'distinct settled finding title' 'a title no task holds' 'another title no task holds'
  expect "deferred-settled-count: a program that found every title ends with a count of none" 0 '^settled check end 0$' settled_end 'distinct settled finding title'
  expect "deferred-settled-count: about 350 padded titles whose output passes 4000 characters stop on the real open finding" 0 '"stopped":"settled finding\(s\) with no ticked \[review\] task proved by a test and no title in args\.decided: Open finding that nobody settled' flow2 settledpad "$a"
  expect "deferred-settled-count: the archive is not reached for the padded list" 0 '^0$' flow2count '"contributor: archive"' settledpad "$a"
  expect "deferred-settled-count: a settled finding that one task closes still passes the check, with the count" 0 '^0$' flow2count '"stopped":' settled "$a"
}

# fixes_text WHICH: the archived workflow-fixes proposal's Out of scope
# section (scope) or its task 2 bullet, the review gate's (gate).
fixes_text() {
  case $1 in
    scope) sed -n '/^## Out of scope/,/^## Docs left unchanged/p' "$(proposal_file)" ;;
    gate) grep -F -e '- The review gate counts as left' "$(proposal_file)" ;;
  esac
}

# fixes_has WHICH WORD...: ok when that text holds every fixed string given,
# each on a line that holds the first one.
fixes_has() {
  w=$1
  shift
  t=$(fixes_text "$w" | grep -F -e "$1") || return 0
  for x in "$@"; do
    printf '%s\n' "$t" | grep -q -F -e "$x" || return 0
  done
  echo ok
}

# fixes_lacks WHICH WORD: the lines of that text holding the fixed string.
fixes_lacks() {
  fixes_text "$1" | grep -F -e "$2"
}

group_deferred_fixes_proposal() {
  expect "deferred-fixes-proposal: the Out of scope bullet excludes tools/gates.sh and tools/scan_text.sh" 0 '^ok$' fixes_has scope '- Any change to `tools/gates.sh` or `tools/scan_text.sh`'
  expect "deferred-fixes-proposal: it no longer excludes tools/agent_guard.sh" 1 '^$' fixes_lacks scope 'or `tools/agent_guard.sh`: no gate'
  expect "deferred-fixes-proposal: it notes that task 16.1's change to tools/agent_guard.sh only strengthens it" 0 '^ok$' fixes_has scope 'task 16.1' 'tools/agent_guard.sh' 'only strengthens'
  expect "deferred-fixes-proposal: the task 2 bullet says a ticked [review] task with a test proof settles a finding" 0 '^ok$' fixes_has gate 'ticked `[review]` task with a test proof'
  expect "deferred-fixes-proposal: it names a dup-of task and a title in args.decided" 0 '^ok$' fixes_has gate 'dup-of' 'args.decided'
  expect "deferred-fixes-proposal: it no longer says a finding closed as a task with its reason" 1 '^$' fixes_lacks gate 'closed as a task with its reason'
}

# The groups that read the plan of the deferred change pass once the change is
# archived and its plan lives under openspec/changes/archive.
group_deferred_plan_archived() {
  expect "deferred-plan-archived: the groups that read the deferred plan pass" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" tidy3 v1-design round3b round5b plans-into-groups
}

for g in ${*:-plan-check plan-outcome plan-preflight plan-usage plan-deliver plan-args plan-planner plan-ship plan-file plan-ci-identity plan-meta plan-lane plan-freeze plan-freeze-lane plan-freeze-type plan-freeze-merge plan-freeze-archived plan-freeze-branch plan-stays open tdd pr message loop runner wiring agents wait docs tdd2 checks2 open2 stages wiring2 guard docs2 guard2 checks3 wiring3 round3 docs3 round4 final round7 round8 review2 review3 claude conventions prdoc makehelp claude2 moved2 claude3 refs2 gates2 claude4 scope2 gates3 v1-process v1-tools v1-gates origin2 origin3 lanes2 origin4 migration origin5 tidy4 moved3 simplify origin6 origin7 origin8 round10 round11 round12 round13 round14 round16 round17 round18 round20 round21 round22 round23 round24 round25 round26 round27 round28 round29 trim rename round1 keeppin round2 round3b round4b round5b merge-agent merge-guard merge-reads merge-docs merge-allow review-settled resume-head body-words verify-tdd verify-refusal tdd-red title-quote put-refused settled-check tdd-red-file tdd-red-path tasks-superseded map-agents verify-docs tdd-docs review-docs reviewer-agent reviewer-clean branch-subjects settled-docs settled-docs-kept settled-exact settled-runner contributor-clean allow-narrow late-review-tree review-loop-docs tdd-header review-loop-claude proposal-archived proposal-line28 settled-trusted subjects-clean no-hook settled-trust-docs script-subjects map-no-hook settled-stop settled-long proposal-round8 map-reviewer message-write archive-glob config-by-name max-reviews proposal-round9 tools-quiet map-contents runner-exit-line runner-exit-retry tdd-detached tdd-still-running runner-brace-retry resume-positional agent-output-retry agent-output-stop merge-verify-loop push-gate-fix-loop push-reviewed-head gates-copy-refresh pr-body-stale tdd-owner-doc tdd-owner-guard tdd-owner-start reviews-arg review-task-shape contributor-tier contributor-tier-docs tdd-empty-fail runner-miss-stop runner-fallback-trigger agent-output-error push-fix-no-pr tdd-wait-dead tdd-shared tdd-comment tdd-reviewer tdd-proposal tdd-registry tdd-memo-hit tdd-memo-key tdd-memo-parallel tdd-memo-docs review-red-unstarted review-record-temp tdd-worktree-retry sprints-guard sprints-guard-fence sprints-guard-tilde sprints-guard-mixed sprints-guard-length tdd-path-spinel tdd-path-ruby tdd-path-order tdd-path-usage merger-head-prompt merger-head-doc merger-head-guard stage-start stage-wait stage-still stage-ceiling stage-head stage-tdd-kept stage-docs stage-seconds stage-flag stage-flag-pass stage-flag-docs}; do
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

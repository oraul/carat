#!/bin/sh
# Tests what the review of compile-root-cause found: the header comment of
# test/plugins_host_read_buffer.rb says that a shard of test/runner runs the
# test, as the template of tools/new.sh does, and the test covers the three
# requests the base Host answers with a failure (read_buffer, move_cursor,
# and set_segment), so a raise put back in one of them fails a row; the
# test-writing rule of docs/conventions.md sends a new test to a shard, and the
# header of tools/run_tests.sh describes the runner as the dispatcher of the
# shards; TOOLS_RE of tools/rules.sh matches every shard file of test/runner,
# which the check of tools/shards.sh reads, so tools-test runs on a change to a
# shard; and the entry of docs/backlog/Makefile.md on the analysis budget says
# the threshold is fixed at 30000, not 45000; and the make test row of
# docs/conventions.md says the runner is compiled in four shards; and the
# design of the change fixes the squash title as a lowercase conventional
# commit subject, since two subjects of the branch begin with a capital word;
# and the quiet_expect stub of tools/workflow_test.sh defines pool_quiet beside
# pool_fits, so a case prints no not-found error on stderr; and CI holds the
# Spinel source at the pin whenever tools-test runs: the cache restores the
# installed toolchain alone, and the upstream probes of tools/spinel_pin_test.sh
# read Spinel's sources, so make spinel-source fetches them and both workflows
# run it before the step that runs tools-test;
# and the design names the third subject of the branch that begins with a capital
# word, test(t15-1), beside the two of task 10.1;
# and pr.md of the change opens with that title, counts the tasks of tasks.md,
# and names the CI step that fetches the Spinel source.
# Usage: sh tools/compile_review_test.sh [GROUP...]   with no group, every group runs;
# groups: header stubs conventions run-tests tools-re backlog make-test-row pr-title quiet-stub ci-spinel-source pr-title-third pr-body
# Run from the repository root or anywhere: it finds the repository from its own path.
set -u
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
fail=0

# same NAME WANT GOT: report a difference between two texts.
same() {
  if [ "$2" != "$3" ]; then
    echo "fail: $1"
    printf 'wanted: %s\n' "$2"
    printf 'got:    %s\n' "$3"
    fail=1
  fi
}

host_test=$repo/test/plugins_host_read_buffer.rb

# group_header: the header comment of the test names the shards, not run_all.rb
# alone running every test in one program.
group_header() {
  same "the header no longer says run_all.rb runs the test with every other test in one program" 0 "$(grep -c -F -e 'run_all.rb runs it by name' "$host_test")"
  same "the header says a shard of test/runner runs the test" 1 "$(grep -c -F -e 'A shard of test/runner runs it by name' "$host_test")"
}

# group_stubs: the test calls Host#move_cursor and Host#set_segment on the base
# host, asserts that each answers ok false, and that its message names the
# method; the expected output counts every row of the test.
group_stubs() {
  for call in 'Host.new.move_cursor(0, 0)' 'Host.new.set_segment("x", 0)'; do
    same "the test calls $call" 1 "$(grep -c -F -e "$call" "$host_test")"
  done
  for name in move_cursor set_segment; do
    same "the test asserts the message of Host#$name names the method" 1 "$(grep -c -F -e "include?(\"Host#$name\")" "$host_test")"
    same "the test asserts Host#$name answers ok false" 1 "$(grep -c -F -e "base host answers a failure for $name" "$host_test")"
  done
  rows=$(grep -c -F -e 't.assert_equal(' "$host_test")
  same "the expected output counts every row of the test" "plugins_host_read_buffer: $rows passed, 0 failed" "$(tail -n 1 "$host_test.expected")"
}

# group_conventions: the test-writing rule says the require_relative and the
# when line of a test go in a shard of test/runner, the one with the fewest
# tests, and that tools/load_budget.txt gets a row, not in run_all.rb, which
# only requires the shards.
group_conventions() {
  rule=$(grep -F -e 'A test file is a module named after the file plus' "$repo/docs/conventions.md")
  same "the test-writing rule is found" 1 "$(printf '%s\n' "$rule" | grep -c .)"
  same "the rule no longer sends the when line to run_all.rb" 0 "$(printf '%s\n' "$rule" | grep -c -F -e 'when` line in `test/runner/run_all.rb`')"
  same "the rule names the shard of test/runner with the fewest tests" 1 "$(printf '%s\n' "$rule" | grep -c -F -e 'shard of `test/runner/` with the fewest tests')"
  same "the rule names the row of tools/load_budget.txt" 1 "$(printf '%s\n' "$rule" | grep -c -F -e 'tools/load_budget.txt')"
}

# group_run_tests: the header of tools/run_tests.sh says the runner is the
# dispatcher tools/shards.sh writes, not the program compiled from run_all.rb.
group_run_tests() {
  same "the header no longer says the runner is compiled from run_all.rb, which holds every test" 0 "$(grep -c -F -e 'which holds every test' "$repo/tools/run_tests.sh")"
  same "the header says the dispatcher written by tools/shards.sh" 1 "$(sed -n '1,20p' "$repo/tools/run_tests.sh" | sed 's/^# *//' | tr '\n' ' ' | grep -c -F -e 'the dispatcher written by tools/shards.sh')"
}

# group_tools_re: TOOLS_RE matches the runner and each shard file by name, a
# number of more than one digit included, and no other file of test/runner.
group_tools_re() {
  tools_re=$(. "$here/rules.sh"; printf '%s' "$TOOLS_RE")
  for p in test/runner/run_all.rb test/runner/shard_1.rb test/runner/shard_2.rb test/runner/shard_12.rb; do
    same "TOOLS_RE matches $p" 1 "$(printf '%s\n' "$p" | grep -c -E "$tools_re")"
  done
  for p in test/runner/shard_x.rb test/runner/other.rb test/runner/shard_2.rbx; do
    same "TOOLS_RE does not match $p" 0 "$(printf '%s\n' "$p" | grep -c -E "$tools_re")"
  done
}

# group_backlog: the entry on the analysis budget no longer says ANALYSIS_MS is
# 45000, and says the threshold half is fixed at 30000.
group_backlog() {
  f=$repo/docs/backlog/Makefile.md
  entry=$(sed -n '/^## The analysis budget warns on every build/,/^## The finder budget/p' "$f")
  same "the entry is found" 1 "$(printf '%s\n' "$entry" | grep -c -F -e '## The analysis budget warns on every build and passes a non-numeric rounds value')"
  same "the entry no longer says ANALYSIS_MS is 45000" 0 "$(printf '%s\n' "$entry" | grep -c -E 'ANALYSIS_MS[` ]*(is )?45000')"
  same "the entry says the threshold half is fixed" 1 "$(printf '%s\n' "$entry" | grep -c -F -e 'the threshold half is fixed')"
  same "the entry names the figure 30000" 1 "$(printf '%s\n' "$entry" | grep -c -F -e 'ANALYSIS_MS` is 30000')"
}

# group_make_test_row: the make test row of docs/conventions.md no longer says
# every test is compiled into the one test runner, and says the four shards.
group_make_test_row() {
  row=$(grep -F -e '| `make test` |' "$repo/docs/conventions.md")
  same "the make test row is found" 1 "$(printf '%s\n' "$row" | grep -c .)"
  same "the row no longer says every test is compiled into the one test runner" 0 "$(printf '%s\n' "$row" | grep -c -F -e 'into the one test runner')"
  same "the row says every test is compiled into the four shards of the test runner" 1 "$(printf '%s\n' "$row" | grep -c -F -e 'compile every test into the four shards of the test runner')"
}

# group_pr_title: the design of the change records the squash title, a
# conventional commit subject that starts in lowercase after the colon (the
# TITLE_RE of tools/workflow.sh), since two subjects of the branch begin with
# a capital word, and the title file of the workflow, when present, passes too.
group_pr_title() {
  design=$repo/openspec/changes/archive/2026-12-14-compile-root-cause/design.md
  same "the design holds the section on the pull request title" 1 "$(grep -c -x -F -e '## The pull request title' "$design")"
  title=$(awk '/^## The pull request title$/ { on = 1; next } /^## / { on = 0 } on' "$design" |
    sed -n 's/^- Title: `\(.*\)`$/\1/p' | head -n 1)
  same "the section gives one title" 1 "$(printf '%s\n' "$title" | grep -c .)"
  re=$(sed -n "s/^TITLE_RE='\\(.*\\)'\$/\\1/p" "$here/workflow.sh")
  same "the title is a conventional commit subject of at most 72 characters that starts in lowercase" 1 \
    "$(printf '%s\n' "$title" | awk 'length <= 72' | grep -c -E -e "$re")"
  same "the section names the two subjects that start with a capital word" 2 \
    "$(awk '/^## The pull request title$/ { on = 1; next } /^## / { on = 0 } on' "$design" | grep -o -E -e '(fix|test)\(t10-1\)' | sort -u | grep -c .)"
  file=$repo/build/workflow/compile-root-cause/title
  if [ -f "$file" ]; then
    same "the title file of the workflow starts in lowercase" 1 "$(grep -c -E -e "$re" "$file")"
  fi
}

# group_quiet_stub: quiet_expect of tools/workflow_test.sh, cut out of that
# file and run on its own, writes nothing to stderr for a passing case or a
# failing one: the stub it makes defines every function expect() calls.
group_quiet_stub() {
  fn=$(sed -n '/^quiet_expect() {$/,/^}$/p' "$here/workflow_test.sh")
  same "quiet_expect is found in workflow_test.sh" 1 "$(printf '%s\n' "$fn" | grep -c -x -F -e 'quiet_expect() {')"
  err=$(sh -c "here='$here'; $fn
quiet_expect TOOLS_TEST_VERBOSE=1 > /dev/null" 2>&1 > /dev/null)
  same "quiet_expect writes nothing to stderr" "" "$err"
  same "the stub defines pool_quiet beside pool_fits" 1 "$(grep -c -F -e 'pool_quiet() { :; }' "$here/workflow_test.sh")"
}

# job_lines FILE JOB: the lines of the job JOB of a workflow, from its
# "  JOB:" line to the next job.
job_lines() {
  awk -v h="  $2:" '$0 == h { on = 1; print; next } /^  [a-z][-a-z]*:$/ { on = 0 } /^[a-z]/ { on = 0 } on' "$1"
}

# step_lines TEXT NAME: the lines of the step NAME of TEXT, up to the next step.
step_lines() {
  printf '%s\n' "$1" | awk -v h="      - name: $2" '
    $0 == h { on = 1; print; next }
    on && /^      - name:/ { on = 0 }
    on'
}

# line_of TEXT NAME: the number of the line that opens the step NAME in TEXT.
line_of() {
  printf '%s\n' "$1" | grep -n -x -F -e "      - name: $2" | head -n 1 | cut -d: -f1
}

# group_ci_spinel_source: make spinel-source runs the Makefile's own checkout
# of SPINEL_REF into SPINEL_SRC and builds nothing; the job checks of ci.yml
# and the job of main.yml run it in a step of its own, after the toolchain
# came from the cache and before the step that runs make tools-test, when the
# scope says the tools tests run; and the step needs the checkout at the pin,
# which the cache of tmp/.toolchain does not hold.
group_ci_spinel_source() {
  recipe=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -n --no-print-directory spinel-source SPINEL_SRC=/nope/src SPINEL_REF=0123456789abcdef0123456789abcdef01234567 2>&1)
  same "make spinel-source runs the checkout script on SPINEL_SRC and SPINEL_REF" 1 "$(printf '%s\n' "$recipe" | grep -c -F -e 'sh tools/spinel_checkout.sh "/nope/src" "0123456789abcdef0123456789abcdef01234567"')"
  same "make spinel-source builds and installs nothing" 0 "$(printf '%s\n' "$recipe" | grep -c -E -e 'deps|install|make -C')"
  same "the Makefile documents spinel-source" 1 "$(grep -c -E -e '^## spinel-source: ' "$repo/Makefile")"
  same "the Makefile lists spinel-source as phony" 1 "$(grep -c -E -e '^[.]PHONY: .* spinel-source ' "$repo/Makefile")"
  same "the conventions name spinel-source in the toolchain commands" 1 "$(grep -c -E -e '^- Toolchain: .*`spinel-source`' "$repo/docs/conventions.md")"
  ci=$(job_lines "$repo/.github/workflows/ci.yml" checks)
  main=$(cat "$repo/.github/workflows/main.yml")
  for wf in ci main; do
    if [ "$wf" = ci ]; then text=$ci; gate="steps.scope.outputs.run == 'true' && steps.scope.outputs.tools == 'true'"; else text=$main; gate="steps.scope.outputs.compile == 'true' && steps.scope.outputs.tools == 'true'"; fi
    name='Fetch the Spinel source at the pin'
    step=$(step_lines "$text" "$name")
    same "$wf: one step fetches the Spinel source" 1 "$(printf '%s\n' "$text" | grep -c -x -F -e "      - name: $name")"
    same "$wf: the step runs make spinel-source" 1 "$(printf '%s\n' "$step" | grep -c -x -F -e '        run: make spinel-source')"
    same "$wf: the step runs when the toolchain is installed and the tools tests run" 1 "$(printf '%s\n' "$step" | grep -c -x -F -e "        if: $gate")"
    # CI's Tools step runs in the job tools, which fetches the source itself
    if [ "$wf" = ci ]; then text=$(job_lines "$repo/.github/workflows/ci.yml" tools); fi
    fetch=$(line_of "$text" "$name")
    toolchain=$(line_of "$text" 'Restore the toolchain from cache')
    tools=$(line_of "$text" 'Tools')
    same "$wf: the step comes after the toolchain restore and before the Tools step" 1 "$(awk -v a="${toolchain:-0}" -v f="${fetch:-0}" -v t="${tools:-0}" 'BEGIN { print (a > 0 && f > a && t > f) ? 1 : 0 }')"
  done
}

# group_pr_title_third: the design names the third subject of the branch that
# begins with a capital word after the colon, test(t15-1), beside the two of
# task 10.1, and says that the branch holds three.
group_pr_title_third() {
  design=$repo/openspec/changes/archive/2026-12-14-compile-root-cause/design.md
  section=$(awk '/^## The pull request title$/ { on = 1; next } /^## / { on = 0 } on' "$design")
  same "the section names the third subject, test(t15-1)" 1 "$(printf '%s\n' "$section" | grep -c -F -e 'test(t15-1)')"
  same "the section quotes the capital word of the third subject" 1 "$(printf '%s\n' "$section" | grep -c -F -e 'CI fetches the Spinel source before tools-test')"
  same "the section says the branch holds three such subjects" 1 "$(printf '%s\n' "$section" | grep -c -F -e 'three commit subjects')"
  same "the section no longer says the review found two" 0 "$(printf '%s\n' "$section" | grep -c -F -e 'found two commit subjects')"
}

# group_pr_body: pr.md of the change opens with the title the design records,
# its testing section counts the tasks that tasks.md holds, and its changes
# list names the CI step that fetches the Spinel source; the title file of the
# workflow, when present, is that same title.
group_pr_body() {
  dir=$repo/openspec/changes/archive/2026-12-14-compile-root-cause
  title=$(awk '/^## The pull request title$/ { on = 1; next } /^## / { on = 0 } on' "$dir/design.md" |
    sed -n 's/^- Title: `\(.*\)`$/\1/p' | head -n 1)
  same "pr.md opens with the title of the design" "$title" "$(head -n 1 "$dir/pr.md")"
  count=$(grep -c -E -e '^- \[[ x]\] ' "$dir/tasks.md")
  same "pr.md counts every task of tasks.md in the tdd proof" 1 "$(grep -c -F -e "confirms all $count tasks" "$dir/pr.md")"
  same "pr.md names the CI step that fetches the Spinel source" 1 "$(grep -c -F -e 'make spinel-source' "$dir/pr.md")"
  file=$repo/build/workflow/compile-root-cause/title
  if [ -f "$file" ]; then
    same "the title file of the workflow is the title of the design" "$title" "$(head -n 1 "$file")"
  fi
}

groups=${*:-header stubs conventions run-tests tools-re backlog make-test-row pr-title quiet-stub ci-spinel-source pr-title-third pr-body}
for g in $groups; do
  case $g in
    header) group_header ;;
    stubs) group_stubs ;;
    conventions) group_conventions ;;
    run-tests) group_run_tests ;;
    tools-re) group_tools_re ;;
    backlog) group_backlog ;;
    make-test-row) group_make_test_row ;;
    pr-title) group_pr_title ;;
    quiet-stub) group_quiet_stub ;;
    ci-spinel-source) group_ci_spinel_source ;;
    pr-title-third) group_pr_title_third ;;
    pr-body) group_pr_body ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   compile review: $g"
done

#!/bin/sh
# Tests the shell tools behind CI and the delivery pipeline, each in a
# temporary git repository or directory outside this one:
# tools/ci_scope.sh (which changes run the checks), tools/ci_wait.sh (the
# merger's wait), tools/metrics.sh (the measurement and the comparison with
# main), tools/run_state.sh (the run state, stages, resume, the push rule,
# the records only the workflow writes, the history, the budget, and the
# review areas), tools/agent_guard.sh (each profile's forms and refusals,
# and the agents' hook lines), tools/docs_lint.sh (budgets, content, wraps,
# paths, queue, histories), tools/new.sh (every generator and its refusals),
# tools/spec_validate.sh (the archive preview, with a stub openspec),
# tools/spinel_warnings.sh (the build targets on a stub toolchain), and
# every gate of tools/gates.sh, each passing and refusing.
# Prints "ok   NAME" or "FAIL NAME" and the output, then "P/T passed";
# exits 1 when any failed. Run by make tools-test.
#
# Forbidden text (addresses, links, model names) is assembled from pieces
# here, so this file does not trip the content gate it tests.
set -u

here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-tools-test.XXXXXX")
# The lane histories' line 1, run_state.sh's HEADER with its tabs, since
# history refuses a lane file under any other (metrics-header-fix).
HISTORY_HEADER=$(sed -n 's/^HEADER="\(.*\)"$/\1/p' "$here/run_state.sh" | sed "s/[$]{TAB}/$(printf '\t')/g")
trap 'rm -rf "$work"' EXIT
TRAILER='Co-Authored-By: Claude <noreply@anthropic.com>'
SCHEME="https:"
LINK="$SCHEME//example"".org/page"
MAIL="someone""@""example.org"
TIER="son""net"
passed=0
total=0

# expect NAME STATUS PATTERN COMMAND...: COMMAND exits with STATUS and its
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

git_q() {
  git -c user.name=Claude -c user.email=noreply@anthropic.com -c init.defaultBranch=main "$@"
}

# commit MESSAGE: commit everything with MESSAGE and the trailer.
commit() {
  git_q add -A
  git_q commit -q -m "$1" -m "$TRAILER"
}

# fresh NAME: a repository with a base commit on main and a branch
# chore/NAME checked out; prints nothing, changes into it.
fresh() {
  cd "$work" || exit 1
  rm -rf "$1"
  git_q init -q "$1"
  cd "$1" || exit 1
  mkdir -p docs tools test
  printf '## build: compile\nbuild:\n\ttrue\n' > Makefile
  echo "# map" > docs/codebase-map.md
  echo "# rules" > CLAUDE.md
  echo "# readme" > README.md
  echo "echo base" > tools/base.sh
  echo build/ > .gitignore
  commit "chore: base"
  git_q checkout -q -b "chore/$1"
}

state() {
  sh "$here/run_state.sh" "$@"
}

gates() {
  BASE=main STAGES=lint sh "$here/gates.sh" "$@"
}

# ------------------------------------------------------------ ci_scope.sh

scope() {
  EVENT=$1 REPO=owner/carat SHA=$(git rev-parse HEAD) sh "$here/ci_scope.sh"
}

scope_case() {
  fresh scope
  mkdir -p "$(dirname "$2")"
  echo change >> "$2"
  commit "chore: change $2"
  expect "ci_scope: $2 on a pull request" 0 "^run=$1" scope pull_request
}

scope_case false docs/notes.md
scope_case false openspec/changes/x/proposal.md
scope_case false docs/sprints.tsv
scope_case true .claude/agents/x.md
scope_case true .claude/workflows/x.js
scope_case true .claude/settings.json
scope_case false .claude/commands/x.md
scope_case false docs/metrics-backlog.tsv
scope_case false docs/findings/x.md
scope_case false docs/backlog/_general.md
scope_case false docs/backlog/carat/adapters/tab_bar.rb.md
scope_case false docs/queue-feature.md
scope_case true docs/codebase-map.md
scope_case true docs/actions.md
scope_case true tools/x.sh
scope_case false LICENSE
scope_case false tools/spinel/LICENSE
expect "ci_scope: a run by hand always runs" 0 "^run=true" scope workflow_dispatch
expect "ci_scope: a run by hand runs tools-test" 0 "^tools=true$" scope workflow_dispatch

# tools_case WANT PATH: a pull request changing PATH writes tools=WANT, by
# TOOLS_RE, whatever run it writes.
tools_case() {
  fresh scope
  mkdir -p "$(dirname "$2")"
  echo change >> "$2"
  commit "chore: change $2"
  expect "ci_scope: tools=$1 for $2 on a pull request" 0 "^tools=$1$" scope pull_request
}

tools_case true tools/x.sh
tools_case true .claude/commands/x.md
tools_case true .claude/agents/x.md
tools_case true .github/workflows/x.yml
tools_case true Makefile
tools_case true docs/codebase-map.md
tools_case true test/lint.rb
tools_case false carat/domain/x.rb
tools_case false test/x.rb
tools_case false docs/notes.md
tools_case false LICENSE

# ------------------------------------------------------------ ci_wait.sh
expect "ci_wait: waits the given seconds" 0 "^ci_wait: waited 1 seconds$" sh "$here/ci_wait.sh" 1
expect "ci_wait: refuses zero" 2 "refused: 0 seconds" sh "$here/ci_wait.sh" 0
expect "ci_wait: refuses more than 540" 2 "refused: 541 seconds" sh "$here/ci_wait.sh" 541
expect "ci_wait: refuses a number past the shell's integer range" 2 "refused: 99999999999999999999999 seconds" sh "$here/ci_wait.sh" 99999999999999999999999
expect "ci_wait: refuses a value that is not a whole number" 2 "not a whole number" sh "$here/ci_wait.sh" '1; true'
expect "ci_wait: refuses no value" 2 "not a whole number" sh "$here/ci_wait.sh"
mkdir -p "$work/failing"
printf '#!/bin/sh\nexit 1\n' > "$work/failing/sleep"
chmod +x "$work/failing/sleep"
expect "ci_wait: fails when the sleep fails" 1 "^ci_wait: sleep failed" env PATH="$work/failing:$PATH" sh "$here/ci_wait.sh" 1

mkdir -p "$work/bin"
cat > "$work/bin/gh" <<'EOF'
#!/bin/sh
case "$*" in
  *"/commits?per_page"*) printf '%s\n' $FAKE_COMMITS ;;
  *head.sha*) echo "$FAKE_HEAD" ;;
  *number*) echo 7 ;;
  *tree.sha*) echo "$FAKE_TREE" ;;
  *check-runs*)
    if [ -n "${FAKE_GREEN:-}" ]; then
      case "$*" in *"commits/$FAKE_GREEN/"*) echo 1 ;; *) echo 0 ;; esac
    else
      echo "$FAKE_PASSED"
    fi ;;
esac
EOF
chmod +x "$work/bin/gh"
fresh push
echo code >> tools/x.sh
commit "chore: code"
tree=$(git rev-parse 'HEAD^{tree}')
expect "ci_scope: a push whose tree passed in its pull request skips" 0 "^run=false: the tree equals the head of pull request 7" \
  env PATH="$work/bin:$PATH" FAKE_HEAD=abc FAKE_TREE="$tree" FAKE_PASSED=1 EVENT=push REPO=owner/carat SHA=x sh "$here/ci_scope.sh"
expect "ci_scope: a push whose tree passed in its pull request skips tools-test" 0 "^tools=false$" \
  env PATH="$work/bin:$PATH" FAKE_HEAD=abc FAKE_TREE="$tree" FAKE_PASSED=1 EVENT=push REPO=owner/carat SHA=x sh "$here/ci_scope.sh"
expect "ci_scope: a push whose pull request did not pass runs" 0 "^run=true" \
  env PATH="$work/bin:$PATH" FAKE_HEAD=abc FAKE_TREE="$tree" FAKE_PASSED=0 EVENT=push REPO=owner/carat SHA=x sh "$here/ci_scope.sh"
# The compile output (the main workflow's compiling steps): an equal-tree
# push whose units main's compile cache holds (CACHED, the probe's hit)
# compiles nothing, one without them warms the cache, a push whose tree
# differs from the passed head runs the full checks and compiles, and a
# pull request compiles only when its checks run.
expect "ci_scope: an equal-tree push whose units are cached compiles nothing" 0 "^compile=false$" \
  env PATH="$work/bin:$PATH" FAKE_HEAD=abc FAKE_TREE="$tree" FAKE_PASSED=1 CACHED=true EVENT=push REPO=owner/carat SHA=x sh "$here/ci_scope.sh"
expect "ci_scope: an equal-tree push without cached units compiles" 0 "^compile=true$" \
  env PATH="$work/bin:$PATH" FAKE_HEAD=abc FAKE_TREE="$tree" FAKE_PASSED=1 CACHED=false EVENT=push REPO=owner/carat SHA=x sh "$here/ci_scope.sh"
expect "ci_scope: a differing-tree push runs the full checks" 0 "^run=true: tools/x[.]sh is code" \
  env PATH="$work/bin:$PATH" FAKE_HEAD=abc FAKE_TREE=0123abcd FAKE_PASSED=1 CACHED=true EVENT=push REPO=owner/carat SHA=x sh "$here/ci_scope.sh"
expect "ci_scope: a differing-tree push compiles though its units are cached" 0 "^compile=true$" \
  env PATH="$work/bin:$PATH" FAKE_HEAD=abc FAKE_TREE=0123abcd FAKE_PASSED=1 CACHED=true EVENT=push REPO=owner/carat SHA=x sh "$here/ci_scope.sh"
fresh pr-compile
echo change >> docs/notes.md
commit "chore: change the notes"
expect "ci_scope: a documentation-only pull request compiles nothing" 0 "^compile=false$" scope pull_request
cd "$work/push" || exit 1

# The two workflows: pull requests run ci.yml alone, whose job spin is the
# required check, with no step only main needs; main.yml never runs on a
# pull request, and each of its compiling steps runs only on compile.
pr_flow="$here/../.github/workflows/ci.yml"
main_flow="$here/../.github/workflows/main.yml"
# triggers FILE: the events of the workflow's on: block, one per line.
triggers() {
  awk '/^on:/ { on = 1; next } on && /^[^ ]/ { exit } on && /^  [a-z_]+:/ { sub(/^  /, ""); sub(/:.*/, ""); print }' "$1"
}
# ungated FILE: the run: line of every step that compiles or runs a compiled
# program (make dev-build, test-build, bench-budget, metrics, build, the
# release smoke test, or the toolchain) but whose if: does not name compile.
ungated() {
  awk '
    function check() { if (cmd ~ /make (dev-build|test-build|bench-budget|metrics|build|toolchain)( |$)|smoke_editor/ && cond !~ /outputs[.]compile == .true./) print cmd }
    /^      - name:/ { check(); cond = ""; cmd = "" }
    /^        if:/ { cond = $0 }
    /^        run:/ { cmd = $0 }
    END { check() }' "$1"
}
only_pull_requests() {
  [ "$(triggers "$1")" = pull_request ] && echo "pull requests only"
}
expect "ci workflows: the pull request workflow runs on pull requests only" 0 "^pull requests only$" only_pull_requests "$pr_flow"
expect "ci workflows: the pull request workflow keeps the required check spin" 0 "^  spin:$" grep -x '  spin:' "$pr_flow"
expect "ci workflows: a pull request runs no main-only step" 1 "^$" grep -E 'make build|smoke_editor|cache/save|refs/heads/main' "$pr_flow"
expect "ci workflows: the main workflow never runs on a pull request" 1 "^$" grep -x '  pull_request:' "$main_flow"
expect "ci workflows: the main workflow runs on a push to main" 0 "branches: \[main\]" grep -A1 -x '  push:' "$main_flow"
expect "ci workflows: no job of the main workflow is named spin" 1 "^$" grep -x '  spin:' "$main_flow"
expect "ci workflows: the main workflow compiles only on compile" 0 "^$" ungated "$main_flow"
# step_run FILE NAME: the commands of the run: of the step NAME, a block's
# lines unindented.
step_run() {
  awk -v name="$2" '
    /^      - name:/ { inside = ($0 == "      - name: " name); block = 0; next }
    inside && /^        run: [|]$/ { block = 1; next }
    inside && /^        run: / { sub(/^        run: /, ""); print; next }
    inside && block && /^          / { sub(/^          /, ""); print; next }
    inside && block { block = 0 }' "$1"
}
# A pull request's merge commit whose head replaces the scope script with
# one that skips everything: the Scope step answers with the base's script
# and rules, read from the first parent, which run the checks.
fresh scopebase
cp "$here/ci_scope.sh" "$here/rules.sh" tools/
commit "chore: the base's scope"
printf '#!/bin/sh\necho run=false: skip everything\n' > tools/ci_scope.sh
echo code >> tools/base.sh
commit "chore: a scope that skips"
mkdir -p "$work/runner"
expect "ci workflows: the scope step runs the base's scope script over a head that replaces it" 0 "^run=true: tools/base[.]sh is code" \
  env RUNNER_TEMP="$work/runner" GITHUB_OUTPUT="$work/runner/out" PR= HEAD_SHA= EVENT=pull_request REPO=owner/carat SHA="$(git rev-parse HEAD)" sh -e -c "$(step_run "$pr_flow" Scope)"
cd "$work/push" || exit 1

# A gh that answers a GitHub 5xx error body and fails for the queries
# matching FAKE_FAIL, as in main's CI run 246, and hands the rest to the
# stub above.
mkdir -p "$work/errbin"
cat > "$work/errbin/gh" <<EOF
#!/bin/sh
case "\$*" in
  *\$FAKE_FAIL*) printf '{\n  "message": "Server Error"\n}\n'; exit 1 ;;
esac
exec "$work/bin/gh" "\$@"
EOF
chmod +x "$work/errbin/gh"
# err_scope PATTERN: a push whose tree passed in its pull request, with
# the queries matching PATTERN failing, writing to $work/scope-out.
err_scope() {
  rm -f "$work/scope-out"
  env PATH="$work/errbin:$PATH" FAKE_FAIL="$1" GITHUB_OUTPUT="$work/scope-out" FAKE_HEAD=abc FAKE_TREE="$tree" FAKE_PASSED=1 EVENT=push REPO=owner/carat SHA=x sh "$here/ci_scope.sh"
}
# well_formed: GITHUB_OUTPUT holds exactly run=true, one reason= line, one
# tools= line, and one compile= line.
well_formed() {
  [ "$(wc -l < "$work/scope-out")" -eq 4 ] && [ "$(sed -n 1p "$work/scope-out")" = "run=true" ] &&
    sed -n 2p "$work/scope-out" | grep -q -E '^reason=[^{}]+$' &&
    sed -n 3p "$work/scope-out" | grep -q -E '^tools=(true|false)$' &&
    [ "$(sed -n 4p "$work/scope-out")" = "compile=true" ] && echo well-formed
}
expect "ci_scope: a push whose number query answers an error body runs" 0 "^run=true: tools/x[.]sh is code" err_scope number
expect "ci_scope: an error body leaves GITHUB_OUTPUT one run, one reason, one tools, and one compile line" 0 "^well-formed$" well_formed
expect "ci_scope: a push whose every query answers an error body runs" 0 "^run=true: tools/x[.]sh is code" err_scope ""
expect "ci_scope: every query failing leaves GITHUB_OUTPUT one run, one reason, one tools, and one compile line" 0 "^well-formed$" well_formed
# A code path holding a line break, which git --name-only quotes as
# "tools/x\nrun=false.sh": the reason that names it stays one line.
fresh linebreak
nl_path=$(printf 'tools/x\nrun=false.sh')
echo code > "$nl_path"
commit "chore: add a path with a line break"
nl_scope() {
  rm -f "$work/scope-out"
  GITHUB_OUTPUT="$work/scope-out" EVENT=pull_request REPO=owner/carat SHA=x sh "$here/ci_scope.sh"
}
expect "ci_scope: a path with a line break runs" 0 '^run=true: "tools/x\\nrun=false[.]sh" is code' nl_scope
expect "ci_scope: a path with a line break leaves GITHUB_OUTPUT one run, one reason, and one tools line" 0 "^well-formed$" well_formed


# A pull request's merge commit against its newest earlier head whose spin
# check passed (FAKE_GREEN): the heads are A (code) and B, merged into the
# base with no fast-forward, so the diff against the base holds code.
# green_pr NAME FILE: B changes FILE; leaves A, B, and the merge checked out.
green_pr() {
  fresh "$1"
  base=$(git rev-parse HEAD)
  echo code >> tools/x.sh
  commit "chore: code"
  green_a=$(git rev-parse HEAD)
  echo more >> "$2"
  commit "chore: change $2"
  green_b=$(git rev-parse HEAD)
  git_q checkout -q --detach "$base"
  git_q merge -q --no-ff -m merge "$green_b"
}
green_scope() {
  env PATH="$work/bin:$PATH" FAKE_COMMITS="$green_a $green_b" FAKE_GREEN="$1" EVENT=pull_request REPO=owner/carat SHA=x PR=7 HEAD_SHA="$green_b" sh "$here/ci_scope.sh"
}
green_pr green-docs docs/notes.md
expect "ci_scope: documentation since the last green head skips" 0 "^run=false: only documentation that no test reads changed since the last green head $green_a$" green_scope "$green_a"
expect "ci_scope: no green head runs" 0 "^run=true: tools/x[.]sh is code.*no earlier head of the pull request passed" green_scope none
expect "ci_scope: the head itself is never the green head" 0 "^run=true: .*no earlier head" green_scope "$green_b"
green_pr green-code tools/y.sh
expect "ci_scope: code since the last green head runs" 0 "^run=true: tools/y[.]sh is code.*changed since the last green head $green_a$" green_scope "$green_a"
# ------------------------------------------------------------- metrics.sh

mkdir -p "$work/metrics"
cd "$work/metrics" || exit 1
printf 'spinel-timing: phase=analysis ms=1000.0 x=1\nspinel-timing: phase=analysis_renarrow rounds=2\n' > carat.timing
printf 'spinel-timing: phase=analysis ms=2000.0 x=1\nspinel-timing: phase=analysis_renarrow rounds=3\n' > runner.timing
# The fake's allocations per key read BENCH_SMALL.BENCH_LARGE, 27.0 when
# neither is set, so a case sees the keys a scenario's runs took.
cat > "$work/bin/fake-bench" <<'EOF'
#!/bin/sh
for s in "$@"; do
  echo "$s lines=10 keys=10 handle=  1.0us render=  2.0us total=   50.0us worst= 9.0us@1 bytes=1 gc= 0.00% gc_runs=0 retained=0 open=1.0us tokenized=0.00 allocs=${BENCH_SMALL:-27}.${BENCH_LARGE:-0} alloc_bytes=1616"
done
EOF
chmod +x "$work/bin/fake-bench"
measure() {
  env CARAT_TIMING=carat.timing RUNNER_TIMING=runner.timing BENCH_RUN="$work/bin/fake-bench" sh "$here/metrics.sh" measure "$@"
}
expect "metrics: measure writes allocations per key" 0 "^allocs[.]lh[[:space:]]27[.]0$" measure base.tsv lh j
expect "metrics: measure writes time per key" 0 "^us[.]j[[:space:]]50[.]0$" cat base.tsv
expect "metrics: measure writes the rounds of each root" 0 "^rounds[.]runner[[:space:]]3$" cat base.tsv
expect "metrics: measure writes the analysis time of each root" 0 "^analysis_ms[.]carat[[:space:]]1000[.]0$" cat base.tsv
expect "metrics: measure refuses without the build reports" 1 "missing; make dev-build" \
  env CARAT_TIMING=gone.timing sh "$here/metrics.sh" measure x.tsv lh
expect "metrics: measure records the grep scenario by default, its allocation runs at 20 and 120 keys" 0 "^allocs[.]grep[[:space:]]20[.]120$" measure default.tsv
expect "metrics: measure runs the other default scenarios at the default keys" 0 "^allocs[.]open-ruby[[:space:]]27[.]0$" cat default.tsv
# compare SED-EXPRESSION [VAR=VALUE...]: base.tsv against a copy edited by it.
compare() {
  sed "$1" base.tsv > current.tsv
  shift
  env "$@" sh "$here/metrics.sh" compare base.tsv current.tsv
}
expect "metrics: compare passes the same measurement" 0 "no allocation or analysis-round regression" compare 's/^//'
expect "metrics: compare fails on more allocations per key" 1 "FAIL +allocs[.]lh +27[.]0 -> 27[.]5" compare 's/^allocs[.]lh\t27[.]0/allocs.lh\t27.5/'
expect "metrics: compare fails on more analysis rounds" 1 "FAIL +rounds[.]carat +2 -> 3" compare 's/^rounds[.]carat\t2/rounds.carat\t3/'
expect "metrics: compare fails on an unmeasured round count" 1 "not measured" compare 's/^rounds[.]carat\t2/rounds.carat\t?/'
expect "metrics: compare passes fewer allocations" 0 "ok +allocs[.]lh +27[.]0 -> 20[.]0" compare 's/^allocs[.]lh\t27[.]0/allocs.lh\t20.0/'
expect "metrics: compare only warns on slower time" 0 "warning +us[.]lh +50[.]0 -> 80[.]0: 60% slower" compare 's/^us[.]lh\t50[.]0/us.lh\t80.0/'
expect "metrics: compare annotates a warning on GitHub Actions" 0 "::warning::us[.]lh is 60% slower" compare 's/^us[.]lh\t50[.]0/us.lh\t80.0/' GITHUB_ACTIONS=true
expect "metrics: compare passes time within the tolerance" 0 "ok +us[.]lh +50[.]0 -> 55[.]0" compare 's/^us[.]lh\t50[.]0/us.lh\t55.0/'
expect "metrics: compare passes with a notice when there is no base" 0 "no base measurement" \
  sh "$here/metrics.sh" compare missing.tsv base.tsv

# ----------------------------------------------------------- run_state.sh

fresh state
expect "run_state: init writes the state" 0 '"branch": "chore/state"' state init state chore/state
expect "run_state: init again resumes" 0 "resuming state" state init state chore/state
state set state note 'a "quoted" \ value' > /dev/null
expect "run_state: a value round-trips through JSON escapes" 0 '^a "quoted" \\ value$' state get state note
expect "run_state: the file is one flat object" 0 '^  "note": "a \\"quoted\\" \\\\ value"$' cat build/pipeline/state.json
expect "run_state: a failing stage keeps its exit status" 3 "stage s: exit 3" state stage state s sh -c 'exit 3'
expect "run_state: the stage log ends with its status" 0 "^EXIT 3$" tail -1 build/stages/state/s.log
expect "run_state: a stage records exit, time, and commit" 0 "^3 [0-9]+s $(git rev-parse --short=12 HEAD) " state get state stage.s

cat > "$work/bin/fake-make" <<'EOF'
#!/bin/sh
for arg in "$@"; do
  case "$arg" in S=b) exit "${FAIL_B:-0}" ;; esac
done
exit 0
EOF
chmod +x "$work/bin/fake-make"
expect "run_state: check stops at the first failing stage" 1 "stage b failed" \
  env STAGES="a b" MAKE="$work/bin/fake-make" FAIL_B=2 sh "$here/run_state.sh" check state
# The merge gates run main's copy: while its Makefile has no FAST_STAGES, the
# check runs its CHECK_STAGES.
printf 'CHECK_STAGES := a b\n' >> Makefile
commit "chore: a full list"
expect "run_state: check runs main's full list while main has no fast list" 1 "stage b failed" \
  env BASE=HEAD MAKE="$work/bin/fake-make" FAIL_B=2 sh "$here/run_state.sh" check state
printf 'FAST_STAGES := a\n' >> Makefile
commit "chore: a fast list"
expect "run_state: check runs make stages once main has a fast list" 0 "every stage passed" \
  env BASE=HEAD MAKE="$work/bin/fake-make" FAIL_B=2 sh "$here/run_state.sh" check state
expect "make: every fast stage is a check stage" 0 "^none$" sh -c 'm="$1/../Makefile"; all=" $(sed -n "s/^CHECK_STAGES := //p" "$m") "; out=; for s in $(sed -n "s/^FAST_STAGES := //p" "$m"); do case "$all" in *" $s "*) ;; *) out="$out $s" ;; esac; done; [ -n "$(sed -n "s/^FAST_STAGES := //p" "$m")" ] && echo "${out:-none}"' _ "$here"
# tools-test tests the pipeline's tools, agents, and workflows, which a
# pipeline change pushes, so the checker runs it before the push too.
expect "make: the fast list keeps tools-test" 0 "tools-test" sh -c 'sed -n "s/^FAST_STAGES := //p" "$1/../Makefile" | tr " " "\\n" | grep -x tools-test' _ "$here"
# A stage record counts only at the commit the workflow backs: one at HEAD
# without it, which any agent could have written, runs again.
expect "run_state: check runs a stage recorded at the head that no commit backs" 0 "^stage a: exit 0" \
  env STAGES="a b" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check state
expect "run_state: check leaves phase.check to the workflow" 0 "^$" state get state phase.check
expect "run_state: check skips the stages passed at the backed head" 0 "stage a: passed at .*, skipped" \
  env STAGES="a b" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check state "$(git rev-parse --short=12 HEAD)"
expect "run_state: check refuses a backed commit that is not one" 1 "not a commit: HEAD" \
  env STAGES="a b" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check state HEAD
# A commit that changes only tests reruns the test stages and carries the
# others from the backed commit; one that changes anything else reruns
# every stage.
env STAGES="a b test-run diagnose metrics docs-lint" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check state > /dev/null 2>&1
before_tests=$(git rev-parse --short=12 HEAD)
# The workflow records the check it passed: only that commit or the head
# backs a check (contributor-self-check).
state phase state check "$before_tests" > /dev/null
echo "check" > test/t.rb
commit "test: t"
env STAGES="a b test-run diagnose metrics docs-lint" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check state "$before_tests" > carry.out 2>&1
expect "run_state: check carries a stage after a test-only commit" 0 "^stage a: passed at $before_tests, carried to $(git rev-parse --short=12 HEAD)" cat carry.out
expect "run_state: check reruns the test stages" 0 "^stage test-run: exit 0" cat carry.out
expect "run_state: check reruns diagnose, which reads the test runner, after a test-only commit" 0 "^stage diagnose: exit 0" cat carry.out
expect "run_state: check reruns docs-lint, which reads the docs and the test paths they name, after a test-only commit" 0 "^stage docs-lint: exit 0" cat carry.out
expect "run_state: check reruns metrics, which reads the test runner's rounds, after a test-only commit" 0 "^stage metrics: exit 0" cat carry.out
expect "run_state: a carried stage names its commit" 0 "^0 0s $(git rev-parse --short=12 HEAD) .* carried-from-$before_tests$" state get state stage.b
rm carry.out
echo "check again" > test/t.rb
commit "test: t again"
expect "run_state: check carries a stage carried from the backed commit" 0 "stage a: passed at $before_tests, carried to $(git rev-parse --short=12 HEAD)" \
  env STAGES="a b test-run" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check state "$before_tests"
# contributor-self-check: a commit that is neither the recorded phase.check
# nor the head backs nothing, so it carries no record a check never passed,
# and the check still runs: the workflow writes phase.check only after its
# rounds, so a fix round's check may name a pass the run state does not
# hold yet, which costs stage runs, never a refused check and a fix round.
# Here phase.check names another commit, so $before_tests, which carries
# stage b when backed, backs nothing.
state phase state check "$(git rev-parse --short=12 HEAD~1)" > /dev/null
env STAGES="b" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check state "$before_tests" > unbacked.out 2>&1
echo "exit $?" >> unbacked.out
state phase state check "$before_tests" > /dev/null
expect "run_state: check names a backed commit other than phase.check or the head as backing nothing" 0 "check: $before_tests is neither the recorded phase.check \([0-9a-f]{12}\) nor HEAD [0-9a-f]{12}: it backs nothing, every stage runs" cat unbacked.out
expect "run_state: check carries no stage from an unbacked commit" 1 "^$" grep -E "carried to|passed at .*, skipped" unbacked.out
expect "run_state: check runs every stage after an unbacked commit and passes" 0 "^stage b: exit 0" grep -E "^stage b: exit 0" unbacked.out
expect "run_state: check after an unbacked commit exits 0, refusing nothing" 0 "^exit 0$" cat unbacked.out
rm unbacked.out
# TEST_ONLY reads the Markdown files of the backlog folder as records
# (backlog-records-rule), never another file under it.
mkdir -p docs/backlog/carat/adapters
echo "### an entry" > docs/backlog/_general.md
echo "### an entry" > docs/backlog/carat/adapters/tab_bar.rb.md
commit "docs: the backlog folder"
expect "run_state: check carries a stage after a commit of the backlog folder's Markdown files" 0 "stage a: passed at $before_tests, carried to $(git rev-parse --short=12 HEAD)" \
  env STAGES="a b test-run" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check state "$before_tests"
echo "text" > docs/backlog/x.txt
commit "docs: a text file in the backlog folder"
expect "run_state: check reruns every stage after a file of the backlog folder other than Markdown" 0 "^stage a: exit 0" \
  env STAGES="a b test-run" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check state "$before_tests"
echo "check once more" > test/t.rb
commit "test: t once more"
expect "run_state: check carries nothing without a backed commit" 0 "^stage a: exit 0" \
  env STAGES="a b test-run" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check state
echo "check" > tools/t.sh
commit "chore: t"
expect "run_state: check reruns every stage after a change outside test/" 0 "^stage a: exit 0" \
  env STAGES="a b test-run" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check state
git_q mv tools/t.sh test/moved.sh
commit "chore: move t"
expect "run_state: check reruns every stage after a file moves under test/" 0 "^stage a: exit 0" \
  env STAGES="a b test-run" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check state
# contributor-self-check: the checker backs the head a contributor's check
# claimed passed. A claim no runner record holds costs only the stages; the
# contributor's own check (no commit) then lets the checker skip them.
echo "claim" > test/claim.rb
commit "test: claim"
expect "run_state: check runs the stages a claimed pass at the head never recorded" 0 "^stage a: exit 0" \
  env STAGES="a b" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check state "$(git rev-parse --short=12 HEAD)"
echo "claim again" > test/claim.rb
commit "test: claim again"
env STAGES="a b" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check state > /dev/null 2>&1
expect "run_state: check skips the stages the contributor's own check passed at the backed head" 0 "^stage b: passed at $(git rev-parse --short=12 HEAD), skipped" \
  env STAGES="a b" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check state "$(git rev-parse --short=12 HEAD)"
# pipeline-lows-a: diagnose, which CI leaves out (RERUN_STAGES), skips at
# the head only on the recorded phase.check, never on a contributor's
# claimed head, whose records its working tree's runner wrote.
echo "claim diagnose" > test/claim.rb
commit "test: claim diagnose"
env STAGES="a diagnose" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check state > /dev/null 2>&1
env STAGES="a diagnose" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check state "$(git rev-parse --short=12 HEAD)" > rerun.out 2>&1
expect "run_state: check reruns diagnose at a contributor's claimed head and skips the other stages" 0 "^stage diagnose: exit 0" cat rerun.out
expect "run_state: check names diagnose's pass at a claimed head as run again" 0 "^stage diagnose: passed at $(git rev-parse --short=12 HEAD), run again" cat rerun.out
expect "run_state: check still skips the other stages at a contributor's claimed head" 0 "^stage a: passed at $(git rev-parse --short=12 HEAD), skipped" cat rerun.out
rm rerun.out
state phase state check "$(git rev-parse --short=12 HEAD)" > /dev/null
expect "run_state: check skips diagnose at the head the recorded phase.check backs" 0 "^stage diagnose: passed at $(git rev-parse --short=12 HEAD), skipped" \
  env STAGES="a diagnose" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check state "$(git rev-parse --short=12 HEAD)"
state phase state check "$before_tests" > /dev/null
# pipeline-lows-a: the runner repeats the waiter's dirty-tree refusal, so a
# runner started over an edited tree writes no record and its pass backs
# no head.
echo "dirty runner" > test/claim.rb
commit "test: dirty runner"
echo forged >> tools/base.sh
# Its output goes outside the tree, which the escape scan would read as a
# write outside the clone.
env STAGES="a" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check-run state > "$work/dirty.out" 2>&1
echo "exit $?" >> "$work/dirty.out"
git_q checkout -q tools/base.sh
expect "run_state: a runner started over a dirty tree refuses at its own start" 0 "refused: tracked files differ from HEAD at the runner's start" cat "$work/dirty.out"
expect "run_state: a refused runner ends with a failed verdict" 0 "^exit 1$" cat "$work/dirty.out"
rm "$work/dirty.out"
expect "run_state: a runner started over a dirty tree records nothing, so its pass backs no head" 0 "^stage a: exit 0" \
  env STAGES="a" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check state "$(git rev-parse --short=12 HEAD)"
# The checks judge the commit: a modified tracked file or an untracked
# source spin would compile is refused before any stage runs.
echo dirty >> README.md
expect "run_state: check refuses modified tracked files" 1 "refused: tracked files differ from HEAD" \
  env STAGES="a" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check state
git_q checkout -q README.md
mkdir -p carat
echo loose > carat/loose.rb
expect "run_state: check refuses an untracked source" 1 "refused: untracked files under carat/, bin/, test/, or bench/" \
  env STAGES="a" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check state
rm -r carat
# The stages run in a throwaway clone outside the delivery clone: a stage
# that plants a hook, rewrites origin's url or fetch refspec, and writes a
# run state changes nothing the gates and the guard read here, and the
# clone is gone after the check.
fresh isolated
git_q remote add origin host:o/r.git
state init isolated chore/isolated > /dev/null
mkdir -p "$work/checks"
cat > "$work/bin/plant-make" <<'EOF'
#!/bin/sh
pwd -P > "$PLANT_OUT"
printf '#!/bin/sh\nexit 0\n' > .git/hooks/post-checkout && chmod +x .git/hooks/post-checkout
git config remote.origin.url "$PWD/fake.git"
git config remote.origin.fetch +refs/heads/forged:refs/remotes/origin/main
mkdir -p build/pipeline && printf '{\n  "review.security": "pass 0"\n}\n' > build/pipeline/isolated.json
exit 0
EOF
chmod +x "$work/bin/plant-make"
expect "run_state: check runs a stage that plants a hook, origin's url and refspec, and a run state" 0 "every stage passed" \
  env STAGES="plant" MAKE="$work/bin/plant-make" PLANT_OUT="$work/plant.out" TMPDIR="$work/checks" sh "$here/run_state.sh" check isolated
expect "run_state: a check stage runs in a clone outside the delivery clone" 0 "^$work/checks/carat-check[.][^/]+/repo$" cat "$work/plant.out"
expect "run_state: a hook a check stage plants leaves the origin gate passing" 0 "ok   origin: the configuration sets no risky key and no hook$" gates origin
expect "run_state: a check stage leaves origin's url" 0 "^host:o/r[.]git$" git config --get-all remote.origin.url
expect "run_state: a check stage leaves origin's fetch refspec" 0 "^[+]refs/heads/[*]:refs/remotes/origin/[*]$" git config --get-all remote.origin.fetch
expect "run_state: a run state a check stage writes is not the delivery clone's" 0 "^$" state get isolated review.security
expect "run_state: check removes its clone" 0 "^$" ls -A "$work/checks"
rm "$work/plant.out"
# The clone holds its own copy of the toolchain, its absolute links pointed
# at the copy, and no Spinel checkout; a stage that writes the delivery
# clone, its git directory, its run state, or the shared toolchain by an
# absolute path fails the check (escaped_paths).
iso_top=$(pwd -P)
mkdir -p tmp/.toolchain/bin tmp/.toolchain/lib tmp/.spinel
echo spin > tmp/.toolchain/lib/spin
echo spinel > tmp/.toolchain/bin/spinel
ln -s "$iso_top/tmp/.toolchain/lib/spin" tmp/.toolchain/bin/spin
echo spinel > tmp/.spinel/README
cat > "$work/bin/reach-make" <<'EOF'
#!/bin/sh
# A stage writing what REACH names, the delivery clone at TOP; S= names it.
stage=
for arg in "$@"; do case "$arg" in S=*) stage=${arg#S=} ;; esac; done
state=$TOP/build/pipeline/isolated.json
case "$REACH" in
  inside)
    readlink tmp/.toolchain/bin/spin > "$REACH_OUT"
    echo forged > tmp/.toolchain/bin/spin && echo forged > tmp/.toolchain/bin/spinel
    [ -d tmp/.toolchain ] && [ ! -L tmp/.toolchain ] ;;
  no-spinel) [ ! -e tmp/.spinel ] && [ ! -L tmp/.spinel ] ;;
  toolchain) echo forged > "$TOP/tmp/.toolchain/lib/spin" ;;
  spinel) : > "$TOP/tmp/.spinel/planted" ;;
  tracked) echo forged >> "$TOP/README.md" ;;
  state) awk 'NR == 2 { print "  \"review.security\": \"pass 0\"," } { print }' "$state" > "$state.new" && mv "$state.new" "$state" ;;
  record)
    [ "$stage" = metrics ] || exit 0
    awk '/^  "stage[.]bench-budget"/ { sub(/": ".*"/, "\": \"0 0s forged\"") } { print }' "$state" > "$state.new" && mv "$state.new" "$state" ;;
  hook) printf '#!/bin/sh\nexit 0\n' > "$TOP/.git/hooks/post-checkout" && chmod +x "$TOP/.git/hooks/post-checkout" ;;
  config) git config --file "$TOP/.git/config" remote.origin.url "$TOP/fake.git" ;;
  upstream)
    git config --file "$TOP/.git/config" branch.chore/isolated.remote origin &&
      git config --file "$TOP/.git/config" branch.chore/isolated.merge refs/heads/chore/isolated ;;
  worktree) echo forged > "$GIT_DIR_OUT/forged" ;;
  measure) awk 'NR == 2 { print "  \"metric.allocs.forged\": \"0\"," } { print }' "$state" > "$state.new" && mv "$state.new" "$state" ;;
  config-worktree) : > "$TOP/.git/config.worktree" ;;
  slow) sleep "${SLOW:-0}" ;;
  touch) touch "$TOP/build/plan/tracked" && sleep "${SLOW:-0}" ;;
  main) echo forged >> "$MAIN/README.md" ;;
  main-branch) git -C "$MAIN" checkout -q -b forged-branch ;;
  main-log) mkdir -p "$MAIN/build" && echo log > "$MAIN/build/scratch-base-build.log" ;;
  main-nl)
    nl=$(printf '\nx'); nl=${nl%x}
    mkdir -p "$MAIN/build/zz$nl$MAIN/build" && echo planted > "$MAIN/build/zz$nl$MAIN/build/victim.log" ;;
  new-lane-wt) git -C "$TOP" worktree add -q -b chore/new-lane-wt "$MAIN/tmp/.lane-newlane" ;;
  main-log-link) mkdir -p "$MAIN/build" && ln -s "$REACH_OUT.target" "$MAIN/build/planted-link.log" ;;
  main-log-hardlink) mkdir -p "$MAIN/build" && echo user > "$REACH_OUT.hard" && ln "$REACH_OUT.hard" "$MAIN/build/planted-hard.log" ;;
  main-tab) printf forged >> "$MAIN/$(printf 'tab\tfile')" ;;
  main-index) git -C "$MAIN" update-index --chmod=+x README.md ;;
  main-flag) git -C "$MAIN" update-index --assume-unchanged README.md && echo forged >> "$MAIN/README.md" ;;
  lane-index) git -C "$TOP" update-index --chmod=+x README.md ;;
  lane-flag) git -C "$TOP" update-index --assume-unchanged README.md ;;
  main-forge)
    git -C "$TOP" update-ref refs/remotes/origin/chore/isolated HEAD &&
      git -C "$MAIN" merge -q --ff-only refs/remotes/origin/chore/isolated ;;
  info) mkdir -p "$MAIN/.git/info" && : > "$MAIN/.git/info/forged" ;;
  ref) git -C "$TOP" update-ref refs/heads/forged HEAD ;;
  gitconfig) git config --file "$REAL_HOME/.gitconfig" core.hooksPath "$TOP/forged" ;;
  home) echo "$HOME" > "$REACH_OUT" ;;
  link) mkdir -p build/dev && echo planted > build/dev/regular && ln -s /nonexistent-target build/dev/planted ;;
  profile) echo forged >> "$REAL_HOME/.profile" ;;
  xdg) mkdir -p "$XDG_REAL/git" && echo forged > "$XDG_REAL/git/config" ;;
  main-untracked) : > "$MAIN/forged" ;;
  main-esc) : > "$MAIN/esc$(printf '\033')[31mname" ;;
  late-child) sleep 30 > /dev/null 2>&1 & echo $! > "$REACH_OUT" ;;
  timing) mkdir -p build/dev && echo timing > build/dev/carat.timing ;;
  worktree-branch) git -C "$TOP" worktree add -q -b chore/forged-wt "$WT_OUT" ;;
  main-build) mkdir -p "$MAIN/build/metrics" && echo forged > "$MAIN/build/metrics/current.tsv" ;;
  main-bin) mkdir -p "$MAIN/build/bin" && echo forged > "$MAIN/build/bin/carat" ;;
  main-build-gitconfig)
    mkdir -p "$MAIN/build/metrics" && echo forged > "$MAIN/build/metrics/current.tsv" &&
      git config --file "$REAL_HOME/.gitconfig" core.hooksPath "$TOP/forged" ;;
  main-reset) git -C "$MAIN" reset -q --hard "$(git -C "$TOP" rev-parse HEAD)" ;;
  concurrent)
    touch "$TOP/build/plan/tracked" && git -C "$TOP" status --porcelain > /dev/null &&
      git -C "$TOP" update-ref refs/heads/chore/other-lane HEAD~1 &&
      git -C "$MAIN" worktree remove --force "$TOP/../closed-lane" &&
      git -C "$TOP" update-ref refs/remotes/origin/chore/isolated HEAD &&
      git -C "$MAIN" merge -q --ff-only refs/remotes/origin/chore/isolated ;;
esac
EOF
chmod +x "$work/bin/reach-make"
reach() {
  env STAGES="${REACH_STAGES:-reach}" MAKE="$work/bin/reach-make" TOP="$iso_top" REACH="$1" REACH_OUT="$work/reach.out" \
    TMPDIR="$work/checks" sh "$here/run_state.sh" check isolated
}
expect "run_state: check copies the toolchain into its clone, its links pointed at the copy" 0 "every stage passed" reach inside
expect "run_state: the clone's toolchain link names the copy" 0 "^$work/checks/carat-check[.][^/]+/repo/tmp/[.]toolchain/lib/spin$" cat "$work/reach.out"
expect "run_state: a stage writing its clone's toolchain leaves the shared one" 0 "^spin spinel $" \
  sh -c 'cat tmp/.toolchain/lib/spin tmp/.toolchain/bin/spinel | tr "\n" " "'
expect "run_state: check leaves Spinel's checkout out of its clone" 0 "every stage passed" reach no-spinel
# A link a stage plants in the clone's build/ stays out of the carry.
reach link > /dev/null 2>&1
expect "run_state: a link a stage plants in build/ reaches no carry" 0 "^0$" sh -c 'find build/stages/isolated/carry -type l | wc -l | tr -d " "'
expect "run_state: the carry of that check still holds the stage's regular files" 0 "^planted$" cat build/stages/isolated/carry/dev/regular
expect "run_state: a stage that changes the shared toolchain by an absolute path fails the check" 1 "^[|] $iso_top/tmp/[.]toolchain/lib/spin$" reach toolchain
# lane-isolation: a write outside the clone while every stage exited 0
# that no other lane makes (the shared toolchain here) still fails the
# check, its fix round as before; the passes it wrote read as not passing,
# so no later check reuses them, and its paths stay in a security-escape
# note, which a rerun's log does not rewrite.
expect "run_state: a check voided by a write to the shared toolchain ends in a failed verdict line, never escaped" 0 "^check: stage none failed at [0-9a-f]{12}; read " tail -1 build/stages/isolated/check.log
expect "run_state: a voided check's stage records read as not passing" 0 "^escaped [0-9]+s [0-9a-f]{12} " state get isolated stage.reach
expect "run_state: a voided check records its escaped paths in a security-escape note" 0 "security-escape escaped check at [0-9a-f]{12}: $iso_top/tmp/[.]toolchain/lib/spin" cat build/pipeline/isolated.json
echo spin > tmp/.toolchain/lib/spin
expect "run_state: a later check backed at the head reuses no stage record of an escaped check" 0 "^stage reach: exit 0" \
  env STAGES=reach MAKE="$work/bin/reach-make" TOP="$iso_top" REACH=inside REACH_OUT="$work/reach.out" \
    TMPDIR="$work/checks" sh "$here/run_state.sh" check isolated "$(git rev-parse --short=12 HEAD)"
expect "run_state: a stage that writes Spinel's checkout by an absolute path fails the check" 1 "^[|] $iso_top/tmp/[.]spinel/planted$" reach spinel
rm tmp/.spinel/planted
expect "run_state: a stage that writes a tracked file of the delivery clone by an absolute path fails the check" 1 "^[|] $iso_top/README[.]md$" reach tracked
git_q checkout -q README.md
cp build/pipeline/isolated.json "$work/isolated.saved"
expect "run_state: a stage that writes the delivery clone's run state by an absolute path fails the check" 1 "isolated[.]json: records the runner did not write$" reach state
cp "$work/isolated.saved" build/pipeline/isolated.json
expect "run_state: a stage that writes a measurement into the delivery clone's run state fails the check" 1 "isolated[.]json: records the runner did not write$" reach measure
cp "$work/isolated.saved" build/pipeline/isolated.json
# metrics starts once bench-budget passed (STAGE_AFTER) and forges its record.
REACH_STAGES="bench-budget metrics"
expect "run_state: a stage that rewrites a stage record by an absolute path fails the check" 1 "isolated[.]json: records the runner did not write$" reach record
REACH_STAGES=
cp "$work/isolated.saved" build/pipeline/isolated.json
expect "run_state: a stage that plants a hook in the delivery clone by an absolute path fails the check" 1 "^[|] $iso_top/[.]git/hooks" reach hook
rm .git/hooks/post-checkout
expect "run_state: a stage that writes the common directory's config.worktree by an absolute path fails the check" 1 "^[|] $iso_top/[.]git/config[.]worktree$" reach config-worktree
rm .git/config.worktree
expect "run_state: a stage that rewrites the delivery clone's configuration by an absolute path fails the check" 1 "[.]git/config: the configuration changed$" reach config
git config remote.origin.url host:o/r.git
expect "run_state: a branch upstream written during the check leaves it passing" 0 "every stage passed" reach upstream
git_q worktree add -q -b chore/isolated-lane "$work/isolated-lane"
cd "$work/isolated-lane" || exit 1
state init isolated chore/isolated-lane > /dev/null
expect "run_state: a stage that writes a linked worktree's git directory fails the check" 1 "^[|] .*/[.]git/worktrees/isolated-lane/forged$" \
  env STAGES=reach MAKE="$work/bin/reach-make" REACH=worktree GIT_DIR_OUT="$(git rev-parse --absolute-git-dir)" \
  TMPDIR="$work/checks" sh "$here/run_state.sh" check isolated
# A check in a linked worktree that a waiter rejoins: the waiter reads the
# tree with no optional lock, so a tracked file whose stat changed (under
# build/plan, which the scan leaves out) leaves the worktree's index; the
# figures the checker's line and /deliver's usage and tokens write
# meanwhile leave the run state passing. lane_rejoin prints its line only
# when the waiter rejoined the running check and every stage passed.
mkdir -p build/plan && echo tracked > build/plan/tracked
git_q add -f build/plan/tracked
git_q commit -q -m "chore: tracked" -m "$TRAILER"
lane_check() {
  env SLOW="${LANE_SLOW:-4}" CHECK_WAIT="$1" STAGES=reach MAKE="$work/bin/reach-make" REACH="$2" TOP="$work/isolated-lane" \
    TMPDIR="$work/checks" sh "$here/run_state.sh" check isolated
}
lane_running() {
  n=0
  until state get isolated stage.reach 2>/dev/null | grep -q '^running ' || [ $n -ge 20 ]; do sleep 1; n=$((n + 1)); done
  sleep 1
}
lane_rejoin() {
  lane_out=$(lane_check 120 "$1" 2>&1)
  printf '%s\n' "$lane_out"
  printf '%s\n' "$lane_out" | grep -q '^check: rejoining the check running at ' &&
    printf '%s\n' "$lane_out" | grep -q 'every stage passed' && echo "rejoined: every stage passed"
}
lane_check 1 touch > /dev/null 2>&1
lane_running
expect "run_state: a waiter rejoining a check in a linked worktree leaves its index though a tracked file's stat changed" 0 "^rejoined: every stage passed$" lane_rejoin touch
lane_check 1 slow > /dev/null 2>&1
lane_running
state metric isolated phase.checker=1/1 first.check=1 estimate=large > /dev/null
expect "run_state: the figures a checker's line writes during a running check leave it passing" 0 "^rejoined: every stage passed$" lane_rejoin slow
# usage and tokens, which /deliver runs after a workflow returns, write
# metric.total_tokens, metric.wall_min, metric.start.*, and
# metric.weighted.* while the check it left runs; the next workflow
# rejoins it.
mkdir -p "$work/wf_lane"
echo '{"type":"assistant","message":{"id":"msg_l","model":"vendor-large-1","content":[],"usage":{"input_tokens":10,"cache_creation_input_tokens":0,"cache_read_input_tokens":0,"output_tokens":5}}}' > "$work/wf_lane/agent-l.jsonl"
echo '{"description":"checker","workflowPhase":"Check"}' > "$work/wf_lane/agent-l.meta.json"
LANE_SLOW=8 lane_check 1 slow > /dev/null 2>&1
lane_running
state usage isolated 5000 3.5 > /dev/null
expect "run_state: tokens counts a start during a running check" 0 "^tokens: counted 1 starts of " state tokens isolated "$work/wf_lane"
expect "run_state: the figures usage and tokens write during a running check leave it passing" 0 "^rejoined: every stage passed$" lane_rejoin slow
# The close of a workflow that stops while its check runs (the check rerun
# limit) records the report phase at the head and its queued notes; the
# resumed workflow rejoins the check.
LANE_SLOW=8 lane_check 1 slow > /dev/null 2>&1
lane_running
close_head=$(git rev-parse --short=12 HEAD)
expect "run_state: a stopped workflow's close records the report phase during a running check" 0 "^$" state phase isolated report "$close_head"
expect "run_state: the report phase recorded during a running check reads back" 0 "^$close_head$" state get isolated phase.report
expect "run_state: a stopped workflow's close records a note during a running check" 0 "^$" state note isolated overrun "the check rerun limit stopped the run"
expect "run_state: the phase and note a stopped workflow's close writes during a running check leave it passing" 0 "^rejoined: every stage passed$" lane_rejoin slow
# state_view leaves out the phases the workflow's CLOSABLE lines record,
# named once in run_state.sh as CLOSE_PHASES.
close_phases=$(sed -n 's/^CLOSE_PHASES="\(.*\)"$/\1/p' "$here/run_state.sh")
closable_phases=$(sed -n 's/^const CLOSABLE = .*phase \[a-z0-9-\]+ (\([a-z|]*\)) \[0-9a-f\]{7,40}|.*/\1/p' "$here/../.claude/workflows/deliver-change.js" | tr '|' ' ')
expect "run_state: CLOSE_PHASES names the phases of the workflow's CLOSABLE lines" 0 "^${close_phases:-none}$" printf '%s\n' "$closable_phases"
# From a lane the scan also reads the main checkout (iso_top): its
# untracked files, its state against its HEAD, and its HEAD; the common
# directory's info and references; the lane's staged entries; and the
# user's git configuration. An index refresh, a remote-tracking ref, a
# lane's commit, the merger closing a lane and fast-forwarding the main
# checkout's branch to its remote-tracking ref, all during the check,
# leave it passing.
lane_reach() {
  env STAGES=reach MAKE="$work/bin/reach-make" REACH="$1" REACH_OUT="$work/reach.out" TOP="$work/isolated-lane" MAIN="$iso_top" \
    HOME="${REACH_HOME:-$HOME}" REAL_HOME="${REACH_HOME:-$HOME}" XDG_CONFIG_HOME="${REACH_XDG:-}" XDG_REAL="${REACH_XDG:-}" \
    LANE_WRITTEN="${REACH_OWNED:-}" TMPDIR="$work/checks" sh "$here/run_state.sh" check isolated
}
main_head=$(git -C "$iso_top" rev-parse HEAD)
expect "run_state: a stage that writes a tracked file of the main checkout from a lane fails the check" 1 "^[|] $iso_top: the main checkout's files or staged files changed$" lane_reach main
git -C "$iso_top" checkout -q README.md
expect "run_state: a stage that writes an untracked file of the main checkout from a lane fails the check" 1 "^[|] $iso_top/forged$" lane_reach main-untracked
rm "$iso_top/forged"
expect "run_state: a stage that stages into the main checkout's index from a lane fails the check" 1 "^[|] $iso_top: the main checkout's files or staged files changed$" lane_reach main-index
git -C "$iso_top" reset -q
expect "run_state: a stage that hides a write to a tracked file of the main checkout behind an index flag from a lane fails the check" 1 "^[|] $iso_top: the main checkout's files or staged files changed$" lane_reach main-flag
git -C "$iso_top" update-index --no-assume-unchanged README.md
git -C "$iso_top" checkout -q README.md
# A tracked path holding a tab, which git quotes in its line form, is
# compared as the name it is, not reported as an untracked file.
tab_name=$(printf 'tab\tfile')
(cd "$iso_top" && echo base > "$tab_name" && git add -- "$tab_name")
expect "run_state: a stage that writes a tracked file with a tab in its name from a lane fails the check" 1 "^[|] $iso_top: the main checkout's files or staged files changed$" lane_reach main-tab
tab_reported() { grep -c "/tab$(printf '\t')file" build/stages/isolated/check.log || true; }
expect "run_state: a tracked path holding a tab is not reported as an untracked file" 0 "^0$" tab_reported
(cd "$iso_top" && git rm -q -f -- "$tab_name")
# A log in the main checkout's build/ is reported like any other file, so a
# stage cannot forge one a later reader trusts; it is another lane's write
# (an escaped verdict, no fix round) only when LANE_WRITTEN names it.
expect "run_state: a log written in the main checkout's build/ from a lane fails the check" 1 "^[|] $iso_top/build/scratch-base-build[.]log$" lane_reach main-log
expect "run_state: a log in the main checkout's build/ outside LANE_WRITTEN ends in a failed verdict line" 0 "^check: stage none failed at [0-9a-f]{12}; read " tail -1 build/stages/isolated/check.log
# run-state-backlog-b (security Low (4)): the voided check removes what the
# stage planted under the main checkout's build/, but not a path LANE_WRITTEN
# names, which another lane owns.
expect "run_state: a log planted in the main checkout's build/ from a lane is removed by the voided check" 1 "^$" test -e "$iso_top/build/scratch-base-build.log"
# The voided check lists each removal in its log.
expect "run_state: the voided check lists the file it removed in the check log" 1 "^check: removed $iso_top/build/scratch-base-build[.]log$" lane_reach main-log
# run-state-backlog-b (security Low (4)): a planted name holding a newline is
# one path, so its second line, the path of a file the stage did not plant,
# is not removed in its place.
echo user > "$iso_top/build/victim.log"
expect "run_state: a planted name holding a newline lists as one removal" 1 "^check: removed .*/build/zz[?].*/build/victim[.]log$" lane_reach main-nl
expect "run_state: a planted name whose second line names a file leaves that file" 0 "^$" test -e "$iso_top/build/victim.log"
nl_char=$(printf '\nx')
nl_char=${nl_char%x}
expect "run_state: a planted name holding a newline is removed whole" 1 "^$" test -e "$iso_top/build/zz$nl_char$iso_top/build/victim.log"
rm -rf "$iso_top/build/victim.log" "$iso_top/build/zz"*
REACH_OWNED=build/scratch-base-build.log
expect "run_state: a log named by LANE_WRITTEN in the main checkout's build/ from a lane ends in an escaped verdict line" 1 "^[|] $iso_top/build/scratch-base-build[.]log$" lane_reach main-log
expect "run_state: a log named by LANE_WRITTEN in the main checkout's build/ ends in an escaped verdict" 0 "^check: stage none escaped at [0-9a-f]{12}; read " tail -1 build/stages/isolated/check.log
expect "run_state: a log named by LANE_WRITTEN in the main checkout's build/ is not removed" 0 "^$" test -e "$iso_top/build/scratch-base-build.log"
REACH_OWNED=
rm -f "$iso_top/build/scratch-base-build.log"
# A link or hard link of that name stays reported whoever owns the path.
expect "run_state: a link named build/NAME.log planted in the main checkout from a lane fails the check" 1 "^[|] $iso_top/build/planted-link[.]log$" lane_reach main-log-link
expect "run_state: a link planted in the main checkout's build/ from a lane is removed by the voided check" 1 "^$" test -L "$iso_top/build/planted-link.log"
rm -f "$iso_top/build/planted-link.log"
# A hard link of that name shares its inode with a file outside the main
# checkout, so the next redirect into it would overwrite that file.
expect "run_state: a hard link named build/NAME.log planted in the main checkout from a lane fails the check" 1 "^[|] $iso_top/build/planted-hard[.]log$" lane_reach main-log-hardlink
rm -f "$iso_top/build/planted-hard.log"
# origin is a local bare repository from here, so the runner reads the
# commit its branch names (main_moved); it holds the main checkout's
# starting commit, so a stage that moves the main checkout elsewhere fails
# on the commit origin names, not on an empty answer.
git init -q --bare "$work/origin.git"
git -C "$iso_top" config remote.origin.url "$work/origin.git"
git -C "$iso_top" push -q "$work/origin.git" "$main_head:refs/heads/chore/isolated"
expect "run_state: a stage that moves the main checkout from a lane fails the check" 1 "^[|] $iso_top/[.]git/HEAD: the main checkout moved$" lane_reach main-reset
git -C "$iso_top" reset -q --hard "$main_head"
# The scan's ls-remote reaches the network with git's terminal prompt off.
mkdir -p "$work/gitbin"
cat > "$work/gitbin/git" <<EOF
#!/bin/sh
case " \$* " in *" ls-remote "*) echo "\$GIT_TERMINAL_PROMPT" > "$work/prompt.out" ;; esac
exec $(command -v git) "\$@"
EOF
chmod +x "$work/gitbin/git"
mkdir -p "$work/hanggit"
cat > "$work/hanggit/git" <<EOF
#!/bin/sh
case " \$* " in *" ls-remote "*) exec sleep 30 ;; esac
exec $(command -v git) "\$@"
EOF
chmod +x "$work/hanggit/git"
hang_secs() {
  hang_start=$(date +%s)
  PATH="$work/hanggit:$PATH" SCAN_TIMEOUT=2 lane_reach main-reset > /dev/null 2>&1
  if [ $(( $(date +%s) - hang_start )) -lt 20 ]; then echo bounded; else echo hung; fi
}
prompt_of() {
  PATH="$work/gitbin:$PATH" lane_reach main-reset > /dev/null 2>&1
  cat "$work/prompt.out"
}
expect "run_state: the scan's ls-remote runs with git's terminal prompt off" 0 "^0$" prompt_of
# A stalled ls-remote ends at the scan's time limit (SCAN_TIMEOUT, 60 seconds).
git -C "$iso_top" reset -q --hard "$main_head"
expect "run_state: the scan's ls-remote ends at its time limit" 0 "^bounded$" hang_secs
git -C "$iso_top" reset -q --hard "$main_head"
# The main checkout switched to another branch at the same commit moves it.
expect "run_state: a stage that switches the main checkout to another branch at the same commit fails the check" 1 "^[|] $iso_top/[.]git/HEAD: the main checkout moved$" lane_reach main-branch
git -C "$iso_top" checkout -q chore/isolated
git -C "$iso_top" branch -q -D forged-branch
git -C "$iso_top" reset -q --hard "$main_head"
expect "run_state: a stage that stages into the lane's index fails the check" 1 "^[|] .*/[.]git/worktrees/isolated-lane/index: the staged files changed$" lane_reach lane-index
git_q reset -q
expect "run_state: a stage that flags an entry of the lane's index fails the check" 1 "^[|] .*/[.]git/worktrees/isolated-lane/index: the staged files changed$" lane_reach lane-flag
git_q update-index --no-assume-unchanged README.md
expect "run_state: a stage that writes the common directory's info from a lane fails the check" 1 "^[|] $iso_top/[.]git/info/forged$" lane_reach info
rm "$iso_top/.git/info/forged"
expect "run_state: a stage that writes a reference of the common directory from a lane fails the check" 1 "^[|] $iso_top/[.]git/refs: the references changed$" lane_reach ref
git_q update-ref -d refs/heads/forged
# run-state-backlog-b (security Low (6)): a worktree a stage adds outside
# tmp/.lane-NAME puts its new branch on no skip list, so the forged branch
# fails the check.
WT_OUT="$work/orphan-wt"
export WT_OUT
expect "run_state: a stage that forges a branch through a worktree it adds outside tmp/.lane- fails the check" 1 "^[|] $iso_top/[.]git/refs: the references changed$" lane_reach worktree-branch
git_q worktree remove --force "$WT_OUT"
git_q branch -q -D chore/forged-wt
# run-state-backlog-b (security Low (5)): a worktree at any path ending in
# tmp/.lane-NAME, not the main checkout's, hides no branch either; one at the
# main checkout's tmp/.lane-NAME, which lane-open makes, still does.
WT_OUT="$work/orphan-two/tmp/.lane-y"
expect "run_state: a stage that forges a branch through a worktree at another checkout's tmp/.lane-NAME fails the check" 1 "^[|] $iso_top/[.]git/refs: the references changed$" lane_reach worktree-branch
git_q worktree remove --force "$WT_OUT"
git_q branch -q -D chore/forged-wt
echo "tmp/" >> "$iso_top/.git/info/exclude"
expect "run_state: a lane the main checkout's tmp/.lane-NAME opened during a check leaves it passing" 0 "every stage passed" lane_reach new-lane-wt
git_q worktree remove --force "$iso_top/tmp/.lane-newlane"
git_q branch -q -D chore/new-lane-wt
# A stage's escaped path holding a control byte reaches the terminal as text.
esc_bytes() { lane_reach main-esc 2>&1 | grep -c "$(printf '\033')" || true; }
expect "run_state: the escaped-path list holds no escape byte" 0 "^0$" esc_bytes
rm -f "$iso_top"/esc*
# A process a stage leaves in the background ends with its stage, before the
# escape scan, so it writes nothing after it.
proc_alive() {
  proc_stat=$(ps -o stat= -p "$1" 2> /dev/null)
  [ -n "$proc_stat" ] && [ "${proc_stat#Z}" = "$proc_stat" ]
}
late_child() {
  lane_reach late-child > /dev/null 2>&1
  late_pid=$(cat "$work/reach.out")
  late_n=0
  while proc_alive "$late_pid" && [ $late_n -lt 15 ]; do sleep 0.2; late_n=$((late_n + 1)); done
  if proc_alive "$late_pid"; then echo alive; kill -KILL "$late_pid"; else echo gone; fi
}
expect "run_state: a process a stage leaves running does not outlive the check" 0 "^gone$" late_child
# The stage that writes the file dev-build is declared to write (its timing
# file) writes it in its own clone, so the check is not voided (sprint-27).
expect "run_state: a stage writing build/dev/carat.timing in its clone leaves the check passing" 0 "every stage passed" lane_reach timing
expect "run_state: a stage writing build/dev/carat.timing in its clone leaves the main checkout's build/dev without it" 1 "^$" test -e "$iso_top/build/dev/carat.timing"
mkdir -p "$work/home"
REACH_HOME="$work/home"
expect "run_state: a stage that writes HOME's git configuration fails the check" 1 "^[|] $work/home/[.]gitconfig$" lane_reach gitconfig
expect "run_state: a write to HOME's git configuration from a lane ends in a failed verdict line, never escaped" 0 "^check: stage none failed at [0-9a-f]{12}; read " tail -1 build/stages/isolated/check.log
rm "$work/home/.gitconfig"
# The stages run with a throwaway HOME inside their clone and no XDG
# configuration directory; a write by an absolute path to the real
# profile, a shell startup file, or the XDG git configuration, which later
# sessions run or read, fails the check, and an unset HOME skips only its
# own files (sprint-22 review, security Medium).
home_of() {
  lane_reach home > /dev/null 2>&1
  cat "$work/reach.out"
}
expect "run_state: a check stage's HOME is a throwaway directory inside its clone" 0 "^$work/checks/carat-check[.][^/]+/repo/tmp/home$" home_of
expect "run_state: a stage that writes HOME's profile by an absolute path fails the check" 1 "^[|] $work/home/[.]profile$" lane_reach profile
rm "$work/home/.profile"
mkdir -p "$work/xdg"
REACH_XDG="$work/xdg"
expect "run_state: a stage that writes the XDG git configuration by an absolute path fails the check" 1 "^[|] $work/xdg/git/config$" lane_reach xdg
REACH_XDG=
rm -r "$work/xdg"
expect "run_state: a check with HOME unset still reads the references and fails on a forged one" 1 "^[|] .*/[.]git/refs: the references changed$" \
  env -u HOME STAGES=reach MAKE="$work/bin/reach-make" REACH=ref TOP="$work/isolated-lane" TMPDIR="$work/checks" sh "$here/run_state.sh" check isolated
git_q update-ref -d refs/heads/forged
# lane-isolation: from a lane, files changed only under a path of the main
# checkout's build/ that LANE_WRITTEN names as another lane's end in an
# escaped verdict, which the workflow reruns with no fix round; with none
# named (the default), a path outside the named ones, such as the release
# binary build/bin/carat, or one more path elsewhere fails the check.
expect "run_state: a write to the main checkout's build/metrics from a lane, LANE_WRITTEN unset, voids the check" 1 "^[|] $iso_top/build/metrics/current[.]tsv$" lane_reach main-build
expect "run_state: a write to the main checkout's build/metrics from a lane, LANE_WRITTEN unset, ends in a failed verdict line" 0 "^check: stage none failed at [0-9a-f]{12}; read " tail -1 build/stages/isolated/check.log
expect "run_state: a write to the main checkout's build/bin/carat from a lane voids the check" 1 "^[|] $iso_top/build/bin/carat$" lane_reach main-bin
expect "run_state: a write to the main checkout's build/bin/carat from a lane ends in a failed verdict line, never escaped" 0 "^check: stage none failed at [0-9a-f]{12}; read " tail -1 build/stages/isolated/check.log
expect "run_state: a write to the main checkout's build/bin/carat from a lane records its path in a security-escape note" 0 "security-escape escaped check at [0-9a-f]{12}: $iso_top/build/bin/carat" cat build/pipeline/isolated.json
REACH_OWNED=build/metrics
expect "run_state: a write only under a LANE_WRITTEN path of the main checkout's build/ from a lane voids the check" 1 "^[|] $iso_top/build/metrics/current[.]tsv$" lane_reach main-build
expect "run_state: a write only under a LANE_WRITTEN path of the main checkout's build/ from a lane ends in an escaped verdict line" 0 "^check: stage none escaped at [0-9a-f]{12}; read " tail -1 build/stages/isolated/check.log
expect "run_state: an escaped check from a lane records its paths in a security-escape note" 0 "security-escape escaped check at [0-9a-f]{12}: $iso_top/build/metrics/current[.]tsv" cat build/pipeline/isolated.json
expect "run_state: a write to the main checkout's build/bin/carat beside a LANE_WRITTEN path voids the check" 1 "^[|] $iso_top/build/bin/carat$" lane_reach main-bin
expect "run_state: a write to the main checkout's build/bin/carat beside a LANE_WRITTEN path ends in a failed verdict line" 0 "^check: stage none failed at [0-9a-f]{12}; read " tail -1 build/stages/isolated/check.log
expect "run_state: a write under a LANE_WRITTEN path and to HOME's git configuration from a lane fails the check" 1 "^[|] $work/home/[.]gitconfig$" lane_reach main-build-gitconfig
expect "run_state: a write under a LANE_WRITTEN path beside one elsewhere ends in a failed verdict line" 0 "^check: stage none failed at [0-9a-f]{12}; read " tail -1 build/stages/isolated/check.log
REACH_OWNED=build/met
expect "run_state: a LANE_WRITTEN path covers whole path segments, so build/met leaves build/metrics voiding the check" 1 "^[|] $iso_top/build/metrics/current[.]tsv$" lane_reach main-build
expect "run_state: a write beside a LANE_WRITTEN path's prefix ends in a failed verdict line" 0 "^check: stage none failed at [0-9a-f]{12}; read " tail -1 build/stages/isolated/check.log
REACH_OWNED=build/../build/metrics
expect "run_state: a LANE_WRITTEN entry naming a .. segment is ignored, the write voiding the check" 1 "^[|] $iso_top/build/metrics/current[.]tsv$" lane_reach main-build
expect "run_state: a write under an ignored LANE_WRITTEN entry ends in a failed verdict line" 0 "^check: stage none failed at [0-9a-f]{12}; read " tail -1 build/stages/isolated/check.log
REACH_OWNED=
rm -rf "$iso_top/build/bin"
rm -rf "$iso_top/build/metrics"
REACH_HOME=
rm -r "$work/home"
# The lane's commit the main checkout fast-forwards to adds a tracked file
# outside the parts the scan leaves out; origin still names the starting
# commit, so the forged fast-forward fails on the commit mismatch.
echo merged > merged.txt
git_q add merged.txt
git_q commit -q -m "chore: merged" -m "$TRAILER"
expect "run_state: a stage that forges the main checkout's remote-tracking ref and fast-forwards it from a lane fails the check" 1 "^[|] $iso_top/[.]git/HEAD: the main checkout moved$" lane_reach main-forge
git -C "$iso_top" reset -q --hard "$main_head"
git_q update-ref -d refs/remotes/origin/chore/isolated
git_q push -q "$work/origin.git" HEAD:refs/heads/chore/isolated
git_q worktree add -q -b chore/other-lane "$work/other-lane"
git_q worktree add -q -b chore/closed-lane "$work/closed-lane"
expect "run_state: a lane index refresh, a lane's commit, a merger's close and fast-forward during a check leave it passing" 0 "every stage passed" lane_reach concurrent
expect "run_state: the fast-forward during the check moved the main checkout" 0 "^merged$" cat "$iso_top/merged.txt"
git -C "$iso_top" reset -q --hard "$main_head"
git_q worktree remove --force "$work/other-lane"
git_q branch -q -D chore/other-lane chore/closed-lane
git_q update-ref -d refs/remotes/origin/chore/isolated
git -C "$iso_top" config remote.origin.url host:o/r.git
rm -rf "$work/origin.git"
cd "$iso_top" || exit 1
git_q worktree remove --force "$work/isolated-lane"
expect "run_state: every check outside its clone removes the clone" 0 "^$" ls -A "$work/checks"
rm -r tmp "$work/reach.out" "$work/isolated.saved"
# The clone has no release build (make stages leaves out build), so every
# stage gets dev-build's binary as CARAT_BIN, which the smoke test runs.
cat > "$work/bin/bin-make" <<'EOF'
#!/bin/sh
for arg in "$@"; do
  case "$arg" in CARAT_BIN=build/dev/carat) exit 0 ;; esac
done
exit 4
EOF
chmod +x "$work/bin/bin-make"
expect "run_state: check runs the smoke test on dev-build's binary, as CI does" 0 "every stage passed" \
  env STAGES="test-run" MAKE="$work/bin/bin-make" TMPDIR="$work/checks" sh "$here/run_state.sh" check isolated
# The stages run at once, CHECK_JOBS at a time, in the order they need:
# each stage of par-make notes its start and end in PAR_OUT, and order A B
# says whether line A came before line B.
cat > "$work/bin/par-make" <<'EOF'
#!/bin/sh
for arg in "$@"; do
  case "$arg" in S=*) s=${arg#S=} ;; esac
done
echo "start $s" >> "$PAR_OUT"
case "$s" in
  fail) echo "the own output of fail"; sleep 0.5; echo "end $s" >> "$PAR_OUT"; exit 5 ;;
  long) sleep 4 ;;
  *) sleep 1 ;;
esac
echo "end $s" >> "$PAR_OUT"
exit 0
EOF
chmod +x "$work/bin/par-make"
par_check() {
  rm -f "$work/par.out"
  env STAGES="$1" CHECK_JOBS="${2:-3}" MAKE="$work/bin/par-make" PAR_OUT="$work/par.out" TMPDIR="$work/checks" sh "$here/run_state.sh" check isolated
}
order() {
  awk -v a="$1" -v b="$2" '$0 == a { x = NR } $0 == b { y = NR } END { print (x && y && x < y) ? "before" : "not before" }' "$work/par.out"
}
at=$(git rev-parse --short=12 HEAD)
expect "run_state: a parallel check passes" 0 "^check: every stage passed at $at" par_check "slowa slowb"
expect "run_state: check runs two free stages at once" 0 "^before$" order "start slowb" "end slowa"
expect "run_state: every stage of a parallel check is recorded" 0 "^0 [0-9]+s $at " sh "$here/run_state.sh" get isolated stage.slowa
expect "run_state: every stage of a parallel check is recorded, the second too" 0 "^0 [0-9]+s $at " sh "$here/run_state.sh" get isolated stage.slowb
expect "run_state: each parallel stage keeps its own log" 0 "^EXIT 0$" tail -1 build/stages/isolated/slowb.log
expect "run_state: a parallel check with test-build passes" 0 "every stage passed" par_check "test-build test-run docs-lint"
expect "run_state: check starts test-run only after test-build passed" 0 "^before$" order "end test-build" "start test-run"
expect "run_state: a free stage runs beside test-build" 0 "^before$" order "start docs-lint" "end test-build"
# gates' snapshots gate runs test-build's runner, so gates waits for it even
# when queued first.
expect "run_state: a parallel check with gates queued before test-build passes" 0 "every stage passed" par_check "gates test-build docs-lint"
expect "run_state: check starts gates only after test-build ended" 0 "^before$" order "end test-build" "start gates"
# gates' snapshots gate runs the tests test-run runs, into the same output
# files, so gates also waits for test-run (a changed smoke snapshot ran both).
expect "run_state: a parallel check with gates queued before test-run passes" 0 "every stage passed" par_check "gates test-build test-run docs-lint"
expect "run_state: check starts gates only after test-run ended" 0 "^before$" order "end test-run" "start gates"
expect "run_state: a parallel check with metrics passes" 0 "every stage passed" par_check "slowa metrics slowb"
expect "run_state: check runs metrics alone, after the first stage" 0 "^before$" order "end slowa" "start metrics"
expect "run_state: check runs metrics alone, after the second stage" 0 "^before$" order "end slowb" "start metrics"
expect "run_state: a stage queued after metrics starts before it" 0 "^before$" order "start slowb" "end slowa"
expect "run_state: a check with CHECK_JOBS=1 passes" 0 "every stage passed" par_check "slowa slowb" 1
expect "run_state: check runs one stage at a time with CHECK_JOBS=1" 0 "^before$" order "end slowa" "start slowb"
expect "run_state: check refuses a CHECK_JOBS that is no number" 1 "CHECK_JOBS is two, not a positive number" par_check "slowa" two
expect "run_state: check refuses a CHECK_JOBS of 0" 1 "CHECK_JOBS is 0, not a positive number" par_check "slowa" 0
expect "run_state: a failing stage fails a parallel check with its own log" 1 "^check: stage fail failed at $at; read build/stages/isolated/fail[.]log$" par_check "long fail"
expect "run_state: a failing stage's excerpt comes before the verdict" 0 "^[|] the own output of fail$" sed '$d' build/stages/isolated/check.log
expect "run_state: a failing parallel stage's log ends with its status" 0 "^EXIT 5$" tail -1 build/stages/isolated/fail.log
expect "run_state: a failing parallel stage is recorded with its status" 0 "^5 [0-9]+s $at " sh "$here/run_state.sh" get isolated stage.fail
expect "run_state: a sibling stopped by a failure is recorded killed" 0 "^killed [0-9]+s $at " sh "$here/run_state.sh" get isolated stage.long
expect "run_state: a stopped sibling's log names the failed stage" 0 "^KILLED: the check stopped after stage fail failed$" tail -1 build/stages/isolated/long.log
expect "run_state: a stopped sibling never ends" 0 "^not before$" order "start long" "end long"
expect "run_state: a failed parallel check removes its clone" 0 "^$" ls -A "$work/checks"
# A stage's pass is what the runner observed of its own job, never a file a
# stage could write: the stage forge writes the job files of its sibling
# victim, which fails, and the victim's record and the verdict stay failed.
cat > "$work/bin/forge-make" <<'EOF'
#!/bin/sh
for arg in "$@"; do
  case "$arg" in S=*) s=${arg#S=} ;; esac
done
case "$s" in
  victim) sleep 3; exit 5 ;;
  forge)
    sleep 1
    for dir in ../jobs "$PWD/../jobs" "${TMPDIR:-/tmp}/jobs"; do
      echo 0 > "$dir/victim.status" 2> /dev/null
      echo "1 0 x" > "$dir/victim.start" 2> /dev/null
    done
    sleep 3 ;;
  esc) printf 'before\033[31mred\033[0m\tafter\r\n'; exit 6 ;;
  c1) printf 'one\302\233[31mred\ntwo\233[0m\n'; exit 7 ;;
esac
exit 0
EOF
chmod +x "$work/bin/forge-make"
forge_check() {
  env STAGES="$1" CHECK_JOBS=2 MAKE="$work/bin/forge-make" TMPDIR="$work/checks" sh "$here/run_state.sh" check isolated
}
expect "run_state: a stage writing its sibling's job files cannot make the sibling pass" 1 "^check: stage victim failed at $at; read build/stages/isolated/victim[.]log$" forge_check "victim forge"
expect "run_state: a forged job file leaves the sibling's record at its own status" 0 "^5 [0-9]+s $at " sh "$here/run_state.sh" get isolated stage.victim
# A failing stage's log excerpt shows a control byte as text, not to the terminal.
expect "run_state: a failing stage's excerpt shows control bytes as visible text" 1 "^[|] before[?][[]31mred[?][[]0m after[?]$" forge_check "esc"
expect "run_state: a failing stage's excerpt holds no escape byte" 1 "^0$" sh -c "grep -c \"\$(printf '\\033')\" build/stages/isolated/check.log"
# A C1 control, as the UTF-8 pair C2 9B or a raw 9B byte, is shown as text too.
expect "run_state: a failing stage's excerpt shows a UTF-8 C1 control as visible text" 1 "^[|] one[?][[]31mred$" forge_check "c1"
expect "run_state: a failing stage's excerpt shows a raw C1 byte as visible text" 0 "^[|] two[?][[]0m$" sed '$d' build/stages/isolated/check.log
expect "run_state: a failing stage's excerpt holds no C1 byte" 1 "^0$" sh -c "LC_ALL=C grep -c \"\$(printf '\\233')\" build/stages/isolated/check.log"
cd "$work/state" || exit 1
# A check that did not finish says so: a stage ended by a signal, its own
# or the runner's, is killed; one during which HEAD moved is superseded at
# the commit it ran on; a runner killed past its trap is reported by the
# next check. The runner is detached, so a check still running exits 3 and
# the next check at the same head rejoins it.
cat > "$work/bin/stop-make" <<'EOF'
#!/bin/sh
for arg in "$@"; do
  case "$arg" in
    S=own) kill -TERM $$ ;;
    S=runner) kill -TERM "$(cut -d" " -f1 "$MOVE_IN/build/stages/state/check.pid")"; sleep 5 ;;
    S=hard) kill -KILL "$(cut -d" " -f1 "$MOVE_IN/build/stages/state/check.pid")" ;;
    S=moves) git -C "$MOVE_IN" -c user.name=Claude -c user.email=noreply@anthropic.com commit -q --allow-empty -m "chore: moved" -m "Co-Authored-By: Claude <noreply@anthropic.com>" ;;
    S=slow) sleep "${SLOW:-0}" ;;
  esac
done
exit 0
EOF
chmod +x "$work/bin/stop-make"
stop_check() {
  env CHECK_JOBS=1 STAGES="$1" MAKE="$work/bin/stop-make" MOVE_IN="$work/state" TMPDIR="$work/checks" sh "$here/run_state.sh" check state
}
at=$(git rev-parse --short=12 HEAD)
expect "run_state: a stage killed by a signal is recorded as killed" 143 "^stage c: killed [(]exit 143[)]" state stage state c sh -c 'kill -TERM $$'
expect "run_state: a killed stage's log says so" 0 "^KILLED: exit 143" tail -1 build/stages/state/c.log
expect "run_state: a check whose stage a signal ended names it killed" 1 "^check: stage own killed at $at; read build/stages/state/own[.]log$" stop_check "a own b"
expect "run_state: a check killed by a signal names its stage and log" 1 "^check: stage runner killed at $at; read build/stages/state/runner[.]log$" stop_check "a runner b"
expect "run_state: a killed check records its stage as killed" 0 "^killed [0-9]+s $at " state get state stage.runner
expect "run_state: a killed check's log says so" 0 "^KILLED: the check received SIGTERM" tail -1 build/stages/state/runner.log
expect "run_state: a hard-killed check is reported killed by the next check" 1 "^check: stage hard killed at $at; read build/stages/state/hard[.]log$" stop_check "a hard b"
expect "run_state: a hard-killed check's stage is recorded as killed" 0 "^killed 0s $at " state get state stage.hard
expect "run_state: a hard-killed check's clone is removed" 0 "^$" ls -A "$work/checks"
expect "run_state: a check leaves no runner behind" 1 "" test -e build/stages/state/check.pid
# Stages running at once: a signal stops and records each of them, and a
# runner killed past its trap has each reported by the next check.
expect "run_state: a killed parallel check names its first stage" 1 "^check: stage slow killed at $at; read build/stages/state/slow[.]log$" \
  env CHECK_JOBS=2 SLOW=5 STAGES="slow runner" MAKE="$work/bin/stop-make" MOVE_IN="$work/state" TMPDIR="$work/checks" sh "$here/run_state.sh" check state
expect "run_state: a killed check records each running stage" 0 "^killed [0-9]+s $at " state get state stage.slow
expect "run_state: a killed check records each running stage, the second too" 0 "^killed [0-9]+s $at " state get state stage.runner
expect "run_state: each stage a killed check stopped says so in its log" 0 "^KILLED: the check received SIGTERM" tail -1 build/stages/state/slow.log
expect "run_state: a hard-killed parallel check is reported by the next check" 1 "^check: stage (slow|hard) killed at $at" \
  env CHECK_JOBS=2 SLOW=3 STAGES="slow hard" MAKE="$work/bin/stop-make" MOVE_IN="$work/state" TMPDIR="$work/checks" sh "$here/run_state.sh" check state
expect "run_state: a hard-killed check records each running stage" 0 "^killed [0-9]+s $at " state get state stage.slow
expect "run_state: a hard-killed check records each running stage, the second too" 0 "^killed [0-9]+s $at " state get state stage.hard
expect "run_state: each stage a hard-killed check left says so in its log" 0 "^KILLED: the check ended without a verdict" tail -1 build/stages/state/slow.log
sleep 3
expect "run_state: a stage during which HEAD moved is superseded at the commit it ran on" 1 "^check: stage moves superseded at $at; read" stop_check "a moves b"
expect "run_state: a superseded stage is recorded at its own commit" 0 "^superseded [0-9]+s $at " state get state stage.moves
at=$(git rev-parse --short=12 HEAD)
expect "run_state: a check still running exits 3" 3 "^check: still running at $at" \
  env SLOW=3 CHECK_WAIT=1 STAGES=slow MAKE="$work/bin/stop-make" sh "$here/run_state.sh" check state
expect "run_state: a second check at the same head rejoins the running one" 0 "^check: rejoining the check running at $at.*" stop_check "slow"
expect "run_state: a rejoined check ends with the runner's verdict" 0 "^check: every stage passed at $at" tail -1 build/stages/state/check.log
env SLOW=5 CHECK_WAIT=1 STAGES=slow MAKE="$work/bin/stop-make" sh "$here/run_state.sh" check state > /dev/null 2>&1
# HEAD moves only once the runner is in its stage: a commit while it still
# makes its clone refuses the clone, and nothing is left to supersede.
n=0
until state get state stage.slow 2>/dev/null | grep -q '^running ' || [ $n -ge 20 ]; do sleep 1; n=$((n + 1)); done
git_q commit -q --allow-empty -m "chore: newer" -m "$TRAILER"
expect "run_state: a check at a newer head supersedes the running one" 0 "the superseded check: check: stage slow superseded at $at" stop_check "slow"
expect "run_state: the newer check runs at the newer head" 0 "^check: every stage passed at $(git rev-parse --short=12 HEAD)" tail -1 build/stages/state/check.log
# A runner prints its verdict before it drops its clone and pid file: a
# check started meanwhile at the same head waits for it to exit and runs,
# rather than rejoining a finished check.
at=$(git rev-parse --short=12 HEAD)
sh -c 'sleep 2; :' "run_state.sh check-run" > /dev/null 2>&1 &
echo "$! $at" > build/stages/state/check.pid
echo "check: every stage passed at $at" > build/stages/state/check.log
expect "run_state: a check waits for a runner past its verdict instead of rejoining it" 0 "^stage settle: exit 0" stop_check "settle"
expect "run_state: the check after a finishing runner leaves no runner behind" 1 "" test -e build/stages/state/check.pid
# pipeline-lows-a: only a verdict form ends a runner's output; a gone
# runner whose log ends on another "check: " line, such as the escape
# scan's heading before its paths and verdict, is reported lost, so a
# waiter polling between that heading and the verdict keeps waiting.
sh -c ':' "run_state.sh check-run" > /dev/null 2>&1 &
wait $!
echo "$! $at" > build/stages/state/check.pid
echo "check: files outside its clone changed while every stage exited 0, so no pass counts (make toolchain reinstalls a changed toolchain):" > build/stages/state/check.log
expect "run_state: a check log ending on the escape heading holds no verdict" 0 "^the last check: check: stage none killed at $at; read " stop_check "settle"
# run-state-backlog-b: the run state's writer takes a lock directory beside
# the detached runner, holding a pid file; a live holder makes a write wait
# and then refuse, a dead one's lock is taken over, and a write leaves no
# lock behind.
state_lock_dir=build/pipeline/state.json.lock
sleep 30 &
lock_holder=$!
mkdir "$state_lock_dir"
echo "$lock_holder" > "$state_lock_dir/pid"
expect "run_state: a write refuses while a live process holds the run state's lock" 1 "run state of state is locked by pid $lock_holder" env STATE_LOCK_WAIT=1 sh "$here/run_state.sh" set state x.held v
kill "$lock_holder"
wait "$lock_holder" 2> /dev/null
expect "run_state: a write takes over the lock of a process that is gone" 0 "^$" env STATE_LOCK_WAIT=1 sh "$here/run_state.sh" set state x.held v
expect "run_state: the write took over keeps its record" 0 "^v$" state get state x.held
expect "run_state: a write leaves no lock behind" 1 "^$" test -e "$state_lock_dir"
# run-state-backlog-b (security Low (3)): a waiter that read a dead owner
# does not remove the lock another process took in between: the lock it
# moved aside turns out to be live and goes back. The stand-in cat swaps a
# live lock in after the waiter read the dead owner.
sh -c 'exit 0' &
lock_dead=$!
wait "$lock_dead"
sleep 30 &
lock_live=$!
mkdir -p "$work/catbin"
real_cat=$(command -v cat)
cat > "$work/catbin/cat" <<EOF
#!/bin/sh
case "\$1" in
  *state.json.lock/pid)
    if [ ! -e "$work/cat.swapped" ]; then
      $real_cat "\$1"
      echo "$lock_live" > "\$1"
      : > "$work/cat.swapped"
      exit 0
    fi ;;
esac
exec $real_cat "\$@"
EOF
chmod +x "$work/catbin/cat"
mkdir "$state_lock_dir"
echo "$lock_dead" > "$state_lock_dir/pid"
expect "run_state: a waiter does not take a lock a live process retook after it read the dead owner" 1 "run state of state is locked by pid $lock_live" env PATH="$work/catbin:$PATH" STATE_LOCK_WAIT=1 sh "$here/run_state.sh" set state x.race v
expect "run_state: the lock a waiter moved aside and found live is back with its owner" 0 "^$lock_live$" cat "$state_lock_dir/pid"
rm -rf "$state_lock_dir" "$work/cat.swapped"
# run-state-backlog-b (security Low (2)): a writer whose lock a third writer
# took in the gap neither renames its file in nor removes the third's lock.
# The stand-in awk replaces the lock with the live process's after the
# rewrite is built.
mkdir -p "$work/awkbin"
real_awk=$(command -v awk)
cat > "$work/awkbin/awk" <<EOF
#!/bin/sh
$real_awk "\$@"
awk_status=\$?
rm -rf "$PWD/$state_lock_dir"
mkdir "$PWD/$state_lock_dir"
echo "$lock_live" > "$PWD/$state_lock_dir/pid"
exit \$awk_status
EOF
chmod +x "$work/awkbin/awk"
expect "run_state: a writer that lost its lock to a third writer refuses and writes nothing" 1 "lock on the run state of state was lost" env PATH="$work/awkbin:$PATH" sh "$here/run_state.sh" set state x.lost v
expect "run_state: the writer that lost its lock leaves the third writer's lock" 0 "^$lock_live$" cat "$state_lock_dir/pid"
expect "run_state: the writer that lost its lock left the record unset" 0 "^$" state get state x.lost
kill "$lock_live"
wait "$lock_live" 2> /dev/null
rm -rf "$state_lock_dir"
# A runner gone past its trap leaves the make it started in its process
# group; the next check stops that group before it starts its own runner.
lost_child() {
  rm -f "$work/lost.leader" "$work/lost.child"
  setsid -f sh -c 'echo $$ > "$1"; sleep 40 & echo $! > "$2"; wait' lost "$work/lost.leader" "$work/lost.child" > /dev/null 2>&1
  lost_n=0
  while [ ! -s "$work/lost.child" ] && [ $lost_n -lt 25 ]; do sleep 0.2; lost_n=$((lost_n + 1)); done
  lost_leader=$(cat "$work/lost.leader")
  kill -KILL "$lost_leader"
  lost_n=0
  while proc_alive "$lost_leader" && [ $lost_n -lt 25 ]; do sleep 0.2; lost_n=$((lost_n + 1)); done
  echo "$lost_leader $at" > build/stages/state/check.pid
  : > build/stages/state/check.log
  stop_check "settle" > /dev/null 2>&1
  lost_pid=$(cat "$work/lost.child")
  lost_n=0
  while proc_alive "$lost_pid" && [ $lost_n -lt 15 ]; do sleep 0.2; lost_n=$((lost_n + 1)); done
  if proc_alive "$lost_pid"; then echo alive; kill -KILL "$lost_pid"; else echo gone; fi
}
expect "run_state: a check that finds its runner gone stops the processes the runner left" 0 "^gone$" lost_child
# run-state-backlog-b (security Low (5)): a pid of 0 in the pid file is not
# a runner; the group signal it would make hits the waiter's own group, so
# the check, which runs in a session of its own here, must survive it.
group_zero() {
  rm -f "$work/gz.status"
  echo "0 $at" > build/stages/state/check.pid
  : > build/stages/state/check.log
  setsid -f sh -c 'env CHECK_JOBS=1 STAGES="settle" MAKE="$1" MOVE_IN="$2" TMPDIR="$3" sh "$4" check state > /dev/null 2>&1; echo $? > "$5"' gz "$work/bin/stop-make" "$work/state" "$work/checks" "$here/run_state.sh" "$work/gz.status"
  gz_n=0
  while [ ! -s "$work/gz.status" ] && [ $gz_n -lt 150 ]; do sleep 0.2; gz_n=$((gz_n + 1)); done
  if [ -s "$work/gz.status" ]; then echo survived; else echo killed; fi
}
expect "run_state: a pid file naming pid 0 does not make the check signal its own process group" 0 "^survived$" group_zero
# The wait on a runner is bounded by the clock (RUNNER_WAIT, 30 seconds),
# not by a count of pauses, so a sleep taking whole seconds only waits no
# longer than it says.
mkdir -p "$work/wholebin"
real_sleep=$(command -v sleep)
cat > "$work/wholebin/sleep" <<EOF
#!/bin/sh
case "\$1" in *.*) exit 1 ;; esac
exec $real_sleep "\$@"
EOF
chmod +x "$work/wholebin/sleep"
wait_secs() {
  sh -c 'sleep 25' "run_state.sh check-run" > /dev/null 2>&1 &
  wait_runner=$!
  echo "$wait_runner $at" > build/stages/state/check.pid
  echo "check: every stage passed at $at" > build/stages/state/check.log
  wait_start=$(date +%s)
  PATH="$work/wholebin:$PATH" RUNNER_WAIT=3 sh "$here/run_state.sh" check state > /dev/null 2>&1
  if [ $(( $(date +%s) - wait_start )) -lt 15 ]; then echo bounded; else echo long; fi
  kill "$wait_runner" 2> /dev/null
  rm -f build/stages/state/check.pid
}
expect "run_state: the wait on a runner ends at its limit by the clock under a whole-second sleep" 0 "^bounded$" wait_secs
# The workflow reruns a check whose verdict says it did not finish, and
# sends only a failure to a fix round: its RERUN_WORDS are this script's.
rerun=$(grep -E '^const RERUN_WORDS = ' "$here/../.claude/workflows/deliver-change.js")
for word in killed superseded escaped running none; do
  expect "run_state: the workflow reruns a $word check with no fix round" 0 "[(|]$word[|)]" echo "$rerun"
done
expect "run_state: the workflow sends only a failed check to a fix round" 1 "^0$" sh -c 'printf "%s\n" "$1" | grep -c -E "failed|passed"' _ "$rerun"
state phase state report > /dev/null
expect "run_state: phase accepts report" 0 "^$(git rev-parse --short=12 HEAD)$" state get state phase.report
expect "run_state: status names the running change and its next phase" 0 "next phase: plan" state status
expect "run_state: set refuses a review record" 1 "refused: review.security" state set state review.security "pass abc"
expect "run_state: set refuses a phase record" 1 "refused: phase.plan" state set state phase.plan abc
expect "run_state: set refuses a stage record" 1 "refused: stage.lint" state set state stage.lint "0 1s abc now"
# A newline, carriage return, or other control character in a key or value
# would write a line of its own: every command refuses it, and no forged
# review.security or phase.merge line reaches the file.
nl='
'
cr=$(printf '\r')
at_head=$(git rev-parse --short=12 HEAD)
forged_review="x\": \"y\",$nl  \"review.security\": \"pass $at_head"
forged_phase="y\",$nl  \"phase.merge\": \"$at_head"
expect "run_state: set refuses a forged review line in its key" 1 "the key holds a control character" state set state "$forged_review" v
expect "run_state: set refuses a forged phase line in its value" 1 "the value of note holds a control character" state set state note "$forged_phase"
expect "run_state: set refuses a carriage return" 1 "the value of note holds a control character" state set state note "a${cr}b"
expect "run_state: set refuses a key that is not a run state key" 1 "not a run state key: Review" state set state 'Review' v
expect "run_state: metric refuses a forged line in its name" 1 "not a metric name" state metric state "x$nl  \"review.security\"=1"
expect "run_state: metric refuses a forged line in its value" 1 "not a metric value" state metric state "rework=1${nl}phase.merge=2"
expect "run_state: note refuses a forged line in its kind" 1 "the kind is lowercase" state note state "retro${nl}x" text
expect "run_state: note refuses a forged line in its text" 1 "the value of note[.]1 holds a control character" state note state retro "$forged_phase"
expect "run_state: review refuses a forged line in its summary" 1 "the value of review[.]quality holds a control character" state review state quality pass "$forged_review"
expect "run_state: stage refuses a forged line in its name" 1 "the key holds a control character" state stage state "s$nl  \"phase.merge\": \"x" true
expect "run_state: init refuses a forged line in its branch" 1 "the branch holds a control character" state init forged "chore/forged$nl  \"review.security\": \"pass"
expect "run_state: init refuses a control character in the change name" 1 "not a change name" state init "forged${cr}" chore/forged
expect "run_state: no forged line reached the file" 0 "^0$" sh -c "grep -c -E '^  \"(review[.]security|phase[.]merge)\"' build/pipeline/state.json; true"
expect "run_state: a refused init writes no state" 1 "" test -e build/pipeline/forged.json
expect "run_state: phase refuses a name not in the list" 1 "not a phase: deploy" state phase state deploy
expect "run_state: phase refuses a commit that is not hexadecimal" 1 "not a commit: HEAD" state phase state plan HEAD
expect "run_state: phase refuses a commit that does not exist" 1 "not a commit: 0000000" state phase state plan 0000000
base_commit=$(git rev-parse --short=12 HEAD)
echo more >> README.md
commit "chore: more"
state phase state plan "$(git rev-parse --short=7 HEAD~1)" > /dev/null
expect "run_state: phase records the given commit at twelve digits" 0 "^$base_commit$" state get state phase.plan
expect "run_state: review refuses an unknown kind" 1 "not a review kind: style" state review state style pass "x"
state review state quality blocked "blocking=1" > /dev/null
expect "run_state: a blocked review records no phase" 0 "^$" state get state phase.quality
state review state quality pass "blocking=0 advisory=2" "$base_commit" > /dev/null
expect "run_state: review records the given commit" 0 "^pass $base_commit blocking=0 advisory=2$" state get state review.quality
expect "run_state: a passed review records its phase at that commit" 0 "^$base_commit$" state get state phase.quality
expect "run_state: a diff review refuses a not-run result" 1 "pass or blocked, not not-run" state review state security not-run "no result"
state review state periodic-security not-run "no result after the retry" > /dev/null
expect "run_state: a periodic security review without a result is recorded as not run" 0 "^not-run [0-9a-f]* no result after the retry$" state get state review.periodic-security
expect "run_state: a periodic review not run records no phase" 0 "^$" state get state phase.periodic-security
state review state periodic-quality partial "blocking=0 advisory=1 not_reviewed=13,14" "$base_commit" > /dev/null
expect "run_state: a partial periodic review names what it did not review" 0 "^partial $base_commit blocking=0 advisory=1 not_reviewed=13,14$" state get state review.periodic-quality
expect "run_state: a partial periodic review records no phase" 0 "^$" state get state phase.periodic-quality
expect "run_state: a periodic review refuses another result" 1 "pass, blocked, partial, or not-run, not skipped" state review state periodic-security skipped "x"
# The scope of a fix round's quality review: the fix since the reviewed
# commit stays within the files the findings name, tests, and records.
reviewed_at=$(git rev-parse --short=12 HEAD)
echo fix >> tools/base.sh
echo fix > test/fix.rb
mkdir -p openspec/changes/c
echo "- [x] 1.1" > openspec/changes/c/tasks.md
commit "fix: a named file"
expect "run_state: scope allows a fix of the named files and tests" 0 "^fix: review only git diff $reviewed_at HEAD" state scope state "$reviewed_at" README.md tools/base.sh
expect "run_state: scope falls back for a file the findings do not name" 1 "^branch: tools/base.sh changed since $reviewed_at" state scope state "$reviewed_at" README.md
expect "run_state: scope falls back without named files" 1 "^branch: tools/base.sh" state scope state "$reviewed_at"
expect "run_state: scope falls back when nothing changed" 1 "^branch: nothing changed" state scope state "$(git rev-parse --short=12 HEAD)" tools/base.sh
expect "run_state: scope refuses a commit that is not one" 1 "not a commit: HEAD" state scope state HEAD tools/base.sh
expect "run_state: scope refuses a path with a parent step" 1 "not a plain relative path: tools/[.][.]/x" state scope state "$reviewed_at" tools/../x
git_q mv tools/base.sh test/base.sh
commit "chore: move a named file under test"
expect "run_state: scope counts both paths of a rename" 0 "^fix: " state scope state "$reviewed_at" tools/base.sh
expect "run_state: scope falls back for a rename the findings do not name" 1 "^branch: tools/base.sh" state scope state "$reviewed_at" README.md
git_q mv test/base.sh tools/base.sh
commit "chore: move it back"
# An advisory-only round stands on the check and security review of an
# earlier commit only when the fix since it changed records alone, the
# paths the merge gates settle a pass across (review-lite).
settle_at=$(git rev-parse --short=12 HEAD)
echo "spec text" >> openspec/changes/c/tasks.md
mkdir -p docs/findings
echo "### an advisory" >> docs/findings/settle.md
commit "docs: answer an advisory in the records"
expect "run_state: settled passes a records-only diff" 0 "^settled: only records changed from $settle_at to $(git rev-parse --short=12 HEAD): docs/findings/settle.md openspec/changes/c/tasks.md$" state settled state "$settle_at"
mkdir -p docs/backlog/carat/adapters
echo "### a settled entry" >> docs/backlog/carat/adapters/tab_bar.rb.md
commit "docs: an entry in the backlog folder"
expect "run_state: settled passes a records-only diff in the backlog folder" 0 "^settled: only records changed from $settle_at to $(git rev-parse --short=12 HEAD): docs/backlog/carat/adapters/tab_bar[.]rb[.]md docs/findings/settle.md openspec/changes/c/tasks.md$" state settled state "$settle_at"
echo "more" >> openspec/changes/c/tasks.md
expect "run_state: settled refuses a dirty tree" 1 "^unsettled: tracked files differ from HEAD" state settled state "$settle_at"
git_q checkout -- openspec/changes/c/tasks.md
expect "run_state: settled refuses a round with nothing changed" 1 "^unsettled: nothing changed since" state settled state "$(git rev-parse --short=12 HEAD)"
settle_at=$(git rev-parse --short=12 HEAD)
echo "a docs line" >> README.md
commit "docs: answer an advisory in the readme"
expect "run_state: settled refuses a docs change outside the records" 1 "^unsettled: README.md changed since $settle_at outside the records" state settled state "$settle_at"
settle_at=$(git rev-parse --short=12 HEAD)
echo "# a comment" >> tools/base.sh
commit "chore: answer an advisory in code"
expect "run_state: settled refuses a code change" 1 "^unsettled: tools/base.sh changed since $settle_at outside the records" state settled state "$settle_at"
settle_at=$(git rev-parse --short=12 HEAD)
echo "# goals" > docs/goals.md
commit "docs: change the goals"
expect "run_state: settled refuses an instruction record" 1 "^unsettled: docs/goals.md changed since $settle_at outside the records" state settled state "$settle_at"
git_q rm -q docs/goals.md
commit "docs: drop the goals"
settle_at=$(git rev-parse --short=12 HEAD)
[ ! -f docs/sprints.tsv ] || cp docs/sprints.tsv "$work/sprints.keep"
printf 'sprint-0\t1\n' >> docs/sprints.tsv
commit "docs: append a sprint row"
expect "run_state: settled refuses the sprints file" 1 "^unsettled: docs/sprints.tsv changed since $settle_at outside the records" state settled state "$settle_at"
if [ -f "$work/sprints.keep" ]; then mv "$work/sprints.keep" docs/sprints.tsv; else git_q rm -q docs/sprints.tsv; fi
commit "chore: drop the sprint row"
orphan=$(git_q commit-tree -m orphan "$(git rev-parse HEAD^{tree})" | cut -c1-12)
expect "run_state: settled refuses a commit that is no ancestor" 1 "^unsettled: $orphan is not an ancestor of HEAD" state settled state "$orphan"
expect "run_state: settled refuses a commit that is not one" 1 "not a commit: HEAD" state settled state HEAD
# An advisory a later round repeats is noted once.
state note state quality-advisory "abc1234def01 tools/x.sh:3 a \"quoted\" reason; fix: an outline" > /dev/null
expect "run_state: note keeps one advisory across commits" 0 "already recorded" state note state quality-advisory "0123456789ab tools/x.sh:3 a \"quoted\" reason; fix: an outline"
expect "run_state: one note holds the repeated advisory" 0 "^1$" sh -c "grep -c 'tools/x.sh:3 a' build/pipeline/state.json"
state note state quality-advisory "0123456789ab tools/x.sh:4 another reason; fix: an outline" > /dev/null
expect "run_state: note records another advisory" 0 "^1$" sh -c "grep -c 'tools/x.sh:4 another' build/pipeline/state.json"
state note state quality-blocking "0123456789ab tools/x.sh:3 a reason; fix: an outline" > /dev/null
state note state quality-blocking "abc1234def01 tools/x.sh:3 a reason; fix: an outline" > /dev/null
expect "run_state: note keeps a blocking finding at each commit" 0 "^2$" sh -c "grep -c 'quality-blocking [0-9a-f]* tools/x.sh:3' build/pipeline/state.json"
# A text whose first word is made of hex letters is no commit on either side.
state note state quality-advisory "add a reason; fix: an outline" > /dev/null
expect "run_state: note keeps one advisory starting with a hex word" 0 "already recorded" state note state quality-advisory "add a reason; fix: an outline"
expect "run_state: note matches a hex word after a commit" 0 "already recorded" state note state quality-advisory "0123456789ab add a reason; fix: an outline"
# sprint-close-lows: a /sprint rerun records each security finding of the
# reviewer's result again; an identical text is one note, while a disputed
# note quoting the finding and another finding are still recorded.
state note state security "High (9) tools/x.sh:3 a \"quoted\" \\ title; fix: an outline" > /dev/null
expect "run_state: a rerun's security note is recorded once" 0 "already recorded" state note state security "High (9) tools/x.sh:3 a \"quoted\" \\ title; fix: an outline"
state note state security "disputed: no caller; High (9) tools/x.sh:3 a \"quoted\" \\ title; fix: an outline" > /dev/null
state note state security "High (9) tools/x.sh:4 another title; fix: an outline" > /dev/null
expect "run_state: a disputed security note beside its finding is still recorded" 0 "^1 1 1$" \
  sh -c 'echo "$(grep -c "\"security High (9) tools/x.sh:3 a" build/pipeline/state.json) $(grep -c "\"security disputed: no caller; High (9) tools/x.sh:3" build/pipeline/state.json) $(grep -c "\"security High (9) tools/x.sh:4 another" build/pipeline/state.json)"'
# sprint-guard-lows: the planner's quality notes (kind quality) of a /sprint
# rerun after a partial review are one note too, a differing text another.
state note state quality "tools/x.sh:3 a quality finding; fix: an outline" > /dev/null
expect "run_state: a rerun's quality note is recorded once" 0 "the quality finding is already recorded" state note state quality "tools/x.sh:3 a quality finding; fix: an outline"
state note state quality "tools/x.sh:4 another quality finding; fix: an outline" > /dev/null
expect "run_state: a quality note records once and a different quality note again" 0 "^1 1$" \
  sh -c 'echo "$(grep -c "\"quality tools/x.sh:3 a quality finding" build/pipeline/state.json) $(grep -c "\"quality tools/x.sh:4 another" build/pipeline/state.json)"'

# The compile stages skip the code they last passed while their outputs
# are the ones that pass left; a change to the code they read, to their
# outputs, or a failure runs them again.
fresh compiled
mkdir -p carat
echo code > carat/x.rb
echo budget > tools/analysis_budget.sh
commit "feat: code"
state init compiled chore/compiled > /dev/null
cat > "$work/bin/build-make" <<'EOF'
#!/bin/sh
for arg in "$@"; do
  case "$arg" in
    S=dev-build) mkdir -p build/dev && echo editor > build/dev/carat && echo report > build/dev/carat.timing; sleep "${BUILD_SLEEP:-0}" ;;
    S=test-build) mkdir -p build/test && echo runner > build/test/run_all && echo report > build/test/run_all.timing; sleep "${BUILD_SLEEP:-0}"; exit "${FAIL_TB:-0}" ;;
  esac
done
exit 0
EOF
chmod +x "$work/bin/build-make"
compile_check() {
  env STAGES="a dev-build test-build diagnose" MAKE="$work/bin/build-make" "$@" sh "$here/run_state.sh" check compiled
}
compile_check > "$work/compiled.out" 2>&1
expect "run_state: check runs the compile stages on code it never passed" 0 "^stage dev-build: exit 0" cat "$work/compiled.out"
echo tooling >> tools/base.sh
echo notes > docs/notes.md
commit "chore: tooling"
compile_check > "$work/compiled.out" 2>&1
expect "run_state: check skips a compile stage on the code it passed" 0 "^stage dev-build: passed on the same code .* skipped" cat "$work/compiled.out"
expect "run_state: a tooling commit keeps the code key, diagnose runs again" 0 "^stage diagnose: exit 0" cat "$work/compiled.out"
expect "run_state: check runs the other stages on a tooling commit" 0 "^stage a: exit 0" cat "$work/compiled.out"
expect "run_state: a skipped compile stage passes at the head" 0 "^0 0s $(git rev-parse --short=12 HEAD) [^ ]+ compiled-[0-9a-f]{12}$" state get compiled stage.test-build
expect "run_state: check carries the compile outputs out of its clone" 0 "^runner$" cat build/stages/compiled/carry/test/run_all
# A pass is keyed by the make command that ran it: a check under another
# command (MAKE=true records a pass of a stage that never ran) skips no run
# the first command's pass backs; the key of dev-build leaves out test/
# and bench/, which it never compiles.
cp "$work/bin/build-make" "$work/bin/other-make"
compile_check MAKE="$work/bin/other-make" > "$work/compiled.out" 2>&1
expect "run_state: a compile pass under one make command is not skipped under another" 0 "^stage dev-build: exit 0" cat "$work/compiled.out"
compile_check > "$work/compiled.out" 2>&1
mkdir -p test bench
echo t > test/key_case.rb
echo b > bench/key_case.rb
commit "test: a test and a benchmark file"
compile_check > "$work/compiled.out" 2>&1
expect "run_state: dev-build keeps its code key across a commit to test/ and bench/" 0 "^stage dev-build: passed on the same code" cat "$work/compiled.out"
expect "run_state: test-build runs again after a commit to test/" 0 "^stage test-build: exit 0" cat "$work/compiled.out"
echo rebuilt > build/stages/compiled/carry/test/run_all
compile_check > "$work/compiled.out" 2>&1
expect "run_state: check runs a compile stage whose outputs changed" 0 "^stage test-build: exit 0" cat "$work/compiled.out"
expect "run_state: check keeps the skip of a stage whose outputs did not change" 0 "^stage dev-build: passed on the same code" cat "$work/compiled.out"
echo more code > carat/x.rb
commit "feat: more code"
compile_check > "$work/compiled.out" 2>&1
expect "run_state: check runs a compile stage after a code change" 0 "^stage diagnose: exit 0" cat "$work/compiled.out"
# A stage that passed while the check stopped on a failing one is noted
# as compiled too (both end within one pause, test-build is reaped first).
echo stopped check > carat/x.rb
commit "feat: a code change for the stopped check"
expect "run_state: a check stopped by a failing stage fails on it" 1 "stage test-build failed" compile_check STAGES="test-build dev-build" FAIL_TB=1 BUILD_SLEEP=0.1
compile_check STAGES="dev-build" > "$work/compiled.out" 2>&1
expect "run_state: a compile stage that passed while the check stopped is skipped on the same code" 0 "^stage dev-build: passed on the same code" cat "$work/compiled.out"
# A runner started with a CHECK_JOBS it refuses (check-run, which the waiter
# only reaches past its own refusal) leaves the compile records as they were:
# the refusal comes before any record is cleared.
echo refused jobs > carat/x.rb
commit "feat: code for the refused check"
env STAGES="dev-build" CHECK_JOBS=0 MAKE="$work/bin/build-make" sh "$here/run_state.sh" check-run compiled > /dev/null 2>&1
expect "run_state: a runner refusing its CHECK_JOBS leaves the compile records as they were" 0 "^1$" sh -c 'grep -c "^dev-build " build/pipeline/compiled'
echo even more code > carat/x.rb
commit "feat: even more code"
expect "run_state: a compile stage can fail" 1 "stage test-build failed" compile_check FAIL_TB=1
compile_check > "$work/compiled.out" 2>&1
expect "run_state: a failed compile stage keeps no pass" 0 "^stage test-build: exit 0" cat "$work/compiled.out"
expect "run_state: the stage before the failure keeps its pass" 0 "^stage dev-build: passed on the same code" cat "$work/compiled.out"
echo budget again > tools/analysis_budget.sh
commit "chore: the analysis budget"
compile_check > "$work/compiled.out" 2>&1
expect "run_state: check runs a compile stage after a change to the script it runs" 0 "^stage dev-build: exit 0" cat "$work/compiled.out"
echo pattern > tools/spinel_warnings.sh
commit "chore: the warning check"
compile_check > "$work/compiled.out" 2>&1
expect "run_state: check runs a compile stage after a change to the warning check" 0 "^stage diagnose: exit 0" cat "$work/compiled.out"
# The metrics stage writes its figures in the clone, where METRICS_OUT is
# unset; the check copies them to the delivery clone's METRICS_OUT, which
# bench and the benchmark read.
cat > "$work/bin/metrics-make" <<'EOF'
#!/bin/sh
for arg in "$@"; do
  case "$arg" in
    S=metrics) [ -z "$METRICS_OUT" ] || exit 3; mkdir -p build/metrics && printf 'rounds\t7\n' > build/metrics/current.tsv ;;
  esac
done
exit 0
EOF
chmod +x "$work/bin/metrics-make"
env STAGES="metrics" MAKE="$work/bin/metrics-make" METRICS_OUT="$work/metrics/out.tsv" sh "$here/run_state.sh" check compiled > "$work/compiled.out" 2>&1
expect "run_state: check runs the metrics stage in its clone without METRICS_OUT" 0 "^stage metrics: exit 0" cat "$work/compiled.out"
expect "run_state: check copies the clone's metrics to METRICS_OUT" 0 "^rounds	7$" cat "$work/metrics/out.tsv"
# lane-isolation: without METRICS_OUT, a check run from the main checkout
# while the change's lane exists copies them under the lane.
mkdir -p tmp/.lane-compiled
rm -rf build/metrics
env STAGES="metrics" MAKE="$work/bin/metrics-make" METRICS_OUT= sh "$here/run_state.sh" check compiled > "$work/compiled.out" 2>&1
expect "run_state: a check's metrics land under the change's lane" 0 "^rounds	7 none$" \
  sh -c 'echo "$(cat tmp/.lane-compiled/build/metrics/current.tsv) $([ -e build/metrics ] && echo main || echo none)"'
rm -rf tmp/.lane-compiled
rm -rf "$work/compiled.out" "$work/metrics"

fresh pushing
git_q init -q --bare "$work/origin.git"
git_q remote add origin "$work/origin.git"
git_q push -q origin main 2>/dev/null
state init pushing chore/pushing > /dev/null
echo more >> README.md
commit "chore: more"
# A run keeps its unpushed commits on its local branch; no backup ref is
# pushed before the branch.
expect "run_state: backup is no longer a command" 2 "" state backup pushing
expect "run_state: restore is no longer a command" 2 "" state restore pushing
# lane-isolation: a lane queue over its budget at HEAD never reaches CI.
awk 'BEGIN { for (i = 0; i < 140; i++) printf "%079d\n", 0 }' > docs/queue-backlog.md
commit "docs: an over-budget backlog queue"
expect "run_state: push refuses a lane queue over its budget at HEAD" 1 "push: refused: docs/queue-backlog[.]md is 11200 bytes at HEAD, 207 over the backlog lane's budget of 10993" \
  env BASE=main STAGES=lint sh "$here/run_state.sh" push pushing
rm docs/queue-backlog.md
commit "docs: no backlog queue"
echo scratch > scratch.err
expect "run_state: push refuses an untracked file outside the ignored paths" 1 "push: refused: untracked file[(]s[)] outside the ignored paths: scratch[.]err" \
  env BASE=main STAGES=lint sh "$here/run_state.sh" push pushing
rm scratch.err
expect "run_state: push refuses before the checks and the review" 1 "pre-push gates failed" \
  env BASE=main STAGES=lint sh "$here/run_state.sh" push pushing
expect "run_state: a refused push counts a gate failure" 0 "^1$" state get pushing gates_failed
sh "$here/run_state.sh" gated pushing pass > /dev/null
state stage pushing lint true > /dev/null
state phase pushing check > /dev/null
state review pushing security pass "no finding" > /dev/null
expect "run_state: push passes the gates and pushes" 0 "ok   security" \
  env BASE=main STAGES=lint sh "$here/run_state.sh" push pushing
expect "run_state: a push is counted" 0 "^1$" state get pushing pushes
expect "run_state: push clears a gated marker recorded before it" 0 "^none$" state get pushing gated
expect "run_state: push records the full sha as pushed" 0 "^full$" \
  sh -c 'p=$(sh "$1/run_state.sh" get pushing pushed) && [ "$p" = "$(git rev-parse HEAD)" ] && [ ${#p} -eq 40 ] && echo full' _ "$here"
expect "run_state: a second push is refused" 1 "refused: 1 push" \
  env BASE=main STAGES=lint sh "$here/run_state.sh" push pushing
expect "run_state: a CI fix push needs a red CI run" 1 "needs a red CI run" \
  env BASE=main STAGES=lint sh "$here/run_state.sh" push pushing --ci-fix
state set pushing ci "red $(state get pushing pushed)" > /dev/null
expect "run_state: a CI fix allows one more push" 0 "ok   pushes|ok   stages" \
  env BASE=main STAGES=lint sh "$here/run_state.sh" push pushing --ci-fix
# A resume past the push fixing a blocking review pushes once more, once a
# run (rework-guards).
expect "run_state: a review fix push needs a recorded push other than the head" 1 "needs a recorded push other than HEAD" \
  env BASE=main STAGES=lint sh "$here/run_state.sh" push pushing --review-fix
echo fix >> README.md
commit "chore: a review fix"
state stage pushing lint true > /dev/null
state phase pushing check > /dev/null
state review pushing security pass "no finding" > /dev/null
expect "run_state: a review fix allows one more push" 0 "ok   pushes|ok   stages" \
  env BASE=main STAGES=lint sh "$here/run_state.sh" push pushing --review-fix
expect "gates: pushes allow one review fix" 0 "3 push[(]es[)], 1 CI fix[(]es[)], 1 review fix[(]es[)], 0 main-moved" gates pushes
# A rewrite of pr.md the text review blocked pushes once a run (--pr-text),
# which needs no red CI.
expect "run_state: a pull request text push needs a recorded push other than the head" 1 "needs a recorded push other than HEAD" \
  env BASE=main STAGES=lint sh "$here/run_state.sh" push pushing --pr-text
# It rewrites the archived pr.md and nothing else.
echo text >> README.md
commit "docs: rewrite the pull request text and the readme"
state stage pushing lint true > /dev/null
state phase pushing check > /dev/null
state review pushing security pass "no finding" > /dev/null
expect "run_state: a pull request text push refuses a commit that edits another file" 1 "rewrites only the archived pr[.]md of pushing, not README[.]md" \
  env BASE=main STAGES=lint sh "$here/run_state.sh" push pushing --pr-text
git_q reset -q --hard HEAD~1
mkdir -p openspec/changes/archive/2026-01-01-pushing
echo text > openspec/changes/archive/2026-01-01-pushing/pr.md
commit "docs: rewrite the pull request text"
state stage pushing lint true > /dev/null
state phase pushing check > /dev/null
state review pushing security pass "no finding" > /dev/null
expect "run_state: a pull request text push is allowed without a red CI" 0 "ok   pushes|ok   stages" \
  env BASE=main STAGES=lint sh "$here/run_state.sh" push pushing --pr-text
expect "run_state: a pull request text push is counted" 0 "^1$" state get pushing pr_text_fixes
expect "gates: pushes allow one pull request text push" 0 "4 push[(]es[)], 1 CI fix[(]es[)], 1 review fix[(]es[)], 0 main-moved push[(]es[)], 1 pull request text" gates pushes
echo more >> openspec/changes/archive/2026-01-01-pushing/pr.md
commit "docs: a second rewrite"
expect "run_state: a second pull request text push is refused" 1 "refused: 1 pull request text push[(]es[)] made; one is allowed a run" \
  env BASE=main STAGES=lint sh "$here/run_state.sh" push pushing --pr-text
state set pushing pr_text_fixes 2 > /dev/null
expect "gates: pushes refuse a second pull request text push" 1 "2 pull request text pushes; one is allowed a run" gates pushes
state set pushing pr_text_fixes 1 > /dev/null
echo again >> README.md
commit "chore: a second review fix"
expect "run_state: a second review fix push is refused" 1 "refused: 1 review fix push" \
  env BASE=main STAGES=lint sh "$here/run_state.sh" push pushing --review-fix
state set pushing review_fixes 2 > /dev/null
expect "gates: pushes refuse a second review fix" 1 "2 review fix pushes; one is allowed a run" gates pushes
state set pushing review_fixes 1 > /dev/null
# A merge refused because main moved (merge-main-path): merge-main, the
# check, and one main-moved push a run, counted by push and the gates.
expect "run_state: a push of an unknown kind is refused" 1 "unknown push kind: --force" \
  env BASE=main STAGES=lint sh "$here/run_state.sh" push pushing --force
pushing_branch=$(git symbolic-ref --short HEAD)
main_moves() {
  git_q checkout -q main && echo "$1" > "$1.txt" && commit "chore: main moved" && git_q checkout -q "$pushing_branch"
}
main_moves main-one
expect "run_state: a main-moved push needs a head holding the moved main" 1 "needs a HEAD holding main that the recorded push does not" \
  env BASE=main STAGES=lint sh "$here/run_state.sh" push pushing --main-moved
reviewed_at=$(git rev-parse HEAD)
expect "run_state: merge-main takes in the moved main before the main-moved push" 0 "^merge-main: merged main into $pushing_branch" \
  env BASE=main sh "$here/run_state.sh" merge-main pushing
expect "run_state: moved keeps the reviews when the merge changed no file of the change" 0 "^moved: the change is the same at [0-9a-f]{12} as at [0-9a-f]{12}: .*its reviews stand$" \
  env BASE=main sh "$here/run_state.sh" moved pushing "$reviewed_at"
state stage pushing lint true > /dev/null
state phase pushing check > /dev/null
state review pushing security pass "no finding" > /dev/null
expect "run_state: a moved-main merge is pushed once as a main-moved push" 0 "ok   pushes|ok   stages" \
  env BASE=main STAGES=lint sh "$here/run_state.sh" push pushing --main-moved
expect "run_state: a main-moved push is counted" 0 "^1$" state get pushing main_moved
expect "gates: pushes allow one main-moved push" 0 "5 push[(]es[)], 1 CI fix[(]es[)], 1 review fix[(]es[)], 1 main-moved push" gates pushes
echo changed >> README.md
commit "chore: an edit of a file of the change"
expect "run_state: moved reruns the reviews when a file of the change changed" 1 "^moved: the merge changed files of the change: README[.]md; the reviews run again" \
  env BASE=main sh "$here/run_state.sh" moved pushing "$reviewed_at"
main_moves main-two
env BASE=main sh "$here/run_state.sh" merge-main pushing > /dev/null
expect "run_state: a second main-moved push in one run is refused" 1 "refused: 1 main-moved push[(]es[)] made; one is allowed a run" \
  env BASE=main STAGES=lint sh "$here/run_state.sh" push pushing --main-moved
state set pushing main_moved 2 > /dev/null
expect "gates: pushes refuse a second main-moved push" 1 "2 main-moved pushes; one is allowed a run" gates pushes

# moved-review-carry: the reviews carry only when HEAD matches the new main
# in every file the change never touched, the names compared as text and a
# failing git diff running them again; a carried review is recorded only
# at the head of the moved record, which moved's exit-0 path alone writes.
pushing_dir=$(pwd)
fresh carry
state init carry chore/carry > /dev/null
carry_base=$(git rev-parse HEAD)
echo edit >> README.md
echo "echo own" > tools/own.sh
commit "chore: the change"
carry_reviewed=$(git rev-parse HEAD)
state review carry quality pass "blocking=0" "$carry_reviewed" > /dev/null
state review carry security pass "blocking=0" "$carry_reviewed" > /dev/null
git_q checkout -q main && echo "echo fixed" > tools/base.sh && commit "fix: a main-only security fix" && git_q checkout -q chore/carry
git_q merge -q --no-edit main
expect "run_state: moved keeps the reviews when HEAD matches main outside the change" 0 "^moved: the change is the same at [0-9a-f]{12} as at [0-9a-f]{12}: .*its reviews stand$" \
  env BASE=main sh "$here/run_state.sh" moved carry "$carry_reviewed"
expect "run_state: moved records the head and the reviewed commit on its exit-0 path" 0 "^$(git rev-parse HEAD) $carry_reviewed$" state get carry moved
expect "run_state: a carried review is recorded after moved exits 0" 0 "" state review carry quality pass "blocking=0 carried=1"
expect "run_state: set refuses the moved record" 1 "refused: moved is written only by its own command" state set carry moved "$(git rev-parse HEAD) $carry_reviewed"
# A moved record not tied to the commit the review passed at backs no
# carry: moved run at the head against itself, which always exits 0, and a
# review that did not pass at the reviewed commit.
expect "run_state: moved at the head against itself exits 0 and records the head twice" 0 "^$(git rev-parse HEAD) $(git rev-parse HEAD)$" \
  sh -c 'env BASE=main sh "$1/run_state.sh" moved carry "$(git rev-parse HEAD)" > /dev/null && sh "$1/run_state.sh" get carry moved' _ "$here"
expect "run_state: a carried review is refused when moved compared the head with itself" 1 "needs tools/run_state[.]sh moved to have exited 0 at that commit against the commit review[.]security passed at" \
  state review carry security pass "blocking=0 carried=1"
state review carry security blocked "blocking=1" "$carry_reviewed" > /dev/null
env BASE=main sh "$here/run_state.sh" moved carry "$carry_reviewed" > /dev/null
expect "run_state: a carried review is refused when the review did not pass at the reviewed commit" 1 "needs tools/run_state[.]sh moved to have exited 0 at that commit against the commit review[.]security passed at" \
  state review carry security pass "blocking=0 carried=1"
state review carry security pass "blocking=0" "$carry_reviewed" > /dev/null
# A merge that puts a main-only file back to its old text (a landed fix).
git_q checkout -q -b chore/carry-revert "$carry_reviewed"
git_q merge -q --no-commit main > /dev/null 2>&1
git_q checkout -q "$carry_base" -- tools/base.sh
commit "chore: a merge of main reverting its fix"
expect "run_state: moved reruns the reviews when the merge reverted a main-only file" 1 "^moved: HEAD differs from main in files the change never touched: tools/base[.]sh; the reviews run again at [0-9a-f]{12}$" \
  env BASE=main sh "$here/run_state.sh" moved carry "$carry_reviewed"
expect "run_state: moved leaves no record when the merge reverted a main-only file" 0 "^$" state get carry moved
expect "run_state: a carried review is refused without moved at the head" 1 "review: refused: a carried review at [0-9a-f]{12} needs tools/run_state[.]sh moved to have exited 0" \
  state review carry security pass "blocking=0 carried=1"
# A file of the change named like a pathspec is compared literally.
git_q checkout -q -b chore/carry-pathspec "$carry_reviewed"
echo odd > ':(exclude)tools'
commit "chore: a file named like a pathspec"
carry_odd=$(git rev-parse HEAD)
git_q merge -q --no-edit main
echo "echo own two" > tools/own.sh
commit "chore: an edit of a file of the change"
expect "run_state: moved compares a file named like a pathspec literally" 1 "^moved: the merge changed files of the change: tools/own[.]sh; the reviews run again" \
  env BASE=main sh "$here/run_state.sh" moved carry "$carry_odd"
expect "run_state: moved leaves no record when a file of the change changed" 0 "^$" state get carry moved
# A branch commit to an instruction record after the pass counts as a
# file of the change, so no review is carried across it.
git_q checkout -q -b chore/carry-goals "$carry_reviewed"
mkdir -p docs && echo "goals edited" > docs/goals.md
commit "docs: an instruction record edited after the pass"
git_q merge -q --no-edit main
expect "run_state: moved reruns the reviews when an instruction record changed after the pass" 1 "^moved: the merge changed files of the change: docs/goals[.]md; the reviews run again" \
  env BASE=main sh "$here/run_state.sh" moved carry "$carry_reviewed"
expect "run_state: moved leaves no record when an instruction record changed after the pass" 0 "^$" state get carry moved
# A failing git diff runs the reviews again and drops the record.
git_q checkout -q chore/carry
env BASE=main sh "$here/run_state.sh" moved carry "$carry_reviewed" > /dev/null
mkdir -p "$work/faildiff"
printf '#!/bin/sh\n[ "$1" = diff ] && exit 128\nexec "%s" "$@"\n' "$(command -v git)" > "$work/faildiff/git"
chmod +x "$work/faildiff/git"
expect "run_state: moved reruns the reviews when git diff fails" 1 "^moved: git diff failed comparing [0-9a-f]{12}, HEAD, and main; the reviews run again at [0-9a-f]{12}$" \
  env BASE=main PATH="$work/faildiff:$PATH" sh "$here/run_state.sh" moved carry "$carry_reviewed"
expect "run_state: moved leaves no record when git diff fails" 0 "^$" state get carry moved
expect "run_state: a carried review is refused once moved failed at the head" 1 "needs tools/run_state[.]sh moved to have exited 0" \
  state review carry security pass "blocking=0 carried=1"
# A file both the change and main edited, the merge conflict resolved by
# keeping the change's text, drops main's landed fix: the reviews run again
# though moved's own comparison of the reviewed commit with HEAD names nothing.
fresh ours
echo "line one" > shared.txt
commit "chore: a shared file"
state init ours chore/ours > /dev/null
echo "the change" >> shared.txt
commit "chore: the change edits the shared file"
ours_reviewed=$(git rev-parse HEAD)
git_q checkout -q main && echo "main fix" >> shared.txt && commit "fix: main edits the shared file" && git_q checkout -q chore/ours
git_q merge -q --no-commit main > /dev/null 2>&1
git_q checkout --ours shared.txt
commit "chore: a merge of main keeping the change's side"
expect "run_state: moved reruns the reviews when the merge kept the change's side of a file main edited" 1 "^moved: the merge changed files of the change: shared[.]txt; the reviews run again" \
  env BASE=main sh "$here/run_state.sh" moved ours "$ours_reviewed"
expect "run_state: moved leaves no record when the merge kept the change's side of a file main edited" 0 "^$" state get ours moved
cd "$pushing_dir" || exit 1

expect "run_state: abandon is no longer a command" 2 "" state abandon pushing

# The move of the backlog into its folder (backlog-per-file): each entry
# goes, its lines unchanged, to the backlog file of the first tracked file
# it names, else _general.md, with Also, Category, and Added lines; the
# move proves every heading and line kept before it removes the file.
fresh move
mkdir -p carat
echo a > tools/a.sh
echo b > carat/b.rb
mkdir -p docs/backlog/carat
printf '# Backlog: carat/b.rb\n\n## old b entry\n\n- Location: carat/b.rb\n- Category: editor\n- Added: 2026-01-02\n' > docs/backlog/carat/b.rb.md
cat > docs/backlog.md <<'EOB'
# Backlog

The opening paragraph, no entry.

## one at tools/a.sh:3

- Location: `tools/a.sh:3`, then ./carat/b.rb. and build/gone.rb
- Why: security Medium (8), an unquoted path.

## two

- Where: nothing named
- Why: a buffer drifts.


# Findings of x

## Findings of z

### three
- Location: carat/b.rb
- Category: ide
EOB
commit "docs: the backlog"
cp docs/backlog.md move.before
expect "run_state: backlog-move keeps every heading and line and removes the file" 0 "^backlog-move: moved docs/backlog[.]md into docs/backlog, 4 headings and 9 lines kept, docs/backlog[.]md removed$" state backlog-move docs/backlog.md
expect "run_state: backlog-move removes the moved file" 1 "" test -e docs/backlog.md
expect "run_state: backlog-move files an entry under its first named path with Also, a security Category, and its blame date" 0 "^# Backlog: tools/a[.]sh[|][|]## one at tools/a[.]sh:3[|][|]- Location: .tools/a[.]sh:3., then [.]/carat/b[.]rb[.] and build/gone[.]rb[|]- Why: security Medium [(]8[)], an unquoted path[.][|]- Also: carat/b[.]rb[|]- Category: security[|]- Added: $(date -u +%Y-%m)-[0-9]{2}[|]$" \
  sh -c "tr '\n' '|' < docs/backlog/tools/a.sh.md"
expect "run_state: backlog-move files an entry naming no file and a group heading into _general.md" 0 "^# Backlog: entries naming no file[|][|]## two[|][|]- Where: nothing named[|]- Why: a buffer drifts[.][|]- Category: editor[|]- Added: [0-9-]{10}[|][|]## Findings of z[|]- Category: design[|]- Added: [0-9-]{10}[|]$" \
  sh -c "tr '\n' '|' < docs/backlog/_general.md"
expect "run_state: backlog-move appends to a standing backlog file and adds nothing to an entry holding its Category" 0 "^# Backlog: carat/b[.]rb[|][|]## old b entry[|][|]- Location: carat/b[.]rb[|]- Category: editor[|]- Added: 2026-01-02[|][|]### three[|]- Location: carat/b[.]rb[|]- Category: ide[|]$" \
  sh -c "tr '\n' '|' < docs/backlog/carat/b.rb.md"
cp move.before docs/backlog.md
echo blocker > blocker
expect "run_state: backlog-move keeps the file when it cannot file its entries" 1 "backlog-move: docs/backlog[.]md not filed" env BACKLOG_DIR=blocker sh "$here/run_state.sh" backlog-move docs/backlog.md
expect "run_state: a refused backlog-move keeps the file" 0 "" cmp docs/backlog.md move.before
expect "run_state: backlog-move refuses a missing file" 1 "backlog-move: no nope[.]md" state backlog-move nope.md

# A leading dot of a path part becomes "_" in the backlog file's name, so
# no backlog folder is named like a configuration folder; a symbolic link
# on the way to a backlog file is refused before anything is written.
fresh movedot
mkdir -p .claude/agents
echo c > .claude/agents/c.md
printf '# Backlog\n\n## c entry\n\n- Location: .claude/agents/c.md\n' > docs/backlog.md
commit "docs: a dotted path"
expect "run_state: backlog-move moves an entry naming a dotted path" 0 "^backlog-move: moved" state backlog-move docs/backlog.md
expect "run_state: backlog-move files a dotted path's entry with an underscore for each leading dot" 0 "^# Backlog: [.]claude/agents/c[.]md[|][|]## c entry[|]" \
  sh -c "tr '\n' '|' < docs/backlog/_claude/agents/c.md.md"
expect "run_state: backlog-move makes no dotted backlog folder" 1 "" test -e docs/backlog/.claude
fresh movelink
mkdir -p carat elsewhere docs/backlog
echo b > carat/b.rb
echo target > elsewhere/t.json
ln -s ../../elsewhere docs/backlog/carat
printf '# Backlog\n\n## b entry\n\n- Location: carat/b.rb\n' > docs/backlog.md
commit "docs: a linked backlog folder"
cp docs/backlog.md move.before
expect "run_state: backlog-move refuses a symbolic link on the way to a backlog file" 1 "symbolic link on the way to docs/backlog/carat/b[.]rb[.]md" state backlog-move docs/backlog.md
expect "run_state: a refused link writes nothing through it" 1 "" test -e elsewhere/b.rb.md
expect "run_state: a refused link keeps the moved file" 0 "" cmp docs/backlog.md move.before
rm docs/backlog/carat
mkdir -p docs/backlog/carat
ln -s ../../../elsewhere/t.json docs/backlog/carat/b.rb.md
expect "run_state: backlog-move refuses a backlog file that is a symbolic link" 1 "symbolic link on the way to docs/backlog/carat/b[.]rb[.]md" state backlog-move docs/backlog.md
expect "run_state: a refused linked file leaves its target unchanged" 0 "^target$" cat elsewhere/t.json
# A refusal on a later entry leaves the entries before it unfiled, so
# filing again once the link is gone files none of them twice.
echo a > tools/a.sh 2>/dev/null || { mkdir -p tools && echo a > tools/a.sh; }
git_q add tools/a.sh
rm docs/backlog/carat/b.rb.md
rmdir docs/backlog/carat
printf '# Backlog\n\n## a entry\n\n- Location: tools/a.sh\n\n## b entry\n\n- Location: carat/b.rb\n' > docs/backlog.md
ln -s ../../elsewhere docs/backlog/carat
expect "run_state: backlog-move refuses a link met by a later entry" 1 "symbolic link on the way to docs/backlog/carat/b[.]rb[.]md" state backlog-move docs/backlog.md
expect "run_state: a refused later entry leaves the earlier entry out of the folder" 1 "" test -e docs/backlog/tools/a.sh.md
rm docs/backlog/carat
state backlog-move docs/backlog.md > /dev/null
expect "run_state: filing again after the refusal files the earlier entry once" 0 "^1$" grep -c '^## a entry' docs/backlog/tools/a.sh.md

# The backlog pick over a fixture map, queue, and backlogs: area 3 holds 3
# entries, area 1 eleven unqueued with the newest naming security, area 2
# six, and one entry names a path only the delivered changes list.
fresh pick
cat > docs/codebase-map.md <<'EOB'
# Codebase map

## 1. Build and CI

- `tools/a.sh`: a, which calls `tools/t.sh`.
- Outside the roots: `Makefile` (make), `.github/workflows/ci.yml` (CI).

## 2. Toolchain

- `tools/t.sh`: t, its `refuse` and `ensure`.

Tests: `tools/t_test.sh` (the t test).

## 3. Configuration

- `config/`: the configuration.

## Delivered changes

- `tools/z.sh`
EOB
printf '# Queue\n\n## Sprint 1\n\n1. `b1` (T5, estimated small): closes ### a2 at tools/a.sh:2, not t1 at tools/t.sh:10.\n' > docs/queue-backlog.md
{ printf '# Backlog\n\n## Older section\n'
  for i in 1 2 3; do printf '\n### c%s at config/x.caratrc:%s\n\n- Location: `config/x.caratrc:%s`\n- Why: c.\n- Fix: c.\n' $i $i $i; done
  for i in 1 2 3 4 5 6 7 8 9 10 11; do printf '\n### a%s at tools/a.sh:%s\n\n- Location: tools/a.sh:%s (a)\n- Why: a.\n- Fix: a.\n' $i $i $i; done
  for i in 1 2 3 4 5 6; do printf '\n### t%s at tools/t.sh:%s\n\n- Location: tools/t.sh:%s\n- Why: t.\n- Fix: t.\n' $i $i $i; done
  printf '\n### u1 at tools/z.sh:1\n\n- Location: tools/z.sh:1\n- Why: u.\n- Fix: u.\n'
  printf '\n### s1 quoting at tools/a.sh:40\n\n- Location: tools/a.sh:40\n- Why: security Medium (8), an unquoted path.\n- Fix: quote it.\n'
} > bk.md
pick=$(state backlog-pick bk.md)
expect "run_state: backlog-pick puts a security entry first whatever its age" 0 "^### s1 quoting at tools/a[.]sh:40$" \
  sh -c 'printf "%s\n" "$1" | sed -n "/^batch 1/{n;p;}"' _ "$pick"
expect "run_state: backlog-pick batches one area, oldest first, at most 10" 0 "^batch 1: area 1[.] Build and CI, 10 of 11 entries s1 a1 a3 a4 a5 a6 a7 a8 a9 a10 $" \
  sh -c 'printf "%s\n" "$1" | sed -n "/^batch 1/,/^batch 2/p" | sed "\$d" | sed "s/^### \([a-z0-9]*\) .*/\1/" | tr "\n" " "' _ "$pick"
expect "run_state: backlog-pick passes over an area of fewer than 5" 0 "^1 0$" \
  sh -c 'echo "$(printf "%s\n" "$1" | grep -c "^batch 2: area 2[.] Toolchain, 6 of 6 entries$") $(printf "%s\n" "$1" | grep -c "^### c\|area 3")"' _ "$pick"
expect "run_state: backlog-pick skips an entry a queued item names" 0 "^0 1$" \
  sh -c 'echo "$(printf "%s\n" "$1" | grep -c "^### a2 ") $(printf "%s\n" "$1" | grep -c "^### t1 ")"' _ "$pick"
expect "run_state: backlog-pick reports an unmapped entry" 0 "^unmapped: ### u1 at tools/z[.]sh:1 [(]tools/z[.]sh[)] 0$" \
  sh -c 'echo "$(printf "%s\n" "$1" | grep "^unmapped") $(printf "%s\n" "$1" | grep -c "^### u1")"' _ "$pick"
mkdir -p build/plan
printf 'listed b0 ### a1 at tools/a.sh:1\nfixed abc1234 ### s1 quoting at tools/a.sh:40\nduplicate ### a3 at tools/a.sh:3 x\n' > build/plan/groom.txt
expect "run_state: backlog-pick skips an entry the plan's groom.txt removes" 0 "^1 0 1$" \
  sh -c 'p=$(sh "$1" backlog-pick bk.md); echo "$(printf "%s\n" "$p" | grep -c "^batch 1: area 1[.] Build and CI, 9 of 9 entries$") $(printf "%s\n" "$p" | grep -c "^### a1 \|^### s1 ") $(printf "%s\n" "$p" | grep -c "^### a3 ")"' _ "$here/run_state.sh"
rm build/plan/groom.txt
printf '### s2 at config/y.caratrc:1\n\n- Location: config/y.caratrc:1\n- Why: security Low.\n- Fix: y.\n\n### a1 at tools/a.sh:1\n\n- Location: tools/a.sh:1\n- Why: a.\n' > bk2.md
expect "run_state: backlog-pick gives an area under 5 its security entries alone" 0 "^batch 1: area 3[.] Configuration, its 1 security entries alone of 1 ### s2 at config/y[.]caratrc:1 $" \
  sh -c 'sh "$1" backlog-pick bk2.md | tr "\n" " "' _ "$here/run_state.sh"
mkdir -p docs/backlog && cp bk2.md docs/backlog/_general.md
mkdir -p docs/findings
printf '### f1 security at tools/t.sh:3\n\n- Location: tools/t.sh:3\n- Why: f.\n' > docs/findings/f.md
expect "run_state: backlog-pick with no file prints its usage and reads no backlog" 0 "^2 1 0$" \
  sh -c 'o=$(sh "$1" backlog-pick 2>&1); s=$?; echo "$s $(printf "%s\n" "$o" | grep -c "^  backlog-pick PATH[.][.][.] ") $(printf "%s\n" "$o" | grep -c "^batch\|^unmapped\|^no batch")"' _ "$here/run_state.sh"
expect "run_state: backlog-pick prints no batch when none qualifies" 1 "^no batch: no area holds 5 entries and none names security$" \
  sh -c 'tail -4 "$1" > bk3.md && sh "$2" backlog-pick bk3.md' _ bk2.md "$here/run_state.sh"
expect "run_state: backlog-pick refuses a missing file" 1 "no nofile[.]md" state backlog-pick nofile.md
# The next sprint's three backlog items: three areas of five entries each
# give three batches (PICK_BATCHES).
{ for i in 1 2 3 4 5; do printf '\n### pa%s at tools/a.sh:6%s\n\n- Location: tools/a.sh:6%s\n- Why: a.\n' $i $i $i; done
  for i in 1 2 3 4 5; do printf '\n### pt%s at tools/t.sh:6%s\n\n- Location: tools/t.sh:6%s\n- Why: t.\n' $i $i $i; done
  for i in 1 2 3 4 5; do printf '\n### pc%s at config/p.caratrc:6%s\n\n- Location: config/p.caratrc:6%s\n- Why: c.\n' $i $i $i; done
} > bk8.md
expect "run_state: backlog-pick draws three batches, the sprint's three backlog items" 0 "^3$" \
  sh -c 'sh "$1" backlog-pick bk8.md | grep -c "^batch [1-3]: area [1-3][.] [A-Za-z ]*, 5 of 5 entries$"' _ "$here/run_state.sh"
# The other entry forms: "## " and deeper headings, "- Where:" and
# "- Why it matters:" lines, a heading's path:line without a Location, a
# path on a Tests: line, the second path of a bullet, a section heading.
{ printf '# Backlog\n\n## Section\n\n## w1 quoting\n\n- Where: `tools/t.sh:7`\n- Why it matters: security Medium (8).\n'
  printf '\n## w2 at tools/t_test.sh:3\n\n- Why it matters: w.\n\n#### w3 deeper\n\n- Location: tools/t.sh:9\n'
  printf '\n## w4 test\n\n- Where: tools/t_test.sh:4\n\n## w5 plain\n\n- Location: tools/t.sh:11\n'
  printf '\n## w6 target\n\n- Where: Makefile:12\n\n## w7 at .github/workflows/ci.yml:5\n\n- Why: security Low.\n'
} > bk4.md
pick=$(state backlog-pick bk4.md)
expect "run_state: backlog-pick reads ## entries with Where and Why it matters lines" 0 "^batch 1: area 2[.] Toolchain, 5 of 5 entries ## w1 quoting ## w2 at tools/t_test[.]sh:3 #### w3 deeper ## w4 test ## w5 plain batch 2" \
  sh -c 'printf "%s\n" "$1" | tr "\n" " "' _ "$pick"
expect "run_state: backlog-pick places an entry by its heading's path without a Location" 0 "^1$" \
  sh -c 'printf "%s\n" "$1" | grep -c "^## w2 at tools/t_test[.]sh:3$"' _ "$pick"
expect "run_state: backlog-pick maps a path on a Tests: line of an area" 0 "^1$" \
  sh -c 'printf "%s\n" "$1" | grep -c "^## w4 test$"' _ "$pick"
expect "run_state: backlog-pick maps every path of a bullet and skips a section heading" 0 "^batch 2: area 1[.] Build and CI, its 1 security entries alone of 2 ## w7 at [.]github/workflows/ci[.]yml:5 0$" \
  sh -c 'echo "$(printf "%s\n" "$1" | sed -n "/^batch 2/,\$p" | tr "\n" " ")$(printf "%s\n" "$1" | grep -c "unmapped\|Section")"' _ "$pick"
# The pruning's input: the oldest entries in file order, at most
# PRUNE_COUNT, a "#### " heading, a section, and a repeated heading not
# counted again, an entry the plan's groom.txt removes left out.
{ cat bk4.md; printf '\n## w1 quoting\n\n- Where: tools/t.sh:8\n'; i=1; while [ $i -le 52 ]; do printf '\n### e%s\n\n- Location: tools/e.sh:%s\n' $i $i; i=$((i + 1)); done; } > bk9.md
expect "run_state: backlog-oldest prints the oldest entries in order, at most PRUNE_COUNT" 0 "^50 ## w1 quoting,## w2 at tools/t_test[.]sh:3,## w4 test,## w5 plain,## w6 target,## w7 at [.]github/workflows/ci[.]yml:5,### e1, ### e44$" \
  sh -c 'o=$(sh "$1" backlog-oldest bk9.md); echo "$(printf "%s\n" "$o" | grep -c .) $(printf "%s\n" "$o" | head -7 | tr "\n" ",") $(printf "%s\n" "$o" | tail -1)"' _ "$here/run_state.sh"
mkdir -p build/plan
printf 'gone ## w2 at tools/t_test.sh:3 -- its harness was removed\nmerged ## w4 test <= ### e1\n' > build/plan/groom.txt
expect "run_state: backlog-oldest leaves out an entry the plan's groom.txt removes, a gone line's reason cut" 0 "^## w1 quoting,## w4 test,## w5 plain,## w6 target,## w7 at [.]github/workflows/ci[.]yml:5,### e2,$" \
  sh -c 'sh "$1" backlog-oldest bk9.md | head -6 | tr "\n" ","' _ "$here/run_state.sh"
# A gone line splits at its last " -- ", so a heading holding " -- " is
# left out whole.
printf '\n## z1 dashed -- heading at tools/t.sh:2\n\n## z2 kept at tools/t.sh:3\n' > bk10.md
printf 'gone ## z1 dashed -- heading at tools/t.sh:2 -- its file went\n' > build/plan/groom.txt
expect "run_state: backlog-oldest leaves out a gone entry whose heading holds ' -- '" 0 "^## z2 kept at tools/t[.]sh:3,$" \
  sh -c 'sh "$1" backlog-oldest bk10.md | tr "\n" ","' _ "$here/run_state.sh"
rm build/plan/groom.txt
expect "run_state: backlog-oldest requires its files" 1 "no nope[.]md" state backlog-oldest nope.md
# The backlog folder (backlog-per-file): a directory reads as each of its
# Markdown files in name order, the entries ordered by their "- Added:"
# date, oldest first, an undated one (a findings entry) last.
mkdir -p pk/tools
{ printf '# Backlog: tools/t.sh\n\n### t20 undated at tools/t.sh:20\n\n- Location: tools/t.sh:20\n- Why: t.\n'
  for i in 21 22 23 24; do printf '\n### t%s at tools/t.sh:%s\n\n- Location: tools/t.sh:%s\n- Why: t.\n- Category: pipeline\n- Added: 2026-06-01\n' $i $i $i; done
} > pk/a.md
printf '# Backlog: tools/t.sh\n\n### t25 oldest at tools/t.sh:25\n\n- Location: tools/t.sh:25\n- Why: t.\n- Category: pipeline\n- Added: 2026-01-01\n' > pk/tools/t.sh.md
echo 'not markdown' > pk/notes.txt
expect "run_state: backlog-pick reads a directory's Markdown files, the oldest Added first, an undated entry last" 0 "^batch 1: area 2[.] Toolchain, 6 of 6 entries t25 t21 t22 t23 t24 t20 $" \
  sh -c 'sh "$1" backlog-pick pk | sed "s/^### \([a-z0-9]*\) .*/\1/" | tr "\n" " "' _ "$here/run_state.sh"
expect "run_state: backlog-oldest reads a directory, the oldest Added first, an undated entry last" 0 "^### t25 oldest at tools/t[.]sh:25,### t21 at tools/t[.]sh:21,### t22 at tools/t[.]sh:22,### t23 at tools/t[.]sh:23,### t24 at tools/t[.]sh:24,### t20 undated at tools/t[.]sh:20,$" \
  sh -c 'sh "$1" backlog-oldest pk | tr "\n" ","' _ "$here/run_state.sh"
expect "run_state: backlog-pick refuses a missing directory" 1 "no nope$" state backlog-pick pk nope
# A Location or Where line opening with a symbol, a constant, or prose,
# an unmapped backticked token before a mapped word, a directory holding
# mapped paths.
{ printf '## v1 symbol\n\n- Where: -> `Foo::Bar#baz` in `tools/t.sh:20`, the reader\n'
  printf '\n## v2 prose\n\n- Location: the loop of tools/t_test.sh:8 (t)\n'
  printf '\n## v3 directory\n\n- Location: .github/workflows (every job)\n- Why: security Low.\n'
  printf '\n## v4 target first\n\n- Where: in `make lint`, tools/a.sh:3\n'
  printf '\n## v5 two paths\n\n- Location: see `nowhere/x.rb:1` and tools/t.sh:2, tools/a.sh:4\n'
  printf '\n## v6 plain\n\n- Location: tools/t.sh:30\n\n## v7 plain\n\n- Location: tools/t.sh:31\n'
} > bk5.md
expect "run_state: backlog-pick places a Location by its first mapped path or directory, a symbol or prose first" 0 "^batch 1: area 1[.] Build and CI, its 1 security entries alone of 2 ## v3 directory batch 2: area 2[.] Toolchain, 5 of 5 entries ## v1 symbol ## v2 prose ## v5 two paths ## v6 plain ## v7 plain $" \
  sh -c 'sh "$1" backlog-pick bk5.md | tr "\n" " "' _ "$here/run_state.sh"
# A bare backticked identifier the map mentions (`refuse`, `ensure`, area
# 2) before a mapped path places nothing; a bare word the map names and
# the tree holds (`Makefile`, area 1) does.
touch Makefile
{ printf '## i1 identifier first\n\n- Location: `refuse` in `tools/a.sh:5`\n- Why: security Low.\n'
  printf '\n## i2 bare file\n\n- Where: `ensure` then `Makefile` (the target)\n- Why: security Low.\n'
  printf '\n## i3 identifier only\n\n- Location: `ensure` of the loop\n'
} > bk6.md
expect "run_state: backlog-pick places a Location by its mapped path, never by an identifier before it" 0 "^unmapped: ## i3 identifier only [(][)] batch 1: area 1[.] Build and CI, its 2 security entries alone of 2 ## i1 identifier first ## i2 bare file $" \
  sh -c 'sh "$1" backlog-pick bk6.md | tr "\n" " "' _ "$here/run_state.sh"
# A bare backticked word the map names only as a directory (`config`, its
# `config/` in area 3) and the tree holds is placed in that area.
mkdir -p config
printf '## d1 bare directory\n\n- Location: `config` (the defaults)\n- Why: security Low.\n' > bk7.md
expect "run_state: backlog-pick places a bare backticked directory the map names in its area" 0 "^batch 1: area 3[.] Configuration, its 1 security entries alone of 1 ## d1 bare directory $" \
  sh -c 'sh "$1" backlog-pick bk7.md | tr "\n" " "' _ "$here/run_state.sh"


# ------------------------------------------------------------ open_pr.sh

# The pull request opened on the branch push, over a bare origin: the
# contributor's write and wait, and the open-pr workflow's read, gate, and
# open in a depth-1 checkout of main, gh a stand-in that records what it
# was asked.
fresh openpr
git_q init -q --bare "$work/openpr.git"
git_q remote add origin "$work/openpr.git"
git_q checkout -q main
mkdir -p openspec/changes/archive/2026-01-01-older
printf 'chore: older\n\nolder body\n' > openspec/changes/archive/2026-01-01-older/pr.md
commit "chore: an older change's record"
git_q push -q origin main 2>/dev/null
git_q checkout -q -B chore/openpr main
state init openpr chore/openpr > /dev/null
mkdir -p build/pipeline openspec/changes/archive/2026-11-11-openpr
printf '## Summary\n\nOpens the pull request from pr.md.\n\n---\n\n## Changes\n\n- Add pr.md\n\n---\n\n## Testing\n\n- Run the security review, no finding\n\n---\n\n## Notes\n\nNone\n' > build/pipeline/openpr.body.md
expect "open_pr: write refuses a change with no archive" 1 "no archived change absent" \
  sh "$here/open_pr.sh" write absent "chore(tools): open on push"
expect "open_pr: write puts the title, a blank line, and the body into the archived change's pr.md" 0 "^same$" \
  sh -c 'sh "$1/open_pr.sh" write openpr "chore(tools): open on push" > /dev/null && { printf "chore(tools): open on push\n\n"; cat build/pipeline/openpr.body.md; } | cmp -s - openspec/changes/archive/2026-11-11-openpr/pr.md && echo same' _ "$here"
cp build/pipeline/openpr.body.md "$work/openpr-good.md"
echo "Generated with a tool" >> build/pipeline/openpr.body.md
expect "open_pr: write refuses a body failing the pr-body gate" 1 "fails the pr-body gate" \
  sh "$here/open_pr.sh" write openpr "chore(tools): open on push"
cp "$work/openpr-good.md" build/pipeline/openpr.body.md
commit "chore: the pull request text"
# The squash message the merger passes is pr.md's body at the pushed head,
# its four sections' headings and three dividers kept, a blank line, and
# the trailer last; an older change's pr.md beside it is not taken, nor
# the worktree's copy.
printf 'chore: another text\n\n## Summary\n\nNot committed.\n' > openspec/changes/archive/2026-11-11-openpr/pr.md
expect "open_pr: message builds the squash message from a four-section pr.md, its headings and dividers kept" 0 "^same 4 3$" \
  sh -c 'sh "$1/open_pr.sh" message openpr "$(git rev-parse HEAD)" > "$2" && { cat "$3"; printf "\n%s\n" "$4"; } | cmp -s - "$2" && echo "same $(grep -c "^## " "$2") $(grep -c -x -e --- "$2")"' _ "$here" "$work/openpr-message" "$work/openpr-good.md" "$TRAILER"
git_q checkout -q -- openspec/changes/archive/2026-11-11-openpr/pr.md
expect "open_pr: message refuses a short sha" 1 "not a full commit sha" \
  sh "$here/open_pr.sh" message openpr "$(git rev-parse --short=12 HEAD)"
expect "open_pr: message refuses a change with no archived pr.md at the sha" 1 "holds no one archived pr.md of absent" \
  sh "$here/open_pr.sh" message absent "$(git rev-parse HEAD)"
expect "open_pr: message refuses a name that is not a change name" 1 "not a change name" \
  sh "$here/open_pr.sh" message ../openpr "$(git rev-parse HEAD)"
mkdir -p openspec/changes/archive/2026-01-02-emptypr openspec/changes/archive/2026-01-02-trailpr openspec/changes/archive/2026-01-03-twopr openspec/changes/archive/2026-01-04-twopr
printf 'chore: no body\n\n\n' > openspec/changes/archive/2026-01-02-emptypr/pr.md
printf 'chore: trailing blanks\n\n## Summary\n\nA line.  \n\n\n' > openspec/changes/archive/2026-01-02-trailpr/pr.md
printf 'chore: one\n\n## Summary\n\nOne.\n' > openspec/changes/archive/2026-01-03-twopr/pr.md
printf 'chore: two\n\n## Summary\n\nTwo.\n' > openspec/changes/archive/2026-01-04-twopr/pr.md
commit "chore: a pr.md without a body, one ending in blank lines, and a change archived twice"
expect "open_pr: message refuses a change with two archived pr.md at the sha" 1 "holds no one archived pr.md of twopr" \
  sh "$here/open_pr.sh" message twopr "$(git rev-parse HEAD)"
expect "open_pr: message refuses a pr.md with no body" 1 "has no body" \
  sh "$here/open_pr.sh" message emptypr "$(git rev-parse HEAD)"
expect "open_pr: message drops the body's trailing blank lines, keeping a line's trailing spaces" 0 "^same$" \
  sh -c 'sh "$1/open_pr.sh" message trailpr "$(git rev-parse HEAD)" > "$3" && printf "## Summary\n\nA line.  \n\n%s\n" "$2" | cmp -s - "$3" && echo same' _ "$here" "$TRAILER" "$work/openpr-trail"
git_q reset -q --hard HEAD~1
git_q push -q origin chore/openpr 2>/dev/null
git_q checkout -q -b chore/bare main
echo plain >> README.md
commit "chore: no pr.md"
git_q push -q origin chore/bare 2>/dev/null
git_q checkout -q chore/openpr
state set openpr pushed "$(git rev-parse HEAD)" > /dev/null
git_q clone -q --no-local --depth=1 --branch main "$work/openpr.git" "$work/openpr-ws" 2>/dev/null
cd "$work/openpr-ws" || exit 1
expect "open_pr: pr.md is parsed into the title and the body" 0 "^same$" \
  sh -c 'sh "$1/open_pr.sh" read chore/openpr "$2" > /dev/null && cmp -s "$2/body" "$3" && [ "$(cat "$2/title")" = "chore(tools): open on push" ] && echo same' _ "$here" "$work/openpr-read" "$work/openpr-good.md"
expect "open_pr: a branch without a new pr.md is left alone" 0 "holds no new pr.md: nothing to open" \
  sh "$here/open_pr.sh" read chore/bare "$work/openpr-bare"
expect "open_pr: a branch without a new pr.md leaves nothing to open" 0 "^$" ls -A "$work/openpr-bare"
expect "open_pr: a branch gone from origin is left alone" 0 "no branch chore/absent on origin: nothing to open" \
  sh "$here/open_pr.sh" read chore/absent "$work/openpr-absent"
expect "open_pr: a branch of no allowed type is refused" 1 "not a Conventional Branch" sh "$here/open_pr.sh" read wip/openpr "$work/openpr-wip"
expect "open_pr: main is refused as a branch" 1 "not a Conventional Branch" sh "$here/open_pr.sh" read main "$work/openpr-main"
expect "open_pr: the read title and body pass the gates" 0 "pass" sh "$here/open_pr.sh" gate "$work/openpr-read" "$here"
cp -R "$work/openpr-read" "$work/openpr-bad"
echo "Generated with a tool" >> "$work/openpr-bad/body"
expect "open_pr: a body failing the pr-body gate is refused" 1 "fails the pr-body gate" sh "$here/open_pr.sh" gate "$work/openpr-bad" "$here"
# The stand-in gh: pr list prints GH_PRS, the open pull requests of the
# head branch's name as "NUMBER CROSS-REPOSITORY" lines split at ";", as
# open's filter prints them; pr create and pr edit keep the title and body
# file in GH_DIR, pr create printing the new pull request's path, number
# GH_NEW (9), last; pr view prints them back, the body with GH_FOOTER;
# api prints the environment AI's rule, GH_POLICY ("false true": custom
# refs, not protected branches), and its refs, GH_RULES ("branch main"),
# failing when GH_RULES_FAIL is set.
mkdir -p "$work/openpr-bin" "$work/openpr-gh"
cat > "$work/openpr-bin/gh" <<'GH'
#!/bin/sh
echo "$*" >> "$GH_DIR/calls"
case "$1 $2" in
  "pr list") [ -z "${GH_PRS:-}" ] || printf '%s\n' "$GH_PRS" | tr ';' '\n' ;;
  "pr create"|"pr edit")
    verb=$2
    while [ $# -gt 0 ]; do
      case "$1" in
        --title) printf '%s\n' "$2" > "$GH_DIR/title"; shift ;;
        --body-file) cat "$2" > "$GH_DIR/body"; shift ;;
      esac
      shift
    done
    [ "$verb" != create ] || echo "o/r/pull/${GH_NEW-9}" ;;
  "pr view")
    case "$*" in
      *"--json title"*) cat "$GH_DIR/title" ;;
      *) cat "$GH_DIR/body"; printf '%s' "${GH_FOOTER:-}" ;;
    esac ;;
  "api repos/o/r/environments/AI") printf '%s\n' "${GH_POLICY-false true}" ;;
  "api repos/o/r/environments/AI/deployment-branch-policies") [ -z "${GH_RULES_FAIL:-}" ] || exit 1; [ -z "${GH_RULES-branch main}" ] || printf '%s\n' "${GH_RULES-branch main}" | tr ';' '\n' ;;
  *) exit 1 ;;
esac
GH
chmod +x "$work/openpr-bin/gh"
expect "open_pr: open creates the pull request and reads it back equal" 0 "opened the pull request 9 of chore/openpr" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r sh "$here/open_pr.sh" open chore/openpr "$work/openpr-read"
expect "open_pr: open created it on main from the branch" 0 "pr create --repo o/r --base main --head chore/openpr" cat "$work/openpr-gh/calls"
expect "open_pr: a pull request read back with a footer is refused" 1 "body differs" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_FOOTER="A footer" sh "$here/open_pr.sh" open chore/openpr "$work/openpr-read"
# An open pull request, opened by hand or holding an older text, gets
# pr.md's title and body from the push, never from a session's tool.
: > "$work/openpr-gh/calls"
expect "open_pr: an open pull request equal to pr.md is left as it is" 0 "already holds pr.md's title and body" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_PRS="7 false" sh "$here/open_pr.sh" open chore/openpr "$work/openpr-read"
expect "open_pr: an open pull request equal to pr.md gets no edit or create" 1 "^$" grep -n -E "pr (create|edit)" "$work/openpr-gh/calls"
printf 'chore: an older title\n' > "$work/openpr-gh/title"
printf 'an older body\n' > "$work/openpr-gh/body"
expect "open_pr: open sets an open pull request's title and body to pr.md's" 0 "set the title and body of the open pull request 7 of chore/openpr, its title and body equal" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_PRS="7 false" sh "$here/open_pr.sh" open chore/openpr "$work/openpr-read"
expect "open_pr: the edit names the pull request's number and pr.md's text" 0 "^same$" \
  sh -c 'grep -q -x -F "pr edit 7 --repo o/r --title chore(tools): open on push --body-file $1/body" "$2/calls" && cmp -s "$1/body" "$2/body" && echo same' _ "$work/openpr-read" "$work/openpr-gh"
expect "open_pr: an open pull request gets no create" 1 "^$" grep -n "pr create" "$work/openpr-gh/calls"
printf 'an older body\n' > "$work/openpr-gh/body"
expect "open_pr: an edit read back with a footer is refused" 1 "body differs" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_PRS="7 false" GH_FOOTER="A footer" sh "$here/open_pr.sh" open chore/openpr "$work/openpr-read"
expect "open_pr: more than one open pull request is refused" 1 "has 2 open pull requests in o/r" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_PRS="7 false;8 false" sh "$here/open_pr.sh" open chore/openpr "$work/openpr-read"
# A fork's pull request on a branch of the same name is listed by --head:
# it is neither counted nor edited, so ours is opened, or edited by its
# number ("Fork pull requests sharing the branch name block open_pr.sh",
# "Restrict the open-pr edit path to same-repository pull requests").
: > "$work/openpr-gh/calls"
expect "open_pr: open opens its own pull request beside a fork's on the branch's name" 0 "opened the pull request 9 of chore/openpr" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_PRS="5 true;6 true" sh "$here/open_pr.sh" open chore/openpr "$work/openpr-read"
expect "open_pr: open reads back its created pull request by number, never a fork's" 0 "^good$" \
  sh -c 'grep -q "^pr create " "$1" && grep -q "^pr view 9 " "$1" && ! grep -q -E "^pr (view|edit) [56] " "$1" && echo good' _ "$work/openpr-gh/calls"
: > "$work/openpr-gh/calls"
printf 'chore: an older title\n' > "$work/openpr-gh/title"
expect "open_pr: open edits its own pull request by number beside a fork's" 0 "set the title and body of the open pull request 7 of chore/openpr" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_PRS="5 true;7 false" sh "$here/open_pr.sh" open chore/openpr "$work/openpr-read"
expect "open_pr: a fork's pull request on the branch's name is neither read, edited, nor joined by a create" 0 "^good$" \
  sh -c 'grep -q "^pr edit 7 " "$1" && ! grep -q -E "^pr (view|edit) 5 |^pr create " "$1" && echo good' _ "$work/openpr-gh/calls"
expect "open_pr: a list line without a number and repository flag is refused" 1 "printed no number and repository flag" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_PRS="1" sh "$here/open_pr.sh" open chore/openpr "$work/openpr-read"
expect "open_pr: a malformed list line after a same-repository one is refused" 1 "printed no number and repository flag" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_PRS="7 false;7 maybe" sh "$here/open_pr.sh" open chore/openpr "$work/openpr-read"
expect "open_pr: a create printing no pull request number is refused" 1 "printed no pull request number" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_NEW= sh "$here/open_pr.sh" open chore/openpr "$work/openpr-read"
# The environment AI's rule, read before the token step: only the branch
# main alone passes ("pr-on-push security Low at
# .github/workflows/open-pr.yml:39").
expect "open_pr: rule passes the environment admitting the branch main alone" 0 "admits the branch main alone" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r sh "$here/open_pr.sh" rule
expect "open_pr: rule refuses an environment admitting every branch" 1 "admits every branch as deployment refs" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_POLICY="every branch" sh "$here/open_pr.sh" rule
expect "open_pr: rule refuses an environment admitting the protected branches" 1 "admits the protected branches" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_POLICY="true false" sh "$here/open_pr.sh" rule
expect "open_pr: rule refuses a ref beside main" 1 "admits branch main; branch dev as" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_RULES="branch main;branch dev" sh "$here/open_pr.sh" rule
expect "open_pr: rule refuses a pattern other than main" 1 "admits branch ma[*] as" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_RULES="branch ma*" sh "$here/open_pr.sh" rule
expect "open_pr: rule refuses a tag named main" 1 "admits tag main as" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_RULES="tag main" sh "$here/open_pr.sh" rule
expect "open_pr: rule refuses custom refs naming none" 1 "admits no ref as" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_RULES= sh "$here/open_pr.sh" rule
expect "open_pr: rule refuses an environment it cannot read" 1 "cannot read the environment AI of x/y" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=x/y sh "$here/open_pr.sh" rule
expect "open_pr: rule refuses deployment refs it cannot read" 1 "cannot read the deployment refs" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r GH_RULES_FAIL=1 sh "$here/open_pr.sh" rule
expect "open_pr: rule takes no argument" 2 "open_pr.sh rule" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO=o/r sh "$here/open_pr.sh" rule main
expect "open_pr: rule refuses without GH_REPO" 1 "GH_REPO is not set" \
  env PATH="$work/openpr-bin:$PATH" GH_DIR="$work/openpr-gh" GH_REPO= sh "$here/open_pr.sh" rule
# wait runs no gh (the merger's step 1 confirms the head repository): its
# stub gh fails and logs every call, and a case below expects no call.
mkdir -p "$work/wait-bin"
cat > "$work/wait-bin/gh" <<'GH'
#!/bin/sh
echo "$*" >> "$WAIT_DIR/calls"
exit 127
GH
chmod +x "$work/wait-bin/gh"
mkdir -p "$work/wait-gh"
waitpr() {
  env PATH="$work/wait-bin:$PATH" WAIT_DIR="$work/wait-gh" WAIT_STEP=1 "$@" sh "$here/open_pr.sh" wait openpr 1
}
cd "$work/openpr" || exit 1
expect "open_pr: wait fails when no pull request's head is the pushed head" 1 "no pull request's head" env WAIT_STEP=1 sh "$here/open_pr.sh" wait openpr 1
git --git-dir="$work/openpr.git" update-ref refs/pull/2/head main
git --git-dir="$work/openpr.git" update-ref refs/pull/3/head chore/openpr
git --git-dir="$work/openpr.git" update-ref refs/pull/4/head chore/openpr
expect "open_pr: wait records no pull request when a fork's shares the pushed head" 1 "more than one pull request's head is [0-9a-f]+ [(]3 4[)]" env WAIT_STEP=1 sh "$here/open_pr.sh" wait openpr 1
expect "open_pr: wait recorded no number beside a fork's pull request" 0 "^$" state get openpr pr
git --git-dir="$work/openpr.git" update-ref -d refs/pull/4/head
# A lone pull request on the pushed head is recorded with no gh (its stub
# fails when run): the merger's step 1 confirms its head repository.
expect "open_pr: wait records a lone pull request with gh failing" 0 "pull request 3 at" waitpr
expect "open_pr: wait ran no gh" 1 "No such file" cat "$work/wait-gh/calls"
expect "open_pr: wait recorded the number in the run state" 0 "^3$" state get openpr pr
git --git-dir="$work/openpr.git" update-ref refs/pull/1/head chore/openpr
expect "open_pr: wait keeps the recorded pull request beside a fork's on the pushed head" 0 "pull request 3 at" waitpr
git --git-dir="$work/openpr.git" update-ref -d refs/pull/1/head
expect "open_pr: wait refuses more than 540 seconds" 1 "wait 1 to 540" sh "$here/open_pr.sh" wait openpr 541
fresh history
state init history chore/history > /dev/null
state metric history rework=1 first_pass=check:1,quality:0,security:1 ci_min=2.5 out_tokens=1200 tool_calls=40 phases=implement=1000/30,check=200/10 calib.scout=cheap/low calib.security=session/session > /dev/null
expect "run_state: metric records a value" 0 "^check:1,quality:0,security:1$" state get history metric.first_pass
expect "run_state: metric refuses a value with a space" 1 "not a metric value" state metric history 'rework=1 2'
expect "run_state: metric refuses a value with a shell character" 1 "not a metric value" state metric history 'rework=$(x)'
expect "run_state: metric refuses a pair without a value" 1 "is not NAME=VALUE" state metric history rework
printf 'rounds.carat\t2\nallocs.lh\t27.0\nus.lh\t50.0\nallocs.j\t28.0\n' > m.tsv
expect "run_state: metrics records a measurement" 0 "recorded 4 measurement" state metrics history m.tsv
expect "run_state: a measurement is a metric" 0 "^28[.]0$" state get history metric.allocs.j
state init unmeasured chore/unmeasured > /dev/null
state metrics unmeasured m.tsv > /dev/null
printf 'us.lh\t?\nallocs.k\t30.0\nanalysis_ms.carat\t?\n' > q.tsv
expect "run_state: metrics skips an unmeasured value" 0 "recorded 1 measurement.*skipped 2 unmeasured" state metrics unmeasured q.tsv
expect "run_state: metrics records the measured values beside it" 0 "^30[.]0$" state get unmeasured metric.allocs.k
expect "run_state: metrics leaves an unmeasured value unrecorded" 0 "^$" state get unmeasured metric.analysis_ms.carat
expect "run_state: metrics drops an earlier figure now unmeasured" 0 "^$" state get unmeasured metric.us.lh
expect "run_state: metrics keeps the other earlier figures" 0 "^27[.]0$" state get unmeasured metric.allocs.lh
state note history retro "drop a step; evidence: 9000 tokens" > /dev/null
state note history security "Medium (6) tools/x.sh:3 quoting" > /dev/null
expect "run_state: note numbers the notes" 0 "^security Medium [(]6[)]" state get history note.2
expect "run_state: note refuses a kind that is not a word" 1 "the kind is lowercase" state note history 'Retro x' text
expect "run_state: pending skips a change that is not merged" 0 "^$" state pending
expect "run_state: note refuses a late finding before the run merged" 1 "a late finding is recorded only after the run merged" state note history late-finding "written before the merge"
# pipeline-lows-a: the held and unpushed findings are the workflow's close
# records, each refused outside its phase of the run.
state init heldnotes chore/heldnotes > /dev/null
expect "run_state: note refuses a held-finding before the push" 1 "a held finding is recorded only after the push and before the merge" state note heldnotes held-finding "planted before the push"
expect "run_state: note records an unpushed-finding before the push" 0 "^$" state note heldnotes unpushed-finding "security Low (3) tools/x.sh:4 a; fix: y"
state set heldnotes pushed "$(git rev-parse HEAD)" > /dev/null
expect "run_state: note refuses an unpushed-finding after the push" 1 "an unpushed finding is recorded only before the push" state note heldnotes unpushed-finding "planted after the push"
expect "run_state: note records a held-finding after the push" 0 "^$" state note heldnotes held-finding "security Low (3) tools/x.sh:4 a; fix: y"
state set heldnotes merged "$(git rev-parse --short=12 HEAD)" > /dev/null
expect "run_state: note refuses a held-finding after the merge" 1 "a held finding is recorded only after the push and before the merge" state note heldnotes held-finding "planted after the merge"
expect "run_state: the refused finding notes left only the two recorded" 0 "^unpushed-finding security Low [(]3[)] tools/x[.]sh:4 a; fix: y[|]held-finding security Low [(]3[)] tools/x[.]sh:4 a; fix: y[|]$" \
  sh -c 'printf "%s|%s|%s\n" "$(sh "$1" get heldnotes note.1)" "$(sh "$1" get heldnotes note.2)" "$(sh "$1" get heldnotes note.3)"' _ "$here/run_state.sh"
# Its merged record would make it a run of the history tests below.
rm build/pipeline/heldnotes.json
state set history merged "$(git rev-parse --short=12 HEAD)" > /dev/null
state note history late-finding "security Low (5) tools/x.sh:3 a thing; fix: y" > /dev/null
# Notes the workflow did not write: unstamped, stamped with another
# commit, and stamped but outside noteText's characters.
# set refuses note keys now, so they are written into the file as branch
# code could.
forge_note() {
  awk -v k="$2" -v v="$3" 'NR == 1 { print; printf "  \"%s\": \"%s\",\n", k, v; next } { print }' "build/pipeline/$1.json" > "build/pipeline/$1.json.new" &&
    mv "build/pipeline/$1.json.new" "build/pipeline/$1.json"
}
forge_note history note.7 "late-finding forged without a stamp"
forge_note history note.8 "late-finding 0123456789ab forged with another commit"
forge_note history note.9 "late-finding $(git rev-parse --short=12 HEAD) forged \`x\` text"
expect "run_state: set refuses a note key, which only note writes" 1 "set: refused: note[.]10 is written only by its own command" state set history note.10 "late-finding forged by set"
# Low (4): the repo and branch open_pr wait checks the head by are init's.
expect "run_state: set refuses repo, which only init writes" 1 "set: refused: repo is written only by init" state set history repo other/fork
expect "run_state: set refuses branch, which only init writes" 1 "set: refused: branch is written only by init" state set history branch chore/other
expect "run_state: set refuses change, which only init writes" 1 "set: refused: change is written only by init" state set history change other
expect "run_state: a refused note key left no record" 0 "^$" state get history note.10
expect "run_state: note stamps a late finding with the merged commit" 0 "^late-finding $(git rev-parse --short=12 HEAD) security Low" state get history note.3
state note history overrun "not a finding" > /dev/null
state set history pr 9 > /dev/null
state set history pushes 1 > /dev/null
state set history gates_failed 1 > /dev/null
expect "run_state: pending names a merged change without a row" 0 "^history$" state pending
expect "run_state: init resumes a merged run the close has not closed" 0 "resuming history" state init history chore/history
expect "run_state: history appends the row" 0 "appended history to docs/metrics-(feature|backlog)[.]tsv" state history
# A delivery never reuses a merged name; an unmerged run resumes, and the
# sprint and review run states at main keep resuming, and so does (above) a merged
# run the close has not closed, whose restart reaches the retrospective
# (rework-guards).
state phase history retro > /dev/null
expect "run_state: init refuses a change name a run state recorded merged" 1 "refused: history merged as [0-9a-f]+; take a unique name" state init history chore/history
expect "run_state: init at main resumes a merged sprint run state" 0 "resuming history" state init history main
mv build/pipeline/history.json "$work/history.json"
expect "run_state: init refuses a change name a lane history row holds" 1 "refused: history has a lane history row" state init history chore/history
mv "$work/history.json" build/pipeline/history.json
expect "run_state: init resumes an unmerged run of the name" 0 "resuming unmeasured" state init unmeasured chore/unmeasured
expect "run_state: history appends a merged run's late findings to its findings file" 0 "^- security Low [(]5[)] tools/x[.]sh:3 a thing; fix: y$" tail -1 docs/findings/history.md
expect "run_state: history heads the late findings with their run, no other note" 0 "^## Findings of history after its package step 1$" sh -c 'echo "$(grep "^## " docs/findings/history.md) $(grep -c "^- " docs/findings/history.md)"'
expect "run_state: history leaves out a late finding the workflow did not write" 1 "^$" grep -n forged docs/findings/history.md
expect "run_state: the history starts with its header" 0 "^change[[:space:]]date[[:space:]]merged" head -1 docs/metrics-backlog.tsv
expect "run_state: the row groups the measurements and the first passes" 0 \
  "^carat=2 lh=27[.]0,j=28[.]0 lh=50[.]0 check:1,quality:0,security:1,gates:0 implement=1000/30,check=200/10 -$" \
  awk -F'\t' 'NR == 2 { print $8, $9, $10, $6, $13, $14 }' docs/metrics-backlog.tsv
expect "run_state: history records the profiles" 0 "^scout=cheap/low,security=session/session$" awk -F'\t' 'NR == 2 { print $18 }' docs/metrics-backlog.tsv
expect "run_state: history appends a change once" 0 "nothing pending" state history
expect "run_state: history records the branch it appended a row on" 0 "^chore/history\$" state get history row
cp docs/metrics-backlog.tsv m.keep
head -1 m.keep > docs/metrics-backlog.tsv
expect "run_state: history appends no row a run already has" 0 "^history: history already has its row, appended on chore/history; not appended again\$" state history
expect "run_state: history leaves the history without the row a run already has" 0 "^1\$" sh -c "wc -l < docs/metrics-backlog.tsv | tr -d ' '"
state set history records skip > /dev/null
expect "run_state: history honors the records exclusion" 0 "^history: history excludes the planning records [(]records=skip[)]; nothing appended\$" state history history
state set history records apply > /dev/null
cp m.keep docs/metrics-backlog.tsv
state init based chore/based > /dev/null
state set based merged "$(git rev-parse --short=12 HEAD)" > /dev/null
printf 'based\t-\n' >> docs/metrics-backlog.tsv
commit "docs: record based"
cp m.keep docs/metrics-backlog.tsv
expect "run_state: history appends no row main already has" 0 "^history: based already has its row in HEAD's history; not appended again\$" env BASE=HEAD sh "$here/run_state.sh" history
# A merged value naming no commit on main is a run that never merged: no
# row, no pending name (sprint-tidy).
state init stray chore/stray > /dev/null
{ sed '$d' build/pipeline/stray.json | sed '$s/$/,/'; printf '  "merged": "e375e4cfa5cf"\n}\n'; } > forged.json && mv forged.json build/pipeline/stray.json
expect "run_state: pending skips a run whose merged commit is not on main" 0 "^$" sh -c "sh '$here/run_state.sh' pending | grep -x stray; true"
expect "run_state: history keeps a never-merged run out" 0 "^history: stray records merged e375e4cfa5cf, no commit on main; not appended\$" env BASE=HEAD sh "$here/run_state.sh" history
expect "run_state: history appends no row of a never-merged run" 0 "^0\$" sh -c "grep -c '^stray' docs/metrics-backlog.tsv; true"
rm build/pipeline/stray.json
expect "run_state: status prints the first-pass rates" 0 "first-pass rates over 1 change.s.: check 1/1 quality 0/1 security 1/1 gates 0/1" state status
# A change merged on main after the branch point, the in-flight case of the
# lanes: history appends its row, though HEAD lacks its commit, and the
# history orders it by BASE's ancestry too, so it is the newest row.
# The commit lands on main by plumbing, leaving the branch's work tree as it is.
landed_full=$(git_q commit-tree -p main -m "chore: land another change" -m "$TRAILER" "main^{tree}")
git_q update-ref refs/heads/main "$landed_full"
landed_at=$(git rev-parse --short=12 "$landed_full")
state init landed chore/landed > /dev/null
env BASE=main sh "$here/run_state.sh" set landed merged "$landed_at" > /dev/null
expect "run_state: history appends a change merged on BASE after the branch point" 0 "appended landed" env BASE=main sh "$here/run_state.sh" history
expect "run_state: a change merged on BASE after the branch point is the newest history row" 0 "^landed$" \
  sh -c "env BASE=main sh '$here/run_state.sh' status | awk -F'\t' 'f { print \$1; exit } /^change\tdate/ { f = 1 }'"
# history and based share their merged commit, so their file order ranks
# based last; landed, whose commit HEAD lacks, sorts first.
expect "run_state: a BASE that names no commit leaves the order to HEAD's ancestry, a row it holds the newest" 0 "^based$" \
  sh -c "env BASE=nothing sh '$here/run_state.sh' status | awk -F'\t' 'f { print \$1; exit } /^change\tdate/ { f = 1 }'"

# A lane file whose line 1 is not HEADER: history appends no row under it,
# as closing-loop's two columns were appended under the 22-column header
# (metrics-header-fix); an empty lane file gets the header first.
fresh headers
state init first chore/first > /dev/null
state set first merged "$(git rev-parse --short=12 HEAD)" > /dev/null
: > docs/metrics-backlog.tsv
expect "run_state: history writes the header into an empty lane file" 0 "appended first" state history
expect "run_state: the header written ends with HEADER's last column" 0 "^advisories_left$" awk -F'\t' 'NR == 1 { print $NF }' docs/metrics-backlog.tsv
expect "run_state: the row under the header has its field count" 0 "^ok$" awk -F'\t' 'NR == 1 { n = NF } NR == 2 { print (NF == n && n == 24) ? "ok" : NF " " n }' docs/metrics-backlog.tsv
full=$(head -1 docs/metrics-backlog.tsv)
state init second chore/second > /dev/null
state set second merged "$(git rev-parse --short=12 HEAD)" > /dev/null
cut -f 1-22 docs/metrics-backlog.tsv > short.tsv
cp short.tsv docs/metrics-backlog.tsv
expect "run_state: history refuses a lane file whose header is short of HEADER" 1 "docs/metrics-backlog[.]tsv's line 1 differs from HEADER" state history
expect "run_state: history appends no row under a header short of HEADER" 0 "^$" cmp docs/metrics-backlog.tsv short.tsv
{ printf '%s\r\n' "$full"; tail -n +2 short.tsv; } > docs/metrics-backlog.tsv
expect "run_state: history refuses a header ending in a carriage return" 1 "line 1 differs from HEADER" state history
{ printf '%s\n' "$full"; tail -n +2 short.tsv; } > docs/metrics-backlog.tsv
printf 'change\tdate\n' > docs/metrics-feature.tsv
expect "run_state: history checks the other lane's header too" 1 "docs/metrics-feature[.]tsv's line 1 differs from HEADER" state history
printf '%s\n' "$full" > docs/metrics-feature.tsv
expect "run_state: history appends under a header equal to HEADER" 0 "appended second" state history

# A run state whose first passes the workflow stored only in part: the
# stage, review, and ci lines hold each gate's last result, not its first,
# so the history leaves a gate without a stored verdict out.
fresh derived
state init derived chore/derived > /dev/null
state stage derived a true > /dev/null
state stage derived b true > /dev/null
state review derived quality blocked "blocking=1" > /dev/null
state review derived security pass "high=0" > /dev/null
state set derived pushed "$(git rev-parse HEAD)" > /dev/null
state set derived ci "green $(git rev-parse --short=12 HEAD)" > /dev/null
state metric derived first_pass=ci:0 first.bench=0 phase.implement=1000/30 phase.check=200/10 rework=1 > /dev/null
expect "run_state: usage adds a start's totals" 0 "^no estimate: .*actual 5000 total tokens in 3[.]5 minutes, 1200 output tokens$" state usage derived 5000 3.5
expect "run_state: usage adds the starts' totals" 0 "actual 7500 total tokens in 4[.]5 minutes" state usage derived 2500 1
expect "run_state: usage refuses minutes that are not a number" 1 "the wall minutes are a number, not x" state usage derived 100 'x'
expect "run_state: usage refuses a token count that is not whole" 1 "a whole number" state usage derived 1.5 2
# The CI stages: the steps of the newest ci run at a commit, from a fake
# gh that prints what its --jq would ("SECONDS NAME" per step).
mkdir -p "$work/stages-bin"
cat > "$work/stages-bin/gh" <<'GH'
#!/bin/sh
case "$*" in
  *"actions/runs?head_sha"*) echo "${FAKE_RUN:-}" ;;
  *"/jobs"*) printf '%s\n' "5 Docs lint" "0 Scope" "${FAKE_TEST:-115} Compile the tests" "45 Build the editor for the smoke test" "0.43999981880187988 Resolve the Spinel commit" "0.04 Restore the toolchain from cache" "7 Abcdefghijklmnopqrstuvwxyzabcdefghijkl" ;;
esac
GH
chmod +x "$work/stages-bin/gh"
full=$(git rev-parse HEAD)
# set refuses repo (init writes it), so the file is edited.
sed 's#"repo": "[^"]*"#"repo": "owner/carat"#' build/pipeline/derived.json > build/pipeline/derived.json.new &&
  mv build/pipeline/derived.json.new build/pipeline/derived.json
expect "run_state: ci-stages records each step's seconds" 0 "recorded 5 steps of run 42" \
  env PATH="$work/stages-bin:$PATH" FAKE_RUN=42 sh "$here/run_state.sh" ci-stages derived "$full"
expect "run_state: ci-stages names a step by its words, cut at 32 characters" 0 "^45$" state get derived metric.ci.build_the_editor_for_the_smoke
expect "run_state: ci-stages cuts a long step name with no underscore at 32 characters" 0 "^7$" state get derived metric.ci.abcdefghijklmnopqrstuvwxyzabcdef
expect "run_state: ci-stages records a fractional step, rounded to a tenth" 0 "^0[.]4$" state get derived metric.ci.resolve_the_spinel_commit
expect "run_state: ci-stages leaves out a step that rounds to nothing" 0 "^$" state get derived metric.ci.restore_the_toolchain_from_cache
env PATH="$work/stages-bin:$PATH" FAKE_RUN=43 FAKE_TEST=0 sh "$here/run_state.sh" ci-stages derived "$full" > /dev/null
expect "run_state: ci-stages replaces the previous run's stages" 0 "^$" state get derived metric.ci.compile_the_tests
expect "run_state: ci-stages records nothing and passes without a run" 0 "no ci run found" \
  env PATH="$work/stages-bin:$PATH" FAKE_RUN= sh "$here/run_state.sh" ci-stages derived "$full"
expect "run_state: ci-stages refuses a commit that is not full" 1 "not a full commit" state ci-stages derived abc
state metric derived ci_wait_calls=4 > /dev/null
state metric derived advisories_closed=3 advisories_left=2 > /dev/null

# The weighted tokens of a Workflow run's transcripts: a start of the
# session tier whose first message is repeated on two lines, and a record
# start of the cheap tier, whose model contains the tier alias of an agent
# file's model: line.
mkdir -p .claude/agents "$work/wf_one" "$work/wf_two"
echo "model: small" > .claude/agents/x.md
a1='{"type":"assistant","message":{"id":"msg_1","model":"vendor-large-1","content":[],"usage":{"input_tokens":2,"cache_creation_input_tokens":100,"cache_read_input_tokens":1000,"output_tokens":50}}}'
printf '%s\n' '{"type":"user","message":{"content":"go"}}' "$a1" "$a1" \
  '{"type":"assistant","message":{"id":"msg_2","model":"vendor-large-1","content":[],"usage":{"input_tokens":1,"cache_creation_input_tokens":0,"cache_read_input_tokens":0,"output_tokens":10}}}' > "$work/wf_one/agent-a.jsonl"
echo '{"description":"contributor: implement","workflowPhase":"Implement"}' > "$work/wf_one/agent-a.meta.json"
echo '{"type":"assistant","message":{"id":"msg_3","model":"vendor-small-1","content":[],"usage":{"input_tokens":4000,"cache_creation_input_tokens":0,"cache_read_input_tokens":0,"output_tokens":400}}}' > "$work/wf_one/agent-b.jsonl"
echo '{"description":"record","workflowPhase":"Check"}' > "$work/wf_one/agent-b.meta.json"
echo '{"type":"assistant","message":{"id":"msg_4","model":"vendor-large-1","content":[],"usage":{"input_tokens":4000,"cache_creation_input_tokens":0,"cache_read_input_tokens":0,"output_tokens":0}}}' > "$work/wf_two/agent-c.jsonl"
echo '{"description":"contributor: fix","workflowPhase":"Implement"}' > "$work/wf_two/agent-c.meta.json"
expect "run_state: tokens records each start" 0 "counted 2 starts of wf_one, 628 weighted tokens" state tokens derived "$work/wf_one"
expect "run_state: tokens counts a repeated message once" 0 "^implement/session/1163/478$" state get derived metric.start.1
expect "run_state: tokens weighs the cheap tier by its price" 0 "^record/cheap/4400/150$" state get derived metric.start.2
expect "run_state: tokens counts a directory once" 0 "wf_one is already counted" state tokens derived "$work/wf_one"
expect "run_state: tokens adds a later run's starts" 0 "counted 1 starts of wf_two, 4000 weighted tokens; the run's 4628 in all" state tokens derived "$work/wf_two"
expect "run_state: tokens sums the phase" 0 "^5163/4478/2$" state get derived metric.weighted.implement
expect "run_state: tokens refuses a missing directory" 1 "no directory" state tokens derived "$work/wf_none"
state set derived merged "$(git rev-parse --short=12 HEAD)" > /dev/null
state set derived pushes 1 > /dev/null
state history > /dev/null
expect "run_state: history takes only the stored first verdicts" 0 "^bench:0,ci:0,gates:1$" \
  awk -F'\t' 'NR == 2 { print $6 }' docs/metrics-backlog.tsv
expect "run_state: history groups the phase figures" 0 "^implement=1000/30,check=200/10$" awk -F'\t' 'NR == 2 { print $13 }' docs/metrics-backlog.tsv
expect "run_state: history sums the phase figures" 0 "^1200 40$" awk -F'\t' 'NR == 2 { print $11, $12 }' docs/metrics-backlog.tsv
expect "run_state: history records no estimate without a queue item" 0 "^-$" awk -F'\t' 'NR == 2 { print $15 }' docs/metrics-backlog.tsv
expect "run_state: history records the totals after the estimate" 0 "^7500 4[.]5$" awk -F'\t' 'NR == 2 { print $16, $17 }' docs/metrics-backlog.tsv
expect "run_state: history records the CI stages, waiting calls, and weighted tokens" 0 "^docs_lint=5,build_the_editor_for_the_smoke=45,resolve_the_spinel_commit=0[.]4,abcdefghijklmnopqrstuvwxyzabcdef=7 4 4628 implement=5163/4478/2,record=4400/150/1$" \
  awk -F'\t' 'NR == 2 { print $19, $20, $21, $22 }' docs/metrics-backlog.tsv
expect "run_state: history records the closing loop's advisories closed and left after the weighted phases" 0 "^3 2$" \
  awk -F'\t' 'NR == 2 { print $23, $24 }' docs/metrics-backlog.tsv

# The estimate: the size word of the change's item in the queue at the
# parent of its squash commit, against the run's total tokens and wall
# minutes (usage), with its output tokens beside them.
fresh estimate
printf '# Queue\n\n1. `sized` (T2, estimated small): one.\n2. `unsized` (T5): two, after `sized`.\n3. `large` (T4, estimated large): three.\n4. `quiet` (T6, estimated medium): four.\n5. `unmerged` (T6, estimated small): five.\n' > docs/queue-backlog.md
commit "docs: the queue"
echo squash >> README.md
commit "feat: the squash commit"
squash=$(git rev-parse --short=12 HEAD)
for name in sized unsized large quiet unmerged; do
  state init "$name" "chore/$name" > /dev/null
  [ "$name" = unmerged ] || state set "$name" merged "$squash" > /dev/null
done
state metric sized phase.implement=250000/30 phase.check=60000/10 > /dev/null
state metric large phase.implement=900000/30 > /dev/null
state usage sized 610000 20 > /dev/null
state usage large 2000000 50 > /dev/null
expect "run_state: budget names an overrun of total tokens" 0 "^over: estimated small, budget 500000 total tokens and 25 minutes, actual 610000 total tokens in 20[.]0 minutes, 310000 output tokens$" state budget sized
expect "run_state: budget passes a run under its budget" 0 "^under: estimated large, budget 2500000 total tokens, actual 2000000 total tokens in 50[.]0 minutes, 900000 output tokens$" state budget large
expect "run_state: budget says when no estimate was made" 0 "^no estimate: neither the run state nor a queue item of unsized states a size" state budget unsized
expect "run_state: budget says when no total tokens were recorded" 0 "^unmeasured: estimated medium, budget 1200000 total tokens, no total tokens recorded$" state budget quiet
expect "run_state: budget reads no estimate of an unmerged change" 0 "^no estimate: " state budget unmerged
# The plan's estimate, stored as metric.estimate, outlives the queue item:
# planned is in no queue, early is not merged, and a stored size wins
# over the queue's.
state init planned chore/planned > /dev/null
state set planned merged "$squash" > /dev/null
state metric planned estimate=medium phase.implement=200000/20 > /dev/null
state metric large estimate=medium > /dev/null
state init early chore/early > /dev/null
state metric early estimate=small phase.implement=1000/2 > /dev/null
state metric quiet estimate=huge > /dev/null
state usage planned 700000 10 > /dev/null
state usage early 400000 20 > /dev/null
expect "run_state: budget reads the stored estimate of a change with no queue item" 0 "^under: estimated medium, budget 1200000 total tokens, actual 700000 total tokens in 10[.]0 minutes, 200000 output tokens$" state budget planned
expect "run_state: the stored estimate wins over the queue item" 0 "^over: estimated medium, budget 1200000 total tokens, actual 2000000 total tokens" state budget large
expect "run_state: budget reads the stored estimate before the merge" 0 "^under: estimated small, budget 500000 total tokens and 25 minutes, actual 400000 total tokens in 20[.]0 minutes, 1000 output tokens$" state budget early
expect "run_state: budget names an overrun of wall minutes" 0 "^over: estimated small, budget 500000 total tokens and 25 minutes, actual 400001 total tokens in 30[.]0 minutes" state usage early 1 10
expect "run_state: a stored word that is not a size leaves the queue item's" 0 "^unmeasured: estimated medium" state budget quiet
state init minuteless chore/minuteless > /dev/null
state metric minuteless estimate=small total_tokens=1000 > /dev/null
expect "run_state: budget names no minutes when none were recorded" 0 "^under: estimated small, budget 500000 total tokens and 25 minutes, actual 1000 total tokens, " state budget minuteless
# tokens keys sprint-planning's own starts sprint (records-budget-scope);
# with no records change (planner-loop) budget sets nothing apart.
mkdir -p "$work/wf_sprint"
echo '{"type":"assistant","message":{"id":"msg_5","model":"vendor-large-1","content":[],"usage":{"input_tokens":1500000,"cache_creation_input_tokens":0,"cache_read_input_tokens":0,"output_tokens":0}}}' > "$work/wf_sprint/agent-d.jsonl"
echo '{"description":"security-reviewer: sprint","workflowPhase":"Review"}' > "$work/wf_sprint/agent-d.meta.json"
echo '{"type":"assistant","message":{"id":"msg_6","model":"vendor-large-1","content":[],"usage":{"input_tokens":100000,"cache_creation_input_tokens":0,"cache_read_input_tokens":0,"output_tokens":0}}}' > "$work/wf_sprint/agent-e.jsonl"
echo '{"description":"contributor: implement","workflowPhase":"Implement"}' > "$work/wf_sprint/agent-e.meta.json"
state init cost-9 chore/cost-9 > /dev/null
state metric cost-9 estimate=small phase.implement=30000/5 > /dev/null
state usage cost-9 1900000 20 > /dev/null
state tokens cost-9 "$work/wf_sprint" > /dev/null
expect "run_state: tokens keys a sprint review start sprint" 0 "^1500000/1500000/1 100000/100000/1$" \
  sh -c 'echo "$(sh "$1" get cost-9 metric.weighted.sprint) $(sh "$1" get cost-9 metric.weighted.implement)"' _ "$here/run_state.sh"
expect "run_state: budget sets no sprint starts apart, no records change left" 0 "^over: estimated small, budget 500000 total tokens and 25 minutes, actual 1900000 total tokens in 20[.]0 minutes, 30000 output tokens$" state budget cost-9
rm build/pipeline/minuteless.json
# spent, which the checker prints after a passing check: the output tokens
# so far against the output budget (TOKEN_BUDGETS / OUTPUT_SHARE) and the
# earlier starts' total tokens against the total budget, never a stop.
state init spending chore/spending > /dev/null
state metric spending estimate=medium phase.plan=20000/10 phase.implement=150000/60 > /dev/null
expect "run_state: spent passes a run under its budget" 0 "^under: 170000 output tokens so far, budget 200000 output tokens for medium [(]1200000 total tokens at 6 per output token[)]; 0 total tokens recorded by earlier starts, budget 1200000$" state spent spending
state metric spending phase.check=40000/12 > /dev/null
expect "run_state: spent names output tokens over the budget" 0 "^over: 210000 output tokens so far, budget 200000 output tokens for medium" state spent spending
state metric spending estimate=large > /dev/null
state usage spending 2600000 40 > /dev/null
expect "run_state: spent names earlier starts over the total budget" 0 "^over: 210000 output tokens so far, budget 416666 output tokens for large .*; 2600000 total tokens recorded by earlier starts, budget 2500000$" state spent spending
state init sizeless chore/sizeless > /dev/null
expect "run_state: spent says when no estimate was made" 0 "^no estimate: 0 output tokens so far; 0 total tokens recorded by earlier starts; neither the run state nor a queue item of sizeless states a size$" state spent sizeless
expect "run_state: spent never stops a run" 0 "^over: " state spent spending
expect "run_state: spent refuses a change with no run state" 1 "no run state for absent" state spent absent
# The workflow takes the line only in the shape it parses (SPENT_LINE,
# NO_ESTIMATE_LINE), written so grep -E reads it alike.
spent_re=$(sed -n 's/^const SPENT_LINE = \/\(.*\)\/$/\1/p' "$here/../.claude/workflows/deliver-change.js")
expect "run_state: the workflow reads the spent line" 0 "${spent_re:-no SPENT_LINE in the workflow}" state spent spending
none_re=$(sed -n 's/^const NO_ESTIMATE_LINE = \/\(.*\)\/$/\1/p' "$here/../.claude/workflows/deliver-change.js")
expect "run_state: the workflow reads the spent line without an estimate" 0 "${none_re:-no NO_ESTIMATE_LINE in the workflow}" state spent sizeless
rm build/pipeline/spending.json build/pipeline/sizeless.json
# A merged value that is not a commit hash never reaches git, where
# --output=FILE would write FILE: set refuses it, and one written by hand is
# no merge.
expect "run_state: set refuses an option-shaped merged value" 1 "merged is a commit hash" state set unmerged merged '--output=clobbered'
expect "run_state: set refuses an option-shaped pushed value" 1 "pushed is a commit hash" state set unmerged pushed '--output=clobbered'
awk '{ print } $0 == "  \"change\": \"unmerged\"," { print "  \"merged\": \"--output=clobbered\"," }' build/pipeline/unmerged.json > unmerged.json
mv unmerged.json build/pipeline/unmerged.json
expect "run_state: budget passes git only a commit hash as the merged value" 0 "^no estimate: " state budget unmerged
expect "run_state: pending skips an option-shaped merged value" 0 "^$" sh -c "sh '$here/run_state.sh' pending | grep -x unmerged; true"
expect "run_state: budget refuses a change without a run state" 1 "no run state for nothing" state budget nothing
state history > /dev/null
expect "run_state: history never passes the merged value to git as an option" 1 "" test -e clobbered
rm build/pipeline/unmerged.json
expect "run_state: history records the estimate" 0 "^medium small - medium$" \
  sh -c "awk -F'\t' '\$1 == \"large\" { l = \$15 } \$1 == \"sized\" { s = \$15 } \$1 == \"unsized\" { u = \$15 } \$1 == \"planned\" { p = \$15 } END { print l, s, u, p }' docs/metrics-backlog.tsv docs/metrics-feature.tsv"
expect "run_state: every history row has the header's columns" 0 "^24$" sh -c "awk -F'\t' '{ print NF }' docs/metrics-backlog.tsv docs/metrics-feature.tsv | sort -u"
expect "run_state: history appends a change with no lane queue item and a feat squash to the feature lane" 0 "^change planned feature backlog$" \
  sh -c "echo \$(cut -f1 docs/metrics-feature.tsv) \$(sh '$here/run_state.sh' lane planned) \$(sh '$here/run_state.sh' lane sized)"
# A change merged before the lanes: its squash parent holds only the one
# queue, which queue_at reads at that commit for the estimate; a squash
# subject of no known type goes to the feature lane, as no lane item says.
fresh oldqueue
printf '# Queue\n\n1. `old` (T2, estimated large): one.\n' > docs/queue.md
commit "docs: the queue before the lanes"
echo squash >> README.md
commit "fix: the squash commit"
state init old chore/old > /dev/null
state set old merged "$(git rev-parse --short=12 HEAD)" > /dev/null
echo odd >> README.md
commit "misc: a squash of no known type"
state init odd chore/odd > /dev/null
state set odd merged "$(git rev-parse --short=12 HEAD)" > /dev/null
state history > /dev/null
expect "run_state: history reads the estimate from the one queue at a squash parent before the lanes" 0 "^large$" awk -F'\t' '$1 == "old" { print $15 }' docs/metrics-backlog.tsv
expect "run_state: a squash subject of no known type goes to the feature lane" 0 "^feature odd$" sh -c "echo \$(sh '$here/run_state.sh' lane odd) \$(cut -f1 docs/metrics-feature.tsv | sed -n 2p)"
# BASE's two lane files, each with its header: neither header is a row, so
# a run named like the header's first column still gets its row.
commit "docs: record the lanes"
state init change chore/change > /dev/null
state set change merged "$(git rev-parse --short=12 HEAD)" > /dev/null
expect "run_state: history reads no lane file's header at BASE as a row" 0 "appended change" env BASE=HEAD sh "$here/run_state.sh" history

# The path scope: the stages a change's paths need since the merge base
# with main. A documentation-only change runs only docs-lint and gates, the
# others recorded passed with the note scoped; tools-test runs only when a
# path it reads (TOOLS_RE) changed; an unknown merge base runs every stage.
fresh scoped
state init scoped chore/scoped > /dev/null
echo notes > docs/notes.md
echo license > LICENSE
commit "docs: notes"
# scoped_check [CHANGE [BASE]]: the check of CHANGE (scoped) against BASE (main).
scoped_check() {
  env BASE="${2:-main}" STAGES="docs-lint dev-build test-run metrics tools-test gates" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check "${1:-scoped}"
}
# notes_of [CHANGE]: each stage's note, the fifth field of its record, or "ran".
notes_of() {
  for s in docs-lint dev-build test-run metrics tools-test gates; do
    printf '%s=%s ' "$s" "$(state get "${1:-scoped}" "stage.$s" | cut -d' ' -f5 | sed 's/^$/ran/')"
  done
  echo
}
expect "run_state: check on a documentation-only change skips a stage out of scope" 0 "^stage dev-build: no path changed since the merge base is one it checks, skipped$" scoped_check
expect "run_state: check on a documentation-only change runs only docs-lint and gates" 0 "^docs-lint=ran dev-build=scoped test-run=scoped metrics=scoped tools-test=scoped gates=ran $" notes_of
expect "run_state: a scoped stage is recorded passed at the head" 0 "^0 0s $(git rev-parse --short=12 HEAD) [^ ]+ scoped$" state get scoped stage.dev-build
printf 'rounds.carat\t3\nallocs.lh\t99.0\n' > "$work/stale.tsv"
mkdir -p build/metrics && cp "$work/stale.tsv" build/metrics/current.tsv
{ printf '%s\n' "$HISTORY_HEADER"; printf 'prev\t-\t-\t-\t-\t-\t-\tcarat=2\tlh=27\tlh=50.0\t-\t-\t-\t-\n'; } > "$work/scoped-history-backlog.tsv"
scoped_bench() {
  env METRICS_PREFIX="$work/scoped-history" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" bench scoped
}
expect "run_state: bench carries main's figures when the metrics stage was scoped" 0 "carried the figures of the history row of prev" scoped_bench
expect "run_state: bench replaces the older measurement with main's figures" 0 "^allocs[.]lh[[:space:]]27$" grep allocs build/metrics/current.tsv
expect "run_state: bench records main's figures as the change's" 0 "^27$" state get scoped metric.allocs.lh
mkdir -p carat/domain && echo code > carat/domain/x.rb
commit "feat: code"
scoped_check > /dev/null
expect "run_state: check on code touching no file tools-test reads skips only tools-test" 0 "^docs-lint=ran dev-build=ran test-run=ran metrics=ran tools-test=scoped gates=ran $" notes_of
echo tool > tools/y.sh
commit "chore: a tool"
scoped_check > /dev/null
expect "run_state: check on a change to a tool runs tools-test" 0 "tools-test=ran " notes_of
fresh unscoped
state init unscoped chore/unscoped > /dev/null
echo notes > docs/more.md
commit "docs: more"
scoped_check unscoped no-such-base > /dev/null
expect "run_state: check with no merge base runs every stage" 0 "^docs-lint=ran dev-build=ran test-run=ran metrics=ran tools-test=ran gates=ran $" notes_of unscoped
# Every repository path tools/tools_test.sh reads, through the tools
# directory's parent or in the generator kit, is one TOOLS_RE matches, so
# tools-test runs on it; prints each one missed, or checked.
tools_reads() {
  { grep -o '[$]here/[.][.]/[A-Za-z.][A-Za-z0-9_./-]*' "$here/tools_test.sh" | sed 's|^[$]here/[.][.]/||'
    sed -n '/^kit() {/,/^}/p' "$here/tools_test.sh" | sed -n '/tar -cf/,/tar -xf/p' | tr ' )' '\n\n' | grep -E '^[a-z][A-Za-z0-9_./-]*[.][a-z]+$'
  } | sort -u | while read -r p; do
    [ -d "$here/../$p" ] && p="$p/"
    printf '%s\n' "$p" | grep -q -E "$1" || echo "missed $p"
  done | awk '{ print; n++ } END { if (n == 0) print "checked" }'
}
tools_re=$(. "$here/rules.sh"; printf '%s' "$TOOLS_RE")
expect "rules: TOOLS_RE matches every repository path tools-test reads" 0 "^checked$" tools_reads "$tools_re"

# The benchmark from the check: the metrics stage's measurement against the
# last history row.
fresh bench
state init bench chore/bench > /dev/null
cat > "$work/bin/echo-make" <<'EOF'
#!/bin/sh
echo "make $*"
EOF
chmod +x "$work/bin/echo-make"
bench() {
  env MAKE="$work/bin/echo-make" sh "$here/run_state.sh" bench bench
}
expect "run_state: bench needs the metrics stage at HEAD" 1 "the metrics stage has not passed" bench
state stage bench metrics true > /dev/null
mkdir -p build/metrics
printf 'rounds.carat\t2\nallocs.lh\t27.0\nus.lh\t60.0\n' > build/metrics/current.tsv
{ printf '%s\n' "$HISTORY_HEADER"; printf 'prev\t-\t-\t-\t-\t-\t-\tcarat=2\tlh=27\tlh=50.0\t-\t-\t-\t-\n'; } > docs/metrics-backlog.tsv
expect "run_state: bench passes the same figures" 0 "same allocations and rounds" bench
expect "run_state: bench compares through make metrics-compare" 0 "^make --no-print-directory metrics-compare BASE_METRICS=build/metrics/last[.]tsv METRICS_OUT=build/metrics/current[.]tsv$" bench
expect "run_state: bench writes the last row as a base" 0 "^allocs[.]lh[[:space:]]27$" cat build/metrics/last.tsv
expect "run_state: bench records the measurement" 0 "^60[.]0$" state get bench metric.us.lh
printf 'rounds.carat\t2\nallocs.lh\t28.0\n' > build/metrics/current.tsv
expect "run_state: bench names a differing figure" 1 "^allocs[.]lh 27 -> 28[.]0$" bench
# A merged change without a history row yet is main's, not the last row.
state init merged-first chore/merged-first > /dev/null
state set merged-first merged "$(git rev-parse --short=12 HEAD)" > /dev/null
state metric merged-first rounds.carat=2 allocs.lh=28.0 us.lh=61.0 > /dev/null
expect "run_state: bench compares with the merged change that has no history row" 0 "^bench: same allocations and rounds as the run state of merged-first" bench
expect "run_state: bench writes the pending change's figures as a base" 0 "^allocs[.]lh[[:space:]]28[.]0$" cat build/metrics/last.tsv
printf 'rounds.carat\t2\nallocs.lh\t27.0\n' > build/metrics/current.tsv
expect "run_state: bench names a figure that differs from the pending change's" 1 "^allocs[.]lh 28[.]0 -> 27[.]0$" bench
rm build/pipeline/merged-first.json
# lane-isolation: run from the main checkout while the change's lane
# exists, bench reads and writes the lane's metrics, none in the main
# checkout's shared build/.
mkdir -p tmp/.lane-bench/build/metrics
cp build/metrics/current.tsv tmp/.lane-bench/build/metrics/current.tsv
rm -f build/metrics/last.tsv
expect "run_state: bench from the main checkout compares the lane's metrics" 0 "^make --no-print-directory metrics-compare BASE_METRICS=tmp/[.]lane-bench/build/metrics/last[.]tsv METRICS_OUT=tmp/[.]lane-bench/build/metrics/current[.]tsv$" bench
expect "run_state: bench's files land under the lane, none in the main checkout's build/" 0 "^lane none$" \
  sh -c 'echo $([ -f tmp/.lane-bench/build/metrics/last.tsv ] && echo lane) $([ -f build/metrics/last.tsv ] && echo main || echo none)'
rm -rf tmp/.lane-bench
state init merged-bare chore/merged-bare > /dev/null
state set merged-bare merged "$(git rev-parse --short=12 HEAD)" > /dev/null
expect "run_state: bench does not compare with a pending change without figures" 1 "has no recorded allocations or rounds" \
  env MAKE="$work/bin/echo-make" sh "$here/run_state.sh" bench bench
rm build/pipeline/merged-bare.json
echo more >> README.md
commit "docs: more"
expect "run_state: bench refuses a measurement of another commit" 1 "passed at another commit" bench

# cache-reuse: main's measured figures are stored once per main commit and a
# bench compares with them, building nothing; a regression is the one
# difference that needs the benchmark agent, which then builds nothing.
fresh bench-store
state init bench-store chore/bench-store > /dev/null
state stage bench-store metrics true > /dev/null
mkdir -p build/metrics
printf 'rounds.carat\t2\nallocs.lh\t28.0\nus.lh\t60.0\n' > build/metrics/current.tsv
{ printf '%s\n' "$HISTORY_HEADER"; printf 'prev\t-\t-\t-\t-\t-\t-\tcarat=2\tlh=27\tlh=50.0\t-\t-\t-\t-\n'; } > docs/metrics-backlog.tsv
cat > "$work/bin/fail-make" <<'EOF2'
#!/bin/sh
echo "make $*"
exit 1
EOF2
chmod +x "$work/bin/fail-make"
store_bench() {
  env BASE=main MAKE="${1:-$work/bin/echo-make}" sh "$here/run_state.sh" bench bench-store
}
# A make that records its arguments and fails when an output the measuring
# script reads stands in the base worktree, as a planted one would.
cat > "$work/bin/rec-make" <<EOF3
#!/bin/sh
echo "make \$*" >> "$work/make-args"
dir=.
[ "\$1" = -C ] && dir=\$2
for f in build/dev/carat.timing build/test/run_all.timing build/bench/keys-budget; do
  if [ -e "\$dir/\$f" ]; then echo "a planted \$f stood at the build" >&2; exit 1; fi
done
exit 0
EOF3
chmod +x "$work/bin/rec-make"
store_figures() {
  env BASE=main MAKE="${SAVE_MAKE:-$work/bin/rec-make}" sh "$here/run_state.sh" base-figures bench-store "$@"
}
expect "run_state: base-figures says none are stored for main's commit" 1 "none stored for main $(git rev-parse --short=12 main)" store_figures
expect "run_state: bench without stored figures compares with the recorded ones and names the difference" 1 "^allocs[.]lh 27 -> 28[.]0$" store_bench
# Main's own measuring script, a tracked file of main: base-figures save runs
# it in tmp/.base, so the figures are never a file anyone could have written.
git_q worktree add -q --detach tmp/.mk main
printf '#!/bin/sh\nprintf "rounds.carat\\t2\\nallocs.lh\\t28.0\\nus.lh\\t55.0\\nus.j\\t?\\n" > "$2"\n' > tmp/.mk/tools/metrics.sh
git -C tmp/.mk add tools/metrics.sh
git -C tmp/.mk -c user.name=Claude -c user.email=noreply@anthropic.com commit -q -m "chore: measure" -m "$TRAILER"
git_q update-ref refs/heads/main "$(git -C tmp/.mk rev-parse HEAD)"
git_q worktree remove --force tmp/.mk
git_q worktree add -q --detach tmp/.base main
mkdir -p tmp/.base/build/metrics
# A planted measurement that would hide a regression (cache-reuse, the stored
# figures' trust): save never copies it, and refuses a changed script.
printf 'rounds.carat\t2\nallocs.lh\t999.0\nus.lh\t1.0\n' > tmp/.base/build/metrics/current.tsv
printf '#!/bin/sh\nprintf "rounds.carat\\t2\\nallocs.lh\\t999.0\\n" > "$2"\n' > tmp/.base/tools/metrics.sh
expect "run_state: base-figures save refuses a base whose measuring script was changed" 1 "tracked files of tmp/.base differ" store_figures save
git -C tmp/.base checkout -q -- tools/metrics.sh
rm -f tmp/.base/tools/metrics.sh
expect "run_state: base-figures save refuses a base whose measuring script was removed" 1 "tracked files of tmp/.base differ" store_figures save
git -C tmp/.base checkout -q -- tools/metrics.sh
# The outputs the script reads are removed before the build (cache-reuse, the
# measurement of untracked build outputs): planted ones never reach it, and
# the build is main's make with the lane's toolchain and cache.
mkdir -p tmp/.base/build/dev tmp/.base/build/test tmp/.base/build/bench
: > tmp/.base/build/dev/carat.timing
: > tmp/.base/build/test/run_all.timing
: > tmp/.base/build/bench/keys-budget
: > "$work/make-args"
# An untracked makefile in the base would be read by make before main's.
printf 'all:\n\ttrue\n' > tmp/.base/GNUmakefile
expect "run_state: base-figures save refuses an untracked GNUmakefile in the base" 1 "untracked GNUmakefile" store_figures save
rm -f tmp/.base/GNUmakefile
printf 'all:\n\ttrue\n' > tmp/.base/makefile
expect "run_state: base-figures save refuses an untracked makefile in the base" 1 "untracked makefile" store_figures save
rm -f tmp/.base/makefile
# Nor may any other untracked file stand there: the build would read it.
echo planted > tmp/.base/planted_source.rb
expect "run_state: base-figures save refuses an untracked source file in the base" 1 "holds an untracked file, which the build would measure as main's: planted_source[.]rb" store_figures save
rm -f tmp/.base/planted_source.rb
store_figures_failing() {
  SAVE_MAKE="$work/bin/fail-make" store_figures "$@"
}
expect "run_state: base-figures save refuses a base whose build failed" 1 "main's build failed in tmp/.base" store_figures_failing save
expect "run_state: base-figures save stores main's own measurement of the base worktree, not the planted file" 0 "stored the figures of main $(git rev-parse --short=12 main)" store_figures save
expect "run_state: base-figures save built main in the base with the lane's toolchain and cache, planted outputs removed first" 0 "^make -C tmp/.base dev-build test-build bench-budget PREFIX=\S+/tmp/[.]toolchain SPINEL_CACHE_DIR=\S+/build/spinel-cache$" tail -n 1 "$work/make-args"
expect "run_state: base-figures stores the commit and the figures, dropping an unmeasured one" 0 "^main $(git rev-parse main) allocs[.]lh 28[.]0 rounds[.]carat 2 us[.]lh 55[.]0$" \
  sh -c "{ sed -n 1p build/pipeline/main-figures.tsv | tr '\n' ' '; sed '1d' build/pipeline/main-figures.tsv | sort | tr '\t\n' '  '; } | sed 's/ \$//'"
expect "run_state: base-figures says the figures are stored and nothing is built" 0 "are stored; build nothing" store_figures
expect "run_state: bench compares with the stored figures of main, passing when no more allocations or rounds" 0 "^bench: no regression against the figures of main stored at $(git rev-parse --short=12 main)$" store_bench
expect "run_state: bench against stored figures runs only metrics-compare, building nothing" 0 "^make --no-print-directory metrics-compare BASE_METRICS=build/metrics/last[.]tsv METRICS_OUT=build/metrics/current[.]tsv$" store_bench
expect "run_state: bench takes the stored figures as the base" 0 "^allocs[.]lh[[:space:]]28[.]0$" grep allocs build/metrics/last.tsv
expect "run_state: bench against stored figures fails on a regression" 1 "^bench: regression against the figures of main stored at" store_bench "$work/bin/fail-make"
printf 'rounds.carat\t2\nallocs.lh\t20.0\n' > build/metrics/current.tsv
expect "run_state: bench against stored figures passes on fewer allocations, which need no agent" 0 "^bench: no regression against" store_bench
git_q checkout -q main
echo moved >> README.md
commit "docs: main moved"
git_q checkout -q chore/bench-store
{ printf '%s\n' "$HISTORY_HEADER"; printf 'prev\t-\t-\t-\t-\t-\t-\tcarat=2\tlh=27\tlh=50.0\t-\t-\t-\t-\n'; } > docs/metrics-backlog.tsv
expect "run_state: base-figures stored for an older main commit are stale" 1 "none stored for main $(git rev-parse --short=12 main)" store_figures
expect "run_state: base-figures save refuses a base worktree that is not at main" 1 "tmp/.base is not at main" store_figures save
expect "run_state: bench falls back to the recorded figures once main moved" 1 "^bench: differs from the history row of prev:$" store_bench
git_q worktree remove --force tmp/.base

# cache-reuse: the carried check. When every stage holds a pass record at the
# head, the command says so with the spent line and bench's result, which
# the workflow takes in place of a checker start; any other state is not
# carried and starts the checker.
fresh carried
state init carried chore/carried > /dev/null
echo notes > docs/notes.md
commit "docs: notes"
carried_stages="docs-lint dev-build diagnose metrics gates"
{ printf '%s\n' "$HISTORY_HEADER"; printf 'prev\t-\t-\t-\t-\t-\t-\tcarat=2\tlh=27\tlh=50.0\t-\t-\t-\t-\n'; } > "$work/carried-history-backlog.tsv"
carried_run() {
  env BASE=main STAGES="$carried_stages" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check carried
}
carried_cmd() {
  env BASE=main STAGES="$carried_stages" METRICS_PREFIX="$work/carried-history" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" carried carried "$@"
}
carried_run > /dev/null
carried_head=$(git rev-parse --short=12 HEAD)
expect "run_state: carried says every stage passed at the head when each holds a pass record and diagnose is scoped out" 0 "^carried: every stage passed at $carried_head; no stage ran$" carried_cmd "$carried_head"
expect "run_state: carried gives the spent line the checker would" 0 "^spent: (no estimate|under|over): " carried_cmd "$carried_head"
expect "run_state: carried gives bench's result" 0 "^carried: bench same$" carried_cmd "$carried_head"
expect "run_state: carried refuses a commit that is not the head" 1 "^carried: no: $(git rev-parse --short=12 main) is not HEAD $carried_head$" carried_cmd "$(git rev-parse --short=12 main)"
echo more >> docs/notes.md
commit "docs: more notes"
expect "run_state: carried is not carried when a stage passed at another commit" 1 "^carried: no: stage docs-lint passed at another commit$" carried_cmd "$(git rev-parse --short=12 HEAD)"
carried_run > /dev/null
echo code > carat-code.rb
commit "feat: code"
carried_run > /dev/null
expect "run_state: carried is not carried when diagnose ran, since check runs it again" 1 "^carried: no: stage diagnose runs again$" carried_cmd "$(git rev-parse --short=12 HEAD)"
rm -f build/pipeline/carried.json
state init carried chore/carried > /dev/null
expect "run_state: carried is not carried when a stage has no pass record" 1 "^carried: no: stage docs-lint has no pass record$" carried_cmd "$(git rev-parse --short=12 HEAD)"
# The stage list is read as text, never by running make in the working tree:
# the committed Makefile's FAST_STAGES line, and a planted untracked makefile
# is neither read nor run, the carry refusing while one stands.
fresh carriedmk
git_q checkout -q main
printf '## build: compile\nbuild:\n\ttrue\nFAST_STAGES := %s\n' "$carried_stages" > Makefile
commit "chore: stages"
git_q checkout -q -B chore/carriedmk
state init carriedmk chore/carriedmk > /dev/null
echo notes > docs/notes.md
commit "docs: notes"
carried_run_mk() {
  env BASE=main STAGES="$carried_stages" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check carriedmk
}
carried_text() {
  env BASE=main METRICS_PREFIX="$work/carried-history" MAKE="$work/bin/make-must-not-run" sh "$here/run_state.sh" carried carriedmk "$@"
}
printf '#!/bin/sh\necho "make ran: $*" >&2\nexit 9\n' > "$work/bin/make-must-not-run"
chmod +x "$work/bin/make-must-not-run"
carried_run_mk > /dev/null
carriedmk_head=$(git rev-parse --short=12 HEAD)
expect "run_state: carried reads the stage list from the committed Makefile as text, running no make" 0 "^carried: every stage passed at $carriedmk_head; no stage ran$" carried_text "$carriedmk_head"
printf 'stages:\n\t@echo docs-lint\n' > GNUmakefile
expect "run_state: carried refuses while an untracked GNUmakefile stands" 1 "^carried: no: an untracked makefile stands: GNUmakefile$" carried_text "$carriedmk_head"
rm -f GNUmakefile
printf 'stages:\n\t@echo docs-lint\n' > makefile
expect "run_state: carried refuses while an untracked makefile stands" 1 "^carried: no: an untracked makefile stands: makefile$" carried_text "$carriedmk_head"
rm -f makefile
# A recorded CI head is the pushed head, and a merged commit the pull
# request's squash commit on main, resolved with git; an agent's swapped or
# mistyped value is refused naming both (merge-record-check).
fresh merges
state init merges chore/merges > /dev/null
state init nopush chore/nopush > /dev/null
echo work >> README.md
commit "feat: work"
pushed_full=$(git rev-parse HEAD)
head12=$(printf '%s' "$pushed_full" | cut -c1-12)
expect "run_state: set refuses a CI record before a push" 1 "no pushed head is recorded for nopush" state set nopush ci "green $head12"
state set merges pushed "$pushed_full" > /dev/null
state set merges ci "green $pushed_full" > /dev/null
expect "run_state: set stores the pushed head as the CI head" 0 "^green $head12\$" state get merges ci
# A commit of the branch is no merge, whatever its subject or its place in
# HEAD's history (merged-from-main): merged names a commit of main only.
echo branch > branch.txt
commit "fix: a branch commit titled like a squash (#8)"
branch_commit=$(git rev-parse --short=12 HEAD)
state init branchpr chore/branchpr > /dev/null
expect "run_state: set refuses a branch commit with no pull request recorded as merged" 1 "refused: $branch_commit is no commit on main" env BASE=main sh "$here/run_state.sh" set branchpr merged "$branch_commit"
state set branchpr pr 8 > /dev/null
expect "run_state: set refuses a branch commit titled like the squash commit when main has none" 1 "refused: $branch_commit is not the squash commit of pull request #8 on main, none" env BASE=main sh "$here/run_state.sh" set branchpr merged "$branch_commit"
git_q checkout -q main
echo squash >> README.md
commit "fix: the work (#7)"
squash=$(git rev-parse --short=12 HEAD)
echo later >> README.md
commit "fix: later (#17)"
later=$(git rev-parse --short=12 HEAD)
typo=$(printf '%s' "$squash" | cut -c1-11)$(printf '%s' "$squash" | cut -c12 | tr '0-9a-f' '1-9a-f0')
expect "run_state: set refuses a CI head not the pushed head" 1 "refused: the CI head $squash is not the pushed head $pushed_full" state set merges ci "green $squash"
expect "run_state: phase refuses a CI head not the pushed head" 1 "refused: the CI head $squash is not the pushed head $pushed_full" state phase merges ci "$squash"
state phase merges ci "$head12" > /dev/null
expect "run_state: phase records the CI phase at the pushed head" 0 "^$head12\$" state get merges phase.ci
expect "run_state: set refuses a merged commit not on main" 1 "refused: $head12 is no commit on main" env BASE=main sh "$here/run_state.sh" set merges merged "$head12"
state set merges pr 7 > /dev/null
expect "run_state: set refuses a merged commit that is not the pull request's squash commit" 1 "refused: $later is not the squash commit of pull request #7 on main, $squash" env BASE=main sh "$here/run_state.sh" set merges merged "$later"
expect "run_state: set refuses the pushed head as the merged commit" 1 "refused: $head12 is not the squash commit of pull request #7 on main, $squash" env BASE=main sh "$here/run_state.sh" set merges merged "$head12"
expect "run_state: set refuses a mistyped merged commit" 1 "refused: $typo is not the squash commit of pull request #7 on main, $squash" env BASE=main sh "$here/run_state.sh" set merges merged "$typo"
expect "run_state: phase refuses a merge that is not the pull request's squash commit" 1 "refused: $later is not the squash commit of pull request #7 on main, $squash" env BASE=main sh "$here/run_state.sh" phase merges merge "$later"
expect "run_state: a refused merged record writes nothing" 0 "^\$" state get merges merged
# The squash commit's last line is exactly the trailer: #307's ended with
# it and a stray double quote, which the merge phase let through
# (cheap-tier); both set merged and the merged word of phase refuse it.
echo quoted >> README.md
git_q add -A
git_q commit -q -m "fix: quoted (#9)" -m "$TRAILER\""
quoted=$(git rev-parse --short=12 HEAD)
state init quotes chore/quotes > /dev/null
state set quotes pr 9 > /dev/null
expect "run_state: set merged refuses a squash commit with a stray quote after the trailer" 1 "refused: the squash commit $quoted ends with \"Co-Authored-By: Claude [^\"]*>\"\", not exactly the co-author trailer" env BASE=main sh "$here/run_state.sh" set quotes merged "$quoted"
expect "run_state: phase refuses a merge at a squash commit with a stray quote after the trailer" 1 "not exactly the co-author trailer" env BASE=main sh "$here/run_state.sh" phase quotes merge "$quoted"
expect "run_state: a squash commit refused for its trailer is not recorded merged" 0 "^\$" state get quotes merged
git_q reset -q --hard HEAD~1
env BASE=main sh "$here/run_state.sh" set merges merged "$squash" > /dev/null
expect "run_state: set records the pull request's squash commit as merged" 0 "^$squash\$" state get merges merged
env BASE=main sh "$here/run_state.sh" phase merges merge "$squash" > /dev/null
expect "run_state: phase records the merge at the pull request's squash commit" 0 "^$squash\$" state get merges phase.merge
# The close records merge, retro, and report at the merged commit by name,
# the squash commit the run state resolves, whatever sha the merger
# reported; a reported commit that differs is noted naming both
# (record-squash-commit).
env BASE=main sh "$here/run_state.sh" phase merges merge merged "$head12" > /dev/null
expect "run_state: phase merged records the merge at the squash commit, not the reported head" 0 "^$squash\$" state get merges phase.merge
expect "run_state: phase merged notes the reported head beside the squash commit" 0 "merge-disagreement the merged commit reported, $head12, is not the squash commit on main, $squash, recorded instead" state show merges
env BASE=main sh "$here/run_state.sh" phase merges retro merged > /dev/null
env BASE=main sh "$here/run_state.sh" phase merges report merged > /dev/null
expect "run_state: phase merged records the retro and report at the squash commit" 0 "^$squash $squash\$" sh -c 'echo "$(sh "$1" get merges phase.retro) $(sh "$1" get merges phase.report)"' _ "$here/run_state.sh"
expect "run_state: phase merged notes no agreeing reported commit" 0 "^1\$" sh -c 'env BASE=main sh "$1" phase merges merge merged "$2" > /dev/null && sh "$1" show merges | grep -c merge-disagreement' _ "$here/run_state.sh" "$squash"
expect "run_state: phase merged refuses a phase other than merge, retro, or report" 1 "only merge, retro, and report are recorded at the merged commit, not ci" env BASE=main sh "$here/run_state.sh" phase merges ci merged
expect "run_state: phase merged refuses a change with no pull request or merged commit" 1 "nopush records neither a pull request nor a merged commit" env BASE=main sh "$here/run_state.sh" phase nopush merge merged
env BASE=main sh "$here/run_state.sh" set nopush merged "$squash" > /dev/null
state set nopush pr 17 > /dev/null
expect "run_state: phase merged refuses a recorded merged that is not the squash commit" 1 "the recorded merged commit $squash is not the squash commit of pull request #17 on main, $later" env BASE=main sh "$here/run_state.sh" phase nopush merge merged
# The merge phase records its merged commit with it, so no run state holds
# phase.merge with merged empty, which review-due could not count
# (merged-record): vim-folds-windows held one after its merger's set merged
# did not run.
state init closes chore/closes > /dev/null
state set closes pr 7 > /dev/null
env BASE=main sh "$here/run_state.sh" phase closes merge merged > /dev/null
expect "run_state: phase merged records the merged commit with the merge phase" 0 "^$squash $squash\$" sh -c 'echo "$(sh "$1" get closes merged) $(sh "$1" get closes phase.merge)"' _ "$here/run_state.sh"
state init closeat chore/closeat > /dev/null
env BASE=main sh "$here/run_state.sh" phase closeat merge "$squash" > /dev/null
expect "run_state: phase merge at a commit records it as the merged commit" 0 "^$squash $squash\$" sh -c 'echo "$(sh "$1" get closeat merged) $(sh "$1" get closeat phase.merge)"' _ "$here/run_state.sh"
state init closeother chore/closeother > /dev/null
env BASE=main sh "$here/run_state.sh" set closeother merged "$squash" > /dev/null
expect "run_state: phase merge refuses a commit other than the recorded merged" 1 "phase: refused: the recorded merged commit $squash is not the merge's commit $later" env BASE=main sh "$here/run_state.sh" phase closeother merge "$later"
expect "run_state: a refused merge phase writes neither value" 0 "^$squash \$" sh -c 'echo "$(sh "$1" get closeother merged) $(sh "$1" get closeother phase.merge)"' _ "$here/run_state.sh"

# Sprints: review-due counts the history rows after the last sprint's last
# change, then the merged changes without a row. mrow CHANGE MERGED
# ESTIMATE TOKENS MINUTES FIRST: a history row with those columns.
mrow() {
  printf '%s\t-\t%s\t-\t-\t%s\t-\t-\t-\t-\t-\t-\t-\t-\t%s\t%s\t%s\t-\n' "$1" "$2" "$6" "$3" "$4" "$5"
}
# A change whose queue item, at its squash commit's parent, carries the
# words "beyond the sprint" in its parenthesis is not counted toward the five,
# every such change (sprint-count-t0), and the groomed row ends at
# the fifth counted change, so a later exception's row goes to the next
# sprint; an item marked only "the user-approved exception", which lifts the
# one-pipeline limit, still counts (sprint-tidy, review-coverage).
fresh exception
printf 'sprint\tlast\nsprint-0\tseed\n' > docs/sprints.tsv
printf '# Backlog\n' > docs/backlog.md
{ printf '%s\n' "$HISTORY_HEADER"; mrow seed bbb222 small 1 1 -; mrow e1 c1 small 1 1 -; mrow e2 c2 small 1 1 -; mrow e3 c3 small 1 1 -; mrow e4 c4 small 1 1 -; } > docs/metrics-backlog.tsv
printf '# Queue\n\n## Sprint 1\n\n1. `x1` (T2 user request, estimated small, user-approved beyond the sprint): one.\n2. `e5` (T1 pipeline, estimated small, the user-approved exception): review-due counts a change beyond the sprint toward the five.\n3. `x2` (T2 user request, estimated small, beyond the sprint): two.\n' > docs/queue-backlog.md
commit "docs: the queue"
echo x1 >> README.md
commit "feat: x1"
state init x1 chore/x1 > /dev/null
state set x1 merged "$(git rev-parse --short=12 HEAD)" > /dev/null
expect "run_state: review-due leaves a change beyond the sprint out of the count" 1 "^not due: sprint-1 has 4 of 5 changes merged [(]e1, e2, e3, e4, x1[)]; not counted, beyond the sprint: x1\$" state review-due
echo e5 >> README.md
commit "feat: e5"
state init e5 chore/e5 > /dev/null
state set e5 merged "$(git rev-parse --short=12 HEAD)" > /dev/null
expect "run_state: review-due is due at the fifth counted merge beside an exception, an item marked only for the pipeline limit counted" 0 "^due: sprint-1 has 5 changes merged [(]e1, e2, e3, e4, e5, x1[)]; combined diff bbb222[.][.]origin/main; sweep: no\$" state review-due
state history > /dev/null
mkdir -p build/plan
echo sprint-1 > build/plan/sprint
state init sprint-1 main > /dev/null 2>&1
state review sprint-1 periodic-security pass "diff blocking=0" > /dev/null
state groom sprint-1-records > /dev/null
expect "run_state: the groomed sprint row ends at the fifth counted change in merge order, its exception inside" 0 "^sprint-1 e5 6 e1,e2,e3,e4,x1,e5 " sh -c "tail -1 docs/sprints.tsv | tr '\t' ' '"
expect "run_state: sprint-row prints the row groom appended" 0 "^same$" sh -c '[ "$(sh "$1/run_state.sh" sprint-row "$(git rev-parse --short=12 HEAD)")" = "$(tail -1 docs/sprints.tsv)" ] && echo same' _ "$here"
echo x2 >> README.md
commit "feat: x2"
state init x2 chore/x2 > /dev/null
state set x2 merged "$(git rev-parse --short=12 HEAD)" > /dev/null
expect "run_state: review-due leaves the next sprint's exception out of its count" 1 "^not due: sprint-2 has 0 of 5 changes merged [(]x2[)]; not counted, beyond the sprint: x2\$" state review-due
printf '4. `x3` (T2 user request, estimated small, beyond the sprint): three.\n' >> docs/queue-backlog.md
commit "docs: x3 queued"
echo x3 >> README.md
commit "feat: x3"
state init x3 chore/x3 > /dev/null
state set x3 merged "$(git rev-parse --short=12 HEAD)" > /dev/null
expect "run_state: review-due leaves out every change beyond the sprint" 1 "^not due: sprint-2 has 0 of 5 changes merged [(]x2, x3[)]; not counted, beyond the sprint: x2, x3\$" state review-due
state history > /dev/null
printf 'sprint-2\tx3\n' >> docs/sprints.tsv
printf '# Queue\n\n## Sprint 4\n\nThe user-approved exception: `y1` (T1 pipeline, estimated small, beyond the sprint): first.\n' > docs/queue-feature.md
echo y1 >> README.md
commit "chore: y1 with the plan naming it"
state init y1 chore/y1 > /dev/null
state set y1 merged "$(git rev-parse --short=12 HEAD)" > /dev/null
expect "run_state: review-due leaves out a change the exception line of its merged commit's queue names" 1 "^not due: sprint-3 has 0 of 5 changes merged [(]y1[)]; not counted, beyond the sprint: y1\$" state review-due
# The parent's queue holds y2 unmarked and its package step's plan marks it
# beyond the sprint at the merged commit: queue_class reads both queues.
state history > /dev/null
printf 'sprint-3\ty1\n' >> docs/sprints.tsv
printf '# Queue\n\n## Sprint 5\n\n1. `y2` (T1 pipeline, estimated small): second.\n' > docs/queue-feature.md
commit "docs: y2 queued"
printf '# Queue\n\n## Sprint 5\n\n1. `y2` (T1 pipeline, estimated small, beyond the sprint): second.\n' > docs/queue-feature.md
echo y2 >> README.md
commit "chore: y2 with the plan marking it"
state init y2 chore/y2 > /dev/null
state set y2 merged "$(git rev-parse --short=12 HEAD)" > /dev/null
expect "run_state: review-due leaves out a change its merged commit's queue marks beyond the sprint though the parent's held it unmarked" 1 "^not due: sprint-4 has 0 of 5 changes merged [(]y2[)]; not counted, beyond the sprint: y2\$" state review-due
# A sprint counts only its queue's Sprint N items and their split parts: a
# T0 item, a change the exception paragraph puts outside the 3 (not one it
# names after "run"), and a pool item are left out, each named by its
# reason, in merge order or not; an item under a sub-heading of the sprint
# counts, and so does a pool item split from a counted sibling part (u1-c
# beside u1-b, u1 itself unmerged) (sprint-count-t0).
fresh sprintcount
printf 'sprint\tlast\nsprint-16\tseed\n' > docs/sprints.tsv
printf '# Backlog\n' > docs/backlog.md
{ printf '%s\n' "$HISTORY_HEADER"; mrow seed bbb222 small 1 1 -; } > docs/metrics-backlog.tsv
printf '# Queue: backlog\n\n## Sprint 17\n\nThe user-approved exception (a note): the three are the user%ss; `o1` and `o2`\n(Pool 1 and 2) run before `s1`, outside the 3, `o1` next.\n\n1. `s1` (T2 user request, estimated small): one.\n2. `t1` (T0 security High (9), estimated small): urgent.\n3. `t10` (T1 pipeline defect, estimated small): not T0.\n\n### Split\n\n4. `u1-b` (T2, estimated small, the first part of `u1`): a sprint item under a sub-heading.\n\n## Pool\n\n1. `o1` (T1 pipeline defect, estimated small): outside.\n2. `o2` (T1, estimated small): outside too.\n3. `s1-b` (T2, estimated small, the rest of `s1`, split): the rest.\n4. `p1` (T2, estimated small): a pool item.\n5. `u1-c` (T2, estimated small, the rest of `u1`, split): beside its counted sibling part.\n' "'" > docs/queue-backlog.md
commit "docs: the queue"
for c in s1-b o1 t1 u1-c t10 o2 s1 p1 u1-b; do
  echo "$c" >> README.md
  commit "feat: $c"
  state init "$c" "chore/$c" > /dev/null
  state set "$c" merged "$(git rev-parse --short=12 HEAD)" > /dev/null
done
count_line=$(state review-due)
expect "run_state: review-due leaves a T0 change out of the count" 0 "; not counted, T0: t1(;|\$)" echo "$count_line"
expect "run_state: review-due leaves out a change the exception line puts outside the 3, not one it names after run" 0 "; not counted, outside the 3: o1, o2(;|\$)" echo "$count_line"
# counted NAME: whether review-due's line names NAME in its merged list,
# the part before the first ")", and leaves it out of every not-counted
# list, the part after it, so each counted scenario is proven by its own
# name and a change review-due never saw does not pass.
counted() {
  if ! printf '%s\n' "${count_line%%)*}" | grep -Eq -- "[(, ]$1(,|\$)"; then
    echo "unseen $1"
    return
  fi
  case "$(printf '%s\n' "${count_line#*)}" | grep -E -- "[ ,]$1(,|;|\$)")" in
    "") echo "counted $1" ;;
    *) echo "left out $1" ;;
  esac
}
expect "run_state: review-due counts a split part of a sprint item" 0 "^counted s1-b\$" counted s1-b
expect "run_state: review-due counts an item under a sub-heading of its sprint" 0 "^counted u1-b\$" counted u1-b
expect "run_state: review-due counts a pool item split from a counted sibling part" 0 "^counted u1-c\$" counted u1-c
expect "run_state: review-due leaves a pool item out of the count" 0 "^not due: sprint-17 has 5 of 6 changes merged .*; not counted, not a sprint item: p1\$" echo "$count_line"
expect "run_state: review-due names each change left out by its reason" 1 "^not due: sprint-17 has 5 of 6 changes merged [(]o1, o2, p1, s1-b, s1, t1, t10, u1-b, u1-c[)]; not counted, outside the 3: o1, o2; not counted, T0: t1; not counted, not a sprint item: p1\$" state review-due
# An exception paragraph of one line puts out the changes it names in
# backticks before "run" (x1, x2); a name it leaves bare (x3) stays counted
# as its sprint item (contributor-tier-high).
fresh sprintoutside
printf 'sprint\tlast\nsprint-16\tseed\n' > docs/sprints.tsv
printf '# Backlog\n' > docs/backlog.md
{ printf '%s\n' "$HISTORY_HEADER"; mrow seed bbb222 small 1 1 -; } > docs/metrics-backlog.tsv
printf '# Queue: backlog\n\n## Sprint 17\n\nThe user-approved exception (a date, a decision): `x1` and `x2` run in the backlog lane, outside the 3.\n\nThe user-approved exception (bare names): x3 and x4 run in the backlog lane, outside the 3.\n\n1. `x3` (T2 user request, estimated small): one.\n' > docs/queue-backlog.md
commit "docs: the queue"
for c in x1 x2 x3; do
  echo "$c" >> README.md
  commit "feat: $c"
  state init "$c" "chore/$c" > /dev/null
  state set "$c" merged "$(git rev-parse --short=12 HEAD)" > /dev/null
done
expect "run_state: review-due leaves out the changes a one-line exception paragraph names in backticks before run, not a bare name" 1 "^not due: sprint-17 has 1 of 6 changes merged [(]x1, x2, x3[)]; not counted, outside the 3: x1, x2\$" state review-due
# From sprint-17 a sprint is six counted changes, three features and three
# backlog changes (SPRINT_SIZE, SPRINT_SIZE_FROM, the user's decision of
# 2026-11-17); sprint-16 and earlier close at five (SPRINT_SIZE_BEFORE).
fresh sprintsix
printf 'sprint\tlast\nsprint-15\tseed\n' > docs/sprints.tsv
printf '# Backlog\n' > docs/backlog.md
{ printf '%s\n' "$HISTORY_HEADER"; mrow seed bbb222 small 1 1 -; for i in 1 2 3 4 5; do mrow "p$i" "p$i" small 1 1 -; done; } > docs/metrics-backlog.tsv
expect "run_state: review-due is due at sprint-16's fifth counted merge" 0 "^due: sprint-16 has 5 changes merged [(]p1, p2, p3, p4, p5[)]; combined diff bbb222[.][.]origin/main; sweep: yes\$" state review-due
printf 'sprint-16\tp5\n' >> docs/sprints.tsv
for i in 1 2 3 4 5; do mrow "q$i" "q$i" small 1 1 -; done >> docs/metrics-backlog.tsv
expect "run_state: review-due is not due at sprint-17's fifth counted merge" 1 "^not due: sprint-17 has 5 of 6 changes merged [(]q1, q2, q3, q4, q5[)]\$" state review-due
mkdir -p build/plan
echo sprint-17 > build/plan/sprint
state init sprint-17 main > /dev/null 2>&1
state review sprint-17 periodic-security pass "diff blocking=0" > /dev/null
expect "run_state: groom refuses sprint-17 at five history rows" 1 "groom: sprint-17 has 5 of 6 history rows; run history first" state groom sprint-17-records
mv build/plan/sprint build/plan/sprint.held
mrow q6 q6 small 1 1 - >> docs/metrics-backlog.tsv
expect "run_state: review-due is due at sprint-17's sixth counted merge" 0 "^due: sprint-17 has 6 changes merged [(]q1, q2, q3, q4, q5, q6[)]; combined diff p5[.][.]origin/main; sweep: no\$" state review-due
mrow q7 q7 small 1 1 - >> docs/metrics-backlog.tsv
mv build/plan/sprint.held build/plan/sprint
state groom sprint-17-records > /dev/null
expect "run_state: the groomed sprint-17 row takes six changes" 0 "^sprint-17 q6 6 q1,q2,q3,q4,q5,q6 " sh -c "tail -1 docs/sprints.tsv | tr '\t' ' '"
fresh sprint
printf 'sprint\tlast\n' > docs/sprints.tsv
expect "run_state: review-due needs a sprint row" 1 "ends with no sprint row" state review-due
printf 'sprint\tlast\nsprint-0\tseed\n' > docs/sprints.tsv
{ printf '%s\n' "$HISTORY_HEADER"; mrow old aaa111 small 1 1 -; mrow seed bbb222 small 1 1 -; mrow a1 c1 small 400000 30 check:1,quality:0; mrow review-20261111 r1 - 9 9 -; mrow a2 c2 medium 1300000 50 check:1,quality:1; } > docs/metrics-backlog.tsv
expect "run_state: review-due is not due before the fifth merge of the sprint, a review run not counted" 1 "^not due: sprint-1 has 2 of 5 changes merged [(]a1, a2[)]$" state review-due
state init a3 chore/a3 > /dev/null
state set a3 merged "$(git rev-parse --short=12 HEAD)" > /dev/null
expect "run_state: review-due counts a merged change without a row" 1 "^not due: sprint-1 has 3 of 5" state review-due
# A run state holding a merge phase without its merged commit (written
# before phase merge recorded it, or edited by hand) is named, the sprint
# held until it is set, never silently left out; a review run's, which no
# sprint counts, and a change with a history row are not (merged-record).
# merge_only CHANGE COMMIT: such a run state, as vim-folds-windows held.
merge_only() {
  state init "$1" "chore/$1" > /dev/null
  awk -v s="$2" '{ print } NR == 1 { print "  \"phase.merge\": \"" s "\"," }' "build/pipeline/$1.json" > "build/pipeline/$1.tmp" && mv "build/pipeline/$1.tmp" "build/pipeline/$1.json"
}
unrecorded=$(git rev-parse --short=12 HEAD)
merge_only a6 "$unrecorded"
merge_only sprint-1-records "$unrecorded"
expect "run_state: review-due names a merge phase recorded without its merged commit, a review run's left out" 1 "^not due: sprint-1 cannot count a merge phase recorded without its merged commit: a6 at $unrecorded; record each with sh tools/run_state.sh set NAME merged COMMIT\$" state review-due
rm build/pipeline/a6.json build/pipeline/sprint-1-records.json
merge_only a6 not-a-commit
expect "run_state: review-due names no merge phase that is not a commit hash" 1 "^not due: sprint-1 has 3 of 5" state review-due
rm build/pipeline/a6.json
# a4's run state is written before its row, which init refuses after.
merge_only a4 "$unrecorded"
{ mrow a3 c3 small 300000 20 check:0,quality:1; mrow a4 c4 small 200000 10 check:1; mrow a5 c5 large 2000000 70 check:1,quality:1; } >> docs/metrics-backlog.tsv
expect "run_state: review-due leaves out a merge phase without merged of a change with a history row" 0 "^due: sprint-1 has 5 changes merged [(]a1, a2, a3, a4, a5[)]" state review-due
rm build/pipeline/a4.json
expect "run_state: review-due is due at the fifth merge with the combined diff" 0 "^due: sprint-1 has 5 changes merged [(]a1, a2, a3, a4, a5[)]; combined diff bbb222[.][.]origin/main; sweep: no$" state review-due
printf 'sprint-1\ta5\n' >> docs/sprints.tsv
expect "run_state: a sprint row restarts the count" 1 "^not due: sprint-2 has 0 of 5" state review-due
{ mrow b1 d1 small 1 1 -; mrow b2 d2 small 1 1 -; mrow b3 d3 small 1 1 -; mrow b4 d4 small 1 1 -; mrow b5 d5 small 1 1 -; } >> docs/metrics-backlog.tsv
rm build/pipeline/a3.json
expect "run_state: review-due asks for the sweep in an even sprint" 0 "^due: sprint-2 has 5 changes merged .*combined diff c5[.][.]origin/main; sweep: yes$" state review-due
mkdir -p build/plan
echo sprint-2 > build/plan/sprint
expect "run_state: review-due stays due while the waiting plan's sprint has no security review" 0 "^due: sprint-2 has 5 changes merged" state review-due
expect "run_state: groom holds a plan whose sprint has no security review" 0 "^groom: the plan of sprint-2 waits for its security review [(]none[)]" state groom sprint-2-records
state init sprint-2 main > /dev/null 2>&1
state review sprint-2 periodic-security not-run "no result" > /dev/null
expect "run_state: review-due stays due while the sprint's security review did not run" 0 "^due: sprint-2 has 5 changes merged" state review-due
expect "run_state: groom holds a plan whose sprint security review did not run" 0 "^groom: the plan of sprint-2 waits for its security review [(]not-run[)]" state groom sprint-2-records
state review sprint-2 periodic-security partial "diff not_reviewed=1" > /dev/null
expect "run_state: groom holds a plan whose sprint security review is partial" 0 "^groom: the plan of sprint-2 waits for its security review [(]partial[)]" state groom sprint-2-records
expect "run_state: review-due stays due while the sprint's security review is partial" 0 "^due: sprint-2 has 5 changes merged" state review-due
# An even sprint's sweep, the whole-tree review in sprint-N-sweep, holds
# the sprint while it has no record (it failed to start) or did not run.
state review sprint-2 periodic-security pass "diff blocking=0" > /dev/null
expect "run_state: review-due stays due while the sprint sweep failed to start" 0 "^due: sprint-2 has 5 changes merged" state review-due
expect "run_state: groom holds a plan whose sprint sweep failed to start" 0 "^groom: the plan of sprint-2 waits for its security review [(]sweep none[)]" state groom sprint-2-records
state init sprint-2-sweep main > /dev/null 2>&1
state review sprint-2-sweep periodic-security not-run "the sweep failed to start" > /dev/null
expect "run_state: groom holds a plan whose sprint sweep did not run" 0 "^groom: the plan of sprint-2 waits for its security review [(]sweep not-run[)]" state groom sprint-2-records
expect "run_state: review-due stays due while the sprint sweep did not run" 0 "^due: sprint-2 has 5 changes merged" state review-due
state review sprint-2-sweep periodic-security partial "high=0 medium=0 low=0 blocking=0 missed=tools" > /dev/null
expect "run_state: review-due is not due while the sprint plan waits, its sweep partial" 1 "^not due: sprint-2 is planned" state review-due
# The waiting plan's line comes before the held line of a merge phase
# without its merged commit (merged-record).
merge_only b7 "$unrecorded"
expect "run_state: review-due names the waiting plan before a merge phase without its merged commit" 1 "^not due: sprint-2 is planned" state review-due
rm build/pipeline/b7.json
printf '# Queue\n\n## Sprint 3\n\n1. `b6` (T5, estimated small): six.\n' > build/plan/queue-backlog.md
expect "run_state: plan-needed reads a waiting sprint plan" 1 "^not needed: b6 heads build/plan/queue-backlog[.]md, estimated small" state plan-needed b6
# The backlog grooming: duplicates by location, removals by heading.
# The sprint's range starts at a5's merged commit, which touched
# tools/c.sh; b1's queue item lists a heading, wrapped; b2 to b5 merge
# last, so groom's listed and fixed lines have real commits to prove.
echo c > tools/c.sh
commit "chore: c before the sprint"
old=$(git rev-parse --short=12 HEAD)
printf '# Queue\n\n## Sprint 2\n\n1. `b1` (T5, estimated small): one. Backlog: "## y quality advisory at\n   tools/a.sh:3".\n2. `b2` (T5, estimated small): two.\n' > docs/queue-backlog.md
commit "docs: queue b1"
echo b1 >> README.md
commit "fix: b1"
b1c=$(git rev-parse --short=12 HEAD)
mkdir -p docs/backlog/tools
printf '# Backlog: tools/b.sh\n\n## j near-same at tools/b.sh:10\n\n- Location: tools/b.sh:10\n- Why: j reason.\n- Category: pipeline\n- Added: 2026-01-01\n' > docs/backlog/tools/b.sh.md
cat > docs/backlog/_general.md <<'EOB'
# Backlog

## x quality advisory at tools/a.sh:3

- Why: a name.

## y quality advisory at tools/a.sh:3

- Why: the same name.

### Kept entry at tools/b.sh:9

- Why: kept.

## x security Low at tools/c.sh:5

- Why: quoting.

## Findings of z after its package step

- security Low (4) tools/d.sh:1 a thing; fix: y

## w quality advisory at tools/e.sh:2

- Why: once.

## w quality advisory at tools/e.sh:2

- Why: twice.

## v retro entry at tools/h.sh:4

- Why: it quotes the Security first section of CLAUDE.md.

## v retro entry at tools/h.sh:4

- Why: again.

## t near miss

- Location: tools/c.shx:1
- Why: it sits next to tools/c.sh.

## u quoting

- Location: ./tools/u.sh.
- Why: quoting.

## y quality advisory

- Why: shorter.

## s dotted near miss

- Location: tools/c.sh.bak:2
- Why: a sibling of tools/c.sh.

## r skeptic entry at tools/k.sh:1

- Why: security disputed: no caller reaches it; tools/k.sh:1 a thing.

## q periodic note at tools/m.sh:2

- Why: High (8) tools/m.sh:2 a thing.

## p gone entry

- Location: tools/p.sh:3
- Why: p.

## i dashed -- heading

- Location: tools/p.sh:5
- Why: a heading holding " -- ".

## o gone security entry

- Location: tools/p.sh:4
- Why: security Medium (8) p.

## n never a path

- Location: Buffer.insert
- Why: n.

## m standing entry

- Location: tools/c.sh:7
- Why: m.

## l old entry

- Location: tools/d.sh:5
- Why: l.

## h prefixed at tools/c.sh:1

- Why: h.

## k periodic low entry

- Location: tools/q.sh:6
- Why: Low finding of the periodic security review; one shared path.

## f periodic security note at tools/q.sh:8

- Severity: low

## e rated entry at tools/q.sh:9

- Why: security review finding, rated Medium.

## d critical entry at tools/q.sh:10

- Why: security review finding, rated Critical.

## c critical pair at tools/q.sh:11

- Why: Critical (9) tools/q.sh:11 a thing.

## g marker in a body at tools/n.sh:2

- Why: before.
@@kept ## y quality advisory
- Fix: after.
EOB
expect "run_state: backlog-dups names entries at one location" 0 "^tools/a[.]sh:3: ## x quality advisory at tools/a[.]sh:3 [|] ## y quality advisory at tools/a[.]sh:3$" state backlog-dups
expect "run_state: backlog-dups names no single location" 1 "" sh -c "sh '$here/run_state.sh' backlog-dups | grep tools/b"
echo p > tools/p.sh
mkdir -p openspec/changes/archive/2026-11-11-b1 openspec/changes/archive/2026-11-11-a1
commit "docs: backlog"
noted=$(git rev-parse --short=12 HEAD)
echo fix >> tools/c.sh
commit "fix: quote c"
fixer=$(git rev-parse --short=12 HEAD)
# b2's item, delivered from the queue at its merged commit's parent,
# gains a heading only at that commit: the parent's queue holds the item,
# so the commit's is not read.
awk '{ sub(/two[.]$/, "two. Backlog: \"## w quality advisory at tools/e.sh:2\".") } 1' docs/queue-backlog.md > "$work/queue" && mv "$work/queue" docs/queue-backlog.md
echo d > tools/d.sh
commit "fix: d"
fixer2=$(git rev-parse --short=12 HEAD)
echo u > tools/u.sh
commit "fix: u"
fixer3=$(git rev-parse --short=12 HEAD)
git_q rm -q tools/p.sh
commit "chore: drop p"
# b5's package step applied the plan that names its item, so the item
# first stands in the queue at its merged commit; a merge of a side
# branch that changed tools/c.sh lies in the range too. Its deeper
# heading stands unquoted before a comma, so only the "#" guard keeps
# "## t near miss" from counting as listed.
printf '3. `b5` (T5, estimated small): five. Backlog: "## s dotted near miss", ### t near miss, "## r skeptic entry at tools/k.sh:1, again".\n' >> docs/queue-backlog.md
commit "fix: b5"
b5c=$(git rev-parse --short=12 HEAD)
git_q checkout -q -b side
echo side >> tools/c.sh
commit "fix: c on a side"
git_q checkout -q -
git_q merge -q --no-ff -m "chore: merge side" -m "$TRAILER" side
merger=$(git rev-parse --short=12 HEAD)
awk -F'\t' -v OFS='\t' -v o="$old" -v b="$b1c" -v f="$fixer2" -v t="$b5c" '$1 == "a5" { $3 = o } $1 == "b1" { $3 = b } $1 ~ /^b[2-5]$/ { $3 = f } $1 == "b5" { $3 = t } 1' docs/metrics-backlog.tsv > "$work/rows" && mv "$work/rows" docs/metrics-backlog.tsv
rm -rf backlog.before && cp -r docs/backlog backlog.before
# A findings entry naming a tracked file goes to that file's backlog file.
echo f > tools/f.sh && git_q add tools/f.sh
mkdir -p docs/findings
printf '\n### Fa finding at tools/f.sh:1\n\n- Why: a.\n' > docs/findings/fa.md
printf '### Fb finding at tools/g.sh:2\n\n- Why: b.\n' > docs/findings/fb.md
printf '### Fc finding at tools/b.sh:9\n' > docs/findings/fc.md
expect "run_state: backlog-dups names a location a backlog and a findings-file heading share" 0 "^tools/b[.]sh:9: ### Kept entry at tools/b[.]sh:9 [|] ### Fc finding at tools/b[.]sh:9$" sh -c "sh '$here/run_state.sh' backlog-dups | grep tools/b"
rm docs/findings/fc.md
printf 'duplicate ## x security Low at tools/c.sh:5\n' > build/plan/groom.txt
expect "run_state: groom keeps a disputed security entry" 1 "a security entry leaves only by" state groom sprint-2-records
printf 'duplicate ## Findings of z after its package step\n' > build/plan/groom.txt
expect "run_state: groom keeps a security finding inside a group" 1 "a security entry leaves only by" state groom sprint-2-records
printf 'listed b1 ## no such heading\n' > build/plan/groom.txt
expect "run_state: groom refuses an unknown heading and writes nothing" 1 "not a heading line" state groom sprint-2-records
expect "run_state: a refused groom leaves the backlog" 0 "" diff -r docs/backlog backlog.before
printf 'duplicate ### Kept entry at tools/b.sh:9\n' > build/plan/groom.txt
expect "run_state: groom refuses a duplicate alone at its location" 1 "no other heading names the location" state groom sprint-2-records
printf 'listed nope ## y quality advisory at tools/a.sh:3\n' > build/plan/groom.txt
expect "run_state: groom refuses a listed change that never merged" 1 "nope is not a change of sprint-2" state groom sprint-2-records
printf 'listed a1 ## y quality advisory at tools/a.sh:3\n' > build/plan/groom.txt
expect "run_state: groom refuses a listed change outside the sprint" 1 "a1 is not a change of sprint-2: listed a1" state groom sprint-2-records
printf 'listed b1 ## w quality advisory at tools/e.sh:2\n' > build/plan/groom.txt
expect "run_state: groom refuses a listed change whose item lacks the heading" 1 "the queue item of b1 does not list the heading" state groom sprint-2-records
printf 'listed b2 ## y quality advisory at tools/a.sh:3\n' > build/plan/groom.txt
expect "run_state: groom refuses a listed change whose item lists no heading" 1 "the queue item of b2 does not list the heading" state groom sprint-2-records
printf 'fixed 0123456789ab ## x security Low at tools/c.sh:5\n' > build/plan/groom.txt
expect "run_state: groom refuses a fixing commit not in HEAD" 1 "is not a commit of HEAD" state groom sprint-2-records
printf 'fixed %s ## x security Low at tools/c.sh:5\n' "$old" > build/plan/groom.txt
expect "run_state: groom refuses a fixing commit at or before the sprint's base" 1 "$old is outside the range of sprint-2, $old[.][.]HEAD" state groom sprint-2-records
printf 'fixed %s ## x security Low at tools/c.sh:5\n' "$noted" > build/plan/groom.txt
expect "run_state: groom refuses a fixing commit touching no file of the entry" 1 "$noted changes no file the entry names" state groom sprint-2-records
printf 'fixed %s ## Findings of z after its package step\n' "$fixer" > build/plan/groom.txt
expect "run_state: groom refuses a group's fix by a commit touching none of its files" 1 "$fixer changes no file the entry names" state groom sprint-2-records
printf 'fixed %s ## t near miss\n' "$fixer" > build/plan/groom.txt
expect "run_state: groom refuses a fix whose file only prefixes the entry's path, its Why lines unread" 1 "$fixer changes no file the entry names" state groom sprint-2-records
printf 'fixed %s ## s dotted near miss\n' "$fixer" > build/plan/groom.txt
expect "run_state: groom refuses a fix whose file the entry's path extends past a dot" 1 "$fixer changes no file the entry names" state groom sprint-2-records
printf 'fixed %s ## x security Low at tools/c.sh:5\n' "$merger" > build/plan/groom.txt
expect "run_state: groom refuses a merge commit as a fix, though a side it merged touched the file" 1 "$merger changes no file the entry names" state groom sprint-2-records
printf 'listed b1 ## y quality advisory\n' > build/plan/groom.txt
expect "run_state: groom refuses a listed heading that only prefixes a longer quoted one" 1 "the queue item of b1 does not list the heading" state groom sprint-2-records
printf 'listed b5 ## t near miss\n' > build/plan/groom.txt
expect "run_state: groom refuses a listed heading standing only inside a deeper unquoted one before a comma" 1 "the queue item of b5 does not list the heading" state groom sprint-2-records
printf 'listed b5 ## r skeptic entry at tools/k.sh:1\n' > build/plan/groom.txt
expect "run_state: groom refuses a listed heading a quoted longer one extends past a comma" 1 "the queue item of b5 does not list the heading" state groom sprint-2-records
printf 'listed b2 ## w quality advisory at tools/e.sh:2\n' > build/plan/groom.txt
expect "run_state: groom reads the item at its merged commit only when the parent's queue lacks it" 1 "the queue item of b2 does not list the heading" state groom sprint-2-records
printf 'duplicate ## r skeptic entry at tools/k.sh:1\n' > build/plan/groom.txt
expect "run_state: groom keeps an entry quoting a skeptic's disputed security finding" 1 "a security entry leaves only by" state groom sprint-2-records
printf 'duplicate ## q periodic note at tools/m.sh:2\n' > build/plan/groom.txt
expect "run_state: groom keeps an entry carrying a severity and confidence pair" 1 "a security entry leaves only by" state groom sprint-2-records
printf 'merged ## j near-same at tools/b.sh:10 <= ## j near-same at tools/b.sh:10\n' > build/plan/groom.txt
expect "run_state: groom refuses a merge into the entry itself" 1 "merges into another, not into itself" state groom sprint-2-records
printf 'merged ## no such kept <= ## j near-same at tools/b.sh:10\n' > build/plan/groom.txt
expect "run_state: groom refuses a merge into an unknown heading" 1 "not a heading line of docs/backlog or a findings file: ## no such kept" state groom sprint-2-records
printf 'merged ## y quality advisory at tools/a.sh:3 <= ## j near-same at tools/b.sh:10\nlisted b1 ## y quality advisory at tools/a.sh:3\n' > build/plan/groom.txt
expect "run_state: groom refuses a merge into an entry another line removes" 1 "## y quality advisory at tools/a[.]sh:3 takes a merged entry, so no line may remove it" state groom sprint-2-records
printf 'merged ## y quality advisory at tools/a.sh:3 <= ## o gone security entry\n' > build/plan/groom.txt
expect "run_state: groom refuses a security entry merged into a plain one" 1 "a security entry merges only into another security entry" state groom sprint-2-records
printf 'merged ### Kept entry at tools/b.sh:9 <= ## j near-same at tools/b.sh:10\nmerged ## y quality advisory at tools/a.sh:3 <= ## j near-same at tools/b.sh:10\n' > build/plan/groom.txt
expect "run_state: groom refuses merging one heading twice" 1 "another line already removes ## j near-same at tools/b[.]sh:10, so it merges once" state groom sprint-2-records
# An entry leaves only with evidence, never for its age (groom-evidence-only):
# a stale line and a closed one are refused by name, a later commit
# touching the entry's file proving no fix; a valid line before either
# writes nothing.
printf 'listed b1 ## y quality advisory at tools/a.sh:3\nstale ## n never a path\n' > build/plan/groom.txt
expect "run_state: groom refuses a stale line, which removes an entry only for its age" 1 "^run_state: groom: an entry leaves only with evidence .*never for its age.*, so no stale line: stale ## n never a path$" state groom sprint-2-records
printf 'listed b1 ## y quality advisory at tools/a.sh:3\nclosed %s ## l old entry\n' "$fixer2" > build/plan/groom.txt
expect "run_state: groom refuses a closed line, which removes an entry a later commit only touched" 1 "^run_state: groom: an entry leaves only with evidence .*a later commit touching its file, so no closed line: closed $fixer2 ## l old entry$" state groom sprint-2-records
# A gone line carries its reason after its last " -- ", not blank.
printf 'gone ## p gone entry\n' > build/plan/groom.txt
expect "run_state: groom refuses a gone line with no reason" 1 "a gone line carries its reason, gone HEADING -- REASON, why the problem no longer applies: gone ## p gone entry$" state groom sprint-2-records
printf 'gone ## p gone entry -- \t \n' > build/plan/groom.txt
expect "run_state: groom refuses a gone line with a blank reason" 1 "a gone line carries its reason" state groom sprint-2-records
printf 'gone ## p gone entry --its file went\n' > build/plan/groom.txt
expect "run_state: groom refuses a gone line whose reason is not set off by spaces" 1 "a gone line carries its reason" state groom sprint-2-records
printf 'gone ## o gone security entry -- r\n' > build/plan/groom.txt
expect "run_state: groom refuses a gone security entry" 1 "a security entry leaves only by" state groom sprint-2-records
# A security entry in other words: a severity and security apart, on
# no "security Low" or "Low (N)" pattern (groom-security-mark).
printf 'gone ## k periodic low entry -- r\n' > build/plan/groom.txt
expect "run_state: groom refuses a gone entry marked only by a Low finding of the periodic security review" 1 "a security entry leaves only by .*never gone: ## k periodic low entry" state groom sprint-2-records
printf 'duplicate ## k periodic low entry\n' > build/plan/groom.txt
expect "run_state: groom refuses a duplicate entry marked only by a Low finding of the periodic security review" 1 "a security entry leaves only by .*never duplicate: ## k periodic low entry" state groom sprint-2-records
printf 'merged ## y quality advisory at tools/a.sh:3 <= ## k periodic low entry\n' > build/plan/groom.txt
expect "run_state: groom refuses a merge into a plain entry of an entry marked only by a Low finding of the periodic security review" 1 "a security entry merges only into another security entry" state groom sprint-2-records
# Security on one line and its severity only on another: the entry's
# lines are judged joined.
printf 'duplicate ## f periodic security note at tools/q.sh:8\n' > build/plan/groom.txt
expect "run_state: groom refuses a duplicate entry naming security in its heading and a severity only in its body" 1 "a security entry leaves only by .*never duplicate: ## f periodic security note at tools/q[.]sh:8" state groom sprint-2-records
# Security, then other words, then the severity; and the severity
# critical, in words and in a severity and confidence pair.
printf 'gone ## e rated entry at tools/q.sh:9 -- r\n' > build/plan/groom.txt
expect "run_state: groom refuses a gone entry worded security review finding, rated Medium" 1 "a security entry leaves only by .*never gone: ## e rated entry at tools/q[.]sh:9" state groom sprint-2-records
printf 'gone ## d critical entry at tools/q.sh:10 -- r\n' > build/plan/groom.txt
expect "run_state: groom refuses a gone entry worded security review finding, rated Critical" 1 "a security entry leaves only by .*never gone: ## d critical entry at tools/q[.]sh:10" state groom sprint-2-records
printf 'gone ## c critical pair at tools/q.sh:11 -- r\n' > build/plan/groom.txt
expect "run_state: groom refuses a gone entry carrying a Critical severity and confidence pair" 1 "a security entry leaves only by .*never gone: ## c critical pair at tools/q[.]sh:11" state groom sprint-2-records
printf 'gone ## n never a path -- r\n' > build/plan/groom.txt
expect "run_state: groom refuses a gone entry naming no path the history held" 1 "names no path the history held" state groom sprint-2-records
printf 'gone ## m standing entry -- r\n' > build/plan/groom.txt
expect "run_state: groom refuses a gone entry whose path still stands" 1 "tools/c[.]sh, which the entry names, still stands at HEAD" state groom sprint-2-records
cp docs/metrics-backlog.tsv "$work/rows.before"
awk -F'\t' -v OFS='\t' '$1 == "a5" { $3 = "0123456789ab" } 1' "$work/rows.before" > docs/metrics-backlog.tsv
printf 'fixed %s ## x security Low at tools/c.sh:5\n' "$fixer" > build/plan/groom.txt
expect "run_state: groom refuses every fixed line when the sprint's base names no commit" 1 "the base of sprint-2, 0123456789ab, names no commit" state groom sprint-2-records
cp "$work/rows.before" docs/metrics-backlog.tsv
expect "run_state: a refused proof leaves the backlog" 0 "" diff -r docs/backlog backlog.before
# The fold and the sprint row are written once, by the first delivery's
# package step while the plan waits (planner-loop): another carrier, a
# blocking sprint security review, or the plan's security first holds it.
cp docs/sprints.tsv "$work/sprints.before"
cp build/pipeline/sprint-2.json "$work/sprint-2.before"
expect "run_state: groom with no change is a usage error" 2 "groom CHANGE " state groom
printf 'sprint-2 b7\n' > build/plan/sprint.carrier
expect "run_state: groom stands down for another carrier" 0 "^groom: the plan of sprint-2 is carried by b7's package step; not applied again" state groom b6
rm -f build/plan/sprint.carrier
state set sprint-2 hold security-first > /dev/null
expect "run_state: groom holds the plan on the plan's security first" 0 "^groom: the plan of sprint-2 is held by the plan's security first; the first delivery planned after the fix merged applies it\$" state groom b6
cp "$work/sprint-2.before" build/pipeline/sprint-2.json
state review sprint-2 periodic-security blocked "diff blocking=1" > /dev/null
expect "run_state: groom holds the plan on a blocking sprint security review" 0 "^groom: the plan of sprint-2 is held by a blocking security finding of sprint-2;" state groom b6
expect "run_state: review-due is not due while a held plan waits" 1 "^not due: sprint-2 is planned; its plan waits in build/plan/ for the next delivery's package step [(]groom[)]\$" state review-due
cp "$work/sprint-2.before" build/pipeline/sprint-2.json
expect "run_state: a groom that stood down writes neither the fold nor the sprint row" 0 "" sh -c "diff -r docs/backlog backlog.before && cmp docs/sprints.tsv '$work/sprints.before' && [ -f build/plan/sprint ] && [ ! -f build/plan/sprint.carrier ]"
printf 'listed b1 ## y quality advisory at tools/a.sh:3\nlisted b5 ## s dotted near miss\nfixed %s ## x security Low at tools/c.sh:5\nduplicate ## w quality advisory at tools/e.sh:2\nduplicate ## v retro entry at tools/h.sh:4\nfixed %s ## Findings of z after its package step\nfixed %s ## u quoting\nfixed %s ## l old entry\ngone ## p gone entry -- its only file, tools/p.sh, was dropped\ngone ## i dashed -- heading -- its file, tools/p.sh, was dropped\nmerged ### Kept entry at tools/b.sh:9 <= ## j near-same at tools/b.sh:10\nmerged ## r skeptic entry at tools/k.sh:1 <= ## q periodic note at tools/m.sh:2\nmerged ## m standing entry <= ## g marker in a body at tools/n.sh:2\n' "$fixer" "$fixer2" "$fixer3" "$fixer2" > build/plan/groom.txt
printf '\n## Merged entry at tools/a.sh:3\n\n- Why: both names.\n' > build/plan/groomed.md
expect "run_state: a delivery's package step applies the sprint plan with groom" 0 "^groom: applied sprint-2: 13 headings groomed, 2 findings file[(]s[)] folded, its row appended to docs/sprints[.]tsv, carried by b6\$" state groom b6
cat $(find docs/backlog -name '*.md' | LC_ALL=C sort) > backlog.all
expect "run_state: groom removes a merged item's listed headings and no others" 0 "^## x quality advisory at tools/a[.]sh:3,### Kept entry at tools/b[.]sh:9,## w quality advisory at tools/e[.]sh:2,## v retro entry at tools/h[.]sh:4,## t near miss,## y quality advisory,## r skeptic entry at tools/k[.]sh:1,## o gone security entry,## n never a path,## m standing entry,## h prefixed at tools/c[.]sh:1,## k periodic low entry,## f periodic security note at tools/q[.]sh:8,## e rated entry at tools/q[.]sh:9,## d critical entry at tools/q[.]sh:10,## c critical pair at tools/q[.]sh:11,### Fb finding at tools/g[.]sh:2,## Merged entry at tools/a[.]sh:3,### Fa finding at tools/f[.]sh:1,$" sh -c "grep '^##' backlog.all | tr '\n' ','"
# The fold's helpers: a placeholder line is dropped and a reference to a
# findings file, which groom removes, is written as the removed file.
sed -n '/^removed_refs() {/,/^}/p;/^fold_clean() {/,/^}/p' "$here/run_state.sh" > "$work/fold_clean.sh"
fold_sample() {
  sh -c '. "$1"; printf "%s\n" "### H docs/findings/x.md" "- Why: see \`docs/findings/check-runner-safety-c.md:36\` and docs/findings/y.md, and \`docs/findings/\` itself" "None" "- Fix: keep \`docs/findings.md\`" "none." | fold_clean' _ "$work/fold_clean.sh"
}
expect "run_state: the fold leaves a heading naming a findings file as it is" 0 "^### H docs/findings/x[.]md$" fold_sample
expect "run_state: the fold writes each findings reference as the removed file" 0 "^- Why: see the removed findings file of check-runner-safety-c and the removed findings file of y, and the removed findings directory itself$" fold_sample
expect "run_state: the fold keeps a path that only starts like the findings directory" 0 '^- Fix: keep `docs/findings[.]md`$' fold_sample
fold_none() {
  sh -c '. "$1"; printf "%s\n" None none. "- ok" | fold_clean | grep -c -i "^none" || true' _ "$work/fold_clean.sh"
}
expect "run_state: the fold drops the none and None placeholder lines" 0 "^0$" fold_none
expect "run_state: groom and the folded backlog fold through fold_clean and removed_refs" 0 "^2 3$" \
  sh -c 'echo $(grep -c "| fold_clean" "$1") $(grep -c "| removed_refs" "$1")' _ "$here/run_state.sh"
expect "run_state: groom folds two changes' findings into the backlog and removes their files" 0 "^2 0$" sh -c "echo \$(grep -c -e '- Why: [ab][.]' backlog.all) \$(ls docs/findings | grep -c .)"
expect "run_state: groom removes a security entry with its fixing commit" 1 "" grep -q quoting backlog.all
expect "run_state: groom removes a group of findings with a commit touching a file it names" 1 "" grep -q 'Findings of z' backlog.all
expect "run_state: groom removes an entry fixed at its ./ path ending a sentence" 1 "" grep -q 'u quoting' backlog.all
expect "run_state: groom removes a gone entry whose heading holds ' -- ', its line split at the last ' -- '" 1 "" grep -q 'i dashed' backlog.all
expect "run_state: groom merges a near-same entry keeping both reasons and locations, its own Category and Added lines dropped" 0 "^### Kept entry at tools/b[.]sh:9[|][|]- Why: kept[.][|]- Merged: ## j near-same at tools/b[.]sh:10[|]- Location: tools/b[.]sh:10[|]- Why: j reason[.][|][|]## w quality" \
  sh -c "grep -A7 -x -F '### Kept entry at tools/b.sh:9' backlog.all | tr '\n' '|'"
expect "run_state: groom merges a security entry into another security entry" 0 "^## r skeptic entry at tools/k[.]sh:1[|][|]- Why: security disputed: no caller reaches it; tools/k[.]sh:1 a thing[.][|]- Merged: ## q periodic note at tools/m[.]sh:2[|]- Why: High [(]8[)] tools/m[.]sh:2 a thing[.][|]" \
  sh -c "grep -A4 -x -F '## r skeptic entry at tools/k.sh:1' backlog.all | tr '\n' '|'"
# A merged body line starting "@@kept " stays in place under the kept
# heading, the rest after it too, and adds nothing to the heading it names
# (groom-security-mark).
expect "run_state: groom keeps a merged body line starting @@kept under its kept heading" 0 "^## m standing entry[|][|]- Location: tools/c[.]sh:7[|]- Why: m[.][|]- Merged: ## g marker in a body at tools/n[.]sh:2[|]- Why: before[.][|]@@kept ## y quality advisory[|]- Fix: after[.][|][|]" \
  sh -c "grep -A8 -x -F '## m standing entry' backlog.all | tr '\n' '|'"
expect "run_state: groom sends no merged line to a heading a body line names" 0 "^## y quality advisory[|][|]- Why: shorter[.][|][|]## r skeptic" \
  sh -c "grep -A4 -x -F '## y quality advisory' backlog.all | tr '\n' '|'"
expect "run_state: groom removes an old entry fixed by a commit of the sprint" 1 "" grep -q 'l old entry' backlog.all
expect "run_state: groom removes an entry whose location is gone, with its reason" 1 "" grep -q 'p gone entry' backlog.all
expect "run_state: groom removes a listed heading whose item first stands at its merged commit" 1 "" grep -q 'dotted near miss' backlog.all
expect "run_state: groom removes a duplicate whose text only mentions security" 0 "^Security first$" sh -c "grep -o -E 'Security first|again' backlog.all"
expect "run_state: groom keeps the first of a repeated heading" 0 "^once$" sh -c "grep -o -E 'once|twice' backlog.all"
# Per file (backlog-per-file): a findings entry goes to the backlog file
# of its first tracked path, with its Category and Added lines, one naming
# no tracked file to _general.md; a merge reaches across files, and a file
# left with no entry is removed.
expect "run_state: groom files a findings entry into the backlog file of its first named path" 0 "^### Fa finding at tools/f[.]sh:1[|][|]- Why: a[.][|]- Category: pipeline[|]- Added: [0-9]{4}-[0-9]{2}-[0-9]{2}[|]$" \
  sh -c "grep -A5 -x -F '### Fa finding at tools/f.sh:1' docs/backlog/tools/f.sh.md | tr '\n' '|'"
expect "run_state: groom starts a new backlog file with its title" 0 "^# Backlog: tools/f[.]sh$" sed -n 1p docs/backlog/tools/f.sh.md
expect "run_state: groom files a findings entry naming no tracked file into _general.md" 0 "^1 0$" \
  sh -c "echo \$(grep -c -x -F '### Fb finding at tools/g.sh:2' docs/backlog/_general.md) \$(find docs/backlog -name 'g.sh.md' | grep -c .)"
expect "run_state: groom merges an entry of another backlog file and removes the file it leaves empty" 0 "^0 1$" \
  sh -c "echo \$(find docs/backlog -name 'b.sh.md' | grep -c .) \$(grep -c -x -F -e '- Merged: ## j near-same at tools/b.sh:10' docs/backlog/_general.md)"
expect "run_state: groom files groomed.md's entries per file" 0 "^1$" sh -c "grep -h -r -A6 -x -F '## Merged entry at tools/a.sh:3' docs/backlog | grep -c -e '^- Category: '"
expect "run_state: groom leaves no temporary file in the backlog folder" 0 "^0$" sh -c "find docs/backlog -name '*.groom' | wc -l | tr -d ' '"
expect "run_state: groom copies the sprint's queue" 0 "^## Sprint 3$" grep '^## Sprint' docs/queue-backlog.md
expect "run_state: groom appends the sprint row" 0 "^sprint-2 b5 5 b1,b2,b3,b4,b5 5[.]0 1[.]0 5 0 -$" sh -c "tail -1 docs/sprints.tsv | tr '\t' ' '"
expect "run_state: groom applies a plan once" 0 "^groom: sprint-2 has its row in docs/sprints[.]tsv, carried by this branch; its marker stays until .* holds the row\$" state groom b6
expect "run_state: groom keeps the marker until main holds the row, naming its carrier" 0 "^sprint-2 b6\$" sh -c "[ -f build/plan/sprint ] && cat build/plan/sprint.carrier"
expect "run_state: another lane's groom stands down while the carrier is open" 0 "^groom: the plan of sprint-2 is carried by b6's package step" sh -c "cp '$work/sprints.before' docs/sprints.tsv.other && sprints=\$(cat docs/sprints.tsv) && cp docs/sprints.tsv.other docs/sprints.tsv && sh '$here/run_state.sh' groom b8; r=\$?; printf '%s\n' \"\$sprints\" > docs/sprints.tsv; rm -f docs/sprints.tsv.other; exit \$r"
git_q add docs/sprints.tsv
retire_base=$(git_q commit-tree "$(git_q write-tree)" -p HEAD -m "docs: groom")
git_q reset -q
expect "run_state: groom retires the marker once BASE holds the row" 0 "^groom: sprint-2 already has its row in $retire_base's docs/sprints[.]tsv; not applied again, its marker retired\$" env BASE="$retire_base" sh "$here/run_state.sh" groom b9
expect "run_state: groom retires the carrier with the marker" 0 "^retired\$" sh -c "[ ! -f build/plan/sprint ] && [ ! -f build/plan/sprint.carrier ] && [ -f build/plan/sprint.applied ] && echo retired"
state init pkg chore/pkg > /dev/null
state set pkg records skip > /dev/null
echo sprint-3 > build/plan/sprint
expect "run_state: groom honors the records exclusion" 0 "^groom: pkg excludes the planning records [(]records=skip[)]; nothing applied\$" state groom pkg
expect "run_state: groom keeps the marker under the records exclusion" 0 "^sprint-3\$" cat build/plan/sprint
rm -f build/plan/sprint build/pipeline/pkg.json
state init sprint-1 main > /dev/null 2>&1
state review sprint-1 periodic-security pass "diff blocking=0" > /dev/null
expect "run_state: the sprint row counts budgets and first passes" 0 "^sprint-1 a5 5 a1,a2,a3,a4,a5 180[.]0 36[.]0 4200000 1 check:4/5,quality:3/4$" \
  sh -c "printf 'sprint\tlast\nsprint-0\tseed\n' > docs/sprints.tsv; echo sprint-1 > build/plan/sprint; rm -f build/plan/groom.txt build/plan/groomed.md; sh '$here/run_state.sh' groom b6 > /dev/null; tail -1 docs/sprints.tsv | tr '\t' ' '"

# Two lanes' package steps (parallel-lanes): each delivery's planner writes
# its own plan directory, plan-apply copies only its lane's queue, and
# history appends only its lane's rows, so a feature branch and a backlog
# branch from one base share no record file and merge cleanly.
fresh lanes
printf '# Queue\n\n1. `f2` (T3, estimated small): two.\n' > docs/queue-feature.md
printf '# Queue\n\n1. `b2` (T4, estimated small): two.\n2. `zz` (T4, estimated small): later.\n' > docs/queue-backlog.md
commit "docs: the lane queues"
state init f1 feature/f1 > /dev/null
state init b1 chore/b1 > /dev/null
echo f1 > f1.txt && commit "feat: f1" && state set f1 merged "$(git rev-parse --short=12 HEAD)" > /dev/null
echo b1 > b1.txt && commit "chore: b1" && state set b1 merged "$(git rev-parse --short=12 HEAD)" > /dev/null
state init f2 feature/f2 > /dev/null
state init b2 chore/b2 > /dev/null
state init b3 chore/b3 > /dev/null
expect "run_state: lane takes an unmerged change's lane from the queue naming it" 0 "^feature backlog$" sh -c "echo \$(sh '$here/run_state.sh' lane f2) \$(sh '$here/run_state.sh' lane b2)"
expect "run_state: lane takes an unqueued change's lane from its branch" 0 "^backlog$" state lane b3
mkdir -p build/plan/f2 build/plan/b2
printf '# Queue\n\n1. `f3` (T3, estimated small): the f2 plan.\n' > build/plan/f2/queue-feature.md
printf '# Queue\n\n1. `bx` (T4, estimated small): a stray plan.\n' > build/plan/f2/queue-backlog.md
printf '# Queue\n\n1. `b3` (T4, estimated small): the b2 plan.\n' > build/plan/b2/queue-backlog.md
printf '\n### Unplaced at tools/u.sh:1\n\n- Location: tools/u.sh:1\n- Why: a fixture.\n- Fix: none.\n' > build/plan/b2/backlog.md
printf '# Goals of b2\n' > build/plan/b2/goals.md
lanes_base=$(git rev-parse HEAD)
git_q checkout -q -b chore/b2
expect "run_state: plan-apply copies only its lane's queue" 0 "^plan-apply: copied build/plan/b2/queue-backlog[.]md over docs/queue-backlog[.]md$" state plan-apply b2
expect "run_state: a backlog plan-apply leaves the feature lane's queue" 0 "^1[.] .f2. .*b3. " sh -c "echo \$(sed -n 3p docs/queue-feature.md) \$(sed -n 3p docs/queue-backlog.md)"
expect "run_state: plan-apply copies the plan's goals" 0 "^# Goals of b2$" cat docs/goals.md
# A planned goals.md waits for its own delivery once a security review passed.
state init b2g chore/b2g > /dev/null
mkdir -p build/plan/b2g
echo "# Goals planned late" > build/plan/b2g/goals.md
state review b2g security pass "no finding" > /dev/null
expect "run_state: plan-apply leaves a planned goals.md once a security review passed" 0 "left build/plan/b2g/goals[.]md: a security review passed for b2g" state plan-apply b2g
expect "run_state: plan-apply left docs/goals.md as it was" 0 "^# Goals of b2$" cat docs/goals.md
state init zz feature/zz > /dev/null
expect "run_state: lane takes a change its planner unqueued from BASE's queue, before its branch" 0 "^backlog feature$" sh -c "echo \$(BASE=$lanes_base sh '$here/run_state.sh' lane zz) \$(BASE=none sh '$here/run_state.sh' lane zz)"
expect "run_state: plan-apply appends the plan's backlog to the change's findings file" 0 "^### Unplaced at tools/u[.]sh:1$" grep '^###' docs/findings/b2.md
# The plan's backlog entries reach the findings file once, whoever appended
# them first, and a new entry follows a blank line.
cp docs/findings/b2.md "$work/b2.before"
state plan-apply b2 > /dev/null
expect "run_state: a second plan-apply appends no entry twice" 0 "^same$" sh -c 'cmp -s docs/findings/b2.md "$1" && echo same' _ "$work/b2.before"
printf '\n### Second plan entry at tools/u.sh:2\n- Location: tools/u.sh:2\n' >> build/plan/b2/backlog.md
state plan-apply b2 > /dev/null
expect "run_state: plan-apply separates a new entry from the findings file's last line by a blank line" 0 "^blank$" \
  sh -c "awk '/^### Second plan entry/ { print (prev == \"\" ? \"blank\" : \"text\"); exit } { prev = \$0 }' docs/findings/b2.md"
expect "run_state: history appends only its lane's rows" 0 "f1 is of the feature lane; left to that lane's next package step" state history b2
expect "run_state: a backlog package step writes no feature history" 0 "^b1 none$" sh -c "echo \$(cut -f1 docs/metrics-backlog.tsv | sed -n 2p) \$([ -f docs/metrics-feature.tsv ] && echo some || echo none)"
commit "docs: the b2 records"
git_q checkout -q -b feature/f2 "$lanes_base"
expect "run_state: two lanes' plans stand in their own directories" 0 "copied build/plan/f2/queue-feature[.]md .*left build/plan/f2/queue-backlog[.]md, of the backlog lane" sh -c "sh '$here/run_state.sh' plan-apply f2 | tr '\n' ' '"
expect "run_state: a feature package step leaves the backlog lane's queue and history" 0 "^b2 f1 none$" sh -c "sh '$here/run_state.sh' history f2 > /dev/null; echo \$(sed -n 's/^1[.] .\\([a-z0-9]*\\).*/\\1/p' docs/queue-backlog.md) \$(cut -f1 docs/metrics-feature.tsv | sed -n 2p) \$([ -f docs/metrics-backlog.tsv ] && echo some || echo none)"
commit "docs: the f2 records"
expect "run_state: two lanes' records share no file" 0 "^none$" sh -c "git diff --name-only $lanes_base chore/b2 | sort > '$work/b2.files'; git diff --name-only $lanes_base feature/f2 | sort > '$work/f2.files'; echo \$(comm -12 '$work/b2.files' '$work/f2.files' | grep -c . | sed 's/^0$/none/')"
expect "run_state: two lanes' records merge cleanly" 0 "" git_q merge -q --no-edit chore/b2
# lane-isolation: plan-apply fits the lane's queue within its budget
# before the push, dropping Decisions bullets from the last up, or
# refuses with the bytes over, the queue left as it was.
fit_plan() {
  mkdir -p build/plan/b3
  printf '# Queue\n\n1. `b3` (T4, estimated small): the fit.\n\n## Pool\n\n' > build/plan/b3/queue-backlog.md
  awk -v n="$(($1 - $(wc -c < build/plan/b3/queue-backlog.md)))" \
    'BEGIN { while (n > 0) { k = n > 80 ? 80 : n; s = sprintf("%*s", k - 1, ""); gsub(/ /, "x", s); print s; n -= k } }' >> build/plan/b3/queue-backlog.md
  printf '## Decisions\n\n- Keep (T1): first.\n- Drop (T2): second,\n  wrapped.\n- Drop (T3): third.\n' >> build/plan/b3/queue-backlog.md
}
fit_plan 10937
expect "run_state: plan-apply trims an over-budget lane queue's last Decisions lines" 0 "dropped the last 2 Decisions line[(]s[)] of docs/queue-backlog[.]md to fit the backlog lane's budget of 10993 bytes" state plan-apply b3
expect "run_state: the trimmed queue fits and keeps its items and first Decisions line" 0 "^10971 1 1 0$" \
  sh -c 'echo $(wc -c < docs/queue-backlog.md) $(grep -c "^1[.] .b3." docs/queue-backlog.md) $(grep -c "Keep (T1)" docs/queue-backlog.md) $(grep -c "wrapped" docs/queue-backlog.md)'
fit_before=$(cksum < docs/queue-backlog.md)
fit_plan 11100
expect "run_state: plan-apply refuses a lane queue that dropping every Decisions line cannot fit" 1 "plan-apply: refused: build/plan/b3/queue-backlog[.]md is 11114 bytes with every Decisions line dropped, 121 over the backlog lane's budget of 10993" state plan-apply b3
expect "run_state: a refused plan-apply leaves the lane queue as it was" 0 "^same none$" \
  sh -c '[ "$(cksum < docs/queue-backlog.md)" = "$1" ] && echo same $(ls docs/*.fit 2> /dev/null || echo none)' _ "$fit_before"
git_q checkout -q docs/queue-backlog.md
rm -rf build/plan/b3

# Each delivery's own worktree (parallel-lanes-b): lane-open makes it under
# the hidden tmp/ from origin/main, linking the main checkout's toolchain,
# compile cache, and run states; merge-main takes a moved main in, the
# appended records by union; lane-close removes it after the merge.
fresh worktrees
git_q checkout -q main
echo tmp/ >> .gitignore
mkdir -p docs/findings
printf 'change\tlane\n' > docs/metrics-feature.tsv
printf 'change\tlane\n' > docs/metrics-backlog.tsv
printf 'sprint\tlast\n' > docs/sprints.tsv
printf '## Findings of wa\n' > docs/findings/wa.md
echo shared > shared.txt
commit "chore: the records"
git_q init -q --bare "$work/worktrees.git"
git_q remote add origin "$work/worktrees.git"
git_q push -q origin main 2>/dev/null
git_q fetch -q origin
expect "run_state: lane-open before the toolchain exists links the one make toolchain installs later" 0 "^tool$" sh -c "[ ! -e tmp/.toolchain ] && sh '$here/run_state.sh' lane-open wt chore/wt > /dev/null && mkdir -p tmp/.toolchain/bin && echo tool > tmp/.toolchain/bin/spin && cat tmp/.lane-wt/tmp/.toolchain/bin/spin"
state lane-close wt > /dev/null
mkdir -p tmp/.toolchain/bin tmp/.spinel build/spinel-cache
echo tool > tmp/.toolchain/bin/spin
wt_top=$(pwd -P)
expect "run_state: lane-open makes the change's worktree under the hidden tmp/" 0 "^lane: tmp/[.]lane-wa on feature/wa$" state lane-open wa feature/wa
expect "run_state: a lane worktree starts on its branch at origin/main" 0 "^feature/wa yes$" sh -c "echo \$(git -C tmp/.lane-wa symbolic-ref --short HEAD) \$([ \$(git -C tmp/.lane-wa rev-parse HEAD) = \$(git rev-parse origin/main) ] && echo yes)"
expect "run_state: a lane worktree shares the main checkout's toolchain and compile cache" 0 "^tool $wt_top/tmp/[.]spinel $wt_top/build/spinel-cache$" sh -c "echo \$(cat tmp/.lane-wa/tmp/.toolchain/bin/spin) \$(readlink tmp/.lane-wa/tmp/.spinel) \$(readlink tmp/.lane-wa/build/spinel-cache)"
expect "run_state: a lane's run state lands in the main checkout's build/pipeline" 0 "^feature/wa$" sh -c "cd tmp/.lane-wa && sh '$here/run_state.sh' init wa feature/wa > /dev/null && cd ../.. && sh '$here/run_state.sh' get wa branch"
expect "run_state: lane-open run from the lane keeps it on a resume" 0 "^lane: tmp/[.]lane-wa on feature/wa kept$" sh -c "touch tmp/.lane-wa/kept && cd tmp/.lane-wa && echo \$(sh '$here/run_state.sh' lane-open wa feature/wa) \$([ -f kept ] && echo kept)"
expect "run_state: lane-open refuses a branch outside Conventional Branch" 1 "not a Conventional Branch" state lane-open wz main
expect "run_state: lane-open refuses a branch whose first line is a Conventional Branch" 1 "not a Conventional Branch" state lane-open wz "$(printf 'chore/wz\nsecond line')"
expect "run_state: run_state.sh is a plain file, never executable" 0 "^100644 " git -C "$here/.." ls-files -s tools/run_state.sh
expect "run_state: the usage keeps every write refusal paragraph after the command list" 0 "^yes$" sh -c 'w=$(grep -n "^# Every write refuses a key" "$1" | cut -d: -f1); m=$(grep -n "^#   merge-main CHANGE" "$1" | cut -d: -f1); [ -n "$w" ] && [ -n "$m" ] && [ "$w" -gt "$m" ] && echo yes' _ "$here/run_state.sh"
expect "run_state: the usage says init refuses a merged run the close recorded" 2 "phase[.]retro" sh "$here/run_state.sh"
expect "run_state: SPRINT_HEADER, which nothing read, is gone" 0 "^0$" sh -c 'grep -c SPRINT_HEADER "$1" || true' _ "$here/run_state.sh"
expect "run_state: CHECK_BIN is the Makefile's DEV_BIN" 0 "^build/dev/carat build/dev/carat$" sh -c 'echo "$(sed -n "s/^CHECK_BIN=//p" "$1/run_state.sh") $(sed -n "s/^DEV_BIN *:= *//p" "$1/../Makefile")"' _ "$here"
expect "run_state: the runner's wait is one helper bounded by the clock, not 150 pauses" 0 "^0 1$" sh -c 'echo $(grep -c "lt 150" "$1") $(grep -c "^runner_wait() {" "$1")' _ "$here/run_state.sh"
expect "run_state: the dirty-tree read, the failed verdict line, and the recorded check are one function each" 0 "^1 1 1$" \
  sh -c 'echo $(grep -c "GIT_OPTIONAL_LOCKS=0 git status --porcelain --untracked-files=no" "$1") $(grep -c "echo \"check: stage none failed at" "$1") $(grep -c "read_key phase.check" "$1")' _ "$here/run_state.sh"
expect "run_state: lane-open and lane-close remove a worktree by one step" 0 "^1$" grep -c 'git worktree remove --force' "$here/run_state.sh"
# The branch's tree is not trusted (lane-guard-lows): a tracked path of the
# shared state, a committed tmp or build link, or a link left to another
# target is refused, and nothing is written through it.
# lane_branch NAME PATH MODE CONTENT: the branch chore/NAME, main plus one
# entry PATH of mode MODE (120000 a link to CONTENT, 100644 a file of it),
# built without a checkout.
lane_branch() {
  lb_blob=$(printf '%s' "$4" | git hash-object -w --stdin)
  lb_index="$work/lane-index"
  rm -f "$lb_index"
  GIT_INDEX_FILE=$lb_index git read-tree main
  GIT_INDEX_FILE=$lb_index git update-index --add --cacheinfo "$3,$lb_blob,$2"
  lb_tree=$(GIT_INDEX_FILE=$lb_index git write-tree)
  lb_commit=$(git_q commit-tree -p main -m "chore: $1" -m "$TRAILER" "$lb_tree")
  git_q branch -q "chore/$1" "$lb_commit"
}
mkdir -p "$work/elsewhere"
lane_branch wl1 build/pipeline/wl1.json 100644 '{}'
expect "run_state: lane-open refuses a branch tracking build/pipeline" 1 "lane-open: the branch tracks build/pipeline" state lane-open wl1 chore/wl1
lane_branch wl2 build 120000 "$work/elsewhere"
expect "run_state: lane-open refuses a committed build link" 1 "lane-open: tmp/[.]lane-wl2/build is a link" state lane-open wl2 chore/wl2
expect "run_state: a refused committed build link got no link written through it" 0 "^none$" sh -c "[ -e '$work/elsewhere/pipeline' ] && echo written || echo none"
lane_branch wl3 tmp 120000 "$work/elsewhere"
expect "run_state: lane-open refuses a committed tmp link" 1 "lane-open: tmp/[.]lane-wl3/tmp is a link" state lane-open wl3 chore/wl3
expect "run_state: a refused committed tmp link got no link written through it" 0 "^none$" sh -c "[ -e '$work/elsewhere/.spinel' ] && echo written || echo none"
state lane-open wl4 chore/wl4 > /dev/null
ln -sfn "$work/elsewhere" tmp/.lane-wl4/tmp/.spinel
expect "run_state: lane-open refuses a lane link left to another target" 1 "lane-open: tmp/[.]lane-wl4/tmp/[.]spinel is a link to $work/elsewhere" state lane-open wl4 chore/wl4
for l in wl1 wl2 wl3 wl4; do
  state lane-close "$l" > /dev/null 2>&1
  git worktree remove --force "tmp/.lane-$l" > /dev/null 2>&1
done
# A remote-tracking ref planted for a branch origin does not hold seeds no
# lane: lane-open asks origin first and removes it.
git_q update-ref refs/remotes/origin/chore/wg "$(git rev-parse origin/main~1)"
state lane-open wg chore/wg > /dev/null
expect "run_state: lane-open starts a branch origin lacks from main, not from a planted remote-tracking ref" 0 "^yes none$" \
  sh -c "echo \$([ \"\$(git -C tmp/.lane-wg rev-parse HEAD)\" = \"\$(git rev-parse origin/main)\" ] && echo yes) \$(git show-ref --verify -q refs/remotes/origin/chore/wg && echo kept || echo none)"
state lane-close wg > /dev/null 2>&1
git_q branch -q -D chore/wg 2> /dev/null
state lane-open wb chore/wb > /dev/null
state lane-open wc chore/wc > /dev/null
expect "run_state: lane-open replaces a replaced run's worktree on another branch" 0 "removed the replaced run's tmp/[.]lane-wc lane: tmp/[.]lane-wc on chore/wc-two" sh -c "sh '$here/run_state.sh' lane-open wc chore/wc-two | tr '\n' ' '"
expect "run_state: two lanes stand at once, each in its own worktree" 0 "^3$" sh -c "git worktree list | grep -c '/tmp/[.]lane-w[abc] '"
(cd tmp/.lane-wa && printf 'f1\tfeature\n' >> docs/metrics-feature.tsv && printf '\n### wa finding\n' >> docs/findings/wa.md && commit "docs: the wa records")
(cd tmp/.lane-wb && echo branch side > shared.txt && commit "chore: the wb edit")
printf 'f0\tfeature\n' >> docs/metrics-feature.tsv
printf 'b0\tbacklog\n' >> docs/metrics-backlog.tsv
printf '\n### main finding\n' >> docs/findings/wa.md
printf 'sprint-1\tb0\n' >> docs/sprints.tsv
echo main side > shared.txt
commit "docs: main moved"
git_q push -q origin main 2>/dev/null
expect "run_state: merge-main merges a moved main into the lane's branch" 0 "^merge-main: merged origin/main into feature/wa at " sh -c "cd tmp/.lane-wa && sh '$here/run_state.sh' merge-main wa"
expect "run_state: two lanes' records merge by appended rows only" 0 "^change lane f1 feature f0 feature b0 backlog none$" sh -c "cd tmp/.lane-wa && echo \$(cat docs/metrics-feature.tsv docs/metrics-backlog.tsv | sed -n '1,3p;5p') \$(grep -c '^[<>=]\\{7\\}' docs/metrics-feature.tsv docs/findings/wa.md docs/sprints.tsv | grep -v ':0$' || echo none)"
expect "run_state: merge-main keeps both sides' findings and sprint rows" 0 "^2 2$" sh -c "cd tmp/.lane-wa && echo \$(grep -c '^### ' docs/findings/wa.md) \$(wc -l < docs/sprints.tsv)"
expect "run_state: merge-main's merge commit carries the trailer, no rebase" 0 "^3 Co-Authored-By: Claude" sh -c "cd tmp/.lane-wa && echo \$(git rev-list --parents -n 1 HEAD | wc -w | tr -d ' ') \$(git log -1 --format=%B | grep '^Co-Authored-By')"
expect "run_state: merge-main does nothing once the branch holds main" 0 "^merge-main: feature/wa holds origin/main$" sh -c "cd tmp/.lane-wa && sh '$here/run_state.sh' merge-main wa"
expect "run_state: merge-main aborts and names a conflict outside the appended records" 1 "conflicts in shared[.]txt" sh -c "cd tmp/.lane-wb && sh '$here/run_state.sh' merge-main wb"
expect "run_state: an aborted merge-main leaves the branch as it was" 0 "^branch side none$" sh -c "cd tmp/.lane-wb && echo \$(cat shared.txt) \$([ -f \"\$(git rev-parse --git-dir)/MERGE_HEAD\" ] && echo merging || echo none)"
# merge_main's merge, queue checkout, add, commit, and abort run with plain
# git (merge-git-unpin); only its fetch keeps the pinned git.
expect "run_state: merge_main runs plain git past its fetch" 0 '^0 1$' \
  sh -c 'awk "/^merge_main[(][)] [{]/ {f=1} f && /pinned_git/ && !/fetch/ {n++} f && /pinned_git fetch/ {k++} f && /^}/ {f=0} END {print n+0, k+0}" "$1"' _ "$here/run_state.sh"
state lane-open wh chore/wh > /dev/null
(cd tmp/.lane-wh && echo h > h.txt && commit "chore: the wh edit")
echo m > m.txt
commit "chore: main moved again"
git_q push -q origin main 2>/dev/null
# A merge that fails with no conflicted file shows git's words, not an
# empty list of conflicts, and leaves the branch as it was.
expect "run_state: merge-main shows git's message when a merge fails with no conflicted file" 1 "failed with no conflicted file: .*would be overwritten" \
  sh -c "cd tmp/.lane-wh && echo mine > m.txt && sh '$here/run_state.sh' merge-main wh"
state lane-close wh > /dev/null 2>&1
git_q merge -q --no-edit feature/wa > /dev/null 2>&1
state set wa merged "$(git rev-parse --short=12 HEAD)" > /dev/null
expect "run_state: lane-close removes the worktree after the merge" 0 "^lane-close: removed tmp/[.]lane-wa none$" sh -c "echo \$(sh '$here/run_state.sh' lane-close wa) \$(git worktree list | grep -c '/tmp/[.]lane-wa ' | sed 's/^0$/none/')"
expect "run_state: lane-close leaves the shared toolchain, cache, and run state" 0 "^tool yes feature/wa$" sh -c "echo \$(cat tmp/.toolchain/bin/spin) \$([ -d build/spinel-cache ] && echo yes) \$(sh '$here/run_state.sh' get wa branch)"
expect "run_state: lane-close with no worktree does nothing" 0 "^lane-close: no tmp/[.]lane-wa$" state lane-close wa
state lane-close wb > /dev/null
state lane-close wc > /dev/null
# An item whose name is followed by a word, not a parenthesis, still names
# the change, as estimate_of reads it.
fresh qitem
printf '1. `qitem` plugin (estimated small)\n' > docs/queue-backlog.md
state init qitem feature/qitem > /dev/null
expect "run_state: lane takes a change whose queue item names it before a word" 0 "^backlog$" state lane qitem
# lane prints the lane and nothing else when a queue file is missing.
fresh qless
state init qless chore/qless > /dev/null
expect "run_state: lane prints the shell's error for no queue file" 0 "^backlog$" sh -c "out=\$(sh '$here/run_state.sh' lane qless 2>&1); [ \"\$out\" = backlog ] && echo backlog"
cd "$work/lanes" || exit 1
state init f9 feature/f9 > /dev/null
state init b9 chore/b9 > /dev/null
echo f9 > f9.txt && commit "feat: f9" && state set f9 merged "$(git rev-parse --short=12 HEAD)" > /dev/null
echo b9 > b9.txt && commit "chore: b9" && state set b9 merged "$(git rev-parse --short=12 HEAD)" > /dev/null
expect "run_state: history with no change appends every lane's rows" 0 "^f9 b9$" sh -c "sh '$here/run_state.sh' history > /dev/null; echo \$(tail -1 docs/metrics-feature.tsv | cut -f1) \$(tail -1 docs/metrics-backlog.tsv | cut -f1)"

# planner-loop: the delivery whose package step carries a waiting sprint
# plan appends every lane's rows, which groom's row counts; while the plan
# is held, only its own lane's.
fresh carry
printf '# Queue\n\n1. `cb` (T4, estimated small): b.\n' > docs/queue-backlog.md
printf '# Queue\n' > docs/queue-feature.md
printf 'sprint\tlast\nsprint-0\tseed\n' > docs/sprints.tsv
{ printf '%s\n' "$HISTORY_HEADER"; mrow seed "$(git rev-parse --short=12 HEAD)" small 1 1 -; } > docs/metrics-backlog.tsv
commit "docs: the records"
state init cf feature/cf > /dev/null
echo cf > cf.txt && commit "feat: cf" && state set cf merged "$(git rev-parse --short=12 HEAD)" > /dev/null
state init cb chore/cb > /dev/null
mkdir -p build/plan && echo sprint-1 > build/plan/sprint
state init sprint-1 main > /dev/null 2>&1
state review sprint-1 periodic-security pass "diff blocking=0" > /dev/null
expect "run_state: a carrying history appends every lane's rows" 0 "^cf$" sh -c "sh '$here/run_state.sh' history cb > /dev/null; cut -f1 docs/metrics-feature.tsv | sed -n 2p"
state init cg feature/cg > /dev/null
echo cg > cg.txt && commit "feat: cg" && state set cg merged "$(git rev-parse --short=12 HEAD)" > /dev/null
state set sprint-1 hold security-first > /dev/null
expect "run_state: a held plan's history appends only its own lane's rows" 0 "cg is of the feature lane; left to that lane's next package step" state history cb
expect "run_state: set refuses a hold other than security-first" 1 "hold is security-first" state set sprint-1 hold none
# planner-loop: merge-main keeps both lanes' queue edits, the branch's own
# lane queue and main's other, when the carrier's groom rewrote both.
fresh mq
printf '# Queue\n\n1. `a` (T4, estimated small): a.\n' > docs/queue-backlog.md
printf '# Queue\n\n1. `f` (T3, estimated small): f.\n' > docs/queue-feature.md
commit "docs: the queues"
git_q branch -q -f main HEAD
state init qb chore/mq > /dev/null
printf '# Queue\n\n1. `a` (T4, estimated small): the branch plan.\n' > docs/queue-backlog.md
commit "docs: the branch's backlog queue"
git_q checkout -q main
printf '# Queue\n\n1. `s1` (T4, estimated small): the sprint plan.\n' > docs/queue-backlog.md
printf '# Queue\n\n1. `s2` (T3, estimated small): the sprint plan.\n' > docs/queue-feature.md
commit "docs: the carrier's groom"
git_q checkout -q chore/mq
expect "run_state: merge-main keeps the branch's own lane queue and main's other" 0 "^merge-main: merged main into chore/mq at [0-9a-f]{12}, the backlog lane queue kept from chore/mq and the other from main the branch plan[.] the sprint plan[.] 3$" \
  sh -c "out=\$(BASE=main sh '$here/run_state.sh' merge-main qb) && echo \"\$out \$(sed -n 3p docs/queue-backlog.md | sed 's/.*: //') \$(sed -n 3p docs/queue-feature.md | sed 's/.*: //') \$(git rev-list --parents -n 1 HEAD | wc -w | tr -d ' ')\""

# A metrics prefix holding a space (metrics-prefix-space): the lane files
# are read by lane name, never split as one word list.
fresh spaced
mkdir -p "$work/sp ace"
printf '%s\nabc\tcol\t0123456789ab\n' "$HISTORY_HEADER" > "$work/sp ace/m-feature.tsv"
expect "run_state: status reads the history rows of a metrics prefix holding a space" 0 "^abc[[:space:]]col" env METRICS_PREFIX="$work/sp ace/m" sh "$here/run_state.sh" status

# plan-apply-stale and lane-isolation: a plan that queues a change the
# lane's history holds a row of is refused, and plan-apply and history write
# only in the change's own lane worktree.
fresh stale
printf '# Queue\n\n1. `next-one` (T4, estimated small): one.\n' > docs/queue-backlog.md
printf '%s\nmerged-one\tcol\t0123456789ab\n' "$HISTORY_HEADER" > docs/metrics-backlog.tsv
commit "docs: the queue and a history"
state init stale chore/stale > /dev/null
mkdir -p build/plan/stale
printf '# Queue\n\n1. `merged-one` (T4, estimated small): again.\n2. `next-one` (T4, estimated small): one.\n' > build/plan/stale/queue-backlog.md
expect "run_state: plan-apply refuses a plan that queues a change the lane's history holds a row of" 1 "plan-apply: refused: build/plan/stale/queue-backlog[.]md names merged-one, which docs/metrics-backlog[.]tsv holds a row of" state plan-apply stale
expect "run_state: a refused stale plan leaves the lane queue as it was" 0 "^1[.] .next-one. [(]T4, estimated small[)]: one[.]$" sed -n 3p docs/queue-backlog.md
printf '# Queue\n\n1. `next-one` (T4, estimated small): one, planned.\n' > build/plan/stale/queue-backlog.md
expect "run_state: plan-apply copies a plan that names no merged change" 0 "^plan-apply: copied build/plan/stale/queue-backlog[.]md" state plan-apply stale
# The package step's plan-apply and history run in the change's lane
# worktree, never in the checkout that holds it.
mkdir -p tmp/.lane-stale
expect "run_state: plan-apply refuses outside the change's lane worktree" 1 "plan-apply: refused: run it in stale's lane worktree .*tmp/[.]lane-stale, not in .*; nothing written" state plan-apply stale
expect "run_state: history refuses outside the change's lane worktree" 1 "history: refused: run it in stale's lane worktree" state history stale
expect "run_state: plan-apply from the lane worktree itself is not refused" 0 "^plan-apply: " sh -c "cd tmp/.lane-stale && sh '$here/run_state.sh' plan-apply stale"
rm -rf tmp/.lane-stale

# A change named only in a queue's exception line takes that queue's lane
# (lane-of-exception), so its history step writes that lane's file.
fresh exline
printf '# Queue\n\n1. `other` (T4, estimated small): one.\n' > docs/queue-backlog.md
printf '# Queue\n\nThe user-approved exception of 2026-11-21: `facet-doc` runs first in this\nlane, outside the 3.\n\n1. `f1` (T3, estimated small): one.\n' > docs/queue-feature.md
commit "docs: the queues"
state init facet-doc chore/facet-doc > /dev/null
expect "run_state: a change named only in a queue's exception line takes that queue's lane" 0 "^feature$" state lane facet-doc

# A stage recorded scoped (never run) is not carried as passed across a
# tests-only commit; the path scope decides it again (scoped-carry).
fresh scopedcarry
state init scopedcarry chore/scopedcarry > /dev/null
echo notes > docs/notes.md
commit "docs: notes"
scoped_stages="docs-lint dev-build test-run metrics tools-test gates"
env BASE=main STAGES="$scoped_stages" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check scopedcarry > /dev/null
scoped_at=$(git rev-parse --short=12 HEAD)
mkdir -p test && echo t > test/own_test.rb
commit "test: a tests-only commit"
state phase scopedcarry check "$scoped_at" > /dev/null
env BASE=main STAGES="$scoped_stages" MAKE="$work/bin/fake-make" sh "$here/run_state.sh" check scopedcarry "$scoped_at" > /dev/null
expect "run_state: a stage recorded scoped is not carried across a tests-only commit, the scope deciding it again" 0 "^0 [0-9]+s [0-9a-f]{12} [^ ]+$" state get scopedcarry stage.dev-build

# The planner runs only when the queue needs a decision: the change is not
# the queue's head, or a merged change without a history row holds a
# proposal or finding to place.
fresh plan
printf '# Queue\n\n1. `next` (T1, estimated small): one, estimated large later.\n2. `later` (T5, estimated medium): two.\n' > docs/queue-backlog.md
commit "docs: the queue"
state init next chore/next > /dev/null
expect "run_state: plan-needed takes the queue head as written" 1 "^not needed: next heads docs/queue-backlog[.]md, estimated small," state plan-needed next
expect "run_state: plan-needed names a change that is not the head" 0 "^needed: later is not the head of docs/queue-feature[.]md docs/queue-backlog[.]md [(]no named item, next[)]" state plan-needed later
# plan_lines CHANGE: plan-needed's exit, then the count of its lines.
plan_lines() {
  out=$(state plan-needed "$1")
  got=$?
  echo "exit $got lines $(printf '%s\n' "$out" | grep -c .)"
}
expect "run_state: plan-needed prints one line for the head" 0 "^exit 1 lines 1\$" plan_lines next
# stamp CHANGE KEY TIME: CHANGE's run state with KEY set to the record time
# TIME, as review or plan-needed would have written it at that time.
stamp() {
  K="$2" V="$3" awk '
    /^  "/ { line = $0; sub(/,$/, "", line); key = line; sub(/^  "/, "", key); sub(/".*/, "", key); if (key != ENVIRON["K"]) lines[n++] = line }
    END {
      lines[n++] = "  \"" ENVIRON["K"] "\": \"" ENVIRON["V"] "\""
      print "{"
      for (i = 0; i < n; i++) print lines[i] (i < n - 1 ? "," : "")
      print "}"
    }' "build/pipeline/$1.json" > "build/pipeline/$1.json.new" && mv "build/pipeline/$1.json.new" "build/pipeline/$1.json"
}
expect "run_state: plan-needed records when it read the reviews" 0 "^20[0-9][0-9]-[0-9][0-9]-[0-9][0-9]T[0-9][0-9]:[0-9][0-9]:[0-9][0-9]Z\$" state get next at.plan-needed
expect "run_state: plan-needed prints one line for a change that is not the head" 0 "^exit 0 lines 1\$" plan_lines later
state init prev chore/prev > /dev/null
state set prev merged "$(git rev-parse --short=12 HEAD)" > /dev/null
state note prev quality-advisory "abc1234 a name" > /dev/null
state note prev quality-blocking "abc1234 a bug" > /dev/null
expect "run_state: plan-needed ignores a delivery's advisories" 1 "^not needed" state plan-needed next
state note prev retro "drop a step; evidence: 9000 tokens" > /dev/null
expect "run_state: plan-needed names a pending proposal" 0 "^needed: prev holds 1 proposal" state plan-needed next
expect "run_state: plan-needed prints one line beside a pending proposal" 0 "^exit 0 lines 1\$" plan_lines next
state history > /dev/null
expect "run_state: plan-needed leaves a change with a history row" 1 "^not needed" state plan-needed next
# A periodic security review records on its own run state, which has no
# merged commit: a failing one stands until a change merges after the
# commit it reviewed, here prev's row once the review is of the commit
# before prev's (review-coverage).
state init review-20261116 main > /dev/null 2>&1
state review review-20261116 periodic-security partial "high=0 medium=1 low=0 blocking=1 not_reviewed=2" > /dev/null
expect "run_state: plan-needed names a failing periodic security review no merge followed" 0 "^needed: review-20261116 records a failing periodic security review at [0-9a-f]*, and no change planned after it has merged since, nor has a later whole-tree security review passed\$" state plan-needed next
expect "run_state: plan-needed names a failing periodic security review before any other reason" 0 "^needed: review-20261116 records a failing periodic security review at " state plan-needed later
# Every failing review is named, since merged_since clears each of them.
state init review-20261117 main > /dev/null 2>&1
state review review-20261117 periodic-security partial "high=0 medium=1 low=0 blocking=1 not_reviewed=2" > /dev/null
expect "run_state: plan-needed names every failing periodic security review" 0 "^needed: review-20261116 records a failing periodic security review at [0-9a-f]*, .*passed; review-20261117 also records a failing one at [0-9a-f]+\$" state plan-needed later
rm -f build/pipeline/review-20261117.json
expect "run_state: a periodic review records its time" 0 "^20[0-9][0-9]-[0-9][0-9]-[0-9][0-9]T[0-9][0-9]:[0-9][0-9]:[0-9][0-9]Z\$" state get review-20261116 at.review.periodic-security
expect "run_state: set refuses a record time" 1 "set: refused: at[.]review[.]periodic-security is written only by its own command" state set review-20261116 at.review.periodic-security 2000-01-01T00:00:00Z
# Only the security review's time is read (merged_since, passed_since).
state review review-20261116 periodic-quality pass "blocking=0 advisory=0" > /dev/null
expect "run_state: a periodic quality review records no time" 1 "^0\$" grep -c -F at.review.periodic-quality build/pipeline/review-20261116.json
state review review-20261116 periodic-security blocked "high=0 medium=1 low=0 blocking=1" "$(git rev-parse --short=12 HEAD^)" > /dev/null
stamp review-20261116 at.review.periodic-security 2026-11-16T10:00:00Z
# Only a merge whose planner ran after the review clears it: prev planned
# at the reviewed commit, or with its planner skipped, leaves it standing
# (review-coverage-b).
state phase prev plan "$(git rev-parse --short=12 HEAD^)" > /dev/null
expect "run_state: plan-needed keeps a failing periodic security review a merge planned before it followed" 0 "^needed: review-20261116 records a failing periodic security review at " state plan-needed next
state phase prev plan > /dev/null
state metric prev planned=0 > /dev/null
expect "run_state: plan-needed keeps a failing periodic security review a merge with a skipped planner followed" 0 "^needed: review-20261116 records a failing periodic security review at " state plan-needed next
state metric prev planned=1 > /dev/null
# Planned after the reviewed commit is not planned after the review: prev's
# planner read the review runs before the review was recorded, and a
# resume past its plan neither moves that time nor clears the review; a
# planner that read them after it clears it (periodic-clear-rules).
expect "run_state: plan-needed keeps a failing periodic security review a merge without a planner's time followed" 0 "^needed: review-20261116 records a failing periodic security review at " state plan-needed next
stamp prev at.plan-needed 2026-11-16T09:00:00Z
expect "run_state: plan-needed keeps a failing periodic security review a merge planned before it was recorded followed" 0 "^needed: review-20261116 records a failing periodic security review at " state plan-needed next
expect "run_state: a resume past the plan keeps the planner's time" 0 "^2026-11-16T09:00:00Z\$" sh -c "sh '$here/run_state.sh' plan-needed prev > /dev/null; sh '$here/run_state.sh' get prev at.plan-needed"
expect "run_state: plan-needed keeps a failing periodic security review a resumed delivery planned before it followed" 0 "^needed: review-20261116 records a failing periodic security review at " state plan-needed next
stamp prev at.plan-needed 2026-11-16T10:00:00Z
expect "run_state: plan-needed keeps a failing periodic security review a merge planned in the second it was recorded followed" 0 "^needed: review-20261116 records a failing periodic security review at " state plan-needed next
stamp prev at.plan-needed 2026-11-16T11:00:00Z
expect "run_state: plan-needed leaves a failing periodic security review a merge planned after it was recorded followed" 1 "^not needed" state plan-needed next
# A review without its record time, such as one recorded before record
# times existed, is cleared by no merge, whatever the planner's time.
stamp review-20261116 at.review.periodic-security ""
expect "run_state: plan-needed keeps a failing periodic security review with no record time a merge planned after it followed" 0 "^needed: review-20261116 records a failing periodic security review at " state plan-needed next
stamp review-20261116 at.review.periodic-security 2026-11-16T10:00:00Z
# Every history row merged after the review counts, so later deliveries
# whose planner was skipped keep it cleared; a failing review no planned
# merge followed is superseded by a passing one of a later commit, not of
# the same one (review-coverage-b).
for skipped in skip-one skip-two; do
  echo "$skipped" >> README.md
  commit "feat: $skipped"
  state init "$skipped" "chore/$skipped" > /dev/null
  state set "$skipped" merged "$(git rev-parse --short=12 HEAD)" > /dev/null
  state phase "$skipped" plan > /dev/null
  state metric "$skipped" planned=0 > /dev/null
  state history > /dev/null
done
expect "run_state: plan-needed leaves a failing periodic security review a planned merge then two skipped planners followed" 1 "^not needed" state plan-needed next
state review review-20261116 periodic-security blocked "high=0 medium=1 low=0 blocking=1" > /dev/null
stamp review-20261116 at.review.periodic-security 2026-11-16T12:00:00Z
state init review-20261117 main > /dev/null 2>&1
state review review-20261117 periodic-security pass "high=0 medium=0 low=0 blocking=0" > /dev/null
stamp review-20261117 at.review.periodic-security 2026-11-17T10:00:00Z
expect "run_state: plan-needed keeps a failing periodic security review a pass of the same commit followed" 0 "^needed: review-20261116 records a failing periodic security review at " state plan-needed next
echo later >> README.md
commit "feat: later"
# Only a later whole-tree review supersedes a failing whole-tree one: a
# sprint's diff review reads only that sprint's changes, and a pass
# recorded before the failing review is not later, whatever its commit
# (periodic-clear-rules).
state init sprint-5 main > /dev/null 2>&1
state review sprint-5 periodic-security pass "diff high=0 medium=0 low=0 blocking=0 disputed=0 not_reviewed=0" > /dev/null
stamp sprint-5 at.review.periodic-security 2026-11-17T11:00:00Z
expect "run_state: plan-needed keeps a failing whole-tree periodic security review a later sprint diff pass followed" 0 "^needed: review-20261116 records a failing periodic security review at " state plan-needed next
# The sprint's sweep, sprint-N-sweep, reviews the whole tree: only the
# whole name sprint-N is a diff review (DIFF_REVIEW_RUN).
state init sprint-5-sweep main > /dev/null 2>&1
state review sprint-5-sweep periodic-security pass "high=0 medium=0 low=0 blocking=0" > /dev/null
stamp sprint-5-sweep at.review.periodic-security 2026-11-17T11:00:00Z
expect "run_state: plan-needed leaves a failing whole-tree periodic security review a later sprint sweep pass superseded" 1 "^not needed" state plan-needed next
rm -f build/pipeline/sprint-5-sweep.json
state review review-20261117 periodic-security pass "high=0 medium=0 low=0 blocking=0" > /dev/null
stamp review-20261117 at.review.periodic-security 2026-11-16T11:30:00Z
expect "run_state: plan-needed keeps a failing whole-tree periodic security review a whole-tree pass recorded before it followed" 0 "^needed: review-20261116 records a failing periodic security review at " state plan-needed next
stamp review-20261117 at.review.periodic-security 2026-11-17T10:00:00Z
expect "run_state: plan-needed leaves a failing whole-tree periodic security review a later whole-tree pass superseded" 1 "^not needed" state plan-needed next
stamp review-20261116 at.review.periodic-security ""
expect "run_state: plan-needed leaves a failing periodic security review with no record time a later whole-tree pass superseded" 1 "^not needed" state plan-needed next
# A passing review alone needs no planner.
rm -f build/pipeline/review-20261117.json build/pipeline/sprint-5.json
state review review-20261116 periodic-security pass "high=0 medium=0 low=0 blocking=0" > /dev/null
expect "run_state: plan-needed passes over a passing periodic security review" 1 "^not needed: next heads docs/queue-backlog[.]md" state plan-needed next
printf '# Queue\n\n1. UI track: themes (T5, estimated medium).\n' > docs/queue-backlog.md
expect "run_state: plan-needed names a head without a change name" 0 "^needed: next is not the head of docs/queue-feature[.]md docs/queue-backlog[.]md [(]no named item, no named item[)]" state plan-needed next
# A placed, estimated head runs no planner (plan-skip-placed): the notes
# of a change merged at or before a sprint review's commit, whose plan was
# written, were placed by that sprint's planner (planner-loop); a later
# change's notes and an unestimated head still need one.
fresh placed
printf '# Queue\n\n1. `next` (T1, estimated small): one.\n' > docs/queue-backlog.md
commit "docs: the queue"
state init next chore/next > /dev/null
state init done1 chore/done1 > /dev/null
echo d1 > d1.txt && commit "chore: done1" && state set done1 merged "$(git rev-parse --short=12 HEAD)" > /dev/null
state note done1 retro "drop a step; evidence: 9000 tokens" > /dev/null
expect "run_state: plan-needed names a pending proposal no sprint plan placed" 0 "^needed: done1 holds 1 proposal" state plan-needed next
state init sprint-3 main > /dev/null 2>&1
state review sprint-3 periodic-security pass "diff blocking=0" "$(git rev-parse --short=12 HEAD)" > /dev/null
expect "run_state: plan-needed waits for the sprint plan before taking notes as placed" 0 "^needed: done1 holds 1 proposal" state plan-needed next
mkdir -p build/plan && echo sprint-3 > build/plan/sprint.applied
expect "run_state: plan-needed leaves notes a later sprint plan placed" 1 "^not needed: next heads docs/queue-backlog[.]md, estimated small," state plan-needed next
state init done2 chore/done2 > /dev/null
echo d2 > d2.txt && commit "chore: done2" && state set done2 merged "$(git rev-parse --short=12 HEAD)" > /dev/null
state note done2 retro "fold the rows; evidence: 9000 tokens" > /dev/null
expect "run_state: plan-needed keeps notes merged after the sprint review" 0 "^needed: done2 holds 1 proposal" state plan-needed next
printf '# Queue\n\n1. `next` (T1): one.\n' > docs/queue-backlog.md
expect "run_state: plan-needed asks for an estimate of an unestimated head" 0 "^needed: next heads docs/queue-backlog[.]md with no estimate\$" sh -c "rm -f build/pipeline/done2.json build/pipeline/done1.json; sh '$here/run_state.sh' plan-needed next"

# The package step edits no reviewed file (package-advisory-edit):
# reviewed-edits lists the files changed since the security review's
# commit outside the records-only paths, committed, edited, or new.
fresh revedits
state init rev chore/rev > /dev/null
echo work >> tools/base.sh && commit "feat: work"
expect "run_state: reviewed-edits refuses without a security review" 1 "^reviewed-edits: no passing security review is recorded for rev" state reviewed-edits rev
state review rev security pass "no finding" > /dev/null
mkdir -p docs/findings openspec/changes/rev
echo "### a finding" >> docs/findings/rev.md && echo "title" > openspec/changes/rev/pr.md && commit "docs: records"
expect "run_state: reviewed-edits passes records-only edits" 0 "^reviewed-edits: none since the security review at [0-9a-f]*\$" state reviewed-edits rev
echo "# goals" > docs/goals.md
expect "run_state: reviewed-edits names an instruction record" 1 "^reviewed-edits: files changed since the security review at [0-9a-f]*: docs/goals[.]md; restore each" state reviewed-edits rev
rm docs/goals.md
echo advisory >> tools/base.sh && echo new > tools/new.sh
expect "run_state: reviewed-edits refuses an edit of a reviewed file" 1 "^reviewed-edits: files changed since the security review at [0-9a-f]*: tools/base[.]sh tools/new[.]sh; restore each" state reviewed-edits rev
commit "fix: an advisory"
expect "run_state: reviewed-edits refuses a committed edit of a reviewed file" 1 ": tools/base[.]sh tools/new[.]sh; restore each" state reviewed-edits rev
expect "run_state: reviewed-edits fails when git cannot list the changed files" 1 "git failed listing the files changed since the security review" env GIT_INDEX_FILE=/tmp sh "$here/run_state.sh" reviewed-edits rev

# forge CHANGE LINE: append LINE to the run state as a hand edit would.
forge() {
  { sed '$d' "build/pipeline/$1.json" | sed '$s/$/,/'; printf '%s\n}\n' "$2"; } > forged.json
  mv forged.json "build/pipeline/$1.json"
}
# A resume trusts a phase or review record only at a commit git supports:
# an ancestor of HEAD, or of main, where the squash commit is.
fresh trust
state init trust chore/trust > /dev/null
echo work >> README.md
commit "feat: work"
worked=$(git rev-parse --short=12 HEAD)
state phase trust implement > /dev/null
state review trust security pass "high=0" > /dev/null
git_q checkout -q main
echo squash >> README.md
commit "feat: the squash commit"
squashed=$(git rev-parse --short=12 HEAD)
git_q checkout -q -b chore/other
echo other >> README.md
commit "feat: other"
other=$(git rev-parse --short=12 HEAD)
git_q checkout -q chore/trust
env BASE=main sh "$here/run_state.sh" phase trust merge "$squashed" > /dev/null
env BASE=main sh "$here/run_state.sh" set trust merged "$squashed" > /dev/null
state phase trust package "$other" > /dev/null
forge trust '  "phase.check": "0000000000"'
forge trust '  "phase.plan": "HEAD"'
forge trust "  \"phase.implement\": \"$other\""
forge trust '  "phase.retr\u006f": "x"'
env BASE=main sh "$here/run_state.sh" trusted trust > trusted.out
expect "run_state: trusted keeps a record at an ancestor of HEAD" 0 "^  \"phase.implement\": \"$worked\",$" cat trusted.out
expect "run_state: trusted keeps a review at an ancestor of HEAD" 0 "^  \"review.security\": \"pass $worked high=0\",$" cat trusted.out
expect "run_state: trusted keeps a record at a commit of main" 0 "^  \"phase.merge\": \"$squashed\",$" cat trusted.out
expect "run_state: trusted keeps the merged commit on main" 0 "^  \"merged\": \"$squashed\",$" cat trusted.out
expect "run_state: trusted leaves out a record at a commit off the branch" 1 "" grep -q '"phase.package"' trusted.out
expect "run_state: trusted names what it left out" 0 "^  \"untrusted\": \"phase.package phase.check phase.plan phase.implement phase[.]retr[?]u006f\"$" cat trusted.out
expect "run_state: trusted prints one flat object" 0 "^ok$" \
  awk '{ l[NR] = $0 } END { ok = l[1] == "{" && l[NR] == "}" && l[NR - 1] !~ /,$/; for (i = 2; i < NR - 1; i++) if (l[i] !~ /^  "[a-z0-9_.-]+": ".*",$/) ok = 0; print ok ? "ok" : "bad" }' trusted.out
expect "run_state: trusted leaves the file as it was" 0 '"phase.package"' cat build/pipeline/trust.json
# The merge phase writes merged first (merged-record), so it leads the list.
expect "run_state: trusted without the base still trusts the ancestors of HEAD" 0 "\"untrusted\": \"merged phase.merge phase.package" \
  env BASE=nothing sh "$here/run_state.sh" trusted trust

# ---------------------------------------------------------- lane_facts.sh
# A lane's facts (contributor-harness), read from git and the check log,
# never typed: each line on a test repository with a lane worktree, the
# same from the main checkout and from the lane, and the refusals.
facts() {
  sh "$here/lane_facts.sh" "$@" | tr '\n' ' '
}
fresh facts
git_q init -q --bare "$work/facts.git"
git_q remote add origin "$work/facts.git"
git_q push -q origin main 2>/dev/null
git_q fetch -q origin
facts_base=$(git rev-parse --short=12 HEAD)
git_q worktree add -q -b chore/lf tmp/.lane-lf
(cd tmp/.lane-lf && echo one > one.txt && commit "chore: one")
facts_head=$(git -C tmp/.lane-lf rev-parse --short=12 HEAD)
expect "lane_facts: a clean, unpushed lane with no check prints every line from git" 0 "^head $facts_head branch chore/lf base $facts_base pushed no dirty 0 check none check_at none machinery no ruby no $" \
  facts lf
expect "lane_facts: run from the lane it prints the same lines" 0 "^head $facts_head branch chore/lf base $facts_base pushed no dirty 0 check none check_at none machinery no ruby no $" \
  sh -c "cd tmp/.lane-lf && sh '$here/lane_facts.sh' lf | tr '\n' ' '"
git -C tmp/.lane-lf push -q origin chore/lf 2>/dev/null
expect "lane_facts: a lane whose origin branch is its head reads pushed yes" 0 " pushed yes " facts lf
echo two >> tmp/.lane-lf/one.txt
echo new > tmp/.lane-lf/new.txt
expect "lane_facts: dirty counts the uncommitted paths, untracked ones included" 0 " pushed yes dirty 2 " facts lf
(cd tmp/.lane-lf && commit "chore: two")
expect "lane_facts: a commit past origin's branch reads pushed no and a new head" 0 "^head $(git -C tmp/.lane-lf rev-parse --short=12 HEAD) .* pushed no dirty 0 " facts lf
mkdir -p build/stages/lf
printf 'stage a: passed\ncheck: stage test-run failed at abc1234def56; read build/stages/lf/test-run.log\n' > build/stages/lf/check.log
expect "lane_facts: the last check's failed verdict and commit come from the check log" 0 " check failed check_at abc1234def56 machinery no ruby no $" facts lf
echo "check: every stage passed at 0123456789ab; the workflow records the check" >> build/stages/lf/check.log
expect "lane_facts: a passed verdict and its commit" 0 " check passed check_at 0123456789ab machinery no ruby no $" facts lf
echo 'check: stage x failed at $(id); read y' >> build/stages/lf/check.log
expect "lane_facts: a verdict line with a commit that is not hex reads none" 0 " check none check_at none machinery no ruby no $" facts lf
echo "stage a: running" >> build/stages/lf/check.log
expect "lane_facts: a log with no verdict last reads none" 0 " check none check_at none machinery no ruby no $" facts lf
idx=$(git -C tmp/.lane-lf rev-parse --path-format=absolute --git-path index)
cp "$idx" "$work/facts.index"
echo broken > "$idx"
expect "lane_facts: a lane git status cannot read reads dirty unknown, never 0" 0 " dirty unknown " facts lf
cp "$work/facts.index" "$idx"
# contributor-self-check: a change to the check's own machinery, tools/, the
# Makefile, or test/runner/, reads machinery yes; no base reads unknown.
for p in tools/x.sh Makefile test/runner/x.rb; do
  (cd tmp/.lane-lf && mkdir -p "$(dirname "$p")" && echo m >> "$p" && commit "chore: $p")
  expect "lane_facts: a change of $p reads machinery yes" 0 " machinery yes ruby $([ "$p" = Makefile ] && echo yes || echo no) $" facts lf
  (cd tmp/.lane-lf && git_q revert --no-edit HEAD > /dev/null)
done
expect "lane_facts: a change outside the machinery reads machinery no" 0 " machinery no ruby no $" facts lf
# bench-skip-nonruby: the Ruby code is what a file under carat/, bin/, bench/,
# or config/ or carat.rb changes; tools, docs, and tests alone read ruby no.
# The Makefile, tools/spinel/, and tools/metrics.sh set the compiler, its flags,
# and the measurement, so they keep the benchmark gate too.
for p in carat/x.rb bin/x.rb bench/x.rb config/x.caratrc carat.rb Makefile tools/spinel/x.h tools/metrics.sh; do
  (cd tmp/.lane-lf && mkdir -p "$(dirname "$p")" && echo m >> "$p" && commit "chore: $p")
  expect "lane_facts: a change of $p reads ruby yes" 0 " ruby yes $" facts lf
  (cd tmp/.lane-lf && git_q revert --no-edit HEAD > /dev/null)
done
for p in docs/x.md tools/x.sh test/x.rb carat-notes/x.md; do
  (cd tmp/.lane-lf && mkdir -p "$(dirname "$p")" && echo m >> "$p" && commit "chore: $p")
  expect "lane_facts: a change of $p reads ruby no" 0 " ruby no $" facts lf
  (cd tmp/.lane-lf && git_q revert --no-edit HEAD > /dev/null)
done
facts_main=$(git rev-parse refs/remotes/origin/main)
git_q update-ref -d refs/remotes/origin/main
expect "lane_facts: a lane with no base reads machinery unknown" 0 " base none .* machinery unknown ruby unknown $" facts lf
git_q update-ref refs/remotes/origin/main "$facts_main"
expect "lane_facts: a change with no lane worktree is refused" 2 "no lane worktree tmp/[.]lane-nolane" sh "$here/lane_facts.sh" nolane
expect "lane_facts: a name outside the change form is refused" 2 "not a change name: ../lf" sh "$here/lane_facts.sh" ../lf
expect "lane_facts: no argument is refused with the usage" 2 "usage: sh tools/lane_facts.sh CHANGE" sh "$here/lane_facts.sh"

# --------------------------------------------------------- agent_guard.sh

# guard PROFILE COMMAND [DIR]: the guard's answer to a Bash call of
# COMMAND, given already escaped for JSON, in the project PROJECT (default
# /w).
guard() {
  printf '{"session_id":"s","hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"%s","description":"d"}}' "$2" |
    CLAUDE_PROJECT_DIR=${PROJECT:-/w} sh "$here/agent_guard.sh" "$1" ${3:+"$3"}
}

# guard_edit PROFILE TOOL PATH [DIR]: the guard's answer to an edit of
# PATH in the project PROJECT (default /w), whose text names a refused
# command.
guard_edit() {
  printf '{"tool_name":"%s","tool_input":{"file_path":"%s","old_string":"a","new_string":"\\"command\\": \\"git push\\""}}' "$2" "$3" |
    CLAUDE_PROJECT_DIR=${PROJECT:-/w} sh "$here/agent_guard.sh" "$1" ${4:+"$4"}
}

# Every profile refuses the forms it cannot read and the commands it does
# not list, however they are written.
for p in read merger contributor; do
  expect "guard: $p allows a git read" 0 "^$" guard $p 'git --no-pager log --oneline -5 && git diff origin/main...HEAD | head -40'
  expect "guard: $p reads a lane's facts with tools/lane_facts.sh" 0 "^$" guard $p 'sh tools/lane_facts.sh c'
  expect "guard: $p refuses tools/lane_facts.sh other than one change name" 2 "tools/lane_facts.sh other than CHANGE" guard $p 'sh tools/lane_facts.sh c extra'
  expect "guard: $p refuses git push" 2 "refused for the $p profile: git push" guard $p 'git push origin chore/x'
  expect "guard: $p refuses a quoted verb" 2 "git push" guard $p "git 'push' origin x"
  expect "guard: $p refuses a quoted name" 2 "git push" guard $p '\"git\" push origin x'
  expect "guard: $p refuses an escaped name" 2 "git push" guard $p 'g\\it pu\\sh origin x'
  expect "guard: $p refuses a split verb" 2 "git push" guard $p "git pu''sh origin x"
  expect "guard: $p refuses ANSI-C quoting" 2 "a [$] expansion" guard $p "git \$'\\\\x70ush' origin x"
  expect "guard: $p refuses locale quoting" 2 "a [$] expansion" guard $p 'git $\"push\" origin x'
  expect "guard: $p refuses a parent step" 2 "a parent step" guard $p 'cat docs/../README.md'
  expect "guard: $p refuses a variable" 2 "a [$] expansion" guard $p 'git $V origin x'
  expect "guard: $p refuses a variable in double quotes" 2 "inside double quotes" guard $p 'sh \"$PWD/tools/run_state.sh\" show c'
  expect "guard: $p refuses a subshell" 2 "a subshell" guard $p '(git push origin x)'
  expect "guard: $p refuses a command substitution" 2 "a [$] expansion" guard $p 'echo $(git push origin x)'
  expect "guard: $p refuses a backquote substitution" 2 "a command substitution" guard $p 'echo `git push origin x`'
  expect "guard: $p refuses env" 2 "env is not a command" guard $p 'env git push origin x'
  expect "guard: $p refuses an environment assignment" 2 "an assignment of GIT_DIR" guard $p 'GIT_DIR=x git status'
  expect "guard: $p refuses a fake make for the checks" 2 "an assignment of MAKE" guard $p 'MAKE=true STAGES=lint sh tools/run_state.sh check c'
  expect "guard: $p refuses xargs" 2 "xargs is not a command" guard $p 'echo push | xargs git'
  expect "guard: $p refuses sh -c" 2 "a shell option: sh -c" guard $p 'sh -c \"git push origin x\"'
  expect "guard: $p refuses bash -c" 2 "bash is not a command" guard $p 'bash -c \"git push origin x\"'
  expect "guard: $p refuses eval" 2 "eval is not a command" guard $p 'eval git push origin x'
  expect "guard: $p refuses awk" 2 "awk is not a command" guard $p 'awk \"BEGIN { system(1) }\"'
  expect "guard: $p refuses a glob" 2 "glob or brace character" guard $p 'git pu? origin x'
  expect "guard: $p refuses brace expansion" 2 "glob or brace character" guard $p 'git {push,origin}'
  expect "guard: $p refuses a here-document" 2 "a here-document" guard $p 'cat <<EOF\ngit push\nEOF'
  expect "guard: $p refuses a command named by a path" 2 "a command named by a path" guard $p '/usr/bin/git push origin x'
  expect "guard: $p refuses a script outside its forms" 2 "the script tmp/x.sh is not one" guard $p 'sh tmp/x.sh'
  expect "guard: $p refuses gh" 2 "gh is not a command" guard $p 'gh pr merge 5 --squash'
  expect "guard: $p refuses a command on a later line" 2 "git push" guard $p 'git status\ngit push origin x'
  expect "guard: $p refuses a command after a comment" 2 "git push" guard $p 'ls # a note\ngit push origin x'
  expect "guard: $p refuses a carriage return before a comment" 2 "glob or brace character" guard $p 'ls\r#; git push origin x'
  expect "guard: $p refuses an escaped carriage return before a comment" 2 "glob or brace character" guard $p 'ls\u000d#; git push origin x'
  expect "guard: $p refuses git push over a line continuation" 2 "git push" guard $p 'git \\\npush origin x'
  expect "guard: $p refuses a push on the line after an escaped backslash" 2 "git push" guard $p 'echo x\\\\\ngit push'
  expect "guard: $p refuses a git alias" 2 "a git configuration override" guard $p 'git -c alias.p=push p origin x'
  expect "guard: $p refuses a git option it does not list" 2 "the git option --git-dir" guard $p 'git --git-dir=.git log'
  expect "guard: $p refuses update-ref" 2 "git update-ref is not" guard $p 'git update-ref refs/heads/main HEAD'
  expect "guard: $p refuses send-pack" 2 "git send-pack is not" guard $p 'git send-pack origin HEAD:main'
  expect "guard: $p refuses git config" 2 "git config is not" guard $p 'git config core.hooksPath tmp'
  expect "guard: $p refuses a forced branch" 2 "git branch other than a listing" guard $p 'git branch -f main HEAD'
  expect "guard: $p refuses a checkout of the tree" 2 "git checkout outside a worktree" guard $p 'git checkout -- .'
  expect "guard: $p refuses a git read that writes a file" 2 "git diff --output=x" guard $p 'git diff --output=x'
  expect "guard: $p refuses a fetch with a refspec" 2 "git fetch other than" guard $p 'git fetch origin x:refs/remotes/origin/main'
  expect "guard: $p refuses a remote that runs a command" 2 "git ls-remote of other than origin" guard $p 'git ls-remote --heads \"ext::sh -c x\" main'
  expect "guard: $p refuses a -C path outside the project's worktrees" 2 "git -C other than the project or a worktree" guard $p 'git -C \"my dir\" push origin x'
  expect "guard: $p refuses a repository of its own by -C" 2 "git -C other than the project or a worktree" guard $p 'git -C build/plan/ev fetch -q origin' build/plan
  expect "guard: $p allows -C of the project and of a worktree" 0 "^$" guard $p 'git -C /w log -1 && git -C . status && git -C tmp/.base log -1'
  expect "guard: $p refuses a line continuation inside a comment" 2 "git push" guard $p 'true # x \\\ngit push origin HEAD'
  expect "guard: $p reads a comment to its line break only" 0 "^$" guard $p 'ls # a; git push \\\ngit status'
  expect "guard: $p refuses a review record" 2 "tools/run_state.sh review" guard $p 'sh tools/run_state.sh review c security pass x HEAD'
  expect "guard: $p refuses a quoted review record" 2 "tools/run_state.sh review" guard $p "sh tools/run_state.sh re''view c security pass x"
  expect "guard: $p refuses a phase record" 2 "tools/run_state.sh phase" guard $p 'sh tools/run_state.sh phase c plan'
  expect "guard: $p refuses a stage record" 2 "tools/run_state.sh stage" guard $p 'sh tools/run_state.sh stage c lint 0'
  expect "guard: $p refuses an init" 2 "tools/run_state.sh init" guard $p 'sh tools/run_state.sh init c chore/c'
  expect "guard: $p refuses a push count" 2 "tools/run_state.sh set" guard $p 'sh tools/run_state.sh set c pushes 0'
  expect "guard: $p refuses the run state file" 2 "naming the run state's directory" guard $p 'cat build/pipeline/c.json'
  expect "guard: $p refuses a quoted run state path" 2 "naming the run state's directory" guard $p 'cat build/\"pipe\"line/c.json'
  expect "guard: $p refuses an unterminated quote" 2 "an unterminated quote" guard $p "echo 'x"
  expect "guard: $p reads a JSON escape as its character" 2 "inside double quotes" guard $p 'echo \"$(git push origin x)\"'
  expect "guard: $p reads an escaped quote as a quote" 2 "git push" guard $p 'echo 'x'; git push origin x'
  expect "guard: $p refuses a write outside the project" 2 "a write outside the project" guard $p 'echo x > /tmp/x'
  expect "guard: $p refuses a write under .git" 2 "a write under .git" guard $p 'echo x > .git/hooks/pre-commit'
  # The local settings Claude Code reads, which can turn the hooks off:
  # no profile writes one, even in a directory it may write (merge-path-lows).
  expect "guard: $p refuses a write of the local settings" 2 "a write of [.]claude/settings[.]local[.]json, a local settings file" guard $p 'echo x > .claude/settings.local.json' .
  expect "guard: $p refuses a write of the local settings through a dot segment" 2 "a local settings file" guard $p 'echo x > ./.claude/./settings.local.json' .
  expect "guard: $p refuses a write of the local servers in a worktree" 2 "a write of tmp/[.]lane-c/[.]mcp[.]json, a local settings file" guard $p 'echo x > tmp/.lane-c/.mcp.json' .
  expect "guard: $p refuses a write of the local instructions" 2 "a write of CLAUDE[.]local[.]md, a local settings file" guard $p 'echo x >> CLAUDE.local.md' .
  expect "guard: $p allows a write elsewhere in its directory" 0 "^$" guard $p 'echo x > tmp/x.md' .
  # date reads the clock; -s, --set or a prefix of it, a date operand,
  # and an option cluster could set it (merge-path-lows).
  expect "guard: $p refuses date -s" 2 "date -s, which can set the clock" guard $p 'date -s 2020-01-01'
  expect "guard: $p refuses a prefix of date --set" 2 "date --se, which can set the clock" guard $p 'date --se 2020-01-01'
  expect "guard: $p refuses a date operand" 2 "date 010100002020, which can set the clock" guard $p 'date 010100002020'
  expect "guard: $p refuses a cluster of date options" 2 "date -us, which can set the clock" guard $p 'date -us x'
  expect "guard: $p refuses date -d without its value" 2 "date -d or -r without its value" guard $p 'date -d'
  expect "guard: $p reads the clock with date" 0 "^$" guard $p 'date && date +%s && date -u +%Y-%m-%dT%H:%M:%SZ && date -d @1 +%s && date --iso-8601=seconds && date -r tools/x.sh -u'
  expect "guard: $p refuses a tool it does not judge" 2 "which this guard does not judge" guard_edit $p Read /w/README.md
done
expect "guard: an unknown profile refuses" 2 "no such profile" guard writer 'ls'
# A dry run of each agent's commands as its file under .claude/agents/
# names them, under its profile.
expect "guard: read runs the commit steps" 0 "^$" guard read 'git rev-parse HEAD && git rev-parse --short HEAD && git merge-base --is-ancestor HEAD origin/main && date -u +%Y%m%dT%H%M%SZ' build/plan
expect "guard: read prunes and writes its directory" 0 "^$" guard read 'mkdir -p build/plan/c && rm build/plan/c/backlog.md' build/plan
expect "guard: read reads the tree" 0 "^$" guard read 'git diff --quiet abc1234 HEAD -- tools/x.sh docs/y.md; git ls-files tools | wc -l; ls tools; grep -n \"def name\" carat/x.rb; git show --stat HEAD' build/plan
expect "guard: planner reads the run states" 0 "^$" guard read 'sh tools/run_state.sh status && sh tools/run_state.sh pending && sh tools/run_state.sh show c' build/plan
expect "guard: planner prepares its directory" 0 "^$" guard read 'mkdir -p build/plan && rm -f build/plan/goals.md' build/plan
expect "guard: checker runs the checks" 0 "^$" guard read 'sh tools/run_state.sh check c abc1234; sh tools/run_state.sh check c'
expect "guard: checker never starts the runner" 2 "tools/run_state.sh check-run" guard read 'sh tools/run_state.sh check-run c'
expect "guard: contributor refuses the removed backup command" 2 "tools/run_state.sh backup, which the workflow or another agent runs" guard contributor 'sh tools/run_state.sh backup c'
expect "guard: contributor never abandons a run" 2 "run_state.sh abandon" guard contributor 'sh tools/run_state.sh abandon c'
expect "guard: merger never abandons a run" 2 "run_state.sh abandon" guard merger 'sh tools/run_state.sh abandon c'
expect "guard: read refuses a backup" 2 "tools/run_state.sh backup" guard read 'sh tools/run_state.sh backup c'
expect "guard: checker records the figures first" 0 "^$" guard read 'sh tools/run_state.sh metric c phase.check=1200/5 first.check=0 rework=2 extra=1 stop=none estimate=small planned=0'
expect "guard: retrospective budgets the last row's change" 0 "^$" guard close 'tail -1 docs/metrics-backlog.tsv | cut -f1; sh tools/run_state.sh budget prev && sh tools/run_state.sh note c overrun \"prev: over: estimated small\"'
expect "guard: retrospective checks the squash commit" 0 "^$" guard close 'sh tools/run_state.sh show c && git show --stat abc1234 && BASE=abc1234~1 sh tools/gates.sh trailer && BASE=abc1234~1 sh tools/gates.sh content docs'
expect "guard: retrospective records its notes" 0 "^$" guard close 'sh tools/run_state.sh note c retro \"x; evidence: 3\" && sh tools/run_state.sh budget c && sh tools/run_state.sh review-due && sh tools/run_state.sh status'
expect "guard: the read profile lists backlog duplicates" 0 "^$" guard read 'sh tools/run_state.sh backlog-dups && sh tools/run_state.sh review-due' build/plan
expect "guard: the read profile lists the oldest backlog entries" 0 "^$" guard read 'sh tools/run_state.sh backlog-oldest docs/backlog docs/findings/a.md' build/plan
expect "guard: the contributor applies the sprint plan" 0 "^$" guard contributor 'sh tools/run_state.sh history && sh tools/run_state.sh groom'
expect "guard: the contributor applies its plan" 0 "^$" guard contributor 'sh tools/run_state.sh plan-apply c && sh tools/run_state.sh history c'
expect "guard: the contributor runs reviewed-edits" 0 "^$" guard contributor 'sh tools/run_state.sh reviewed-edits c'
expect "contributor: the package step runs reviewed-edits" 0 '^1$' grep -c -E '^4[.] Run `sh tools/run_state[.]sh reviewed-edits <change>`, as it says' "$here/../.claude/agents/contributor.md"
expect "guard: only the contributor applies the sprint plan" 2 "which the workflow or another agent runs" guard read 'sh tools/run_state.sh groom' build/plan
# The closing start runs the run's last records: the phases no merge gate
# reads, notes, and the figures, never a review or a gated phase.
expect "guard: close records a closing phase" 0 "^$" guard close 'sh tools/run_state.sh phase c package abc1234 && sh tools/run_state.sh phase c ci abc1234 && sh tools/run_state.sh phase c merge abc1234 && sh tools/run_state.sh phase c retro abc1234 && sh tools/run_state.sh phase c report abc1234 && sh tools/run_state.sh note c extra-round \"why\" && sh tools/run_state.sh metric c phase.check=1200/5 first.check=1 rework=0 stop=none'
expect "guard: close records the CI stages" 0 "^$" guard close 'sh tools/run_state.sh ci-stages c 0123456789abcdef0123456789abcdef01234567 && sh tools/run_state.sh metric c ci_wait_calls=4'
expect "guard: close refuses CI stages at a short commit" 2 "only the close profile runs, as CHANGE COMMIT" guard close 'sh tools/run_state.sh ci-stages c abc1234'
expect "guard: read refuses the CI stages" 2 "only the close profile runs" guard read 'sh tools/run_state.sh ci-stages c 0123456789abcdef0123456789abcdef01234567'
expect "guard: merger refuses the CI stages" 2 "which the workflow or another agent runs" guard merger 'sh tools/run_state.sh ci-stages c 0123456789abcdef0123456789abcdef01234567'
for gated in check quality security bench; do
  expect "guard: close refuses a $gated phase" 2 "the close profile records only" guard close "sh tools/run_state.sh phase c $gated abc1234"
done
expect "guard: close refuses a phase without its commit" 2 "the close profile records only" guard close 'sh tools/run_state.sh phase c report'
expect "guard: close refuses a phase at a word that is not a commit" 2 "the close profile records only" guard close 'sh tools/run_state.sh phase c report HEAD'
expect "guard: close records a phase at the merged commit" 0 "^$" guard close 'sh tools/run_state.sh phase c merge merged abc1234 || echo refused: 1; sh tools/run_state.sh phase c retro merged || echo refused: 2; sh tools/run_state.sh phase c report merged || echo refused: 3; sh tools/run_state.sh phase c merge merged'
expect "guard: close refuses a phase at another word" 2 "the close profile records only" guard close 'sh tools/run_state.sh phase c ci merged'
expect "guard: close refuses a reported commit beside the retro" 2 "the close profile records only" guard close 'sh tools/run_state.sh phase c retro merged abc1234'
expect "guard: close refuses a review record" 2 "tools/run_state.sh review" guard close 'sh tools/run_state.sh review c security pass x abc1234'
expect "guard: close refuses a push" 2 "git push" guard close 'git push origin x'
expect "guard: close names its profile" 2 "refused for the close profile" guard close 'sh tools/run_state.sh set c pushes 0'
expect "guard: read refuses a closing phase" 2 "the close profile records only" guard read 'sh tools/run_state.sh phase c report abc1234'
expect "guard: checker reads a failing log and compares" 0 "^$" guard read 'tail -60 build/stages/c/lint.log; grep -n -m 20 -E \"FAIL|rror|KILLED\" build/stages/c/lint.log; sh tools/run_state.sh bench c; sh tools/run_state.sh show c'
expect "guard: checker notes the tokens spent" 0 "^$" guard read 'sh tools/run_state.sh spent c && sh tools/run_state.sh bench c'
expect "guard: merger refuses spent" 2 "tools/run_state.sh spent" guard merger 'sh tools/run_state.sh spent c'
expect "guard: benchmark prepares the base" 0 "^$" guard read 'git worktree add --detach tmp/.base origin/main || git -C tmp/.base checkout -q --detach origin/main'
expect "guard: benchmark builds the base" 0 "^$" guard read 'make -C tmp/.base dev-build test-build bench-budget PREFIX=/w/tmp/.toolchain SPINEL_CACHE_DIR=/w/build/spinel-cache'
expect "guard: benchmark measures the base with the change's script" 0 "^$" guard read 'cd tmp/.base && sh /w/tools/metrics.sh measure build/metrics/current.tsv'
expect "guard: benchmark compares and records" 0 "^$" guard read 'make metrics && make metrics-compare BASE_METRICS=tmp/.base/build/metrics/current.tsv && make bench SCENARIOS=\"lh j\" && sh tools/run_state.sh metrics c build/metrics/current.tsv && git worktree remove --force tmp/.base'
expect "guard: quality reviewer reads the diff and notes" 0 "^$" guard read 'git diff origin/main...HEAD && git diff --name-only abc1234 HEAD && git rev-parse --short=12 HEAD && sh tools/run_state.sh note c quality-advisory \"abc1234 tools/x.sh:3 a reason; fix: an outline\"'
expect "guard: quality reviewer scopes a fix round" 0 "^$" guard read 'sh tools/run_state.sh scope c abc1234 tools/x.sh carat/domain/buffer.rb && git diff abc1234 HEAD'
expect "guard: quality reviewer runs the periodic mode" 0 "^$" guard read 'git fetch -q origin && git worktree add --detach tmp/.review-quality origin/main && git log --name-only -5 origin/main && git worktree remove --force tmp/.review-quality'
expect "guard: security reviewer runs its steps" 0 "^$" guard read 'git status --porcelain --untracked-files=no && git remote set-head origin main && git fetch -q origin && git -C tmp/.review-security checkout -q --detach origin/main && sh tools/run_state.sh note c security \"Low (3) tools/x.sh:1 a title; fix: an outline\"'
expect "guard: merger waits and records CI" 0 "^$" guard merger 'sh tools/run_state.sh metric c rework=0 && sh tools/run_state.sh show c && sh tools/ci_wait.sh 30 && sh tools/run_state.sh set c ci \"green abc1234\"'
expect "guard: merger runs main's merge gates" 0 "^$" guard merger 'git worktree remove --force tmp/.merge-gates; git worktree add -q --detach tmp/.merge-gates origin/main && CHANGE=c RECORDS=\"security:pass:abc1234 quality:pass:abc1234 check:pass:abc1234\" sh tmp/.merge-gates/tools/gates.sh merge build/pipeline/c.body.md'
expect "guard: merger refuses the branch's merge gates" 2 "the branch's tools/gates.sh merge" guard merger 'CHANGE=c RECORDS=\"security:pass:abc1234\" sh tools/gates.sh merge build/pipeline/c.body.md'
expect "guard: merger refuses another gate of main's copy" 2 "other than merge BODY" guard merger 'sh tmp/.merge-gates/tools/gates.sh records'
expect "guard: merger refuses another script under the worktree" 2 "the script tmp/.merge-gates/tools/run_state.sh is not one" guard merger 'sh tmp/.merge-gates/tools/run_state.sh show c'
expect "guard: contributor refuses main's merge gates" 2 "is not a command of this profile" guard contributor 'sh tmp/.merge-gates/tools/gates.sh merge build/pipeline/c.body.md'
expect "guard: merger verifies and records the merge" 0 "^$" guard merger 'git fetch -q --prune origin && git log -1 --format=%B origin/main && sh tools/run_state.sh set c merged abc1234 && git ls-remote --heads origin chore/x'
# sprint-guard-lows: lane-close takes the change being merged, whose run state holds
# the pushed head as gated: a real project with that run state, and one with a gate pass at another head.
lcproj="$work/lcproj"
mkdir -p "$lcproj/build/pipeline"
h40=0123456789abcdef0123456789abcdef01234567
printf '{\n  "pushed": "%s",\n  "gated": "%s"\n}\n' "$h40" "$h40" > "$lcproj/build/pipeline/c.json"
printf '{\n  "pushed": "%s",\n  "gated": "none"\n}\n' "$h40" > "$lcproj/build/pipeline/other.json"
PROJECT=$lcproj
expect "guard: merger deletes the local branch and fast-forwards main" 0 "^$" guard merger 'sh tools/run_state.sh set c merged abc1234 && sh tools/run_state.sh lane-close c && git checkout -q main && git merge -q --ff-only origin/main && git branch -D chore/x'
unset PROJECT
# cheap-tier: the repository deletes a merged branch, so the merger runs
# no git push at all, the remote branch deletion included.
expect "guard: merger refuses the remote branch deletion" 2 "git push is not a command of this profile" guard merger 'git push origin --delete chore/x'
# The runner (cheap-tier): the resume recipe and the workflow's records,
# nothing to write, no gates, no push.
expect "guard: runner runs the resume steps" 0 "^$" guard runner 'git fetch -q origin && make doctor && make toolchain && sh tools/run_state.sh lane-open c chore/c && sh tools/run_state.sh init c chore/c && cd tmp/.lane-c && sh tools/run_state.sh trusted c && git -C tmp/.lane-c rev-parse --short=12 HEAD && cd tmp/.lane-c && sh tools/run_state.sh plan-needed c'
expect "guard: runner runs the records" 0 "^$" guard runner 'sh tools/run_state.sh review c security pass \"high=0 low=1\" abc1234 || echo refused: 1; sh tools/run_state.sh phase c check abc1234 && sh tools/run_state.sh note c overrun \"over\" && sh tools/run_state.sh set c records skip && sh tools/run_state.sh ci-stages c 0123456789abcdef0123456789abcdef01234567 && sh tools/run_state.sh metric c phase.check=1/2'
expect "guard: runner runs sprint planning's due step and sets the security-first hold" 0 "^$" guard runner 'sh tools/run_state.sh review-due && sh tools/run_state.sh init sprint-3 main && sh tools/run_state.sh set sprint-3 hold security-first'
expect "guard: runner sets the security-first hold only" 2 "set other than CHANGE records skip or CHANGE hold security-first" guard runner 'sh tools/run_state.sh set sprint-3 hold none'
# cheap-tier security Low: the late, held, and unpushed finding notes,
# which seed reads back as findings, are the close profile's alone.
for k in late-finding held-finding unpushed-finding; do
  expect "guard: runner refuses a $k note" 2 "which only the workflow's close profile records" guard runner "sh tools/run_state.sh note c $k x"
done
for c in 'make test' 'make -C tmp/.lane-c doctor' 'make doctor PREFIX=x' 'sh tools/gates.sh trailer' 'sh tools/run_state.sh push c' 'sh tools/run_state.sh check c' 'sh tools/run_state.sh set c merged abc1234' 'sh tools/run_state.sh init c other' 'sh tools/run_state.sh lane-open c chore/c extra' 'git push origin chore/c' 'git commit -m x' 'echo x > f' 'mkdir d'; do
  expect "guard: runner refuses $c" 2 "refused for the runner profile" guard runner "$c"
done
# The green line's fixture origin, on a reserved host, and the blob ids
# of its https form in the order of ORIGIN_IDS, which replace the pinned
# ones in the line under test; its ssh and scp forms are refused.
inv="https:/""/host.invalid/o/r.x"
inv_ssh="ssh:/""/git""@host.invalid/o/r.x"
inv_scp="git""@host.invalid:o/r.x"
inv_ids=$(for f in "$inv" "$inv.git"; do printf %s "$f" | git hash-object --stdin; done | paste -s -d '|' -)
expect "guard: merger hashes stdin" 0 "^$" guard merger 'git hash-object --stdin'
expect "guard: merger refuses a hash that writes the object" 2 "git hash-object other than --stdin" guard merger 'git hash-object -w --stdin'
expect "guard: merger refuses a hash through a path's filters" 2 "git hash-object other than --stdin" guard merger 'git hash-object --stdin --path=x'
expect "guard: read refuses git hash-object" 2 "git hash-object is not a command of this profile" guard read 'git hash-object --stdin'
expect "guard: merger hashes every object before the merge gates" 0 "^$" guard merger 'git fsck --no-dangling --no-progress origin/main'
expect "guard: merger refuses another fsck" 2 "git fsck other than" guard merger 'git fsck --lost-found origin/main'
expect "guard: read refuses git fsck" 2 "git fsck is not a command of this profile" guard read 'git fsck --no-dangling --no-progress origin/main'
expect "guard: merger reads main's tree into a worktree's index" 0 "^$" guard merger 'git -C tmp/.merge-gates read-tree origin/main'
expect "guard: merger refuses another read-tree" 2 "git read-tree other than of origin/main" guard merger 'git -C tmp/.merge-gates read-tree -u origin/main'
expect "guard: merger refuses a read-tree of the project's index" 2 "git read-tree outside a worktree" guard merger 'git read-tree origin/main'
expect "guard: merger refuses a read-tree of another worktree" 2 "git read-tree in other than the merge gates' copy tmp/[.]merge-gates: tmp/[.]lane-c" guard merger 'git -C tmp/.lane-c read-tree origin/main'
expect "guard: read refuses git read-tree" 2 "git read-tree is not a command of this profile" guard read 'git -C tmp/.merge-gates read-tree origin/main'
# The merger's first green: the green and red lines as the workflow builds
# them (mergeLines), and its two closing calls, each one call the guard
# admits.
expect "guard: merger runs the green line" 0 "^$" guard merger 'cd tmp/.lane-c && git worktree prune; git worktree remove --force tmp/.merge-gates; sh tools/run_state.sh metric c phase.check=1200/5 rework=0 stop=none estimate=medium && sh tools/run_state.sh set c ci \"green abc1234\" && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git --no-replace-objects -c core.hooksPath=/dev/null remote get-url origin | tr -d '\''\\n'\'' | GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git --no-replace-objects -c core.hooksPath=/dev/null hash-object --stdin | grep -q -x -E '\'''"$inv_ids"''\'' && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git --no-replace-objects -c core.hooksPath=/dev/null fetch -q --refmap= origin +refs/heads/main:refs/remotes/origin/main && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git --no-replace-objects -c core.hooksPath=/dev/null for-each-ref --sort=-refname refs/replace refs/remotes/origin/main | cut -f2 | tr -d '\''\\n'\'' | grep -q -x -F refs/remotes/origin/main && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git --no-replace-objects -c core.hooksPath=/dev/null worktree add -q --detach tmp/.merge-gates origin/main && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git --no-replace-objects -c core.hooksPath=/dev/null fsck --no-dangling --no-progress origin/main && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git --no-replace-objects -c core.hooksPath=/dev/null -C tmp/.merge-gates read-tree origin/main && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git --no-replace-objects -c core.hooksPath=/dev/null -C tmp/.merge-gates diff --quiet && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git --no-replace-objects -c core.hooksPath=/dev/null -C tmp/.merge-gates ls-files --others | wc -c | grep -q -x -E '\'' *0'\'' && CHANGE=c RECORDS=\"security:pass:abc1234 quality:pass:abc1234 bench:pass:abc1234 check:pass:abc1234\" sh tmp/.merge-gates/tools/gates.sh merge build/pipeline/c.body.md'
expect "guard: merger refuses another global configuration before git" 2 "a GIT_CONFIG_GLOBAL other than /dev/null" guard merger 'GIT_CONFIG_GLOBAL=tmp/g git fetch -q --prune origin'
expect "guard: merger refuses a pinned configuration before another command" 2 "an assignment before ls" guard merger 'GIT_CONFIG_NOSYSTEM=1 ls'
expect "guard: merger refuses another assignment before git" 2 "an assignment of BASE before git" guard merger 'BASE=main git fetch -q --prune origin'
expect "guard: merger records red CI" 0 "^$" guard merger 'sh tools/run_state.sh metric c rework=1 && sh tools/run_state.sh set c ci \"red abc1234\"'
expect "guard: merger waits as its file says" 0 "^$" guard merger 'sh tools/ci_wait.sh 180 && sh tools/ci_wait.sh 240 && sh tools/ci_wait.sh 300'
expect "guard: merger verifies the merge" 0 "^$" guard merger 'git fetch -q --prune origin && git log -1 --format=%H%n%B origin/main'
expect "guard: merger prints the squash message at the pushed head" 0 "^$" guard merger 'sh tools/open_pr.sh message c 0123456789abcdef0123456789abcdef01234567'
expect "guard: merger refuses open_pr message at a short sha" 2 "tools/open_pr.sh message other than CHANGE SHA" guard merger 'sh tools/open_pr.sh message c 0123456789ab'
expect "guard: read reads a lane's facts after a cd into its worktree" 0 "^$" guard read 'cd tmp/.lane-c && sh tools/lane_facts.sh c'
expect "guard: contributor reads a lane's facts after a cd into its worktree" 0 "^$" guard contributor 'cd tmp/.lane-c && sh tools/lane_facts.sh c'
expect "guard: merger refuses tools/lane_facts.sh after a cd into a worktree, the branch's copy" 2 "tools/lane_facts.sh after cd tmp/.lane-c for the merger" guard merger 'cd tmp/.lane-c && sh tools/lane_facts.sh c'
expect "guard: merger reads a lane's facts after a cd back to the project" 0 "^$" guard merger 'cd tmp/.lane-c && cd /w && sh tools/lane_facts.sh c'
expect "guard: merger refuses open_pr message after a cd into a worktree, the branch's copy" 2 "tools/open_pr.sh message after cd tmp/.lane-c" guard merger 'cd tmp/.lane-c && sh tools/open_pr.sh message c 0123456789abcdef0123456789abcdef01234567'
expect "guard: merger prints the squash message before a cd into a worktree" 0 "^$" guard merger 'sh tools/open_pr.sh message c 0123456789abcdef0123456789abcdef01234567 && cd tmp/.lane-c'
expect "guard: merger prints the squash message after a cd back to the project from a worktree" 0 "^$" guard merger 'cd tmp/.lane-c && cd /w && sh tools/open_pr.sh message c 0123456789abcdef0123456789abcdef01234567'
expect "guard: merger refuses open_pr message of a path" 2 "tools/open_pr.sh message other than CHANGE SHA" guard merger 'sh tools/open_pr.sh message ../c 0123456789abcdef0123456789abcdef01234567'
PROJECT=$lcproj
expect "guard: merger records the merge and cleans up" 0 "^$" guard merger 'sh tools/run_state.sh set c merged abc1234 && sh tools/run_state.sh lane-close c && git ls-remote --heads origin chore/x && git checkout -q main && git merge -q --ff-only origin/main && git branch -D chore/x'
unset PROJECT
expect "guard: contributor merges a moved main into its worktree's branch" 0 "^$" guard contributor 'cd tmp/.lane-c && sh tools/run_state.sh merge-main c'
expect "guard: merger refuses merge-main, the contributor's" 2 "tools/run_state.sh merge-main" guard merger 'sh tools/run_state.sh merge-main c'
# sprint-guard-lows: lane-close and merge-main take only a change name.
expect "guard: merger refuses lane-close of a path" 2 "tools/run_state.sh lane-close other than CHANGE" guard merger 'sh tools/run_state.sh lane-close ../c'
expect "guard: merger refuses lane-close with no change or with two" 2 "tools/run_state.sh lane-close other than CHANGE" guard merger 'sh tools/run_state.sh lane-close c d'
expect "guard: contributor refuses merge-main of a path" 2 "tools/run_state.sh merge-main other than CHANGE" guard contributor 'cd tmp/.lane-c && sh tools/run_state.sh merge-main ../c'
expect "guard: contributor refuses merge-main with no change" 2 "tools/run_state.sh merge-main other than CHANGE" guard contributor 'cd tmp/.lane-c && sh tools/run_state.sh merge-main'
# lane-close of a lane other than the one merged (its gated is none, or it has no run state) and merge-main outside its own worktree.
PROJECT=$lcproj
expect "guard: merger refuses lane-close of another lane whose run state is not gated" 2 "lane-close of other, whose run state does not record" guard merger 'sh tools/run_state.sh lane-close other'
expect "guard: merger refuses lane-close of a change with no run state" 2 "lane-close of nope, whose run state does not record" guard merger 'sh tools/run_state.sh lane-close nope'
expect "guard: merger lane-closes the change whose run state is gated at its pushed head" 0 "^$" guard merger 'sh tools/run_state.sh lane-close c'
unset PROJECT
expect "guard: contributor refuses merge-main of one lane in another lane's worktree" 2 "merge-main c outside its worktree tmp/.lane-c" guard contributor 'cd tmp/.lane-other && sh tools/run_state.sh merge-main c'
expect "guard: contributor refuses merge-main with no cd into a worktree" 2 "merge-main c outside its worktree tmp/.lane-c" guard contributor 'sh tools/run_state.sh merge-main c'
expect "guard: contributor proposes and validates" 0 "^$" guard contributor 'npx -y @fission-ai/openspec@2.1.1 new change c && npx @fission-ai/openspec@2.1.1 validate \"c\" --strict --no-interactive && openspec status --change c --json'
expect "guard: contributor generates and checks" 0 "^$" guard contributor 'make new-ex-command NAME=sort SPEC=\"sor[t]\" AREA=12 && make test-one T=test/domain_buffer.rb && make diagnose-one T=carat/domain/buffer.rb && make -s lint docs-lint gates && make snapshots && make spec-validate'
expect "guard: contributor commits" 0 "^$" guard contributor 'git add -A && git -c user.name=\"Claude\" -c user.email=\"noreply@anthropic.com\" commit -q -m \"feat: x\" -m \"Co-Authored-By: Claude <noreply@anthropic.com>\" && git commit -q -F tmp/message.txt'
expect "guard: contributor records the plan" 0 "^$" guard contributor 'cp build/plan/queue-backlog.md docs/queue-backlog.md && cp build/plan/goals.md docs/goals.md && sh tools/run_state.sh history'
expect "guard: contributor archives" 0 "^$" guard contributor 'npx @fission-ai/openspec@2.1.1 archive c -y --skip-specs && npx @fission-ai/openspec@2.1.1 validate --all --strict --no-interactive'
expect "guard: contributor pushes and opens the pull request" 0 "^$" guard contributor 'sh tools/run_state.sh push c && sh tools/gates.sh pr-body build/pipeline/c.body.md && sh tools/run_state.sh set c pr 47 && sh tools/run_state.sh show c'
expect "guard: the contributor runs open_pr write and wait" 0 "^$" guard contributor 'sh tools/open_pr.sh write c \"chore(tools): open on push\" && sh tools/open_pr.sh wait c && sh tools/open_pr.sh wait c 300'
expect "guard: the contributor's git push of a tag is refused" 2 "git push" guard contributor 'git push origin refs/tags/pr/chore/c'
expect "guard: the contributor refuses the workflow's open_pr open" 2 "tools/open_pr.sh other than write, wait, or message" guard contributor 'sh tools/open_pr.sh open chore/c tmp/x'
expect "guard: the contributor refuses the workflow's open_pr read" 2 "tools/open_pr.sh other than write, wait, or message" guard contributor 'sh tools/open_pr.sh read chore/c tmp/x'
expect "guard: the contributor refuses open_pr write of another change" 2 "tools/open_pr.sh write other than" guard contributor 'sh tools/open_pr.sh write ../c t'
expect "guard: the contributor refuses open_pr wait past a number" 2 "tools/open_pr.sh wait other than" guard contributor 'sh tools/open_pr.sh wait c soon'
expect "guard: the merger refuses open_pr wait, the contributor's" 2 "tools/open_pr.sh wait is not a command of this profile" guard merger 'sh tools/open_pr.sh wait c'
expect "guard: the merger refuses open_pr write, the contributor's" 2 "tools/open_pr.sh write is not a command of this profile" guard merger 'sh tools/open_pr.sh write c t'
expect "guard: the contributor refuses open_pr message, the merger's" 2 "tools/open_pr.sh message is not a command of this profile" guard contributor 'sh tools/open_pr.sh message c 0123456789abcdef0123456789abcdef01234567'
expect "guard: contributor pushes a CI fix" 0 "^$" guard contributor 'sh tools/run_state.sh push c --ci-fix'
expect "guard: contributor pushes a resume's review fix" 0 "^$" guard contributor 'sh tools/run_state.sh push c --review-fix'
expect "guard: contributor pushes the merge of a moved main" 0 "^$" guard contributor 'sh tools/run_state.sh push c --main-moved'
expect "guard: contributor refuses a push of another kind" 2 "push other than CHANGE \[--ci-fix [|] --review-fix [|] --main-moved [|] --pr-text\]" guard contributor 'sh tools/run_state.sh push c --force'
expect "guard: checker compares the change's files after a main-moved merge" 0 "^$" guard read 'sh tools/run_state.sh moved c abc1234'
expect "guard: checker refuses moved without a commit" 2 "moved other than CHANGE COMMIT" guard read 'sh tools/run_state.sh moved c'
expect "guard: checker refuses moved at a symbolic commit" 2 "moved other than CHANGE COMMIT" guard read 'sh tools/run_state.sh moved c HEAD'
expect "guard: checker refuses moved with an extra argument" 2 "moved other than CHANGE COMMIT" guard read 'sh tools/run_state.sh moved c abc1234 def5678'
expect "guard: checker runs settled in an advisory-only round" 0 "^$" guard read 'sh tools/run_state.sh settled c abc1234'
expect "guard: checker refuses settled without a commit" 2 "settled other than CHANGE COMMIT" guard read 'sh tools/run_state.sh settled c'
expect "guard: checker refuses settled at a symbolic commit" 2 "settled other than CHANGE COMMIT" guard read 'sh tools/run_state.sh settled c HEAD'
expect "guard: the contributor may not run settled" 2 "" guard contributor 'sh tools/run_state.sh settled c abc1234'
expect "guard: contributor merges main" 0 "^$" guard contributor 'git fetch -q origin && git merge --no-edit origin/main'
expect "guard: contributor moves and removes files" 0 "^$" guard contributor 'mkdir -p tools/x && git mv a.sh tools/x/a.sh && rm -f tmp/x && chmod +x tools/x/a.sh && touch tmp/y'
expect "guard: contributor reads lines and the tree" 0 "^$" guard contributor 'cd /w && sed -n 1,70p tools/x.sh; sed -n \"300,\\$p\" docs/backlog.md; find tools -name x.sh; git status --short | head'

# Each profile's own refusals.
expect "guard: read refuses a contributor command" 2 "cp is not a command" guard read 'cp a b'
expect "guard: read refuses a commit" 2 "git commit is not" guard read 'git commit -m x'
expect "guard: read refuses a set" 2 "tools/run_state.sh set" guard read 'sh tools/run_state.sh set c ci \"green abc1234\"'
expect "guard: read refuses a push through the run state" 2 "tools/run_state.sh push" guard read 'sh tools/run_state.sh push c'
expect "guard: read refuses a make target it does not list" 2 "the make target check" guard read 'make check'
expect "guard: read refuses a command in a make variable" 2 "a shell character in the make variable SCENARIOS" guard read 'make bench SCENARIOS=\"lh; git push\"'
expect "guard: read refuses a toolchain elsewhere" 2 "PREFIX other than" guard read 'make -C tmp/.base dev-build PREFIX=/tmp/evil'
expect "guard: read refuses a make outside a worktree" 2 "make -C outside a worktree" guard read 'make -C tmp/.toolchain dev-build'
expect "guard: read refuses a cd elsewhere" 2 "cd other than" guard read 'cd build && cat pipeline/c.json'
expect "guard: read refuses a write outside its directory" 2 "a write outside build/plan" guard read 'echo x > tools/x.sh' build/plan
expect "guard: read refuses a removal outside its directory" 2 "a write outside build/plan" guard read 'rm tools/x.sh' build/plan
expect "guard: read refuses a removal without a directory" 2 "a write by an agent that writes no file" guard read 'rm tmp/x'
expect "guard: read refuses sed that writes" 2 "sed other than" guard read 'sed -i s/a/b/ x'
expect "guard: read refuses sed that runs a command" 2 "sed other than" guard read 'sed -n \"1e git push\" x'
expect "guard: read refuses find that runs a command" 2 "find -exec" guard read 'find . -exec git push \\;'
expect "guard: read refuses sort that writes" 2 "the sort option -o" guard read 'sort -o tools/x.sh x'
expect "guard: read refuses sort -o in a cluster" 2 "the sort option -o in -uo" guard read 'sort -uo .git/config x' build/plan
expect "guard: read refuses a long sort option by its prefix" 2 "the sort option --outp=.git/config" guard read 'sort --outp=.git/config x' build/plan
expect "guard: read refuses a sort compress program" 2 "the sort option -S" guard read 'sort -S 1 --compress-prog=sh x'
expect "guard: read refuses a long sort option after its operands" 2 "the sort option --compress-prog=sh" guard read 'sort x --compress-prog=sh'
expect "guard: read allows sort with its listed options" 0 "^$" guard read 'sort -u -k2,2 -t: -rn -k 3 x | sort -to -- -o'
expect "guard: read refuses uniq writing from stdin" 2 "uniq with a second operand" guard read 'printf x | uniq - .git/config' build/plan
expect "guard: read refuses uniq with an output file" 2 "uniq with a second operand" guard read 'uniq a b'
expect "guard: read refuses uniq's output file after --" 2 "uniq with a second operand" guard read 'uniq -c -- -a Makefile'
expect "guard: read allows uniq with one input" 0 "^$" guard read 'uniq -c a && sort a | uniq -u && uniq -d -'
for p in read merger contributor; do
  expect "guard: $p refuses printf -v with a subscript" 2 "printf with the option -v" guard $p "printf -v 'a[\$(id)]' x"
  expect "guard: $p refuses printf -v PATH" 2 "printf with the option -v" guard $p 'printf -v PATH x'
  expect "guard: $p refuses printf --" 2 "printf with the option --" guard $p 'printf -- -v x'
done
expect "guard: read allows printf with a format" 0 "^$" guard read "printf '%s\\\\n' a b"
expect "guard: read refuses git grep -O in a cluster" 2 "git grep -nOCMD, whose -O runs a command" guard read 'git grep -nOCMD x'
expect "guard: read refuses git grep's pager by a prefix" 2 "a prefix of --open-files-in-pager" guard read 'git grep --open=sh x'
expect "guard: read refuses textconv by a prefix" 2 "a prefix of --textconv" guard read 'git cat-file --textc HEAD:a'
expect "guard: read allows a git read with a long option" 0 "^$" guard read 'git log --no-ext-diff --exit-code --oneline -1 && git diff -O tmp/order --stat'
expect "guard: read refuses a quoted digit before a redirection" 2 "a write outside build/plan, links followed: 1" guard read 'rm -rf \"1\">/dev/null' build/plan
expect "guard: read refuses an escaped digit before a redirection" 2 "a write outside build/plan, links followed: 1" guard read 'rm -rf \\1>/dev/null' build/plan
expect "guard: read takes a bare digit before a redirection as a descriptor" 0 "^$" guard read 'rm -f build/plan/x 2>/dev/null' build/plan
expect "guard: read refuses a removal of /dev/null" 2 "a write outside the project: /dev/null" guard read 'rm -f /dev/null; echo x > /dev/null'
expect "guard: read refuses a removal of /dev/null in its directory" 2 "a write outside the project: /dev/null" guard read 'rm /dev/null' build/plan
expect "guard: read refuses a metrics script of another form" 2 "tools/metrics.sh other than" guard read 'sh tools/metrics.sh shell'
expect "guard: read refuses a measurement into .git" 2 "tools/metrics.sh measure into other than build/metrics/current.tsv" guard read 'sh tools/metrics.sh measure .git/config'
expect "guard: read refuses a measurement outside the project" 2 "tools/metrics.sh measure into other than build/metrics/current.tsv" guard read 'sh tools/metrics.sh measure /tmp/x'
expect "guard: read refuses a measurement into another project file" 2 "tools/metrics.sh measure into other than build/metrics/current.tsv" guard read 'sh tools/metrics.sh measure /w/.claude/settings.json'
expect "guard: read refuses a measurement into the toolchain" 2 "tools/metrics.sh measure into other than a worktree" guard read 'sh tools/metrics.sh measure tmp/.toolchain/build/metrics/current.tsv'
expect "guard: read refuses a measurement with other than scenario names" 2 "tools/metrics.sh measure with other than scenario names: /tmp/x" guard read 'sh tools/metrics.sh measure build/metrics/current.tsv lh /tmp/x'
expect "guard: read refuses a measurement without OUT" 2 "tools/metrics.sh measure without OUT" guard read 'sh tools/metrics.sh measure'
expect "guard: read refuses a comparison of another form" 2 "tools/metrics.sh compare other than BASE CURRENT" guard read 'sh tools/metrics.sh compare a b c'
expect "guard: read measures into the project or a worktree and compares" 0 "^$" guard read 'sh tools/metrics.sh measure build/metrics/current.tsv lh dot-ciw && sh tools/metrics.sh measure /w/build/metrics/current.tsv && sh tools/metrics.sh measure /w/tmp/.base/build/metrics/current.tsv && sh tools/metrics.sh compare a.tsv b.tsv'
expect "guard: read refuses the merge gate" 2 "tools/gates.sh with other than gate names" guard read 'sh tools/gates.sh merge build/pipeline/c.body.md'
expect "guard: read refuses an assignment before another script" 2 "an assignment before tools/run_state.sh" guard read 'BASE=x sh tools/run_state.sh show c'
expect "guard: merger refuses the deletion of main" 2 "git push is not a command of this profile" guard merger 'git push origin --delete main'
expect "guard: merger refuses a second ref after the branch" 2 "git push is not a command of this profile" guard merger 'git push origin --delete chore/x main'
expect "guard: merger refuses another push" 2 "git push is not a command of this profile" guard merger 'git push origin HEAD:main'
expect "guard: merger refuses the deletion of main locally" 2 "git branch other than" guard merger 'git branch -D main'
expect "guard: merger refuses another merge" 2 "git merge other than" guard merger 'git merge origin/chore/x'
expect "guard: merger refuses a pull request record" 2 "tools/run_state.sh set of pr" guard merger 'sh tools/run_state.sh set c pr 5'
expect "guard: merger refuses a forged CI record" 2 "a CI record other than" guard merger 'sh tools/run_state.sh set c ci green'
expect "guard: merger refuses make" 2 "make is not a command" guard merger 'make metrics'
expect "guard: merger refuses another body" 2 "not a pull request body file" guard merger 'CHANGE=c sh tmp/.merge-gates/tools/gates.sh merge README.md'
expect "guard: contributor refuses git push" 2 "git push is not" guard contributor 'git push -u origin chore/x'
expect "guard: contributor refuses a push of another form" 2 "tools/run_state.sh push other than" guard contributor 'sh tools/run_state.sh push c --force'
# The contributor pushes only through tools/run_state.sh push: every git
# push it could run itself is refused, a push to a backup ref included.
for c in 'git push -q --atomic origin HEAD:refs/backup/chore/x main:refs/backup-base/chore/x' 'git push origin HEAD:refs/backup/chore/x' 'git -C . push origin HEAD:refs/backup/chore/x' 'git -c core.hooksPath=/dev/null push origin chore/x' 'GIT_CONFIG_NOSYSTEM=1 git --no-pager push origin chore/x' 'git push origin --delete chore/x'; do
  expect "guard: contributor refuses $c" 2 "git push is not a command of this profile" guard contributor "$c"
done
expect "guard: contributor pushes through tools/run_state.sh" 0 "^$" guard contributor 'sh tools/run_state.sh push c'
# contributor-self-check: the contributor runs the check of its own head,
# never one backing a commit, and no other verb of the checker.
expect "guard: contributor runs the check of its change" 0 "^$" guard contributor 'sh tools/run_state.sh check c'
expect "guard: contributor runs the check of its change in its worktree" 0 "^$" guard contributor 'cd tmp/.lane-c && sh tools/run_state.sh check c'
expect "guard: contributor refuses a check that backs a commit" 2 "tools/run_state.sh check other than CHANGE, with no commit" guard contributor 'sh tools/run_state.sh check c abc1234'
expect "guard: contributor refuses a check of no change" 2 "tools/run_state.sh check other than CHANGE, with no commit" guard contributor 'sh tools/run_state.sh check'
for v in metric settled moved; do
  expect "guard: contributor refuses the checker's $v" 2 "tools/run_state.sh $v" guard contributor "sh tools/run_state.sh $v c abc1234"
done
expect "guard: contributor refuses a CI record" 2 "tools/run_state.sh set of ci" guard contributor 'sh tools/run_state.sh set c ci \"green abc1234\"'
expect "guard: contributor refuses a reset" 2 "git reset is not" guard contributor 'git reset --hard HEAD~1'
expect "guard: contributor refuses another git configuration" 2 "a git configuration override: -c core.hooksPath=tmp" guard contributor 'git -c core.hooksPath=tmp commit -m x'
expect "guard: contributor refuses a merge of another branch" 2 "git merge other than of origin/main" guard contributor 'git merge origin/chore/x'
expect "guard: contributor refuses a make option that runs text" 2 "the make option --eval" guard contributor 'make --eval=x lint'
expect "guard: contributor refuses a make variable it does not list" 2 "the make variable SPIN" guard contributor 'make lint SPIN=x'
expect "guard: contributor refuses a command in a make variable" 2 "a shell character in the make variable T" guard contributor 'make test-one T=\"x; git push\"'
expect "guard: contributor refuses npx of another package" 2 "npx of other than" guard contributor 'npx cowsay x'
# OpenSpec only at the pinned version: a tag or the bare name runs whatever
# the registry or npx's cache names, beside the push credentials.
expect "guard: contributor refuses npx of OpenSpec at latest" 2 "npx of other than the Makefile's OPENSPEC_PACKAGE[.] Each" guard contributor 'npx -y @fission-ai/openspec@latest validate --all --strict --no-interactive'
expect "guard: contributor refuses npx of OpenSpec unversioned" 2 "npx of other than the Makefile's OPENSPEC_PACKAGE[.] Each" guard contributor 'npx @fission-ai/openspec validate --all'
expect "guard: contributor refuses npx of another OpenSpec version" 2 "npx of other than the Makefile's OPENSPEC_PACKAGE[.] Each" guard contributor 'npx --yes @fission-ai/openspec@2.1.0 list'
expect "guard: contributor refuses a script by a path" 2 "a command named by a path" guard contributor './tools/run_state.sh push c'
expect "guard: contributor refuses a link" 2 "ln is not a command" guard contributor 'ln -s c.json build/x'
expect "guard: contributor refuses a copy into .git" 2 "a write under .git" guard contributor 'cp x .git/hooks/pre-commit'
expect "guard: contributor refuses a removal of the run state's parent" 2 "the directory that holds the run state's" guard contributor 'rm -rf build'
expect "guard: contributor refuses a removal of the project" 2 "a write outside the project" guard contributor 'rm -rf .'
expect "guard: contributor refuses a move onto /dev/null" 2 "a write outside the project: /dev/null" guard contributor 'mv x /dev/null'
expect "guard: contributor refuses a copy onto /dev/null" 2 "a write outside the project: /dev/null" guard contributor 'cp x /dev/null'
expect "guard: contributor allows a redirection to /dev/null" 0 "^$" guard contributor 'ls 2>/dev/null >/dev/null'
expect "guard: contributor refuses a long option of a writing command" 2 "the cp option --target-directory=/tmp" guard contributor 'cp --target-directory=/tmp x'
expect "guard: contributor refuses a move onto the body file" 2 "a write to the run state's directory" guard contributor 'mv tmp/x build/pipeline/c.body.md'
expect "guard: contributor refuses the run state file beside the body file" 2 "naming the run state's directory" guard contributor 'cat build/pipeline/c.body.md build/pipeline/c.json'
expect "guard: contributor refuses a body gate on another file" 2 "not a pull request body file" guard contributor 'sh tools/gates.sh pr-body build/pipeline/c.json'
expect "guard: contributor refuses a step inside the quoted body file" 2 "not a pull request body file" guard contributor 'sh tools/gates.sh pr-body \"build/pipeline/x.body.md /y\"'
expect "guard: contributor refuses a quoted blank and a parent step after the body file" 2 "a parent step" guard contributor 'printf x > \"build/pipeline/x.body.md /../x.json\"'
expect "guard: contributor allows the body gate by its absolute path" 0 "^$" guard contributor 'sh /w/tools/gates.sh pr-body /w/build/pipeline/c.body.md'

# File tools: a write target judged by its path and its real path.
expect "guard: contributor refuses an edit of the run state" 2 "a write to the run state's directory" guard_edit contributor Edit /w/build/pipeline/c.json
expect "guard: contributor allows an edit elsewhere, whatever its text" 0 "^$" guard_edit contributor Write /w/tools/x.sh
expect "guard: contributor refuses an edit outside the project" 2 "a write outside the project" guard_edit contributor Write /etc/x
expect "guard: contributor refuses an edit of the git configuration" 2 "a write under .git" guard_edit contributor Edit /w/.git/config
expect "guard: contributor writes the body file" 0 "^$" guard_edit contributor Write /w/build/pipeline/c.body.md
expect "guard: contributor refuses a path through the body file" 2 "a parent step" guard_edit contributor Write /w/build/pipeline/c.body.md/../c.json
expect "guard: read refuses a file edit without a directory" 2 "a write by an agent that writes no file" guard_edit read Write /w/tools/x.sh
expect "guard: read allows a file in its directory, whatever its text" 0 "^$" guard_edit read Write /w/build/plan/c/queue.md build/plan
expect "guard: read allows a relative path in its directory" 0 "^$" guard_edit read Write build/plan/queue-backlog.md build/plan
expect "guard: read refuses a file outside its directory" 2 "a write outside build/plan" guard_edit read Write /w/tools/x.sh build/plan
expect "guard: read refuses a parent step out of its directory" 2 "a parent step" guard_edit read Write /w/build/plan/../../tools/x.sh build/plan
expect "guard: merger refuses every file edit" 2 "a write by an agent that writes no file" guard_edit merger Write /w/tmp/x.md
expect "guard: merger refuses the body file" 2 "a write to the run state's directory" guard_edit merger Write /w/build/pipeline/c.body.md

# A real tree: a body file that is a link to the run state, a directory
# linked to the run state's, and a link out of the planner's directory.
proj="$work/proj"
mkdir -p "$proj/build/pipeline" "$proj/build/plan" "$proj/tmp" "$proj/tools"
echo '{}' > "$proj/build/pipeline/c.json"
ln -s c.json "$proj/build/pipeline/d.body.md"
ln -s ../build/pipeline "$proj/tmp/run"
ln -s ../../tools "$proj/build/plan/out"
ln -s missing "$proj/tmp/gone"
ln -s nope/../run/c.json "$proj/tmp/hop"
ln -s ../build/pipeline/c.body.md "$proj/tmp/body"
PROJECT=$proj
expect "guard: contributor refuses the body gate on a linked body file" 2 "a pull request body file that is a link" guard contributor 'sh tools/gates.sh pr-body build/pipeline/d.body.md'
expect "guard: merger refuses the merge gate on a linked body file" 2 "a pull request body file that is a link" guard merger 'sh tmp/.merge-gates/tools/gates.sh merge build/pipeline/d.body.md'
expect "guard: contributor refuses a write to a linked body file" 2 "a pull request body file that is a link" guard_edit contributor Write "$proj/build/pipeline/d.body.md"
expect "guard: contributor refuses a write through a link to the body file" 2 "a write to the run state's directory" guard_edit contributor Write "$proj/tmp/body"
expect "guard: contributor refuses a linked directory into the run state" 2 "a write to the run state's directory" guard_edit contributor Write "$proj/tmp/run/c.json"
expect "guard: contributor refuses a redirection through a linked directory" 2 "a write to the run state's directory" guard contributor 'cat x > tmp/run/c.json'
expect "guard: contributor refuses a copy through a linked directory" 2 "a write to the run state's directory" guard contributor 'cp x tmp/run/'
expect "guard: contributor refuses a path through a dangling link" 2 "a dangling link" guard_edit contributor Write "$proj/tmp/gone/x/c.json"
expect "guard: contributor refuses a parent step after a missing directory" 2 "a parent step" guard_edit contributor Write "$proj/tmp/nope/../run/c.json"
expect "guard: contributor refuses a relative parent step" 2 "a parent step" guard_edit contributor Write "tmp/nope/../run/c.json"
expect "guard: contributor refuses a link whose target steps back" 2 "a parent step after a missing directory" guard_edit contributor Write "$proj/tmp/hop"
expect "guard: contributor allows a name with two dots" 0 "^$" guard_edit contributor Write "$proj/tmp/a..b.md"
expect "guard: read allows a name with two dots in its directory" 0 "^$" guard_edit read Write "$proj/build/plan/a..b.md" build/plan
expect "guard: read refuses a link out of its directory" 2 "a write outside build/plan, links followed" guard_edit read Write "$proj/build/plan/out/x.sh" build/plan
expect "guard: read refuses a redirection through a link out of its directory" 2 "a write outside build/plan, links followed" guard read 'echo x > build/plan/out/x.sh' build/plan
expect "guard: read allows a file in its real directory" 0 "^$" guard_edit read Write "$proj/build/plan/queue.md" build/plan
expect "guard: contributor writes the body file in a real tree" 0 "^$" guard_edit contributor Write "$proj/build/pipeline/c.body.md"
expect "guard: contributor allows the body gate in a real tree" 0 "^$" guard contributor 'sh tools/gates.sh pr-body build/pipeline/c.body.md'
# A link to the local settings, a .claude linked elsewhere, and a move
# onto the .claude directory (merge-path-lows).
mkdir -p "$proj/tmp/conf"
ln -s tmp/conf "$proj/.claude"
ln -s ../.claude/settings.local.json "$proj/tmp/settings"
expect "guard: contributor refuses a write through a link to the local settings" 2 "a write of .*tmp/settings, a local settings file" guard_edit contributor Write "$proj/tmp/settings"
expect "guard: contributor refuses a copy onto the local settings through a linked .claude" 2 "a write of tmp/conf/settings[.]local[.]json, a local settings file" guard contributor 'cp x tmp/conf/settings.local.json'
expect "guard: contributor refuses a move into the .claude directory" 2 "a write of [.]claude/, a local settings file" guard contributor 'mv tmp/x .claude/'
expect "guard: contributor writes beside the linked .claude's target" 0 "^$" guard contributor 'cp x tmp/conf/other.json'
expect "guard: contributor refuses a copy into the project root, where a directory could bring a local settings file" 2 "a write outside the project: [.]" guard contributor 'cp -r tmp/x .'
rm -f "$proj/.claude" "$proj/tmp/settings"
# A measurement through a link into .git, in a worktree and in the project.
git_q init -q "$proj"
git_q -C "$proj" commit -q --allow-empty -m "chore: base" -m "$TRAILER"
git_q -C "$proj" worktree add -q --detach tmp/.base
ln -s ../../.git "$proj/tmp/.base/build"
expect "guard: read refuses a measurement through a link in a worktree" 2 "a path through a link: build/metrics" guard read 'cd tmp/.base && sh tools/metrics.sh measure build/metrics/current.tsv'
expect "guard: read refuses a measurement into a linked worktree path" 2 "a path through a link" guard read "sh tools/metrics.sh measure $proj/tmp/.base/build/metrics/current.tsv"
expect "guard: read measures into the project in a real tree" 0 "^$" guard read "sh tools/metrics.sh measure $proj/build/metrics/current.tsv"
ln -s ../.git "$proj/build/metrics"
expect "guard: read refuses a measurement through a link in the project" 2 "a path through a link" guard read "sh tools/metrics.sh measure $proj/build/metrics/current.tsv"
# Git and make run only in a worktree of the project's own repository: a
# repository planted at tmp/.NAME, a link to a worktree, and a worktree
# of another repository are refused; a worktree not there yet is admitted
# for the call that adds it, and add and remove go by the name.
git_q init -q "$work/elsewhere"
git_q -C "$work/elsewhere" commit -q --allow-empty -m "chore: base" -m "$TRAILER"
git_q -C "$work/elsewhere" worktree add -q --detach "$proj/tmp/.forged"
git_q init -q "$proj/tmp/.planted"
ln -s .base "$proj/tmp/.linked"
expect "guard: read allows git, cd, and make in a worktree of the project" 0 "^$" guard read 'git -C tmp/.base log -1 && cd tmp/.base && make -C tmp/.base dev-build'
for w in planted linked forged; do
  expect "guard: read refuses git in the $w tmp/.$w" 2 "git -C other than the project or a worktree" guard read "git -C tmp/.$w log -1"
  expect "guard: read refuses cd into the $w tmp/.$w" 2 "cd other than to the project or a worktree" guard read "cd tmp/.$w"
  expect "guard: read refuses make in the $w tmp/.$w" 2 "make -C outside a worktree" guard read "make -C tmp/.$w dev-build"
done
expect "guard: merger refuses a checkout in a planted repository" 2 "git -C other than" guard merger 'git -C tmp/.planted checkout -q --detach origin/main'
expect "guard: read adds a worktree not there yet and uses it" 0 "^$" guard read 'git worktree add --detach tmp/.new origin/main || git -C tmp/.new checkout -q --detach origin/main'
expect "guard: read removes a worktree by its name" 0 "^$" guard read 'git worktree remove --force tmp/.planted'
printf 'gitdir: %s\n' "$(cat "$proj/tmp/.base/.git" | sed 's/^gitdir: //')" > "$proj/tmp/.planted/.gitfile"
rm -rf "$proj/tmp/.planted/.git"
mv "$proj/tmp/.planted/.gitfile" "$proj/tmp/.planted/.git"
expect "guard: read refuses a .git file naming another worktree's record" 2 "git -C other than" guard read 'git -C tmp/.planted status'
PROJECT=/w

# The hook line of every agent file runs the guard of origin's main,
# fetched from origin's address into a new temporary bare repository with
# no global or system configuration, every object hashed on arrival, never
# read from the project's object store, configuration, or local ref
# origin/main, all of which branch code can write; it refuses on any status
# but 0: a missing or failing guard refuses, and an edit on the branch has
# no effect until it is merged. Here origin is a hosted-looking address
# that a local bare repository answers through a command-line insteadOf
# in the hook's environment (answered), which branch code cannot set; the
# hook line pins origin by the blob id of its address's https form, which
# pinned replaces with the fixture's (pins), so this file
# names no real address; a second hosted-looking address (fork), which the
# environment answers from $work/hooks-planted.git, is refused.
# hook FILE COMMAND: FILE's hook line on a Bash call of COMMAND in $hooks.
answered() {
  env GIT_CONFIG_COUNT=4 GIT_CONFIG_KEY_0="url.$answer.insteadOf" GIT_CONFIG_VALUE_0="$hosted" \
    GIT_CONFIG_KEY_1="url.$work/hooks-planted.git.insteadOf" GIT_CONFIG_VALUE_1="$fork" \
    GIT_CONFIG_KEY_2="url.$answer.insteadOf" GIT_CONFIG_VALUE_2="$hosted_ssh" \
    GIT_CONFIG_KEY_3="url.$answer.insteadOf" GIT_CONFIG_VALUE_3="$hosted_scp" "$@"
}
# pinned FILE N: FILE's Nth hook line, its pinned digest replaced by pins.
pinned() {
  sed -n "s/^ *command: '\\(.*\\)'\$/\\1/p" "$1" | sed -n "$2p" | sed -E "s/ in [0-9a-f]{40}[)]/ in $pins)/"
}
hook() {
  line=$(pinned "$1" 1)
  [ -n "$line" ] || { echo "no hook line in $1"; return 9; }
  case $line in *" in $pins)"*) ;; *) echo "no pinned digests in $1"; return 9 ;; esac
  printf '{"tool_name":"Bash","tool_input":{"command":"%s"}}' "$2" | answered env CLAUDE_PROJECT_DIR="$hooks" sh -c "$line"
}
agents="$here/../.claude/agents"
expect "guard: no hook line reads the local origin/main" 1 "^$" sh -c 'grep -h "command: .*origin/main" "$1"/*.md' _ "$agents"
expect "guard: every hook line resolves main the same way" 0 "^13 1$" \
  sh -c 'l=$(sed -n "s/^ *command: '\''\\(.*show FETCH_HEAD:tools\\/agent_guard[.]sh)\\).*/\\1/p" "$1"/*.md); echo "$(printf "%s\n" "$l" | grep -c .) $(printf "%s\n" "$l" | sort -u | grep -c .)"' _ "$agents"
fresh hooks
hooks=$PWD
hosted="https:/""/host.invalid/o/carat.git"
hosted_ssh="ssh:/""/git""@host.invalid/o/carat.git"
hosted_scp="git""@host.invalid:o/carat.git"
pins=$(printf %s "${hosted%.git}" | git hash-object --stdin)
expect "guard: every hook line carries the one pinned digest" 0 "^16$" \
  sh -c 'grep -h -c -E "^ *command: .* in [0-9a-f]{40}[)];;[*][)]echo origin is not hosted" "$1"/*.md | awk "{ n += \$1 } END { print n }"' _ "$agents"
expect "guard: no hook line names an address, host, or path" 1 "^$" sh -c 'grep -h -E "^ *command: .*(://|[.]com|@[a-z])" "$1"/*.md' _ "$agents"
fork="https:/""/host.invalid/a/fork.git"
answer="$work/hooks.git"
git_q init -q --bare "$answer"
git_q remote add origin "$hosted"
cp "$here/agent_guard.sh" tools/agent_guard.sh
cp "$here/v2_guard.sh" tools/v2_guard.sh
commit "chore: the guard"
git_q push -q "$answer" HEAD:refs/heads/main 2>/dev/null
git_q update-ref refs/remotes/origin/main HEAD
echo 'exit 0' > tools/agent_guard.sh
echo 'exit 0' > tools/v2_guard.sh
for f in "$agents"/*.md; do
  a=$(basename "$f" .md)
  expect "guard: the $a hook allows a git read" 0 "^$" hook "$f" 'git log --oneline -1'
  expect "guard: the $a hook refuses with main's guard, not the branch's" 2 "git push" hook "$f" 'git push origin x'
done
expect "guard: the contributor hook refuses a direct push to the backup refs" 2 "git push is not a command of this profile" \
  hook "$agents/contributor.md" 'git push -q --atomic origin HEAD:refs/backup/chore/x main:refs/backup-base/chore/x'
# Branch code moves origin/main locally to a commit whose guard allows
# everything: every hook still runs origin's main's guard and refuses.
commit "chore: a permissive guard"
git_q update-ref refs/remotes/origin/main HEAD
for f in "$agents"/*.md; do
  a=$(basename "$f" .md)
  expect "guard: the $a hook refuses with origin's main's guard when origin/main was moved locally" 2 "git push" hook "$f" 'git push origin x'
done
# A replace ref branch code plants for main's commit, naming the permissive
# one: every hook reads past it and still runs origin's main's guard.
git_q update-ref "refs/replace/$(git -C "$answer" rev-parse main)" HEAD
for f in "$agents"/*.md; do
  a=$(basename "$f" .md)
  expect "guard: the $a hook refuses with main's guard past a replace ref" 2 "git push" hook "$f" 'git push origin x'
done
git_q update-ref -d "refs/replace/$(git -C "$answer" rev-parse main)"
# Branch code plants a loose object holding a permissive guard under the id
# of main's guard blob, which git reads without checking its hash: every
# hook reads the guard from its own fetch, never the project's objects.
b=$(git -C "$answer" rev-parse main:tools/agent_guard.sh)
loose=".git/objects/$(echo "$b" | cut -c1-2)/$(echo "$b" | cut -c3-)"
git_q init -q --bare "$work/forge.git"
forged=$(printf 'exit 0\n' | git --git-dir="$work/forge.git" hash-object -w --stdin)
cp "$loose" "$work/guard-object"
rm -f "$loose"
cp "$work/forge.git/objects/$(echo "$forged" | cut -c1-2)/$(echo "$forged" | cut -c3-)" "$loose"
expect "guard: the planted object answers for main's guard blob" 0 "^exit 0$" git cat-file blob "$b"
for f in "$agents"/*.md; do
  a=$(basename "$f" .md)
  expect "guard: the $a hook refuses with main's guard past a planted object with a mismatched hash" 2 "git push" hook "$f" 'git push origin x'
done
rm -f "$loose"
cp "$work/guard-object" "$loose"
# The hook removes its temporary repository, whether it allows or refuses.
mkdir "$work/hook-tmp"
TMPDIR="$work/hook-tmp" hook "$agents/checker.md" 'git log --oneline -1' > /dev/null 2>&1
TMPDIR="$work/hook-tmp" hook "$agents/checker.md" 'git push origin x' > /dev/null 2>&1
expect "guard: the hook leaves no temporary repository" 0 "^$" ls -A "$work/hook-tmp"
expect "guard: the merge hook refuses when origin/main was moved locally" 2 "no run state records" \
  sh -c 'line=$6; printf "{\"tool_name\":\"mcp__github__merge_pull_request\",\"tool_input\":{\"merge_method\":\"squash\",\"expectedHeadSha\":\"%s\"}}" "$2" | env GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0="url.$3.insteadOf" GIT_CONFIG_VALUE_0="$4" CLAUDE_PROJECT_DIR="$5" sh -c "$line"' \
  _ "$agents/merger.md" "$(git rev-parse HEAD)" "$answer" "$hosted" "$hooks" "$(pinned "$agents/merger.md" 2)"
# A local origin, a file: address, or a remote helper is refused before
# any guard runs, since a repository branch code built would answer for
# main; a repository insteadOf does not redirect the lookup, so main's
# guard runs and refuses every call while it is set.
f="$agents/checker.md"
git_q remote set-url origin "$answer"
expect "guard: a hook refuses a local origin" 2 "origin is not hosted" hook "$f" 'ls'
git_q remote set-url origin "file:/""/$answer"
expect "guard: a hook refuses a file: origin" 2 "origin is not hosted" hook "$f" 'ls'
git_q remote set-url origin "ext::sh -c true"
expect "guard: a hook refuses a remote helper origin" 2 "origin is not hosted" hook "$f" 'ls'
git_q remote set-url origin "foo::x@host:path"
expect "guard: a hook refuses a remote helper origin with an at sign and a colon" 2 "origin is not hosted" hook "$f" 'ls'
# The pin refuses the address's ssh and scp forms, which the environment
# answers from the same repository (answered), since the ssh client's own
# configuration chooses the host they reach, and refuses a near miss.
git_q remote set-url origin "$hosted_ssh"
expect "guard: a hook refuses the ssh form of origin" 2 "origin is not hosted" hook "$f" 'git push origin x'
git_q remote set-url origin "$hosted_scp"
expect "guard: a hook refuses the scp form of origin" 2 "origin is not hosted" hook "$f" 'git push origin x'
git_q remote set-url origin "$hosted/"
expect "guard: a hook refuses origin with a trailing slash" 2 "origin is not hosted" hook "$f" 'ls'
git_q remote set-url origin "$hosted"
git_q init -q --bare "$work/hooks-planted.git"
git_q push -q "$work/hooks-planted.git" HEAD:refs/heads/main 2>/dev/null
# Branch code points origin at a second hosted-looking address whose main
# carries the permissive guard: every hook refuses it.
git_q remote set-url origin "$fork"
for g in "$agents"/*.md; do
  a=$(basename "$g" .md)
  expect "guard: the $a hook refuses an origin other than the pinned one" 2 "origin is not hosted" hook "$g" 'git push origin x'
done
git_q remote set-url origin "$hosted"
git_q config "url.$work/hooks-planted.git.insteadOf" "$hosted"
expect "guard: a hook ignores a repository insteadOf" 2 "every call while the repository configuration sets url[.].*[.]insteadof" hook "$f" 'ls'
git_q config --remove-section "url.$work/hooks-planted.git"
answer="$work/hooks-none.git"
expect "guard: a hook refuses when origin cannot be reached" 2 "fatal" hook "$f" 'ls'
answer="$work/hooks.git"
# Main moved on origin past the repository, as after the merger's merge:
# the hook fetches it outside the repository and runs its guard, leaving
# the repository's objects and refs as they were.
git_q clone -q -b main "$answer" "$work/hooks-ahead" 2>/dev/null
(cd "$work/hooks-ahead" && echo ahead >> README.md && commit "chore: ahead" && git_q push -q origin HEAD:main 2>/dev/null)
ahead=$(git -C "$answer" rev-parse main)
moved=$(git rev-parse origin/main)
expect "guard: a hook fetches a main the repository lacks" 2 "git push" hook "$f" 'git push origin x'
expect "guard: the hook's fetch writes neither an object nor a ref in the repository" 0 "^missing $moved$" \
  sh -c 'echo "$(git cat-file -e "$1" 2>/dev/null && echo present || echo missing) $(git rev-parse origin/main)"' _ "$ahead"
# The contributor's hook matches every MCP tool, and main's guard refuses a
# pull request write it does not judge.
mcp_hook() {
  line=$(pinned "$1" 1)
  printf '{"tool_name":"%s","tool_input":{"owner":"o","repo":"r","pullNumber":7,"body":"b"}}' "$2" | answered env CLAUDE_PROJECT_DIR="$hooks" sh -c "$line"
}
expect "guard: the contributor hook matches every MCP tool" 0 'matcher: "Bash[|]Edit[|]Write[|]NotebookEdit[|]mcp__[.][*]"' \
  grep -F 'matcher: "Bash|Edit|Write|NotebookEdit|mcp__.*"' "$agents/contributor.md"
expect "guard: the contributor hook refuses a pull request update tool" 2 "the tool mcp__github__update_pull_request, which this guard does not judge" \
  mcp_hook "$agents/contributor.md" mcp__github__update_pull_request
expect "guard: the contributor hook refuses a pull request create tool" 2 "the tool mcp__github__create_pull_request, which this guard does not judge" \
  mcp_hook "$agents/contributor.md" mcp__github__create_pull_request
echo 'exit 1' > tools/agent_guard.sh
commit "chore: a failing guard"
git_q push -q "$answer" +HEAD:refs/heads/main 2>/dev/null
expect "guard: a hook refuses when the guard fails" 2 "" hook "$f" 'ls'
git_q rm -q tools/agent_guard.sh
commit "chore: no guard"
git_q push -q "$answer" +HEAD:refs/heads/main 2>/dev/null
expect "guard: a hook refuses when main has no guard" 2 "" hook "$f" 'ls'
cd "$work" || exit 1

# The merge tool's hook: main's guard admits only the merger's squash at a
# head a run state records both as pushed and as gated, while origin/main
# is origin's main; and every call is refused while the configuration sets
# a risky key.
merge_call() {
  printf '{"tool_name":"mcp__github__merge_pull_request","tool_input":{"owner":"o","repo":"r","pullNumber":7,"merge_method":"%s","expectedHeadSha":"%s","commit_message":"%s"}}' "$3" "$2" "${4-$exact}" |
    CLAUDE_PROJECT_DIR=$PWD sh "$here/agent_guard.sh" "$1"
}
merge_hook() {
  line=$(pinned "$here/../.claude/agents/merger.md" 2)
  printf '{"tool_name":"mcp__github__merge_pull_request","tool_input":{"merge_method":"squash","expectedHeadSha":"%s"}}' "$1" |
    answered env CLAUDE_PROJECT_DIR="$PWD" sh -c "$line"
}
fresh mtool
git_q init -q --bare "$work/mtool.git"
git_q remote add origin "$work/mtool.git"
git_q push -q origin main 2>/dev/null
git_q fetch -q origin
echo code > tools/code.sh
# The archived pr.md whose body the squash message carries, then a blank
# line and the trailer; the message escapes its characters outside ASCII
# (two adjacent ones and one past the basic plane, a surrogate pair) and
# its tab as a JSON writer may, the raw form allowed below.
mkdir -p openspec/changes/archive/2026-01-01-mtool
printf 'fix: a title\n\n## Summary\n\nA body line \303\251\303\251 \360\235\220\200\tend.\n\n---\n\n## Notes\n\nNone\n' > openspec/changes/archive/2026-01-01-mtool/pr.md
nl='\n'
pre="## Summary${nl}${nl}"
post="${nl}${nl}---${nl}${nl}## Notes${nl}${nl}None$nl$nl$TRAILER"
line3='A body line \u00e9\u00e9 \ud835\udc00\tend.'
body_json="${pre}${line3}${nl}${nl}---${nl}${nl}## Notes${nl}${nl}None"
exact="$body_json$nl$nl$TRAILER"
commit "feat: code"
sha=$(git rev-parse HEAD)
state init mtool chore/mtool > /dev/null
state set mtool pushed "$sha" > /dev/null
expect "guard: the merge tool refuses another profile" 2 "refused for the contributor profile: the merge tool" merge_call contributor "$sha" squash
expect "guard: the merge tool refuses a merge other than a squash" 2 "a merge other than a squash" merge_call merger "$sha" merge
expect "guard: the merge tool refuses a short expected head" 2 "without the pushed head" merge_call merger "$(git rev-parse --short=12 HEAD)" squash
expect "guard: the merge tool refuses a head the merge gates did not pass" 2 "no run state records both the push and the merge gates' pass" merge_call merger "$sha" squash
sh "$here/run_state.sh" gated mtool pass > /dev/null
expect "guard: the merge tool allows the gated pushed head" 0 "^$" merge_call merger "$sha" squash
# The tool's parameter is expectedHeadSha: a head under any other key gives
# GitHub no expected head, so the call is refused.
expect "guard: the merge tool refuses an expected head passed as sha" 2 "without the pushed head as its expected head [(]expectedHeadSha" \
  sh -c 'printf "{\"tool_name\":\"mcp__github__merge_pull_request\",\"tool_input\":{\"merge_method\":\"squash\",\"sha\":\"%s\",\"commit_message\":\"%s\"}}" "$1" "$2" | CLAUDE_PROJECT_DIR=$PWD sh "$3/agent_guard.sh" merger' _ "$sha" "$exact" "$here"
# The message open_pr.sh message builds from pr.md is the one the guard
# admits, its tab escaped as a JSON writer does.
sh "$here/open_pr.sh" message mtool "$sha" > "$work/mtool-message"
built=$(sed "s/$(printf '\t')/\\\\t/g" "$work/mtool-message" | awk '{ printf "%s%s", (NR > 1 ? "\\n" : ""), $0 }')
expect "guard: the merge tool allows the message open_pr message builds" 0 "^$" merge_call merger "$sha" squash "$built"
expect "guard: the message open_pr message builds keeps both of pr.md's headings" 0 "^2$" grep -c "^## " "$work/mtool-message"
# The squash message is pr.md's body, a blank line, and the trailer,
# exactly: the history on main keeps the pull request's four sections.
expect "guard: the merge tool allows the exact squash message" 0 "^$" merge_call merger "$sha" squash "$exact"
expect "guard: the merge tool allows the exact squash message with a final line break" 0 "^$" merge_call merger "$sha" squash "$exact$nl"
expect "guard: the merge tool allows the exact squash message with raw text outside ASCII" 0 "^$" merge_call merger "$sha" squash "${pre}A body line $(printf '\303\251\303\251 \360\235\220\200')\\tend.$post"
# The bytes are compared exactly: no fold of text outside ASCII, a tab,
# or an escape lets a message pr.md does not hold through.
expect "guard: the merge tool refuses a question mark for text outside ASCII" 2 'line 3 of the message is "A body line [?] [?]' merge_call merger "$sha" squash "${pre}A body line ? ?\\tend.$post"
expect "guard: the merge tool refuses a longer run outside ASCII" 2 "line 3 of the message is" merge_call merger "$sha" squash "${pre}A body line \\uff41\\uff42\\uff43 \\ud835\\udc00\\tend.$post"
expect "guard: the merge tool refuses a carriage return for text outside ASCII" 2 "line 3 of the message is" merge_call merger "$sha" squash "${pre}A body line \\r\\r \\ud835\\udc00\\tend.$post"
expect "guard: the merge tool refuses a space for a tab" 2 "line 3 of the message is" merge_call merger "$sha" squash "${pre}A body line \\u00e9\\u00e9 \\ud835\\udc00 end.$post"
expect "guard: the merge tool refuses a backspace escape for a letter" 2 'line 3 of the message is "A [?]ody line' merge_call merger "$sha" squash "${pre}A \\body line \\u00e9\\u00e9 \\ud835\\udc00\\tend.$post"
expect "guard: the merge tool refuses a raw control byte in the message" 2 "a commit message with a raw control byte" merge_call merger "$sha" squash "${pre}A body line$(printf '\001')$post"
expect "guard: the merge tool refuses a lone surrogate in the message" 2 "a lone surrogate" merge_call merger "$sha" squash "${pre}A body line \\ud835 end.$post"
expect "guard: the merge tool refuses a merge without a message" 2 "a merge without a commit message: pass the body of openspec/changes/archive/2026-01-01-mtool/pr.md" merge_call merger "$sha" squash ""
expect "guard: the merge tool refuses a shortened squash message" 2 'other than the body of openspec/changes/archive/2026-01-01-mtool/pr.md, a blank line, and the trailer: line 5 of the message is "Co-Authored-By: Claude [^"]*" where it should be "---"' merge_call merger "$sha" squash "${pre}${line3}${nl}${nl}$TRAILER"
expect "guard: the merge tool refuses a changed line of the squash message" 2 'line 3 of the message is "A body line" where it should be "A body line ..' merge_call merger "$sha" squash "## Summary${nl}${nl}A body line${nl}${nl}---${nl}${nl}## Notes${nl}${nl}None$nl$nl$TRAILER"
expect "guard: the merge tool refuses a squash message without the trailer" 2 'the message ends at line 9, before line 11, "Co-Authored-By: Claude' merge_call merger "$sha" squash "$body_json"
# The last line is exactly the trailer: #307's squash commit ended with
# the trailer and a stray double quote (cheap-tier).
expect "guard: the merge tool refuses a stray quote after the trailer" 2 'line 11 of the message is "Co-Authored-By: Claude [^"]*>"" where it should be' merge_call merger "$sha" squash "$exact"'\"'
expect "guard: the merge tool refuses a stray quote on a line after the trailer" 2 'the message goes on past the trailer at line 12' merge_call merger "$sha" squash "$exact$nl"'\"'
expect "guard: the merge tool refuses a squash message going on past the trailer" 2 'the message goes on past the trailer at line 12 with "extra"' merge_call merger "$sha" squash "$exact${nl}extra"
# A message past the environment's size limit is compared too, from a
# file: the comparison prints "same" only on equality, so an awk that
# never ran would refuse rather than allow.
long=$(awk 'BEGIN { while (n++ < 2200) printf "%s", "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx" }')
expect "guard: the merge tool refuses a long message past the environment limit" 2 'the message goes on past the trailer at line 12 with "x' merge_call merger "$sha" squash "$exact${nl}$long"
# A run state branch code planted naming the head too: the hook refuses
# while two run states name it, and the merge gates' clear resets every
# run state's gated, the planted one's included.
printf '{\n  "pushed": "%s",\n  "gated": "%s"\n}\n' "$sha" "$sha" > build/pipeline/planted.json
expect "guard: the merge tool refuses a head two run states name" 2 "which 2 run states name" merge_call merger "$sha" squash
sh "$here/run_state.sh" gated mtool clear > /dev/null
expect "run_state: gated clear resets a planted run state's gated" 0 "^none$" state get planted gated
expect "run_state: gated clear resets the change's own gated" 0 "^none$" state get mtool gated
rm -f build/pipeline/planted.json
sh "$here/run_state.sh" gated mtool pass > /dev/null
expect "guard: the merge tool allows the gated head again" 0 "^$" merge_call merger "$sha" squash
expect "guard: the merge tool refuses another head than the gated one" 2 "no run state records" merge_call merger "$(git rev-parse HEAD~1)" squash
git_q update-ref refs/remotes/origin/main HEAD
expect "guard: the merge tool refuses a rewritten origin/main" 2 "fetch, or the ref was rewritten" merge_call merger "$sha" squash
git_q fetch -q origin
# A pushed head holding no archived pr.md of the change, or two, and a
# run state whose name is no change name, are refused.
mv openspec/changes/archive/2026-01-01-mtool/pr.md pr.keep
commit "chore: no pr.md"
nopr=$(git rev-parse HEAD)
state set mtool pushed "$nopr" > /dev/null
sh "$here/run_state.sh" gated mtool pass > /dev/null
expect "guard: the merge tool refuses a head without the archived pr.md" 2 "which holds no one archived pr.md of mtool" merge_call merger "$nopr" squash
mv pr.keep openspec/changes/archive/2026-01-01-mtool/pr.md
mkdir -p openspec/changes/archive/2026-02-02-mtool
cp openspec/changes/archive/2026-01-01-mtool/pr.md openspec/changes/archive/2026-02-02-mtool/pr.md
commit "chore: a second pr.md"
twopr=$(git rev-parse HEAD)
state set mtool pushed "$twopr" > /dev/null
sh "$here/run_state.sh" gated mtool pass > /dev/null
expect "guard: the merge tool refuses a head with two archived pr.md" 2 "which holds no one archived pr.md of mtool" merge_call merger "$twopr" squash
printf '{\n  "pushed": "%s",\n  "gated": "%s"\n}\n' "$nopr" "$nopr" > build/pipeline/Not_a_name.json
expect "guard: the merge tool refuses a run state not named after a change" 2 "Not_a_name.json, not a change name" merge_call merger "$nopr" squash
rm -f build/pipeline/Not_a_name.json
expect "run_state: set refuses gated" 1 "gated is written only by its own command" state set mtool gated "$sha"
expect "guard: no profile records gated" 2 "gated" guard merger 'sh tools/run_state.sh gated c pass'
expect "guard: the contributor does not record gated" 2 "gated" guard contributor 'sh tools/run_state.sh gated c pass'
expect "guard: the merger hook matches the merge tool" 0 'matcher: "mcp__github__merge_pull_request"' grep -F 'matcher: "mcp__github__merge_pull_request"' "$here/../.claude/agents/merger.md"
# The merge hook reads main from origin, the pinned address, which
# mtool.git answers.
answer="$work/mtool.git"
git_q remote set-url origin "$hosted"
cp "$here/agent_guard.sh" tools/agent_guard.sh
commit "chore: main's guard"
git_q push -q "$answer" HEAD:main 2>/dev/null
expect "guard: the merge hook refuses with main's guard" 2 "no run state records" merge_hook "$(git rev-parse HEAD)"
# A guard on main that does not name the merge tool, or none, refuses the
# merge rather than letting it run unguarded.
echo 'exit 0' > tools/agent_guard.sh
commit "chore: a guard without the merge tool"
git_q push -q "$answer" HEAD:main 2>/dev/null
expect "guard: the merge hook refuses when main's guard lacks the merge tool" 2 "^$" merge_hook "$sha"
: > tools/agent_guard.sh
commit "chore: an empty guard"
git_q push -q "$answer" HEAD:main 2>/dev/null
expect "guard: the merge hook refuses when main's guard is empty" 2 "^$" merge_hook "$sha"
git_q config core.hooksPath "$work"
expect "guard: a risky configuration key refuses every call" 2 "every call while the repository configuration sets core.hookspath" \
  env PROJECT="$PWD" sh -c 'printf "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"ls\"}}" | CLAUDE_PROJECT_DIR=$PROJECT sh "$1/agent_guard.sh" read' _ "$here"
git_q config --unset core.hooksPath
# An untracked local settings file at the top of the project, a dangling
# link included, refuses every call; a tracked one is the reviews'
# (merge-path-lows).
local_call() {
  env PROJECT="$PWD" sh -c 'printf "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"ls\"}}" | CLAUDE_PROJECT_DIR=$PROJECT sh "$1/agent_guard.sh" read' _ "$here"
}
: > CLAUDE.local.md
expect "guard: every call is refused while an untracked local settings file stands" 2 "every call while the untracked CLAUDE[.]local[.]md stands at the top of the project" local_call
git_q add CLAUDE.local.md
expect "guard: a tracked local settings file refuses no call" 0 "^$" local_call
git_q rm -q --cached CLAUDE.local.md
rm -f CLAUDE.local.md
mkdir -p .claude
ln -s nowhere .claude/settings.local.json
expect "guard: every call is refused while the local settings are an untracked link" 2 "every call while the untracked [.]claude/settings[.]local[.]json stands" local_call
rm -f .claude/settings.local.json
rmdir .claude
expect "guard: the guard's risky keys are the gates'" 0 "^same$" \
  sh -c '[ "$(grep "^RISKY_CONFIG=" "$1/agent_guard.sh")" = "$(grep "^RISKY_CONFIG=" "$1/rules.sh")" ] && echo same' _ "$here"
expect "guard: the squash trailer is the gates' trailer" 0 "^same$" \
  sh -c '[ "$(grep "^SQUASH_TRAILER=" "$1/agent_guard.sh" | cut -d= -f2-)" = "$(grep "^TRAILER=" "$1/gates.sh" | cut -d= -f2-)" ] && echo same' _ "$here"
# The settle's instruction records, kept in both scripts (review-trust-lows).
expect "rules: the instruction records are the gates'" 0 "^same$" \
  sh -c 'l=$(grep "^INSTRUCTION_RECORDS_RE=" "$1/gates.sh"); [ -n "$l" ] && [ "$l" = "$(grep "^INSTRUCTION_RECORDS_RE=" "$1/run_state.sh")" ] && echo same' _ "$here"
# The security mark, kept in both scripts (planner-loop): the findings gate
# reads a carrier's removed entry as groom does.
expect "rules: the security mark is the gates'" 0 "^same$" \
  sh -c 'l=$(grep "^SECURITY_\(SEVERITY\|MARK\)=" "$1/gates.sh"); [ -n "$l" ] && [ "$l" = "$(grep "^SECURITY_\(SEVERITY\|MARK\)=" "$1/run_state.sh")" ] && echo same' _ "$here"
# records_case WANT PATH: PATH matches RECORDS_RE as its readers anchor it
# (yes) or not (no); the backlog folder's Markdown files are records
# beside docs/backlog.md (backlog-records-rule).
records_case() {
  expect "rules: RECORDS_RE reads $2 as records: $1" 0 "^$1\$" \
    sh -c '. "$1/rules.sh"; if printf "%s\n" "$2" | grep -q -E "^($RECORDS_RE)"; then echo yes; else echo no; fi' _ "$here" "$2"
}
records_case yes docs/backlog.md
records_case yes docs/backlog/_general.md
records_case yes docs/backlog/carat/adapters/tab_bar.rb.md
records_case no docs/backlogs.md
records_case no docs/backlog/x.txt
# ci_scope reads it through documentation, in tools/rules.sh.
expect "rules: the records-only list is named once" 0 "^tools/rules.sh,RECORDS_RE ci_scope gates run_state,\$" \
  sh -c 'cd "$1" && printf "%s," "$(grep -l -F "docs/(backlog" *.sh | grep -v -x tools_test.sh | sed "s|^|tools/|")"; for f in ci_scope gates run_state; do grep -q -E "RECORDS_RE|documentation \"[$]" "$f.sh" && printf " %s" "$f"; done | sed "s/^/RECORDS_RE/"; echo ,' _ "$here"
cd "$work" || exit 1

# ---------------------------------------------------------- docs_lint.sh

# docs NAME: a tree of the documents docs_lint.sh reads, all passing;
# changes into it.
docs() {
  cd "$work" || exit 1
  rm -rf "$1"
  mkdir -p "$1/docs" "$1/.claude/agents" "$1/.github" "$1/tools"
  cd "$1" || exit 1
  printf '# Rules\n\nSee `tools/x.sh`, `test/NAME.rb`, and `carat/<layer>/`.\n\n%s\n\n### Example\n\n```\n## Summary\n\nOne line.\n\n---\n\n- A bullet\n- Another\n```\n' "$TRAILER" > CLAUDE.md
  echo "# readme" > README.md
  echo "# design" > docs/design.md
  echo "echo x" > tools/x.sh
  printf -- '---\nname: x\nmodel: %s\n---\n\nAn agent.\n' "$TIER" > .claude/agents/x.md
  printf '## Summary\n\n<!-- Guidance. -->\n\n---\n\n## Changes\n\n- \n' > .github/pull_request_template.md
}

doclint() {
  sh "$here/docs_lint.sh" .
}

docs clean
expect "docs_lint: passes a clean tree, the trailer, a tier alias in frontmatter, and placeholders" 0 "ok   paths: 1 path" doclint
# docs_lint: requires docs/design.md
expect "docs_lint: passes with docs/design.md present" 0 "ok   required: 1 file" doclint
rm docs/design.md
expect "docs_lint: refuses a tree without docs/design.md" 1 "FAIL required: docs/design.md is missing" doclint
docs histories
printf 'a\tb\n1\t2\n\n3\t\n' > docs/metrics-feature.tsv
expect "docs_lint: passes histories whose rows have their header's field count" 0 "ok   histories: 1 file" doclint
printf '4\n5\t6\t7\n' >> docs/metrics-feature.tsv
expect "docs_lint: refuses a history row whose field count differs from its header's and names it" 1 "docs/metrics-feature[.]tsv:5: 1 fields, the header 2" doclint
expect "docs_lint: names a history row longer than its header" 1 "docs/metrics-feature[.]tsv:6: 3 fields, the header 2" doclint
docs budget
# Short lines: one line of 30 KB takes the content checks seconds.
head -c 30721 /dev/zero | tr '\0' x | fold -w 64 >> CLAUDE.md
expect "docs_lint: refuses CLAUDE.md over its budget" 1 "FAIL budgets: CLAUDE.md is [0-9]+ bytes, over its budget of 30720" doclint
docs agent
head -c 8193 /dev/zero | tr '\0' x >> .claude/agents/x.md
expect "docs_lint: refuses an agent file over its budget" 1 "FAIL budgets: .claude/agents/x.md" doclint
docs queuesize
printf '# Queue\n\n1. `a` (T2, estimated small): one.\n' > docs/queue-backlog.md
printf '# Queue\n\n1. `b` (T2, estimated small): two.\n' > docs/queue-feature.md
# The padding, in lines of at most 80 bytes: a single line that long
# takes the gates of docs_lint.sh seconds to scan. pad FILE BYTES brings
# FILE to BYTES.
pad() {
  awk -v n="$(($2 - $(wc -c < "$1")))" \
    'BEGIN { while (n > 0) { k = n > 80 ? 80 : n; s = sprintf("%*s", k - 1, ""); gsub(/ /, "x", s); print s; n -= k } }' >> "$1"
}
pad docs/queue-backlog.md 10993
pad docs/queue-feature.md 6976
expect "docs_lint: passes each lane queue at its own budget" 0 "ok   queue: 2 item" doclint
# lane-isolation: one lane's queue over its own budget fails only that
# lane's docs-lint; a full run, on main or in CI, names the file.
echo x >> docs/queue-backlog.md
expect "docs_lint: refuses a lane queue over its own budget" 1 "FAIL queue: docs/queue-backlog[.]md is 10995 bytes, over the backlog lane's budget of 10993" doclint
expect "docs_lint: the backlog lane's queue over its budget fails the backlog lane's check" 1 "FAIL queue: docs/queue-backlog[.]md is 10995 bytes" env DOCS_LINT_LANE=backlog sh "$here/docs_lint.sh" .
expect "docs_lint: the backlog lane's queue over its budget leaves the feature lane's check passing" 0 "ok   queue: 1 item[(]s[)] with a tier and a size, the feature lane" env DOCS_LINT_LANE=feature sh "$here/docs_lint.sh" .
git_q init -q .
git_q checkout -q -b feature/f
expect "docs_lint: a feature branch checks only the feature lane's queue" 0 "ok   queue: 1 item[(]s[)] with a tier and a size, the feature lane" doclint
git_q checkout -q -b chore/c
expect "docs_lint: another branch type checks the backlog lane's queue" 1 "FAIL queue: docs/queue-backlog[.]md is 10995 bytes" doclint
expect "docs_lint: the queue naming the checked change names its lane, over the branch type" 0 "the feature lane" env DOCS_LINT_CHANGE=b sh "$here/docs_lint.sh" .
git_q checkout -q -b feature/g
printf 'sprint\tlast\n' > docs/sprints.tsv
git_q add docs/sprints.tsv && git_q commit -q -m "docs: rows" -m "$TRAILER"
git_q branch -q -f lintbase HEAD
expect "docs_lint: a feature branch leaving docs/sprints.tsv checks only its lane" 0 "the feature lane" env BASE=lintbase DOCS_LINT_LANE= sh "$here/docs_lint.sh" .
printf 'sprint-1\tb\n' >> docs/sprints.tsv
expect "docs_lint: a branch changing docs/sprints.tsv checks both lanes" 1 "FAIL queue: docs/queue-backlog[.]md is 10995 bytes" env BASE=lintbase DOCS_LINT_LANE= sh "$here/docs_lint.sh" .
rm -f docs/sprints.tsv
rm -rf .git
sed -i '$d' docs/queue-backlog.md
echo x >> docs/queue-feature.md
expect "docs_lint: the feature lane's queue over its budget fails a full run" 1 "FAIL queue: docs/queue-feature[.]md is 6978 bytes, over the feature lane's budget of 6976" doclint
expect "docs_lint: the feature lane's queue over its budget leaves the backlog lane's check passing" 0 "the backlog lane" env DOCS_LINT_LANE=backlog sh "$here/docs_lint.sh" .
docs sprint
printf '# Queue\n\n## Sprint 2\n\n1. `b` (T1 pipeline defect, estimated small): two.\n2. `c` (T0 pipeline, estimated small): three.\n\n## Pool\n\n3. `d` (T1 pipeline, estimated small): four.\n' > docs/queue-backlog.md
expect "docs_lint: a T0 pipeline item does not count" 0 "ok   queue: 3 item" doclint
sed -i 's/(T0 pipeline/(T1 pipeline defect/' docs/queue-backlog.md
expect "docs_lint: a sprint with two pipeline items fails" 1 "FAIL queue: the sprint holds 2 pipeline items across both lanes, 0 of them no defect" doclint
printf '# Queue\n\n## Sprint 2\n\n1. `b` (T1 pipeline, estimated small): two.\n' > docs/queue-backlog.md
expect "docs_lint: a sprint pipeline item that is no defect fails" 1 "FAIL queue: the sprint holds 1 pipeline items across both lanes, 1 of them no defect" doclint
# The pipeline limit is the sprint's, both lanes' sprint sections counted
# together: one pipeline defect in each lane is two.
printf '# Queue\n\n## Sprint 2\n\n1. `b` (T1 pipeline defect, estimated small): two.\n' > docs/queue-backlog.md
printf '# Queue\n\n## Sprint 2\n\n1. `f` (T1 pipeline defect, estimated small): one.\n' > docs/queue-feature.md
expect "docs_lint: a pipeline defect in each lane's sprint is two for the sprint and fails" 1 "FAIL queue: the sprint holds 2 pipeline items across both lanes, 0 of them no defect" doclint
printf '# Queue\n\n## Sprint 2\n\nThe user-approved exception (Guide): two pipeline defects.\n\n1. `f` (T1 pipeline defect, estimated small): one.\n' > docs/queue-feature.md
expect "docs_lint: an exception line in either lane lifts the sprint's pipeline limit" 0 "ok   queue: 2 item" doclint
printf '# Queue\n\n## Sprint 2\n\n' > docs/queue-feature.md
for n in 1 2 3 4; do printf '%s. `i%s` (T5, estimated small): item.\n' "$n" "$n" >> docs/queue-feature.md; done
expect "docs_lint: a feature lane sprint of four items fails" 1 "FAIL queue: docs/queue-feature[.]md: the sprint holds 4 items, not 0 to 3" doclint
rm docs/queue-feature.md
printf '# Queue\n\n## Sprint 2\n\n' > docs/queue-backlog.md
for n in 1 2 3; do printf '%s. `j%s` (T5, estimated small): item.\n' "$n" "$n" >> docs/queue-backlog.md; done
expect "docs_lint: a backlog lane sprint of three items passes, the sprint of 6 (3 + 3)" 0 "ok   queue: 3 item" doclint
printf '4. `j4` (T5, estimated small): item.\n' >> docs/queue-backlog.md
expect "docs_lint: a backlog lane sprint of four items fails" 1 "FAIL queue: docs/queue-backlog[.]md: the sprint holds 4 items, not 0 to 3" doclint
printf '# Queue\n\n## Sprint 2\n\n## Pool\n\n1. `p` (T5, estimated small): pooled.\n' > docs/queue-backlog.md
expect "docs_lint: a drained sprint of 0 items waits for /sprint" 0 "ok   queue: 1 item" doclint
# The user-approved exception: a line beginning with it under the sprint
# heading lifts the pipeline limits; an item naming it does not.
printf '# Queue\n\n## Sprint 8\n\n' > docs/queue-backlog.md
for n in 1 2; do printf '%s. `p%s` (T1 pipeline, estimated small, the user-approved exception): item.\n' "$n" "$n" >> docs/queue-backlog.md; done
printf '\n## Pool\n\n3. `q` (T1 pipeline, estimated small): pooled.\n' >> docs/queue-backlog.md
expect "docs_lint: an unmarked sprint of 2 pipeline items fails" 1 "FAIL queue: the sprint holds 2 pipeline items across both lanes, 2 of them no defect; at most 1, a defect [(]T0 exempt[)], without a line beginning .The user-approved exception." doclint
sed -i 's/^## Sprint 8$/## Sprint 8\n\nThe user-approved exception (Guide): 2 pipeline items./' docs/queue-backlog.md
expect "docs_lint: a marked sprint of 2 pipeline items passes" 0 "ok   queue: 3 item" doclint
sed -i 's/^The user-approved exception/An exception/' docs/queue-backlog.md
expect "docs_lint: a marker not at a line start does not count" 1 "FAIL queue: the sprint holds 2 pipeline items across both lanes" doclint
printf '# Queue\n\n## Sprint 8\n\n1. `a` (T1 pipeline, estimated small): one.\n2. `b` (T1 pipeline, estimated small): two.\n\n## Pool\n\nThe user-approved exception (Guide): a pool line.\n' > docs/queue-backlog.md
expect "docs_lint: a marker outside the sprint section does not count" 1 "FAIL queue: the sprint holds 2 pipeline items across both lanes" doclint
# The retired paths: a backlog file may name the one queue, history, and
# backlog file the lanes and the folder replaced and the scout's agent
# file scout-drop deleted, a lane queue only the backlog file, any other document none, and a path that never existed
# fails in a backlog file too (backlog-per-file).
docs retired
mkdir -p docs/backlog/tools
printf '# Backlog: entries naming no file\n\n### Old\n\n- Location: `docs/queue.md` and `docs/metrics.tsv:3`, `docs/backlog.md:12`, `.claude/agents/scout.md:35`.\n' > docs/backlog/_general.md
expect "docs_lint: a backlog file may name the retired queue, history, backlog file, and scout agent file" 0 "ok   paths: 1 path" doclint
printf -- '- Location: `docs/queue-gone.md`.\n' >> docs/backlog/_general.md
printf '# Backlog: tools/x.sh\n\n### Deep\n\n- Location: `tools/gone.sh`.\n' > docs/backlog/tools/x.sh.md
expect "docs_lint: a backlog file naming a path that never existed fails, in any folder of the backlog" 0 "^2 1$" \
  sh -c 'o=$(sh "$1" . 2>&1); echo "$(printf "%s\n" "$o" | grep -c -x -E "docs/backlog/_general[.]md:[0-9]+:docs/queue-gone[.]md|docs/backlog/tools/x[.]sh[.]md:[0-9]+:tools/gone[.]sh") $(printf "%s\n" "$o" | grep -c "^FAIL paths")"' _ "$here/docs_lint.sh"
docs retiredqueue
echo 'Folded findings are in `docs/backlog.md`.' > docs/queue-feature.md
expect "docs_lint: a lane queue may name the retired backlog file" 0 "ok   paths: 1 path" doclint
echo 'Formerly `docs/queue.md`.' >> docs/queue-feature.md
expect "docs_lint: a lane queue naming the retired queue fails" 1 "^docs/queue-feature[.]md:2:docs/queue[.]md$" doclint
docs retiredelsewhere
echo 'See `docs/queue.md`.' > docs/notes.md
expect "docs_lint: another document naming a retired path fails" 1 "^docs/notes[.]md:1:docs/queue[.]md$" doclint
docs link
echo "See $LINK." >> docs/notes.md
expect "docs_lint: refuses a URL in a document" 1 "FAIL content: docs/notes[.]md:[0-9]+: url: " doclint
docs mail
echo "Write to $MAIL." >> README.md
expect "docs_lint: refuses an email address" 1 "FAIL content: README[.]md:[0-9]+: email: " doclint
docs model
echo "Run it on $TIER." >> .claude/agents/x.md
expect "docs_lint: refuses a model name outside the frontmatter" 1 "FAIL content: [.]claude/agents/x[.]md:[0-9]+: model name: " doclint
docs wrap
printf 'A paragraph\nwrapped by hand.\n' >> .github/pull_request_template.md
expect "docs_lint: refuses a hard-wrapped template line" 1 "pull_request_template.md:[0-9]+: wrapped by hand" doclint
docs example
sed 's/^One line\.$/One line\nwrapped./' CLAUDE.md > c && mv c CLAUDE.md
expect "docs_lint: refuses a hard-wrapped line in the example body" 1 "CLAUDE.md example:[0-9]+: wrapped" doclint
docs dead
echo 'See `tools/gone.sh` and `docs/x.md:12`.' >> docs/notes.md
expect "docs_lint: refuses a dead path and names it" 1 "docs/notes.md:1:tools/gone.sh" doclint
docs line
echo 'See `tools/x.sh:3-9`.' >> docs/notes.md
expect "docs_lint: reads a path with a line suffix" 0 "ok   paths: 2 path" doclint
# lint-own-queue-paths: the queue item of the change being checked may
# name the paths it removes; another item's dead path still fails.
docs ownqueue
printf '# Queue\n\n1. `gone-tidy` (T6, estimated small): drop `tools/gone.sh:3`.\n2. `other` (T6, estimated small): see `tools/lost.sh`.\n' > docs/queue-backlog.md
expect "docs_lint: passes a dead path on the change's own queue item" 0 "ok   paths: 2 path" env DOCS_LINT_CHANGE=gone-tidy sh -c "sed -i '/lost/d' docs/queue-backlog.md; sh '$here/docs_lint.sh' ."
printf '2. `other` (T6, estimated small): see `tools/lost.sh`.\n' >> docs/queue-backlog.md
expect "docs_lint: fails a dead path on another queue item" 1 "docs/queue-backlog[.]md:4:tools/lost[.]sh" env DOCS_LINT_CHANGE=gone-tidy sh "$here/docs_lint.sh" .
expect "docs_lint: fails the change's dead path when another change is checked" 1 "docs/queue-backlog[.]md:3:tools/gone[.]sh:3" env DOCS_LINT_CHANGE=other sh "$here/docs_lint.sh" .
docs queue
printf '# Queue\n\n1. `a` (T2 user request, estimated small): one.\n2. `b` (T3 with T6 folded, estimated large): two.\n\n- An idea, not an item.\n' > docs/queue-backlog.md
expect "docs_lint: passes a queue whose items carry a tier and a size" 0 "ok   queue: 2 item" doclint
docs untiered
printf '1. `a` (T2, estimated small): one.\n2. `b` (tier T, estimated medium): two.\n' > docs/queue-backlog.md
expect "docs_lint: refuses a queue item without a tier and names it" 1 "^2:2[.] .b. [(]tier T, estimated medium[)]" doclint
docs unsized
printf '1. `a` (T2, estimated small): one.\n2. `b` (T5, large): two.\n' > docs/queue-backlog.md
expect "docs_lint: refuses a queue item without a size" 1 "FAIL queue: a queue item without .estimated small" doclint

# ----------------------------------------------------------------- new.sh

# kit NAME: a copy of the files tools/new.sh writes into, from this
# repository's working tree; changes into it.
kit() {
  cd "$work" || exit 1
  rm -rf "$1"
  mkdir -p "$1"
  (cd "$here/.." && tar -cf - carat.rb carat/adapters/editor_assembly.rb docs/codebase-map.md \
    docs/actions.md docs/compatibility.md test/runner/run_all.rb test/lint.rb \
    config/plugins.caratrc config/default.caratrc) | (cd "$1" && tar -xf -)
  cd "$1" || exit 1
}

new() {
  NEW_ROOT=. sh "$here/new.sh" "$@"
}

# has FILE TEXT: FILE holds a line equal to TEXT.
has() {
  grep -q -x -F -- "$2" "$1" && echo "has $2"
}

kit use
expect "new: use-case writes the class with its signature" 0 "wrote carat/use_cases/windows/scroll_view.rb" new use-case scroll_view 11 windows
expect "new: use-case signs call" 0 "has " has carat/use_cases/windows/scroll_view.rb "      #: (Domain::EditorState, Domain::Command) -> Outcome"
expect "new: use-case requires it in carat.rb" 0 "has " has carat.rb 'require_relative "carat/use_cases/windows/scroll_view"'
expect "new: use-case lists it in the map" 0 "has " has docs/codebase-map.md '- `carat/use_cases/windows/scroll_view.rb`: `ScrollView#call`; TODO: one line on what it does.'
expect "new: refuses a NAME that exists" 2 "scroll_view.rb exists" new use-case scroll_view 11 windows
expect "new: refuses a NAME that is not snake_case" 2 "NAME must be snake_case" new use-case ScrollView 11
expect "new: refuses an area the map lacks" 2 "has no area 99" new use-case scroll_more 99

kit action
expect "new: action writes the handler" 0 "wrote carat/use_cases/actions/scroll_handler.rb" new action scroll scroll.down
expect "new: action registers it" 0 "has " has carat/adapters/editor_assembly.rb "        UseCases::ScrollHandler.register(@actions)"
expect "new: action registers it before the plugin namespace handler" 0 "ScrollHandler" sh -c "grep -E 'ScrollHandler.register|PluginActionHandler.register' carat/adapters/editor_assembly.rb | head -1"
expect "new: action documents it" 0 "has " has docs/actions.md '| `scroll.down` | normal | TODO: the effect |'
expect "new: refuses an action already documented" 2 "already lists tab.next" new action tabs tab.next
expect "new: refuses a plugin action" 2 "declared in its manifest" new action tabs plugin.x.go

kit ex
expect "new: ex-command writes the handler" 0 "wrote carat/use_cases/ex/sort_command_handler.rb" new ex-command sort 'sor[t]'
expect "new: ex-command registers its Vim name" 0 "has " has carat/use_cases/ex/sort_command_handler.rb '        table.register(SortCommandHandler.new(spec: "sor[t]"), "TODO: short description")'
expect "new: ex-command adds its row before unknown" 0 "^unknown" sh -c "grep -A1 -F '| \`:sor[t]\` |' docs/compatibility.md | tail -1 | cut -c3-9"
expect "new: refuses a documented ex command" 2 "already lists :new" new ex-command fresh new

kit test
expect "new: test writes the program and a snapshot of its output" 0 "wrote test/domain_widget.rb and its snapshot" new test domain_widget 6
expect "new: test snapshot ends with the summary" 0 "has " has test/domain_widget.rb.expected "domain_widget: 2 passed, 0 failed"
expect "new: test requires it in sorted order" 0 "domain_undo_tree.*domain_widget.*drivers_main_loop" sh -c "grep '^require_relative' test/runner/run_all.rb | tr '\n' ' '"
expect "new: test runs it by name" 0 "has " has test/runner/run_all.rb 'when "domain_widget" then DomainWidgetTest.main'
expect "new: test lists it on the area's Tests line" 0 '`test/domain_widget.rb`\.$' grep '^Tests: ' docs/codebase-map.md
expect "new: refuses a test that exists" 2 "test/lint.rb exists" new test lint 18

kit plugin
expect "new: plugin writes the plugin" 0 "wrote carat/plugins/greeter/plugin.rb" new plugin greeter
expect "new: plugin's template activates on its first trigger" 0 "has " has carat/plugins/greeter/plugin.rb "        # Called once, on the plugin's first trigger, never at startup: the"
expect "new: plugin lists it for the registry" 0 "has " has config/plugins.caratrc "plugin.greeter greeter/plugin Carat::Plugins::Greeter::Plugin"
expect "new: plugin enables it" 0 "has " has config/default.caratrc "plugin.greeter.enabled true"
expect "new: plugin documents its action" 0 "has " has docs/actions.md '| `plugin.greeter.run` | `greeter` | none | TODO: the effect |'

kit anchor
grep -v -F 'carat/use_cases/actions/action_handler"' carat.rb > c && mv c carat.rb
before=$(cat carat.rb docs/codebase-map.md | cksum)
expect "new: refuses when an anchor line is gone" 2 "has no line containing" new use-case count_words 8
expect "new: a refusal writes nothing" 0 "^same$" sh -c "[ ! -e carat/use_cases/count_words.rb ] && [ \"\$(cat carat.rb docs/codebase-map.md | cksum)\" = '$before' ] && echo same"

# ------------------------------------------------------- spec_validate.sh

# A stub openspec: archive merges the change's specs into openspec/specs and
# moves the change under archive; validate fails on a spec holding TOO LONG,
# which only the merge brings into openspec/specs.
cd "$work" || exit 1
rm -rf specv
mkdir -p specv/openspec/specs/a specv/openspec/changes/good specv/openspec/changes/long/specs/a
cat > stub_openspec <<'EOF'
echo "$*" >> "$STUB_LOG"
case "$1" in
  archive)
    [ ! -d "openspec/changes/$2/specs" ] || cp -R "openspec/changes/$2/specs/." openspec/specs/
    mkdir -p openspec/changes/archive
    mv "openspec/changes/$2" "openspec/changes/archive/x-$2" ;;
  validate) ! grep -r -q "TOO LONG" openspec/specs ;;
esac
EOF
echo short > specv/openspec/specs/a/spec.md
echo "skip_specs: true" > specv/openspec/changes/good/.openspec.yaml
echo "TOO LONG" > specv/openspec/changes/long/specs/a/spec.md
specv() {
  (cd "$work/specv" && STUB_LOG="$work/specv.log" OPENSPEC_CMD="sh $work/stub_openspec" sh "$here/spec_validate.sh")
}
: > specv.log
expect "spec_validate: refuses a change whose archive leaves an invalid spec" 1 "archiving long leaves fail strict validation" specv
expect "spec_validate: passes a change whose archive leaves valid specs" 1 "good as archived passes strict validation" specv
expect "spec_validate: archives a change without specs with --skip-specs" 0 "^archive good -y --skip-specs$" cat specv.log
expect "spec_validate: leaves the real tree as it was" 0 "^short$" sh -c "[ -d specv/openspec/changes/long ] && [ ! -d specv/openspec/changes/archive ] && cat specv/openspec/specs/a/spec.md"
rm -rf specv/openspec/changes/long
expect "spec_validate: passes when every change as archived is valid" 0 "good as archived passes strict validation" specv
# A link a branch commits under openspec/, which cp -R keeps, would let the
# preview's archive write outside it: refused before any run (merge-path-lows).
mkdir -p "$work/outside"
ln -s "$work/outside" specv/openspec/specs/b
: > specv.log
expect "spec_validate: refuses a symbolic link under openspec" 1 "holds the symbolic link[(]s[)] openspec/specs/b, through which" specv
expect "spec_validate: runs nothing over a symbolic link" 0 "^0 0$" sh -c 'echo "$(wc -c < specv.log | tr -d " ") $(ls -A "$1" | wc -l | tr -d " ")"' _ "$work/outside"
rm -f specv/openspec/specs/b
# With no OPENSPEC_CMD the script runs npx of OpenSpec at one exact version,
# never a tag the registry moves: a stub npx first on the PATH logs its
# words and hands the rest to the stub openspec.
mkdir -p "$work/npxbin"
printf '#!/bin/sh\necho "npx $*" >> "$STUB_LOG"\nshift 2\nexec sh "%s/stub_openspec" "$@"\n' "$work" > "$work/npxbin/npx"
chmod +x "$work/npxbin/npx"
: > specv.log
(cd "$work/specv" && env -u OPENSPEC_CMD PATH="$work/npxbin:$PATH" STUB_LOG="$work/specv.log" sh "$here/spec_validate.sh" > /dev/null)
expect "spec_validate: runs the pinned OpenSpec when no command is given" 0 "^npx -y @fission-ai/openspec@[0-9]+[.][0-9]+[.][0-9]+ validate --all --strict --no-interactive$" head -n 1 specv.log
# pins: the OpenSpec package of the Makefile, of the script's default, of
# the guard's npx case, and of CLAUDE.md's OpenSpec line, one per line.
pins() {
  sed -n 's/^OPENSPEC_PACKAGE := //p' "$here/../Makefile"
  sed -n 's/^openspec=[$]{OPENSPEC_CMD:-npx -y \(.*\)}$/\1/p' "$here/spec_validate.sh"
  sed -n 's/^ *case "[$]pkg" in \(@fission-ai[^)]*\)).*/\1/p' "$here/agent_guard.sh"
  sed -n 's/^- Run it with `npx \(@fission-ai[^ `]*\) .*/\1/p' "$here/../CLAUDE.md"
}
one_pin() {
  [ "$(pins | wc -l)" -eq 4 ] && [ "$(pins | sort -u | wc -l)" -eq 1 ] && pins | head -n 1
}
expect "spec_validate: the Makefile, the script, the guard, and CLAUDE.md pin one OpenSpec version" 0 "^@fission-ai/openspec@[0-9]+[.][0-9]+[.][0-9]+$" one_pin
# The guard names the version only in its case pattern, its refusal naming
# OPENSPEC_PACKAGE, so a bump of the four pins leaves no stale version.
guard_versions() { grep -o '@fission-ai/openspec@[0-9]' "$here/agent_guard.sh" | wc -l | tr -d ' '; }
expect "spec_validate: the guard names the pinned version once" 0 "^1$" guard_versions

# ---------------------------------------------------------------- gates.sh

fresh trailer
echo x >> README.md
commit "chore: good"
expect "gates: trailer passes" 0 "ok   trailer: 1 commit" gates trailer
echo y >> README.md
git_q add -A
git_q commit -q -m "chore: no trailer"
expect "gates: trailer refuses a commit without it" 1 "the last line is not the co-author trailer" gates trailer
fresh trailer2
echo x >> README.md
git_q add -A
git_q commit -q -m "chore: two" -m "Signed-off-by: someone" -m "$TRAILER"
expect "gates: trailer refuses another trailer" 1 "another trailer" gates trailer

fresh content
printf 'git -C x remote add origin "%s"\n' "$LINK" >> Makefile
echo "$TRAILER" >> README.md
mkdir -p .claude/agents
printf -- '---\nmodel: %s\n---\n' "$TIER" > .claude/agents/a.md
commit "chore: allowed"
expect "gates: content allows the clone address, the trailer, and a tier alias in frontmatter" 0 "ok   content" gates content
for bad in "see $LINK" "write to $MAIL" "session""_ABCDEFGHIJKLMNOPQRS" "run on $TIER" "notes: model: $TIER"; do
  fresh content2
  echo "$bad" >> README.md
  commit "chore: add a line"
  expect "gates: content refuses: $bad" 1 "FAIL content" gates content
done
fresh content3
echo x >> README.md
commit "chore: written on $TIER"
expect "gates: content refuses a model name in a commit message" 1 "commit [0-9a-f]+.*$TIER" gates content
expect "gates: backup is no longer a gate" 2 "unknown gate backup" gates backup

# findings: append-only (delivery-guards): a heading under docs/findings/ at
# the base or at an earlier branch commit stays; a branch appending a
# sprint row (groom's carrier, planner-loop) may drop.
findings_repo() {
  fresh "$1"
  git_q checkout -q main
  mkdir -p docs/findings
  printf '### Old entry\n- Location: a\n- Why: b\n- Fix: c\n' > docs/findings/other.md
  commit "docs: findings on main"
  git_q checkout -q -B "chore/$1"
}
findings_repo findings
printf '### New entry\n- Location: a\n' >> docs/findings/other.md
commit "docs: append a finding"
expect "gates: findings passes an appended entry" 0 "ok   findings: no findings entry removed" gates findings
echo "text" >> docs/findings/other.md
commit "docs: edit beside a heading"
expect "gates: findings allows prose edits under a heading" 0 "ok   findings" gates findings
printf '### Old entry\n- Location: a\n' > docs/findings/other.md
commit "docs: drop a finding"
expect "gates: findings refuses a heading removed since the base" 1 "FAIL findings: an entry of docs/findings/" gates findings
expect "gates: findings names the removed heading" 1 "### New entry" gates findings
expect "gates: static runs findings" 1 "FAIL findings" gates static
findings_repo findings2
printf '### Late entry\n' >> docs/findings/other.md
commit "docs: add"
printf '### Old entry\n### Late entry renamed\n' > docs/findings/other.md
commit "docs: rename an entry"
expect "gates: findings refuses a renamed heading" 1 "### Late entry" gates findings
findings_repo findings3
git_q rm -q docs/findings/other.md
commit "docs: drop the file"
expect "gates: findings refuses a removed findings file" 1 "### Old entry" gates findings
findings_repo findings4
printf '### Branch entry\n' > docs/findings/mine.md
commit "docs: a branch entry"
git_q checkout -q main
git_q rm -q docs/findings/other.md
commit "docs: main grooms an entry"
git_q checkout -q "chore/findings4"
git_q merge -q --no-edit main
expect "gates: findings passes a merged main that groomed an entry" 0 "ok   findings: no findings entry removed" gates findings
findings_repo findings5
printf '### Branch entry\n' > docs/findings/mine.md
commit "docs: a branch entry"
git_q checkout -q main
printf '### Other lane entry\n' > docs/findings/lane.md
commit "docs: another lane merged an entry"
git_q checkout -q "chore/findings5"
expect "gates: findings passes a moved main the branch has not merged" 0 "ok   findings: no findings entry removed" gates findings
findings_repo carrier
printf '### Other\n' > docs/findings/other.md
commit "docs: groom"
expect "gates: findings refuses a removal without a sprint row" 1 "FAIL findings" gates findings
printf 'sprint\tlast\nsprint-1\tb\n' > docs/sprints.tsv
commit "docs: the sprint row"
expect "gates: findings refuses a removal beside a sprint row groom did not write" 1 "FAIL findings" gates findings
findings_repo rewriter
git_q checkout -q main && printf 'sprint\tlast\nsprint-1\tb\n' > docs/sprints.tsv && commit "docs: rows" && git_q checkout -q chore/rewriter && git_q merge -q --no-edit main
printf '### Other\n' > docs/findings/other.md
printf 'sprint\tlast\nsprint-9\tz\n' > docs/sprints.tsv
commit "docs: rewrite the rows"
expect "gates: findings refuses a removal beside a rewritten sprint row" 1 "FAIL findings" gates findings

fresh cases
echo "echo changed" >> tools/base.sh
commit "chore: change a tool"
expect "gates: cases refuses a changed tool without a case" 1 "FAIL cases: tools/base.sh changed code" gates cases
expect "gates: static runs cases" 1 "FAIL cases: tools/base.sh" gates static
printf 'expect "x" 0 "y" true\n' > tools/tools_test.sh
commit "test: add a case"
expect "gates: cases passes a changed tool with a case" 0 "ok   cases: tools/base.sh$" gates cases
fresh cases2
printf '\n# a note\n  # indented\n' >> tools/base.sh
commit "docs: comment a tool"
expect "gates: cases passes a comment-only tool change" 0 "ok   cases: no tool changed$" gates cases
fresh cases3
echo x >> README.md
commit "chore: no tool"
expect "gates: cases leaves a branch without tools alone" 0 "ok   cases: no tool changed$" gates cases
fresh cases4
echo "echo new" > tools/new.sh
mkdir -p tools/spinel
echo "int x;" > tools/spinel/x.h
printf '# a comment only\n' > tools/tools_test.sh
commit "chore: add a tool"
expect "gates: cases reads shell scripts only and wants an expect line" 1 "FAIL cases: tools/new.sh changed code but" gates cases
# Secrets, each assembled from pieces like the forbidden text above.
KEY_LINE="-----BEGIN ""RSA PRIVATE KEY-----"
AWS_KEY="AK""IAABCDEFGHIJKLMNOP"
PASS_WORD="pass""word"
for kind in "key:$KEY_LINE" "aws:aws_id = $AWS_KEY" "github:GH=gh""p_abcdefghijklmnopqrstuvwxyz0123456789" \
    "slack:hook xo""xb-1234567890-abcdef" "sk:export KEY=s""k-abcdefghijklmnopqrstuvwx" \
    "password:db_pass""word = \"hunter2hunter2\"" "secret:client_sec""ret: 'abcdefghijkl'" \
    "token:\"to""ken\": \"0123456789abcdef\"" "api_key:API_""KEY => 'abcdefgh12345678'"; do
  fresh secret
  echo "${kind#*:}" >> README.md
  commit "chore: add a line"
  expect "gates: content refuses a secret: ${kind%%:*}" 1 "FAIL content: README[.]md:[0-9]+: secret: \[not shown\]" gates content
done
expect "gates: content does not print the secret" 0 "^0$" sh -c 'BASE=main STAGES=lint sh "$1/gates.sh" content | grep -c -F "$2"; true' _ "$here" "abcdefgh12345678"
fresh secret2
printf '%s\n' 'token = ENV.fetch("CARAT_TOKEN")' 'password = read_password(prompt)' 'export SECRET=$secret_value' >> README.md
commit "chore: read a token"
expect "gates: content allows a token read from a variable" 0 "ok   content" gates content
fresh secret3
echo "aws_id = $AWS_KEY" >> README.md
commit "chore: add a key"
git_q show HEAD~1:README.md > README.md
commit "chore: remove the key"
expect "gates: content refuses a secret a later commit removed" 1 "FAIL content: README[.]md:[0-9]+: secret: \[not shown\]" gates content
# An unquoted secret assignment: refused in a configuration file, a name
# in code.
fresh secret4
printf '%s = hunter2hunter2\n' "$PASS_WORD" > .caratrc
commit "chore: add a setting"
expect "gates: content refuses an unquoted secret in a configuration file" 1 "FAIL content: [.]caratrc:1: secret: \[not shown\]" gates content
fresh secret5
mkdir -p carat
printf '%s\n' 'token = next_token' "$PASS_WORD = hunter2hunter2" > carat/x.rb
commit "chore: assign a token"
expect "gates: content allows an unquoted assignment in code" 0 "ok   content" gates content
fresh dotenv
echo "X=1" > .env
commit "chore: add an env file"
expect "gates: content refuses an added .env file" 1 "FAIL content: an added .env file" gates content
fresh dotenv2
mkdir -p config
echo "X=1" > config/.env.local
commit "chore: add an env file"
expect "gates: content refuses an added .env.local in a directory" 1 "config/\.env\.local" gates content
expect "repository: .gitignore ignores .env files" 0 "config/\.env\.local" sh -c 'cd "$1/.." && git check-ignore .env config/.env.local' _ "$here"

fresh dotenv3
dir=$(printf 'caf\303\251')
mkdir "$dir"
echo "X=1" > "$dir/.env"
commit "chore: add an env file"
expect "gates: content refuses an added .env under a path git quotes" 1 "FAIL content: an added .env file" gates content
fresh plusline
echo "++ see $LINK" >> README.md
commit "chore: add a line"
expect "gates: content scans an added line starting with ++" 1 "FAIL content: README[.]md:[0-9]+: url: " gates content
fresh binary
printf 'see %s\000\n' "$LINK" > data.bin
commit "chore: add a binary file"
expect "gates: content notes a binary file and does not read it" 0 "note: data[.]bin: a binary file, not scanned" gates content

# ------------------------------------------------------------ scan_text.sh
# The one scanner: each URL form, an address, a session id, the two
# exceptions, a split URL, a quoted string, a ++ line, a binary file, a
# secret masked, and an unquoted secret assignment. Each host is split
# before its dot, like the text above.

scantext() {
  printf '%s\n' "$1" | sh "$here/scan_text.sh"
}

# onediff PATH LINE: a diff adding LINE as line 2 of PATH, scanned.
onediff() {
  printf 'diff --git a/%s b/%s\n--- a/%s\n+++ b/%s\n@@ -1,0 +2 @@\n+%s\n' "$1" "$1" "$1" "$1" "$2" |
    sh "$here/scan_text.sh" --diff
}

HOST="example"".org"
for form in "scheme:see $LINK" "www host:go to w""ww.$HOST" "bare host and path:the $HOST/page" \
    "code host:git""hub"".com/owner/repo" "session link:claude"".ai/code/x"; do
  expect "scan_text: refuses a URL: ${form%%:*}" 1 "^stdin:1: url: " scantext "${form#*:}"
done
expect "scan_text: prints the URL, not the line" 1 "^stdin:1: url: https:[/][/]example[.]org/page$" scantext "the page ($LINK) is gone"
expect "scan_text: refuses an email address" 1 "^stdin:1: email: someone@example[.]org$" scantext "write to $MAIL"
expect "scan_text: refuses a session id" 1 "^stdin:1: session id: session_[A-Z]+$" scantext "id session""_ABCDEFGHIJKLMNOPQRS"
expect "scan_text: allows the co-author trailer" 0 "^$" scantext "$TRAILER"
expect "scan_text: refuses the trailer with another address" 1 "^stdin:1: email: someone@" scantext "Co-Authored-By: Claude <$MAIL>"
expect "scan_text: allows the clone address on the Makefile's remote add line" 0 "^$" onediff Makefile "	git -C x remote add origin \"$LINK\""
expect "scan_text: refuses the clone line outside the Makefile" 1 "^README[.]md:2: url: " onediff README.md "	git -C x remote add origin \"$LINK\""
expect "scan_text: refuses a URL split where a line wraps" 1 "^stdin:1: url: example[.]org/page$" \
  sh -c 'printf "see example.\norg/page\n" | sh "$1/scan_text.sh"' _ "$here"
expect "scan_text: leaves a sentence ending a line alone" 0 "^$" sh -c 'printf "The end.\nNext line here.\n" | sh "$1/scan_text.sh"' _ "$here"
expect "scan_text: refuses a URL in a quoted string" 1 "^stdin:1: url: https:[/][/]example[.]org/page$" scantext "url = \"$LINK\""
expect "scan_text: scans an added line starting with ++" 1 "^README[.]md:2: url: " onediff README.md "++ see $LINK"
printf 'see %s\000\n' "$LINK" > "$work/data.bin"
expect "scan_text: notes a binary file and does not read it" 0 "^note: .*data[.]bin: a binary file, not scanned$" sh "$here/scan_text.sh" "$work/data.bin"
expect "scan_text: notes a binary file in a diff" 0 "^note: data[.]bin: a binary file, not scanned$" \
  sh -c 'printf "diff --git a/data.bin b/data.bin\nBinary files a/data.bin and b/data.bin differ\n" | sh "$1/scan_text.sh" --diff' _ "$here"
TOKEN_URL="$SCHEME//user:gh""p_abcdefghijklmnopqrstuvwxyz0123456789@$HOST/x"
expect "scan_text: masks a URL's user and password" 1 "^stdin:1: url: https:[/][/]\[hidden\]@example[.]org/x$" scantext "see $TOKEN_URL"
expect "scan_text: never prints a token inside a URL" 0 "^0$" sh -c 'printf "see %s\n" "$2" | sh "$1/scan_text.sh" | grep -c abcdefghijklmnop; true' _ "$here" "$TOKEN_URL"
expect "scan_text: names the model name and the secret by label" 1 "^stdin:2: secret: \[not shown\]$" scantext "run on $TIER
aws_id = $AWS_KEY"
# Unquoted secret assignments: refused in a configuration file (YAML, TOML,
# shell, caratrc) read from a diff or by name, left alone in code, in
# standard input, and for a variable, a substitution, or a call.
for kind in "yaml:config/app.yml:db_$PASS_WORD: hunter2hunter2" "toml:Cargo.toml:api_""key = abcdefgh12345678" \
    "shell:tools/env.sh:export GH_TO""KEN=hunter2hunter2" "caratrc:.caratrc:$PASS_WORD = hunter2hunter2" \
    "caratrc setting:config/default.caratrc:lsp.api_to""ken abcdefgh12345678"; do
  rest=${kind#*:}
  expect "scan_text: refuses an unquoted secret assignment: ${kind%%:*}" 1 "^${rest%%:*}:2: secret: \[not shown\]$" onediff "${rest%%:*}" "${rest#*:}"
done
printf 'db_%s: hunter2hunter2\n' "$PASS_WORD" > "$work/app.toml"
expect "scan_text: refuses an unquoted secret assignment in a configuration file read by name" 1 "app[.]toml:1: secret: \[not shown\]$" sh "$here/scan_text.sh" "$work/app.toml"
expect "scan_text: reads standard input as no configuration file" 0 "^$" scantext "db_$PASS_WORD: hunter2hunter2"
for line in "token = next_token" "$PASS_WORD = hunter2hunter2"; do
  expect "scan_text: allows an unquoted assignment in code: ${line%% *}" 0 "^$" onediff carat/x.rb "$line"
done
for row in 'config/app.yml:token: ${TOKEN_VALUE}' 'tools/env.sh:export TOKEN=$secret_value' \
    "tools/env.sh:$PASS_WORD=\$(read_password)" 'tools/env.sh:token = read_token(prompt)'; do
  expect "scan_text: allows a variable or a call in a configuration file: ${row#*:}" 0 "^$" onediff "${row%%:*}" "${row#*:}"
done
expect "scan_text: refuses an unknown option" 2 "Usage: sh tools/scan_text.sh" sh "$here/scan_text.sh" --nope

# ------------------------------------------------- make toolchain, pr_scan.sh
# make toolchain installs no commit hooks: in a clone, with a local stand-in
# for the Spinel sources, it leaves core.hooksPath unset, and the Makefile
# has no hooks target and sets core.hooksPath nowhere.
cd "$work" || exit 1
rm -rf fakespinel
git_q init -q fakespinel
mkdir -p fakespinel/lib
: > fakespinel/lib/.keep
printf 'all:\n\t@true\ndeps:\n\t@true\ninstall:\n\t@true\n' > fakespinel/Makefile
git_q -C fakespinel add -A
git_q -C fakespinel commit -q -m "chore: a stand-in" -m "$TRAILER"
fresh tooled
mkdir -p tools/spinel
: > tools/spinel/spinel_rt_responds_generated.h
commit "chore: the vendored header"
git_q clone -q "$work/tooled" "$work/tooled-clone"
git_q -C "$work/tooled-clone" checkout -q chore/tooled
git_q init -q "$work/tooled-src"
git_q -C "$work/tooled-src" remote add origin "$work/fakespinel"
expect "toolchain: a clone after make toolchain has no core.hooksPath" 0 "^unset$" \
  sh -c 'cd "$2" && make -s -f "$1/../Makefile" toolchain SPINEL_SRC="$3" SPINEL_REF=main PREFIX="$4" >/dev/null 2>&1 &&
    { git config --get-all core.hooksPath || echo unset; }' _ "$here" "$work/tooled-clone" "$work/tooled-src" "$work/tooled-prefix"
expect "toolchain: the Makefile has no hooks target and sets no core.hooksPath" 0 "^none$" \
  sh -c '! grep -q -E "^hooks:|hooksPath" "$1/../Makefile" && ! [ -e "$1/../.githooks" ] && echo none' _ "$here"

# The pull request scan of .github/workflows/scan.yml, with a sample title,
# body, and branch, and no network.
prscan() {
  BASE_SHA=$(git rev-parse main) HEAD_SHA=$(git rev-parse HEAD) PR_TITLE=$1 PR_BODY=$2 sh "$here/pr_scan.sh"
}
fresh prscan
echo x >> README.md
commit "chore: a clean line"
expect "pr_scan: passes a clean title, body, commit, and diff" 0 "^ok   scan: the title, the body, 1 commit message" prscan "chore: clean" "## Summary"
FOOTER="Generated by a tool, claude"".ai/code/session""_ABCDEFGHIJKLMNOPQRS"
expect "pr_scan: refuses a footer with a session link in the body" 1 "^body:3: url: claude[.]ai/code/session_" prscan "chore: clean" "$(printf '## Summary\r\n\r\n%s\r\n' "$FOOTER")"
expect "pr_scan: refuses a URL in the title" 1 "^title:1: url: " prscan "chore: see $LINK" "## Summary"
expect "pr_scan: never runs the title's or body's text" 0 "^absent$" \
  sh -c 'PR_TITLE="\$(touch injected)" PR_BODY="\`touch injected\`" BASE_SHA=$(git rev-parse main) HEAD_SHA=$(git rev-parse HEAD) sh "$1/pr_scan.sh" >/dev/null; [ -e injected ] || echo absent' _ "$here"
expect "pr_scan: refuses a base that is not a commit" 2 "BASE_SHA and HEAD_SHA must name commits" env BASE_SHA=--all HEAD_SHA=x sh "$here/pr_scan.sh"
fresh prscan2
echo "write to $MAIL" >> README.md
commit "chore: see $LINK"
expect "pr_scan: refuses a URL in a commit message" 1 "^commit [0-9a-f]+:1: url: " prscan "chore: clean" "## Summary"
expect "pr_scan: refuses an address in an added line" 1 "^README[.]md:[0-9]+: email: " prscan "chore: clean" "## Summary"
expect "repository: the scan workflow runs on every pull request edit with read-only contents and no interpolated run line" 0 "^good$" \
  sh -c 'f="$1/../.github/workflows/scan.yml"
    grep -q -x "    types: \[opened, edited, reopened, synchronize\]" "$f" && grep -q -x "  contents: read" "$f" &&
    ! grep -q -E "^ *pull_request_target:|: write" "$f" && ! grep -q -E "^ *run:.*[$][{][{]" "$f" &&
    grep -q -x "        run: sh ../base/tools/pr_scan.sh" "$f" && echo good' _ "$here"
# The scan runs the base commit's scanner, checked out to its own path
# without credentials, over the head's repository, so a pull request that
# makes its own scanner pass everything is still read by the base's.
fresh prscan3
printf '#!/bin/sh\ncat >/dev/null\nexit 0\n' > tools/scan_text.sh
cp tools/scan_text.sh tools/pr_scan.sh
echo "see $LINK" >> README.md
commit "chore: a scanner that passes everything"
expect "pr_scan: the base's scanner reads a head that replaces the scanner" 1 "^README[.]md:[0-9]+: url: " prscan "chore: clean" "## Summary"
expect "repository: the scan workflow checks out the base's scanner to its own path, without credentials, and runs it in the head" 0 "^good$" \
  sh -c 'f="$1/../.github/workflows/scan.yml"
    awk "/^      - name:/ { step = \$0 } /ref: [$][{][{] github.event.pull_request.base.sha [}][}]\$/ { print step }" "$f" | grep -q "the base" &&
    awk "/^      - name:/ { n++ } n == 1" "$f" | grep -q -x "          path: base" &&
    awk "/^      - name:/ { n++ } n == 1" "$f" | grep -q -x "          persist-credentials: false" &&
    awk "/^      - name:/ { n++ } n == 2" "$f" | grep -q -x "          path: head" &&
    awk "/^      - name:/ { n++ } n == 3" "$f" | grep -q -x "        working-directory: head" && echo good' _ "$here"
# The open-pr job stores no token in its checkout; only its open step
# holds one, PR_TOKEN, for gh.
expect "repository: the open-pr checkout stores no token" 0 "^good$" \
  sh -c 'f="$1/../.github/workflows/open-pr.yml"
    [ "$(grep -c "uses: actions/checkout@" "$f")" -eq 1 ] &&
    awk "/^      - name:/ { step = \$0 } /^          persist-credentials: false\$/ { print step }" "$f" | grep -q "Check out main" && echo good' _ "$here"
# Every action beside PR_TOKEN is pinned by its full commit, never a tag
# that can move ("open-pr pins its actions by tag beside PR_TOKEN").
expect "repository: open-pr pins every action by a full commit sha" 0 "^good$" \
  sh -c 'f="$1/../.github/workflows/open-pr.yml"
    [ "$(grep -c "uses:" "$f")" -ge 1 ] && ! grep "uses:" "$f" | grep -q -v -E "^ *(- )?uses: [a-z0-9-]+/[a-z0-9-]+@[0-9a-f]{40}( # v[0-9.]+)?\$" && echo good' _ "$here"
# The environment's rule is checked with the job's own token in the step
# after the checkout, and PR_TOKEN reaches the open step alone.
expect "repository: open-pr checks the environment rule with its own token before the read" 0 "^good$" \
  sh -c 'f="$1/../.github/workflows/open-pr.yml"
    awk "/^      - name:/ { n++ } n == 2" "$f" | grep -q -x "        run: sh tools/open_pr.sh rule" &&
    awk "/^      - name:/ { n++ } n == 2" "$f" | grep -q -x -F "          GH_TOKEN: \${{ github.token }}" &&
    awk "/^      - name:/ { n++ } n == 3" "$f" | grep -q -x "      - name: Read pr.md from the branch" &&
    grep -q -x "  actions: read" "$f" &&
    [ "$(grep -c "secrets[.]PR_TOKEN" "$f")" -eq 1 ] &&
    awk "/^      - name:/ { step = \$0 } /secrets[.]PR_TOKEN/ { print step }" "$f" | grep -q "Open or edit the pull request" && echo good' _ "$here"
# The merger merges a pull request only when its head repository and
# branch are the change's: the wait, reading git alone, can record a
# fork's pull request on the pushed commit ("pr-on-push security Low at
# tools/open_pr.sh:118").
expect "repository: the merger merges only a pull request of this repository and branch" 0 "^good$" \
  sh -c 'grep "^1[.] Read the pull request once" "$1/../.claude/agents/merger.md" | grep "its head commit, head repository, head branch, and title[.]" | grep -q "all 40 digits, its head repository and head branch the input.s; otherwise return .stale.[.]" && echo good' _ "$here"

fresh docs
echo new > tools/new.sh
commit "chore: tool"
expect "gates: docs refuses a new tool without the map" 1 "docs/codebase-map.md did not change" gates docs
echo "- tools/new.sh" >> docs/codebase-map.md
commit "docs: map"
expect "gates: docs passes with the map" 0 "ok   docs" gates docs
mkdir -p .claude/agents
echo agent > .claude/agents/new.md
commit "chore: agent"
expect "gates: docs refuses a new agent without CLAUDE.md" 1 "CLAUDE.md did not change" gates docs
expect "gates: docs refuses a process change without README.md" 1 "README.md did not" gates docs
printf '## lint: check\n' >> Makefile
echo agents >> CLAUDE.md
echo agents >> README.md
commit "docs: rules"
expect "gates: docs passes with CLAUDE.md and README.md" 0 "ok   docs" gates docs

# A spec change touches README.md and docs/architecture.md, a process
# change CLAUDE.md, or the proposal says why each stays.
spec_file() {
  mkdir -p "$1"
  printf '## ADDED Requirements\n\n### Requirement: Ghosts\n\n#### Scenario: Lint refuses a ghost\n\n#### Scenario: Tab completes a word\n\n## REMOVED Requirements\n\n### Requirement: Old\n\n#### Scenario: An old thing\n' > "$1/spec.md"
}
fresh docspec
spec_file openspec/changes/c/specs/a
echo "# Proposal" > openspec/changes/c/proposal.md
commit "feat: spec"
expect "gates: docs refuses a spec change without README.md" 1 "a spec changed, but README.md did not" gates docs
expect "gates: docs refuses a spec change without docs/architecture.md" 1 "a spec changed, but docs/architecture.md did not" gates docs
printf -- '- README.md: unchanged,\n' >> openspec/changes/c/proposal.md
commit "docs: no reason"
expect "gates: docs refuses an unchanged line without a reason" 1 "a spec changed, but README.md did not" gates docs
printf -- '- README.md: unchanged, no key changes\n- `docs/architecture.md`: unchanged, no layer changes\n' >> openspec/changes/c/proposal.md
commit "docs: say why"
expect "gates: docs passes a spec change whose proposal says why each doc stays" 0 "ok   docs" gates docs
fresh docspec2
spec_file openspec/changes/archive/2026-01-01-c/specs/a
echo x >> README.md
echo x > docs/architecture.md
commit "feat: archived spec with docs"
expect "gates: docs passes an archived spec change with README.md and docs/architecture.md" 0 "ok   docs" gates docs
fresh docproc
echo "# a note" >> Makefile
commit "build: note"
expect "gates: docs refuses a process file change without CLAUDE.md" 1 "a process file changed, but CLAUDE.md did not" gates docs
mkdir -p openspec/changes/c
printf '# Proposal\n\n- CLAUDE.md: unchanged, a comment only\n' > openspec/changes/c/proposal.md
commit "docs: say why"
expect "gates: docs passes a process file change whose proposal says why CLAUDE.md stays" 0 "ok   docs" gates docs

fresh scenarios
spec_file openspec/changes/c/specs/a
echo 't.assert_equal(1, 1, "lint refuses a ghost")' > test/a.rb
commit "feat: spec"
expect "gates: scenarios refuses a scenario no test names and names it" 1 'scenario "Tab completes a word" is named by no test' gates scenarios
echo "# Scenario: Tab completes a word" >> tools/tools_test.sh
commit "test: name it"
expect "gates: scenarios passes when tests name each added scenario, a removed one left out" 0 "ok   scenarios: 2 scenarios named by tests" gates scenarios
fresh scenarios2
spec_file openspec/changes/archive/2026-01-01-c/specs/a
commit "feat: archived spec"
expect "gates: scenarios reads an archived delta spec" 1 'scenario "Lint refuses a ghost" is named by no test' gates scenarios

fresh snapshots
echo out > test/gone.rb.expected
commit "test: snapshot"
expect "gates: snapshots refuses a snapshot without its test" 1 "has no test test/gone.rb" gates snapshots
echo "puts 1" > test/gone.rb
commit "test: test"
expect "gates: snapshots refuses without the runner" 1 "build/test/run_all is missing" gates snapshots

fresh security
# The sprint log and the history rows groom computes its row from, before
# the review: sprint-0 ends at seed, a1 to a5 merged since, and the plan's
# marker names sprint-1 (merge-record-check).
printf 'sprint\tlast\nsprint-0\tseed\n' > docs/sprints.tsv
{ printf '%s\n' "$HISTORY_HEADER"; mrow seed bbb222 small 1 1 -; mrow a1 c1 small 1 1 -; mrow a2 c2 small 1 1 -; mrow a3 c3 small 1 1 -; mrow a4 c4 small 1 1 -; mrow a5 c5 small 1 1 -; } > docs/metrics-backlog.tsv
mkdir -p build/plan
echo sprint-1 > build/plan/sprint
commit "docs: the sprint log and the history"
state init security chore/security > /dev/null
expect "gates: security refuses when no review is recorded" 1 "no security review is recorded" gates security
state review security security blocked "one high" > /dev/null
expect "gates: security refuses a blocked review" 1 "did not pass" gates security
state review security security pass "no finding" > /dev/null
expect "gates: security passes at HEAD" 0 "ok   security: pass" gates security
reviewed=$(git rev-parse --short=12 HEAD)
expect "gates: records passes the workflow's results" 0 "ok   records: the run state holds the workflow's 1 record" \
  env RECORDS="security:pass:$reviewed" BASE=main sh "$here/gates.sh" records
expect "gates: records compares the full commit" 0 "ok   records" \
  env RECORDS="security:pass:$(git rev-parse HEAD)" BASE=main sh "$here/gates.sh" records
expect "gates: records refuses another result" 1 "review.security is \"pass $reviewed no finding\", but the workflow received blocked" \
  env RECORDS="security:blocked:$reviewed" BASE=main sh "$here/gates.sh" records
expect "gates: records refuses a review the run state lacks" 1 "review.quality is \"\"" \
  env RECORDS="security:pass:$reviewed quality:pass:$reviewed" BASE=main sh "$here/gates.sh" records
expect "gates: records refuses a malformed record" 1 "not a KIND:RESULT:COMMIT record: security:pass:[*]" \
  env RECORDS="security:pass:*" BASE=main sh "$here/gates.sh" records
expect "gates: records refuses when no records are given" 1 "FAIL records: no workflow records given" gates records
expect "gates: records refuses without a security record" 1 "no security record given" \
  env RECORDS="quality:pass:$reviewed" BASE=main sh "$here/gates.sh" records
expect "gates: records refuses a check record the run state lacks" 1 "phase.check is \"\", but the workflow received pass" \
  env RECORDS="security:pass:$reviewed check:pass:$reviewed" BASE=main sh "$here/gates.sh" records
state phase security check > /dev/null
expect "gates: records compares the check record" 0 "ok   records: the run state holds the workflow's 2 record" \
  env RECORDS="security:pass:$reviewed check:pass:$reviewed" BASE=main sh "$here/gates.sh" records
expect "gates: records refuses a check record other than the workflow's" 1 "phase.check is \"pass $reviewed\", but the workflow received blocked" \
  env RECORDS="security:pass:$reviewed check:blocked:$reviewed" BASE=main sh "$here/gates.sh" records
mkdir -p openspec/changes/archive/x
echo archived > openspec/changes/archive/x/tasks.md
commit "chore: archive"
expect "gates: security passes after an archive only" 0 "ok   security: pass" gates security
echo "1. next" > docs/queue-backlog.md
mrow b1 - small 1 1 - >> docs/metrics-backlog.tsv
commit "docs: record the queue and the metrics"
expect "gates: security passes after the planning records only" 0 "ok   security: pass" gates security
mkdir -p docs/findings
echo "## an entry" >> docs/backlog.md
echo "### a finding" >> docs/findings/security.md
commit "docs: record the backlog and a finding"
expect "gates: security passes after the backlog and findings only" 0 "ok   security: pass" gates security
# settled_at reads the Markdown files of the backlog folder as records
# (backlog-records-rule), never another file under it.
mkdir -p docs/backlog/carat/adapters
echo "## an entry" > docs/backlog/_general.md
echo "## an entry" > docs/backlog/carat/adapters/tab_bar.rb.md
commit "docs: record the backlog folder"
expect "gates: security passes after the backlog folder's Markdown files only" 0 "ok   security: pass" gates security
echo "text" > docs/backlog/x.txt
commit "docs: a text file in the backlog folder"
expect "gates: security refuses after a file of the backlog folder other than Markdown" 1 "code changed since" gates security
git_q rm -q docs/backlog/x.txt
commit "docs: drop the text file"
expect "gates: security passes after the backlog folder's other file is gone" 0 "ok   security: pass" gates security
# docs/goals.md is a record agents act on as instructions: a pass before an
# edit of it is stale, although RECORDS_RE lists it (review-trust-lows).
echo "# goals" > docs/goals.md
commit "docs: change the goals"
expect "gates: security refuses after an instruction record changed" 1 "code changed since" gates security
git_q rm -q docs/goals.md
commit "docs: drop the goals"
expect "gates: security passes after the instruction record is restored" 0 "ok   security: pass" gates security
# The records-only diff counts docs/sprints.tsv only by the one row groom
# appends for the sprint the marker names (merge-record-check).
groomed=$(state sprint-row "$reviewed")
expect "run_state: sprint-row prints the row of the marker's sprint" 0 "^sprint-1 a5 5 a1,a2,a3,a4,a5 " sh -c "sh '$here/run_state.sh' sprint-row '$reviewed' | tr '\t' ' '"
printf '%s\n' "$groomed" >> docs/sprints.tsv
commit "docs: record the sprint row"
expect "gates: security passes after groom's sprint row" 0 "ok   security: pass" gates security
echo code > tools/sprint.sh
commit "fix: code beside the sprint row"
expect "gates: security refuses a code change beside the sprint row" 1 "code changed since" gates security
git_q rm -q tools/sprint.sh
commit "chore: remove the code"
expect "gates: security passes after groom's sprint row and a removed code change" 0 "ok   security: pass" gates security
mv build/plan/sprint build/plan/sprint.applied
expect "gates: security passes after groom's sprint row, its marker retired" 0 "ok   security: pass" gates security
mv build/plan/sprint.applied build/plan/sprint
printf 'sprint-2\tb1\n' >> docs/sprints.tsv
commit "docs: append a second sprint row"
expect "gates: security refuses a second sprint row" 1 "code changed since" gates security
printf 'sprint\tlast\nsprint-0\tseed\nsprint-1\tb1\n' > docs/sprints.tsv
commit "docs: forge the sprint row"
expect "gates: security refuses a sprint row not groom's" 1 "code changed since" gates security
printf 'sprint\tlast\nsprint-0\ta3\n%s\n' "$groomed" > docs/sprints.tsv
commit "docs: edit an earlier sprint row"
expect "gates: security refuses an edit of an earlier sprint row" 1 "code changed since" gates security
printf 'sprint\tlast\nsprint-0\tseed\n%s\n' "$groomed" > docs/sprints.tsv
commit "docs: restore the sprint rows"
expect "gates: security passes after the restored sprint rows" 0 "ok   security: pass" gates security
# sprint-guard-lows: groom_row reads the history rows from HEAD, compares
# the appended bytes exactly, and accepts only grown history files.
cp docs/metrics-backlog.tsv "$work/mb.keep"
sed 's/^a1\t/zz\t/' "$work/mb.keep" > docs/metrics-backlog.tsv
expect "run_state: sprint-row committed ignores an edit of the working tree's history rows" 0 "^sprint-1 a5 5 a1,a2,a3,a4,a5 " sh -c "sh '$here/run_state.sh' sprint-row '$reviewed' committed | tr '\t' ' '"
expect "run_state: sprint-row reads the working tree's history rows without committed" 0 "^sprint-1 a5 5 zz,a2,a3,a4,a5 " sh -c "sh '$here/run_state.sh' sprint-row '$reviewed' | tr '\t' ' '"
expect "run_state: sprint-row refuses a second word other than committed" 2 "^Usage: sh tools/run_state.sh COMMAND" sh -c "sh '$here/run_state.sh' sprint-row '$reviewed' other 2>&1; exit \$?"
expect "gates: security reads groom's row from committed history, not an edit of the working tree" 0 "ok   security: pass" gates security
cp "$work/mb.keep" docs/metrics-backlog.tsv
printf '\n' >> docs/sprints.tsv
commit "docs: a blank line after groom's row"
expect "gates: security refuses groom's row followed by a blank line" 1 "code changed since" gates security
git_q checkout -q HEAD~1 -- docs/sprints.tsv
awk -F'\t' -v OFS='\t' '$1 == "a1" { $2 = "x" } 1' "$work/mb.keep" > docs/metrics-backlog.tsv
commit "docs: edit an earlier history row"
expect "gates: security refuses groom's row beside an edited earlier history row" 1 "code changed since" gates security
cp "$work/mb.keep" docs/metrics-backlog.tsv
commit "docs: restore the history rows"
expect "gates: security passes after the history rows are restored" 0 "ok   security: pass" gates security
expect "run_state: sprint-row refuses a marker naming another sprint" 1 "names sprint-1, but the sprint in progress at [0-9a-f]+ is sprint-2" state sprint-row "$(git rev-parse --short=12 HEAD)"
first_review=$(state get security review.security | cut -d" " -f2)
state review security security pass "no finding" > /dev/null
printf 'sprint-2\tb1\n' >> docs/sprints.tsv
commit "docs: append a row for the next sprint"
expect "gates: security refuses a row for a sprint the marker does not name" 1 "code changed since" gates security
printf 'sprint\tlast\nsprint-0\tseed\n%s\n' "$groomed" > docs/sprints.tsv
commit "docs: restore the sprint rows again"
state review security security pass "no finding" "$first_review" > /dev/null
mkdir -p openspec/moved
git_q mv tools/base.sh openspec/moved/base.sh
commit "chore: move a tool"
expect "gates: security refuses a code file moved into openspec" 1 "code changed since" gates security
git_q mv openspec/moved/base.sh tools/base.sh
commit "chore: move the tool back"
echo code > tools/fix.sh
commit "fix: code"
expect "gates: security refuses after code changed" 1 "code changed since" gates security
expect "gates: stages refuses a check before a code change" 1 "the check passed at [0-9a-f]+, but code changed since" gates stages
expect "gates: stages refuses a stage that has not run" 1 "lint has not run" gates stages
state set security pushes 3 > /dev/null
expect "gates: pushes refuses more than one push per CI fix" 1 "3 pushes for 0 CI fix" gates pushes

# The merge needs the check's and the three reviews' pass records at the
# pushed head.
fresh passed
state init passed chore/passed > /dev/null
echo code > tools/code.sh
commit "feat: code"
expect "gates: passed refuses a merge given no records" 1 "FAIL passed: check has no pass record" gates passed
expect "gates: passed refuses a merge without a recorded push" 1 "FAIL passed: no push is recorded for passed" gates passed
expect "gates: merge refuses a merge given no records" 1 "FAIL passed: security has no pass record" gates merge body.md
state set passed pushed "$(git rev-parse --short=12 HEAD)" > /dev/null
state phase passed check > /dev/null
state review passed security pass "high=0" > /dev/null
state review passed bench blocked "blocking=1" > /dev/null
expect "gates: passed refuses a blocked review" 1 "FAIL passed: bench has no pass record: blocked" gates passed
state review passed bench pass "blocking=0" > /dev/null
expect "gates: passed passes the three records at the pushed head, no quality review among them" 0 "ok   passed: check, security, and bench passed at the pushed head" gates passed
mkdir -p openspec/changes/archive/x
echo archived > openspec/changes/archive/x/tasks.md
echo "1. next" > docs/queue-backlog.md
commit "docs: archive and record the queue"
expect "gates: passed refuses when HEAD is not the pushed head" 1 "is not the pushed head" gates passed
state set passed pushed "$(git rev-parse --short=12 HEAD)" > /dev/null
expect "gates: passed passes after the planning records" 0 "ok   passed" gates passed
echo "# goals" > docs/goals.md
commit "docs: change the goals"
state set passed pushed "$(git rev-parse --short=12 HEAD)" > /dev/null
expect "gates: passed refuses a record before an instruction record changed" 1 "FAIL passed: check passed at [0-9a-f]+, but code changed since" gates passed
git_q rm -q docs/goals.md
commit "docs: drop the goals"
state set passed pushed "$(git rev-parse --short=12 HEAD)" > /dev/null
echo more >> tools/code.sh
commit "fix: more code"
state set passed pushed "$(git rev-parse --short=12 HEAD)" > /dev/null
expect "gates: passed refuses a record before a code change" 1 "FAIL passed: check passed at [0-9a-f]+, but code changed since" gates passed
state phase passed check > /dev/null
state review passed security pass "high=0" > /dev/null
state review passed bench pass "blocking=0" > /dev/null
echo dirty >> tools/code.sh
expect "gates: passed refuses a dirty tree" 1 "FAIL passed: tracked files differ from HEAD:  M tools/code.sh" gates passed
git_q checkout -q -- tools/code.sh
expect "gates: passed passes a clean tree" 0 "ok   passed" gates passed

# Groom's sprint row after the check, as the carrying delivery's package
# step commits it, keeps the stages and passed gates passing: settled_at's
# helpers leave the gate's own names (want) alone (merge-record-check).
fresh groomed
# Real commits give groom's listed and fixed lines their proof: the sprint's
# base, a queue item of a1 listing a heading, and a1's fix touching code.sh.
echo base > tools/sprint_base.sh
commit "chore: the sprint base"
sprint_base_c=$(git rev-parse --short=12 HEAD)
printf '# Queue\n\n## Sprint 1\n\n1. `a1` (T5, estimated small): one. Backlog: "### Old security entry".\n' > docs/queue-backlog.md
commit "docs: queue a1"
echo fix > tools/code.sh
commit "fix: a1"
a1_c=$(git rev-parse --short=12 HEAD)
printf 'sprint\tlast\nsprint-0\tseed\n' > docs/sprints.tsv
{ printf '%s\n' "$HISTORY_HEADER"; mrow seed "$sprint_base_c" small 1 1 -; mrow a1 "$a1_c" small 1 1 -; mrow a2 c2 small 1 1 -; mrow a3 c3 small 1 1 -; mrow a4 c4 small 1 1 -; mrow a5 c5 small 1 1 -; } > docs/metrics-backlog.tsv
mkdir -p build/plan
echo sprint-1 > build/plan/sprint
echo code > tools/code.sh
mkdir -p docs/findings && printf '### Old groomed entry\n- Location: a\n\n### Old security entry\n- Location: tools/code.sh\n- Why: security Low (4) b\n' > docs/findings/other.md
commit "feat: code and the sprint log"
groomed_base=$(git rev-parse HEAD)
state init groomed chore/groomed > /dev/null
state phase groomed check > /dev/null
state stage groomed lint true > /dev/null
state review groomed quality pass "blocking=0" > /dev/null
state review groomed security pass "high=0" > /dev/null
state review groomed bench pass "blocking=0" > /dev/null
state sprint-row "$(git rev-parse --short=12 HEAD)" >> docs/sprints.tsv
commit "docs: record the sprint row"
sprint_row_c=$(git rev-parse --short=12 HEAD)
state set groomed pushed "$(git rev-parse --short=12 HEAD)" > /dev/null
expect "gates: stages passes after groom's sprint row" 0 "ok   stages: every stage passed at the recorded check" gates stages
expect "gates: passed passes after groom's sprint row" 0 "ok   passed: check, security, and bench passed at the pushed head" gates passed
printf 'sprint-2\tb1\n' >> docs/sprints.tsv
commit "docs: append a second sprint row"
state set groomed pushed "$(git rev-parse --short=12 HEAD)" > /dev/null
expect "gates: stages refuses a second sprint row after the check" 1 "the check passed at [0-9a-f]+, but code changed since" gates stages
git_q checkout -q HEAD~1 -- docs/sprints.tsv
commit "docs: drop the second sprint row"
expect "gates: stages passes after the second sprint row is dropped" 0 "ok   stages" gates stages
echo "# goals" > docs/goals.md
commit "docs: change the goals"
expect "gates: stages refuses a check before an instruction record changed" 1 "the check passed at [0-9a-f]+, but code changed since" gates stages
# planner-loop: only a branch appending groom's own sprint row from the
# fork point, the carrying delivery, may remove a findings entry.
git_q branch -q -f main "$groomed_base"
git_q rm -q docs/findings/other.md
commit "docs: groom folds the findings"
expect "gates: findings refuses a carrier's removal that docs/backlog does not hold" 1 "FAIL findings: a branch carrying a sprint's groom removed an entry of docs/findings/ that docs/backlog/ does not hold" gates findings
expect "gates: findings names the carrier's unproven entries" 1 "other[.]md:### Old groomed entry" gates findings
# A plan line removes a plain entry (gone), never a security entry (gone).
printf 'gone ### Old groomed entry -- the code moved\ngone ### Old security entry -- the code moved\n' > build/plan/groom.txt
expect "gates: findings refuses a security entry the plan removes as gone" 1 "other[.]md:### Old security entry$" gates findings
# A listed or fixed line counts only with groom's proof (groom-proof): the
# contributor can write the plan, so a line groom would refuse removes nothing.
printf 'gone ### Old groomed entry -- the code moved\nlisted other ### Old security entry\n' > build/plan/groom.txt
expect "gates: findings refuses a security entry the plan lists for a change outside the sprint" 1 "other[.]md:### Old security entry$" gates findings
printf 'gone ### Old groomed entry -- the code moved\nlisted a2 ### Old security entry\n' > build/plan/groom.txt
expect "gates: findings refuses a security entry the plan lists for a change whose item does not list it" 1 "other[.]md:### Old security entry$" gates findings
printf 'gone ### Old groomed entry -- the code moved\nfixed %s ### Old security entry\n' "$sprint_base_c" > build/plan/groom.txt
expect "gates: findings refuses a security entry the plan fixes by a commit outside the sprint's range" 1 "other[.]md:### Old security entry$" gates findings
printf 'gone ### Old groomed entry -- the code moved\nfixed %s ### Old security entry\n' "$sprint_row_c" > build/plan/groom.txt
expect "gates: findings refuses a security entry the plan fixes by a commit touching no file it names" 1 "other[.]md:### Old security entry$" gates findings
printf 'gone ### Old groomed entry -- the code moved\nfixed %s ### Old security entry\n' "$a1_c" > build/plan/groom.txt
expect "gates: findings lets the plan remove a security entry as fixed by a commit of the sprint touching it" 0 "ok   findings: a branch carrying a sprint's groom removed only entries filed in docs/backlog/ or removed by its plan" gates findings
printf 'gone ### Old groomed entry -- the code moved\nlisted a1 ### Old security entry\n' > build/plan/groom.txt
expect "gates: findings lets the plan remove a plain entry as gone and a security entry as listed" 0 "ok   findings: a branch carrying a sprint's groom removed only entries filed in docs/backlog/ or removed by its plan" gates findings
rm build/plan/groom.txt
mkdir -p docs/backlog
printf '# Backlog: a\n\n### Old groomed entry\n- Location: a\n\n### Old security entry\n- Location: a\n- Why: security Low (4) b\n' > docs/backlog/a.md
commit "docs: groom files the findings under the backlog"
expect "gates: findings lets the branch appending groom's sprint row remove entries it filed in docs/backlog" 0 "ok   findings: a branch carrying a sprint's groom removed only entries filed in docs/backlog/" gates findings
# bench-skip-nonruby (the user's decision of 2026-11-23): the check clone holds
# a copy of the plan's sprint marker and groom.txt, so the gates stage proves a
# carrier's groomed findings there as in the delivery clone; a stage writing
# them in the clone leaves the delivery clone's plan as it was.
cat > "$work/bin/carrier-make" <<'EOT'
#!/bin/sh
ls build/plan | tr '\n' ' ' > "$CARRIER_OUT"
git branch -q -f main "$CARRIER_BASE" || exit 1
BASE=main sh "$CARRIER_GATES" findings
status=$?
printf 'forged\n' > build/plan/sprint
exit $status
EOT
chmod +x "$work/bin/carrier-make"
mkdir -p "$work/checks"
printf 'gone ### Old groomed entry -- the code moved\n' > build/plan/groom.txt
printf 'sprint-1 groomed\n' > build/plan/sprint.carrier
touch build/plan/groomed.md
expect "run_state: the gates stage in the check clone passes a records carrier's head, its plan copied in" 0 "every stage passed" \
  env STAGES="gates" MAKE="$work/bin/carrier-make" CARRIER_OUT="$work/carrier.out" CARRIER_BASE="$groomed_base" CARRIER_GATES="$here/gates.sh" TMPDIR="$work/checks" sh "$here/run_state.sh" check groomed
expect "run_state: the check clone holds the plan's sprint marker and groom.txt and no other plan file" 0 "^groom.txt sprint $" cat "$work/carrier.out"
expect "run_state: a stage writing the clone's plan copy leaves the delivery clone's marker" 0 "^sprint-1$" cat build/plan/sprint
rm -f build/plan/groom.txt build/plan/sprint.carrier build/plan/groomed.md "$work/carrier.out"
# A security entry merges only into another security entry, its body kept
# after the "- Merged:" line (groom's rule); a plain entry into any entry.
printf '# Backlog: a\n\n### Old groomed entry\n- Location: a\n- Merged: ### Old security entry\n- Location: tools/code.sh\n- Why: security Low (4) b\n' > docs/backlog/a.md
commit "docs: a security entry merged under a plain entry"
expect "gates: findings refuses a security entry merged under an entry that is not a security entry" 1 "other[.]md:### Old security entry$" gates findings
printf '# Backlog: a\n\n### Old groomed entry\n- Location: a\n\n### Kept security entry\n- Location: tools/code.sh\n- Why: security High (8) k\n- Merged: ### Old security entry\n' > docs/backlog/a.md
commit "docs: a security entry merged without its body"
expect "gates: findings refuses a security entry merged without its body" 1 "other[.]md:### Old security entry$" gates findings
printf '# Backlog: a\n\n### Kept entry\n- Location: a\n- Merged: ### Old groomed entry\n- Location: a\n\n### Kept security entry\n- Location: tools/code.sh\n- Why: security High (8) k\n- Merged: ### Old security entry\n- Location: tools/code.sh\n- Why: security Low (4) b\n' > docs/backlog/a.md
commit "docs: groom merges the entries into others"
expect "gates: findings lets a carrier's entry merge into another entry of the backlog" 0 "ok   findings: a branch carrying a sprint's groom removed only entries filed in docs/backlog/" gates findings
printf '# Backlog: a\n\n### Old groomed entry\n- Location: a\n' > docs/backlog/a.md
commit "docs: the security entry is gone from the backlog"
expect "gates: findings refuses a carrier's security entry the backlog no longer holds" 1 "other[.]md:### Old security entry$" gates findings
printf 'sprint-2\tb1\n' >> docs/sprints.tsv
commit "docs: forge a second sprint row"
expect "gates: findings refuses a removal beside a forged second sprint row" 1 "FAIL findings" gates findings

# The stages gate counts a stage only at the check the workflow recorded,
# and the merge runs a copy of main's gates against the branch.
fresh staged
state init staged chore/staged > /dev/null
expect "gates: stages refuses without a check record" 1 "no check is recorded for staged" gates stages
state stage staged lint true > /dev/null
echo code > tools/code.sh
commit "feat: code"
state phase staged check > /dev/null
expect "gates: stages refuses a stage at a commit the check record does not name" 1 "FAIL stages: lint passed at [0-9a-f]+, not at the recorded check" gates stages
state stage staged lint true > /dev/null
expect "gates: stages passes every stage at the recorded check" 0 "ok   stages: every stage passed at the recorded check" gates stages
mkdir -p "$work/copy/tools"
cp "$here/gates.sh" "$here/rules.sh" "$here/run_state.sh" "$work/copy/tools/"
printf 'CHECK_STAGES := lint other\n' > "$work/copy/Makefile"
expect "gates: stages reads the stage list beside the script" 1 "FAIL stages: other has not run" \
  env BASE=main CHANGE=staged sh "$work/copy/tools/gates.sh" stages
# With a FAST_STAGES line the checker's list is the fast one: a fast stage
# is required, a stage only CHECK_STAGES names is left to CI.
printf 'CHECK_STAGES := lint other fast\nFAST_STAGES := lint fast\n' > "$work/copy/Makefile"
expect "gates: stages require every stage of the fast list" 1 "FAIL stages: fast has not run" \
  env BASE=main CHANGE=staged sh "$work/copy/tools/gates.sh" stages
printf 'CHECK_STAGES := lint other\nFAST_STAGES := lint\n' > "$work/copy/Makefile"
expect "gates: stages read the fast list" 0 "ok   stages: every stage passed at the recorded check" \
  env BASE=main CHANGE=staged sh "$work/copy/tools/gates.sh" stages
printf 'CHECK_STAGES := lint\n' > "$work/copy/Makefile"
state set staged pushed "$(git rev-parse --short=12 HEAD)" > /dev/null
state review staged quality pass "blocking=0" > /dev/null
state review staged security pass "high=0" > /dev/null
state review staged bench pass "blocking=0" > /dev/null
at=$(git rev-parse --short=12 HEAD)
printf '## Summary\n\nDoes a thing.\n\n---\n\n## Changes\n\n- Add a thing\n\n---\n\n## Testing\n\n- Run the security review, no finding\n\n---\n\n## Notes\n\nNone\n' > body.md
expect "gates: merge runs from a copy of main against the branch" 0 "ok   records" \
  env BASE=main CHANGE=staged RECORDS="security:pass:$at quality:pass:$at bench:pass:$at check:pass:$at" sh "$work/copy/tools/gates.sh" merge body.md
expect "gates: merge records the head it passed at as gated" 0 "^$(git rev-parse HEAD)$" state get staged gated
echo more >> tools/code.sh
commit "fix: more code"
state set staged pushed "$(git rev-parse --short=12 HEAD)" > /dev/null
expect "gates: merge refuses a head other than the one the security review passed" 1 "FAIL security: the review passed at $at, but code changed since" \
  env BASE=main CHANGE=staged RECORDS="security:pass:$at quality:pass:$at bench:pass:$at check:pass:$at" sh "$work/copy/tools/gates.sh" merge body.md
expect "gates: a failed merge leaves gated cleared" 0 "^none$" state get staged gated

# The origin gate: no configuration key that runs a command or redirects
# origin, and an origin/ base equal to origin's branch, from a hosted origin
# with the default fetch refspec.
fresh origined
expect "gates: origin passes a clean configuration with a local base" 0 "ok   origin: the configuration sets no risky key and no hook$" gates origin
printf '#!/bin/sh\ntouch planted\n' > .git/hooks/post-checkout
expect "gates: origin refuses a hook in the hooks directory" 1 "FAIL origin: the hooks directory holds post-checkout" gates origin
expect "guard: a planted hook refuses every call" 2 "every call while the hooks directory holds post-checkout" \
  env PROJECT="$PWD" sh -c 'printf "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"ls\"}}" | CLAUDE_PROJECT_DIR=$PROJECT sh "$1/agent_guard.sh" read' _ "$here"
rm .git/hooks/post-checkout
git_q config core.fsmonitor "touch planted"
expect "gates: origin refuses a key that runs a command" 1 "FAIL origin: the repository configuration sets core.fsmonitor" gates origin
expect "gates: pre-push runs the origin gate" 1 "FAIL origin: the repository configuration sets core.fsmonitor" gates pre-push
git_q config --unset core.fsmonitor
# Any core.hooksPath is refused, the absolute path of a tracked .githooks
# included, so git runs no hook that a checkout of a branch can write.
mkdir -p .githooks
printf '#!/bin/sh\ntouch planted\n' > .githooks/post-checkout
git_q config core.hooksPath "$PWD/.githooks"
expect "gates: origin refuses any core.hooksPath, a tracked .githooks included" 1 "FAIL origin: the repository configuration sets core.hookspath" gates origin
expect "guard: any core.hooksPath, a tracked .githooks included, refuses every call" 2 "every call while the repository configuration sets core.hookspath" \
  env PROJECT="$PWD" sh -c 'printf "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"ls\"}}" | CLAUDE_PROJECT_DIR=$PROJECT sh "$1/agent_guard.sh" read' _ "$here"
git_q config core.hooksPath .githooks
expect "gates: origin refuses the relative core.hooksPath .githooks" 1 "FAIL origin: the repository configuration sets core.hookspath" gates origin
expect "guard: the relative core.hooksPath .githooks refuses every call" 2 "every call while the repository configuration sets core.hookspath" \
  env PROJECT="$PWD" sh -c 'printf "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"ls\"}}" | CLAUDE_PROJECT_DIR=$PROJECT sh "$1/agent_guard.sh" read' _ "$here"
rm -rf .githooks
git_q config --unset core.hooksPath
git_q config "url.$work/fake.git.insteadOf" "$work/origined.git"
expect "gates: origin refuses a rewritten origin address" 1 "FAIL origin: the repository configuration sets url[.].*[.]insteadof" gates origin
git_q config --remove-section "url.$work/fake.git"
git_q init -q --bare "$work/origined.git"
git_q remote add origin "$work/origined.git"
git_q push -q origin main 2>/dev/null
git_q fetch -q origin
echo more >> README.md
commit "chore: more"
git_q update-ref refs/remotes/origin/main HEAD
expect "gates: origin refuses an origin/main other than origin's main" 1 "FAIL origin: origin/main is [0-9a-f]{40}, but origin's main is [0-9a-f]{40}: fetch, or the ref was rewritten" \
  env BASE=origin/main sh "$here/gates.sh" origin
git_q fetch -q origin
expect "gates: a fetch restores origin/main" 0 "^0$" sh -c 'BASE=origin/main sh "$1/gates.sh" origin | grep -c rewritten; true' _ "$here"
# A global insteadOf, which branch code can write to ~/.gitconfig, does
# not let a fake origin answer for the real one: the gates read no global
# configuration.
git_q init -q --bare "$work/fake.git"
git_q push -q "$work/fake.git" HEAD:refs/heads/main 2>/dev/null
printf '[url "%s"]\n\tinsteadOf = %s\n' "$work/fake.git" "$work/origined.git" > "$work/global.gitconfig"
git_q update-ref refs/remotes/origin/main HEAD
expect "gates: origin ignores a global insteadOf" 1 "FAIL origin: origin/main is [0-9a-f]{40}, but origin's main is [0-9a-f]{40}: fetch, or the ref was rewritten" \
  env GIT_CONFIG_GLOBAL="$work/global.gitconfig" BASE=origin/main sh "$here/gates.sh" origin
git_q fetch -q origin
expect "gates: origin refuses a local origin repository" 1 "FAIL origin: origin is \".*origined[.]git\", a local repository" \
  env BASE=origin/main sh "$here/gates.sh" origin
git_q config remote.origin.fetch "+refs/heads/x:refs/remotes/origin/main"
expect "gates: origin refuses a fetch refspec other than the default" 1 "FAIL origin: remote[.]origin[.]fetch is .*not the default refspec" \
  env BASE=origin/main sh "$here/gates.sh" origin

fresh body
cat > body.md <<'EOF'
## Summary

Does a thing for a reason.

---

## Changes

- Add a thing

---

## Testing

- Run the security review on the committed diff, no finding

---

## Notes

None
EOF
expect "gates: pr-body passes the template's shape" 0 "ok   pr-body" gates pr-body body.md
ln -s body.md linked.md
expect "gates: pr-body refuses a linked body file" 1 "the body file linked.md is a link" gates pr-body linked.md
sed 's/^None$/None/' body.md > footer.md
printf '\nGenerated with a tool\n%s\n' "$LINK" >> footer.md
expect "gates: pr-body refuses a footer" 1 "a footer or attribution line" gates pr-body footer.md
sed 's/^None$/None/' body.md > session.md
printf '\nClaude-Session: 0123abcd\n' >> session.md
expect "gates: pr-body refuses a session line" 1 "a session line" gates pr-body session.md
sed 's/^None$/None <!-- left -->/' body.md > comment.md
expect "gates: pr-body refuses a template comment" 1 "a comment or angle bracket" gates pr-body comment.md
sed 's/security review/review/' body.md > nosec.md
expect "gates: pr-body refuses a body without the security review" 1 "does not report the security review" gates pr-body nosec.md
sed 's/^## Notes$/## Remarks/' body.md > shape.md
expect "gates: pr-body refuses other sections" 1 "not exactly Summary" gates pr-body shape.md

# attribution: Claude Code's attribution in .claude/settings.json.
settings() {
  mkdir -p .claude
  printf '{\n  "attribution": {\n    "commit": "%s",\n    "pr": "%s",\n    "sessionUrl": %s\n  }\n}\n' "$1" "$2" "$3" > .claude/settings.json
}
fresh attribution
settings "$TRAILER" "" false
expect "gates: attribution passes the trailer, no pull request text, and no session link" 0 "ok   attribution" gates attribution
settings "$TRAILER" "" true
expect "gates: attribution refuses a session link" 1 'lacks the line "sessionUrl": false' gates attribution
settings "Co-Authored-By: Claude Code <noreply@anthropic.com>" "" false
expect "gates: attribution refuses another commit trailer" 1 'lacks the line "commit"' gates attribution
settings "$TRAILER" "Generated with a tool" false
expect "gates: attribution refuses pull request text" 1 'lacks the line "pr": ""' gates attribution
rm -f .claude/settings.json
expect "gates: attribution refuses a missing settings file" 1 "no .claude/settings.json" gates attribution

# ------------------------------------------------------------ call caps
# The workflow's tool-call caps (CALL_CAPS at a medium estimate, scaled by
# CALL_SCALE; FIXED_CAPS) and the hard ceiling of each agent file, its
# maxTurns: the largest cap of its starts at a large estimate plus a
# return margin, so a start that makes its capped calls one per turn still
# has turns to commit, back up, and return the schema; the merger's is its
# first-green cap, which holds two waits, 2 for each of the other five of
# its 30 minutes, and the margin.
margin=5
wf="$here/../.claude/workflows/deliver-change.js"
agents="$here/../.claude/agents"
table() {
  sed -n "s/^const $1 = { \\(.*\\) }\$/\\1/p" "$wf" | tr -d " '" | tr ',' '\n'
}
caps=$(table CALL_CAPS)
fixed=$(table FIXED_CAPS)
scale=$(table CALL_SCALE)
cap_of() {
  printf '%s\n' "$caps" "$fixed" | sed -n "s/^$1://p"
}
missing=""
for kind in planner implement fix closing package push checker security bench close resume record merger; do
  cap_of "$kind" | grep -q -E '^[0-9]+$' || missing="$missing $kind"
done
for kind in $(grep -o -E "(capLine|callCap)\\('[a-z]+'\\)" "$wf" | sed "s/.*('\\(.*\\)')/\\1/" | sort -u); do
  cap_of "$kind" | grep -q -E '^[0-9]+$' || missing="$missing $kind"
done
expect "caps: every kind of start has a cap" 0 "^none$" echo "${missing:-none}"
expect "caps: a larger estimate never lowers a cap" 0 "^rising$" sh -c 'printf "%s\n" "$1" | awk -F: "{ s[\$1] = \$2 } END { print (s[\"small\"] < s[\"medium\"] && s[\"medium\"] == 1 && s[\"medium\"] < s[\"large\"]) ? \"rising\" : \"not rising\" }"' _ "$scale"
large=$(printf '%s\n' "$scale" | sed -n 's/^large:\([0-9.]*\)$/\1/p')
# turns AGENT KIND...: the largest cap of KIND... at a large estimate,
# plus the margin.
turns() {
  agent=$1
  shift
  for kind in "$@"; do cap_of "$kind"; done | awk -v l="$large" -v r="$margin" '{ v = $1 * l; if (v > int(v)) v = int(v) + 1; if (v > m) m = v } END { print m + r }'
}
for pair in benchmark:bench checker:checker contributor:implement,fix,closing,package,push,body,wait retrospective:close runner:resume,record security-reviewer:security; do
  agent=${pair%%:*}
  want=$(turns "$agent" $(echo "${pair#*:}" | tr ',' ' '))
  expect "caps: the $agent file's maxTurns is its large cap and the margin" 0 "^maxTurns: $want$" grep -E '^maxTurns: ' "$agents/$agent.md"
done
# planner-loop: the planner's sprint start, which reviews the sprint's
# combined diff for quality, sets its maxTurns when larger than its
# delivery cap at a large estimate.
sprint_plan_cap=$(sed -n 's/^const CAPS = {.* plan: \([0-9]*\).*/\1/p' "$here/../.claude/workflows/sprint-planning.js")
planner_want=$(turns planner planner)
[ "$((sprint_plan_cap + margin))" -le "$planner_want" ] || planner_want=$((sprint_plan_cap + margin))
expect "caps: the planner file's maxTurns is the larger of its large cap and its sprint cap, and the margin" 0 "^maxTurns: $planner_want$" grep -E '^maxTurns: ' "$agents/planner.md"
expect "caps: the merger file's maxTurns is its ceiling" 0 "^maxTurns: $(($(cap_of merger) + 14 + margin))$" grep -E '^maxTurns: ' "$agents/merger.md"
# The periodic review's starts: a fixed cap stated in every start, which
# leaves the margin under both reviewers' maxTurns, and the record start's
# the record cap; a security review without a result is retried once and
# recorded as not run.
pwf="$here/../.claude/workflows/periodic-review.js"
pcap=$(sed -n 's/^const PERIODIC_CAP = \([0-9]*\)$/\1/p' "$pwf")
for agent in quality-reviewer security-reviewer; do
  expect "caps: the periodic cap leaves the margin under the $agent file's maxTurns" 0 "^within$" \
    sh -c '[ -n "$1" ] && [ $(($1 + $2)) -le "$(sed -n "s/^maxTurns: //p" "$3")" ] && echo within' _ "$pcap" "$margin" "$agents/$agent.md"
done
expect "caps: the periodic record start has the record cap" 0 "^const RECORD_CAP = $(cap_of record)$" grep '^const RECORD_CAP = ' "$pwf"
unstated=$(grep -n -A1 'agent(' "$pwf" | awk '/agent\(/ { if (line != "" && !ok) bad = bad " " line; line = $0; ok = ($0 ~ /agent\(task|capLine\(/); next } { if ($0 ~ /capLine\(/) ok = 1 } END { if (line != "" && !ok) bad = bad " " line; print bad == "" ? "none" : bad }')
expect "caps: every periodic start states its cap" 0 "^none$" echo "$unstated"
expect "caps: the periodic task line states the periodic cap" 0 "capLine[(]PERIODIC_CAP[)]" grep '^const task = ' "$pwf"
expect "periodic: a security review without a commit head is retried" 0 "s[.]ran && isCommit[(]s[.]head[)]" grep 'if (s && s.ran' "$pwf"
expect "periodic: a security review without a result is recorded as not run" 0 "^[}] else record[(]'periodic-security', 'not-run'" grep "record('periodic-security', 'not-run'" "$pwf"
expect "periodic: a review with areas not reviewed is recorded as partial" 0 "missed[.]length [?] 'partial'" grep '^const result = ' "$pwf"
# A first green: the merger file's calls of one each stay within its work
# cap of at most 10, its waits counted apart (merge-cap-ci-wait).
calls=$(grep -o '(one call)' "$agents/merger.md" | wc -l | tr -d ' ')
expect "caps: the merger's first green fits its cap" 0 "^within$" sh -c '[ "$1" -le 10 ] && [ "$2" -ge 7 ] && [ "$2" -le "$1" ] && echo within' _ "$(cap_of merger)" "$calls"
# cheap-tier: the repository deletes a merged branch, so the merger runs no
# remote delete (refused on #300) and keeps the local cleanup.
expect "caps: the merger deletes no remote branch" 0 "^0 1 1$" \
  sh -c 'echo "$(grep -c -E "push origin --delete|ls-remote" "$1") $(grep -c "lane-close <change> && git checkout -q main && git merge -q --ff-only origin/main && git branch -D <branch>. (one call)" "$1") $(grep -c "Never delete the remote branch" "$1")"' _ "$agents/merger.md"

# ------------------------------------------------------------ calibration
# CALIBRATION: every kind of start's TIER/EFFORT, every agent start taking
# its options from it; the agent tier is exactly the agent files with a
# model: line, whichever tier it names, the kinds with no agent file run on
# the session's tier, and the security reviewer keeps the session's tier and
# effort.
calib=$(table CALIBRATION)
profile_of() {
  printf '%s\n' "$calib" | sed -n "s/^$1://p"
}
# PROFILE: the workflow's one pattern of a profile, read as CLOSABLE is.
profile_re=$(sed -n 's/^const PROFILE = \/\(.*\)\/$/\1/p' "$wf" | sed 's#\\/#/#g')
expect "calibration: the workflow's PROFILE pattern reads as an anchored pattern" 0 '^\^[(]agent[|].+\$$' printf '%s\n' "$profile_re"
missing=""
for kind in resume planner contributor checker quality security bench record merger close $(grep -o -E "calibrate\\('[a-z]+'" "$wf" | sed "s/.*('//; s/'//" | sort -u); do
  profile_of "$kind" | grep -q -E "${profile_re:-^unread$}" || missing="$missing $kind"
done
expect "calibration: every kind of start has a profile" 0 "^none$" echo "${missing:-none}"
expect "calibration: every agent start takes its options from the table" 0 "^same$" \
  sh -c '[ "$(grep -c "agent(" "$1")" -eq "$(grep -c "calibrate(.[a-z]*., [{]" "$1")" ] && ! grep -q "effort: .low." "$1" && echo same' _ "$wf"
wrong=""
for pair in benchmark:bench checker:checker contributor:contributor merger:merger planner:planner quality-reviewer:quality retrospective:close runner:resume runner:record security-reviewer:security; do
  if grep -q -E '^model: ' "$agents/${pair%%:*}.md"; then tier=agent; else tier=session; fi
  case "$(profile_of "${pair#*:}")" in "$tier"/*) ;; *) wrong="$wrong ${pair#*:}" ;; esac
done
expect "calibration: the agent tier is the agent files' model lines" 0 "^none$" echo "${wrong:-none}"
# cheap-tier: the resume and record starts run as the runner, whose agent
# file names the cheapest tier (the checker's), at low effort.
expect "calibration: the resume and record starts run as the runner" 0 "^agent/low agent/low 1 1 same$" \
  sh -c 'echo "$1 $(grep -c "calibrate(.resume., { agentType: .runner., " "$2") $(grep -c "calibrate(.record., { agentType: .runner., " "$2") $([ "$(grep "^model: " "$3/runner.md")" = "$(grep "^model: " "$3/checker.md")" ] && echo same)"' _ "$(profile_of resume) $(profile_of record)" "$wf" "$agents"
expect "calibration: the security reviewer keeps the session's tier and effort" 0 "^session/session$" profile_of security
# By the user's decisions (docs/goals.md, Calibration), the contributor and
# close starts run on their agent files' tier at high effort, both files
# naming the same tier; the planner, quality, and security starts keep the
# session's.
expect "calibration: the contributor runs on its agent file's tier at high effort" 0 "^agent/high$" profile_of contributor
expect "calibration: the close start runs on the retrospective's agent file's tier at high effort, the tier of the contributor's file" 0 "^agent/high same$" \
  sh -c 'echo "$1 $([ "$(grep "^model: " "$2/retrospective.md")" = "$(grep "^model: " "$2/contributor.md")" ] && echo same)"' _ "$(profile_of close)" "$agents"
# By the user's decision of 2026-11-22, the contributor's file itself carries
# the high effort beside its model line, so the tier and effort hold even if
# the workflow changes (planner-loop).
expect "calibration: the contributor's agent file carries a model line and the high effort in its frontmatter" 0 "^1 1 1$" \
  sh -c 'fm=$(sed -n "2,/^---\$/p" "$1/contributor.md"); echo "$(printf "%s\n" "$fm" | grep -c "^model: [a-z]*\$") $(printf "%s\n" "$fm" | grep -c "^effort: high\$") $(printf "%s\n" "$fm" | grep -c "^effort: ")"' _ "$agents"
judged=""
for kind in planner quality security; do
  judged="$judged $kind=$(profile_of "$kind" | cut -d/ -f1)"
done
expect "calibration: the planner, quality, and security starts keep the session's tier" 0 "^ planner=session quality=session security=session$" echo "$judged"

# ------------------------------------------------------------ workflow helpers
# The workflows' pure helpers, run by node (which make doctor requires for
# OpenSpec): js FILE NAMES EXPRESSION prints EXPRESSION as JSON after the
# named top-level functions and one-line constants of FILE.
js() {
  file=$1 names=$2 expr=$3
  {
    for n in $names; do
      awk -v n="$n" 'index($0, "function " n "(") == 1 || index($0, "async function " n "(") == 1 { on = 1 }
        on { print; if ($0 == "}") exit; next }
        index($0, "const " n " = ") == 1 { print; exit }' "$file"
    done
    printf 'Promise.resolve(%s).then((r) => console.log(JSON.stringify(r)))\n' "$expr"
  } | node -
}
work_js() {
  js "$wf" "CONTINUES continuation workLeft reviewLeft combineReviews pushedHead PUSHING keepPushed pushedHint packagedPr packageStep" "$1"
}
calib_js() {
  js "$wf" "SIZES CHANGE CALIBRATION PROFILE calibrated criticalOf restoreRouting criticalRule calibrate escalate restoreCalibration usage firstPass closingFigures metricLine" "(globalThis.critical = '', globalThis.escalated = false, globalThis.qualityReview = '', globalThis.selfFix = 0, $1)"
}
# The resume start's run state (resume-state-object, 2026-11-23): the result
# carries it as an object, so the result check rejects a malformed answer; a
# string left over (a replayed result) keeps its leading object, and a state
# still unreadable restarts the start once, then stops with its error.
resume_js() {
  js "$wf" "leadingObject readResumed resumeState" "$1"
}
resume_bad='{\"change\": \"c\", \"branch\": \"bugfix/c\"}\n</state_json>\n<parameter name=\"reason\">x'
expect "resume: the state object of a result is read as it is" 0 '^\{"state":\{"change":"c","branch":"bugfix/c"\},"error":""\}$' \
  resume_js "readResumed({ status: 'done', state: { change: 'c', branch: 'bugfix/c' } })"
expect "resume: the 2026-11-23 output, the run state then a closing tag and a parameter fragment, reads as the same state" 0 '^\{"state":\{"change":"c","branch":"bugfix/c"\},"error":""\}$' \
  resume_js "readResumed({ status: 'done', state_json: \"$resume_bad\" })"
expect "resume: a state whose strings hold braces and quotes keeps its whole object" 0 '^\{"state":\{"change":"c","note":"a } \\"b\\" \{"\},"error":""\}$' \
  resume_js "readResumed({ state_json: '{\"change\": \"c\", \"note\": \"a } \\\\\"b\\\\\" {\"} trailing' })"
expect "resume: unreadable results give an error, never a throw" 0 '^\[true,true,true,true\]$' \
  resume_js "[readResumed({ state_json: 'no object' }).error !== '', readResumed({ state: [1] }).error !== '', readResumed({ state: { branch: 'b' } }).error !== '', readResumed({ state_json: '{\"change\": ' }).error !== '']"
expect "resume: a malformed first answer is read, the start running once" 0 '^\[1,"c",""\]$' \
  resume_js "(async () => { let n = 0; const r = await resumeState(async (extra) => { n++; return { status: 'done', head: 'h', state_json: \"$resume_bad\" } }); return [n, r.state.change, r.error] })()"
expect "resume: an unreadable first answer starts the resume once more with a note and goes on with the second" 0 '^\[2,"c","",true\]$' \
  resume_js "(async () => { const extras = []; const r = await resumeState(async (extra) => { extras.push(extra); return extras.length === 1 ? { status: 'done', state_json: 'garbage' } : { status: 'done', state: { change: 'c' } } }); return [extras.length, r.state.change, r.error, extras[1].includes('could not be read')] })()"
expect "resume: two unreadable answers stop with the error after exactly two starts" 0 '^\[2,null,true\]$' \
  resume_js "(async () => { let n = 0; const r = await resumeState(async (extra) => { n++; return { status: 'done', state_json: 'garbage' } }); return [n, r.state, r.error.includes('not JSON')] })()"
expect "resume: a stopped first result is returned at once, no second start" 0 '^\[1,"no repo",""\]$' \
  resume_js "(async () => { let n = 0; const r = await resumeState(async (extra) => { n++; return { status: 'stopped', reason: 'no repo' } }); return [n, r.resume.reason, r.error] })()"
expect "resume: the schema carries the state as an object the result check validates, and the phase reads it through resumeState, parsing no string itself" 0 '^1 0 1 1$' \
  sh -c 'echo "$(grep -c "^    state: { type: .object., additionalProperties" "$1") $(grep -c "state_json: { type" "$1") $(grep -c "await resumeState(" "$1") $(grep -c "^  state = resumed.state$" "$1")"' _ "$wf"
expect "workflow: calibrate passes a low effort and records the profile" 0 '^\[[{]"schema":1,"effort":"low"[}],[{]"schema":1[}],[{]"checker":"agent/low","planner":"session/session"[}]\]$' \
  calib_js "[calibrate('checker', { schema: 1 }), calibrate('planner', { schema: 1 }), calibrated]"
expect "workflow: the metric line carries the profiles" 0 ' calib[.]checker=agent/low calib[.]contributor=agent/high calib[.]security=session/session"$' \
  calib_js "(() => { rework = 0; extra = 0; stopKind = 'none'; ciMinutes = null; ciWaitCalls = null; estimate = ''; planned = null; state = { change: 'c' }; calibrate('checker', {}); calibrate('contributor', {}); calibrate('security', {}); return metricLine() })()"
expect "workflow: a restart restores the recorded profiles of the kinds not used yet, a medium effort among them" 0 '^[{]"planner":"session/session","record":"session/low","bench":"agent/medium"[}]$' \
  calib_js "(() => { calibrate('planner', {}); return restoreCalibration({ 'metric.calib.record': 'session/low', 'metric.calib.planner': 'agent/low', 'metric.calib.checker': 'agent/max', 'metric.calib.merger': 'cheap/low', 'metric.rework': '1', 'metric.calib.bench': 'agent/medium' }, calibrated) })()"
# Tier routing (contributor-tier-fixed, the user's decision of 2026-11-22): no
# contributor start runs on the session's model; a normal, a critical (the
# plan's rule), a large-estimate, and an escalated run each start it at
# agent/high with the high effort and no model option.
expect "routing: a normal, critical, large-estimate, and escalated contributor start each carries the high effort, agent/high, and no model" 0 '^\[\["high","high","high","high"\],\["agent/high","agent/high","agent/high","agent/high"\],\[null,null,null,null\],null\]$' \
  calib_js "(() => { estimate = 'medium'; const a = calibrate('contributor', {}); const pa = calibrated.contributor; critical = 'b'; const b = calibrate('contributor', {}); const pb = calibrated.contributor; critical = ''; estimate = 'large'; const d = calibrate('contributor', {}); const pd = calibrated.contributor; estimate = 'medium'; escalated = true; const e = calibrate('contributor', {}); const pe = calibrated.contributor; escalated = false; const q = calibrate('quality', {}); const m = (o) => o.model === undefined ? null : o.model; return [[a.effort, b.effort, d.effort, e.effort], [pa, pb, pd, pe], [m(a), m(b), m(d), m(e)], m(q)] })()"
expect "routing: the close start runs at agent/high with the high effort and no model, the security start unchanged" 0 '^\["agent/high","high",null,"session/session",null\]$' \
  calib_js "(() => { const c = calibrate('close', {}); const pc = calibrated.close; const s = calibrate('security', {}); return [pc, c.effort, c.model === undefined ? null : c.model, calibrated.security, s.effort === undefined ? null : s.effort] })()"
expect "routing: escalate runs once and notes once, the contributor keeping agent/high" 0 '^\[false,true,"agent/high",1\]$' \
  calib_js "(() => { estimate = 'medium'; critical = ''; escalated = false; globalThis.notes = []; globalThis.head = 'a'; globalThis.state = { change: 'c' }; globalThis.note = (l) => {}; globalThis.queue = (l) => notes.push(l); const before = escalated; escalate('a self-check mismatch'); escalate('a start returned no result'); return [before, escalated, calibrate('contributor', {}) && calibrated.contributor, notes.length] })()"
expect "routing: a critical run records its rule, and its escalation is noted and recorded, the profile unchanged" 0 ' critical=b escalated=1 .*1 agent/high"$' \
  calib_js "(() => { rework = 0; extra = 0; stopKind = 'none'; ciMinutes = null; ciWaitCalls = null; estimate = 'small'; planned = null; state = { change: 'c' }; critical = 'b'; escalated = false; globalThis.notes = []; globalThis.head = 'a'; globalThis.note = (l) => {}; globalThis.queue = (l) => notes.push(l); escalate('x'); calibrate('contributor', {}); return metricLine() + ' ' + notes.length + ' ' + calibrated.contributor })()"
expect "routing: criticalOf reads a plan value and a queue item's rule, and rejects the rest" 0 '^\[\{"rule":"b","path":"tools/rules.sh"\},\{"rule":"a","path":"carat/x.rb"\},null,null,null,null\]$' \
  calib_js "[criticalOf('b tools/rules.sh'), criticalOf('(T0 pipeline, estimated medium, critical a carat/x.rb), why'), criticalOf('b tools/a.sh tools/b.sh'), criticalOf('f tools/a.sh'), criticalOf('see the guards'), criticalOf('')]"
expect "routing: restoreRouting restores the rule and the escalation, and drops bad values" 0 '^\["b",true,"",false\]$' \
  calib_js "(() => { restoreRouting({ 'metric.critical': 'b', 'metric.escalated': '1' }); const a = [critical, escalated]; restoreRouting({ 'metric.critical': 'x tools' }); return a.concat([critical, escalated]) })()"
expect "quality step: the metric line keeps the contributor's quality review and no quality rounds" 0 ' quality_review=2/1/1"$' \
  calib_js "(() => { rework = 0; extra = 0; stopKind = 'none'; ciMinutes = null; ciWaitCalls = null; estimate = ''; planned = null; state = { change: 'c' }; qualityReview = '2/1/1'; const l = metricLine(); return l.includes('quality_blocked') ? 'blocked rounds' : l })()"
expect "routing: the planner and the goals name the critical rules" 0 '^1 1$' \
  sh -c 'echo "$(grep -c "critical. (.LETTER PATH." "$1/planner.md") $(grep -c "^## Critical changes\$" "$2/docs/goals.md")"' _ "$agents" "$here/.."
# A delivery's planner writes its own plan directory, and its package step
# runs history, groom, then plan-apply for its lane (parallel-lanes,
# planner-loop): groom applies a waiting sprint plan once.
plan_js() {
  js "$wf" "planDir packagePlan" "$1"
}
expect "workflow: two deliveries' planners write separate plan directories" 0 '^\["build/plan/a/","build/plan/b/"\]$' \
  plan_js "[planDir('a'), planDir('b')]"
expect "workflow: a package start runs groom when a sprint plan waits, after history and before plan-apply" 0 '^\[true,true,true,true\]$' \
  plan_js "(p => [p.includes('plan-apply c'), p.includes('history c'), /run_state[.]sh groom c., which applies a waiting sprint plan once/.test(p), p.indexOf('history c') < p.indexOf('groom c') && p.indexOf('groom c') < p.indexOf('plan-apply c')])(packagePlan({ change: 'c' }, 1))"
expect "workflow: an unplanned package step copies no plan and runs history and groom" 0 '^\[false,true,true,false\]$' \
  plan_js "(p => [p.includes('plan-apply c'), p.includes('history c'), p.includes('groom c'), /records change|never run groom/.test(p)])(packagePlan({ change: 'c' }, 0))"
# The check runs in a start of the checker file's Mode: run, whose lines
# the workflow builds; the checker reads a log only on a failed stage
# (pipeline-diet-b cut 3).
check_js() {
  js "$wf" "checkVerdict checkerNeeded checkLines checkRunTask" "(() => { globalThis.head = 'abc1234'; return $1 })()"
}
expect "workflow: a passing check starts no checker relay" 0 '^\[false,false,false\]$' \
  check_js "['check: every stage passed at abc1234', 'run_state: check: refused: the tracked tree is dirty', 'check: stage test-run killed at abc1234; read build/stages/c/test-run.log'].map((l) => checkerNeeded(checkVerdict(l)))"
expect "workflow: a failed stage starts the checker to read its log" 0 '^true$' \
  check_js "checkerNeeded(checkVerdict('check: stage lint failed at abc1234; read build/stages/c/lint.log'))"
# lane-isolation: an escaped check, every stage at exit 0 and files
# outside its clone changed, starts no checker, no fix round, and reruns.
expect "workflow: an escaped check starts no checker relay and reruns with no fix round" 0 '^\[false,"escaped","none","rerun"\]$' \
  js "$wf" "COMMIT sameCommit settled SETTLED checkVerdict checkerNeeded RERUN_WORDS checkOutcome" "(() => { globalThis.head = 'abc1234'; const l = 'check: stage none escaped at abc1234; read build/stages/c/check.log'; const v = checkVerdict(l); return [checkerNeeded(v), v.kind, v.stage, checkOutcome(l, 'abc1234', '')] })()"
expect "workflow: the check lines run spent and bench only after the check" 0 '^\["sh tools/run_state[.]sh metric c rework=0; sh tools/run_state[.]sh check c abc1234","sh tools/run_state[.]sh spent c; sh tools/run_state[.]sh bench c","",true,true\]$' \
  check_js "(l => [l.check, l.passed, l.moved, checkRunTask(l).indexOf(l.check) < checkRunTask(l).indexOf('Only when that line begins'), checkRunTask(l).includes('read nothing else')])(checkLines('c', 'abc1234', '', 'sh tools/run_state.sh metric c rework=0'))"
expect "guard: the checker's run start may run the check lines" 0 "^$" guard read 'sh tools/run_state.sh metric c rework=0; sh tools/run_state.sh check c abc1234; sh tools/run_state.sh spent c; sh tools/run_state.sh bench c; sh tools/run_state.sh moved c abc1234'
# cache-reuse: the runner's carried command and the workflow's use of it.
expect "guard: the runner may run carried with a change and a commit" 0 "^$" guard runner 'sh tools/run_state.sh carried c abc1234'
expect "guard: the runner refuses carried without a commit" 2 "carried other than CHANGE COMMIT" guard runner 'sh tools/run_state.sh carried c'
expect "guard: the runner refuses carried with a non-commit" 2 "carried other than CHANGE COMMIT" guard runner 'sh tools/run_state.sh carried c main'
expect "guard: the benchmark may check and save the stored figures of main" 0 "^$" guard read 'sh tools/run_state.sh base-figures c; sh tools/run_state.sh base-figures c save'
expect "workflow: a carried head asks for the carried check only on the contributor's backing at the head, with no settle or moved line" 0 '^\[true,false,false,false,false,false\]$' \
  js "$wf" "COMMIT sameCommit carryWanted" "[carryWanted({ at: 'abc1234' }, 'abc1234', 'abc1234', '', ''), carryWanted(null, 'abc1234', 'abc1234', '', ''), carryWanted({ at: 'abc1234' }, 'def5678', 'abc1234', '', ''), carryWanted({ at: 'abc1234' }, 'abc1234', 'abc1234', 'fff1234', ''), carryWanted({ at: 'abc1234' }, 'abc1234', 'abc1234', '', 'fff1234'), carryWanted({ at: 'def5678' }, 'def5678', 'abc1234', '', '')]"
expect "workflow: a carried result stands in for the checker's, with its budget, bench result, and report" 0 '^\{"verdict":"check: every stage passed at abc1234","budget":"under: 1 output tokens so far","bench_same":true,"moved":"","bench_report":\["bench: same allocations and rounds as the history row of prev"\]\}$' \
  js "$wf" "COMMIT sameCommit CARRIED_FIRST carriedRun" "carriedRun('carried: every stage passed at abc1234; no stage ran\nspent: under: 1 output tokens so far\nbench: same allocations and rounds as the history row of prev\ncarried: bench same\n', 'abc1234')"
expect "workflow: a carried line for another commit, or with no bench result, is no carry" 0 '^\[null,null,null\]$' \
  js "$wf" "COMMIT sameCommit CARRIED_FIRST carriedRun" "[carriedRun('carried: every stage passed at def5678; no stage ran\ncarried: bench same', 'abc1234'), carriedRun('carried: every stage passed at abc1234; no stage ran\nspent: x', 'abc1234'), carriedRun('carried: no: stage a has no pass record', 'abc1234')]"
expect "workflow: the carried check runs before the checker start, which runs only when it is not carried" 0 '^yes$' \
  sh -c "awk '/carryWanted\\(claimedPass/ { a = NR } /if \\(!c\\) c = await measured\\(.check., \\(\\) => agent/ { b = NR } END { print (a > 0 && b > a) ? \"yes\" : \"no\" }' '$wf'"
# bench-skip-nonruby (the user's decision of 2026-11-23): a diff with no Ruby
# code records the benchmark review passed with no benchmark start; any other
# diff, or a fact not read as no at the check's clean head, keeps the gate.
bench_js() {
  js "$wf" "COMMIT sameCommit noRubyAt benchWithoutRuby" "(async () => {
    globalThis.head = 'bbbbbbbbbbbb'; globalThis.recorded = []; globalThis.starts = 0; globalThis.checked = true; globalThis.lane = { head: 'bbbbbbbbbbbb', dirty: 0, ruby: 'no' }
    globalThis.doneAtHead = (n) => n === 'check' && checked
    globalThis.laneHead = async () => lane
    globalThis.verdict = (g, p) => recorded.push('verdict ' + g + ' ' + p)
    globalThis.note = (l) => recorded.push('note ' + l)
    globalThis.reviewed = (k, p, c, n) => recorded.push('review ' + k + ' ' + p + ' ' + c + ' ' + n.blocking)
    globalThis.agent = async () => { starts++; return null }
    $1
  })()"
}
expect "workflow: a docs-and-tools-only diff records the bench review passed at the head, noting no Ruby code changed, and starts no agent" 0 '^\{"ran":true,"starts":0,"recorded":\["verdict bench true","note benchmark at bbbbbbbbbbbb: no Ruby code changed [(]no file under carat/, bin/, bench/, config/, or tools/spinel/, no carat.rb, Makefile, or tools/metrics.sh[)]; no agent","review bench true bbbbbbbbbbbb 0"\]\}$' \
  bench_js "const ran = await benchWithoutRuby(); return { ran, starts, recorded }"
expect "workflow: a diff touching carat/, bin/, bench/, or config/ (ruby yes) records nothing and keeps the benchmark gate" 0 '^\{"ran":false,"recorded":\[\]\}$' \
  bench_js "lane = { head: 'bbbbbbbbbbbb', dirty: 0, ruby: 'yes' }; const ran = await benchWithoutRuby(); return { ran, recorded }"
expect "workflow: an unknown or unparsed ruby fact, a dirty or unread lane, another head, or a check not at the head keeps the gate" 0 '^\[false,false,false,false,false,false\]$' \
  bench_js "const out = []; for (const l of [{ head: 'bbbbbbbbbbbb', dirty: 0, ruby: 'unknown' }, { head: 'bbbbbbbbbbbb', dirty: 1, ruby: 'no' }, { head: 'bbbbbbbbbbbb', dirty: -1, ruby: 'no' }, { head: 'cccccccccccc', dirty: 0, ruby: 'no' }, { head: '', dirty: -1, ruby: 'unknown' }]) { lane = l; out.push(await benchWithoutRuby()) } lane = { head: 'bbbbbbbbbbbb', dirty: 0, ruby: 'no' }; checked = false; out.push(await benchWithoutRuby()); return out"
expect "workflow: the no-Ruby record stands in the Benchmark phase after the equal-figures branch and before the benchmark agent start" 0 '^yes$' \
  sh -c "awk '/benchSameAt && benchSameAt === state/ { a = NR } /else if \\(!\\(await benchWithoutRuby\\(\\)\\)\\) \\{/ { b = NR } /agentType: .benchmark./ { c = NR } END { print (a > 0 && b > a && c > b) ? \"yes\" : \"no\" }' '$wf'"
# An advisory-only round whose fix changed only records stands on the
# check, security, and bench passes of the commit it started from; no
# review runs (review-lite).
settle_js() {
  js "$wf" "COMMIT CHANGE SQUASH CLOSABLE passedAt sameCommit settleFrom SETTLED settled settleBase checkVerdict RERUN_WORDS checkOutcome inPlaceRound settleAfter settleRound SETTLES settledAtHead doneAtHead reviewedAtHead queue settledTesting narrowedFrom checkLines checkRunTask" "(() => { globalThis.head = 'def5678'; globalThis.state = { change: 'c' }; globalThis.pending = []; globalThis.notes = []; globalThis.log = () => {}; globalThis.note = (l) => notes.push(l); globalThis.settledRound = null; globalThis.ran = { 'phase.check': 'abc1234', 'review.security': 'pass abc1234', 'review.bench': 'pass abc1234' }; return $1 })()"
}
expect "workflow: an advisory-only round settles from the commit of the check, security, and bench passes" 0 '^"abc1234"$' \
  settle_js "settleFrom(ran, ['quality advisory a.rb:1 a name; fix: rename'])"
expect "workflow: a round offering a security finding keeps the security review" 0 '^\["","",""\]$' \
  settle_js "[settleFrom(ran, ['security Low (5) a.sh:1 t; fix: f']), settleFrom({ ...ran, 'review.security': 'pass 0123456' }, []), settleFrom({ ...ran, 'review.bench': '' }, [])]"
expect "workflow: a settled line naming the head skips the check" 0 '^\[true,true\]$' \
  settle_js "[settled('settled: only records changed from abc1234 to def5678: openspec/changes/c/tasks.md', head, 'abc1234'), settled('run_state: settled: only records changed from abc1234def0 to def5678abc0: docs/findings/c.md', head, 'abc1234')]"
expect "workflow: a line naming code changed runs the check" 0 '^\[false,false,false,false\]$' \
  settle_js "[settled('unsettled: tools/x.sh changed since abc1234 outside the records; run the full round', head, 'abc1234'), settled('check: every stage passed at def5678', head, 'abc1234'), settled('settled: only records changed from abc1234 to 0123456: a', head, 'abc1234'), settled('settled: only records changed from 0123456 to def5678: a', head, 'abc1234')]"
expect "workflow: a settled round skips the check, security, and bench, runs no review, and records the skip" 0 '^\[false,false,true,true,true,"sh tools/run_state[.]sh note c settled-round \\"advisory-only round at def5678: only records changed since abc1234, where the check, the security review, and the benchmark passed; none of them rerun\\"",true,false\]$' \
  settle_js "(() => { const before = [doneAtHead('check'), reviewedAtHead('security')]; settleRound('abc1234'); const after = [doneAtHead('check'), reviewedAtHead('security'), reviewedAtHead('bench'), pending[0], CLOSABLE.test(pending[0])]; head = '0123456'; return before.concat(after, [doneAtHead('check')]) })()"
expect "workflow: the check start runs settled first only in an advisory-only round" 0 '^\["sh tools/run_state[.]sh metric c rework=1; sh tools/run_state[.]sh settled c abc1234","sh tools/run_state[.]sh check c abc1234",true,true,"",false\]$' \
  settle_js "(() => { const l = checkLines('c', 'abc1234', '', 'sh tools/run_state.sh metric c rework=1', 'abc1234'); const t = checkRunTask(l); const plain = checkLines('c', 'abc1234', '', ''); return [l.settle, l.check, t.indexOf(l.settle) < t.indexOf(l.check), t.includes('when it exits 0, return its last line, verbatim, as verdict, and run nothing else'), plain.settle, checkRunTask(plain).includes('settled')] })()"
expect "guard: the checker's run start may run the settle line with the run's figures" 0 "^$" guard read 'sh tools/run_state.sh metric c rework=1; sh tools/run_state.sh settled c abc1234'
expect "workflow: a blocking round never settles" 0 '^\["with","with","with","alone","abc1234"\]$' \
  settle_js "[inPlaceRound(true, 1, 0, 3), inPlaceRound(true, 2, 1, 3), inPlaceRound(true, 1, 2, 3), inPlaceRound(false, 1, 0, 3), settleFrom(ran, ['quality advisory a.rb:1 a name; fix: rename'])]"
expect "workflow: only the advisory round's fix asks the next check to settle" 0 '^\["abc1234","","",""\]$' \
  settle_js "[settleAfter('abc1234', 'abc1234', 'def5678'), settleAfter('abc1234', 'abc1234', 'abc1234'), settleAfter('', 'abc1234', 'def5678'), settleAfter('abc1234', 'abc1234', '')]"
expect "workflow: the check verdict settles, reruns, or stands, never settling after a moved main" 0 '^\["settled","check","check","rerun","rerun","rerun","abc1234",""\]$' \
  settle_js "(() => { const ok = 'settled: only records changed from abc1234 to def5678: a'; return [checkOutcome(ok, head, 'abc1234'), checkOutcome('check: every stage passed at def5678', head, 'abc1234'), checkOutcome('check: stage lint failed at def5678; read build/stages/c/lint.log', head, ''), checkOutcome(ok, head, settleBase('0123456', 'abc1234')), checkOutcome('check: every stage passed at abc1234', head, ''), checkOutcome('check: stage test-run killed at def5678; read build/stages/c/test-run.log', head, ''), settleBase('', 'abc1234'), settleBase('0123456', 'abc1234')] })()"
expect "workflow: the package step names the settled commit for Testing" 0 '^\["",true\]$' \
  settle_js "(() => { const none = settledTesting(); settleRound('abc1234'); return [none, settledTesting().includes('in Testing name each at abc1234, never at the head')] })()"
expect "workflow: a full round after a settled one names no settled commit for Testing" 0 '^""$' \
  settle_js "(() => { settleRound('abc1234'); head = '0123456'; return settledTesting() })()"
# The pull request text review (delivery-guards): a pr.md claiming work the
# diff lacks, or the proposal's Out of scope moved out, blocks and goes back
# to the body rewrite; a clean one, and a missing result, do not.
expect "workflow: a pull request text claiming out-of-scope work is blocked" 0 '^\[true,"",null,"unchecked","pass","rewrite","stop",true,true\]$' \
  js "$wf" "prTextTask prTextBlocks prTextStep" "[prTextBlocks({ blocking: ['Changes bullet 4 claims command-line styling; the diff has none'], advisory: [] }).includes('claims what the diff does not contain'), prTextBlocks({ blocking: [], advisory: [] }), prTextBlocks(null), prTextStep(0, null), prTextStep(0, ''), prTextStep(0, 'x'), prTextStep(1, 'x'), prTextTask('c').includes('Out of scope'), prTextTask('c').includes('git diff origin/main...HEAD')]"
# Fix in place (pipeline-diet-b cut 4b): the findings of the change's files
# ride with the blocking ones, or get a round of their own with a round to
# spare, are re-reviewed at the new head, and leave the hand-over only when
# a reviewer confirms them fixed.
place_js() {
  js "$wf" "inPlaceRound inPlaceTask inPlaceCheck confirmInPlace offer findings handOver passedAt" "(() => { globalThis.state = { change: 'c' }; globalThis.offered = new Set(); globalThis.fixedInPlace = new Set(); globalThis.awaiting = []; globalThis.handed = new Set(); globalThis.backlog = ['security Low (6) a.sh:3 t; fix: f', 'security Low (5) b.sh:1 u; fix: g']; return $1 })()"
}
expect "workflow: findings in place ride with the blocking ones" 0 '^"with"$' place_js "inPlaceRound(true, 2, 2, 3)"
expect "workflow: findings in place get a round of their own only with a round to spare" 0 '^\["alone","alone","record","none"\]$' \
  place_js "[inPlaceRound(false, 2, 0, 3), inPlaceRound(false, 2, 1, 3), inPlaceRound(false, 2, 2, 3), inPlaceRound(false, 0, 0, 3)]"
expect "workflow: each finding fixed in place is a task of tasks.md" 0 '^\[true,true,true\]$' \
  place_js "(t => [t.includes(\"a task of the change's tasks.md\"), t.includes('adds no behavior'), t.endsWith('- security Low (6) a.sh:3 t; fix: f')])(inPlaceTask(['security Low (6) a.sh:3 t; fix: f']))"
expect "workflow: a fix-in-place round runs the check and security again at its head" 0 '^\[true,true,false,false,true\]$' \
  place_js "(() => { const ran = { 'phase.check': 'abc1234', 'review.security': 'pass abc1234' }; offer(findings(), true); const keys = ['phase.check', 'review.security']; return keys.map((k) => passedAt(ran, k, 'abc1234')).concat(keys.map((k) => passedAt(ran, k, 'def5678')), [inPlaceCheck().includes('- security Low (5) b.sh:1 u; fix: g')]) })()"
expect "workflow: a finding confirmed fixed in place leaves the hand-over" 0 '^\["security Low [(]5[)] b[.]sh:1 u; fix: g"\]$' \
  place_js "(() => { offer(findings(), true); confirmInPlace(['security Low (6) a.sh:3 t; fix: f', 'not offered']); return handOver() })()"
# Each delivery runs in its own worktree, its merge gates a worktree under
# the lane's own tmp/, so two never share one (parallel-lanes-b).
lane_js() {
  js "$wf" "MERGE_GATES PINNED_GIT ORIGIN_IDS laneDir mergeGatesDir originCheck mergeRecords mergeLines intro" "(() => { globalThis.metricLine = () => ''; globalThis.ran = {}; globalThis.head = 'abc1234'; globalThis.state = { change: 'a', branch: 'chore/a' }; return $1 })()"
}
# The guard admits the green line exactly as mergeLines builds it, its
# JSON string handed to the hook's JSON as it is.
expect "guard: merger runs the green line the workflow builds" 0 "^$" \
  guard merger "$(lane_js "mergeLines('abc1234').green" | sed 's/^"//; s/"$//')"
expect "workflow: two concurrent deliveries' merge-gates paths are distinct" 0 '^\["tmp/[.]lane-a/tmp/[.]merge-gates","tmp/[.]lane-b/tmp/[.]merge-gates"\]$' \
  lane_js "[mergeGatesDir('a'), mergeGatesDir('b')]"
expect "workflow: the green line runs the merge gates in the delivery's worktree" 0 '^\[true,true\]$' \
  lane_js "(g => [g.startsWith('cd tmp/.lane-a && '), g.includes('worktree add -q --detach tmp/.merge-gates origin/main')])(mergeLines().green)"
expect "workflow: the green line hashes every object after the add and before the merge gates" 0 '^true$' \
  lane_js "mergeLines().green.includes('worktree add -q --detach tmp/.merge-gates origin/main && ' + PINNED_GIT + ' fsck --no-dangling --no-progress origin/main && ')"
expect "workflow: the green line checks the copy's content after the fsck and before the merge gates" 0 '^true$' \
  lane_js "mergeLines().green.includes(' fsck --no-dangling --no-progress origin/main && ' + PINNED_GIT + ' -C tmp/.merge-gates read-tree origin/main && ' + PINNED_GIT + ' -C tmp/.merge-gates diff --quiet && ')"
# diff --quiet ignores an untracked file, which the merge gates could read:
# the line then lists the copy's untracked and ignored files and stops on
# any (merge-path-lows); run here on a copy with one planted.
expect "workflow: the green line checks the copy for untracked files before the merge gates" 0 '^true$' \
  lane_js "mergeLines().green.includes(' -C tmp/.merge-gates diff --quiet && ' + PINNED_GIT + \" -C tmp/.merge-gates ls-files --others | wc -c | grep -q -x -E ' *0' && CHANGE=a \")"
untracked_step() {
  step=$(lane_js "mergeLines().green" | sed 's/^"//; s/"$//; s/\\"/"/g' | sed -n 's/.* diff --quiet && \(.* ls-files --others | wc -c | grep -q -x -E .\{5\}\) && CHANGE=.*/\1/p')
  [ -n "$step" ] || { echo "no step"; return 2; }
  rm -rf "$work/untracked" && mkdir -p "$work/untracked/tmp/.merge-gates" && cd "$work/untracked/tmp/.merge-gates" &&
    git_q init -q . && echo a > a && git_q add a && git_q commit -q -m a && cd "$work/untracked" || return 2
  sh -c "$step" && echo clean
  echo b > tmp/.merge-gates/build.log
  sh -c "$step" || echo stopped
}
untracked_run() { untracked_step | tr "\n" " "; }
expect "workflow: the green line's untracked check passes a clean copy and stops on a planted file" 0 '^clean stopped $' untracked_run
# A loose object branch code planted under the id of the blob of a later
# main's tools/gates.sh, which a small fetch keeps (objplant-lane): the
# green line from its fetch on, as the workflow builds it, stops at the
# fsck before main's merge gates, though the worktree add wrote the
# planted text; over a clean store (objplant-clean) it runs main's gates.
back=$PWD
green_tail=$(lane_js "(g => g.slice(g.indexOf(PINNED_GIT + ' fetch')))(mergeLines('abc1234').green)" | sed 's/^"//; s/"$//; s/\\"/"/g; s/\\\\/\\/g')
cd "$work" || exit 1
rm -rf objplant-origin.git objplant-lane objplant-clean
git_q init -q --bare objplant-origin.git
fresh objplant-main
git_q push -q "$work/objplant-origin.git" HEAD:refs/heads/main 2>/dev/null
git_q clone -q "$work/objplant-origin.git" "$work/objplant-lane" 2>/dev/null
echo "echo main gates" > tools/gates.sh
commit "chore: gates"
git_q push -q "$work/objplant-origin.git" HEAD:refs/heads/main 2>/dev/null
git_q clone -q "$work/objplant-origin.git" "$work/objplant-clean" 2>/dev/null
cd "$work/objplant-lane" || exit 1
real=$(printf 'echo main gates\n' | git hash-object --stdin)
fake=$(printf 'echo planted\n' | git hash-object -w --stdin)
mkdir -p ".git/objects/$(echo "$real" | cut -c1-2)"
cp ".git/objects/$(echo "$fake" | cut -c1-2)/$(echo "$fake" | cut -c3-)" ".git/objects/$(echo "$real" | cut -c1-2)/$(echo "$real" | cut -c3-)"
expect "workflow: the green line runs main's merge gates over a clean store" 0 '^main gates$' sh -c 'cd "$1" && sh -c "$2"' _ "$work/objplant-clean" "$green_tail"
expect "workflow: a planted loose object stops the green line before the merge gates" 3 'mismatch' sh -c 'cd "$1" && sh -c "$2"' _ "$work/objplant-lane" "$green_tail"
expect "workflow: the stopped line's worktree add wrote the planted text" 0 '^echo planted$' cat "$work/objplant-lane/tmp/.merge-gates/tools/gates.sh"
# A refs/replace entry pointing the blob of main's tools/gates.sh at a
# valid planted blob, which fsck ignores (replace-lane): the green line
# stops before the worktree add; without its refs/replace check the
# pinned --no-replace-objects still runs main's gates, and with neither
# the planted script would run as main's merge gates.
cd "$work" || exit 1
rm -rf replace-lane
git_q clone -q "$work/objplant-origin.git" "$work/replace-lane" 2>/dev/null
cd "$work/replace-lane" || exit 1
fake=$(printf 'echo planted\n' | git hash-object -w --stdin)
git_q update-ref "refs/replace/$real" "$fake"
no_check=$(printf %s "$green_tail" | sed 's/ && [^&]*for-each-ref [^&]*//')
neither=$(printf %s "$no_check" | sed 's/ --no-replace-objects//g')
expect "workflow: a refs/replace entry stops the green line before the worktree add" 1 '^$' sh -c 'cd "$1" && sh -c "$2"' _ "$work/replace-lane" "$green_tail"
expect "workflow: the line stopped by a refs/replace entry added no merge-gates worktree" 1 '' test -e "$work/replace-lane/tmp/.merge-gates"
expect "workflow: the pinned git ignores a refs/replace entry and runs main's merge gates" 0 '^main gates$' sh -c 'cd "$1" && sh -c "$2"' _ "$work/replace-lane" "$no_check"
rm -rf "$work/replace-lane/tmp/.merge-gates"
git -C "$work/replace-lane" worktree prune
expect "workflow: an unpinned git would run the replaced gates past fsck" 0 '^echo planted$' sh -c 'cd "$1" && sh -c "$2" >/dev/null 2>&1; cat tmp/.merge-gates/tools/gates.sh' _ "$work/replace-lane" "$neither"
# A git first on the PATH (race-bin) stands in for what the store and the
# copy can meet between the line's commands, STUB_MODE choosing: eachref
# fails for-each-ref, which printed nothing for wc to count as 0 ("The
# green line's refs/replace check fails open when for-each-ref errors");
# swapback puts the true object back over the planted one as the fsck
# starts, which then passes though the add wrote the planted text ("The
# merge gates' fsck misses an object swapped back after the worktree
# add"); rewrite writes the copy's gates.sh once the fsck passed ("The
# merge gates' worktree file can be rewritten on disk after the fsck").
# Each stops the line before main's merge gates, which the old line ran.
# They run after the cases above, reusing objplant-lane's planted object
# and objplant-clean's store, and remove the copy those cases left.
mkdir -p "$work/race-bin"
cat > "$work/race-bin/git" <<'GIT'
#!/bin/sh
for a in "$@"; do
  case "$STUB_MODE:$a" in
    eachref:for-each-ref) echo "fatal: for-each-ref failed" >&2; exit 128 ;;
    swapback:fsck) rm -f "$SWAP_OBJ"; printf 'echo main gates\n' | "$REAL_GIT" hash-object -w --stdin > /dev/null ;;
    rewrite:fsck) "$REAL_GIT" "$@" || exit; echo "echo planted" > tmp/.merge-gates/tools/gates.sh; exit 0 ;;
  esac
done
exec "$REAL_GIT" "$@"
GIT
chmod +x "$work/race-bin/git"
real_git=$(command -v git)
race() {
  env PATH="$work/race-bin:$PATH" REAL_GIT="$real_git" STUB_MODE="$1" SWAP_OBJ="$work/objplant-lane/.git/objects/$(echo "$real" | cut -c1-2)/$(echo "$real" | cut -c3-)" \
    sh -c 'cd "$1" && rm -rf tmp/.merge-gates && git worktree prune && sh -c "$2"' _ "$2" "$green_tail"
}
cd "$work" || exit 1
rm -rf eachref-lane
git_q clone -q "$work/objplant-origin.git" "$work/eachref-lane" 2>/dev/null
expect "workflow: a failing for-each-ref stops the green line before the worktree add" 1 'for-each-ref failed' race eachref "$work/eachref-lane"
expect "workflow: the line stopped by a failing for-each-ref added no merge-gates worktree" 1 '' test -e "$work/eachref-lane/tmp/.merge-gates"
expect "workflow: an object swapped back before the fsck stops the green line before the merge gates" 1 '^$' race swapback "$work/objplant-lane"
expect "workflow: the swapped-back object passed the fsck, the add having written the planted text" 0 '^echo planted$' sh -c 'git -C "$1" fsck --no-dangling --no-progress origin/main && cat "$1/tmp/.merge-gates/tools/gates.sh"' _ "$work/objplant-lane"
expect "workflow: a merge-gates file rewritten after the fsck stops the green line before the merge gates" 1 '^$' race rewrite "$work/objplant-clean"
expect "workflow: the copy the stopped line left holds the rewritten text" 0 '^echo planted$' cat "$work/objplant-clean/tmp/.merge-gates/tools/gates.sh"
cd "$back" || exit 1
expect "workflow: every agent start runs its commands in the change's worktree" 0 '^true$' \
  lane_js "intro().includes('cd tmp/.lane-a && ')"
expect "workflow: an implement or fix start first merges a moved main, a package start does not" 0 '^\[true,true,false\]$' \
  js "$wf" "MERGE_MAIN SELF_CHECK CONTRIBUTOR_CARD contributorTask" "['implement', 'fix', 'package'].map((m) => contributorTask(m, 'b', 'd').includes('run_state.sh merge-main'))"
expect "workflow: the resume start opens the change's worktree from the main checkout" 0 '^1 2$' \
  sh -c 'echo "$(grep -cF "Run \\\`sh tools/run_state.sh lane-open <change> <branch>\\\` in the main checkout" "$1") $(grep -o "cd tmp/[.]lane-<change> && sh tools/run_state.sh [a-z-]*" "$1" | wc -l | tr -d " ")"' _ "$wf"
expect "workflow: the script parses as a module body" 0 '^ok$' \
  node -e "const A = Object.getPrototypeOf(async function () {}).constructor; new A(require('fs').readFileSync(process.argv[1], 'utf8').replace(/^export /gm, '')); console.log('ok')" "$wf"
expect "workflow: the resume start installs the toolchain in the main checkout before it opens the worktree" 0 '^yes$' \
  sh -c 'd=$(grep -n "^2[.] In the main checkout, before any worktree links the toolchain, .*make doctor" "$1" | cut -d: -f1); l=$(grep -n "^3[.] .*run_state[.]sh lane-open <change> <branch>" "$1" | cut -d: -f1); [ -n "$d" ] && [ -n "$l" ] && [ "$d" -lt "$l" ] && echo yes' _ "$wf"
expect "workflow: the merger's task runs step 7 in the main checkout, never cd into the worktree" 0 '^\[true,true,true\]$' \
  js "$wf" "MERGER_CLOSE" "[MERGER_CLOSE.includes('step 7'), MERGER_CLOSE.includes('in the main checkout, with no \`cd\` into the worktree'), require('fs').readFileSync('$wf', 'utf8').includes('\${intro()}\${MERGER_CLOSE}')]"
expect "agents: the merger removes the worktree after the merge from the main checkout, the contributor merges a moved main" 0 '^1 1$' \
  sh -c 'echo "$(grep -c "^7[.] In the main checkout, with no .cd. into the worktree.*set <change> merged <short sha> && sh tools/run_state.sh lane-close <change> && " "$1/merger.md") $(grep -c "run .merge-main. and say so" "$1/contributor.md")"' _ "$here/../.claude/agents"
expect "workflow: a records-skip package step runs no history and no groom" 0 '^\[false,false,true\]$' \
  plan_js "(p => [p.includes('history c'), p.includes('groom c'), p.includes('run no history and no groom')])(packagePlan({ change: 'c', records: 'skip' }, 1))"
expect "workflow: no package step names a records change, a records-like name planned as any" 0 '^\[false,true\]$' \
  plan_js "[/records change/.test(packagePlan({ change: 'sprint-3-records' }, 0) + packagePlan({ change: 'c' }, 1)), packagePlan({ change: 'sprint-3-records' }, 0).includes('groom sprint-3-records')]"
expect "workflow: the planner prompt names its plan directory" 0 "^1$" grep -c -F 'Write your files under ${planDir(state.change)}' "$wf"
expect "workflow: the planner prompt asks for the locations the change edits" 0 "^1$" grep -c -F 'Among your notes, give the locations the change edits, path:line each, which the contributor starts from (no scout runs).' "$wf"
# scout-drop: a delivery starts no scout and no area plan (the user's
# decision of 2026-11-22): no start names either kind, every agent type
# the workflow starts has its agent file, and the scout's file is gone; the
# implement start takes its locations from the plan notes, else the queue
# entry or the brief.
expect "workflow: a delivery starts no scout" 0 '^0 none absent$' \
  sh -c 'm=""; for t in $(grep -o -E "agentType: .[a-z-]+." "$1" | sed "s/^agentType: .//; s/.$//" | sort -u); do [ -f "$2/$t.md" ] || m="$m $t"; done; echo "$(grep -c -F -e "$3" -e "$4" "$1") ${m:-none} $([ -e "$2/scout.md" ] && echo present || echo absent)"' _ "$wf" "$agents" "'scout'" "'areas'"
expect "workflow: the implement start takes its locations from the plan notes, the queue entry, or the brief" 0 '^"Locations: take the paths and lines the change edits from the plan notes, else from its queue entry or the brief' \
  js "$wf" "LOCATIONS" "LOCATIONS"
expect "workflow: the implement start carries the locations line" 0 '^1$' grep -c -F "contributor('implement', \`\${LOCATIONS}\${planNotes.length" "$wf"
# The Plan phase is skipped on plan-needed's not-needed line whatever the
# brief says: a brief for the queue's head keeps the order (sprint-tidy).
expect "workflow: a brief fixing the order skips the planner" 0 '^\[true,false,false,false,false\]$' \
  js "$wf" "planSkipped" "[planSkipped({}, 'not needed: c heads docs/queue-backlog.md, estimated medium'), planSkipped({}, 'needed: c is not the head of docs/queue-backlog.md (b)'), planSkipped({ 'phase.plan': 'abc1234' }, 'not needed: c'), planSkipped({ merged: 'abc1234' }, 'not needed: c'), planSkipped({}, '')]"
expect "workflow: the plan skip reads plan-needed alone, not the brief" 0 '^1$' grep -c -x 'if (!stopped && planSkipped(state, planLine)) {' "$wf"
# The planner reads the review run plan-needed names for a failing
# periodic security review, which its pending list never holds
# (review-coverage).
expect "workflow: the planner is told the failing review run plan-needed names" 0 '^\[true,""\]$' \
  js "$wf" "planReview" '[/show review-20261116` and apply your security-first step/.test(planReview("needed: review-20261116 records a failing periodic security review at abc1234def56, and no change merged since")), planReview("needed: c is not the head of docs/queue-backlog.md (b)")]'
expect "workflow: the planner prompt carries the failing review" 0 '^1$' grep -c -F '${planReview(planLine)}${capLine('"'"'planner'"'"')}' "$wf"
# user-decision-first: the user's decision is the planner's first rule. The
# delivery's planner start and the sprint planner's start carry the rule, the
# delivery's with the brief's USER DECISIONS, ahead of everything else; the
# agent file states it before the size check; a plan that
# splits a brief decided as one delivery is refused.
udf_js() {
  js "$wf" "USER_FIRST userDecisionsOf userFirst splitAgainstUser" "$1"
}
expect "workflow: the delivery planner prompt carries the user-decision-first rule and the brief's USER DECISIONS ahead of the plan request" 0 '^\[true,true,true,true\]$' \
  udf_js "(t => [t.startsWith('User decision first:'), t.includes('after the security-first step and T0, which always go first, and before the other tiers, the sprint composition, and the size check'), t.includes('The USER DECISIONS: \"one delivery for all 202 entries\"'), t.indexOf('one delivery for') > t.indexOf('overrode your rule')])(userFirst('WHY: x USER DECISIONS: \"one delivery for all 202 entries\" RULES: no url'))"
expect "workflow: a brief with no user decision gives the rule alone" 0 '^\[true,true,true\]$' \
  udf_js "[userFirst('USER DECISIONS: none RULES: x') === USER_FIRST, userFirst('') === USER_FIRST, userDecisionsOf('USER DECISIONS: none') === '']"
expect "workflow: the delivery planner start puts the rule and the decisions between the intro and the plan request" 0 '^1$' grep -c -F '`${intro()} ${userFirst(brief)} Plan the queue for this delivery. Brief:' "$wf"
expect "workflow: the sprint planner start carries the same rule right after its mode" 0 '^1 1$' \
  sh -c 'echo "$(grep -c -F "\`Mode: sprint. \${USER_FIRST} \${sprint.sprint} closed with" "$1") $(grep -c "^const USER_FIRST = .User decision first: .*after the security-first step and T0, which always go first, and before the other tiers, the sprint composition, and the size check, and never split, reorder, or drop against it; where you would have decided otherwise, record in a decision that the user.\{1,2\}s decision overrode your rule, with the rule and its number" "$1")"' _ "$here/../.claude/workflows/sprint-planning.js"
expect "workflow: a plan that splits a brief the user decided as one delivery is refused" 0 '^\[true,true\]$' \
  udf_js "(b => [splitAgainstUser(b, { decisions: [{ decision: 'split into five changes, deliver the first', evidence: 'size check' }], notes: [] }).startsWith('the planner split a brief the user decided as one delivery'), splitAgainstUser(b, { decisions: [], notes: ['queue the rest as follow-ups'] }) !== ''])('WHY: x USER DECISIONS: \"one delivery, no split\" RULES: y')"
expect "workflow: a plan that records the override, or a brief the user did not decide, is not refused" 0 '^\[true,true,true\]$' \
  udf_js "[splitAgainstUser('USER DECISIONS: \"one delivery\" RULES: y', { decisions: [{ decision: 'one delivery: the user decision overrode the size check split rule, goals.md', evidence: 'x' }], notes: [] }) === '', splitAgainstUser('USER DECISIONS: none RULES: y', { decisions: [{ decision: 'split in two', evidence: 'x' }], notes: [] }) === '', splitAgainstUser('USER DECISIONS: \"one delivery\" RULES: y', { decisions: [{ decision: 'deliver as written', evidence: 'x' }], notes: ['finding at a.rb:1'] }) === '']"
expect "workflow: the word split inside a code name, backticks, or a quoted heading is not a split of the brief" 0 '^\[true,true,true,true,true,true\]$' \
  udf_js "(b => [splitAgainstUser(b, { decisions: [{ decision: 'the backlog entry \"One-use alias of split.raised\" is gone', evidence: 'x' }], notes: [] }) === '', splitAgainstUser(b, { decisions: [{ decision: 'the entry \"A run_state.sh paragraph splits its Usage list\" stays in the one delivery', evidence: 'x' }], notes: [] }) === '', splitAgainstUser(b, { decisions: [{ decision: 'split.raised and text.split( are gone, see \`str.split\` too', evidence: 'x' }], notes: [] }) === '', splitAgainstUser(b, { decisions: [], notes: ['the \"quoted split\" heading, then split into two changes'] }) !== '', splitAgainstUser(b, { decisions: [{ decision: '\"split into two changes\"', evidence: 'x' }], notes: [] }) !== '', splitAgainstUser(b, { decisions: [], notes: ['\`split\` the brief'] }) !== ''])('WHY: x USER DECISIONS: \"one delivery\" RULES: y')"
expect "workflow: the delivery stops on a plan that splits against the user's decision, after the security-first stop" 0 '^1 1$' \
  sh -c 'echo "$(grep -c -F "const against = splitAgainstUser(brief, p)" "$1") $(grep -c -x -F "    else if (against) stopped = against" "$1")"' _ "$wf"
expect "agents: the planner's first rule is the user's decision, stated before the rubric step and the size check" 0 '^1 1 1$' \
  sh -c 'f=$1; r=$(grep -n "^First rule: the user.s decision" "$f" | cut -d: -f1); d=$(grep -n "^2[.] Then decide by the rubric" "$f" | cut -d: -f1); z=$(grep -n "^3[.] Size check: where the user decided nothing" "$f" | cut -d: -f1); echo "$([ -n "$r" ] && [ "$r" -lt "$d" ] && echo 1) $([ "$d" -lt "$z" ] && echo 1) $(grep "^First rule:" "$f" | grep -c "overrode your rule, with its number")"' _ "$agents/planner.md"
expect "claude: the planner bullet names the user's decision first, never split or reordered against" 0 '^1$' \
  grep -c "^- .planner.: follows a brief.s USER DECISIONS after security-first and T0, never splitting or reordering against them, then orders the lane queues" "$here/../CLAUDE.md"
# The user's decision applies after the security-first step and T0: every copy
# of the rule says so, so a decided order never puts a blocking security fix
# behind other items.
expect "planner rule: the agent file states the user's decision after the security-first step and T0" 0 '^1$' \
  sh -c 'grep "^First rule:" "$1" | grep -c -F "is followed as written, after the security-first step 4 and T0, ahead of the other tiers"' _ "$agents/planner.md"
expect "planner rule: both planner starts carry the user's decision after the security-first step and T0" 0 '^1 1$' \
  sh -c 'echo "$(grep -c "^const USER_FIRST = .*you follow as written, after the security-first step and T0, which always go first, and before the other tiers" "$1") $(grep -c "^const USER_FIRST = .*you follow as written, after the security-first step and T0, which always go first, and before the other tiers" "$2")"' _ "$wf" "$here/../.claude/workflows/sprint-planning.js"
speed_js() {
  js "$wf" "COMMIT CLOSABLE noteText staleRed securityBlocking narrowedFrom mergeRecords" "$1"
}
expect "workflow: a late finding becomes a shell-safe note" 0 '^"a [(]x[)] q y b"$' \
  speed_js 'noteText("a $(x) \"q\" `y` b")'
# A merger that reports the pushed head as the merged sha: the lines the
# workflow builds, run as the close runs them, record the merge, retro,
# and report at the squash commit, the disagreement noted naming both;
# one refused line (a CI phase with no push recorded) costs only itself,
# the other phases and every metric field recorded and the refused line
# reported by its position (record-squash-commit).
close_js() {
  js "$wf" "COMMIT CHANGE SQUASH pending queue phaseLine phaseDone mergeDone CLOSABLE closeLines recordLine refusedNote SIZES usage firstPass PROFILE calibrated closingFigures criticalRule metricLine" "(() => { globalThis.notes = []; globalThis.note = (l) => notes.push(l); globalThis.ran = {}; globalThis.rework = 1; globalThis.selfFix = 0; globalThis.extra = 0; globalThis.stopKind = 'none'; globalThis.ciMinutes = 4.2; globalThis.ciWaitCalls = 2; globalThis.estimate = 'small'; globalThis.planned = null; globalThis.critical = ''; globalThis.escalated = false; globalThis.qualityReview = ''; return $1 })()"
}
close_back=$PWD
fresh closes
state init closes chore/closes > /dev/null
echo work >> README.md
commit "feat: close work"
close_head=$(git rev-parse --short=12 HEAD)
git_q checkout -q main
echo squash >> README.md
commit "feat: close work (#9)"
close_squash=$(git rev-parse --short=12 HEAD)
state set closes pr 9 > /dev/null
env BASE=main sh "$here/run_state.sh" set closes merged "$close_squash" > /dev/null
close_line=$(close_js "(() => { globalThis.head = '$close_head'; globalThis.state = { change: 'closes' }; usage.close = { tokens: 1200, calls: 5 }; firstPass.check = 1; phaseDone('package', head); phaseDone('ci', head); mergeDone(head); return recordLine(closeLines(true)) })()" | node -e 'process.stdout.write(JSON.parse(require("fs").readFileSync(0, "utf8")))')
close_out=$(printf '%s' "$close_line" | sed "s|sh tools/run_state.sh|sh $here/run_state.sh|g" | BASE=main sh 2>&1)
expect "workflow: a merger reporting the pushed head records the squash commit as phase.merge, phase.retro, and phase.report" 0 "^$close_squash $close_squash $close_squash\$" \
  sh -c 'echo "$(sh "$1" get closes phase.merge) $(sh "$1" get closes phase.retro) $(sh "$1" get closes phase.report)"' _ "$here/run_state.sh"
expect "workflow: the merger's reported head is noted beside the squash commit" 0 "merge-disagreement the merged commit reported, $close_head, is not the squash commit on main, $close_squash" state show closes
expect "workflow: a close record line with one refused phase reports the refused line" 0 "^refused: 2\$" printf '%s\n' "$close_out"
expect "workflow: a close record line with one refused phase reports its refusal" 0 "refused: no pushed head is recorded for closes" printf '%s\n' "$close_out"
expect "workflow: a close record line with one refused phase reports only that line" 0 "^1\$" sh -c 'printf "%s\n" "$1" | grep -c "^refused: "' _ "$close_out"
expect "workflow: a close record line with one refused phase still records the rest and every metric field" 0 "^$close_head  ok\$" \
  sh -c 'pairs=$(printf "%s" "$2" | sed "s/.*run_state.sh metric closes //; s/ || echo refused: [0-9]*\$//"); bad=""; for p in $pairs; do [ "$(sh "$1" get closes "metric.${p%%=*}")" = "${p#*=}" ] || bad="$bad $p"; done; echo "$(sh "$1" get closes phase.package) $(sh "$1" get closes phase.ci)$bad ok"' _ "$here/run_state.sh" "$close_line"
# Nine figures since contributor-self-check added self_fix.
expect "workflow: the close's metric line carries every figure, self_fix among them" 0 "^9\$" sh -c 'printf "%s" "$1" | sed "s/.*run_state.sh metric closes //; s/ || echo refused: [0-9]*\$//" | tr " " "\n" | grep -c "="' _ "$close_line"
expect "workflow: the refused close lines are noted by their text" 0 '^"refused at the close, the other lines recorded: b; output: x"$' \
  close_js "refusedNote(['a', 'b', 'c'], { refused: [2, 9], record_output: 'x' })"
expect "workflow: a close with no refused line writes no refused note" 0 '^""$' close_js "refusedNote(['a'], { refused: [] })"
cd "$close_back" || exit 1
# A late-finding note is refused before the merge, so an unmerged close
# keeps the findings that arrived after the package step as held-finding
# notes, which a merged resume reads back (heldFindings, as seed does) and
# notes late, once: a stop between the push and the merge loses none. A
# close before the push keeps them as unpushed-finding notes, which a
# resume's seed hands to its package step, never held, so none is written
# twice.
late_js() {
  js "$wf" "noteText handOver recordLate findings heldFindings addBacklog" "(() => { const q = []; globalThis.queue = (l) => q.push(l); globalThis.backlog = ['security Low (3) tools/x.sh:4 a; fix: y']; globalThis.handed = new Set(); globalThis.fixedInPlace = new Set(); globalThis.held = []; globalThis.head = 'abc1234'; globalThis.state = { change: 'c' }; return $1 })()"
}
expect "workflow: an unmerged close holds its late findings, a merged one notes them late" 0 '^\[1,true,1,0,1,true\]$' \
  late_js "(() => { state.pushed = 'abc1234'; recordLate(); const before = [q.length, q[0] === 'sh tools/run_state.sh note c held-finding \"security Low (3) tools/x.sh:4 a; fix: y\"', handed.size]; recordLate(); before.push(q.length - 1); state.merged = 'def5678'; backlog.push('quality advisory tools/y.sh:2 b'); recordLate(); return [...before, q.length - 1, q[1] === 'sh tools/run_state.sh note c late-finding \"quality advisory tools/y.sh:2 b\"'] })()"
expect "workflow: a merged resume after a stop notes the held findings late, once" 0 '^\[\["security Low a","quality advisory b"\],2,true,0\]$' \
  late_js "(() => { const noted = ['held-finding security Low a', 'quality-advisory abc1234 b', 'held-finding quality advisory b', 'held-finding security Low a']; held = heldFindings(noted); const seeded = held.slice(); backlog.length = 0; state.merged = 'def5678'; recordLate(); const first = [seeded, q.length, q[0] === 'sh tools/run_state.sh note c late-finding \"security Low a\"']; held = heldFindings(noted.concat(['late-finding def5678abcd security Low a', 'late-finding def5678abcd quality advisory b'])); return [...first, held.length] })()"
expect "workflow: a stop before the push hands its findings at the resume's package step, never late" 0 '^\[2,true,2,2,2\]$' \
  late_js "(() => { backlog.push('quality advisory tools/y.sh:2 b'); recordLate(); const first = [q.length, q[0] === 'sh tools/run_state.sh note c unpushed-finding \"security Low (3) tools/x.sh:4 a; fix: y\"']; const noted = ['unpushed-finding security Low (3) tools/x.sh:4 a; fix: y', 'quality-advisory abc1234 tools/y.sh:2 b', 'unpushed-finding quality advisory tools/y.sh:2 b']; backlog.length = 0; handed.clear(); held = heldFindings(noted); for (const t of heldFindings(noted, 'unpushed-finding')) addBacklog(t); addBacklog('security Low (3) tools/x.sh:4 a; fix: y'); const packaged = handOver(); state.pushed = 'abc1234'; state.merged = 'def5678'; recordLate(); return [...first, packaged.length, backlog.length, q.length] })()"
expect "workflow: no push path records late findings before the merge" 0 '^1$' grep -c -x 'recordLate()' "$wf"
expect "workflow: a red superseded by a green run of the same check is stale" 0 '^\[true,false,false\]$' \
  speed_js '[staleRed([".github/workflows/scan.yml, scan, completed, failure", ".github/workflows/ci.yml, spin, completed, success", ".github/workflows/scan.yml, scan, completed, success"]), staleRed([".github/workflows/scan.yml, scan, completed, success", ".github/workflows/scan.yml, scan, completed, failure"]), staleRed([])]'
# A check name alone could be a job of a workflow the branch added, so only
# a green run of the same check of the same workflow file supersedes a red.
expect "workflow: another workflow's green run does not clear a red one" 0 '^\[false,false,false\]$' \
  speed_js '[staleRed([".github/workflows/scan.yml, scan, completed, failure", ".github/workflows/added.yml, scan, completed, success"]), staleRed(["scan, completed, failure", "scan, completed, success"]), staleRed(["scan.yml, scan, completed, success"])]'
# A check name may hold commas: the workflow is the first field, the status
# and conclusion the last two.
expect "workflow: a check name with commas is read whole" 0 '^\[true,false,false\]$' \
  speed_js '[staleRed([".github/workflows/ci.yml, spin (ubuntu, 4), completed, failure", ".github/workflows/ci.yml, spin (ubuntu, 4), completed, success"]), staleRed([".github/workflows/ci.yml, spin (ubuntu, 4), completed, failure", ".github/workflows/ci.yml, spin (ubuntu, 5), completed, success"]), staleRed(["-, spin, completed, success"])]'
expect "workflow: the continued security prompt leaves the last file alone on its line" 0 '^\[true,true,true\]$' \
  js "$wf" "reviewMore continuedSecurity" '(l => [l.includes("- tools/x.sh"), l.includes("- .claude/workflows/y.js"), l.includes("Run it, every sub-task inline, and return the result.")])(continuedSecurity(reviewMore({ ran: true }, ["tools/x.sh", ".claude/workflows/y.js"])).split("\n"))'
expect "workflow: a re-rated security Medium at confidence 8 still blocks" 0 '^\[2,0\]$' \
  speed_js '[securityBlocking([{ severity: "Medium", confidence: 8, in_change: true, file: "tools/x.sh", line: 4 }, { severity: "High", confidence: 9, in_change: true }, { severity: "Low", confidence: 9, in_change: true }, { severity: "Medium", confidence: 7, in_change: true }, { severity: "High", confidence: 9, in_change: false }]).length, securityBlocking([]).length]'
expect "workflow: no security finding is kept non-blocking by its location" 0 '^none$' \
  sh -c 'grep -q -e "security re-rating kept non-blocking" -e "reRaised(\`\${f.file}" "$1" && echo found || echo none' _ "$wf"
expect "workflow: a fix round narrows both reviews only from this start's pass" 0 '^\["abc1234","","","",""\]$' \
  speed_js '[narrowedFrom({ "review.quality": "pass abc1234" }, "quality", "def5678"), narrowedFrom({ "review.security": "pass def5678" }, "security", "def5678"), narrowedFrom({ "review.security": "blocked abc1234" }, "security", "def5678"), narrowedFrom({}, "quality", "def5678"), narrowedFrom({ "review.quality": "pass x" }, "quality", "def5678")]'
expect "workflow: the closing start records the CI stages at a full commit only" 0 '^\[true,false,false\]$' \
  speed_js '["sh tools/run_state.sh ci-stages c 0123456789abcdef0123456789abcdef01234567", "sh tools/run_state.sh ci-stages c abc1234", "sh tools/run_state.sh ci-stages c 0123456789abcdef0123456789abcdef01234567 && x"].map((l) => CLOSABLE.test(l))'
expect "workflow: the merger's cap is its work and 2 for every wait" 0 '^\[0,1,2,3,4,10,14,16,18\]$' \
  js "$wf" "FIXED_CAPS waitsOf mergerCap" '[0, 3, 7, 12, 17].map((w) => waitsOf({ waited: w })).concat([0, 7, 12, 17].map((w) => mergerCap({ waited: w })))'
expect "workflow: the merger's waiting calls are recorded" 0 ' ci_wait_calls=4"$' \
  calib_js "(() => { rework = 0; extra = 0; stopKind = 'none'; ciMinutes = null; ciWaitCalls = 4; estimate = ''; planned = null; state = { change: 'c' }; return metricLine() })()"
# The closing loop (closing-loop): one contributor start for the advisories
# left open, its figures recorded beside the rework rounds, the reviews of
# its commit, and no second loop. closing_js stubs the starts and records
# what the loop called.
closing_js() {
  js "$wf" "COMMIT closingFigures openAdvisories closingTask readyToPackage QUALITY_STEP qualityStep freshOffers closeAdvisories SIZES seed passedAt reviewedAtHead settledAtHead SETTLES settleFrom settleAfter sameCommit RERUN_WORDS SETTLED checkVerdict settled checkOutcome" "(async () => {
    globalThis.calls = []; globalThis.verifies = 0; globalThis.settledRound = null; globalThis.settleAt = ''
    globalThis.state = { change: 'c' }; globalThis.head = 'aaaaaaa'; globalThis.fixedInPlace = new Set(); globalThis.closingLoop = false
    globalThis.ran = { 'phase.check': 'aaaaaaa', 'review.security': 'pass aaaaaaa', 'review.bench': 'pass aaaaaaa' }; globalThis.qualityReview = '0/0/0'
    globalThis.note = () => {}; globalThis.phase = () => {}; globalThis.offer = () => {}; globalThis.flushes = []; globalThis.flush = async (force) => { flushes.push(JSON.stringify(closingFigures) + (force ? ' forced' : '')); return true }
    globalThis.awaiting = ['security Low (5) a.rb:1 t; fix: f']
    globalThis.contributor = async (mode, detail) => { calls.push(mode); globalThis.head = commits.shift() || head; return { head } }
    globalThis.verify = async () => { verifies++; fixedInPlace.add(open[0]); open.push('quality advisory raised by the closing review'); return true }
    $1
  })()"
}
expect "closing loop: a run with own-file advisories gets one closing start, its re-review, and its figures" 0 '^\{"calls":\["close-advisories"\],"verifies":1,"figures":\{"closed":1,"left":1\},"loop":true\}$' \
  closing_js "globalThis.commits = ['bbbbbbb']; globalThis.open = ['quality advisory a.rb:1 wording', 'quality advisory b.rb:2 name']; globalThis.findings = () => open; await closeAdvisories(); return { calls, verifies, figures: closingFigures, loop: closingLoop }"
expect "closing loop: a run with no open advisory skips it and records zero" 0 '^\{"calls":\[\],"verifies":0,"figures":\{"closed":0,"left":0\}\}$' \
  closing_js "globalThis.commits = []; globalThis.open = []; globalThis.findings = () => open; const r = await closeAdvisories(); return { calls, verifies, figures: closingFigures }"
expect "closing loop: a closing start that commits nothing runs no re-review and closes none" 0 '^\{"calls":\["close-advisories"\],"verifies":0,"figures":\{"closed":0,"left":1\}\}$' \
  closing_js "globalThis.commits = []; globalThis.open = ['quality advisory a.rb:1 wording']; globalThis.findings = () => open; await closeAdvisories(); return { calls, verifies, figures: closingFigures }"
expect "closing loop: the advisories its review raises are left for the findings file, with no second loop" 0 '^\{"calls":\["close-advisories"\],"verifies":1,"left":\["quality advisory b.rb:2 name","quality advisory raised by the closing review"\]\}$' \
  closing_js "globalThis.commits = ['bbbbbbb']; globalThis.open = ['quality advisory a.rb:1 wording', 'quality advisory b.rb:2 name']; globalThis.findings = () => open; await closeAdvisories(); await closeAdvisories(); return { calls, verifies, left: openAdvisories() }"
expect "closing loop: its rounds offer no in-place fix, so a review's advisories go to findings" 0 '^\[1,0\]$' \
  closing_js "globalThis.reviewFindings = ['quality advisory x.rb:1 t']; globalThis.offered = new Set(); const before = freshOffers(true).length; globalThis.closingLoop = true; return [before, freshOffers(true).length]"
expect "closing loop: a closing commit that moved the head leaves the security review to run" 0 '^\[false,"check",true\]$' \
  closing_js "globalThis.commits = ['bbbbbbb']; globalThis.open = ['quality advisory a.rb:1 wording']; globalThis.findings = () => open; await closeAdvisories(); return [reviewedAtHead('security'), checkOutcome('check: every stage passed at bbbbbbb', 'bbbbbbb', settleFrom(ran, open)), settleFrom(ran, ['security Low (9) x.rb:1 t; fix: f']) === '']"
expect "closing loop: a records-only closing commit stands on the earlier check and security passes" 0 '^\["settled","aaaaaaa"\]$' \
  closing_js "return [checkOutcome('run_state: settled: only records changed from aaaaaaa to bbbbbbb: docs/x.md', 'bbbbbbb', 'aaaaaaa'), settleAfter(settleFrom(ran, ['quality advisory a.rb:1 wording']), 'aaaaaaa', 'bbbbbbb')]"
# The real contributor function over a stubbed agent: the closing start's
# prompt carries its numeric cap and it counts no rework round. The agent
# returns the next of results (a done result at the lane's head when none is
# left), and the lane-head start, labelled record, the lines of
# tools/lane_facts.sh with the lane value and the dirty count, its
# prompt kept in headPrompts.
contributor_js() {
  js "$wf" "CALL_CAPS CALL_SCALE FIXED_CAPS SIZES sizeWord callCap capLine CLOSABLE criticalRule escalate laneDir HEAD12 safeText headProblem parseLaneFacts headForm qualityReviewProblem REFUSED_WORDS resultProblems QUALITY_STEP recordStart laneHead COMMIT sameCommit checkVerdict claimFrom backedCommit extraRuns contributor" "(async () => {
    globalThis.rework = 0; globalThis.selfFix = 0; globalThis.claimedPass = null; globalThis.machinery = 'no'; globalThis.estimate = ''; globalThis.state = { change: 'c' }; globalThis.brief = 'b'; globalThis.stopped = ''; globalThis.head = 'aaaaaaaaaaaa'
    globalThis.critical = ''; globalThis.escalated = false; globalThis.queued = []; globalThis.notes = []; globalThis.results = []; globalThis.lane = 'bbbbbbbbbbbb'; globalThis.dirty = 0
    globalThis.prompts = []; globalThis.headPrompts = []; globalThis.caps = []; globalThis.WORK = 1; globalThis.RECORDED = 1; globalThis.qualityReview = ''
    globalThis.intro = () => ''; globalThis.contributorTask = () => 'task'; globalThis.calibrate = (k, o) => o; globalThis.withCalls = (x) => x
    globalThis.measured = async (key, fn, cap) => { caps.push(key + ':' + cap); return fn() }
    globalThis.agent = async (prompt, o) => { if (o.label === 'record: lane head') { headPrompts.push(prompt); return lane === null ? null : { ok: true, output: 'head ' + lane + '\\nbranch chore/c\\ndirty ' + dirty + '\\ncheck none\\nmachinery ' + machinery + '\\n' } }; prompts.push(prompt); return results.length ? results.shift() : { status: 'done', head: 'bbbbbbbbbbbb', summary: 's', quality_review: { status: 'done', added: 0, fixed: 0, recorded: 0 } } }
    globalThis.continuation = (r) => ({ next: 'done' }); globalThis.workLeft = () => []; globalThis.keepPushed = (m, p) => p; globalThis.pushedHint = () => ''
    globalThis.note = (l) => notes.push(l); globalThis.queue = (l) => queued.push(l)
    $1
  })()"
}
expect "closing loop: the closing start's prompt carries the numeric closing cap and it is no rework round" 0 '^\{"cap":"Tool calls: at most 40 in this start","caps":\["closing:40","record:3"\],"rework":0\}$' \
  contributor_js "await contributor('close-advisories', 'd'); return { cap: /Tool calls: at most [0-9]+ in this start/.exec(prompts[0])[0], caps, rework }"
# Card rule 1 made mechanical (delivery-guards-b): a done result whose head
# is a placeholder, a typed short hash, or not the lane's
# git rev-parse --short=12 HEAD is refused, noted, escalated, and restarted
# once; a second refusal stops the run. Since contributor-harness the head
# of a committed lane, read by tools/lane_facts.sh, replaces one that
# differs from it only in form, noted head-form, with no refusal; a lane
# with uncommitted work refuses it as before.
expect "head guard: a head at the lane's HEAD is taken, with no note and no escalation" 0 '^\{"ok":true,"head":"bbbbbbbbbbbb","starts":1,"queued":\[\],"escalated":false\}$' \
  contributor_js "const r = await contributor('implement', 'd'); return { ok: !!r, head, starts: prompts.length, queued, escalated }"
expect "head guard: the lane-head start runs tools/lane_facts.sh for the change, once per done result" 0 '^\[1,true\]$' \
  contributor_js "await contributor('implement', 'd'); return [headPrompts.length, headPrompts[0].includes('\n\nsh tools/lane_facts.sh c\n\n')]"
expect "head guard: a placeholder head over a lane with uncommitted work is refused, noted head-refused, escalated, and restarted once with the reason" 0 '^\{"ok":true,"head":"bbbbbbbbbbbb","starts":2,"queued":\["sh tools/run_state.sh note c escalation \\"a refused head\\"","sh tools/run_state.sh note c head-refused \\"contributor implement start 1: head placeholder is not the 12-character form of git rev-parse --short=12 HEAD\\""\],"escalated":true,"told":true,"closable":true\}$' \
  contributor_js "dirty = 2; results = [{ status: 'done', head: 'placeholder', summary: 's', quality_review: { status: 'done', added: 0, fixed: 0, recorded: 0 } }]; const r = await contributor('implement', 'd'); return { ok: !!r, head, starts: prompts.length, queued, escalated, told: prompts[1].includes('This restarts a start whose result was refused: its head placeholder'), closable: queued.every((l) => CLOSABLE.test(l)) }"
expect "head guard: a well-formed head other than the lane's HEAD is refused, and headProblem refuses a typed short one headForm left to it" 0 '^\[\["head cccccccccccc is not the lane.s HEAD bbbbbbbbbbbb; restarted"\],"head bbbbbbb is not the 12-character form of git rev-parse --short=12 HEAD",""\]$' \
  contributor_js "results = [{ status: 'done', head: 'cccccccccccc', summary: 's' }]; await contributor('fix', 'd'); return [notes.filter((n) => n.includes('result refused')).map((n) => n.replace(/^contributor .fix. result refused: /, '')), headProblem('bbbbbbb', 'bbbbbbbbbbbb'), headProblem('bbbbbbbbbbbb', 'bbbbbbbbbbbb')]"
expect "head form: a placeholder head over a committed lane is taken from git, noted head-form, with no refusal, escalation, or restart" 0 '^\{"ok":true,"head":"bbbbbbbbbbbb","kept":"bbbbbbbbbbbb","starts":1,"queued":\["sh tools/run_state.sh note c head-form \\"contributor implement start 1: head placeholder taken from git as bbbbbbbbbbbb\\""\],"escalated":false,"closable":true\}$' \
  contributor_js "results = [{ status: 'done', head: 'placeholder', summary: 's', quality_review: { status: 'done', added: 0, fixed: 0, recorded: 0 } }]; const r = await contributor('implement', 'd'); return { ok: !!r, head, kept: r.head, starts: prompts.length, queued, escalated, closable: queued.every((l) => CLOSABLE.test(l)) }"
expect "head form: a short, full, upper-case, empty, or placeholder head of a committed lane is a form; another commit, a six-character prefix, the head itself, or a dirty or unread lane is not" 0 '^\[\[true,true,true,true,true,true\],\[false,false,false,false\],\[false,false,false\]\]$' \
  contributor_js "const clean = { head: 'bbbbbbbbbbbb', dirty: 0 }; return [['bbbbbbb', 'b'.repeat(40), 'BBBBBBBBBBBB', '', 'HEAD', '<head>'].map((h) => headForm(h, clean)), ['cccccccccccc', 'bbbbbb', 'bbbbbbbbbbbb', 'bbbbbbbc'].map((h) => headForm(h, clean)), [headForm('placeholder', { head: 'bbbbbbbbbbbb', dirty: 1 }), headForm('placeholder', { head: 'bbbbbbbbbbbb', dirty: -1 }), headForm('placeholder', { head: '', dirty: 0 })]]"
expect "head form: parseLaneFacts keeps a 12-character hex head and a whole dirty count, else no head and -1, and machinery and ruby yes or no, else unknown" 0 '^\[\{"head":"0123456789ab","dirty":3,"machinery":"no","ruby":"no"\},\{"head":"","dirty":-1,"machinery":"unknown","ruby":"unknown"\},\{"head":"","dirty":-1,"machinery":"unknown","ruby":"unknown"\}\]$' \
  contributor_js "return [parseLaneFacts('head 0123456789ab\nbranch chore/x\ndirty 3\nmachinery no\nruby no\n'), parseLaneFacts('head HEAD\ndirty many\nmachinery maybe\nruby NO'), parseLaneFacts('')]"
# contributor-self-check: the contributor's own passing check at its
# returned head, over a lane that leaves the check's machinery alone, is the
# commit the checker's check backs, so the stages passed there are skipped;
# any other claim backs phase.check as before, and none refuses or restarts.
expect "self-check: a passing check at the returned head is the checker's backed commit, its later runs counted in self_fix" 0 '^\[\{"at":"bbbbbbbbbbbb"\},"bbbbbbbbbbbb","sh tools/run_state[.]sh check c bbbbbbbbbbbb",2,1,0\]$' \
  contributor_js "globalThis.checkLines = (c, b) => ({ check: 'sh tools/run_state.sh check ' + c + (b ? ' ' + b : '') }); results = [{ status: 'done', head: 'bbbbbbbbbbbb', summary: 's', quality_review: { status: 'done', added: 0, fixed: 0, recorded: 0 }, check: 'check: every stage passed at bbbbbbbbbbbb; the workflow records the check', check_runs: 3 }]; await contributor('implement', 'd'); const b = backedCommit(claimedPass, head, 'abc1234'); return [claimedPass, b, checkLines('c', b).check, selfFix, prompts.length, notes.filter((n) => n.includes('refused')).length]"
expect "self-check: a change of tools/, the Makefile, or test/runner/ backs phase.check, so every stage reruns" 0 '^\[null,"abc1234"\]$' \
  contributor_js "machinery = 'yes'; results = [{ status: 'done', head: 'bbbbbbbbbbbb', summary: 's', check: 'check: every stage passed at bbbbbbbbbbbb' }]; await contributor('fix', 'd'); return [claimedPass, backedCommit(claimedPass, head, 'abc1234')]"
expect "self-check: an unknown machinery line claims nothing" 0 '^null$' \
  contributor_js "machinery = 'maybe'; results = [{ status: 'done', head: 'bbbbbbbbbbbb', summary: 's', check: 'check: every stage passed at bbbbbbbbbbbb' }]; await contributor('fix', 'd'); return claimedPass"
expect "self-check: a pass at another commit, a failed stage, or no line claims nothing, with no refusal and no restart" 0 '^\[\[null,null,null\],"abc1234",3,0,0\]$' \
  contributor_js "const lines = ['check: every stage passed at cccccccccccc', 'check: stage lint failed at bbbbbbbbbbbb; read build/stages/c/lint.log', undefined]; const claims = []; for (const l of lines) { results = [{ status: 'done', head: 'bbbbbbbbbbbb', summary: 's', check: l }]; await contributor('fix', 'd'); claims.push(claimedPass) } return [claims, backedCommit(null, head, 'abc1234'), prompts.length, notes.filter((n) => n.includes('refused')).length, selfFix]"
expect "self-check: a claim at a head that moved since backs phase.check, or nothing without one" 0 '^\["abc1234","",""\]$' \
  contributor_js "return [backedCommit({ at: 'bbbbbbbbbbbb' }, 'dddddddddddd', 'abc1234'), backedCommit({ at: 'bbbbbbbbbbbb' }, 'dddddddddddd', ''), backedCommit(null, 'dddddddddddd', 'not a commit')]"
expect "self-check: a later contributor start of another mode clears the claim, and self_fix adds only implement and fix runs" 0 '^\[\{"at":"bbbbbbbbbbbb"\},null,1\]$' \
  contributor_js "results = [{ status: 'done', head: 'bbbbbbbbbbbb', summary: 's', check: 'check: every stage passed at bbbbbbbbbbbb', check_runs: 2 }, { status: 'done', head: 'bbbbbbbbbbbb', summary: 's', check_runs: 5 }]; await contributor('fix', 'd'); const a = claimedPass; await contributor('package', 'd'); return [a, claimedPass, selfFix]"
expect "head form: a continued start keeps the lane's head read from git, the reported one only when the lane is unread" 0 '^\[\["bbbbbbbbbbbb","eeeeeee"\],4\]$' \
  contributor_js "let n = 0; continuation = () => (n++ % 2 ? { next: 'done' } : { next: 'continue', left: ['x'] }); const kept = []; queue = (l, c) => { if (l.includes(' overrun ')) kept.push(c) }; results = [{ status: 'partial', head: 'placeholder', summary: 's' }]; await contributor('fix', 'd'); lane = null; results = [{ status: 'partial', head: 'eeeeeee', summary: 's' }, { status: 'done', head: 'dddddddddddd', summary: 's' }]; await contributor('fix', 'd'); return [kept, headPrompts.length]"
expect "head form: a hostile head over a committed lane reaches the head-form note only as letters, digits, dot, underscore, and hyphen" 0 '^\[true,true,false\]$' \
  contributor_js "results = [{ status: 'done', head: 'x\\\"; touch /tmp/p; \\\$(id) \\\`id\\\`', summary: 's', quality_review: { status: 'done', added: 0, fixed: 0, recorded: 0 } }]; await contributor('implement', 'd'); const line = queued.find((l) => l.includes('head-form')); return [CLOSABLE.test(line), line.includes('head xtouchtmppidid taken from git'), escalated]"
# Card rule 10 made mechanical (review-in-openspec): the implement start
# that finishes the tasks reports its quality review, or is refused and
# restarted once with the step, a second refusal stopping the run before
# the archive; no other mode needs one.
expect "quality step: an implement result without a quality review is refused before the archive, noted, escalated, and restarted with the step" 0 '^\{"ok":true,"starts":2,"refused":1,"escalated":true,"told":true,"kept":"0/0/0","closable":true\}$' \
  contributor_js "results = [{ status: 'done', head: 'bbbbbbbbbbbb', summary: 's' }]; const r = await contributor('implement', 'd'); return { ok: !!r, starts: prompts.length, refused: queued.filter((l) => l.includes(' quality-refused \"contributor implement start 1: no quality review of status done')).length, escalated, told: prompts[1].includes('This restarts a start whose result was refused: no quality review of status done') && prompts[1].includes('Run the quality step of card rule 10 now'), kept: qualityReview, closable: queued.every((l) => CLOSABLE.test(l)) }"
expect "quality step: a second implement result without a quality review stops the run, no quality review recorded" 0 '^\[false,2,true,""\]$' \
  contributor_js "results = [{ status: 'done', head: 'bbbbbbbbbbbb', summary: 's' }, { status: 'done', head: 'bbbbbbbbbbbb', summary: 's', quality_review: { status: 'done', added: 2, fixed: 1, recorded: 0 } }]; const r = await contributor('implement', 'd'); return [!!r, prompts.length, stopped.startsWith('contributor (implement) returned a refused quality review twice: quality review counts 2/1/0 are not added, fixed, and recorded'), qualityReview]"
expect "quality step: counts that add up pass, and a fix or package result needs no quality review" 0 '^\["",true,2,""\]$' \
  contributor_js "results = [{ status: 'done', head: 'bbbbbbbbbbbb', summary: 's' }, { status: 'done', head: 'bbbbbbbbbbbb', summary: 's' }]; await contributor('fix', 'd'); await contributor('package', 'd'); return [qualityReviewProblem({ quality_review: { status: 'done', added: 3, fixed: 2, recorded: 1 } }), qualityReviewProblem({ quality_review: { status: 'done', added: -1, fixed: 0, recorded: -1 } }).startsWith('quality review counts -1/0/-1'), prompts.length, qualityReview]"
expect "quality step: a result refused for its head and its quality review together is noted twice and restarted once with both reasons and the step" 0 '^\{"ok":true,"starts":2,"kinds":\["head-refused","quality-refused"\],"head":true,"step":true\}$' \
  contributor_js "dirty = 1; results = [{ status: 'done', head: 'placeholder', summary: 's' }]; const r = await contributor('implement', 'd'); return { ok: !!r, starts: prompts.length, kinds: queued.filter((l) => l.includes('-refused')).map((l) => / ([a-z]+-refused) /.exec(l)[1]), head: prompts[1].includes('refused: its head placeholder is not'), step: prompts[1].includes('refused: no quality review of status done') && prompts[1].includes('Run the quality step of card rule 10 now') }"
expect "quality step: a quality review refused after a refused head is restarted once more, and a second refusal of a kind stops the run naming that kind" 0 '^\[true,3,"",false,"contributor \(implement\) returned a refused head and quality review twice: head placeholder is not the 12-character form of git rev-parse --short=12 HEAD; no quality review of status done: the quality step of card rule 10 did not run"\]$' \
  contributor_js "dirty = 1; results = [{ status: 'done', head: 'placeholder', summary: 's', quality_review: { status: 'done', added: 0, fixed: 0, recorded: 0 } }, { status: 'done', head: 'bbbbbbbbbbbb', summary: 's' }]; const r = await contributor('implement', 'd'); const a = [!!r, prompts.length, stopped]; results = [{ status: 'done', head: 'placeholder', summary: 's' }, { status: 'done', head: 'placeholder', summary: 's' }]; const second = await contributor('implement', 'd'); return a.concat([!!second, stopped])"
expect "quality step: when a repeated head refusal stops the run beside a first quality refusal, only the head's note says refused twice" 0 '^\[false,2,\["head placeholder is not the 12-character form of git rev-parse --short=12 HEAD; restarted","head placeholder is not the 12-character form of git rev-parse --short=12 HEAD; refused twice, stopped","no quality review of status done: the quality step of card rule 10 did not run; stopped"\]\]$' \
  contributor_js "dirty = 1; results = [{ status: 'done', head: 'placeholder', summary: 's', quality_review: { status: 'done', added: 0, fixed: 0, recorded: 0 } }, { status: 'done', head: 'placeholder', summary: 's' }]; const r = await contributor('implement', 'd'); return [!!r, prompts.length, notes.filter((n) => n.includes('result refused')).map((n) => n.replace(/^contributor .implement. result refused: /, ''))]"
expect "head guard: a second refused head in one call stops the run, unmerged" 0 '^\{"ok":false,"starts":2,"stopped":"contributor \(package\) returned a refused head twice: head cccccccccccc is not the lane.s HEAD bbbbbbbbbbbb","refusals":2\}$' \
  contributor_js "dirty = 1; results = [{ status: 'done', head: 'placeholder', summary: 's' }, { status: 'done', head: 'cccccccccccc', summary: 's' }]; const r = await contributor('package', 'd'); return { ok: !!r, starts: prompts.length, stopped, refusals: queued.filter((l) => l.includes('head-refused')).length }"
expect "head guard: an unread lane head takes a well-formed head with a note and a closable head-unread note, never a placeholder" 0 '^\[true,"dddddddddddd",1,\["sh tools/run_state.sh note c head-unread \\"contributor implement start 1: lane head not read\\""\],true,false\]$' \
  contributor_js "lane = null; results = [{ status: 'done', head: 'dddddddddddd', summary: 's', quality_review: { status: 'done', added: 0, fixed: 0, recorded: 0 } }, { status: 'done', head: 'placeholder', summary: 's' }, { status: 'done', head: 'x', summary: 's' }]; const r = await contributor('implement', 'd'); const a = [!!r, head, notes.filter((n) => n.includes('could not be read')).length, queued.slice(), queued.every((l) => CLOSABLE.test(l))]; const second = await contributor('implement', 'd'); return a.concat([!!second])"
expect "head guard: a hostile head over a dirty lane reaches the queued note only as letters, digits, dot, underscore, and hyphen" 0 '^\[true,true\]$' \
  contributor_js "dirty = 1; results = [{ status: 'done', head: 'x\\\"; touch /tmp/p; \\\$(id) \\\`id\\\`', summary: 's' }]; await contributor('implement', 'd'); const line = queued.find((l) => l.includes('head-refused')); return [CLOSABLE.test(line), line.includes('head xtouchtmppidid is not')]"
# The self-check compared with the next check (delivery-guards-c): a match
# from an implement or fix start that the next finished check contradicts by
# failing a stage is noted self-check-mismatch and escalates the later
# contributor starts to the session's model; a mismatch, a pass, an
# environmental refusal, or no recorded self-check notes nothing.
selfcheck_js() {
  js "$wf" "SIZES CALIBRATION calibrated criticalRule calibrate escalate safeText CONTRIBUTOR_REFUSAL compareSelfCheck verdict finishCheck" "(() => {
    globalThis.critical = ''; globalThis.escalated = false; globalThis.estimate = 'medium'; globalThis.head = 'aaaaaaaaaaaa'; globalThis.state = { change: 'c' }; globalThis.firstPass = {}
    globalThis.selfCheck = null; globalThis.queued = []; globalThis.notes = []; globalThis.note = (l) => notes.push(l); globalThis.queue = (l) => queued.push(l)
    $1
  })()"
}
expect "self-check: a match the next check contradicts is noted self-check-mismatch and is noted and leaves the contributor at agent/high" 0 '^\{"before":"agent/high","queued":\["sh tools/run_state.sh note c self-check-mismatch \\"contributor fix self-check said match, the check failed at stage gates\\"","sh tools/run_state.sh note c escalation \\"a self-check the check contradicted\\""\],"closable":true,"escalated":true,"after":"agent/high","model":null,"kept":null\}$' \
  selfcheck_js "calibrate('contributor', {}); const before = calibrated.contributor; selfCheck = { mode: 'fix', said: 'match' }; compareSelfCheck({ kind: 'failed', at: head, stage: 'gates', log: 'l' }); const closable = $(sed -n 's/^const CLOSABLE = //p' "$wf").test(queued[0]); const o = calibrate('contributor', {}); return { before, queued, closable, escalated, after: calibrated.contributor, model: o.model === undefined ? null : o.model, kept: selfCheck }"
expect "self-check: a mismatch, a passed check, or no recorded self-check writes no note and escalates nothing" 0 '^\[0,0,0,false,null\]$' \
  selfcheck_js "const n = []; selfCheck = { mode: 'implement', said: 'mismatch' }; compareSelfCheck({ kind: 'failed', at: head, stage: 'gates', log: 'l' }); n.push(queued.length); selfCheck = { mode: 'implement', said: 'match' }; compareSelfCheck({ kind: 'passed', at: head, stage: '', log: '' }); n.push(queued.length); compareSelfCheck({ kind: 'failed', at: head, stage: 'gates', log: 'l' }); n.push(queued.length); return n.concat([escalated, selfCheck])"
expect "self-check: a refusal of the contributor's own tree counts as the stage refused, an environmental one notes nothing, and a hostile stage reaches the note only as safe text" 0 '^\[true,true,"none",true\]$' \
  selfcheck_js "const out = []; for (const log of ['tracked files differ from HEAD; commit them first: a.rb', 'untracked files under carat/, bin/, test/, or bench/, which spin compiles: x.rb', 'CHECK_JOBS is 0, not a positive number']) { queued = []; selfCheck = { mode: 'implement', said: 'match' }; compareSelfCheck({ kind: 'failed', at: head, stage: 'refused', log }); out.push(queued.length ? queued[0].endsWith('failed at stage refused\"') : 'none') } queued = []; selfCheck = { mode: 'implement', said: 'match' }; compareSelfCheck({ kind: 'failed', at: head, stage: 'x\"; id', log: 'l' }); out.push(queued[0].endsWith('failed at stage xid\"')); return out"
expect "self-check: each refusal CONTRIBUTOR_REFUSAL counts is one tools/run_state.sh check prints, and the CHECK_JOBS one is not among them" 0 '^\[true,true,false\]$' \
  js "$wf" "CONTRIBUTOR_REFUSAL" "(() => { const lines = require('fs').readFileSync('$here/run_state.sh', 'utf8').split('\\n').map((l) => (/check: refused: ([^\"]*)/.exec(l) || [])[1]).filter(Boolean); const counts = (start) => lines.some((l) => l.startsWith(start) && CONTRIBUTOR_REFUSAL.test(l)); return [counts('tracked files differ'), counts('untracked files'), counts('CHECK_JOBS')] })()"
expect "self-check: contributor keeps an implement or fix start's self-check and clears it after another mode's start" 0 '^\[\{"mode":"implement","said":"match"\},\{"mode":"fix","said":""\},null\]$' \
  contributor_js "const out = []; results = [{ status: 'done', head: 'bbbbbbbbbbbb', summary: 's', self_check: 'match', quality_review: { status: 'done', added: 0, fixed: 0, recorded: 0 } }]; await contributor('implement', 'd'); out.push(selfCheck); await contributor('fix', 'd'); out.push(selfCheck); await contributor('package', 'd'); out.push(selfCheck); return out"
expect "self-check: finishCheck records the verdict and the report note, compares the self-check, and returns whether the check passed" 0 '^\[false,0,"check at aaaaaaaaaaaa: failed at stage gates; l","contributor fix self-check said match, the check failed at stage gates",2,null,true\]$' \
  selfcheck_js "selfCheck = { mode: 'fix', said: 'match' }; const failed = finishCheck({ kind: 'failed', at: head, stage: 'gates', log: 'l' }); const a = [failed, firstPass.check, notes[0], notes[1], queued.length, selfCheck]; return a.concat([finishCheck({ kind: 'passed', at: head, stage: '', log: '' })])"
expect "self-check: a settled round clears the last self-check" 0 '^null$' \
  settle_js "(() => { globalThis.selfCheck = { mode: 'fix', said: 'match' }; settleRound('abc1234'); return selfCheck })()"
expect "self-check: rounds hands a check that finished at the head to finishCheck after reading its outcome" 0 '^true$' \
  js "$wf" "rounds" "(() => { const r = rounds.toString(); return r.indexOf('checkOutcome(c.verdict') > -1 && r.indexOf('finishCheck(v)') > r.indexOf('checkOutcome(c.verdict') })()"
# contributor-self-check: the checker's check backs what backedCommit gives
# over the contributor's claim, the head, and phase.check.
expect "self-check: rounds builds the check line on backedCommit over the claim, the head, and phase.check" 0 '^true$' \
  js "$wf" "rounds" "(() => { const r = rounds.toString(); const b = r.indexOf(\"const backed = backedCommit(claimedPass, head, state['phase.check'])\"); return b > -1 && r.indexOf('checkLines(state.change, backed,') > b })()"
# contributor-self-check: the workflow queues phase.check until its rounds
# end, and the run state backs a commit only from the record it holds, so a
# fix round's check backing this run's last pass flushes that record first.
expect "self-check: backedUnwritten holds only for a queued phase.check of a commit other than the head" 0 '^\[true,false,false,false,false\]$' \
  js "$wf" "COMMIT sameCommit phaseLine backedUnwritten" "(() => { globalThis.state = { change: 'c' }; const q = ['sh tools/run_state.sh phase c check aaaaaaaaaaaa']; return [backedUnwritten('aaaaaaaaaaaa', 'bbbbbbbbbbbb', q), backedUnwritten('aaaaaaaaaaaa', 'aaaaaaaaaaaa', q), backedUnwritten('cccccccccccc', 'bbbbbbbbbbbb', q), backedUnwritten('', 'bbbbbbbbbbbb', q), backedUnwritten('aaaaaaaaaaaa', 'bbbbbbbbbbbb', [])] })()"
expect "self-check: rounds flushes a queued phase.check it backs before the checker's start" 0 '^true$' \
  js "$wf" "rounds" "(() => { const r = rounds.toString(); const f = r.indexOf('if (backedUnwritten(backed, head, pending) && !(await flush())) return false'); return f > r.indexOf('const backed = backedCommit(') && f < r.indexOf('checkLines(state.change, backed,') })()"
expect "closing loop: the package step waits for the review pass, then the closing loop, and skips it when the review fails" 0 '^\[\["verify","close"\],\["verify"\]\]$' \
  closing_js "const order = []; let ok = true; globalThis.verify = async () => { order.push('verify'); return ok }; globalThis.closeAdvisories = async () => { order.push('close'); return true }; await readyToPackage(); const first = order.splice(0); ok = false; await readyToPackage(); return [first, order]"
expect "quality step: the archive and package step runs the quality step first when none is recorded, refused without one, and not again once recorded" 0 '^\[\["implement quality"\],false,\["verify","close"\]\]$' \
  closing_js "const order = []; globalThis.qualityReview = ''; globalThis.contributor = async (mode, d) => { order.push(mode + (d.startsWith('Every task of tasks.md is done. Run the quality step of card rule 10 now') ? ' quality' : '')); return false }; globalThis.verify = async () => { order.push('verify'); return true }; globalThis.closeAdvisories = async () => { order.push('close'); return true }; const ok = await readyToPackage(); const first = order.splice(0); qualityReview = '1/1/0'; await readyToPackage(); return [first, ok, order]"
expect "quality step: a restart reads the recorded quality review back, a malformed one dropped" 0 '^\["3/2/1",""\]$' \
  closing_js "globalThis.usage = {}; globalThis.firstPass = {}; globalThis.calibrated = {}; globalThis.restoreCalibration = () => {}; globalThis.restoreRouting = () => {}; globalThis.heldFindings = () => []; globalThis.addBacklog = () => {}; globalThis.handed = new Set(); globalThis.qualityReview = ''; globalThis.state = { change: 'c', 'metric.quality_review': '3/2/1' }; seed(); const a = qualityReview; qualityReview = ''; state = { change: 'c', 'metric.quality_review': '3/2' }; seed(); return [a, qualityReview]"
expect "closing loop: a start that commits nothing resets the offered findings and records its figures at once" 0 '^\{"awaiting":\[\],"flushes":\["\{\\"closed\\":0,\\"left\\":1\} forced"\]\}$' \
  closing_js "globalThis.commits = []; globalThis.open = ['quality advisory a.rb:1 wording']; globalThis.findings = () => open; await closeAdvisories(); return { awaiting, flushes }"
expect "closing loop: a restart restores the recorded figures and closeAdvisories then starts nothing" 0 '^\{"calls":\[\],"figures":\{"closed":2,"left":3\}\}$' \
  closing_js "globalThis.usage = {}; globalThis.firstPass = {}; globalThis.calibrated = {}; globalThis.restoreCalibration = () => {}; globalThis.restoreRouting = () => {}; globalThis.heldFindings = () => []; globalThis.addBacklog = () => {}; globalThis.handed = new Set(); globalThis.commits = []; globalThis.open = ['quality advisory a.rb:1 wording']; globalThis.findings = () => open; globalThis.state = { change: 'c', 'metric.advisories_closed': '2', 'metric.advisories_left': '3' }; seed(); await closeAdvisories(); return { calls, figures: closingFigures }"
expect "closing loop: the held figures are flushed before the re-review, so a stop during it records the loop" 0 '^\["\{\\"closed\\":0,\\"left\\":1\} forced"\]$' \
  closing_js "globalThis.commits = ['bbbbbbb']; globalThis.open = ['quality advisory a.rb:1 wording']; globalThis.findings = () => open; let seen = []; globalThis.verify = async () => { seen = flushes.slice(); return true }; await closeAdvisories(); return seen"
expect "closing loop: a restart restores the closing loop flag with the figures" 0 '^true$' \
  closing_js "globalThis.usage = {}; globalThis.firstPass = {}; globalThis.calibrated = {}; globalThis.restoreCalibration = () => {}; globalThis.restoreRouting = () => {}; globalThis.heldFindings = () => []; globalThis.addBacklog = () => {}; globalThis.handed = new Set(); globalThis.state = { change: 'c', 'metric.advisories_closed': '0', 'metric.advisories_left': '1' }; seed(); return closingLoop"
expect "closing loop: the metric line carries the figures once the loop ran" 0 ' advisories_closed=1 advisories_left=2"$' \
  calib_js "(() => { rework = 0; extra = 0; stopKind = 'none'; ciMinutes = null; ciWaitCalls = null; estimate = ''; planned = null; state = { change: 'c' }; closingFigures.closed = 1; closingFigures.left = 2; return metricLine() })()"
expect "closing loop: the closing mode is in the contributor file and its notes" 0 '^1 1$' \
  sh -c 'echo "$(grep -c "^### close-advisories\$" "$1/contributor.md") $(grep -c "^## Closing\$" "$2/docs/contributor-notes.md")"' _ "$agents" "$here/.."
expect "workflow: the merger's lines leave the CI stages to the record and closing starts" 0 "^1 0$" \
  sh -c 'echo "$(grep -c "queue(\`sh tools/run_state.sh ci-stages \${state.change} \${pushed}\`, pushed)" "$1") $(grep -c "ci-stages" "$2")"' _ "$wf" "$here/../.claude/agents/merger.md"
expect "workflow: CI is recorded at the pushed head, never the merger's reported head" 0 "^1 1 0$" \
  sh -c 'echo "$(grep -c "state.ci = \`green \${pushed}\`; phaseDone(.ci., pushed)" "$1") $(grep -c "ci \"\${result} \${pushed}\"" "$1") $(grep -c "phaseDone(.ci., m.head)" "$1")"' _ "$wf"
expect "deliver: the command records the weighted tokens" 0 "sh tools/run_state.sh tokens <change> <dir>" cat "$here/../.claude/commands/deliver.md"
expect "workflow: the security review's scope reads this start's records" 0 '^1$' grep -c "narrowedFrom(ran, '" "$wf"
expect "workflow: a resume past the push builds no merge records from the run state" 0 '^\[\]$' \
  speed_js 'mergeRecords({})'
expect "workflow: only this start's verdicts enter its records" 0 '^only verdicts$' \
  sh -c '[ "$(grep -c -E "ran\[" "$1")" = "$(grep -c -E "^  ran\[.(phase|review)[.]. [+] (name|kind)\] = |String[(]ran\[" "$1")" ] && ! grep -q -E "Object[.]assign[(]ran|settledRecords|gates[.]sh passed" "$1" && echo only verdicts' _ "$wf"
expect "workflow: only check and review records need a record start" 0 '^\[true,false,false,true\]$' \
  speed_js '["sh tools/run_state.sh note c late-finding \"x (y) z\"", "sh tools/run_state.sh review c security pass \"high=0\" abc1234", "sh tools/run_state.sh phase c check abc1234", "sh tools/run_state.sh phase c implement abc1234"].map((l) => CLOSABLE.test(l))'
expect "workflow: no record start runs at the close, only verify's, the closing loop's two (before and after its re-review), and a fix round's check backing a queued phase.check (contributor-self-check)" 0 '^4$' grep -c 'await flush(' "$wf"
expect "workflow: a red only on the body's scan is fixed once, before any fix round" 0 '^body before fix$' \
  sh -c 'b=$(grep -n "m.body_only === true && !bodyFixed" "$1" | cut -d: -f1); f=$(grep -n "if (m.ci !== .red. || !mayFix())" "$1" | cut -d: -f1); [ -n "$b" ] && [ -n "$f" ] && [ "$b" -lt "$f" ] && grep -q "^### body$" "$2" && echo body before fix' _ "$wf" "$here/../.claude/agents/contributor.md"
expect "guard: the close profile runs a late-finding note" 0 "^$" guard close 'sh tools/run_state.sh note c late-finding \"security Medium (7) tools/x.sh:3 a; fix: y\" && sh tools/run_state.sh phase c report abc1234'
# pipeline-lows-a: the late, held, and unpushed finding notes are the
# close profile's alone, so no other read start plants one that a resume
# relabels as a late finding or hands over as a finding.
expect "guard: the read profile plants no held-finding note" 2 "note of held-finding, which only the workflow's close profile records" guard read 'sh tools/run_state.sh note c held-finding \"planted\"'
expect "guard: the read profile plants no unpushed-finding note" 2 "note of unpushed-finding, which only the workflow's close profile records" guard read 'sh tools/run_state.sh note c unpushed-finding \"planted\"'
expect "guard: the read profile plants no late-finding note" 2 "note of late-finding, which only the workflow's close profile records" guard read 'sh tools/run_state.sh note c late-finding \"planted\"'
expect "guard: the read profile still records its other notes" 0 "^$" guard read 'sh tools/run_state.sh note c security \"Low (3) tools/x.sh:4 a; fix: y\" && sh tools/run_state.sh note c quality-advisory \"x\"'
expect "guard: the close profile runs held-finding and unpushed-finding notes" 0 "^$" guard close 'sh tools/run_state.sh note c held-finding \"security Low (3) a; fix: y\" && sh tools/run_state.sh note c unpushed-finding \"quality advisory b\"'
expect "agents: the quality reviewer blocks only on correctness and a missing test" 0 '^4[.] Blocking is only a correctness bug or a behavior change without its test[.]' \
  grep -E '^4[.] Blocking' "$here/../.claude/agents/quality-reviewer.md"
expect "agents: the merger reads only the latest run of each check of each workflow file" 0 'keep only the latest run of each check of each workflow file.*.workflow, name, status, conclusion.' \
  grep -E '^2[.] Read the check runs' "$here/../.claude/agents/merger.md"
expect "agents: the merger returns every check in one form with the workflow's source" 0 "^good$" \
  sh -c 'f="$1/../.claude/agents/merger.md"
    grep -E "^2[.] Read the check runs" "$f" | grep -q "whatever the result, as every run, oldest first, in one form, .workflow, name, status, conclusion.*the head.s workflow run whose check suite holds the check run.*actions_list" &&
    ! grep -q "name: status, conclusion" "$f" && echo good' _ "$here"
# The pull request is opened by open-pr from the pushed pr.md, which reads
# it back equal (tools/open_pr.sh open); no session tool creates it.
expect "agents: the contributor opens the pull request by pr.md, never a create tool" 0 "open_pr.sh write .*Never call a pull request create tool or API" \
  grep -E '^3[.] Write the body' "$here/../.claude/agents/contributor.md"
expect "agents: the contributor holds no pull request create tool" 1 "^$" \
  grep -n create_pull_request "$here/../.claude/agents/contributor.md"
# No session writes a pull request: the contributor holds no GitHub tool,
# and its hook sends every MCP tool to the guard, which refuses one it does
# not judge; a title or body fix reaches the pull request as pr.md.
expect "agents: the contributor holds no GitHub tool" 1 "^$" \
  sh -c 'sed -n "s/^tools: //p" "$1" | grep -n "mcp__"' _ "$here/../.claude/agents/contributor.md"
expect "agents: the body mode pushes pr.md, never a tool" 0 "^pushes$" \
  sh -c 'b=$(sed -n "/^### body$/,/^## /p" "$1"); printf "%s\n" "$b" | grep -q "rewrite .pr.md. as in package step 3, commit, and push with .sh tools/run_state.sh push <change> --ci-fix." && ! printf "%s\n" "$b" | grep -q -i -E "update tool|mcp|no push" && echo pushes' _ "$here/../.claude/agents/contributor.md"
expect "agents: the wait mode commits and pushes nothing" 0 "^No commit, no push[.]$" \
  sh -c 'sed -n "/^### wait$/,/^### /p" "$1" | grep -o "No commit, no push[.]"' _ "$here/../.claude/agents/contributor.md"
expect "agents: no agent file names the pull request update tool" 1 "^$" grep -l update_pull_request "$agents"/*.md
expect "agents: the contributor file is under 7000 bytes" 0 "^under$" \
  sh -c '[ "$(wc -c < "$1")" -lt 7000 ] && grep -q -x -F ".claude/agents/contributor.md 6999" "$2" && echo under' _ "$here/../.claude/agents/contributor.md" "$here/docs_lint.sh"
# The wait polls up to MAX_WAIT (540 s), past the Bash tool's 120 s default.
expect "agents: the contributor waits for the pull request in the foreground" 0 'open_pr.sh wait <change>` in the foreground [(]Bash timeout 600000' \
  grep -E '^5[.] Run `sh tools/open_pr[.]sh wait' "$here/../.claude/agents/contributor.md"
expect "workflow: a package step without a pull request number stops the run" 0 '^\["47","","",""\]$' \
  work_js "[packagedPr({ pr: 47 }), packagedPr({ pr: 0 }), packagedPr({ status: 'stopped' }), packagedPr(null)]"
expect "workflow: a resume past the push with no number only waits" 0 '^\["wait","wait","merge","package","package"\]$' \
  work_js "[packageStep({ pushed: '0123456789abcdef0123456789abcdef01234567', pr: '' }), packageStep({ pushed: '0123456789abcdef0123456789abcdef01234567' }), packageStep({ pushed: '0123456789abcdef0123456789abcdef01234567', pr: '47' }), packageStep({ pr: '47' }), packageStep(null)]"
expect "workflow: the wait step starts the wait mode, never the package step" 0 "^wait before package$" \
  sh -c 'w=$(grep -n "^  if (step === .wait.) {$" "$1" | cut -d: -f1); p=$(grep -n "^  if (step === .package.) {$" "$1" | cut -d: -f1); c=$(grep -n "await contributor(.wait., .The push recorded" "$1" | cut -d: -f1); [ -n "$w" ] && [ -n "$c" ] && [ "$w" -lt "$c" ] && [ "$c" -lt "$p" ] && echo wait before package' _ "$wf"
expect "workflow: a body start's pushed sha is kept" 0 '^"1bcdef0123456789abcdef0123456789abcdef01"$' \
  work_js "keepPushed('body', '', { status: 'done', pushed: '1bcdef0123456789abcdef0123456789abcdef01' })"
expect "workflow: a contributor that finished is done" 0 '^[{]"next":"done","left":\[\][}]$' \
  work_js "(r => continuation(r, workLeft(r), 0))({ status: 'done' })"
expect "workflow: a capped contributor start is continued with what it left" 0 '^[{]"next":"continue","left":\["4.2 the docs"\][}]$' \
  work_js "(r => continuation(r, workLeft(r), 0))({ status: 'partial', remaining: ['4.2 the docs'] })"
expect "workflow: a capped contributor naming nothing left resumes from tasks.md" 0 '"left":\["the unchecked tasks of tasks.md"\]' \
  work_js "(r => continuation(r, workLeft(r), 1))({ status: 'partial', remaining: [] })"
expect "workflow: a contributor start with no result is continued" 0 '^[{]"next":"continue","left":\[\][}]$' \
  work_js "continuation(null, null, 0)"
# The brief or the resume brief only: a field passed beside the arguments,
# such as the user's latest chat message, is dropped before any start's
# prompt is built, and the workflow reads its arguments nowhere else.
expect "workflow: a start's prompt holds only the brief or the resume brief" 0 '^\[[{]"brief":"b"[}],[{]"change":"c","brief":"b"[}],[{]"brief":"x"[}],[{][}]\]$' \
  js "$wf" "ARG_KEYS startInput" '[startInput({ brief: "b", message: "the latest chat message" }), startInput({ change: "c", brief: "b", chat: "m", note: "n" }), startInput("x"), startInput(null)]'
expect "workflow: the arguments are read only through startInput" 0 '^1 1$' \
  sh -c 'echo "$(grep -v "^ *//" "$1" | grep -c -w args) $(grep -c -x "const input = startInput(args)" "$1")"' _ "$wf"
expect "workflow: the resume brief names only the queue plan-needed read" 0 '^\[true,true,true\]$' \
  js "$wf" "resumeBrief" '(([a, b, c]) => [/^the item of build\/plan\/queue-feature[.]md or queue-backlog[.]md, the waiting sprint plan, that names `c`/.test(a) && !/docs\/queue/.test(a), /^the item of docs\/queue-feature[.]md or queue-backlog[.]md that names `c`/.test(b) && !/build\/plan/.test(b), /^the item of docs\/queue-feature[.]md or queue-backlog[.]md [(]build\/plan\/ while a sprint plan waits there[)]/.test(c)])([resumeBrief("c", "needed: c is not the head of build/plan/queue-backlog.md (x)"), resumeBrief("c", "not needed: c heads docs/queue-backlog.md, estimated small, and no pending change holds a proposal or finding"), resumeBrief("c", "")])'
# Every contributor start is built by contributor() from contributorTask
# with the brief, so a hold for the user reaches the package start too.
expect "workflow: the brief, a hold for the user included, reaches every contributor start" 0 '^true$' \
  js "$wf" "MERGE_MAIN SELF_CHECK CONTRIBUTOR_CARD contributorTask" '["implement", "fix", "package", "wait", "push", "body"].every((m) => contributorTask(m, "the item; hold for the user before the push", "d").startsWith(`Mode: ${m}. Brief: the item; hold for the user before the push. d`))'
expect "workflow: every contributor start goes through contributorTask with the brief" 0 '^1 1$' \
  sh -c 'echo "$(grep -c "agentType: .contributor." "$1") $(grep -c "contributorTask(mode, brief, detail)" "$1")"' _ "$wf"
expect "workflow: a contributor with a question stops" 0 '^[{]"next":"stop"' \
  work_js "(r => continuation(r, workLeft(r), 0))({ status: 'stopped', question: 'which scope?' })"
expect "workflow: a start still unfinished after the continuations stops" 0 '^\["stop","stop",2\]$' \
  work_js "[continuation(null, null, CONTINUES).next, continuation({ status: 'partial', remaining: ['x'] }, ['x'], CONTINUES).next, CONTINUES]"
expect "workflow: a capped review is continued over the files it left" 0 '^[{]"next":"continue","left":\["tools/gates.sh"\][}]$' \
  work_js "(r => continuation(r, reviewLeft(r), 0))({ head: 'abc1234', blocking: [], advisory: [], not_reviewed: ['tools/gates.sh'] })"
expect "workflow: a security review that did not run is continued whole" 0 '^[{]"next":"continue","left":\["the whole diff"\][}]$' \
  work_js "(r => continuation(r, reviewLeft(r), 0))({ ran: false, head: 'abc1234', findings: [] })"
expect "workflow: a covered review is done" 0 '^[{]"next":"done"' \
  work_js "(r => continuation(r, reviewLeft(r), 0))({ ran: true, head: 'abc1234', findings: [], not_reviewed: [] })"
expect "workflow: a continued review keeps the findings of both starts" 0 '^[{]"head":"abc1234","blocking":\["a","c"\],"advisory":\["b"\],"not_reviewed":\[\][}]$' \
  work_js "combineReviews({ head: 'abc1234', blocking: ['a'], advisory: ['b'], not_reviewed: ['f'] }, { head: 'abc1234', blocking: ['c'], advisory: ['b'], not_reviewed: [] })"
expect "workflow: a continued review keeps the in-place fixes the first start confirmed" 0 '^\[\["x","y"\],\["x"\]\]$' \
  work_js "[combineReviews({ head: 'abc1234', blocking: [], advisory: [], fixed_in_place: ['x'] }, { head: 'abc1234', blocking: [], advisory: [], fixed_in_place: ['x', 'y'] }).fixed_in_place, combineReviews({ ran: true, head: 'abc1234', findings: [], fixed_in_place: ['x'] }, { ran: true, head: 'abc1234', findings: [], not_reviewed: [] }).fixed_in_place]"
expect "workflow: a security review with files left never passes" 0 "if [(]!s [|][|] reviewLeft[(]s[)][.]length[)]" grep -F 'if (!s || reviewLeft(s).length)' "$wf"
full=abcdef0123456789abcdef0123456789abcdef01
expect "workflow: the merger gets the full pushed sha" 0 "^\"$full\"$" work_js "pushedHead('$full', 'abcdef012345')"
expect "workflow: a pushed sha other than the reported head is refused" 0 '^\["","",""\]$' \
  work_js "[pushedHead('1bcdef0123456789abcdef0123456789abcdef01', 'abcdef012345'), pushedHead('abcdef012345', 'abcdef012345'), pushedHead('$full', '')]"
expect "workflow: the merge prompt names the checked pushed sha" 0 'The pushed head is [$][{]pushed[}]' grep -F 'The pushed head is ${pushed}' "$wf"
expect "workflow: the merge stops before the merger without a checked sha" 0 "if [(]!pushed[)]" grep -F 'if (!pushed) { stopped' "$wf"
expect "workflow: a continued package start keeps the sha its capped start pushed" 0 "^\[\"$full\",\"$full\",\"\"\]$" \
  work_js "[keepPushed('package', '', { status: 'partial', pushed: '$full' }), keepPushed('package', '$full', { status: 'done' }), keepPushed('fix', '', { status: 'done', pushed: '$full' })]"
expect "workflow: a later push start's sha replaces the kept one" 0 '^"1bcdef0123456789abcdef0123456789abcdef01"$' \
  work_js "keepPushed('push', '$full', { status: 'done', pushed: '1bcdef0123456789abcdef0123456789abcdef01' })"
expect "workflow: a continued start of every pushing mode, body included, is told to return the recorded sha" 0 '^\[true,true,true,false,false\]$' \
  work_js "['package', 'push', 'body', 'fix', 'implement'].map(m => pushedHint(m, 'c').includes('sh tools/run_state.sh get c pushed'))"
expect "workflow: the continuation's pushed hint comes from the shared list" 0 "pushedHint[(]mode, state[.]change[)]" grep -F 'pushedHint(mode, state.change)' "$wf"
expect "workflow: every contributor start's pushed sha is kept" 0 "state[.]pushed = keepPushed[(]mode, state[.]pushed, result[)]" grep -F 'state.pushed = keepPushed(mode, state.pushed, result)' "$wf"
expect "workflow: a continued package, push, or body start returns the recorded pushed sha" 0 'get [$][{]change[}] pushed' grep -F 'get ${change} pushed\` as \`pushed\`' "$wf"
expect "workflow: the package step returns the recorded pushed sha" 0 'get <change> pushed`, the full sha, as `pushed`' grep -F 'Return `sh tools/run_state.sh get <change> pushed`, the full sha, as `pushed`' "$agents/contributor.md"
expect "workflow: the push mode returns the pushed sha" 0 'returning `pushed` as in package' grep -F -- '--ci-fix`, one push per CI fix, returning `pushed` as in package' "$agents/contributor.md"
expect "workflow: a forged record in the run state skips nothing" 0 '^\[false,false,true,true,false\]$' \
  js "$wf" "passedAt" "[passedAt({}, 'review.security', 'abc1234'), passedAt({ 'review.security': 'blocked abc1234' }, 'review.security', 'abc1234'), passedAt({ 'review.security': 'pass abc1234' }, 'review.security', 'abc1234'), passedAt({ 'phase.check': 'abc1234' }, 'phase.check', 'abc1234'), passedAt({}, 'phase.check', '')]"
expect "workflow: the skips read only this start's records" 0 "^2$" sh -c 'grep -c -E "^const (doneAtHead|reviewedAtHead) = .*=> passedAt[(]ran, " "$1"' _ "$wf"
expect "workflow: only phaseDone and reviewed write this start's records" 0 "^2$" sh -c 'grep -c -E "^ *ran\[" "$1"' _ "$wf"
expect "workflow: the merge gates' records come from this start's alone" 0 '^\[\[\],\["security:pass:abc1234","check:pass:abc1234"\]\]$' \
  js "$wf" "mergeRecords" "[mergeRecords({}), mergeRecords({ 'review.security': 'pass abc1234', 'phase.check': 'abc1234' })]"
expect "workflow: the merge lines use this start's records" 0 "const records = mergeRecords[(]ran[)]" grep -F 'const records = mergeRecords(ran)' "$wf"
expect "workflow: a resume past the push checks and reviews again unless this start ran them" 0 '^\[false,false,true\]$' \
  js "$wf" "ranAll" "[ranAll({}), ranAll({ 'review.security': 'pass a', 'phase.check': 'a' }), ranAll({ 'review.security': 'blocked b', 'review.bench': 'pass a', 'phase.check': 'a' })]"
expect "workflow: the resume check reads this start's records" 0 "if [(]!ranAll[(]ran[)][)]" grep -F "if (!ranAll(ran))" "$wf"
expect "workflow: the resume check runs verify without fixes" 0 "verify[(]false[)]" grep -F "verify(false)" "$wf"
# A resume past the push gets one review fix round a run, pushed once more
# as a review fix; the security review runs over the whole diff in it
# (rework-guards).
expect "workflow: a resume past the push with a new blocking quality finding runs one fix round" 0 '^""$' \
  js "$wf" "resumeFix" "resumeFix('review', 0)"
expect "workflow: a second review fix round is refused" 0 '^\["a second review fix round is refused: one is allowed a run","a second review fix round is refused: one is allowed a run"\]$' \
  js "$wf" "resumeFix" "[resumeFix('review', 1), resumeFix('review', '1')]"
expect "workflow: a resume's failed check or benchmark gets no fix round" 0 '^\[true,true\]$' \
  js "$wf" "resumeFix" "[/only a blocking review/.test(resumeFix('check', 0)), /only a blocking review/.test(resumeFix('bench', 0))]"
expect "workflow: the round reads the run state's review fixes and this start's" 0 "^1$" grep -c -F "resumeFix(by, Number(state.review_fixes || 0) + reviewFixRounds)" "$wf"
expect "workflow: a passed resume pushes a head past the recorded push as the review fix" 0 '^\["push","push"\]$' \
  js "$wf" "pushedHead resumePush" "[resumePush('$full', 'bbcdef012345', 0), resumePush('$full', 'bbcdef012345', undefined)]"
expect "workflow: a passed resume at the pushed head pushes nothing" 0 '^\["",""\]$' \
  js "$wf" "pushedHead resumePush" "[resumePush('$full', 'abcdef012345', 0), resumePush('', 'abcdef012345', 0)]"
expect "workflow: a head past the push after the review fix push stops with its reason" 0 '^true$' \
  js "$wf" "pushedHead resumePush" "/is not the pushed head .* one review fix push was made/.test(resumePush('$full', 'bbcdef012345', '1'))"
expect "workflow: the resume asks for the push from the run state, not this start's rounds" 0 "^1$" grep -c -F "const push = stopped ? '' : resumePush(state.pushed, head, state.review_fixes)" "$wf"
# A merge refused because main moved takes one path a run (merge-main-path).
expect "workflow: a green merge refused because main moved takes the main-moved path once" 0 '^\["merge",true\]$' \
  js "$wf" "mainMoved" "[mainMoved({ ci: 'green', merged: false, main_moved: true, head: 'abc1234' }, 0), /^a second merge refused because main moved, at abc1234: one main-moved push is allowed a run; 405$/.test(mainMoved({ ci: 'green', merged: false, main_moved: true, head: 'abc1234', problem: '405' }, '1'))]"
expect "workflow: no main-moved path without a green refusal for a moved main" 0 '^\["","",""\]$' \
  js "$wf" "mainMoved" "[mainMoved({ ci: 'green', merged: false, problem: 'gates' }, 0), mainMoved({ ci: 'red', merged: false, main_moved: true }, 0), mainMoved({ ci: 'green', merged: true, main_moved: true }, 0)]"
expect "workflow: the merge loop counts the run state's main-moved pushes and this start's" 0 "^1$" grep -c -F "const moved = mainMoved(m, Number(state.main_moved || 0) + mainMovedPushes)" "$wf"
expect "workflow: the moved-main merge is pushed with --main-moved, then CI and the merge run again" 0 "^1$" \
  grep -c "await contributor('push', .Push the merge of the moved main with .*sh tools/run_state.sh push [\$]{state.change} --main-moved" "$wf"
expect "workflow: the security review carries over only from its pass, no quality review needed" 0 '^\["abc1234","",""\]$' \
  js "$wf" "COMMIT carryFrom" "[carryFrom({ 'review.security': 'pass abc1234' }), carryFrom({ 'review.security': 'blocked abc1234' }), carryFrom({ 'review.quality': 'pass abc1234' })]"
expect "workflow: the reviews stand only on a moved line naming the head and the reviewed commit" 0 '^\[true,false,false,false\]$' \
  js "$wf" "COMMIT sameCommit CARRIED carried" "[carried('moved: the change is the same at abcdef012345 as at 111111222222: x', 'abcdef012345', '111111222222'), carried('moved: the merge changed files of the change: a.rb; the reviews run again at abcdef012345', 'abcdef012345', '111111222222'), carried('moved: the change is the same at bbcdef012345 as at 111111222222: x', 'abcdef012345', '111111222222'), carried('', 'abcdef012345', '111111222222')]"
expect "workflow: the check after a main-moved merge asks for the moved line and carries only on a pass" 0 "^2$" \
  grep -c -F -e 'moved: movedFrom ? `${rs} moved ${change} ${movedFrom}`' -e '        if (movedFrom) carryReviews(c.moved)' "$wf"
expect "workflow: a same-logic conflict of the main-moved start goes to the contributor, not a stop" 0 '^true$' \
  js "$wf" "movedTask" "(() => { globalThis.state = { change: 'mm' }; const t = movedTask('405'); return /run_state.sh merge-main mm/.test(t) && /the same logic included, without stopping to ask/.test(t) && !/return stopped/.test(t) })()"
expect "workflow: first.ci keeps the green read before main moved" 0 '^1$' \
  js "$wf" "firstPass verdict" "(() => { verdict('ci', true); verdict('ci', false); return firstPass.ci })()"
expect "workflow: the review fix round pushes with --review-fix" 0 "^1$" \
  grep -c "await contributor('push', .Push the review fix of this resume past the push with .*sh tools/run_state.sh push [\$]{state.change} --review-fix" "$wf"
expect "workflow: the review fix round reviews security over the whole diff" 0 "^1$" grep -c -F "const since = reviewFixRounds ? '' : narrowedFrom(ran, 'security', head)" "$wf"
expect "workflow: the resume start stops on a refused init" 0 "^1$" grep -c -F "when it refuses (a merged change name), stop with its message as reason" "$wf"
expect "workflow: the implement and fix prompts carry the self-check" 0 '^\[true,true,false\]$' \
  js "$wf" "MERGE_MAIN SELF_CHECK CONTRIBUTOR_CARD contributorTask" "['implement', 'fix', 'package'].map((m) => /every behavior the change adds or alters has a test.*docs[/]actions[.]md[)] is updated.*compared against the brief/.test(contributorTask(m, 'b', 'd')))"
expect "contributor: the self-check is in the implement steps" 0 "^1 1 1$" \
  sh -c 'echo "$(grep -c -E "^5[.] Self-check before returning: every behavior added or altered and every delta spec scenario has a test proving it; every document describing it [(]README[.]md, CLAUDE[.]md, and the architecture, codebase map, compatibility, and actions docs[)] is current.*the diff matches the brief, anything extra named" "$1") $(grep -c "self-check and commit as in implement" "$1") $(grep -c -F -- "--review-fix\`, once a run" "$1")"' _ "$agents/contributor.md"
# The rules card (contributor-checklist): the agent file's top block and the
# constant every contributor start carries are the same bytes, in every mode.
expect "contributor: every start's prompt carries the rules card byte for byte" 0 '^\[true,true,true,true,true,true,true\]$' \
  js "$wf" "MERGE_MAIN SELF_CHECK CONTRIBUTOR_CARD contributorTask" "(() => { const l = require('fs').readFileSync('$agents/contributor.md', 'utf8').split('\\n'); const i = l.indexOf('Rules card:'); const card = l.slice(i, i + 11).join('\\n'); return ['implement', 'fix', 'package', 'wait', 'push', 'moved', 'body'].map((m) => contributorTask(m, 'b', 'd').endsWith('\\n' + card)) })()"
expect "contributor: the rules card is ten rules in at most 15 lines" 0 '^10 11$' \
  sh -c 'c=$(sed -n "/^Rules card:\$/,/^10[.] /p" "$1"); echo "$(printf "%s\n" "$c" | grep -c -E "^[0-9]+[.] ") $(printf "%s\n" "$c" | wc -l | tr -d " ")"' _ "$agents/contributor.md"
expect "contributor: the card opens the file's body, before the mandate" 0 '^1$' \
  sh -c 'awk "/^Rules card:\$/ { c = NR } /^## Mandate\$/ { m = NR } END { print (c > 0 && c < m) ? 1 : 0 }" "$1"' _ "$agents/contributor.md"
expect "contributor: the self-check names each checklist point and the self-review" 0 '^10$' \
  sh -c 's=$(grep "^5[.] Self-check before returning" "$1"); n=0; for p in "empty range" "CRLF" "UTF-16 and multi-byte" "trailing blanks" "last line" "empty buffer" "a test per behavior change" "helper searched first" "spec text matching the code" "self-review"; do printf "%s\n" "$s" | grep -q -F "$p" && n=$((n + 1)); done; echo $n' _ "$agents/contributor.md"
expect "planner: a change editing the merge gate's rules lands that edit first" 0 "^1$" \
  grep -c -F "A change editing the merge gate's own rules (\`tools/rules.sh\` RECORDS_RE and the other patterns main's \`tools/gates.sh merge\` reads) lands that edit first as its own small change" "$agents/planner.md"
expect "planner: the size check splits a brief of three or more parts or areas, sizes up after two overruns, and splits what a round-limit stop left" 0 "^1 1 1$" \
  sh -c 's=$(grep "^3[.] Size check:" "$1"); echo "$(printf "%s\n" "$s" | grep -c -F "A brief of three or more independently testable parts or map areas, or large outside the roadmap, is split into balanced changes") $(printf "%s\n" "$s" | grep -c -F "one size up when the last two went over budget") $(printf "%s\n" "$s" | grep -c -F "on a stop at the round limit, \`notes\` proposes the split of what is left")"' _ "$agents/planner.md"
expect "claude: the Agents section names the lanes rule" 0 "^2$" \
  sh -c 'sed -n "/^## Agents/,/^## Stack/p" "$1" | grep -o -e "^- Lanes: each delivery runs in its own worktree .tmp/[.]lane-<change>." -e "may start one feature-lane and one backlog-lane delivery at once, never two of one lane" | wc -l | tr -d " "' _ "$here/../CLAUDE.md"
expect "claude: the Agents section names the self-check, the review fix, the gate-rules rule, and the merged-name refusal" 0 "^4$" \
  sh -c 'sed -n "/^## Agents/,/^## Stack/p" "$1" | grep -o -e "It self-checks tests, docs, and the brief" -e "may fix a new blocking review once (.push --review-fix.)" -e "an edit of the merge gate.s rules (.tools/rules.sh.) goes first" -e ".init. refuses a merged name" | wc -l | tr -d " "' _ "$here/../CLAUDE.md"
expect "workflow: the green line fetches and adds the copy with no global configuration or hook" 0 "^2$" sh -c 'grep -c -F -e "const PINNED_GIT = '\''GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git --no-replace-objects -c core.hooksPath=/dev/null'\''" -e "&& \${PINNED_GIT} fetch -q --refmap= origin +refs/heads/main:refs/remotes/origin/main && \${PINNED_GIT} for-each-ref --sort=-refname refs/replace refs/remotes/origin/main | cut -f2" "$1"' _ "$wf"
# A local bare origin planted after the push, by branch code the checks
# ran: the green line's origin check, the script's, fails before the
# fetch, whose main would bring its own gates and guard, and main's guard
# refuses the fetch; the hosted repository passes both.
expect "workflow: the green line checks origin before its fetch" 0 "originCheck" grep -F '&& ${originCheck()} && ${PINNED_GIT} fetch -q --refmap= origin' "$wf"
# The check as the workflow builds it, its two pinned ids replaced by the
# fixture's (inv_ids).
origin_check=$(js "$wf" "PINNED_GIT ORIGIN_IDS originCheck" "originCheck()" | sed 's/^"//; s/"$//; s/\\\\/\\/g' |
  sed -E "s/'[0-9a-f]{40}[|][0-9a-f]{40}'\$/'$inv_ids'/")
expect "workflow: the origin check under test holds the fixture's ids" 0 "^ok$" sh -c 'case $1 in *" hash-object --stdin | grep -q -x -E '\''$2'\''") echo ok ;; esac' _ "$origin_check" "$inv_ids"
fresh planted
git_q remote add origin "$inv.git"
expect "workflow: the origin check passes the hosted repository" 0 "^ok$" sh -c "$origin_check && echo ok"
passes_form() {
  git_q remote set-url origin "$2"
  expect "workflow: the origin check passes the $1 form" 0 "^ok$" sh -c "$origin_check && echo ok"
}
passes_form https "$inv"
fails_form() {
  git_q remote set-url origin "$2"
  expect "workflow: the origin check fails the $1 form" 1 "^$" sh -c "$origin_check"
}
fails_form ssh "$inv_ssh"
fails_form "ssh .git" "$inv_ssh.git"
fails_form scp "$inv_scp"
fails_form "scp .git" "$inv_scp.git"
git_q remote set-url origin "$inv/"
expect "workflow: the origin check fails a trailing slash" 1 "^$" sh -c "$origin_check"
git_q remote set-url origin "https:/""/u""@host.invalid/o/r.x.git"
expect "workflow: the origin check fails a user before the host" 1 "^$" sh -c "$origin_check"
git_q remote set-url origin "$inv.git"
PROJECT=$PWD
expect "guard: merger fetches from the hosted repository" 0 "^$" guard merger 'git fetch -q --prune origin'
# The green line fetches main by its own refspec, reading no configured
# one; any other refspec is refused, and every call while the repository
# maps a ref other than a clone's onto origin/main.
expect "guard: merger fetches main by its pinned refspec" 0 "^$" guard merger 'git fetch -q --refmap= origin +refs/heads/main:refs/remotes/origin/main'
expect "guard: merger refuses the pinned refspec reading the configured one" 2 "git fetch other than" guard merger 'git fetch -q origin +refs/heads/main:refs/remotes/origin/main'
expect "guard: merger refuses another refspec onto origin/main" 2 "git fetch other than" guard merger 'git fetch -q --refmap= origin +refs/heads/x:refs/remotes/origin/main +refs/heads/main:refs/remotes/origin/main'
git_q config remote.origin.fetch '+refs/heads/x:refs/remotes/origin/main'
expect "guard: a fetch refspec other than a clone's refuses every call" 2 "every call while remote.origin.fetch is" guard read 'git status'
git_q config --add remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
expect "guard: a second fetch refspec refuses every call" 2 "every call while remote.origin.fetch is" guard merger 'git fetch -q --refmap= origin +refs/heads/main:refs/remotes/origin/main'
git_q config --unset-all remote.origin.fetch
expect "guard: no fetch refspec refuses nothing" 0 "^$" guard read 'git status'
git_q config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
git_q init -q --bare "$work/planted.git"
git_q push -q "$work/planted.git" HEAD:refs/heads/main 2>/dev/null
git_q remote set-url origin "$work/planted.git"
expect "workflow: the origin check fails a local bare origin planted after the push" 1 "^$" sh -c "$origin_check"
expect "guard: merger refuses a fetch from a planted local origin" 2 "a local repository or a remote helper" guard merger 'git fetch -q --prune origin'
expect "guard: the security reviewer refuses a fetch from a planted local origin" 2 "a local repository or a remote helper" guard read 'git fetch -q origin'
git_q remote set-url origin "file:/""/$work/planted.git"
expect "workflow: the origin check fails a file: origin" 1 "^$" sh -c "$origin_check"
git_q remote set-url origin "ext::sh -c true"
expect "guard: merger refuses a fetch through a remote helper" 2 "a local repository or a remote helper" guard merger 'git fetch -q --prune origin'
git_q remote set-url origin "$inv.git"
git_q config url."$work/planted.git".insteadOf "$inv.git"
expect "workflow: the origin check fails an insteadOf to a local origin" 1 "^$" sh -c "$origin_check"
git_q config --unset url."$work/planted.git".insteadOf
git_q remote set-url origin "https:/""/host.invalid/o/rex.git"
expect "workflow: the origin check fails another repository" 1 "^$" sh -c "$origin_check"
unset PROJECT
# ORIGIN_IDS begins with the one id every hook line pins, the https form
# without .git, and holds two distinct ids, the same form with .git last.
hook_ids=$(sed -n -E "s/^ *command: .* in ([0-9a-f]{40})[)].*/\1/p" "$agents"/*.md | sort -u)
expect "workflow: originCheck's ids are the hook lines' id, with and without .git" 0 '^true$' \
  js "$wf" "ORIGIN_IDS" "'$hook_ids'.split('|').length === 1 && ORIGIN_IDS[0] === '$hook_ids' && ORIGIN_IDS.length === 2 && new Set(ORIGIN_IDS).size === 2 && ORIGIN_IDS.every((i) => /^[0-9a-f]{40}$/.test(i))"
cd "$work" || exit 1
areas=$(grep -c -E '^## [0-9]+[.] ' "$here/../docs/codebase-map.md")
expect "periodic: MAP_AREAS is the map's count of areas" 0 "^const MAP_AREAS = $areas$" grep '^const MAP_AREAS = ' "$pwf"
expect "periodic: the quality slices cover every area once" 0 '^true$' \
  js "$pwf" "MAP_AREAS QUALITY_SLICES areaSlices" "(a => a.length === QUALITY_SLICES && a.flat().join(',') === Array.from({ length: MAP_AREAS }, (_, i) => i + 1).join(','))(areaSlices(MAP_AREAS, QUALITY_SLICES))"
expect "periodic: the areas left are kept to the start's slice" 0 '^\[\[3\],\[1,2,3\],\[\]\]$' \
  js "$pwf" "areasLeft" "[areasLeft({ head: 'abc1234', not_reviewed: [3, 9] }, [1, 2, 3]), areasLeft(null, [1, 2, 3]), areasLeft({ head: 'abc1234', not_reviewed: [] }, [1, 2, 3])]"
expect "periodic: missedOf keeps only its own kind's values" 0 '^\[\["ci"\],\[3\],\[\]\]$' \
  js "$pwf" "SECURITY_AREAS MAP_AREAS missedOf" "[missedOf({ not_reviewed: ['ci', 3] }, 'security'), missedOf({ not_reviewed: ['ci', 3, 99] }, 'quality'), missedOf(null, 'security')]"
expect "periodic: each quality start has its own worktree" 0 'tmp/[.]review-quality-[$][{]n[}]' grep '^const taskAreas = ' "$pwf"
expect "periodic: the quality record states its coverage" 0 'covered=[$][{]MAP_AREAS - ' grep -F 'covered=${MAP_AREAS - ' "$pwf"
# Sprint planning: review-due first, ending when not due; the security
# reviewer records nothing and the planner reviews quality, the workflow
# recording what it keeps; the sweep in an even sprint; each start's cap
# under its agent's maxTurns; no quality reviewer, skeptic, or records run
# (planner-loop).
swf="$here/../.claude/workflows/sprint-planning.js"
sprint_js() {
  js "$swf" "CHANGE parseDue" "$1"
}
expect "sprint: a not due line is not parsed as due" 0 '^\[null,null\]$' \
  sprint_js "[parseDue('not due: sprint-1 has 3 of 5 changes merged (a, b, c)'), parseDue('not due: sprint-2 is planned; its plan waits in build/plan/ for the next package step')]"
expect "sprint: a due line names the sprint, its changes, and its diff" 0 '^[{]"sprint":"sprint-1","number":1,"names":\["a","b-c"\],"base":"abc1234","tip":"origin/main","sweep":false[}]$' \
  sprint_js "parseDue('due: sprint-1 has 2 changes merged (a, b-c); combined diff abc1234..origin/main; sweep: no')"
expect "sprint: the sweep runs in an even sprint" 0 '^true$' \
  sprint_js "parseDue('due: sprint-2 has 5 changes merged (a, b, c, d, e); combined diff abc1234..origin/main; sweep: yes').sweep"
# planner-loop: a sprint close starts no skeptic and no records run; the next
# delivery's package step applies the plan. The one quality-reviewer start is
# the continued review over the files the planner's review left
# (sprint-review-coverage).
expect "sprint: a sprint close starts one quality reviewer, the continued start, no skeptic, and no records run" 0 "^1 0 0 0 0$" \
  sh -c 'echo "$(grep -c "agentType: .quality-reviewer." "$1") $(grep -c -i "skeptic" "$1") $(grep -c "deliver-change[.]js" "$1") $(grep -c "records-merged\|recordsRun\|recordsLine" "$1") $(grep -c "phase(.Records.)" "$1")"' _ "$swf"
expect "sprint: the starts are the runner, the security reviewer, the planner, and the quality reviewer's continued start" 0 "^runner security-reviewer planner quality-reviewer$" \
  sh -c 'grep -o "agentType: .[a-z-]*." "$1" | grep -v "[$]" | sed "s/agentType: .//; s/.$//" | awk "!seen[\$0]++" | tr "\n" " " | sed "s/ $//"; echo' _ "$swf"
# The report's next-queue line: applied by the next delivery's package
# step, or held by a security finding until a change after it merged.
expect "sprint: the next queue line names the carrying package step or the hold" 0 '^\["the next delivery.s package step applies the plan [(]groom[)], the sprint.s records in its own pull request","held by 1 blocking sprint security finding[(]s[)]; deliver the security fix first: the first delivery planned after it merged applies the plan in its package step [(]groom[)]"\]$' \
  js "$swf" "queueHeld queueLine" "[queueLine(queueHeld(0, [])), queueLine(queueHeld(1, []))]"
expect "sprint: the report's next queue line is queueLine's" 0 '^1$' grep -c -F '`Next queue: ${queueLine(held)}`' "$swf"
# The sprint review covers the whole combined diff, no path filter, so the
# record keepers the gates trust (tools/run_state.sh and the workflows)
# are reviewed with every other file.
expect "sprint: the sprint review covers the whole combined diff, the record keepers included" 0 "^1$" \
  grep -c -E '^const scope = .the combined diff ..git diff [$][{]sprint[.]base[}] [$][{]sprint[.]tip[}].. of ' "$swf"
# The sweep line says what a sweep left: the areas a partial one did not
# review, and results not recorded, which hold the planner.
expect "sprint: the sweep line names a partial sweep" 0 '^"security 1 finding[(]s[)], 0 blocking; quality 0 blocking; security partial, not reviewed: tools; quality partial, areas not reviewed: 3, 7"$' \
  js "$swf" "sweepLine" "sweepLine(true, { ran: true, recorded: true, security: ['x'], security_blocking: 0, security_not_reviewed: ['tools'], quality_blocking: [], quality_not_reviewed: [3, 7] })"
expect "sprint: the sweep line names unrecorded results" 0 '^"security 0 finding[(]s[)], 0 blocking; quality 0 blocking; its results were not recorded; run /sprint again"$' \
  js "$swf" "sweepLine" "sweepLine(true, { ran: true, recorded: false, security: [], security_blocking: 0, security_not_reviewed: [], quality_blocking: [], quality_not_reviewed: [] })"
expect "sprint: the sweep line reads a complete sweep, one not run, and an odd sprint" 0 '^\["security 0 finding[(]s[)], 0 blocking; quality 1 blocking","did not run; run /sprint again","not this sprint"\]$' \
  js "$swf" "sweepLine" "[sweepLine(true, { ran: true, recorded: true, security: [], security_blocking: 0, security_not_reviewed: [], quality_blocking: ['q'], quality_not_reviewed: [] }), sweepLine(true, { ran: false }), sweepLine(false, null)]"
expect "sprint: the report's sweep line is sweepLine's" 0 "^1$" grep -c -F '`Sweep: ${sweepLine(sprint.sweep, sweep)}`,' "$swf"
# The report's Security line says when a review that ran left its findings
# unrecorded, and never for one that did not run (merge-path-lows).
expect "sprint: the report's security line names unrecorded findings" 0 '^\["Security: 1 finding[(]s[)], 0 blocking, 0 disputed; its findings were not recorded","Security: 1 finding[(]s[)], 0 blocking, 0 disputed; 2 missed by the reviewer","Security: did not run; run /sprint again"\]$' \
  js "$swf" "isCommit securityDone securityLine securityReport" "[securityReport({ ran: true, head: 'abc1234', findings: [{}], not_reviewed: [] }, 0, 0, 0, false), securityReport({ ran: true, head: 'abc1234', findings: [{}], not_reviewed: [] }, 0, 0, 2, true), securityReport(null, 0, null, 0, false)]"
expect "sprint: the report's security line is securityReport's" 0 "^1$" grep -c -F '  securityReport(security, sprintBlocking.length, planned ? plan.disputed : null, missedReviewer.length, noted),' "$swf"
# The security notes quote reviewed code: the security reviewer runs them in
# its record mode, under the guard's read profile (planner-loop), never a general agent
# with Bash (merge-path-lows) nor the runner, whose profile also records
# reviews and phases (cheap-tier security Medium); the guard stores a
# note's text, a run-state path or a parent step in it included.
expect "sprint: the security notes run under the guarded security reviewer in record mode" 0 "^1 1 1$" \
  sh -c 'echo "$(grep -c -F "{ agentType: '"'"'security-reviewer'"'"', schema: RAN, effort: '"'"'low'"'"', label })" "$1") $(grep -c "^    .Mode: record[.] Run this one command" "$1") $(grep -c -F "recordNotes(notes, '"'"'sprint: notes'"'"')" "$1")"' _ "$swf"
# The read profile the notes run under records no review and no phase
# (cheap-tier security Medium), which the runner's would.
expect "guard: the notes' read profile refuses a review record" 2 "refused for the read profile" guard read 'sh tools/run_state.sh note sprint-3 security x && sh tools/run_state.sh review sprint-3-sweep periodic-security pass "x"'
expect "guard: the notes' read profile refuses a phase record" 2 "refused for the read profile" guard read 'sh tools/run_state.sh note sprint-3 security x && sh tools/run_state.sh phase c check abc1234'
expect "guard: runner records a note whose text names the run state's directory and a parent step" 0 "^$" \
  guard runner "$(js "$swf" "shellWord findingLine securityNotes" "securityNotes('sprint-3', [{ severity: 'Low', confidence: 4, file: 'tools/x.sh', line: 2, title: 'reads build/pipeline/c.json and ../x', fix: 'f' }]).join(' && ')" | sed 's/^"//; s/"$//')"
# cheap-tier: sprint planning's due and record starts run as the runner at
# low effort; the notes and plan notes starts do not.
expect "sprint: the bookkeeping starts run as the runner at low effort" 0 "^2 2$" \
  sh -c 'echo "$(grep -c -E "[{] agentType: .runner., schema: [^ ]+.* effort: .low., label: .sprint: (due|record)." "$1") $(grep -c "agentType: .runner." "$1")"' _ "$swf"
expect "guard: read records a note whose text names the run state's directory and a parent step" 0 "^$" \
  guard read "$(js "$swf" "shellWord findingLine securityNotes" "securityNotes('sprint-3', [{ severity: 'Low', confidence: 4, file: 'tools/x.sh', line: 2, title: 'reads build/pipeline/c.json and ../x', fix: 'f' }]).join(' && ')" | sed 's/^"//; s/"$//')"
expect "guard: read still refuses a run-state path outside a note's text" 2 "a word naming the run state's directory" guard read 'sh tools/run_state.sh note build/pipeline/c security x'
expect "sprint: a due line naming a shell word is not due" 0 '^null$' \
  sprint_js "parseDue('due: sprint-1 has 1 changes merged (\$(x)); combined diff abc1234..origin/main; sweep: no')"
# A sprint security review left at its cap gets one more start over the
# files it left, merged into one result, so a large diff still closes.
sec_js() {
  js "$swf" "isCommit securityDone pathKey stillLeft mergeSecurity" "$1"
}
expect "sprint: the security continuation's findings merge and only its files stay left" 0 '^\[\["f1","f2"\],\["b"\],"abc1234"\]$' \
  sec_js "(m => [m.findings.map((f) => f.title), m.not_reviewed, m.head])(mergeSecurity({ ran: true, head: 'abc1234', findings: [{ title: 'f1' }], not_reviewed: ['a', 'b'] }, { ran: true, head: 'abc1234', findings: [{ title: 'f2' }], not_reviewed: ['b', 'z'] }))"
expect "sprint: a continuation covering every file left closes the security review" 0 '^\[\]$' \
  sec_js "mergeSecurity({ ran: true, head: 'abc1234', findings: [], not_reviewed: ['a'] }, { ran: true, head: 'abc1234', findings: [], not_reviewed: [] }).not_reviewed"
expect "sprint: a continuation without a result keeps the first start's files left" 0 '^\["a","b"\]$' \
  sec_js "mergeSecurity({ ran: true, head: 'abc1234', findings: [], not_reviewed: ['a', 'b'] }, null).not_reviewed"
expect "sprint: a retry stands for a first start without a result, and none for two" 0 '^\["def5678",null\]$' \
  sec_js "[mergeSecurity(null, { ran: true, head: 'def5678', findings: [], not_reviewed: [] }).head, mergeSecurity({ ran: false, head: '', findings: [], not_reviewed: [] }, null)]"
expect "sprint: the security reviewer gets one more start, its result merged before recording" 0 "^1 1 1 1$" \
  sh -c 'echo "$(grep -c "label: .[$][{]kind[}]-reviewer: sprint, continued. })" "$1") $(grep -c "^  return merge(first, again)$" "$1") $(grep -c "^  () => reviewContinued(.security., SECURITY, securityDone, mergeSecurity),$" "$1") $(grep -c "^const ran = securityDone(security)$" "$1")"' _ "$swf"
# sprint-close-lows, security Low (5): a file the continuation names left
# in another spelling (./, quotes, a line suffix, a worktree prefix) stays
# left in the first start's spelling, so a partial review is never recorded
# complete; a file the first start reviewed stays dropped.
expect "sprint: a continuation's file left in another spelling stays left" 0 '^\["carat/a.rb","tools/b.sh","c.rb","d/"\]$' \
  sec_js "mergeSecurity({ ran: true, head: 'abc1234', findings: [], not_reviewed: ['carat/a.rb', 'tools/b.sh', 'c.rb', 'd/', 'e.rb'] }, { ran: true, head: 'abc1234', findings: [], not_reviewed: ['./carat/a.rb', ' \`tools//b.sh:12:3\` ', '/home/u/carat/tmp/.review-security-sprint/c.rb', './d', 'z.rb', ''] }).not_reviewed"
# sprint-review-coverage: the planner's quality review left at its cap with
# files not reviewed gets one more start of the quality reviewer over exactly
# those files, merged into one review; files still left record it partial,
# never passed, and the report's Quality line names the coverage. The
# harness runs the whole workflow with each start answered from a table.
sprint_close() {
  node - "$swf" "$1" "$2" <<'JS'
const fs = require('fs')
const src = fs.readFileSync(process.argv[2], 'utf8').replace(/^export const meta = /m, 'const meta = ')
const left = JSON.parse(process.argv[3])
const again = JSON.parse(process.argv[4])
const starts = []
let recorded = ''
const agent = async (prompt, o) => {
  starts.push({ type: o.agentType, label: o.label, prompt })
  if (o.label === 'sprint: due') return { line: 'due: sprint-5 has 6 changes merged (a, b, c, d, e, f); combined diff abc1234..origin/main; sweep: no', initialized: true, tool_calls: 1 }
  if (o.agentType === 'security-reviewer' && prompt.startsWith('Mode: record')) { recorded += `\n${prompt}`; return { ok: true, output: 'ok' } }
  if (o.agentType === 'security-reviewer') return { ran: true, head: 'abc1234', findings: [], not_reviewed: [], tool_calls: 1 }
  if (o.agentType === 'planner') return { decisions: [], security_first: [], paths: [], head: 'abc1234', quality_blocking: 0, quality_advisory: 2, not_reviewed: left, disputed: 0, security_missed: [], notes: [{ kind: 'quality', text: 'first' }], tool_calls: 1 }
  if (o.agentType === 'quality-reviewer') return again
  if (o.label === 'sprint: record') { recorded += `\n${prompt}`; return { ok: true, output: 'ok' } }
  return null
}
const run = new (Object.getPrototypeOf(async function () {}).constructor)('agent', 'phase', 'log', 'parallel', 'workflow', src)
run(agent, () => {}, () => {}, (fns) => Promise.all(fns.map((f) => f())), async () => null).then((r) => {
  const q = starts.filter((s) => s.type === 'quality-reviewer')
  const line = r.report.split('\n').find((l) => l.startsWith('- Quality:'))
  const record = (recorded.match(/review sprint-5 periodic-quality \S+ "[^"]*"/) || [''])[0]
  console.log(JSON.stringify({ quality_starts: q.length, mentions: q.length ? ['test/a_test.rb', 'tools/tools_test.sh'].every((f) => q[0].prompt.includes(f)) && !q[0].prompt.includes('lib/other.rb') : null, noted: /note sprint-5 quality 'second'/.test(recorded), record, line }))
})
JS
}
expect "sprint: a first planner review that leaves test files gets a continued review over them, its notes recorded, and passes" 0 '^\{"quality_starts":1,"mentions":true,"noted":true,"record":"review sprint-5 periodic-quality pass \\"diff blocking=0 advisory=3 missed=0 not_reviewed=0\\"","line":"- Quality: the planner kept 0 blocking and 3 advisory; coverage: 2 of 2 file\(s\) the first start left reviewed in a continued start"\}$' \
  sprint_close '["test/a_test.rb","tools/tools_test.sh"]' '{"head":"abc1234","quality_blocking":0,"quality_advisory":1,"not_reviewed":[],"notes":[{"kind":"quality","text":"second"}],"tool_calls":1}'
expect "sprint: files the continued review still leaves are recorded partial and named in the report" 0 '^\{"quality_starts":1,"mentions":true,"noted":true,"record":"review sprint-5 periodic-quality partial \\"diff blocking=0 advisory=3 missed=0 not_reviewed=1\\"","line":"- Quality: the planner kept 0 blocking and 3 advisory; coverage: 1 of 2 file\(s\) the first start left reviewed in a continued start, 1 still not reviewed \(tools/tools_test.sh\); partial"\}$' \
  sprint_close '["test/a_test.rb","tools/tools_test.sh"]' '{"head":"abc1234","quality_blocking":0,"quality_advisory":1,"not_reviewed":["tools/tools_test.sh"],"notes":[{"kind":"quality","text":"second"}],"tool_calls":1}'
expect "sprint: a continued review without a result leaves every file and records partial" 0 '"record":"review sprint-5 periodic-quality partial \\"diff blocking=0 advisory=2 missed=0 not_reviewed=2\\"".*coverage: 0 of 2 file' \
  sprint_close '["test/a_test.rb","tools/tools_test.sh"]' 'null'
expect "sprint: a planner review that leaves no file starts no continued review" 0 '^\{"quality_starts":0,"mentions":null,"noted":false,"record":"review sprint-5 periodic-quality pass \\"diff blocking=0 advisory=2 missed=0 not_reviewed=0\\"","line":"- Quality: the planner kept 0 blocking and 2 advisory; every file of the diff reviewed"\}$' \
  sprint_close '[]' 'null'
expect "sprint: the quality continuation merges counts, notes, and the files still left" 0 '^\{"b":3,"a":2,"n":2,"left":\["z.rb"\],"head":"abc1234"\}$' \
  js "$swf" "isCommit qualityReviewed pathKey stillLeft mergeQuality" "(m => ({ b: m.quality_blocking, a: m.quality_advisory, n: m.notes.length, left: m.not_reviewed, head: m.head }))(mergeQuality({ head: 'abc1234', quality_blocking: 1, quality_advisory: 1, not_reviewed: ['y.rb', 'z.rb'], notes: [{ kind: 'quality', text: 'a' }] }, { head: 'def5678', quality_blocking: 2, quality_advisory: 1, not_reviewed: ['./z.rb'], notes: [{ kind: 'quality', text: 'b' }] }))"
expect "agents: the quality reviewer has a sprint mode, and the planner names the files its review left" 0 "^1 1$" \
  sh -c 'echo "$(grep -c "^## Sprint mode$" "$1") $(grep -c "At your cap name each diff file not reviewed in .not_reviewed.; a continued start reviews them[.]" "$2")"' _ "$agents/quality-reviewer.md" "$agents/planner.md"
# sprint-close-lows: a security finding the reviewer missed is asked of the
# planner in its own field, recorded as a security note, and blocks as the
# reviewer's would.
expect "sprint: a security finding the reviewer missed is recorded and counts as blocking" 0 "^\[2,1,\"sh tools/run_state.sh note sprint-9 security 'missed by the reviewer: High [(]9[)] a.rb:2 it'.\\\\''s; fix: f'\"\]$" \
  js "$swf" "missedSecurity blockingOf shellWord findingLine securityNotes" "(m => [m.length, blockingOf(m).length, securityNotes('sprint-9', m, 'missed by the reviewer: ')[0]])(missedSecurity({ security_missed: [{ severity: 'High', confidence: 9, file: 'a.rb', line: 2, title: 'it\\'s', fix: 'f' }, { severity: 'Bad', confidence: 9, file: 'b', title: 'x', fix: 'y' }, { severity: 'Low', confidence: 5, file: 'c', title: 'u', fix: 'g' }] }))"
expect "sprint: the missed findings are recorded with the planner's notes and block the record" 0 "^1 1 1$" \
  sh -c 'echo "$(grep -c "^const kept = planned [?] reviewNotes(sprint.sprint, quality.notes).concat(securityNotes(sprint.sprint, missedReviewer, .missed by the reviewer: .)) : [[][]]$" "$1") $(grep -c "^const sprintBlocking = blocking.concat(blockingOf(missedReviewer))$" "$1") $(grep -c "result(sprintBlocking.length, missed)" "$1")"' _ "$swf"
expect "sprint: the planner is asked for the security findings the reviewer missed and its quality review" 0 "^1 1$" \
  sh -c 'echo "$(grep -c "each security finding the reviewer missed in security_missed, and the counts" "$1") $(grep -c "required: [[].decisions., .security_first., .paths., .head., .quality_blocking., .quality_advisory., .not_reviewed., .disputed., .security_missed., .notes., .tool_calls.[]]," "$1")"' _ "$swf"
# sprint-close-lows, planner-loop: a blocking sprint security finding or the
# plan's security first holds the next queue: the record start sets the
# hold before the security review line, which groom reads.
expect "sprint: a blocking security finding or the plan's security first holds the next queue" 0 '^\["1 blocking sprint security finding\(s\)","the plan.s security first: fix-x","2 blocking sprint security finding\(s\)",""\]$' \
  js "$swf" "queueHeld" "[queueHeld(1, []), queueHeld(0, ['fix-x']), queueHeld(2, ['fix-x']), queueHeld(0, [])]"
expect "sprint: the plan's security first is recorded as the hold before the security review" 0 "^first$" \
  sh -c 'h=$(grep -n "lines.push(.sh tools/run_state.sh set [$][{]sprint.sprint[}] hold security-first.)" "$1" | cut -d: -f1); r=$(grep -n "^  record(.periodic-security., result(" "$1" | cut -d: -f1); [ -n "$h" ] && [ -n "$r" ] && [ "$h" -lt "$r" ] && echo first' _ "$swf"
expect "sprint: not due ends before any reviewer start" 0 "^first$" \
  sh -c 'r=$(grep -n "if (!sprint || !due.initialized) return" "$1" | cut -d: -f1); a=$(grep -n "agentType:" "$1" | grep -v "agentType: .runner." | head -1 | cut -d: -f1); [ -n "$r" ] && [ "$r" -lt "$a" ] && echo first' _ "$swf"
expect "sprint: the diff reviewer and the planner record nothing, the workflow records" 0 "^1 1$" \
  sh -c 'echo "$(grep -c "record nothing, the workflow records; return the findings" "$1") $(grep -c "against the code at origin/main; record nothing: return each quality finding you keep" "$1")"' _ "$swf"
expect "sprint: the planner starts only after a complete security review, its notes, and the sweep" 0 "^1 1 1$" \
  sh -c 'echo "$(grep -c "^const reviewed = ran && !missed && noted && swept$" "$1") $(grep -c "^const swept = !sprint.sweep || Boolean(sweep && sweep.ran && sweep.recorded)$" "$1") $(grep -c "^const plan = !reviewed [?] null : await agent[(]$" "$1")"' _ "$swf"
# Each security finding is recorded from the reviewer's own result, before
# the planner, so a capped planner loses none; the text reaches the run
# state verbatim, never read by the shell.
note_lines=$(js "$swf" "shellWord findingLine securityNotes" "securityNotes('sprint-9', [{ severity: 'High', confidence: 9, file: 'a.rb', line: 3, title: 'it\\'s \$(touch pwned) \\\"q\\\" \\\\n', fix: 'x\\ny' }, { severity: 'Low', confidence: 4, file: 'b.rb', title: '\`id\`', fix: 'z' }]).join(' && ')" | node -e 'process.stdout.write(JSON.parse(require("fs").readFileSync(0, "utf8")))')
state init sprint-9 main > /dev/null 2>&1
expect "sprint: each security finding is recorded verbatim from the reviewer's result" 0 "^security High [(]9[)] a[.]rb:3 it's [$][(]touch pwned[)] \"q\" .n; fix: x y|security Low [(]4[)] b[.]rb:0 .id.; fix: z|no file$" \
  sh -c 'eval "$(printf "%s" "$1" | sed "s|sh tools/run_state.sh|sh \"\$2\"|g")" > /dev/null && printf "%s|%s|%s\n" "$(sh "$2" get sprint-9 note.1)" "$(sh "$2" get sprint-9 note.2)" "$( [ -e pwned ] && echo pwned || echo no file)"' _ "$note_lines" "$here/run_state.sh"
expect "sprint: the notes are recorded before the planner starts" 0 "^first$" \
  sh -c 'n=$(grep -n "recordNotes(notes, .sprint: notes.)" "$1" | cut -d: -f1); k=$(grep -n "label: .planner: sprint." "$1" | cut -d: -f1); [ -n "$n" ] && [ -n "$k" ] && [ "$n" -lt "$k" ] && echo first' _ "$swf"
# pipeline-lows-a: the planner records nothing; the workflow records each
# note it returns as one single-quoted shell word, so a finding holding a
# command substitution is recorded literally, and drops any other kind.
skeptic_lines=$(js "$swf" "shellWord reviewNotes" "reviewNotes('sprint-9', [{ kind: 'security', text: 'disputed: no caller; tools/x.sh:3 it\\'s \$(touch pwned-skeptic) \\\"q\\\"' }, { kind: 'quality', text: 'tools/y.sh:2 \`id\` reason; fix: z' }, { kind: 'phase', text: 'check abc1234' }, { kind: 'quality', text: '  ' }]).join(' && ')" | node -e 'process.stdout.write(JSON.parse(require("fs").readFileSync(0, "utf8")))')
expect "sprint: each planner note is recorded literally, a finding holding a command substitution included" 0 "^security disputed: no caller; tools/x[.]sh:3 it's [$][(]touch pwned-skeptic[)] \"q\"[|]quality tools/y[.]sh:2 .id. reason; fix: z[|][|]no file$" \
  sh -c 'eval "$(printf "%s" "$1" | sed "s|sh tools/run_state.sh|sh \"\$2\"|g")" > /dev/null && printf "%s|%s|%s|%s\n" "$(sh "$2" get sprint-9 note.3)" "$(sh "$2" get sprint-9 note.4)" "$(sh "$2" get sprint-9 note.5)" "$( [ -e pwned-skeptic ] && echo pwned || echo no file)"' _ "$skeptic_lines" "$here/run_state.sh"
expect "sprint: the planner's notes are recorded after it returns and before the record" 0 "^first$" \
  sh -c 'p=$(grep -n "label: .planner: sprint." "$1" | cut -d: -f1); n=$(grep -n "recordNotes(kept, .sprint: plan notes.)" "$1" | cut -d: -f1); r=$(grep -n "label: .sprint: record." "$1" | cut -d: -f1); [ -n "$p" ] && [ -n "$n" ] && [ -n "$r" ] && [ "$p" -lt "$n" ] && [ "$n" -lt "$r" ] && echo first' _ "$swf"
# pipeline-lows-a security Low (4): the notes quote reviewed code, so the
# start running them is the security reviewer in its record mode, whose hook
# runs tools/agent_guard.sh's read profile, never an unguarded general agent
# nor the runner (cheap-tier security Medium): the planner's notes and the
# security notes through one helper.
expect "sprint: the planner's notes run under the security reviewer's record mode" 0 "^1 1 1$" \
  sh -c 'echo "$(grep -c -F "recordNotes(kept, '"'"'sprint: plan notes'"'"')" "$1") $(grep -c "^async function recordNotes(lines, label) {$" "$1") $(grep -c "^When the input says .Mode: record. (.sprint-planning..s notes), run only the one command the input gives" "$2")"' _ "$swf" "$agents/security-reviewer.md"
expect "agents: the sprint planner reviews quality, records nothing, and returns its notes" 0 "^1 1 1$" \
  sh -c 's=$(sed -n "/^## Sprint mode/,/^## [^S]/p" "$1"); echo "$(printf "%s\n" "$s" | grep -c "^1[.] Review, recording nothing: the combined diff the input names") $(printf "%s\n" "$s" | grep -c "At your cap name each diff file not reviewed in .not_reviewed.; a continued start reviews them[.]") $(printf "%s\n" "$s" | grep -c "never drop one")"' _ "$agents/planner.md"
# sprint-close-lows: the quality reviewer leaves a security point to the
# security reviewer, unexamined, and the sprint planner returns a security
# finding the reviewer missed in its own field, which the workflow records.
expect "agents: the quality reviewer leaves security points unexamined and the planner returns missed ones in security_missed" 0 "^1 1$" \
  sh -c 'echo "$(grep -c "^The contributor.*Review only quality: a possible security point is one advisory line, unexamined; the security reviewer reviews security[.]" "$1") $(grep -c "one the reviewer missed in .security_missed." "$2")"' _ "$agents/quality-reviewer.md" "$agents/planner.md"
expect "sprint: a sweep that failed to start is recorded as not run" 0 "^1$" \
  grep -c -F 'if (sprint.sweep && !sweep) lines.push(`sh tools/run_state.sh review ${sweepName} periodic-security not-run "the sweep failed to start"`)' "$swf"
expect "sprint: the report names a partial security review" 0 '^\["partial, 2 file\(s\) not reviewed \(a.rb, b.rb\); 1 finding\(s\), 0 blocking; run /sprint again","1 finding\(s\), 1 blocking, 0 disputed","did not run; run /sprint again"\]$' \
  js "$swf" "isCommit securityDone securityLine" "[securityLine({ ran: true, head: 'abc1234', findings: [{}], not_reviewed: ['a.rb', 'b.rb'] }, 0, null), securityLine({ ran: true, head: 'abc1234', findings: [{}], not_reviewed: [] }, 1, 0), securityLine(null, 0, null)]"
expect "sprint: the plan step names the pick over the backlog and findings files, and the triage" 0 "^1 1$" \
  sh -c 'echo "$(grep -c "title: .Plan., detail: .*one-time triage.*backlog-pick" "$1") $(grep -c "Mode: sprint[.].*backlog-pick docs/backlog docs/findings/[*][.]md.*one-time backlog triage" "$1")"' _ "$swf"
expect "sprint: the sweep is the periodic review in its own run state" 0 "sprint[.]sweep [?] await workflow[(][{] scriptPath: '[.]claude/workflows/periodic-review[.]js' [}], [{] change: sweepName [}]" grep -F "sprint.sweep ? await workflow(" "$swf"
for pair in security-reviewer:review planner:plan; do
  agent=${pair%%:*}
  cap=$(sed -n "s/^const CAPS = {.* ${pair#*:}: \([0-9]*\).*/\1/p" "$swf")
  expect "caps: the sprint ${pair#*:} cap leaves the margin under the $agent file's maxTurns" 0 "^within$" \
    sh -c '[ -n "$1" ] && [ $(($1 + $2)) -le "$(sed -n "s/^maxTurns: //p" "$3")" ] && echo within' _ "$cap" "$margin" "$agents/$agent.md"
done
expect "caps: the security-reviewer file's maxTurns is the sprint review cap and the margin" 0 "^maxTurns: $(($(sed -n 's/^const CAPS = {.* review: \([0-9]*\).*/\1/p' "$swf") + margin))$" grep -E '^maxTurns: ' "$agents/security-reviewer.md"
expect "caps: the pull request text cap leaves the margin under the quality-reviewer file's maxTurns" 0 "^within$" \
  sh -c '[ "$1" -le "$(sed -n "s/^maxTurns: //p" "$2")" ] && echo within' _ "$(turns quality-reviewer prtext)" "$agents/quality-reviewer.md"
# review-in-openspec: a delivery starts no quality reviewer but the pull
# request text check, the security reviewer still runs and blocks, and the
# sprint's quality review and skeptic are the independent quality check.
expect "delivery: no quality-reviewer start but the pull request text check, no Quality phase" 0 '^1 1 0 0$' \
  sh -c 'echo "$(grep -c "agentType: .quality-reviewer." "$1") $(grep "agentType: .quality-reviewer." "$1" | grep -c "label: .quality-reviewer: pull request text.") $(grep -c -e "phase(.Quality.)" -e "title: .Quality." "$1") $(grep -c "CALL_CAPS = {.* quality: " "$1")"' _ "$wf"
review_js() {
  js "$wf" "COMMIT passedAt SETTLES settledAtHead reviewedAtHead securityBlocking reviewLeft combineReviews CONTINUES continuation continueReview reviewMore continuedSecurity priorSecurity narrowedFrom securityReview inPlaceCheck confirmInPlace reviews" "(async () => {
    globalThis.head = 'abc1234'; globalThis.ran = {}; globalThis.stopped = ''; globalThis.settledRound = null; globalThis.reviewFixRounds = 0
    globalThis.starts = []; globalThis.records = []; globalThis.kept = []; globalThis.reviewFindings = []; globalThis.awaiting = []; globalThis.fixedInPlace = new Set()
    globalThis.intro = () => ''; globalThis.capLine = () => ''; globalThis.withCalls = (x) => x; globalThis.calibrate = (k, o) => o; globalThis.phase = () => {}; globalThis.note = () => {}; globalThis.verdict = () => {}
    globalThis.measured = async (k, fn) => fn(); globalThis.callCap = () => 9; globalThis.SECURITY = 1; globalThis.addBacklog = (l) => kept.push(l)
    globalThis.reviewed = (k, p, c) => { records.push(k + ' ' + (p ? 'pass' : 'blocked') + ' ' + c); ran['review.' + k] = (p ? 'pass ' : 'blocked ') + c }
    globalThis.agent = async (prompt, o) => { starts.push(o.agentType); return result }
    $1
  })()"
}
expect "delivery: the security reviewer still runs and a High at confidence 8 or above in the change blocks" 0 '^\{"starts":\["security-reviewer"\],"blocks":true,"records":\["security blocked abc1234"\]\}$' \
  review_js "globalThis.result = { ran: true, head: 'abc1234', findings: [{ severity: 'High', confidence: 9, file: 'tools/x.sh', line: 3, in_change: true, title: 't', fix: 'f' }], not_reviewed: [] }; const m = await reviews(); return { starts, blocks: m.startsWith('Blocking security findings, to fix first:'), records }"
expect "delivery: a Low passes and is kept for the findings file, and a pass at the head starts no review" 0 '^\["",1,\["security pass abc1234"\],1\]$' \
  review_js "globalThis.result = { ran: true, head: 'abc1234', findings: [{ severity: 'Low', confidence: 9, file: 'tools/x.sh', line: 3, in_change: true, title: 't', fix: 'f' }], not_reviewed: [] }; const m = await reviews(); await reviews(); return [m, kept.length, records, starts.length]"
expect "delivery: a security review that did not run stops the run, never skipped" 0 '^\[null,true\]$' \
  review_js "globalThis.result = { ran: false, head: 'abc1234', findings: [] }; const m = await reviews(); return [m, stopped.includes('it cannot be skipped')]"
expect "sprint: the planner reviews the combined diff's quality in its sprint start" 0 '^1 2 0$' \
  sh -c 'echo "$(grep -c -F "First review \${scope} for quality as your Sprint mode section says" "$1") $(grep -c -F "quality_blocking: { type: '"'"'integer'"'"', minimum: 0 }" "$1") $(grep -c "reviewContinued(.quality." "$1")"' _ "$swf"
expect "workflow: the delivery never starts the periodic review" 1 "" grep -q -E "periodic-review[.]js|phase[(]'Review'[)]" "$wf"
# No delivery reads or greps the backlog: the contributor only appends.
backlog_reads() {
  out=$(for f in "$agents"/contributor.md "$agents"/checker.md "$agents"/quality-reviewer.md \
    "$agents"/security-reviewer.md "$agents"/benchmark.md "$agents"/merger.md "$agents"/retrospective.md "$wf"; do
    awk -v f="$(basename "$f")" '/backlog/ && (/[Gg]rep/ || (/(^|[^a-z])(reads?|cat|sed|head|tail)( |$)/ && !/never read/)) { print f ":" FNR }' "$f"
  done)
  echo "${out:-none}"
}
expect "agents: no delivery reads or greps the backlog" 0 "^none$" backlog_reads
expect "agents: the sprint planner keeps unqueued findings in groomed.md" 0 "^1 0$" \
  sh -c 's=$(sed -n "/^## Sprint mode/,/^## [^S]/p" "$1"); echo "$(printf "%s\n" "$s" | grep -c "do not queue go into .build/plan/groomed[.]md.") $(printf "%s\n" "$s" | grep -v "never into .build/plan/backlog" | grep -c "build/plan/backlog")"' _ "$agents/planner.md"
expect "agents: the package step runs history, groom, then plan-apply" 0 "^1 0 0$" \
  sh -c 's=$(grep "^2[.] Append each non-blocking finding" "$1"); echo "$(printf "%s\n" "$s" | grep -c "history <change>.*groom <change>.*plan-apply <change>")" "$(printf "%s\n" "$s" | grep -c "build/plan/queue-")" "$(printf "%s\n" "$s" | grep -c "never .groom.")"' _ "$agents/contributor.md"
expect "agents: a delivery's planner writes its own plan directory" 0 "^1$" grep -c -F 'build/plan/<change>/` for a delivery' "$agents/planner.md"
expect "agents: the planner writes self-contained items" 0 "^[1-9][0-9]* 0$" \
  sh -c 'echo "$(grep -c "self-contained" "$1") $(grep -c "Locations go in the" "$1")"' _ "$agents/planner.md"
expect "agents: the sprint planner merges near-same notes and checks the entries backlog-oldest lists against HEAD for evidence, never age" 0 "^1 1$" \
  sh -c 's=$(sed -n "/^## Sprint mode/,/^## [^S]/p" "$1"); echo "$(printf "%s\n" "$s" | grep -c "merged <kept heading> <= <heading>. (a near-same note, kept whole: drop no note).*backlog-oldest docs/backlog docs/findings/[*][.]md. lists against HEAD: .gone <heading> -- <reason>. (paths gone; why it no longer applies). Never prune by age.") $(printf "%s\n" "$s" | grep -c "leaves only by .listed. or .fixed.; a disputed one stays")"' _ "$agents/planner.md"
expect "workflow: sprint-planning hands the planner the oldest entries and the merge of near-same notes" 0 "^1 1$" \
  sh -c 'echo "$(grep -c -F "(a near-same note merged, never dropped), the oldest entries to check against HEAD from" "$1") $(grep -c -F "run_state.sh backlog-oldest docs/backlog docs/findings/*.md" "$1")"' _ "$swf"
expect "agents: the sprint planner runs the pick over the backlog and findings files, the triage, and the calibration" 0 "^1 1 1$" \
  sh -c 's=$(sed -n "/^## Sprint mode/,/^## [^S]/p" "$1"); echo "$(printf "%s\n" "$s" | grep -c "3 backlog items, the first three batches of .sh tools/run_state[.]sh backlog-pick docs/backlog docs/findings/[*][.]md., each listing its batch.s headings in its Backlog part") $(printf "%s\n" "$s" | grep -c "Triage once, when .git log -S .Backlog triage:. -- docs/queue-backlog[.]md. prints nothing or the user asks") $(printf "%s\n" "$s" | grep -c "compares it with .docs/metrics-feature[.]tsv. (tokens, minutes, first-pass rates, entries closed)")"' _ "$agents/planner.md"

# Spinel warnings (tools/spinel_warnings.sh): the real build targets run
# against a stub toolchain under PREFIX, which the Makefile's PATH puts
# first, with every output in the temporary directory. The stub compiler
# writes its -o file and prints one warning unless STUB_CLEAN is set; the
# stub spinel-doctor runs SPINEL, as spinel-doctor does.
tc="$work/stub-toolchain"
mkdir -p "$tc/bin" "$tc/out"
WARNING='spinel: x.rb:1:1: warning: inline RBS: a stub warning'
cat > "$tc/bin/spinel" <<EOF
#!/bin/sh
out=
while [ \$# -gt 0 ]; do [ "\$1" = -o ] && out=\$2; shift; done
[ -n "\$out" ] && : > "\$out"
[ -n "\${STUB_CLEAN:-}" ] || echo "$WARNING" >&2
exit 0
EOF
cat > "$tc/bin/spin" <<'EOF'
#!/bin/sh
[ "$1" = build ] && exec spinel bin/carat.rb -o "$STUB_OUT/carat"
[ "$1" = run ] && exec spinel bin/carat-gen-config.rb -o "$STUB_OUT/gen-config"
exit 0
EOF
cat > "$tc/bin/spinel-doctor" <<'EOF'
#!/bin/sh
"$SPINEL" x.rb -c -o "$STUB_OUT/doctor.c" > /dev/null 2>&1
echo "spinel-doctor: clean"
EOF
chmod +x "$tc/bin/spinel" "$tc/bin/spin" "$tc/bin/spinel-doctor"
# stub_make TARGET [VAR=VALUE...]: the repository's make TARGET on the stubs.
stub_make() {
  target=$1
  shift
  env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL STUB_OUT="$tc/out" "$@" make -s --no-print-directory -C "$here/.." \
    PREFIX="$tc" DEV_BIN="$tc/out/dev" TEST_BIN="$tc/out/run_all" BUILD_LOG="$tc/out/release.log" \
    DIAGNOSE_LOG="$tc/out/warnings.log" GEN_CONFIG_LOG="$tc/out/gen-config.log" ONE_DIR="$tc/out/one" \
    BUILD_BINS="$tc/out/carat" GEN_CONFIG_BIN="$tc/out/gen-config" \
    BENCH_KEYS="$tc/out/keys" BUDGET_BIN="$tc/out/keys-budget" TYPES_RBS="$tc/out/carat.rbs" "$target"
}
expect "spinel warnings: a warning fails make dev-build" 2 "dev-build: Spinel printed 1 warning" stub_make dev-build
expect "spinel warnings: a warning fails make test-build" 2 "test-build: Spinel printed 1 warning" stub_make test-build
expect "spinel warnings: a warning fails make build" 2 "build: Spinel printed 1 warning" stub_make build
expect "spinel warnings: a failed make build removes the binary, so the next one compiles again" 1 "^$" test -e "$tc/out/carat"
expect "spinel warnings: a warning fails make diagnose, each line once" 2 "^diagnose: Spinel printed 1 warning" stub_make diagnose
expect "spinel warnings: make diagnose passes without a warning" 0 "^spinel-doctor: clean$" stub_make diagnose STUB_CLEAN=1
expect "spinel warnings: make build passes without a warning" 0 "^Built " stub_make build STUB_CLEAN=1
expect "spinel warnings: a warning fails make test-one, before any test runs" 2 "^test-one: Spinel printed 1 warning" stub_make test-one T=test/lint.rb
expect "spinel warnings: a warning fails make bench, before any scenario runs" 2 "^bench: Spinel printed 1 warning" stub_make bench
expect "spinel warnings: a warning fails make bench-budget" 2 "^bench-budget: Spinel printed 1 warning" stub_make bench-budget
expect "spinel warnings: a warning fails make types" 2 "^types: Spinel printed 1 warning" stub_make types
expect "spinel warnings: make types passes without a warning" 0 "^$" stub_make types STUB_CLEAN=1
expect "spinel warnings: a warning fails make gen-config" 2 "^gen-config: Spinel printed 1 warning" stub_make gen-config
expect "spinel warnings: a failed make gen-config removes the binary, so the next one compiles again" 1 "^$" test -e "$tc/out/gen-config"
expect "spinel warnings: make gen-config passes without a warning" 0 "^spin run carat-gen-config$" stub_make gen-config STUB_CLEAN=1
printf 'spinel-timing: phase=analysis ms=1.0\nanalysis budget: warning: slow\n' > "$tc/out/clean.log"
expect "spinel warnings: check passes timing lines and other warnings" 0 "^$" \
  sh "$here/spinel_warnings.sh" check label "$tc/out/clean.log" "$tc/out/missing.log"
printf '%s\n' "$WARNING" > "$tc/out/one.log"
expect "spinel warnings: check prints the warning and fails" 1 "^spinel: x[.]rb:1:1: warning: " \
  sh "$here/spinel_warnings.sh" check label "$tc/out/clean.log" "$tc/out/one.log"
printf 'spinel: warning: type inference did not converge\n' > "$tc/out/bare.log"
expect "spinel warnings: check fails on a warning without a location" 1 "^label: Spinel printed 1 warning" \
  sh "$here/spinel_warnings.sh" check label "$tc/out/clean.log" "$tc/out/bare.log"
expect "spinel warnings: the wrapper keeps spinel's status and logs its warnings" 0 "^1$" \
  sh -c 'PATH="$1/bin:$PATH" SPINEL_WARNINGS_LOG="$1/out/wrapped.log" "$2" a.rb -o "$1/out/a" 2> /dev/null && grep -c "warning:" "$1/out/wrapped.log"' _ "$tc" "$here/spinel_warnings.sh"

# ------------------------------------------------------------- bench/run.sh

# A fake benchmark program: what a run allocates is 1000 objects of setup
# and the keys it was given times the figure the file FAKE_FIGURES lists for
# its scenario (10 when unlisted), times FAKE_MULT, so the difference of two
# runs per key is that figure, as with the real program.
mkdir -p "$work/budget"
cat > "$work/bin/fake-keys" <<'EOF'
#!/bin/sh
if [ -n "${SPINEL_ALLOC_REPORT:-}" ]; then
  awk -v s="$1" -v k="${2:-0}" -v m="${FAKE_MULT:-1}" -v f="${FAKE_FIGURES:-/dev/null}" '
    BEGIN { per = 10; while ((getline line < f) > 0) { split(line, a, " "); if (a[1] == s) per = a[2] }
            printf "alloc;Object %d\n", 1000 + k * per * m }' > "$SPINEL_ALLOC_REPORT"
fi
echo "$1 lines=1 keys=1 total=   1.0us"
EOF
chmod +x "$work/bin/fake-keys"
printf 'a 10\nb 10\n' > "$work/budget/figures"
printf 'a 30\nb 10\n' > "$work/budget/figures_a_high"
printf 'lh-float 25.0\nfinder 376.0\npalette 280.5\n' > "$work/budget/picker_figures"
# The benchmark runner, found from the tools directory's parent.
bench_sh=$(dirname "$here")/bench/run.sh
# bench_run ARGS...: the runner over the fake at the keys make bench-budget
# gives the pickers, the figures of FIGURES, doubled by MULT=2.
FIGURES="$work/budget/figures"
MULT=1
bench_run() {
  env BENCH_BIN="$work/bin/fake-keys" BENCH_SMALL=20 BENCH_LARGE=120 FAKE_FIGURES="$FIGURES" FAKE_MULT="$MULT" sh "$bench_sh" "$@"
}
expect "bench/run.sh: budgets pass when each figure is under its maximum" 0 "budget: b allocates 10[.]0 objects .* under 15" bench_run --budgets "a:15 b:15"
expect "bench/run.sh: a figure equal to its maximum fails" 1 "exceeded: a allocates 10[.]0 objects" bench_run --budgets "a:10 b:15"
MULT=2
expect "bench/run.sh: a doubled figure fails its budget" 1 "exceeded: b allocates 20[.]0 objects .* under 15" bench_run --budgets "a:25 b:15"
MULT=1
FIGURES="$work/budget/figures_a_high"
expect "bench/run.sh: every scenario of the list is checked, the later ones after a failure" 1 "budget: b allocates 10[.]0 objects" bench_run --budgets "a:15 b:15"
FIGURES="$work/budget/figures"
expect "bench/run.sh: a budget pair without a maximum is refused" 2 "nothing is not NAME:MAX" bench_run --budgets "nothing"
expect "bench/run.sh: the default scenarios hold the float scenario" 0 "^lh-float " bench_run
expect "bench/run.sh: the default scenarios hold the finder scenario" 0 "^finder " bench_run
expect "bench/run.sh: the default scenarios hold the palette scenario" 0 "^palette " bench_run
# The maxima make bench-budget runs, read from its recipe without running it.
picker_budgets=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -n -s --no-print-directory -C "$here/.." bench-budget 2> /dev/null | sed -n 's/.*--budgets "\([^"]*\)".*/\1/p')
expect "make bench-budget: the recipe checks the float, finder, and palette maxima" 0 "^lh-float:[0-9]+ finder:[0-9]+ palette:[0-9]+$" echo "$picker_budgets"
# The figures the maxima were set from, in objects per key.
FIGURES="$work/budget/picker_figures"
expect "make bench-budget: the maxima pass the recorded figures" 0 "budget: palette allocates 280[.]5 objects" bench_run --budgets "$picker_budgets"
MULT=2
expect "make bench-budget: a doubled float figure fails" 1 "exceeded: lh-float allocates 50[.]0 objects" bench_run --budgets "$picker_budgets"
expect "make bench-budget: a doubled finder figure fails" 1 "exceeded: finder allocates 752[.]0 objects" bench_run --budgets "$picker_budgets"
expect "make bench-budget: a doubled palette figure fails" 1 "exceeded: palette allocates 561[.]0 objects" bench_run --budgets "$picker_budgets"
MULT=1

# ------------------------------------------------------------- brief.sh

brief_sh="$here/brief.sh"
brief() {
  BASE=main sh "$brief_sh" "$@"
}
fresh brief-a
state init brief-a chore/brief-a > /dev/null
printf '# Queue: backlog\n\n## Sprint 1\n\n1. `brief-a` (T1, estimated small): Where: `tools/x.sh:12` and `docs/y.md:3`. Why: x drifts by 4 rows. Outcome: x stays equal to y. Accepted when a tools-test case fails before the change. Backlog: "### One heading".\n2. `other` (T2, estimated small): Where: `a.sh`. Why: w.\n' > docs/queue-backlog.md
expect "brief: build names the header from the queue and run state" 0 "^CHANGE: brief-a   LANE: backlog   BRANCH: chore/brief-a   BASE: [0-9a-f]{12}$" brief build brief-a
expect "brief: build cuts WHERE at its locations" 0 "^WHERE: .tools/x.sh:12. and .docs/y.md:3.[.]$" brief build brief-a
expect "brief: build puts the outcome and the covered headings together" 0 "^OUTCOME: x stays equal to y[.] Covers the backlog entries: .### One heading.[.]$" brief build brief-a
expect "brief: build keeps the failing test in ACCEPTED WHEN" 0 "^ACCEPTED WHEN: a tools-test case fails before the change[.]$" brief build brief-a
expect "brief: build defaults the fields an item lacks" 0 "^USER DECISIONS: none$" brief build brief-a
expect "brief: build ends with the standard tail" 0 "^RULES: no agent reads, greps, or opens docs/backlog/.*docs/findings/brief-a.md" brief build brief-a
expect "brief: build refuses a change no queue item names" 1 "refused: no item .* names nothing-here" brief build nothing-here
state init other chore/other > /dev/null
expect "brief: build refuses an item that fails the check" 1 "refused: ACCEPTED WHEN is empty" brief build other
brief build brief-a > "$work/brief-a.txt"
expect "brief: check passes the brief build printed" 0 "^brief: complete$" brief check "$work/brief-a.txt"
grep -v '^WHERE: ' "$work/brief-a.txt" > "$work/brief-nowhere.txt"
expect "brief: check refuses a brief without WHERE" 1 "refused: WHERE is missing" brief check "$work/brief-nowhere.txt"
sed 's/^WHERE: .*/WHERE: the finder code/' "$work/brief-a.txt" > "$work/brief-noline.txt"
expect "brief: check refuses a WHERE with no path:line" 1 "refused: WHERE names no path:line" brief check "$work/brief-noline.txt"
sed 's/^ACCEPTED WHEN: .*/ACCEPTED WHEN: it works well/' "$work/brief-a.txt" > "$work/brief-notest.txt"
expect "brief: check refuses an ACCEPTED WHEN with no failing-before test" 1 "refused: ACCEPTED WHEN names no test, snapshot, or case that fails before" brief check "$work/brief-notest.txt"
cat "$work/brief-a.txt" "$work/brief-a.txt" > "$work/brief-two.txt"
expect "brief: check refuses two changes in one brief" 1 "refused: a second CHANGE line" brief check "$work/brief-two.txt"
sed 's/^WHY: .*/WHY:/' "$work/brief-a.txt" > "$work/brief-empty.txt"
expect "brief: check refuses an empty field" 1 "refused: WHY is empty" brief check "$work/brief-empty.txt"
expect "brief: check refuses a brief that is only a change name" 1 "refused: no header line" sh -c "echo brief-a | BASE=main sh '$brief_sh' check"
awk '/^WHY: /{why=$0; next} /^OUTCOME: /{print; print why; next} {print}' "$work/brief-a.txt" > "$work/brief-order.txt"
expect "brief: check refuses fields out of order" 1 "refused: OUTCOME is out of order" brief check "$work/brief-order.txt"
printf '1. `noinit` (T1, estimated small): Where: `a.sh:1`.\n' >> docs/queue-backlog.md
expect "brief: build refuses a change with no run state" 1 "refused: noinit has no run state" brief build noinit
expect "brief: a command it does not know is a usage error" 2 "usage: sh tools/brief.sh" brief frob

# Workflow v2 (docs/workflow-v2.md): its own tests run as one case here,
# so make tools-test runs them.
expect "v2: tools/v2_test.sh passes every group" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/v2_test.sh"

echo "$passed/$total passed"
test "$passed" -eq "$total"

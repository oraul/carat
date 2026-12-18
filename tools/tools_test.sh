#!/bin/sh
# Tests the shell tools behind CI and the workflow, each in a temporary git
# repository or directory outside this one: tools/ci_scope.sh (which
# changes run the checks), tools/metrics.sh (the measurement and the
# comparison with main), tools/open_pr.sh (the pull request opened from
# pr.md), tools/agent_guard.sh (the contributor profile's forms and
# refusals, and the agents' hook lines), tools/docs_lint.sh (budgets, content, wraps, paths,
# queue), tools/new.sh (every generator and its refusals),
# tools/spec_validate.sh (the archive preview, with a stub openspec),
# tools/spinel_warnings.sh (the build targets on a stub toolchain), every
# gate of tools/gates.sh, each passing and refusing, and tools/workflow_test.sh.
# The cases that run a test script of tools/ alone run side by side, at most
# TOOLS_TEST_JOBS at once (4), through tools/job_pool.sh, and settle in order.
# Prints "FAIL NAME" and the output of each failing case, then "P/T passed";
# with TOOLS_TEST_VERBOSE=1 it also prints "ok   NAME" for each passing case
# (a green run is otherwise a single line, small enough for the workflow's
# runner to return whole); exits 1 when any failed. Run by make tools-test.
#
# Forbidden text (addresses, links, model names) is assembled from pieces
# here, so this file does not trip the content gate it tests.
set -u
# A stub toolchain's slots are no measure of the editor's: its compiles of the
# real roots are held by no row of tools/escape_budget.txt.
export ESCAPE_BUDGET=/dev/null
export CARAT_TOOLS_TEST=1

here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-tools-test.XXXXXX")
trap 'rm -rf "$work"' EXIT
trap 'exit 1' HUP INT TERM
# The fixture commits of the rows are never signed, whatever the git
# configuration of the user says: a signer costs about 70 ms a commit, and a
# tool under test has no use for a signature. Set through the environment, so
# the tools test scripts a row runs inherit it, after any setting the run
# started with.
# The count is spliced into the names below, so only digits are used: any other
# text is no count and starts from 0, and is never run as a command.
n=${GIT_CONFIG_COUNT:-0}
# A number with a leading zero (08 is no number for dash) or of more than 4
# digits (too long for the arithmetic) is no count either.
case $n in '' | *[!0-9]* | 0?* | ?????*) n=0 ;; esac
eval "GIT_CONFIG_KEY_$n=commit.gpgsign GIT_CONFIG_VALUE_$n=false"
eval "export GIT_CONFIG_KEY_$n GIT_CONFIG_VALUE_$n"
GIT_CONFIG_COUNT=$((n + 1))
export GIT_CONFIG_COUNT
TRAILER='Co-Authored-By: Claude <noreply@anthropic.com>'
SCHEME="https:"
LINK="$SCHEME//example"".org/page"
MAIL="someone""@""example.org"
TIER="son""net"
passed=0
total=0
. "$here/job_pool.sh"
pool=$work/pool
pool_init "$pool" "${TOOLS_TEST_JOBS:-4}"
# TOOLS_TEST_TIMES=FILE: one line a case, the whole seconds, the group, and the
# name apart by tabs (pooled cases through pool_times, serial ones here).
pool_times=${TOOLS_TEST_TIMES:-}
# the run changes into its scratch directory later, so a relative path is made
# absolute here, where the run started: one file for the whole run
case $pool_times in
  "" | /*) ;;
  *) pool_times=$PWD/$pool_times ;;
esac
if [ -n "$pool_times" ]; then : > "$pool_times"; fi
pool_home=$(cd "$here/.." && pwd)

# TOOLS_TEST_ONLY: a list of groups (commas or spaces), and the run holds only
# the rows of those groups; TOOLS_TEST_LIST=1 lists the rows, each with its
# group, and runs none. A group is the tools test script a row runs
# (NAME_test of tools/NAME_test.sh) or, for a row that runs none, the section
# line (section NAME) above it; `workflow_test:G` is group G of
# tools/workflow_test.sh alone. Unset, every row runs, as before. A scoped run
# that holds no row (a new tools test script no row runs) fails: no row runs.
exec 3>&2
only=$(printf '%s' "${TOOLS_TEST_ONLY:-}" | tr ',' ' ')
list_mode=${TOOLS_TEST_LIST:-}
# the cases run with none of the three: a tools_test.sh a case runs (a nested
# run of a copy of the tree) is whole and keeps its own record
unset TOOLS_TEST_ONLY TOOLS_TEST_LIST TOOLS_TEST_TIMES
skipped=0
ran=""
section_name=""
workflow_only=""
workflow_main="workflow: tools/workflow_test.sh passes every group"
if [ -n "$only" ]; then
  known=$(sh "$here/tools_scope.sh" groups) || exit 2
  for item in $only; do
    base=${item%%:*}
    case " $(echo $known) " in
      *" $base "*) ;;
      *) echo "unknown group: $base"; exit 2 ;;
    esac
    case $item in workflow_test:*) workflow_only="$workflow_only ${item#*:}" ;; esac
  done
fi

# section NAME: the rows after this line belong to the group NAME, but those
# that run a tools test script, which belong to its group. The setup code of a
# section that is not run says nothing on standard error (the rows it would
# run have not run), so a scoped run prints its own groups alone.
section() {
  section_name=$1
  if [ -n "$only" ]; then
    if selected "$1" ""; then exec 2>&3; else exec 2> /dev/null; fi
  elif [ -n "$list_mode" ]; then
    exec 2> /dev/null
  fi
}

# row_group COMMAND...: the group of a row.
row_group() {
  g=$(printf '%s\n' "$*" | grep -o -E '[a-z0-9_]+_test[.]sh' | head -n 1)
  if [ -n "$g" ]; then
    printf '%s' "${g%.sh}"
  else
    printf '%s' "$section_name"
  fi
}

# selected GROUP NAME: whether TOOLS_TEST_ONLY holds the group; of a list that
# names only groups of tools/workflow_test.sh, the one row that runs them.
selected() {
  case " $only " in *" $1 "*) return 0 ;; esac
  if [ -n "$workflow_only" ] && [ "$1" = workflow_test ] && [ "$2" = "$workflow_main" ]; then return 0; fi
  return 1
}

# expect NAME STATUS PATTERN COMMAND...: COMMAND exits with STATUS and its
# output matches the extended regular expression PATTERN. A command that
# tools/job_pool.sh says is self-contained (a test script of tools/ alone or
# with a group name) starts in the background, up to TOOLS_TEST_JOBS at once
# (4), and settles in order at the end (settle_pool), so a run takes the time
# of its serial cases and the longest jobs, not the sum of them all. A probe
# judged by a measured time (pool_timed) runs alone, after the jobs finish.
expect() {
  name=$1 want=$2 pattern=$3
  shift 3
  if [ -n "$only" ] || [ -n "$list_mode" ] || [ -n "$pool_times" ]; then
    group=$(row_group "$@")
    if [ -n "$only" ] && ! selected "$group" "$name"; then
      skipped=$((skipped + 1))
      return
    fi
    case " $ran " in *" $group "*) ;; *) ran="$ran $group" ;; esac
    if [ -n "$workflow_only" ] && [ "$name" = "$workflow_main" ]; then
      # a list of groups of tools/workflow_test.sh runs those alone
      set -- sh "$here/workflow_test.sh" $workflow_only
    fi
    if [ -n "$list_mode" ]; then
      total=$((total + 1))
      printf '%s\t%s\n' "$group" "$name"
      return
    fi
  fi
  total=$((total + 1))
  if pool_fits "$@"; then
    pool_start "$@"
    printf '%s\n' "$name" > "$pool/$pool_n.name"
    printf '%s\n' "$want" > "$pool/$pool_n.want"
    printf '%s\n' "$pattern" > "$pool/$pool_n.pattern"
    printf '%s\n' "${group:-}" > "$pool/$pool_n.group"
    return
  fi
  pool_quiet "$@"
  if [ -n "$pool_times" ]; then t0=$(date +%s); fi
  out=$("$@" 2>&1)
  got=$?
  if [ -n "$pool_times" ]; then printf '%s\t%s\t%s\n' $(($(date +%s) - t0)) "$group" "$name" >> "$pool_times"; fi
  verdict "$name" "$want" "$pattern" "$got" "$out"
}

# verdict NAME WANT PATTERN GOT OUT: count the case as passed or print it as
# failed with its output.
verdict() {
  if [ "$4" = "$2" ] && printf '%s\n' "$5" | grep -q -E -- "$3"; then
    passed=$((passed + 1))
    if [ "${TOOLS_TEST_VERBOSE:-}" = 1 ]; then echo "ok   $1"; fi
  else
    echo "FAIL $1 (exit $4, wanted $2 and /$3/)"
    printf '%s\n' "$5" | sed 's/^/  | /'
  fi
}

# settle_pool: wait for the cases that run in the background and settle each
# one in the order it started.
settle_pool() {
  pool_wait
  i=1
  while [ "$i" -le "$pool_n" ]; do
    if [ -n "$pool_times" ]; then printf '%s\t%s\t%s\n' "$(pool_secs "$i")" "$(cat "$pool/$i.group")" "$(cat "$pool/$i.name")" >> "$pool_times"; fi
    verdict "$(cat "$pool/$i.name")" "$(cat "$pool/$i.want")" "$(cat "$pool/$i.pattern")" "$(pool_status "$i")" "$(pool_out "$i")"
    i=$((i + 1))
  done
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

gates() {
  BASE=main sh "$here/gates.sh" "$@"
}

# ------------------------------------------------------------ ci_scope.sh
section ci_scope

# The slow cases first (tools-test-speed): the timed probes of the pin test
# (upstream-*), which run alone and wait for every running job, start before
# any job does, so they stall nothing; the longest self-contained cases come
# next, so the rest of the run fills the pool beside them instead of ending
# with them.
if command -v spinel > /dev/null 2>&1 && command -v spin > /dev/null 2>&1; then
  expect "spinel pin: the upstream-cache probe passes" 0 "^ok   spinel pin: upstream-cache$" sh -c 'cd "$1" && sh tools/spinel_pin_test.sh upstream-cache' _ "$here/.."
  expect "spinel pin: the upstream-regression probe passes" 0 "^ok   spinel pin: upstream-regression$" sh -c 'cd "$1" && sh tools/spinel_pin_test.sh upstream-regression' _ "$here/.."
  expect "spinel pin: the upstream-sga probe passes" 0 "^ok   spinel pin: upstream-sga$" sh -c 'cd "$1" && sh tools/spinel_pin_test.sh upstream-sga' _ "$here/.."
  expect "spinel pin: the upstream-handed probe passes" 0 "^ok   spinel pin: upstream-handed$" sh -c 'cd "$1" && sh tools/spinel_pin_test.sh upstream-handed' _ "$here/.."
  expect "spinel pin: the upstream-miscompile probe passes" 0 "^ok   spinel pin: upstream-miscompile$" sh -c 'cd "$1" && sh tools/spinel_pin_test.sh upstream-miscompile' _ "$here/.."
  expect "spinel pin: the upstream-seeds probe passes" 0 "^ok   spinel pin: upstream-seeds$" sh -c 'cd "$1" && sh tools/spinel_pin_test.sh upstream-seeds' _ "$here/.."
  expect "spinel pin: the upstream-reachable probe passes" 0 "^ok   spinel pin: upstream-reachable$" sh -c 'cd "$1" && sh tools/spinel_pin_test.sh upstream-reachable' _ "$here/.."
  expect "compile root cause: the load probe passes" 0 "^ok   compile root cause: load$" sh -c 'cd "$1" && sh tools/compile_root_cause_test.sh load' _ "$here/.."
  expect "seed reruns: the typed group passes" 0 "^ok   seed reruns: typed$" sh -c 'cd "$1" && sh tools/seed_reruns_test.sh typed' _ "$here/.."
  expect "narrow loads: the library group passes" 0 "^ok   narrow loads: library$" sh -c 'cd "$1" && sh tools/narrow_loads_test.sh library' _ "$here/.."
  expect "runner shards: the typed group passes" 0 "^ok   runner shards: typed$" sh -c 'cd "$1" && sh tools/runner_shards_test.sh typed' _ "$here/.."
  expect "balloon fixes: the constructs group passes" 0 "^ok   balloon fixes: constructs$" sh -c 'cd "$1" && sh tools/balloon_fixes_test.sh constructs' _ "$here/.."
fi
expect "workflow: tools/workflow_test.sh passes every group" 0 '^[0-9]+/[1-9][0-9]* passed$' sh "$here/workflow_test.sh"
# The groups of the change verify-speed that run by name (the list of
# tools/workflow_test.sh does not hold them, so none runs twice): the verify
# order after a failed stage and its docs, and where the proof runs.
expect "workflow: the verify-first groups pass" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" verify-first verify-first-docs
expect "workflow: the verify-proof-late groups pass" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" verify-proof-late verify-proof-late-docs
# The groups of the change deferred that run by name, as above: the runner's
# git off the global configuration, a conflict on a main already merged, and
# the count of the settled check's end line, and the archived workflow-fixes
# proposal's final rules.
expect "workflow: the deferred-git-config group passes" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" deferred-git-config
expect "workflow: the deferred-merged-main group passes" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" deferred-merged-main
expect "workflow: the deferred-settled-count group passes" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" deferred-settled-count
expect "workflow: the deferred-fixes-proposal group passes" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" deferred-fixes-proposal
expect "workflow: the deferred-plan-archived group passes" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" deferred-plan-archived
expect "workflow: the stages-generators group passes" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" stages-generators
expect "workflow: the stages-generators-tools group passes" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" stages-generators-tools
expect "workflow: the stages-generators-kept group passes" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" stages-generators-kept
expect "workflow: the stages-generators-docs group passes" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" stages-generators-docs
expect "workflow: the preflight-scan-refuse group passes" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" preflight-scan-refuse
expect "workflow: the preflight-scan-clean group passes" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" preflight-scan-clean
expect "workflow: the preflight-scan-docs group passes" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" preflight-scan-docs
expect "workflow: the gone-memo-hit group passes" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" gone-memo-hit
expect "workflow: the gone-memo-key group passes" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" gone-memo-key
expect "workflow: the gone-memo-refused group passes" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" gone-memo-refused
expect "workflow: the gone-memo-kinds group passes" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" gone-memo-kinds
expect "workflow: the gone-memo-dirty group passes" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" gone-memo-dirty
expect "workflow: the gone-memo-docs group passes" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" gone-memo-docs
# The change verify-speed (tools/verify_speed_test.sh): the figures of its design, the CI job of
# the tools tests, the memo of gone verdicts, and the cache prune by hand.
expect "verify speed: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/verify_speed_test.sh" nope
expect "verify speed: the overlap-design group passes" 0 "^ok   verify speed: overlap-design$" sh "$here/verify_speed_test.sh" overlap-design
expect "verify speed: the overlap-deferred group passes" 0 "^ok   verify speed: overlap-deferred$" sh "$here/verify_speed_test.sh" overlap-deferred
expect "verify speed: the ci-tools-job group passes" 0 "^ok   verify speed: ci-tools-job$" sh "$here/verify_speed_test.sh" ci-tools-job
expect "verify speed: the ci-tools-moved group passes" 0 "^ok   verify speed: ci-tools-moved$" sh "$here/verify_speed_test.sh" ci-tools-moved
expect "verify speed: the ci-tools-spin group passes" 0 "^ok   verify speed: ci-tools-spin$" sh "$here/verify_speed_test.sh" ci-tools-spin
expect "verify speed: the ci-tools-design group passes" 0 "^ok   verify speed: ci-tools-design$" sh "$here/verify_speed_test.sh" ci-tools-design
expect "verify speed: the ci-tools-docs group passes" 0 "^ok   verify speed: ci-tools-docs$" sh "$here/verify_speed_test.sh" ci-tools-docs
expect "verify speed: the generators-design group passes" 0 "^ok   verify speed: generators-design$" sh "$here/verify_speed_test.sh" generators-design
expect "verify speed: the joint-design group passes" 0 "^ok   verify speed: joint-design$" sh "$here/verify_speed_test.sh" joint-design
expect "verify speed: the gone-design group passes" 0 "^ok   verify speed: gone-design$" sh "$here/verify_speed_test.sh" gone-design
expect "verify speed: the joint-target group passes" 0 "^ok   verify speed: joint-target$" sh "$here/verify_speed_test.sh" joint-target
expect "verify speed: the prune-design group passes" 0 "^ok   verify speed: prune-design$" sh "$here/verify_speed_test.sh" prune-design
expect "verify speed: the prune-age group passes" 0 "^ok   verify speed: prune-age$" sh "$here/verify_speed_test.sh" prune-age
expect "verify speed: the prune-running group passes" 0 "^ok   verify speed: prune-running$" sh "$here/verify_speed_test.sh" prune-running
expect "verify speed: the prune-noatime group passes" 0 "^ok   verify speed: prune-noatime$" sh "$here/verify_speed_test.sh" prune-noatime
expect "verify speed: the prune-bounds group passes" 0 "^ok   verify speed: prune-bounds$" sh "$here/verify_speed_test.sh" prune-bounds
expect "verify speed: the prune-warm group passes" 0 "^ok   verify speed: prune-warm$" sh "$here/verify_speed_test.sh" prune-warm
expect "verify speed: the prune-by-hand group passes" 0 "^ok   verify speed: prune-by-hand$" sh "$here/verify_speed_test.sh" prune-by-hand
expect "verify speed: the prune-docs group passes" 0 "^ok   verify speed: prune-docs$" sh "$here/verify_speed_test.sh" prune-docs
expect "verify speed: the prune-failure group passes" 0 "^ok   verify speed: prune-failure$" sh "$here/verify_speed_test.sh" prune-failure
expect "verify speed: the prune-zombie group passes" 0 "^ok   verify speed: prune-zombie$" sh "$here/verify_speed_test.sh" prune-zombie
expect "verify speed: the prune-comment group passes" 0 "^ok   verify speed: prune-comment$" sh "$here/verify_speed_test.sh" prune-comment
expect "verify speed: the prune-stub-ends group passes" 0 "^ok   verify speed: prune-stub-ends$" sh "$here/verify_speed_test.sh" prune-stub-ends
expect "verify speed: the prune-header group passes" 0 "^ok   verify speed: prune-header$" sh "$here/verify_speed_test.sh" prune-header
expect "verify speed: the pr-text group passes" 0 "^ok   verify speed: pr-text$" sh "$here/verify_speed_test.sh" pr-text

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
scope_case true .claude/agents/x.md
scope_case true .claude/workflows/x.js
scope_case true .claude/settings.json
scope_case false .claude/commands/x.md
scope_case false docs/backlog/_general.md
scope_case false docs/backlog/carat/adapters/tab_bar.rb.md
scope_case false docs/queue-feature.md
scope_case true docs/codebase-map.md
scope_case true docs/architecture.md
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
tools_case true docs/conventions.md
tools_case true docs/deferred.md
tools_case true docs/codebase-map.md
tools_case true docs/architecture.md
tools_case true test/lint.rb
tools_case false carat/domain/x.rb
tools_case false test/x.rb
tools_case false docs/notes.md
tools_case false LICENSE

mkdir -p "$work/bin"
cat > "$work/bin/gh" <<'EOF'
#!/bin/sh
case "$*" in
  *"/commits?per_page"*) printf '%s\n' $FAKE_COMMITS ;;
  *head.sha*number*) echo "$FAKE_HEAD 7" ;;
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
# well_scope RUNNER [ARG]: RUNNER ARG, its answer discarded, then well_formed
# on what it wrote, so the expectation reads no file another one left.
well_scope() {
  "$@" > /dev/null 2>&1
  well_formed
}
expect "ci_scope: a push whose pull request query answers an error body runs" 0 "^run=true: tools/x[.]sh is code" err_scope pulls
expect "ci_scope: an error body leaves GITHUB_OUTPUT one run, one reason, one tools, and one compile line" 0 "^well-formed$" well_scope err_scope pulls
expect "ci_scope: a push whose every query answers an error body runs" 0 "^run=true: tools/x[.]sh is code" err_scope ""
expect "ci_scope: every query failing leaves GITHUB_OUTPUT one run, one reason, one tools, and one compile line" 0 "^well-formed$" well_scope err_scope ""
# The head tree and check-run queries answering an error body alone: the
# checks run, and nothing but the three answer lines are printed.
only_answer() {
  out=$(err_scope "$1" 2>&1)
  [ "$(printf '%s\n' "$out" | wc -l)" -eq 3 ] && printf '%s\n' "$out"
}
expect "ci_scope: a push whose head tree query answers an error body runs" 0 "^run=true: tools/x[.]sh is code, configuration, or a document a test reads$" only_answer tree.sha
expect "ci_scope: a push whose check-run query answers an error body runs" 0 "^run=true: tools/x[.]sh is code, configuration, or a document a test reads$" only_answer check-runs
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
expect "ci_scope: a path with a line break leaves GITHUB_OUTPUT one run, one reason, and one tools line" 0 "^well-formed$" well_scope nl_scope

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
# The fallbacks, each saying why it runs: a pull request with no PR number or
# no HEAD_SHA, a green head the repository lacks and origin cannot give, and
# a green head more than GREEN_LOOKUPS earlier heads back.
fresh nopr
echo code >> tools/x.sh
commit "chore: code"
expect "ci_scope: a pull request with no PR number runs and says none was named" 0 "^run=true: tools/x[.]sh is code.*no pull request was named$" \
  env PATH="$work/bin:$PATH" FAKE_COMMITS="$green_a $green_b" FAKE_GREEN="$green_a" EVENT=pull_request REPO=owner/carat SHA=x PR= HEAD_SHA= sh "$here/ci_scope.sh"
green_pr green-ghost docs/notes.md
ghost=$(printf '%040d' 7)
expect "ci_scope: a last green head that cannot be fetched runs and says so" 0 "^run=true: tools/x[.]sh is code, and the last green head $ghost could not be fetched$" \
  env PATH="$work/bin:$PATH" FAKE_COMMITS="$ghost $green_b" FAKE_GREEN="$ghost" EVENT=pull_request REPO=owner/carat SHA=x PR=7 HEAD_SHA="$green_b" sh "$here/ci_scope.sh"
fresh green-deep
base=$(git rev-parse HEAD)
echo code >> tools/x.sh
commit "chore: code"
n=0
while [ "$n" -lt 11 ]; do
  echo "$n" >> docs/notes.md
  commit "chore: note $n"
  n=$((n + 1))
done
deep_heads=$(git rev-list --reverse "$base..HEAD")
deep_last=$(git rev-parse HEAD)
deep_first=$(printf '%s\n' "$deep_heads" | sed -n 1p)
git_q checkout -q --detach "$base"
git_q merge -q --no-ff -m merge "$deep_last"
expect "ci_scope: only the last GREEN_LOOKUPS earlier heads are looked up" 0 "^run=true: tools/x[.]sh is code.*no earlier head of the pull request passed$" \
  env PATH="$work/bin:$PATH" FAKE_COMMITS="$deep_heads" FAKE_GREEN="$deep_first" EVENT=pull_request REPO=owner/carat SHA=x PR=7 HEAD_SHA="$deep_last" sh "$here/ci_scope.sh"
# The fast stages make stages prints are check stages, tools-test among them.
expect "make: every fast stage is a check stage" 0 "^none$" sh -c 'm="$1/../Makefile"; all=" $(sed -n "s/^CHECK_STAGES := //p" "$m") "; out=; for s in $(sed -n "s/^FAST_STAGES := //p" "$m"); do case "$all" in *" $s "*) ;; *) out="$out $s" ;; esac; done; [ -n "$(sed -n "s/^FAST_STAGES := //p" "$m")" ] && echo "${out:-none}"' _ "$here"
# tools-test tests the workflow's tools, agents, and workflow, so the workflow runs
# it among the fast stages before its push.
expect "make: the fast list keeps tools-test" 0 "tools-test" sh -c 'sed -n "s/^FAST_STAGES := //p" "$1/../Makefile" | tr " " "\\n" | grep -x tools-test' _ "$here"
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

# ------------------------------------------------------------- metrics.sh
section metrics

mkdir -p "$work/metrics"
cd "$work/metrics" || exit 1
printf 'spinel-timing: phase=analysis ms=1000.0 x=1\nspinel-timing: phase=analysis_fixpoint ms=1.0 rounds=4\nspinel-timing: phase=analysis_renarrow rounds=2\nspinel-timing: pass=an_settle_seed_boxes ms=1.0 calls=1 changed=0\nspinel-timing: pass=infer_write_types ms=1.0 calls=14 changed=9\n' > carat.timing
printf 'spinel-timing: phase=analysis ms=2000.0 x=1\nspinel-timing: phase=analysis_fixpoint ms=1.0 rounds=5\nspinel-timing: phase=analysis_renarrow rounds=3\nspinel-timing: pass=an_settle_seed_boxes ms=1.0 calls=3 changed=1\nspinel-timing: pass=infer_write_types ms=1.0 calls=26 changed=17\n' > runner.timing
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
expect "metrics: compare says the figures grew or were not measured for a figure that grew" 1 "allocations or analysis rounds grew or were not measured; see the FAIL lines" compare 's/^allocs[.]lh\t27[.]0/allocs.lh\t27.5/'
expect "metrics: compare says the figures grew or were not measured for a figure not measured" 1 "allocations or analysis rounds grew or were not measured; see the FAIL lines" compare 's/^rounds[.]carat\t2/rounds.carat\t?/'
expect "metrics: compare passes fewer allocations" 0 "ok +allocs[.]lh +27[.]0 -> 20[.]0" compare 's/^allocs[.]lh\t27[.]0/allocs.lh\t20.0/'
expect "metrics: compare only warns on slower time" 0 "warning +us[.]lh +50[.]0 -> 80[.]0: 60% slower" compare 's/^us[.]lh\t50[.]0/us.lh\t80.0/'
expect "metrics: compare annotates a warning on GitHub Actions" 0 "::warning::us[.]lh is 60% slower" compare 's/^us[.]lh\t50[.]0/us.lh\t80.0/' GITHUB_ACTIONS=true
expect "metrics: compare passes time within the tolerance" 0 "ok +us[.]lh +50[.]0 -> 55[.]0" compare 's/^us[.]lh\t50[.]0/us.lh\t55.0/'
expect "metrics: compare passes with a notice when there is no base" 0 "no base measurement" \
  sh "$here/metrics.sh" compare missing.tsv base.tsv

# ------------------------------------------------------------ open_pr.sh
section open_pr

# The pull request opened on the branch push, over a bare origin: the
# open-pr workflow's read, gate, and open in a depth-1 checkout of main,
# gh a stand-in that records what it was asked.
fresh openpr
git_q init -q --bare "$work/openpr.git"
git_q remote add origin "$work/openpr.git"
git_q checkout -q main
mkdir -p openspec/changes/archive/2026-01-01-older
printf 'chore: older\n\nolder body\n' > openspec/changes/archive/2026-01-01-older/pr.md
commit "chore: an older change's record"
git_q push -q origin main 2>/dev/null
git_q checkout -q -B chore/openpr main
mkdir -p openspec/changes/archive/2026-11-11-openpr
printf '## Summary\n\nOpens the pull request from pr.md.\n\n---\n\n## Changes\n\n- Add pr.md\n\n---\n\n## Testing\n\n- Run the security review, no finding\n\n---\n\n## Notes\n\nNone\n' > "$work/openpr-good.md"
{ printf 'chore(tools): open on push\n\n'; cat "$work/openpr-good.md"; } > openspec/changes/archive/2026-11-11-openpr/pr.md
commit "chore: the pull request text"
git_q push -q origin chore/openpr 2>/dev/null
git_q checkout -q -b chore/bare main
echo plain >> README.md
commit "chore: no pr.md"
git_q push -q origin chore/bare 2>/dev/null
git_q checkout -q -b chore/twice main
for d in 2026-11-12-one 2026-11-12-two; do
  mkdir -p "openspec/changes/archive/$d"
  cp "$work/openpr-good.md" "openspec/changes/archive/$d/pr.md"
done
commit "chore: two pull request texts"
git_q push -q origin chore/twice 2>/dev/null
git_q checkout -q chore/openpr
git_q clone -q --no-local --depth=1 --branch main "$work/openpr.git" "$work/openpr-ws" 2>/dev/null
cd "$work/openpr-ws" || exit 1
expect "open_pr: pr.md is parsed into the title and the body" 0 "^same$" \
  sh -c 'sh "$1/open_pr.sh" read chore/openpr "$2" > /dev/null && cmp -s "$2/body" "$3" && [ "$(cat "$2/title")" = "chore(tools): open on push" ] && echo same' _ "$here" "$work/openpr-read" "$work/openpr-good.md"
expect "open_pr: a branch without a new pr.md is left alone" 0 "holds no new pr.md: nothing to open" \
  sh "$here/open_pr.sh" read chore/bare "$work/openpr-bare"
expect "open_pr: a branch without a new pr.md leaves nothing to open" 0 "^$" ls -A "$work/openpr-bare"
expect "open_pr: a branch with two new pr.md files is refused" 1 "holds more than one new pr[.]md" sh "$here/open_pr.sh" read chore/twice "$work/openpr-twice"
expect "open_pr: a branch gone from origin is left alone" 0 "no branch chore/absent on origin: nothing to open" \
  sh "$here/open_pr.sh" read chore/absent "$work/openpr-absent"
expect "open_pr: a branch of no allowed type is left alone" 0 "not a Conventional Branch of an allowed type.*nothing to open" sh "$here/open_pr.sh" read wip/openpr "$work/openpr-wip"
expect "open_pr: main is left alone as a branch" 0 "not a Conventional Branch of an allowed type.*nothing to open" sh "$here/open_pr.sh" read main "$work/openpr-main"
expect "open_pr: the read title and body pass the gates" 0 "pass" sh "$here/open_pr.sh" gate "$work/openpr-read" "$here"
cp -R "$work/openpr-read" "$work/openpr-bad"
echo "Generated with a tool" >> "$work/openpr-bad/body"
expect "open_pr: a body failing the pr-body gate is refused" 1 "fails the pr-body gate" sh "$here/open_pr.sh" gate "$work/openpr-bad" "$here"
cp -R "$work/openpr-read" "$work/openpr-badtitle"
printf 'chore: see %s\n' "$LINK" > "$work/openpr-badtitle/title"
expect "open_pr: a title with forbidden text is refused at the gate" 1 "the title holds forbidden text" sh "$here/open_pr.sh" gate "$work/openpr-badtitle" "$here"
# The stand-in gh: pr list prints GH_PRS, the open pull requests of the
# head branch's name as "NUMBER CROSS-REPOSITORY" lines split at ";", as
# open's filter prints them; pr create and pr edit keep the title and body
# file in GH_DIR, pr create printing the new pull request's path, number
# GH_NEW (9), last; pr view prints them back, the title, the body, or both,
# the body with GH_FOOTER;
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
      *"--json title,body"*) cat "$GH_DIR/title" "$GH_DIR/body"; printf '%s' "${GH_FOOTER:-}" ;;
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
# --------------------------------------------------------- agent_guard.sh
section agent_guard

# guard PROFILE COMMAND: the guard's answer to a Bash call of COMMAND,
# given already escaped for JSON, in the project PROJECT (default /w).
guard() {
  printf '{"session_id":"s","hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"%s","description":"d"}}' "$2" |
    CLAUDE_PROJECT_DIR=${PROJECT:-/w} sh "$here/agent_guard.sh" "$1"
}

# guard_edit PROFILE TOOL PATH: the guard's answer to an edit of PATH in
# the project PROJECT (default /w), whose text names a refused command.
guard_edit() {
  printf '{"tool_name":"%s","tool_input":{"file_path":"%s","old_string":"a","new_string":"\\"command\\": \\"git push\\""}}' "$2" "$3" |
    CLAUDE_PROJECT_DIR=${PROJECT:-/w} sh "$here/agent_guard.sh" "$1"
}

# The contributor profile refuses the forms it cannot read and the
# commands it does not list, however they are written.
for p in contributor; do
  expect "guard: $p allows a git read" 0 "^$" guard $p 'git --no-pager log --oneline -5 && git diff origin/main...HEAD | head -40'
  expect "guard: $p refuses git push" 2 "refused for the $p profile: git push" guard $p 'git push origin chore/x'
  expect "guard: $p refuses a quoted verb" 2 "git push" guard $p "git 'push' origin x"
  expect "guard: $p refuses a quoted name" 2 "git push" guard $p '\"git\" push origin x'
  expect "guard: $p refuses an escaped name" 2 "git push" guard $p 'g\\it pu\\sh origin x'
  expect "guard: $p refuses a split verb" 2 "git push" guard $p "git pu''sh origin x"
  expect "guard: $p refuses ANSI-C quoting" 2 "a [$] expansion" guard $p "git \$'\\\\x70ush' origin x"
  expect "guard: $p refuses locale quoting" 2 "a [$] expansion" guard $p 'git $\"push\" origin x'
  expect "guard: $p refuses a parent step" 2 "a parent step" guard $p 'cat docs/../README.md'
  expect "guard: $p refuses a variable" 2 "a [$] expansion" guard $p 'git $V origin x'
  expect "guard: $p refuses a variable in double quotes" 2 "inside double quotes" guard $p 'sh \"$PWD/tools/gates.sh\" docs'
  expect "guard: $p refuses a subshell" 2 "a subshell" guard $p '(git push origin x)'
  expect "guard: $p refuses a command substitution" 2 "a [$] expansion" guard $p 'echo $(git push origin x)'
  expect "guard: $p refuses a backquote substitution" 2 "a command substitution" guard $p 'echo `git push origin x`'
  expect "guard: $p refuses env" 2 "env is not a command" guard $p 'env git push origin x'
  expect "guard: $p refuses an environment assignment" 2 "an assignment of GIT_DIR" guard $p 'GIT_DIR=x git status'
  expect "guard: $p refuses a fake make for the checks" 2 "an assignment of MAKE" guard $p 'MAKE=true STAGES=lint sh tools/gates.sh docs'
  expect "guard: $p refuses xargs" 2 "xargs is not a command" guard $p 'echo push | xargs git'
  expect "guard: $p refuses CRuby naming the Spinel rule" 2 "Spinel.*make" guard $p 'ruby -e 1'
  expect "guard: $p refuses irb naming the Spinel rule" 2 "Spinel.*make" guard $p 'irb'
  expect "guard: $p refuses gem naming the Spinel rule" 2 "Spinel.*make" guard $p 'gem install x'
  expect "guard: $p refuses bundle naming the Spinel rule" 2 "Spinel.*make" guard $p 'bundle exec x'
  expect "guard: $p refuses rake naming the Spinel rule" 2 "Spinel.*make" guard $p 'rake test'
  expect "guard: $p refuses python3 naming the Spinel rule" 2 "Spinel.*make" guard $p 'python3 -c 1'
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
  expect "guard: $p refuses a repository of its own by -C" 2 "git -C other than the project or a worktree" guard $p 'git -C build/plan/ev fetch -q origin'
  expect "guard: $p allows -C of the project and of a worktree" 0 "^$" guard $p 'git -C /w log -1 && git -C . status && git -C tmp/.base log -1'
  expect "guard: $p refuses a line continuation inside a comment" 2 "git push" guard $p 'true # x \\\ngit push origin HEAD'
  expect "guard: $p reads a comment to its line break only" 0 "^$" guard $p 'ls # a; git push \\\ngit status'
  expect "guard: $p refuses an unterminated quote" 2 "an unterminated quote" guard $p "echo 'x"
  expect "guard: $p reads a JSON escape as its character" 2 "inside double quotes" guard $p 'echo \"$(git push origin x)\"'
  expect "guard: $p reads an escaped quote as a quote" 2 "git push" guard $p 'echo 'x'; git push origin x'
  expect "guard: $p refuses a write outside the project" 2 "a write outside the project" guard $p 'echo x > /tmp/x'
  expect "guard: $p refuses a write under .git" 2 "a write under .git" guard $p 'echo x > .git/hooks/pre-commit'
  # The local settings Claude Code reads, which can turn the hooks off:
  # no profile writes one, even in a directory it may write (merge-path-lows).
  expect "guard: $p refuses a write of the local settings" 2 "a write of [.]claude/settings[.]local[.]json, a local settings file" guard $p 'echo x > .claude/settings.local.json'
  expect "guard: $p refuses a write of the local settings through a dot segment" 2 "a local settings file" guard $p 'echo x > ./.claude/./settings.local.json'
  expect "guard: $p refuses a write of the local servers in a worktree" 2 "a write of tmp/[.]lane-c/[.]mcp[.]json, a local settings file" guard $p 'echo x > tmp/.lane-c/.mcp.json'
  expect "guard: $p refuses a write of the local instructions" 2 "a write of CLAUDE[.]local[.]md, a local settings file" guard $p 'echo x >> CLAUDE.local.md'
  expect "guard: $p allows a write elsewhere in the project" 0 "^$" guard $p 'echo x > tmp/x.md'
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
# A dry run of the contributor's commands as its file under
# .claude/agents/ names them.
expect "guard: contributor proposes and validates" 0 "^$" guard contributor 'npx -y @fission-ai/openspec@2.1.1 new change c && npx @fission-ai/openspec@2.1.1 validate \"c\" --strict --no-interactive && npx @fission-ai/openspec@2.1.1 status --change c --json'
expect "guard: contributor generates and checks" 0 "^$" guard contributor 'make new-ex-command NAME=sort SPEC=\"sor[t]\" GROUP=\"Ex commands and files\" && make test-one T=test/domain_buffer.rb && make diagnose-one T=carat/domain/buffer.rb && make -s lint docs-lint gates && make snapshots && make spec-validate'
expect "guard: contributor passes a GROUP value with spaces" 0 "^$" guard contributor 'make new-use-case NAME=x GROUP=\"Windows tabs and buffers\"'
expect "guard: contributor commits" 0 "^$" guard contributor 'git add -A && git -c user.name=\"Claude\" -c user.email=\"noreply@anthropic.com\" commit -q -m \"feat: x\" -m \"Co-Authored-By: Claude <noreply@anthropic.com>\" && git commit -q -F tmp/message.txt'
expect "guard: contributor records the plan" 0 "^$" guard contributor 'cp build/plan/queue-backlog.md docs/queue-backlog.md && cp build/plan/goals.md docs/goals.md'
expect "guard: contributor archives" 0 "^$" guard contributor 'npx @fission-ai/openspec@2.1.1 archive c -y --skip-specs && npx @fission-ai/openspec@2.1.1 validate --all --strict --no-interactive'
expect "guard: contributor runs the body gate on its body file" 0 "^$" guard contributor 'sh tools/gates.sh pr-body build/workflow/c/body.md && BASE=main sh tools/gates.sh docs content'
expect "guard: contributor refuses the body gate on two files" 2 "tools/gates.sh pr-body other than with one file" guard contributor 'sh tools/gates.sh pr-body a.md b.md'
expect "guard: contributor refuses a parent step in the body file" 2 "a parent step" guard contributor 'sh tools/gates.sh pr-body build/workflow/../x.md'
expect "guard: contributor refuses an assignment other than BASE before the gates" 2 "an assignment of CHANGE before a command" guard contributor 'CHANGE=c sh tools/gates.sh docs'
expect "guard: contributor refuses an assignment before another script" 2 "an assignment before tools/open_pr.sh" guard contributor 'BASE=x sh tools/open_pr.sh rule'
expect "guard: contributor refuses a gate with a file argument" 2 "tools/gates.sh with other than gate names: tmp/c.body.md" guard contributor 'sh tools/gates.sh merge tmp/c.body.md'
expect "guard: contributor refuses another global configuration before git" 2 "a GIT_CONFIG_GLOBAL other than /dev/null" guard contributor 'GIT_CONFIG_GLOBAL=tmp/g git fetch -q --prune origin'
expect "guard: contributor refuses a pinned configuration before another command" 2 "an assignment before ls" guard contributor 'GIT_CONFIG_NOSYSTEM=1 ls'
expect "guard: contributor refuses another assignment before git" 2 "an assignment of BASE before git" guard contributor 'BASE=main git fetch -q --prune origin'
expect "guard: the contributor's git push of a tag is refused" 2 "git push" guard contributor 'git push origin refs/tags/pr/chore/c'
expect "guard: the contributor refuses the workflow's open_pr open" 2 "the script tools/open_pr.sh is not one this profile runs" guard contributor 'sh tools/open_pr.sh open chore/c tmp/x'
expect "guard: the contributor refuses the workflow's open_pr read" 2 "the script tools/open_pr.sh is not one this profile runs" guard contributor 'sh tools/open_pr.sh read chore/c tmp/x'
expect "guard: contributor merges main" 0 "^$" guard contributor 'git fetch -q origin && git merge --no-edit origin/main'
expect "guard: contributor moves and removes files" 0 "^$" guard contributor 'mkdir -p tools/x && git mv a.sh tools/x/a.sh && rm -f tmp/x && chmod +x tools/x/a.sh && touch tmp/y'
expect "guard: contributor reads lines and the tree" 0 "^$" guard contributor 'cd /w && sed -n 1,70p tools/x.sh; sed -n \"300,\\$p\" docs/backlog.md; find tools -name x.sh; git status --short | head'

# The contributor's own refusals.
expect "guard: contributor refuses a make outside a worktree" 2 "make -C outside a worktree" guard contributor 'make -C tmp/.toolchain dev-build'
expect "guard: contributor refuses a cd elsewhere" 2 "cd other than" guard contributor 'cd build'
expect "guard: contributor refuses sed that writes" 2 "sed other than" guard contributor 'sed -i s/a/b/ x'
expect "guard: contributor refuses sed that runs a command" 2 "sed other than" guard contributor 'sed -n \"1e git push\" x'
expect "guard: contributor refuses find that runs a command" 2 "find -exec" guard contributor 'find . -exec git push \\;'
expect "guard: contributor refuses sort that writes" 2 "the sort option -o" guard contributor 'sort -o tools/x.sh x'
expect "guard: contributor refuses sort -o in a cluster" 2 "the sort option -o in -uo" guard contributor 'sort -uo .git/config x'
expect "guard: contributor refuses a long sort option by its prefix" 2 "the sort option --outp=.git/config" guard contributor 'sort --outp=.git/config x'
expect "guard: contributor refuses a sort compress program" 2 "the sort option -S" guard contributor 'sort -S 1 --compress-prog=sh x'
expect "guard: contributor refuses a long sort option after its operands" 2 "the sort option --compress-prog=sh" guard contributor 'sort x --compress-prog=sh'
expect "guard: contributor allows sort with its listed options" 0 "^$" guard contributor 'sort -u -k2,2 -t: -rn -k 3 x | sort -to -- -o'
expect "guard: contributor refuses uniq writing from stdin" 2 "uniq with a second operand" guard contributor 'printf x | uniq - .git/config'
expect "guard: contributor refuses uniq with an output file" 2 "uniq with a second operand" guard contributor 'uniq a b'
expect "guard: contributor refuses uniq's output file after --" 2 "uniq with a second operand" guard contributor 'uniq -c -- -a Makefile'
expect "guard: contributor allows uniq with one input" 0 "^$" guard contributor 'uniq -c a && sort a | uniq -u && uniq -d -'
for p in contributor; do
  expect "guard: $p refuses printf -v with a subscript" 2 "printf with the option -v" guard $p "printf -v 'a[\$(id)]' x"
  expect "guard: $p refuses printf -v PATH" 2 "printf with the option -v" guard $p 'printf -v PATH x'
  expect "guard: $p refuses printf --" 2 "printf with the option --" guard $p 'printf -- -v x'
done
expect "guard: contributor allows printf with a format" 0 "^$" guard contributor "printf '%s\\\\n' a b"
expect "guard: contributor refuses git grep -O in a cluster" 2 "git grep -nOCMD, whose -O runs a command" guard contributor 'git grep -nOCMD x'
expect "guard: contributor refuses git grep's pager by a prefix" 2 "a prefix of --open-files-in-pager" guard contributor 'git grep --open=sh x'
expect "guard: contributor refuses textconv by a prefix" 2 "a prefix of --textconv" guard contributor 'git cat-file --textc HEAD:a'
expect "guard: contributor allows a git read with a long option" 0 "^$" guard contributor 'git log --no-ext-diff --exit-code --oneline -1 && git diff -O tmp/order --stat'
expect "guard: contributor reads a quoted digit before a redirection as a word" 2 "git 1 is not a command of this profile" guard contributor 'git \"1\">/dev/null'
expect "guard: contributor reads an escaped digit before a redirection as a word" 2 "git 1 is not a command of this profile" guard contributor 'git \\1>/dev/null'
expect "guard: contributor takes a bare digit before a redirection as a descriptor" 2 "git without a command" guard contributor 'git 2>/dev/null'
expect "guard: contributor refuses a removal of /dev/null" 2 "a write outside the project: /dev/null" guard contributor 'rm -f /dev/null; echo x > /dev/null'
expect "guard: contributor refuses git push" 2 "git push is not" guard contributor 'git push -u origin chore/x'
# The contributor never pushes, the workflow's runner does: every git push
# it could run itself is refused, a push to a backup ref included.
for c in 'git push -q --atomic origin HEAD:refs/backup/chore/x main:refs/backup-base/chore/x' 'git push origin HEAD:refs/backup/chore/x' 'git -C . push origin HEAD:refs/backup/chore/x' 'git -c core.hooksPath=/dev/null push origin chore/x' 'GIT_CONFIG_NOSYSTEM=1 git --no-pager push origin chore/x' 'git push origin --delete chore/x'; do
  expect "guard: contributor refuses $c" 2 "git push is not a command of this profile" guard contributor "$c"
done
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
expect "guard: contributor refuses a script by a path" 2 "a command named by a path" guard contributor './tools/gates.sh docs'
expect "guard: contributor refuses a link" 2 "ln is not a command" guard contributor 'ln -s c.json build/x'
expect "guard: contributor refuses a copy into .git" 2 "a write under .git" guard contributor 'cp x .git/hooks/pre-commit'
expect "guard: contributor refuses a removal of the project" 2 "a write outside the project" guard contributor 'rm -rf .'
expect "guard: contributor refuses a removal of the build directory itself" 2 "a write of the build directory itself" guard contributor 'rm -rf build'
expect "guard: contributor writes under the build directory" 0 "^$" guard contributor 'mkdir -p build/workflow/c/sub'
expect "guard: contributor refuses a move onto /dev/null" 2 "a write outside the project: /dev/null" guard contributor 'mv x /dev/null'
expect "guard: contributor refuses a copy onto /dev/null" 2 "a write outside the project: /dev/null" guard contributor 'cp x /dev/null'
expect "guard: contributor allows a redirection to /dev/null" 0 "^$" guard contributor 'ls 2>/dev/null >/dev/null'
expect "guard: contributor refuses a long option of a writing command" 2 "the cp option --target-directory=/tmp" guard contributor 'cp --target-directory=/tmp x'
expect "guard: contributor refuses a quoted blank and a parent step in a redirection target" 2 "a parent step" guard contributor 'printf x > \"tmp/x.body.md /../x.json\"'
expect "guard: contributor allows the body gate by its absolute path" 0 "^$" guard contributor 'sh /w/tools/gates.sh pr-body /w/build/workflow/c/body.md'

# File tools: a write target judged by its path and its real path.
expect "guard: contributor allows an edit elsewhere, whatever its text" 0 "^$" guard_edit contributor Write /w/tools/x.sh
expect "guard: contributor refuses an edit outside the project" 2 "a write outside the project" guard_edit contributor Write /etc/x
expect "guard: contributor refuses an edit of the git configuration" 2 "a write under .git" guard_edit contributor Edit /w/.git/config
expect "guard: contributor refuses a parent step in an edited path" 2 "a parent step" guard_edit contributor Write /w/tmp/c.md/../c.json

# A real tree: a directory linked out of the project, a dangling link,
# and a link whose target steps back after a missing directory.
proj="$work/proj"
mkdir -p "$proj/tmp" "$proj/tools"
ln -s "$work" "$proj/tmp/out"
ln -s missing "$proj/tmp/gone"
ln -s nope/../run/c.json "$proj/tmp/hop"
PROJECT=$proj
expect "guard: contributor refuses an edit through a directory linked out of the project" 2 "a write outside the project" guard_edit contributor Write "$proj/tmp/out/c.json"
expect "guard: contributor refuses a redirection through a directory linked out of the project" 2 "a write outside the project" guard contributor 'cat x > tmp/out/c.json'
expect "guard: contributor refuses a copy through a directory linked out of the project" 2 "a write outside the project" guard contributor 'cp x tmp/out/'
expect "guard: contributor refuses a path through a dangling link" 2 "a dangling link" guard_edit contributor Write "$proj/tmp/gone/x/c.json"
expect "guard: contributor refuses a parent step after a missing directory" 2 "a parent step" guard_edit contributor Write "$proj/tmp/nope/../run/c.json"
expect "guard: contributor refuses a relative parent step" 2 "a parent step" guard_edit contributor Write "tmp/nope/../run/c.json"
expect "guard: contributor refuses a link whose target steps back" 2 "a parent step after a missing directory" guard_edit contributor Write "$proj/tmp/hop"
expect "guard: contributor allows a name with two dots" 0 "^$" guard_edit contributor Write "$proj/tmp/a..b.md"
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
# Git and make run only in a worktree of the project's own repository: a
# repository planted at tmp/.NAME, a link to a worktree, and a worktree
# of another repository are refused; a worktree not there yet is admitted
# for the call that adds it, and add and remove go by the name.
git_q init -q "$proj"
git_q -C "$proj" commit -q --allow-empty -m "chore: base" -m "$TRAILER"
git_q -C "$proj" worktree add -q --detach tmp/.base
git_q init -q "$work/elsewhere"
git_q -C "$work/elsewhere" commit -q --allow-empty -m "chore: base" -m "$TRAILER"
git_q -C "$work/elsewhere" worktree add -q --detach "$proj/tmp/.forged"
git_q init -q "$proj/tmp/.planted"
ln -s .base "$proj/tmp/.linked"
expect "guard: contributor allows git, cd, and make in a worktree of the project" 0 "^$" guard contributor 'git -C tmp/.base log -1 && cd tmp/.base && make -C tmp/.base dev-build'
for w in planted linked forged; do
  expect "guard: contributor refuses git in the $w tmp/.$w" 2 "git -C other than the project or a worktree" guard contributor "git -C tmp/.$w log -1"
  expect "guard: contributor refuses cd into the $w tmp/.$w" 2 "cd other than to the project or a worktree" guard contributor "cd tmp/.$w"
  expect "guard: contributor refuses make in the $w tmp/.$w" 2 "make -C outside a worktree" guard contributor "make -C tmp/.$w dev-build"
done
expect "guard: contributor refuses a checkout in a planted repository" 2 "git -C other than" guard contributor 'git -C tmp/.planted checkout -q --detach origin/main'
expect "guard: contributor adds a worktree not there yet and uses it" 0 "^$" guard contributor 'git worktree add --detach tmp/.new origin/main || git -C tmp/.new checkout -q --detach origin/main'
expect "guard: contributor removes a worktree by its name" 0 "^$" guard contributor 'git worktree remove --force tmp/.planted'
rm -rf "$proj/tmp/.planted/.git"
cp "$proj/tmp/.base/.git" "$proj/tmp/.planted/.git"
expect "guard: contributor refuses a .git file naming another worktree's record" 2 "git -C other than" guard contributor 'git -C tmp/.planted status'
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
# hook_line replaces with the fixture's (pins), so this file names no real
# address; a second hosted-looking address (fork), which the environment
# answers from $work/hooks-planted.git, is refused.
# hook FILE COMMAND: FILE's hook line on a Bash call of COMMAND in $hooks.
answered() {
  env GIT_CONFIG_COUNT=4 GIT_CONFIG_KEY_0="url.$answer.insteadOf" GIT_CONFIG_VALUE_0="$hosted" \
    GIT_CONFIG_KEY_1="url.$work/hooks-planted.git.insteadOf" GIT_CONFIG_VALUE_1="$fork" \
    GIT_CONFIG_KEY_2="url.$answer.insteadOf" GIT_CONFIG_VALUE_2="$hosted_ssh" \
    GIT_CONFIG_KEY_3="url.$answer.insteadOf" GIT_CONFIG_VALUE_3="$hosted_scp" "$@"
}
# hook_line FILE N: FILE's Nth hook line, its pinned digest replaced by pins.
hook_line() {
  sed -n "s/^ *command: '\\(.*\\)'\$/\\1/p" "$1" | sed -n "$2p" | sed -E "s/ in [0-9a-f]{40}[)]/ in $pins)/"
}
hook() {
  line=$(hook_line "$1" 1)
  [ -n "$line" ] || { echo "no hook line in $1"; return 9; }
  case $line in *" in $pins)"*) ;; *) echo "no pinned digests in $1"; return 9 ;; esac
  printf '{"tool_name":"Bash","tool_input":{"command":"%s"}}' "$2" | answered env CLAUDE_PROJECT_DIR="$hooks" sh -c "$line"
}
agents="$here/../.claude/agents"
expect "guard: no hook line reads the local origin/main" 1 "^$" sh -c 'grep -h "command: .*origin/main" "$1"/*.md' _ "$agents"
expect "guard: every hook line resolves main the same way" 0 "^same$" \
  sh -c 'n=$(cat "$1"/*.md | grep -c "^ *command:"); l=$(cat "$1"/*.md | sed -n "s/^ *command: '\''\\(.*show FETCH_HEAD:tools\\/\\)[a-z_]*[.]sh.*/\\1/p"); [ "$(printf "%s\n" "$l" | grep -c .)" -eq "$n" ] && [ "$(printf "%s\n" "$l" | sort -u | grep -c .)" -eq 1 ] && echo same' _ "$agents"
fresh hooks
hooks=$PWD
hosted="https:/""/host.invalid/o/carat.git"
hosted_ssh="ssh:/""/git""@host.invalid/o/carat.git"
hosted_scp="git""@host.invalid:o/carat.git"
pins=$(printf %s "${hosted%.git}" | git hash-object --stdin)
expect "guard: every hook line carries the one pinned digest" 0 "^5$" \
  sh -c 'grep -h -c -E "^ *command: .* in [0-9a-f]{40}[)];;[*][)]echo origin is not hosted" "$1"/*.md | awk "{ n += \$1 } END { print n }"' _ "$agents"
expect "guard: no hook line names an address, host, or path" 1 "^$" sh -c 'grep -h -E "^ *command: .*(://|[.]com|@[a-z])" "$1"/*.md' _ "$agents"
fork="https:/""/host.invalid/a/fork.git"
answer="$work/hooks.git"
git_q init -q --bare "$answer"
git_q remote add origin "$hosted"
cp "$here/agent_guard.sh" tools/agent_guard.sh
cp "$here/workflow_guard.sh" tools/workflow_guard.sh
commit "chore: the guard"
git_q push -q "$answer" HEAD:refs/heads/main 2>/dev/null
git_q update-ref refs/remotes/origin/main HEAD
echo 'exit 0' > tools/agent_guard.sh
echo 'exit 0' > tools/workflow_guard.sh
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
# hook_tmp FILE COMMAND: the hook of FILE with its temporary directory in
# $work/hook-tmp.
hook_tmp() {
  TMPDIR="$work/hook-tmp" hook "$@"
}
expect "guard: the hook allows a git read with its own TMPDIR" 0 "^$" hook_tmp "$agents/planner.md" 'git log --oneline -1'
expect "guard: the hook refuses a push with its own TMPDIR" 2 "git push" hook_tmp "$agents/planner.md" 'git push origin x'
expect "guard: the hook leaves no temporary repository" 0 "^$" ls -A "$work/hook-tmp"
# A local origin, a file: address, or a remote helper is refused before
# any guard runs, since a repository branch code built would answer for
# main; a repository insteadOf does not redirect the lookup, so main's
# guard runs and refuses every call while it is set.
f="$agents/planner.md"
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
for u in https "https:o/carat" "https::x" "https:/""//x"; do
  git_q remote set-url origin "$u"
  expect "guard: a hook refuses the origin $u, not the pinned one" 2 "origin is not hosted" hook "$f" 'ls'
done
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
  line=$(hook_line "$1" 1)
  printf '{"tool_name":"%s","tool_input":{"owner":"o","repo":"r","pullNumber":7,"body":"b"}}' "$2" | answered env CLAUDE_PROJECT_DIR="$hooks" sh -c "$line"
}
expect "guard: the contributor hook matches every MCP tool" 0 'matcher: "Bash[|]Edit[|]Write[|]NotebookEdit[|]Skill[|]mcp__[.][*]"' \
  grep -F 'matcher: "Bash|Edit|Write|NotebookEdit|Skill|mcp__.*"' "$agents/contributor.md"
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

# Every call is refused while the configuration sets a risky key, and
# while an untracked local settings file stands at the top of the project.
fresh guardcfg
git_q config core.hooksPath "$work"
expect "guard: a risky configuration key refuses every call" 2 "every call while the repository configuration sets core.hookspath" \
  env PROJECT="$PWD" sh -c 'printf "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"ls\"}}" | CLAUDE_PROJECT_DIR=$PROJECT sh "$1/agent_guard.sh" contributor' _ "$here"
git_q config --unset core.hooksPath
# An untracked local settings file at the top of the project, a dangling
# link included, refuses every call; a tracked one is the reviews'
# (merge-path-lows).
local_call() {
  env PROJECT="$PWD" sh -c 'printf "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"ls\"}}" | CLAUDE_PROJECT_DIR=$PROJECT sh "$1/agent_guard.sh" contributor' _ "$here"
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
expect "guard: the guard's default fetch refspec is rules.sh's" 0 "^same$" \
  sh -c '[ "$(grep "^DEFAULT_FETCH=" "$1/agent_guard.sh")" = "$(grep "^DEFAULT_FETCH=" "$1/rules.sh")" ] && echo same' _ "$here"
# records_case WANT PATH: PATH matches RECORDS_RE as its readers anchor it
# (yes) or not (no); the backlog folder's Markdown files are records,
# the retired docs/backlog.md not (backlog-records-rule).
records_case() {
  expect "rules: RECORDS_RE reads $2 as records: $1" 0 "^$1\$" \
    sh -c '. "$1/rules.sh"; if printf "%s\n" "$2" | grep -q -E "^($RECORDS_RE)"; then echo yes; else echo no; fi' _ "$here" "$2"
}
records_case no docs/backlog.md
records_case yes docs/backlog/_general.md
records_case yes docs/backlog/carat/adapters/tab_bar.rb.md
records_case no docs/backlogs.md
records_case no docs/backlog/x.txt
records_case no docs/sprints.tsv
records_case no docs/goals.md
# The list lives in tools/rules.sh alone (this file and the groups of
# tools_backlog_test.sh name it in their cases), and ci_scope reads it through
# documentation.
expect "rules: the records-only list is held by tools/rules.sh alone" 0 "^tools/rules[.]sh$" \
  sh -c 'cd "$1/.." && grep -l -F "docs/(queue-feature" tools/*.sh | grep -v -x -E "tools/tools_test.sh|tools/tools_backlog_test.sh" | paste -s -d,' _ "$here"
expect "rules: ci_scope.sh reads the records through documentation" 0 "^yes$" \
  sh -c 'grep -q "documentation \"" "$1/ci_scope.sh" && echo yes' _ "$here"
cd "$work" || exit 1

# ---------------------------------------------------------- docs_lint.sh
section docs_lint

# readme_ok: a README.md that passes the docs lint: one mermaid block
# naming the planner, contributor, reviewer, and merger.
readme_ok() {
  printf '%s\n' '# readme' '' '```mermaid' 'flowchart TD' '  P["Planner"] --> C["Contributor"] --> R["Reviewer"] --> M["Merger"]' '```'
}

# docs NAME: a tree of the documents docs_lint.sh reads, all passing;
# changes into it.
docs() {
  cd "$work" || exit 1
  rm -rf "$1"
  mkdir -p "$1/docs" "$1/.claude/agents" "$1/.github" "$1/tools"
  cd "$1" || exit 1
  printf '# Rules\n\nSee `tools/x.sh`, `test/NAME.rb`, and `carat/<layer>/`.\n\n%s\n' "$TRAILER" > CLAUDE.md
  printf '# Pull requests\n\n### Example\n\n```\n## Summary\n\nOne line.\n\n---\n\n- A bullet\n- Another\n```\n' > docs/pull-requests.md
  readme_ok > README.md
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
printf 'a\tb\n1\n' > docs/metrics-feature.tsv
expect "docs_lint: reads no lane history, the histories being gone with workflow v1" 0 "^0$" sh -c 'sh "$1/docs_lint.sh" . | grep -c histories; true' _ "$here"
docs budget
# Short lines: one long line takes the content checks seconds.
head -c 4097 /dev/zero | tr '\0' x | fold -w 64 >> CLAUDE.md
expect "docs_lint: refuses CLAUDE.md over its budget" 1 "FAIL budgets: CLAUDE.md is [0-9]+ bytes, over its budget of 4096" doclint
docs readmemermaid
echo "# readme" > README.md
expect "docs_lint: refuses a README.md without a mermaid block" 1 "FAIL mermaid: README[.]md holds 0 mermaid blocks, not 1" doclint
docs readmebudget
head -c 6145 /dev/zero | tr '\0' x | fold -w 64 > README.md
expect "docs_lint: refuses README.md over its budget" 1 "FAIL budgets: README.md is [0-9]+ bytes, over its budget of 6144" doclint
docs readmepara
printf '# readme\n\n%s\n' "$(head -c 601 /dev/zero | tr '\0' x)" > README.md
expect "docs_lint: refuses a README.md paragraph over 600 bytes" 1 "FAIL paragraphs: README[.]md:3 is 601 bytes, over the 600 of a paragraph" doclint
{ readme_ok; printf '\n%s\n' "$(head -c 600 /dev/zero | tr '\0' x)"; } > README.md
expect "docs_lint: passes a README.md paragraph of 600 bytes" 0 "ok   paragraphs: " doclint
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
sed -i 's/^The user-approved exception/Note: The user-approved exception/' docs/queue-backlog.md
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
printf -- '- Also: `tools/run_state.sh:12`, `tools/lane_facts.sh`, `.claude/workflows/%s.js`, `.claude/agents/%s.md`, `.claude/commands/%s.md`, `docs/goals.md`, `docs/findings/a-b.md`, `docs/sprints.tsv`, `docs/metrics-backlog.tsv:4`.\n' deliver-change checker sprint >> docs/backlog/_general.md
expect "docs_lint: a backlog file may name the files workflow v1 removed" 0 "ok   paths: 1 path" doclint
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
sed 's/^One line\.$/One line\nwrapped./' docs/pull-requests.md > c && mv c docs/pull-requests.md
expect "docs_lint: refuses a hard-wrapped line in the example body" 1 "docs/pull-requests.md example:[0-9]+: wrapped" doclint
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
section new

# kit NAME: a copy of the files tools/new.sh writes into, from this
# repository's working tree; changes into it.
kit() {
  cd "$work" || exit 1
  rm -rf "$1"
  mkdir -p "$1"
  (cd "$here/.." && tar -cf - carat.rb carat/adapters/editor_assembly.rb docs/codebase-map.md \
    docs/actions.md docs/compatibility.md test/runner test/lint.rb \
    config/plugins.caratrc config/default.caratrc carat/testing.rb tools/load_budget.txt) | (cd "$1" && tar -xf -)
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
# group_of FILE: the map heading of the group holding the entry for FILE.
group_of() {
  awk -v path="$1" '/^### / { g = $0 } index($0, "- `" path "`") == 1 { print g; exit }' docs/codebase-map.md
}

expect "new: use-case writes the class with its signature" 0 "wrote carat/use_cases/windows/scroll_view.rb" new use-case scroll_view "Windows tabs and buffers" windows
expect "new: use-case signs call" 0 "has " has carat/use_cases/windows/scroll_view.rb "      #: (Domain::EditorState, Domain::Command) -> Outcome"
expect "new: use-case requires it in carat.rb" 0 "has " has carat.rb 'require_relative "carat/use_cases/windows/scroll_view"'
expect "new: use-case lists it in the map" 0 "has " has docs/codebase-map.md '- `carat/use_cases/windows/scroll_view.rb`: `ScrollView`'
expect "new: use-case lists it in the group it was given" 0 "^### Windows tabs and buffers$" group_of carat/use_cases/windows/scroll_view.rb
expect "new: refuses a NAME that exists" 2 "scroll_view.rb exists" new use-case scroll_view "Windows tabs and buffers" windows
expect "new: refuses a NAME that is not snake_case" 2 "NAME must be snake_case" new use-case ScrollView "Windows tabs and buffers"
expect "new: refuses a group the map lacks" 2 "has no group No such group" new use-case scroll_more "No such group"
expect "new: refuses an area number in place of a group" 2 "has no group 99" new use-case scroll_more 99

kit action
expect "new: action writes the handler" 0 "wrote carat/use_cases/actions/scroll_handler.rb" new action scroll scroll.down
expect "new: action registers it" 0 "has " has carat/adapters/editor_assembly.rb "        UseCases::ScrollHandler.register(@actions)"
expect "new: action registers it before the plugin namespace handler" 0 "ScrollHandler" sh -c "grep -E 'ScrollHandler.register|PluginActionHandler.register' carat/adapters/editor_assembly.rb | head -1"
expect "new: action lists its handler in the group of the handlers" 0 "^### Dispatch and key handling$" group_of carat/use_cases/actions/scroll_handler.rb
expect "new: action documents it" 0 "has " has docs/actions.md '| `scroll.down` | normal | TODO: the effect |'
expect "new: refuses an action already documented" 2 "already lists tab.next" new action tabs tab.next
expect "new: refuses a plugin action" 2 "declared in its manifest" new action tabs plugin.x.go

kit ex
expect "new: ex-command writes the handler" 0 "wrote carat/use_cases/ex/sort_command_handler.rb" new ex-command sort 'sor[t]'
expect "new: ex-command lists its handler in the ex group" 0 "^### Ex commands and files$" group_of carat/use_cases/ex/sort_command_handler.rb
expect "new: ex-command registers its Vim name" 0 "has " has carat/use_cases/ex/sort_command_handler.rb '        table.register(SortCommandHandler.new(spec: "sor[t]"), "TODO: short description")'
expect "new: ex-command adds its row before unknown" 0 "^unknown" sh -c "grep -A1 -F '| \`:sor[t]\` |' docs/compatibility.md | tail -1 | cut -c3-9"
expect "new: refuses a documented ex command" 2 "already lists :new" new ex-command fresh new

kit test
expect "new: test writes the program and a snapshot of its output" 0 "wrote test/domain_widget.rb and its snapshot" new test domain_widget "Window tests"
expect "new: test snapshot ends with the summary" 0 "has " has test/domain_widget.rb.expected "domain_widget: 2 passed, 0 failed"
expect "new: test requires it in sorted order" 0 "^sorted$" sh -c "f=\$(grep -l 'when \"domain_widget\"' test/runner/shard_*.rb); grep -q '^require_relative \"../domain_widget\"\$' \$f && grep '^require_relative' \$f | LC_ALL=C sort -c && echo sorted"
expect "new: test runs it by name" 0 "1" sh -c "grep -l '    when \"domain_widget\" then DomainWidgetTest.main' test/runner/shard_*.rb | wc -l | tr -d ' '"
expect "new: test lists it in the group it was given" 0 "^### Window tests$" group_of test/domain_widget.rb
expect "new: refuses a test that exists" 2 "test/lint.rb exists" new test lint "Lint smoke and runner"
expect "new: test requires the testing harness and no more of the library" 0 "^1 0$" sh -c "echo \$(grep -c '^require_relative \"../carat/testing\"\$' test/domain_widget.rb) \$(grep -c '^require_relative.*test_support' test/domain_widget.rb)"
expect "new: test writes its row of the load budget" 0 "has " has tools/load_budget.txt "test/domain_widget.rb 2"

kit plugin
expect "new: plugin writes the plugin" 0 "wrote carat/plugins/greeter/plugin.rb" new plugin greeter
expect "new: plugin's template activates on its first trigger" 0 "has " has carat/plugins/greeter/plugin.rb "        # Called once, on the plugin's first trigger, never at startup: the"
expect "new: plugin lists it for the registry" 0 "has " has config/plugins.caratrc "plugin.greeter greeter/plugin Carat::Plugins::Greeter::Plugin"
expect "new: plugin enables it" 0 "has " has config/default.caratrc "plugin.greeter.enabled true"
expect "new: plugin documents its action" 0 "has " has docs/actions.md '| `plugin.greeter.run` | `greeter` | none | TODO: the effect |'
expect "new: plugin with no group gets a group of its own" 0 "^### Greeter plugin$" group_of carat/plugins/greeter/plugin.rb
expect "new: its group has a boundary and a Uses line" 0 "^3$" sh -c "sed -n '/^### Greeter plugin\$/,/^- /p' docs/codebase-map.md | grep -c -E '^(Belongs|Stays out|Uses): '"
expect "new: a plugin given a group is written" 0 "wrote carat/plugins/helper/plugin.rb" new plugin helper "Hello plugin"
expect "new: a plugin given a group joins it" 0 "^### Hello plugin$" group_of carat/plugins/helper/plugin.rb

kit anchor
grep -v -F 'carat/use_cases/actions/action_handler"' carat.rb > c && mv c carat.rb
before=$(cat carat.rb docs/codebase-map.md | cksum)
expect "new: refuses when an anchor line is gone" 2 "has no line containing" new use-case count_words "Inserting and completing"
expect "new: a refusal writes nothing" 0 "^same$" sh -c "[ ! -e carat/use_cases/count_words.rb ] && [ \"\$(cat carat.rb docs/codebase-map.md | cksum)\" = '$before' ] && echo same"

# ------------------------------------------------------- spec_validate.sh
section spec_validate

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
  (cd "$work/specv" && STUB_LOG="$work/specv.log" OPENSPEC_STUB=tools-test OPENSPEC_CMD="sh $work/stub_openspec" sh "$here/spec_validate.sh")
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
printf 'OPENSPEC_PACKAGE := @fission-ai/openspec@1.2.3\n' > specv/Makefile
(cd "$work/specv" && env -u OPENSPEC_CMD PATH="$work/npxbin:$PATH" STUB_LOG="$work/specv.log" sh "$here/spec_validate.sh" > /dev/null)
expect "spec_validate: runs the pinned OpenSpec of the Makefile when no command is given" 0 "^npx -y @fission-ai/openspec@[0-9]+[.][0-9]+[.][0-9]+ validate --all --strict --no-interactive$" head -n 1 specv.log
rm -f specv/Makefile
# pins: the OpenSpec package of the Makefile, of the guard's npx case, and
# of CLAUDE.md's OpenSpec line, one per line; the script reads the Makefile's.
pins() {
  sed -n 's/^OPENSPEC_PACKAGE := //p' "$here/../Makefile"
  sed -n 's/^ *case "[$]pkg" in \(@fission-ai[^)]*\)).*/\1/p' "$here/agent_guard.sh"
  sed -n 's/^- Run it with `npx \(@fission-ai[^ `]*\) .*/\1/p' "$here/../CLAUDE.md"
}
one_pin() {
  [ "$(pins | wc -l)" -eq 3 ] && [ "$(pins | sort -u | wc -l)" -eq 1 ] && pins | head -n 1
}
expect "spec_validate: the Makefile, the guard, and CLAUDE.md pin one OpenSpec version" 0 "^@fission-ai/openspec@[0-9]+[.][0-9]+[.][0-9]+$" one_pin
# The guard names the version only in its case pattern, its refusal naming
# OPENSPEC_PACKAGE, so a bump of the three pins leaves no stale version.
guard_versions() { grep -o '@fission-ai/openspec@[0-9]' "$here/agent_guard.sh" | wc -l | tr -d ' '; }
expect "spec_validate: the guard names the pinned version once" 0 "^1$" guard_versions

# ---------------------------------------------------------------- gates.sh
section gates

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
# The gates of the retired run state and backlog grooming are gone with it.
for g in findings security stages pushes passed records pre-push merge; do
  expect "gates: $g is no longer a gate" 2 "unknown gate $g" gates "$g"
done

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
expect "gates: content does not print the secret" 0 "^0$" sh -c 'BASE=main sh "$1/gates.sh" content | grep -c -F "$2"; true' _ "$here" "abcdefgh12345678"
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
expect "gates: content reads a binary file" 1 "FAIL content: data[.]bin:[0-9]+: url: " gates content

# ------------------------------------------------------------ scan_text.sh
section scan_text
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
# The bare assignment's boundary: a value of seven characters passes in a
# configuration file, one of eight is refused.
expect "scan_text: allows an unquoted assignment of a seven-character value in a configuration file" 0 "^$" onediff config/app.yml "tok""en: abcdefg"
expect "scan_text: refuses an unquoted assignment of an eight-character value in a configuration file" 1 "^config/app[.]yml:2: secret: \[not shown\]$" onediff config/app.yml "tok""en: abcdefgh"
expect "scan_text: refuses an unknown option" 2 "Usage: sh tools/scan_text.sh" sh "$here/scan_text.sh" --nope

# ------------------------------------------------- make toolchain, pr_scan.sh
section pr_scan
# make toolchain installs no commit hooks: the Makefile has no hooks target
# and sets core.hooksPath nowhere.
cd "$work" || exit 1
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
expect "pr_scan: reads the scanner beside itself, never the checkout's" 1 "^README[.]md:[0-9]+: url: " prscan "chore: clean" "## Summary"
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
expect "gates: docs refuses a new agent without CLAUDE.md, docs/conventions.md, or docs/workflow.md" 1 "nor docs/workflow.md changed" gates docs
printf '## lint: check\n' >> Makefile
echo agents >> CLAUDE.md
commit "docs: rules"
expect "gates: docs passes with CLAUDE.md, no README.md asked" 0 "ok   docs" gates docs

# A default configuration change touches docs/compatibility.md or
# docs/examples.md, the documents that hold the configuration lines.
fresh docconfig
mkdir -p config
echo "option.number true" > config/default.caratrc
commit "feat: option"
expect "gates: docs refuses a default configuration change without the documents" 1 "neither docs/compatibility.md nor docs/examples.md" gates docs
echo more >> docs/examples.md
commit "docs: examples"
expect "gates: docs passes a default configuration change with docs/examples.md" 0 "ok   docs" gates docs

# A spec change touches docs/compatibility.md and docs/architecture.md, a process
# change CLAUDE.md, or the proposal says why each stays.
spec_file() {
  mkdir -p "$1"
  printf '## ADDED Requirements\n\n### Requirement: Ghosts\n\n#### Scenario: Lint refuses a ghost\n\n#### Scenario: Tab completes a word\n\n## MODIFIED Requirements\n\n### Requirement: Edits\n\n#### Scenario: A changed thing\n\n## REMOVED Requirements\n\n### Requirement: Old\n\n#### Scenario: An old thing\n' > "$1/spec.md"
}
fresh docspec
spec_file openspec/changes/c/specs/a
echo "# Proposal" > openspec/changes/c/proposal.md
commit "feat: spec"
expect "gates: docs refuses a spec change without docs/compatibility.md" 1 "a spec changed, but docs/compatibility.md did not" gates docs
expect "gates: docs refuses a spec change without docs/architecture.md" 1 "a spec changed, but docs/architecture.md did not" gates docs
printf -- '- docs/compatibility.md: unchanged,\n' >> openspec/changes/c/proposal.md
commit "docs: no reason"
expect "gates: docs refuses an unchanged line without a reason" 1 "a spec changed, but docs/compatibility.md did not" gates docs
printf -- '- docs/compatibility.md: unchanged, no key changes\n- `docs/architecture.md`: unchanged, no layer changes\n' >> openspec/changes/c/proposal.md
commit "docs: say why"
expect "gates: docs passes a spec change whose proposal says why each doc stays" 0 "ok   docs" gates docs
fresh docspec2
spec_file openspec/changes/archive/2026-01-01-c/specs/a
echo x >> docs/compatibility.md
echo x > docs/architecture.md
commit "feat: archived spec with docs"
expect "gates: docs passes an archived spec change with docs/compatibility.md and docs/architecture.md" 0 "ok   docs" gates docs
fresh docspec3
spec_file openspec/changes/archive/2026-01-01-c/specs/a
printf -- '- docs/compatibility.md: unchanged, no key changes\n- `docs/architecture.md`: unchanged, no layer changes\n' > openspec/changes/archive/2026-01-01-c/proposal.md
commit "feat: archived spec and proposal"
expect "gates: docs passes an archived spec change whose archived proposal says why each doc stays" 0 "ok   docs" gates docs
fresh docproc
echo "# a note" >> Makefile
commit "build: note"
expect "gates: docs refuses a process file change without CLAUDE.md" 1 "a process file changed, but CLAUDE.md did not" gates docs
mkdir -p openspec/changes/c
printf '# Proposal\n\n- CLAUDE.md: unchanged, a comment only\n' > openspec/changes/c/proposal.md
commit "docs: say why"
expect "gates: docs passes a process file change whose proposal says why CLAUDE.md stays" 0 "ok   docs" gates docs
fresh docguard
mkdir -p tools
echo g > tools/workflow_guard.sh
commit "chore: guard"
expect "gates: docs refuses a change to the workflow guard without a process doc" 1 "a process file changed" gates docs

fresh scenarios
spec_file openspec/changes/c/specs/a
echo 't.assert_equal(1, 1, "lint refuses a ghost")' > test/a.rb
commit "feat: spec"
expect "gates: scenarios refuses a scenario no test names and names it" 1 'scenario "Tab completes a word" is named by no test' gates scenarios
echo "# Scenario: Tab completes a word" >> tools/tools_test.sh
commit "test: name it"
expect "gates: scenarios refuses a MODIFIED scenario no test names and names it" 1 'scenario "A changed thing" is named by no test' gates scenarios
echo "# Scenario: A changed thing" >> tools/tools_test.sh
commit "test: name the modified one"
expect "gates: scenarios passes when tests name each added scenario, a removed one left out" 0 "ok   scenarios: 3 scenarios named by tests" gates scenarios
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

# The origin gate: no configuration key that runs a command or redirects
# origin, and an origin/ base equal to origin's branch, from a hosted origin
# with the default fetch refspec.
fresh origined
expect "gates: origin passes a clean configuration with a local base" 0 "ok   origin: the configuration sets no risky key and no hook$" gates origin
printf '#!/bin/sh\ntouch planted\n' > .git/hooks/post-checkout
expect "gates: origin refuses a hook in the hooks directory" 1 "FAIL origin: the hooks directory holds post-checkout" gates origin
expect "guard: a planted hook refuses every call" 2 "every call while the hooks directory holds post-checkout" \
  env PROJECT="$PWD" sh -c 'printf "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"ls\"}}" | CLAUDE_PROJECT_DIR=$PROJECT sh "$1/agent_guard.sh" contributor' _ "$here"
rm .git/hooks/post-checkout
git_q config core.fsmonitor "touch planted"
expect "gates: origin refuses a key that runs a command" 1 "FAIL origin: the repository configuration sets core.fsmonitor" gates origin
git_q config --unset core.fsmonitor
# Any core.hooksPath is refused, the absolute path of a tracked .githooks
# included, so git runs no hook that a checkout of a branch can write.
mkdir -p .githooks
printf '#!/bin/sh\ntouch planted\n' > .githooks/post-checkout
git_q config core.hooksPath "$PWD/.githooks"
expect "gates: origin refuses any core.hooksPath, a tracked .githooks included" 1 "FAIL origin: the repository configuration sets core.hookspath" gates origin
expect "guard: any core.hooksPath, a tracked .githooks included, refuses every call" 2 "every call while the repository configuration sets core.hookspath" \
  env PROJECT="$PWD" sh -c 'printf "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"ls\"}}" | CLAUDE_PROJECT_DIR=$PROJECT sh "$1/agent_guard.sh" contributor' _ "$here"
git_q config core.hooksPath .githooks
expect "gates: origin refuses the relative core.hooksPath .githooks" 1 "FAIL origin: the repository configuration sets core.hookspath" gates origin
expect "guard: the relative core.hooksPath .githooks refuses every call" 2 "every call while the repository configuration sets core.hookspath" \
  env PROJECT="$PWD" sh -c 'printf "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"ls\"}}" | CLAUDE_PROJECT_DIR=$PROJECT sh "$1/agent_guard.sh" contributor' _ "$here"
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
expect "gates: origin refuses a local origin repository" 1 "FAIL origin: origin is \".*origined[.]git\", not an address of a hosted repository" \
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
cp body.md footer.md
printf '\nGenerated with a tool\n%s\n' "$LINK" >> footer.md
expect "gates: pr-body refuses a footer" 1 "a footer or attribution line" gates pr-body footer.md
cp body.md session.md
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

# The contributor's fetch of origin, and the refusals while the
# repository's fetch refspec or origin is not a clone's. The fixture
# origin is on a reserved host.
inv="https:/""/host.invalid/o/r.x"
fresh planted
git_q remote add origin "$inv.git"
PROJECT=$PWD
expect "guard: contributor fetches from the hosted repository" 0 "^$" guard contributor 'git fetch -q --prune origin'
# Any refspec is refused, the one main's own fetch would use included,
# and every call while the repository maps a ref other than a clone's
# onto origin/main.
expect "guard: contributor refuses a fetch of main by its refspec" 2 "git fetch other than of origin without a refspec" guard contributor 'git fetch -q --refmap= origin +refs/heads/main:refs/remotes/origin/main'
expect "guard: contributor refuses a refspec reading the configured one" 2 "git fetch other than" guard contributor 'git fetch -q origin +refs/heads/main:refs/remotes/origin/main'
expect "guard: contributor refuses another refspec onto origin/main" 2 "git fetch other than" guard contributor 'git fetch -q --refmap= origin +refs/heads/x:refs/remotes/origin/main +refs/heads/main:refs/remotes/origin/main'
git_q config remote.origin.fetch '+refs/heads/x:refs/remotes/origin/main'
expect "guard: a fetch refspec other than a clone's refuses every call" 2 "every call while remote.origin.fetch is" guard contributor 'git status'
git_q config --add remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
expect "guard: a second fetch refspec refuses every call" 2 "every call while remote.origin.fetch is" guard contributor 'git fetch -q --prune origin'
git_q config --unset-all remote.origin.fetch
expect "guard: no fetch refspec refuses nothing" 0 "^$" guard contributor 'git status'
git_q config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
git_q init -q --bare "$work/planted.git"
git_q push -q "$work/planted.git" HEAD:refs/heads/main 2>/dev/null
git_q remote set-url origin "$work/planted.git"
expect "guard: contributor refuses a fetch from a planted local origin" 2 "a local repository or a remote helper" guard contributor 'git fetch -q --prune origin'
git_q remote set-url origin "ext::sh -c true"
expect "guard: contributor refuses a fetch through a remote helper" 2 "a local repository or a remote helper" guard contributor 'git fetch -q --prune origin'
unset PROJECT
cd "$work" || exit 1

# Spinel warnings (tools/spinel_warnings.sh): the real build targets run
# against a stub toolchain under PREFIX, which the Makefile's PATH puts
# first, with every output in the temporary directory. The stub compiler
# writes its -o file, prints the timing lines of a report when SP_TIMING is
# set and one warning unless STUB_CLEAN is set, and exits STUB_STATUS (0
# unless set); the stub spinel-doctor runs SPINEL, as spinel-doctor does.
tc="$work/stub-toolchain"
mkdir -p "$tc/bin" "$tc/out"
WARNING='spinel: x.rb:1:1: warning: inline RBS: a stub warning'
cat > "$tc/bin/spinel" <<EOF
#!/bin/sh
out=
while [ \$# -gt 0 ]; do [ "\$1" = -o ] && out=\$2; shift; done
[ -n "\$out" ] && { : > "\$out"; chmod +x "\$out"; }
[ -n "\${SP_TIMING:-}" ] && printf 'spinel-timing: phase=an_cls_facts ms=1.0\nspinel-timing: phase=analysis ms=1.0\nspinel-timing: phase=analysis_renarrow rounds=0\n' >&2
[ -n "\${STUB_CLEAN:-}" ] || echo "$WARNING" >&2
exit \${STUB_STATUS:-0}
EOF
cat > "$tc/bin/spin" <<'EOF'
#!/bin/sh
[ "$1" = build ] && [ "${2:-}" = carat-gen-config ] && exec spinel bin/carat-gen-config.rb -o "$STUB_OUT/gen-config"
[ "$1" = build ] && exec spinel bin/carat.rb -o "$STUB_OUT/carat"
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
    BUILD_BINS="$tc/out/carat" BUILD_STAMP="$tc/out/build.stamp" GEN_CONFIG_BIN="$tc/out/gen-config" \
    BENCH_KEYS="$tc/out/keys" BUDGET_BIN="$tc/out/keys-budget" TYPES_RBS="$tc/out/carat.rbs" "$target"
}
expect "spinel warnings: make dev-build passes without a warning" 0 "^spinel bin/carat[.]rb" stub_make dev-build STUB_CLEAN=1
expect "spinel warnings: a warning fails make dev-build" 2 "dev-build: Spinel printed 1 warning" stub_make dev-build
expect "spinel warnings: a warning fails make test-build" 2 "test-build: Spinel printed 1 warning" stub_make test-build
expect "spinel warnings: a warning fails make build" 2 "build: Spinel printed 1 warning" stub_make build
expect "spinel warnings: a failed make build removes the binary, so the next one compiles again" 1 "^$" test -e "$tc/out/carat"
expect "spinel warnings: a warning fails make diagnose, each line once" 2 "^diagnose: Spinel printed 1 warning" stub_make diagnose
rm -f "$tc/out/run_all.timing"
expect "spinel warnings: make diagnose passes without a warning" 0 "^spinel-doctor: clean$" stub_make diagnose STUB_CLEAN=1
expect "spinel warnings: make build passes without a warning" 0 "^Built " stub_make build STUB_CLEAN=1
expect "spinel warnings: a warning fails make test-one, before any test runs" 2 "^test-one: Spinel printed 1 warning" stub_make test-one T=test/lint.rb
expect "spinel warnings: a warning fails make diagnose-one" 2 "^diagnose-one: Spinel printed 1 warning" stub_make diagnose-one T=test/lint.rb
expect "spinel warnings: make diagnose-one passes without a warning" 0 "^spinel-doctor --quiet" stub_make diagnose-one T=test/lint.rb STUB_CLEAN=1
expect "spinel warnings: a warning fails make bench, before any scenario runs" 2 "^bench: Spinel printed 1 warning" stub_make bench
expect "spinel warnings: a warning fails make bench-budget" 2 "^bench-budget: Spinel printed 1 warning" stub_make bench-budget
expect "spinel warnings: a warning fails make types" 2 "^types: Spinel printed 1 warning" stub_make types
expect "spinel warnings: make types passes without a warning" 0 "^$" stub_make types STUB_CLEAN=1
expect "spinel warnings: a warning fails make gen-config" 2 "^gen-config: Spinel printed 1 warning" stub_make gen-config
expect "spinel warnings: a failed make gen-config removes the binary, so the next one compiles again" 1 "^$" test -e "$tc/out/gen-config"
expect "spinel warnings: make gen-config passes without a warning" 0 "^spin build carat-gen-config, then run it$" stub_make gen-config STUB_CLEAN=1
printf 'spinel-timing: phase=analysis ms=1.0\nanalysis budget: warning: slow\n' > "$tc/out/clean.log"
expect "spinel warnings: check passes timing lines and other warnings" 0 "^$" \
  sh "$here/spinel_warnings.sh" check label "$tc/out/clean.log" "$tc/out/missing.log"
printf '%s\n' "$WARNING" > "$tc/out/one.log"
expect "spinel warnings: check prints the warning and fails" 1 "^spinel: x[.]rb:1:1: warning: " \
  sh "$here/spinel_warnings.sh" check label "$tc/out/clean.log" "$tc/out/one.log"
printf 'spinel: warning: type inference did not converge\n' > "$tc/out/bare.log"
expect "spinel warnings: check fails on a warning without a location" 1 "^label: Spinel printed 1 warning" \
  sh "$here/spinel_warnings.sh" check label "$tc/out/clean.log" "$tc/out/bare.log"
expect "spinel warnings: the wrapper keeps a failing status of spinel" 3 "^$WARNING$" \
  sh -c 'PATH="$1/bin:$PATH" STUB_STATUS=3 SPINEL_WARNINGS_LOG="$1/out/failed.log" "$2" a.rb -o "$1/out/a"' _ "$tc" "$here/spinel_warnings.sh"
expect "spinel warnings: the wrapper keeps spinel's status and logs its warnings" 0 "^1$" \
  sh -c 'PATH="$1/bin:$PATH" SPINEL_WARNINGS_LOG="$1/out/wrapped.log" "$2" a.rb -o "$1/out/a" 2> /dev/null && grep -c "warning:" "$1/out/wrapped.log"' _ "$tc" "$here/spinel_warnings.sh"

# ------------------------------------------------------------- bench/run.sh
section bench_run

# A fake benchmark program: what a run allocates is 1000 objects of setup
# and the keys it was given times the figure the file FAKE_FIGURES lists for
# its scenario (10 when unlisted), times FAKE_MULT, so the difference of two
# runs per key is that figure, as with the real program.
mkdir -p "$work/budget"
cat > "$work/bin/fake-keys" <<'EOF'
#!/bin/sh
if [ "${1:-}" = "--list" ]; then
  printf 'lh\nlh-float\nfinder\npalette\n'
  exit 0
fi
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
printf 'lh-float 25.0\nfinder 376.0\npalette 280.5\ngrep 527.5\ncmdline-tab 79.5\ngrep-paste 320.5\nlogs 75.0\n' > "$work/budget/picker_figures"
# The benchmark runner, found from the tools directory's parent.
bench_sh="$here/../bench/run.sh"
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
expect "make bench-budget: the recipe checks the float, finder, palette, grep, reading, cmdline-tab, grep-paste, and logs maxima" 0 "^lh-float:[0-9]+ finder:[0-9]+ palette:[0-9]+ grep:[0-9]+ reading:[0-9]+ cmdline-tab:[0-9]+ grep-paste:[0-9]+ logs:[0-9]+$" echo "$picker_budgets"
# The figures the maxima were set from, in objects per key.
FIGURES="$work/budget/picker_figures"
expect "make bench-budget: the maxima pass the recorded figures" 0 "budget: palette allocates 280[.]5 objects" bench_run --budgets "$picker_budgets"
MULT=2
expect "make bench-budget: a doubled float figure fails" 1 "exceeded: lh-float allocates 50[.]0 objects" bench_run --budgets "$picker_budgets"
expect "make bench-budget: a doubled finder figure fails" 1 "exceeded: finder allocates 752[.]0 objects" bench_run --budgets "$picker_budgets"
expect "make bench-budget: a doubled palette figure fails" 1 "exceeded: palette allocates 561[.]0 objects" bench_run --budgets "$picker_budgets"
expect "make bench-budget: a doubled grep figure fails" 1 "exceeded: grep allocates 1055[.]0 objects" bench_run --budgets "$picker_budgets"
expect "make bench-budget: a doubled cmdline-tab figure fails" 1 "exceeded: cmdline-tab allocates 159[.]0 objects" bench_run --budgets "$picker_budgets"
expect "make bench-budget: a doubled grep-paste figure fails" 1 "exceeded: grep-paste allocates 641[.]0 objects" bench_run --budgets "$picker_budgets"
expect "make bench-budget: a doubled logs figure fails" 1 "exceeded: logs allocates 150[.]0 objects" bench_run --budgets "$picker_budgets"
MULT=1

# The workflow (docs/workflow.md): its own tests run as one case here,
# so make tools-test runs them: the one-time groups by name, which the default
# run leaves out, and then every group of the default list once (a subset row
# of groups that list names would run them twice).
expect "workflow: the groups on backlog entries moved to sprint files pass" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" tidy3 v1_design
expect "workflow: the v1-records group passes with the tools and every sweep backlog moved to its sprint file" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" v1_records
# The plan-readers-counts group reads the plugins plan open or archived, so the
# row holds once the change is archived.
expect "workflow: the plan-readers-counts group passes with the plugins plan's read counts summed, open or archived" 0 '^[0-9]+/[0-9]+ passed$' sh "$here/workflow_test.sh" plan_readers_counts
# The pins of the move read the tree's own list too: a line a change adds
# inside the first 30 entries (the figures bullet of a bump's upstream probes)
# moves the line of the 30th From line, which the pin follows.
expect "workflow: the plan-deferred-move pins pass on the deferred list of the tree" 0 '^8/8 passed$' sh "$here/workflow_test.sh" plan-deferred-move
expect "workflow: the plan-deferred-move pins pass when the planner appended an entry to the deferred list" 0 '^7$' sh -c 'd=$(mktemp -d "$1/deferred.XXXXXX") && mkdir "$d/tools" "$d/docs" && cp "$2/workflow_test.sh" "$d/tools/" && { cat "$2/../docs/deferred.md"; printf "\n## A later entry\n\n- From: a later plan\n"; } > "$d/docs/deferred.md" && sh "$d/tools/workflow_test.sh" plan-deferred-move 2>&1 | grep -c "^ok "' _ "$work" "$here"
expect "workflow: sprint-check is no longer a command, the usage answers" 2 '^The deterministic steps of the workflow' sh "$here/workflow.sh" sprint-check
expect "workflow: plan-check refuses a change that has no plan.md" 1 '^refused: no plan.md for change nochange$' sh -c 'cd "$1" && sh "$2" plan-check nochange' _ "$work" "$here/workflow.sh"

# The git-tools docs test (tools/git_tools_docs_test.sh): an unknown group is
# refused, and a directory without the spec or the plugin API fails the
# cited text.
expect "git tools docs: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/git_tools_docs_test.sh" nope
mkdir -p "$work/git_tools_docs"
expect "git tools docs: a directory without the spec fails the spec group" 1 "^fail: the panel's async-port requirement does not say: " sh -c 'cd "$1" && sh "$2" spec' _ "$work/git_tools_docs" "$here/git_tools_docs_test.sh"
expect "git tools docs: a directory without the plugin API fails the comments group" 1 "^fail: the comment of Host#cancel_task does not say: " sh -c 'cd "$1" && sh "$2" comments' _ "$work/git_tools_docs" "$here/git_tools_docs_test.sh"
expect "git tools docs: a directory without the version test fails the labels group" 1 "^fail: test/use_cases_plugins[.]rb holds no label that names the host version$" sh -c 'cd "$1" && sh "$2" labels' _ "$work/git_tools_docs" "$here/git_tools_docs_test.sh"

# The Spinel bump's pin test (tools/spinel_pin_test.sh): an unknown group is
# refused, a Makefile that pins the old Spinel fails the pin group, and a
# Spinel checkout that is no repository fails the header group.
expect "spinel pin: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/spinel_pin_test.sh" nope
mkdir -p "$work/spinel_pin"
printf 'spinel-rev:\n\t@echo 22c7b3d31bb98d5a77fa637f91d336e591135688\n' > "$work/spinel_pin/Makefile"
expect "spinel pin: a Makefile pinning the old Spinel fails" 1 "^fail: make spinel-rev prints 22c7b3d31bb98d5a77fa637f91d336e591135688, not 26bc71e3" sh -c 'cd "$1" && sh "$2" pin' _ "$work/spinel_pin" "$here/spinel_pin_test.sh"
expect "spinel pin: a Spinel checkout that is no repository fails the header group" 1 "^fail: the Spinel checkout .* is at .*, not 26bc71e3" sh -c 'cd "$1" && SPINEL_SRC="$1" sh "$2" header' _ "$work/spinel_pin" "$here/spinel_pin_test.sh"
# The pr-text group reads the groups the archived pull request text of spinel-bump-two
# was written for, not the header of a script that has grown since: the default run passes
# there, a text that names those groups alone passes, and a text that lacks one of them fails.
expect "spinel pin: the pr-text group passes against the archived text of spinel-bump-two" 0 '^ok   spinel pin: pr-text$' sh -c 'cd "$1" && sh tools/spinel_pin_test.sh pr-text' _ "$here/.."
mkdir -p "$work/spinel_prtext/openspec/changes/spinel-bump-two" "$work/spinel_prtext_ok/openspec/changes/spinel-bump-two"
for d in spinel_prtext spinel_prtext_ok; do
  printf -- '- [x] 1.1 one\n- [x] 1.2 two\n' > "$work/$d/openspec/changes/spinel-bump-two/tasks.md"
done
printf -- 'every one of the 2 tasks\n- Run the groups pin, header, rounds, timing, facts, open-notes, pin-cites, concurrency, sprint-tags, workarounds, bench-signatures, bench-cc, pr-text, and pr-text-whole\n' > "$work/spinel_prtext/openspec/changes/spinel-bump-two/pr.md"
printf -- 'every one of the 2 tasks\n- Run the groups pin, header, rounds, timing, facts, open-notes, pin-cites, concurrency, sprint-tags, workarounds, bench-signatures, bench-cc, pr-text, pr-text-whole, and notes-clash\n' > "$work/spinel_prtext_ok/openspec/changes/spinel-bump-two/pr.md"
expect "spinel pin: a text that names the groups of its change alone passes the pr-text group" 0 '^ok   spinel pin: pr-text$' sh -c 'cd "$1" && sh "$2" pr-text' _ "$work/spinel_prtext_ok" "$here/spinel_pin_test.sh"
expect "spinel pin: a text that lacks a group of its change fails the pr-text group" 1 '^fail: openspec/changes/spinel-bump-two/pr[.]md names no group notes-clash of this script$' sh -c 'cd "$1" && sh "$2" pr-text' _ "$work/spinel_prtext" "$here/spinel_pin_test.sh"

expect "spinel pin: a directory without the notes fails the facts group" 1 '^fail: docs/spinel-notes[.]md holds no note with: Symbol#to_s` allocates$' sh -c 'cd "$1" && sh "$2" facts' _ "$work/spinel_pin" "$here/spinel_pin_test.sh"

expect "spinel pin: a directory without the notes fails the open-notes group" 1 '^fail: docs/spinel-notes[.]md holds no note with: Open: `line.i, 1.`$' sh -c 'cd "$1" && sh "$2" open-notes' _ "$work/spinel_pin" "$here/spinel_pin_test.sh"

mkdir -p "$work/spinel_pin/docs"
printf -- '- Open: rechecked at 22c7b3d3.\n' > "$work/spinel_pin/docs/spinel-notes.md"
expect "spinel pin: a note citing the old pin alone fails the pin-cites group" 1 '^fail: docs/spinel-notes[.]md:1 cites 22c7b3d3 with no 26bc71e3$' sh -c 'cd "$1" && sh "$2" pin-cites' _ "$work/spinel_pin" "$here/spinel_pin_test.sh"

expect "spinel pin: a directory without the architecture fails the concurrency group" 1 '^fail: docs/architecture[.]md holds no section ## Principles$' sh -c 'cd "$1" && sh "$2" concurrency' _ "$work/spinel_pin" "$here/spinel_pin_test.sh"

expect "spinel pin: a directory without the change's tasks fails the sprint-tags group" 1 '^fail: no tasks[.]md for the change bump-spinel$' sh -c 'cd "$1" && sh "$2" sprint-tags' _ "$work/spinel_pin" "$here/spinel_pin_test.sh"

expect "spinel pin: a directory without the change's design fails the workarounds group" 1 '^fail: no design[.]md for the change spinel-bump-four$' sh -c 'cd "$1" && sh "$2" workarounds' _ "$work/spinel_pin" "$here/spinel_pin_test.sh"

# The workarounds group: the design lists each workaround of the notes on a
# line of its own, removed or kept, with its probe and the pin it was judged at.
wk_pin=26bc71e318914867f966ed1af0d9c94d7526c007
wk_keys='Mode.visual_kind|KeyNotation|Config#merge_runs|HandleKey|Utf8.boundary|public_class_method|Position.sure|super()|SPINEL_SLAB_HUGE|Utf8.lower|CompletionPort|AsyncPort#submit|ListTree#listing|ListTree#walk|SmokeEditorTest.plain_run|LineSplice|FakeContainers#keep|DiskFiles#read_open|PluginTasks#hold_job|PluginEntry#attach|Host#stat|CommandContainers#submit|InputController#submit|ReadingRebuild#submit|FakeContainers#submit|Explorer::Tree#lower|line slices|destructured|string returns|lint rules'
mkdir -p "$work/spinel_wk_ok/openspec/changes/spinel-bump-four" "$work/spinel_wk_nopin/openspec/changes/spinel-bump-four" "$work/spinel_wk_missing/openspec/changes/spinel-bump-four" "$work/spinel_wk_noprobe/openspec/changes/spinel-bump-four"
for kind in ok nopin missing noprobe; do
  {
    printf '# Design\n\n## Workaround judgments\n\nJudged at %s.\n\n' "$wk_pin"
    printf '%s\n' "$wk_keys" | tr '|' '\n' | while IFS= read -r name; do
      case $kind:$name in
        missing:'HandleKey') ;;
        nopin:'LineSplice') printf -- '- `%s`: kept. The probe: a struct printed 4.\n' "$name" ;;
        noprobe:'LineSplice') printf -- '- `%s`: kept at 26bc71e3, as it was.\n' "$name" ;;
        *) printf -- '- `%s`: kept at 26bc71e3. The probe: a reduced program printed 4.\n' "$name" ;;
      esac
    done
  } > "$work/spinel_wk_$kind/openspec/changes/spinel-bump-four/design.md"
done
expect "spinel pin: a design judging every workaround at the pin passes the workarounds group" 0 '^ok   spinel pin: workarounds$' sh -c 'cd "$1" && sh "$2" workarounds' _ "$work/spinel_wk_ok" "$here/spinel_pin_test.sh"
expect "spinel pin: a workaround with no line fails the workarounds group" 1 '^fail: .* judges no workaround named: HandleKey$' sh -c 'cd "$1" && sh "$2" workarounds' _ "$work/spinel_wk_missing" "$here/spinel_pin_test.sh"
expect "spinel pin: a judgment that names no pin fails the workarounds group" 1 '^fail: the judgment of LineSplice does not name the pin 26bc71e3$' sh -c 'cd "$1" && sh "$2" workarounds' _ "$work/spinel_wk_nopin" "$here/spinel_pin_test.sh"
expect "spinel pin: a judgment that names no probe fails the workarounds group" 1 '^fail: the judgment of LineSplice names no probe$' sh -c 'cd "$1" && sh "$2" workarounds' _ "$work/spinel_wk_noprobe" "$here/spinel_pin_test.sh"

# The closed-notes group: a question a recheck closed keeps the bullet form
# of the root-cause note and says it is still closed at the new pin.
mkdir -p "$work/spinel_cn_ok/docs" "$work/spinel_cn_old/docs"
for kind in ok old; do
  for q in 'what makes PluginLink unreferenced' 'why buffers desugar takes 3.7 s' 'whether the runner links and passes'; do
    if [ "$kind" = ok ]; then
      printf -- '- Closed at 22c7b3d3: %s: still closed at 26bc71e3, measured.\n' "$q"
    else
      printf -- '- Closed at 22c7b3d3, still closed at 26bc71e3: %s: measured.\n' "$q"
    fi
  done > "$work/spinel_cn_$kind/docs/spinel-notes.md"
done
sed -i 's/why buffers desugar takes 3.7 s/why buffer desugar takes 3.7 s/' "$work/spinel_cn_ok/docs/spinel-notes.md" "$work/spinel_cn_old/docs/spinel-notes.md"
expect "spinel pin: closed notes in the bullet form that say they are still closed pass the closed-notes group" 0 '^ok   spinel pin: closed-notes$' sh -c 'cd "$1" && sh "$2" closed-notes' _ "$work/spinel_cn_ok" "$here/spinel_pin_test.sh"
expect "spinel pin: a closed note that names the pin before its question fails the closed-notes group" 1 '^fail: the closed note with .what makes PluginLink unreferenced. does not read: - Closed at SHA: the question: what was measured$' sh -c 'cd "$1" && sh "$2" closed-notes' _ "$work/spinel_cn_old" "$here/spinel_pin_test.sh"

# The when-const group: Mode.visual_kind is a case on the constants again, the
# note of the pitfall is a fact, and the backlog entry keeps the versioned
# entries alone.
expect "spinel pin: a directory without Mode fails the when-const group" 1 '^fail: carat/domain/mode[.]rb holds no Mode[.]visual_kind$' sh -c 'cd "$1" && sh "$2" when-const' _ "$work/spinel_pin" "$here/spinel_pin_test.sh"
mkdir -p "$work/spinel_wc_ok/carat/domain" "$work/spinel_wc_chain/carat/domain" "$work/spinel_wc_ok/docs/backlog/docs" "$work/spinel_wc_chain/docs/backlog/docs"
for kind in ok chain; do
  if [ "$kind" = ok ]; then
    printf '      #: (Symbol) -> Symbol\n      def self.visual_kind(mode)\n        case mode\n        when VISUAL then :charwise\n        when VISUAL_LINE then :linewise\n        when VISUAL_BLOCK then :blockwise\n        else :none\n        end\n      end\n' > "$work/spinel_wc_$kind/carat/domain/mode.rb"
    printf -- '- Gone at 26bc71e3: a `when CONST` whose bare name another scope defines read the wrong constant; `Mode.visual_kind` is a `case` again.\n' > "$work/spinel_wc_$kind/docs/spinel-notes.md"
    printf '## Spinel f34005bf miscompiles versioned entries\n\n- Where: carat/plugin_api.rb\n' > "$work/spinel_wc_$kind/docs/backlog/docs/spinel-notes.md.md"
  else
    printf '      # than a case: Spinel f34005bf folds `when VISUAL` to false\n      def self.visual_kind(mode)\n        return :charwise if mode == VISUAL\n        :none\n      end\n' > "$work/spinel_wc_$kind/carat/domain/mode.rb"
    printf -- '- Gone at 26bc71e3: a `when CONST` whose bare name another scope defines; the removal which rewrites this note.\n' > "$work/spinel_wc_$kind/docs/spinel-notes.md"
    printf '## Spinel f34005bf miscompiles versioned entries and case constants\n\n- Where: carat/domain/mode.rb (`visual_kind`)\n' > "$work/spinel_wc_$kind/docs/backlog/docs/spinel-notes.md.md"
  fi
done
expect "spinel pin: a case form, its fact note, and the entry of the versioned entries pass the when-const group" 0 '^ok   spinel pin: when-const$' sh -c 'cd "$1" && sh "$2" when-const' _ "$work/spinel_wc_ok" "$here/spinel_pin_test.sh"
expect "spinel pin: a visual_kind that still compares with == fails the when-const group" 1 '^fail: Mode[.]visual_kind of carat/domain/mode[.]rb still compares with ==, the workaround of the pitfall gone at 26bc71e3$' sh -c 'cd "$1" && sh "$2" when-const' _ "$work/spinel_wc_chain" "$here/spinel_pin_test.sh"
expect "spinel pin: a note that still says the removal rewrites it fails the when-const group" 1 '^fail: the note of the when CONST pitfall still says the removal will rewrite it$' sh -c 'cd "$1" && sh "$2" when-const' _ "$work/spinel_wc_chain" "$here/spinel_pin_test.sh"
expect "spinel pin: an entry that still names the case constants fails the when-const group" 1 '^fail: docs/backlog/docs/spinel-notes[.]md[.]md has no entry titled: Spinel f34005bf miscompiles versioned entries$' sh -c 'cd "$1" && sh "$2" when-const' _ "$work/spinel_wc_chain" "$here/spinel_pin_test.sh"

# The gate group: the design of the change records, under ## The gate, the
# analysis budget, the metrics comparison, and the seconds of every verify
# step at one commit, and a verdict; SPINEL_REF may leave the old pin only
# when the verdict says the gate holds.
expect "spinel pin: a directory without the generator fails the generator group" 1 '^fail: tools/spinel/gen_respond_to_tables[.]rb is missing$' sh -c 'cd "$1" && sh "$2" generator' _ "$work/spinel_pin" "$here/spinel_pin_test.sh"
expect "spinel pin: a directory without the change's design fails the gate group" 1 '^fail: no design[.]md for the change spinel-bump-four$' sh -c 'cd "$1" && sh "$2" gate' _ "$work/spinel_pin" "$here/spinel_pin_test.sh"
gate_commit=0123456789abcdef0123456789abcdef01234567
gate_design() {
  # gate_design DIR BUILD_SECONDS VERDICT: a Makefile pinning the old Spinel
  # and a design whose gate lines name one commit, the build taking BUILD_SECONDS
  mkdir -p "$1/openspec/changes/spinel-bump-four"
  printf 'spinel-rev:\n\t@echo 22c7b3d31bb98d5a77fa637f91d336e591135688\n' > "$1/Makefile"
  {
    printf '# Design\n\n## The gate\n\n'
    printf -- '- analysis-budget at %s: passed, every root within 1 re-narrowing rounds, ratio 3.99\n' "$gate_commit"
    printf -- '- metrics-compare at %s: passed, no allocation or analysis-round regression\n' "$gate_commit"
    for step in docs-lint dev-build test-build test-run bench-budget metrics tools-test gates generators-check; do
      printf -- '- verify %s at %s: 60 s\n' "$step" "$gate_commit"
    done
    printf -- '- verify build at %s: %s s\n' "$gate_commit" "$2"
    printf -- '- Verdict: %s\n' "$3"
  } > "$1/openspec/changes/spinel-bump-four/design.md"
}
mkdir -p "$work/spinel_gate_ok" "$work/spinel_gate_slow" "$work/spinel_gate_failed" "$work/spinel_gate_bare"
gate_design "$work/spinel_gate_ok" 80 "the gate holds at $gate_commit"
expect "spinel pin: a design recording the gate that holds passes the gate group" 0 '^ok   spinel pin: gate$' sh -c 'cd "$1" && sh "$2" gate' _ "$work/spinel_gate_ok" "$here/spinel_pin_test.sh"
gate_design "$work/spinel_gate_slow" 700 "the gate holds at $gate_commit"
expect "spinel pin: a verify step over 600 s fails the gate group" 1 '^fail: verify build took 700 s, over the 600 s of the gate$' sh -c 'cd "$1" && sh "$2" gate' _ "$work/spinel_gate_slow" "$here/spinel_pin_test.sh"
gate_design "$work/spinel_gate_failed" 80 "the gate fails at $gate_commit"
expect "spinel pin: a failed gate with no entry in docs/deferred.md fails the gate group" 1 '^fail: the gate failed and docs/deferred.md holds no entry that says: the gate of spinel-bump-four failed$' sh -c 'cd "$1" && sh "$2" gate' _ "$work/spinel_gate_failed" "$here/spinel_pin_test.sh"
mkdir -p "$work/spinel_gate_moved"
gate_design "$work/spinel_gate_moved" 80 "the gate fails at $gate_commit"
printf 'spinel-rev:\n\t@echo 0123456789abcdef0123456789abcdef01234567\n' > "$work/spinel_gate_moved/Makefile"
expect "spinel pin: a failed gate with SPINEL_REF moved off the old pin fails the gate group" 1 '^fail: the gate failed, so SPINEL_REF stays at 22c7b3d31bb98d5a77fa637f91d336e591135688, not 0123456789abcdef0123456789abcdef01234567$' sh -c 'cd "$1" && sh "$2" gate' _ "$work/spinel_gate_moved" "$here/spinel_pin_test.sh"
mkdir -p "$work/spinel_gate_bare/openspec/changes/spinel-bump-four"
printf '# Design\n\n## Decisions\n' > "$work/spinel_gate_bare/openspec/changes/spinel-bump-four/design.md"
expect "spinel pin: a design with no section ## The gate fails the gate group" 1 '^fail: .* holds no section ## The gate$' sh -c 'cd "$1" && sh "$2" gate' _ "$work/spinel_gate_bare" "$here/spinel_pin_test.sh"

# The program-job-slot group: the design records, under ## The slot of a
# ProgramJob and an AsyncTask, the pin, the slot or that the pin no longer
# widens it, and the lines the guard printed, each of a file and line the tree holds.
expect "spinel pin: a directory without the change's design fails the program-job-slot group" 1 '^fail: no design[.]md for the change spinel-bump-four$' sh -c 'cd "$1" && sh "$2" program-job-slot' _ "$work/spinel_pin" "$here/spinel_pin_test.sh"
expect "spinel pin: a design with no section of the slot fails the program-job-slot group" 1 '^fail: .* holds no section ## The slot of a ProgramJob and an AsyncTask$' sh -c 'cd "$1" && sh "$2" program-job-slot' _ "$work/spinel_gate_bare" "$here/spinel_pin_test.sh"
pjs_design() {
  # pjs_design DIR LINE: a tree of a 30 line file of the tasks and a design whose section holds the pin, LINE, and a Printed line at the line 26 of it
  mkdir -p "$1/openspec/changes/spinel-bump-four" "$1/carat/domain"
  seq 1 30 > "$1/carat/domain/async_task.rb"
  {
    printf '# Design\n\n## The slot of a ProgramJob and an AsyncTask\n\n'
    printf -- '- Pin: 26bc71e318914867f966ed1af0d9c94d7526c007\n'
    printf -- '%s\n' "$2"
    printf -- '- Printed: carat/domain/async_task.rb:26:7: warning: the return of apply widened to untyped\n'
  } > "$1/openspec/changes/spinel-bump-four/design.md"
}
mkdir -p "$work/spinel_pjs_ok" "$work/spinel_pjs_none" "$work/spinel_pjs_slot"
pjs_design "$work/spinel_pjs_ok" '- Not widened: at 26bc71e3 make widen-origins and make build print no two kinds meet line for a ProgramJob and an AsyncTask'
expect "spinel pin: a design saying the pin no longer widens the slot passes the program-job-slot group" 0 '^ok   spinel pin: program-job-slot$' sh -c 'cd "$1" && sh "$2" program-job-slot' _ "$work/spinel_pjs_ok" "$here/spinel_pin_test.sh"
pjs_design "$work/spinel_pjs_none" '- Note: nothing'
expect "spinel pin: a design with neither a Slot nor a Not widened line fails the program-job-slot group" 1 "^fail: .* has neither a line '- Slot:' nor a line '- Not widened:'$" sh -c 'cd "$1" && sh "$2" program-job-slot' _ "$work/spinel_pjs_none" "$here/spinel_pin_test.sh"
pjs_design "$work/spinel_pjs_slot" '- Slot: a ProgramJob and an AsyncTask meet, two kinds meet, in the parameter at carat/domain/async_task.rb:20'
sed -i 's/async_task.rb:26:7/async_task.rb:900:7/' "$work/spinel_pjs_slot/openspec/changes/spinel-bump-four/design.md"
expect "spinel pin: a Printed line naming a line the tree lacks fails the program-job-slot group" 1 '^fail: the Printed line names carat/domain/async_task[.]rb:900, which the tree does not hold$' sh -c 'cd "$1" && sh "$2" program-job-slot' _ "$work/spinel_pjs_slot" "$here/spinel_pin_test.sh"

# The newest group: the design names, under ## The pin, the one commit the
# delivery pins, found with git ls-remote, in full, and not an old pin.
expect "spinel pin: a directory without the change's design fails the newest group" 1 '^fail: no design[.]md for the change spinel-bump-four$' sh -c 'cd "$1" && sh "$2" newest' _ "$work/spinel_pin" "$here/spinel_pin_test.sh"
expect "spinel pin: a design with no section ## The pin fails the newest group" 1 '^fail: .* holds no section ## The pin$' sh -c 'cd "$1" && sh "$2" newest' _ "$work/spinel_gate_bare" "$here/spinel_pin_test.sh"
mkdir -p "$work/spinel_newest_ok" "$work/spinel_newest_old" "$work/spinel_newest_short" "$work/spinel_newest_prev"
for kind in ok old short prev; do
  mkdir -p "$work/spinel_newest_$kind/openspec/changes/spinel-bump-four"
  case $kind in
    ok) pinned=0123456789abcdef0123456789abcdef01234567 ;;
    old) pinned=5d4a28885c4a22bf633db91e758fa282afafa9c6 ;;
    short) pinned=0123456789ab ;;
    prev) pinned=22c7b3d31bb98d5a77fa637f91d336e591135688 ;;
  esac
  printf '# Design\n\n## The pin\n\n- Pinned: %s (2026-12-16, a merge), found with git ls-remote on the default branch\n' "$pinned" > "$work/spinel_newest_$kind/openspec/changes/spinel-bump-four/design.md"
done
expect "spinel pin: a design pinning a commit in full passes the newest group" 0 '^ok   spinel pin: newest$' sh -c 'cd "$1" && sh "$2" newest' _ "$work/spinel_newest_ok" "$here/spinel_pin_test.sh"
expect "spinel pin: a design pinning the commit of the earlier run fails the newest group" 1 '^fail: the design pins 5d4a28885c4a22bf633db91e758fa282afafa9c6, the commit of an earlier run or the old pin, not the newest$' sh -c 'cd "$1" && sh "$2" newest' _ "$work/spinel_newest_old" "$here/spinel_pin_test.sh"
expect "spinel pin: a design pinning the previous pin fails the newest group" 1 '^fail: the design pins 22c7b3d31bb98d5a77fa637f91d336e591135688, the commit of an earlier run or the old pin, not the newest$' sh -c 'cd "$1" && sh "$2" newest' _ "$work/spinel_newest_prev" "$here/spinel_pin_test.sh"
expect "spinel pin: a design naming the commit short fails the newest group" 1 "^fail: ## The pin has no line '- Pinned: COMMIT' with the commit in full$" sh -c 'cd "$1" && sh "$2" newest' _ "$work/spinel_newest_short" "$here/spinel_pin_test.sh"

# The alias-cc group: the design records, under ## The cc failures at the pin,
# the two failures of the C compiler the pin brings, with the lines that fail.
expect "spinel pin: a directory without the change's design fails the alias-cc group" 1 '^fail: no design[.]md for the change spinel-bump-four$' sh -c 'cd "$1" && sh "$2" alias-cc' _ "$work/spinel_pin" "$here/spinel_pin_test.sh"
expect "spinel pin: a design with no section ## The cc failures at the pin fails the alias-cc group" 1 '^fail: .* holds no section ## The cc failures at the pin$' sh -c 'cd "$1" && sh "$2" alias-cc' _ "$work/spinel_gate_bare" "$here/spinel_pin_test.sh"
mkdir -p "$work/spinel_cc_ok" "$work/spinel_cc_bare"
cc_pin=26bc71e318914867f966ed1af0d9c94d7526c007
for kind in ok bare; do
  mkdir -p "$work/spinel_cc_$kind/openspec/changes/spinel-bump-four"
  {
    printf '# Design\n\n## The cc failures at the pin\n\nAt %s:\n\n' "$cc_pin"
    if [ "$kind" = ok ]; then
      printf -- '- Walker: sp_Walker_initialize_entry assigns an sp_oint to an sp_int member, walker.rb:24\n'
      printf -- '- MessageHistory: sp_MessageHistory_initialize_entry1 assigns an sp_int to an sp_StrArray member, -Werror=int-conversion, message_history.rb:19\n'
    else
      printf -- '- Walker: sp_Walker_initialize_entry, walker.rb:24\n'
    fi
  } > "$work/spinel_cc_$kind/openspec/changes/spinel-bump-four/design.md"
done
sed -i "s/$cc_pin/0123456789abcdef0123456789abcdef01234567/" "$work/spinel_cc_bare/openspec/changes/spinel-bump-four/design.md"
printf 'spinel-rev:\n\t@echo %s\n' "$cc_pin" > "$work/spinel_cc_ok/Makefile"
expect "spinel pin: a design recording both cc failures passes the alias-cc group" 0 '^ok   spinel pin: alias-cc$' sh -c 'cd "$1" && sh "$2" alias-cc' _ "$work/spinel_cc_ok" "$here/spinel_pin_test.sh"
expect "spinel pin: a design without the MessageHistory line fails the alias-cc group" 1 "^fail: ## The cc failures at the pin has no line '- MessageHistory: ...' naming sp_MessageHistory_initialize_entry1$" sh -c 'cd "$1" && sh "$2" alias-cc' _ "$work/spinel_cc_bare" "$here/spinel_pin_test.sh"
expect "spinel pin: a design that does not name the pin fails the alias-cc group" 1 '^fail: ## The cc failures at the pin does not name the pin 26bc71e318914867f966ed1af0d9c94d7526c007 in full$' sh -c 'cd "$1" && sh "$2" alias-cc' _ "$work/spinel_cc_bare" "$here/spinel_pin_test.sh"

# The facts group: the notes say each dated fact was rechecked at the new pin
# with a probe, the FIFO note holds what changed, and the design records what
# each probe printed.
mkdir -p "$work/spinel_facts_ok/docs" "$work/spinel_facts_stale/docs" "$work/spinel_facts_nodesign/docs"
for kind in ok stale nodesign; do
  mkdir -p "$work/spinel_facts_$kind/openspec/changes/spinel-bump-four"
  {
    printf -- '- `open3` compiles, its bundled `tmpdir` package warns. Rechecked at 26bc71e3: a probe printed the warning.\n'
    printf -- '- `Symbol#to_s` allocates. Rechecked at 26bc71e3: a probe printed false.\n'
    printf -- '- `String#inspect` and `#dump` escape. Rechecked at 26bc71e3: a probe printed the escape.\n'
    printf -- '- A `Process.wait` of a child inside a `Fiber` answers. Rechecked at 26bc71e3: a probe printed 3.\n'
    printf -- '- `private_constant` compiled and is enforced. Rechecked at 26bc71e3: a probe raised NameError.\n'
    if [ "$kind" = stale ]; then
      printf -- '- `File.file?` answers true for a FIFO. A File.open of a FIFO waits whatever `O_NONBLOCK` asked. A `File::Stat` holds its path, not the answer. Rechecked at 26bc71e3: a probe printed it.\n'
    else
      printf -- '- `File.file?` answers true for a FIFO. A File.open with `O_NONBLOCK` answers at once; File#stat is the fstat of the descriptor. Rechecked at 26bc71e3: a probe printed it.\n'
    fi
    printf -- '- Only UTF-8 and binary encodings exist. capitalize raises. Rechecked at 26bc71e3: a probe raised.\n'
    printf -- '- Sockets compile and run nonblocking at the pin. Rechecked at 26bc71e3: the probe passes.\n'
    printf -- '- Threads run in parallel with no global lock. Rechecked at 26bc71e3: a probe of Ractor.new raised NameError.\n'
    printf -- '- Spinel drops a method whose name nothing in the program holds. Rechecked at 26bc71e3: a probe printed no warning.\n'
  } > "$work/spinel_facts_$kind/docs/spinel-notes.md"
done
for kind in ok stale; do
  {
    printf '# Design\n\n## The dated facts at the pin\n\n- Pinned: %s\n' "$cc_pin"
    for label in open3 Symbol#to_s String#inspect Process.wait private_constant 'File.file?' encodings sockets threads dropped-methods; do
      printf -- '- %s: a probe printed its answer.\n' "$label"
    done
  } > "$work/spinel_facts_$kind/openspec/changes/spinel-bump-four/design.md"
done
printf '# Design\n\n## Other\n' > "$work/spinel_facts_nodesign/openspec/changes/spinel-bump-four/design.md"
cp "$work/spinel_facts_ok/docs/spinel-notes.md" "$work/spinel_facts_nodesign/docs/spinel-notes.md"
expect "spinel pin: notes rechecked at the pin and a design with each probe pass the facts group" 0 '^ok   spinel pin: facts$' sh -c 'cd "$1" && sh "$2" facts' _ "$work/spinel_facts_ok" "$here/spinel_pin_test.sh"
expect "spinel pin: a FIFO note that still says File.open waits whatever O_NONBLOCK asked fails the facts group" 1 '^fail: the FIFO note still says File.open of a FIFO waits whatever O_NONBLOCK asked$' sh -c 'cd "$1" && sh "$2" facts' _ "$work/spinel_facts_stale" "$here/spinel_pin_test.sh"
expect "spinel pin: a FIFO note that still says a File::Stat holds its path fails the facts group" 1 '^fail: the FIFO note still says a File::Stat holds its path, not the answer$' sh -c 'cd "$1" && sh "$2" facts' _ "$work/spinel_facts_stale" "$here/spinel_pin_test.sh"
expect "spinel pin: a design with no section of the dated facts fails the facts group" 1 '^fail: .* holds no section ## The dated facts at the pin$' sh -c 'cd "$1" && sh "$2" facts' _ "$work/spinel_facts_nodesign" "$here/spinel_pin_test.sh"

# The open-notes group: each open note says it was rechecked, gone, or closed
# at the new pin, and the design records the verdict of each with its probe.
mkdir -p "$work/spinel_open_ok/docs" "$work/spinel_open_nodesign/docs" "$work/spinel_open_unmeasured/docs"
for kind in ok nodesign unmeasured; do
  mkdir -p "$work/spinel_open_$kind/openspec/changes/spinel-bump-four"
  {
    printf -- '- Open: `line[i, 1]` is slow. Rechecked at 26bc71e3: a probe took 10 ms.\n'
    printf -- '- Open: values destructured lose types. Rechecked at 26bc71e3: a probe kept them.\n'
    printf -- '- Open: some string returns answer the argument. Rechecked at 26bc71e3: a probe answered right.\n'
    printf -- '- Open: an empty array literal comes back empty. Rechecked at 26bc71e3: a probe kept 2 of 2.\n'
    printf -- '- Open: the runtime releases free slab chunks. Rechecked at 26bc71e3: lib/sp_slab.c still does.\n'
    printf -- '- Open: a method a later file may still redefine gets an entry. Rechecked at 26bc71e3: a probe answered.\n'
    printf -- '- Open: a `when CONST` whose bare name is folded. Rechecked at 26bc71e3: a probe printed none.\n'
    printf -- '- A nullable local keeps its nullable type. Gone at 26bc71e3: a probe printed no warning; spinel-workarounds removes Position.sure.\n'
    printf -- '- Open: what makes PluginLink unreferenced. Closed at 26bc71e3: the runner compiled in 103 s.\n'
    if [ "$kind" = unmeasured ]; then
      printf -- '- Open: the refusal at comparable.rb:134 seen only in traced runs. Closed at 26bc71e3.\n'
    else
      printf -- '- Open: the refusal at comparable.rb:134 seen only in -c traced probes. Rechecked at 26bc71e3: a probe gave no refusal.\n'
    fi
    printf -- "- Closed at 26bc71e3: why buffer's desugar takes 3.7 s with the domain only: measured 0.3 s.\n"
    printf -- '- Closed at 26bc71e3: whether the runner links and passes: it compiled and ran 420 of 420.\n'
  } > "$work/spinel_open_$kind/docs/spinel-notes.md"
done
for kind in ok unmeasured; do
  {
    printf '# Design\n\n## The open notes at the pin\n\n- Pinned: %s\n' "$cc_pin"
    for label in nullable-local line-slice destructured string-returns empty-array slab versioned-entries when-const plugin-link comparable desugar runner-links; do
      printf -- '- %s: still open, a probe printed its answer.\n' "$label"
    done
  } > "$work/spinel_open_$kind/openspec/changes/spinel-bump-four/design.md"
done
printf '# Design\n\n## Other\n' > "$work/spinel_open_nodesign/openspec/changes/spinel-bump-four/design.md"
expect "spinel pin: notes each rechecked, gone, or closed at the pin pass the open-notes group" 0 '^ok   spinel pin: open-notes$' sh -c 'cd "$1" && sh "$2" open-notes' _ "$work/spinel_open_ok" "$here/spinel_pin_test.sh"
expect "spinel pin: a closed note that says nothing measured fails the open-notes group" 1 "^fail: the closed note with 'the refusal at comparable.rb:134' does not say what was measured\$" sh -c 'cd "$1" && sh "$2" open-notes' _ "$work/spinel_open_unmeasured" "$here/spinel_pin_test.sh"
expect "spinel pin: a design with no section of the open notes fails the open-notes group" 1 '^fail: .* holds no section ## The open notes at the pin$' sh -c 'cd "$1" && sh "$2" open-notes' _ "$work/spinel_open_nodesign" "$here/spinel_pin_test.sh"
# A row of a table of figures whose first cell is the old pin stands, and a
# line of text that cites the old pin beside a row still fails.
mkdir -p "$work/spinel_cites_row/docs" "$work/spinel_cites_text/docs"
printf -- '| 22c7b3d3 | before | one test | cold | 41 |\n- The pin is 26bc71e3, not 22c7b3d3.\n' > "$work/spinel_cites_row/docs/spinel-notes.md"
printf -- '| 22c7b3d3 | before | one test | cold | 41 |\n- The figures at 22c7b3d3 are the pin.\n' > "$work/spinel_cites_text/docs/spinel-notes.md"
expect "spinel pin: a table row of figures at the old pin passes the pin-cites group" 0 '^ok   spinel pin: pin-cites$' sh -c 'cd "$1" && sh "$2" pin-cites' _ "$work/spinel_cites_row" "$here/spinel_pin_test.sh"
expect "spinel pin: a line of text citing the old pin beside a table row fails the pin-cites group" 1 '^fail: docs/spinel-notes[.]md:2 cites 22c7b3d3 with no 26bc71e3$' sh -c 'cd "$1" && sh "$2" pin-cites' _ "$work/spinel_cites_text" "$here/spinel_pin_test.sh"

# The concurrency group: the architecture names the pin in each section, and
# the design records the source of Spinel each fact was confirmed against.
mkdir -p "$work/spinel_conc_ok/docs" "$work/spinel_conc_nosec/docs" "$work/spinel_conc_nosource/docs"
for kind in ok nosec nosource; do
  mkdir -p "$work/spinel_conc_$kind/openspec/changes/spinel-bump-four"
  {
    printf '## Principles\n\nRactor has no runtime at 26bc71e3, threads and queues carry the servers.\n\n'
    printf '## Spinel rules\n\n- lint-checked: no Ractor, no runtime at 26bc71e3.\n- review: threads, checked at 26bc71e3, no global lock, M:N, work stealing, preemption.\n\n'
    printf '## Concurrency\n\nM:N at 26bc71e3, true parallelism, sleep and blocking IO park, Fiber.scheduler, Ractor has no runtime.\n\n'
    printf '## Decisions\n\nAt 26bc71e3 Ractor has no runtime, Fiber.scheduler is always nil, M:N.\n'
  } > "$work/spinel_conc_$kind/docs/architecture.md"
done
{
  printf '# Design\n\n## The concurrency facts at the pin\n\n- Pinned: %s\n' "$cc_pin"
  for label in ractor fiber-scheduler threads scheduler-aware-io; do
    printf -- '- %s: read in docs/limitations.md of the checkout.\n' "$label"
  done
} > "$work/spinel_conc_ok/openspec/changes/spinel-bump-four/design.md"
printf '# Design\n\n## Other\n' > "$work/spinel_conc_nosec/openspec/changes/spinel-bump-four/design.md"
{
  printf '# Design\n\n## The concurrency facts at the pin\n\n- Pinned: %s\n' "$cc_pin"
  for label in ractor fiber-scheduler threads scheduler-aware-io; do
    printf -- '- %s: believed.\n' "$label"
  done
} > "$work/spinel_conc_nosource/openspec/changes/spinel-bump-four/design.md"
expect "spinel pin: an architecture at the pin and a design naming each source pass the concurrency group" 0 '^ok   spinel pin: concurrency$' sh -c 'cd "$1" && sh "$2" concurrency' _ "$work/spinel_conc_ok" "$here/spinel_pin_test.sh"
expect "spinel pin: a design with no section of the concurrency facts fails the concurrency group" 1 '^fail: .* holds no section ## The concurrency facts at the pin$' sh -c 'cd "$1" && sh "$2" concurrency' _ "$work/spinel_conc_nosec" "$here/spinel_pin_test.sh"
expect "spinel pin: a concurrency fact with no source fails the concurrency group" 1 "^fail: the line '- ractor: ...' names no source of Spinel it was confirmed against\$" sh -c 'cd "$1" && sh "$2" concurrency' _ "$work/spinel_conc_nosource" "$here/spinel_pin_test.sh"

# The upstream-pin group: each upstream entry of the deferred list gives its
# ratio at the new pin inside its band, its figures at the new pin in seconds,
# and for S1 to S5 each site as the line the pin holds, then the older lines.
# UPSTREAM_DEFERRED names the fixture list.
mkdir -p "$work/spinel_uppin"
for kind in ok noband nofigures badsite; do
  {
    for code in U1 U2 S1 S2 S3 S4 S5; do
      printf '## An entry (%s)\n\n' "$code"
      if [ "$kind" = noband ] && [ "$code" = U2 ]; then
        printf -- '- Probe: group upstream-regression of tools/spinel_pin_test.sh, ratio 3.0 at 26bc71e3 (band 0.5 to 2.0)\n'
      else
        printf -- '- Probe: group upstream-x of tools/spinel_pin_test.sh, ratio 1.2 at 26bc71e3 (band 0.5 to 2.0)\n'
      fi
      if [ "$kind" = nofigures ] && [ "$code" = U1 ]; then
        printf -- '- Figures at 22c7b3d3: the analysis took 3 s.\n'
      else
        printf -- '- Figures at 26bc71e3: the analysis took 1.2 s against 1.0 s.\n'
      fi
      case $code in
        S*)
          if [ "$kind" = badsite ] && [ "$code" = S3 ]; then
            printf -- '- Site: src/call_plan.c:9395 at 22c7b3d3 holds `int f() {`, at 3f2edb3f src/call_plan.c:8780: the test\n'
          else
            printf -- '- Site: src/call_plan.c:9395 at 26bc71e3 holds `int f() {`, at 22c7b3d3 src/call_plan.c:7683, at 3f2edb3f src/call_plan.c:8780: the test that a boxed call builds\n'
          fi ;;
      esac
      printf '\n'
    done
  } > "$work/spinel_uppin/$kind.md"
done
expect "spinel pin: entries measured at the new pin pass the upstream-pin group" 0 '^ok   spinel pin: upstream-pin$' env UPSTREAM_DEFERRED="$work/spinel_uppin/ok.md" sh "$here/spinel_pin_test.sh" upstream-pin
expect "spinel pin: a ratio outside its band fails the upstream-pin group" 1 '^fail: the entry [(]U2[)] gives the ratio 3.0 outside its band 0.5 to 2.0$' env UPSTREAM_DEFERRED="$work/spinel_uppin/noband.md" sh "$here/spinel_pin_test.sh" upstream-pin
expect "spinel pin: an entry with no figures at the new pin fails the upstream-pin group" 1 '^fail: the entry [(]U1[)] has no Figures at 26bc71e3 bullet$' env UPSTREAM_DEFERRED="$work/spinel_uppin/nofigures.md" sh "$here/spinel_pin_test.sh" upstream-pin
expect "spinel pin: a site that names no line of the new pin fails the upstream-pin group" 1 '^fail: a Site bullet of the entry [(]S3[)] does not read: ' env UPSTREAM_DEFERRED="$work/spinel_uppin/badsite.md" sh "$here/spinel_pin_test.sh" upstream-pin
expect "spinel pin: a list with no entry fails the upstream-pin group" 1 '^fail: .* holds no entry whose heading ends in [(]U1[)]$' env UPSTREAM_DEFERRED="$work/spinel_pin/none.md" sh "$here/spinel_pin_test.sh" upstream-pin
expect "spinel pin: the deferred list's upstream entries are measured at the new pin" 0 '^ok   spinel pin: upstream-pin$' sh -c 'cd "$1" && sh tools/spinel_pin_test.sh upstream-pin' _ "$here/.."

# The poly-slice group: the design records, under ## The two-argument slices at
# the pin, that no receiver is left to type at the pin, or each one typed.
expect "spinel pin: a directory without the change's design fails the poly-slice group" 1 '^fail: no design[.]md for the change spinel-bump-four$' sh -c 'cd "$1" && sh "$2" poly-slice' _ "$work/spinel_pin" "$here/spinel_pin_test.sh"
expect "spinel pin: a design with no section ## The two-argument slices at the pin fails the poly-slice group" 1 '^fail: .* holds no section ## The two-argument slices at the pin$' sh -c 'cd "$1" && sh "$2" poly-slice' _ "$work/spinel_gate_bare" "$here/spinel_pin_test.sh"
mkdir -p "$work/spinel_slice_ok" "$work/spinel_slice_nopin" "$work/spinel_slice_novote"
for kind in ok nopin novote; do
  mkdir -p "$work/spinel_slice_$kind/openspec/changes/spinel-bump-four"
  {
    printf '# Design\n\n## The two-argument slices at the pin\n\n'
    if [ "$kind" = nopin ]; then
      printf -- '- At 0123456789abcdef0123456789abcdef01234567 the shards compile.\n- Verdict: none is left\n'
    elif [ "$kind" = novote ]; then
      printf -- '- At %s the shards compile.\n' "$cc_pin"
    else
      printf -- '- At %s the shards compile.\n- Verdict: none is left, the alias was the only way in\n' "$cc_pin"
    fi
  } > "$work/spinel_slice_$kind/openspec/changes/spinel-bump-four/design.md"
done
expect "spinel pin: a design saying none is left passes the poly-slice group" 0 '^ok   spinel pin: poly-slice$' sh -c 'cd "$1" && sh "$2" poly-slice' _ "$work/spinel_slice_ok" "$here/spinel_pin_test.sh"
expect "spinel pin: a design that does not name the pin fails the poly-slice group" 1 '^fail: ## The two-argument slices at the pin does not name the pin 26bc71e318914867f966ed1af0d9c94d7526c007 in full$' sh -c 'cd "$1" && sh "$2" poly-slice' _ "$work/spinel_slice_nopin" "$here/spinel_pin_test.sh"
expect "spinel pin: a design with no verdict and no typed receiver fails the poly-slice group" 1 "^fail: ## The two-argument slices at the pin has no line '- Verdict: none is left' or '- Typed: FILE:LINE ...'$" sh -c 'cd "$1" && sh "$2" poly-slice' _ "$work/spinel_slice_novote" "$here/spinel_pin_test.sh"

# The support-probes group: the design records, under ## Support probes at the
# pin, the pin in full and a line for each support the request names, with its
# verdict, its probe, and what it printed.
expect "spinel pin: a directory without the change's design fails the support-probes group" 1 '^fail: no design[.]md for the change spinel-bump-four$' sh -c 'cd "$1" && sh "$2" support-probes' _ "$work/spinel_pin" "$here/spinel_pin_test.sh"
expect "spinel pin: a design with no section ## Support probes at the pin fails the support-probes group" 1 '^fail: .* holds no section ## Support probes at the pin$' sh -c 'cd "$1" && sh "$2" support-probes' _ "$work/spinel_gate_bare" "$here/spinel_pin_test.sh"
mkdir -p "$work/spinel_support_ok" "$work/spinel_support_noprobe" "$work/spinel_support_missing" "$work/spinel_support_nocommit"
for kind in ok noprobe missing nocommit; do
  mkdir -p "$work/spinel_support_$kind/openspec/changes/spinel-bump-four"
  {
    printf '# Design\n\n## Support probes at the pin\n\nPinned at %s.\n\n' "$cc_pin"
    printf 'Compared with 22c7b3d3.\n\n'
    for name in 'Array#|' 'Array#&' 'Array#-' 'Array#join' 'Array#flatten!' 'Array#compact' 'Array#transpose' 'String#gsub with a hash' 'Kernel#sprintf' 'Integer.sqrt' 'const_defined?' 'Array#chunk' 'Array#slice_before' 'Array#slice_after' 'Process.waitall' 'Module#const_get with a path' 'Struct with Comparable' '--embed-file'; do
      case $kind:$name in
        missing:'Integer.sqrt') continue ;;
        noprobe:'Array#join') printf -- '- `%s`: confirmed, it printed 1.\n' "$name" ;;
        nocommit:'Process.waitall') printf -- '- `%s`: confirmed. The probe printed 1.\n' "$name" ;;
        *) printf -- '- `%s`: confirmed, brought by 90078c103c. The probe printed 1.\n' "$name" ;;
      esac
    done
  } > "$work/spinel_support_$kind/openspec/changes/spinel-bump-four/design.md"
done
expect "spinel pin: a design confirming each support with its probe passes the support-probes group" 0 '^ok   spinel pin: support-probes$' sh -c 'cd "$1" && sh "$2" support-probes' _ "$work/spinel_support_ok" "$here/spinel_pin_test.sh"
expect "spinel pin: a support with no probe fails the support-probes group" 1 '^fail: the line of Array#join names no probe$' sh -c 'cd "$1" && sh "$2" support-probes' _ "$work/spinel_support_noprobe" "$here/spinel_pin_test.sh"
expect "spinel pin: a support with no line fails the support-probes group" 1 '^fail: ## Support probes at the pin has no line for the support: Integer.sqrt$' sh -c 'cd "$1" && sh "$2" support-probes' _ "$work/spinel_support_missing" "$here/spinel_pin_test.sh"
expect "spinel pin: a landed support naming no Spinel commit fails the support-probes group" 1 '^fail: the line of Process.waitall names no Spinel commit that brought it$' sh -c 'cd "$1" && sh "$2" support-probes' _ "$work/spinel_support_nocommit" "$here/spinel_pin_test.sh"

# The adopt-places group: the design records, under ## Adoption judgments at the
# pin, a line for each place and each support with its verdict and its reason,
# and the one place it adopts holds the supported form.
expect "spinel pin: a directory without the change's design fails the adopt-places group" 1 '^fail: no design[.]md for the change spinel-bump-four$' sh -c 'cd "$1" && sh "$2" adopt-places' _ "$work/spinel_pin" "$here/spinel_pin_test.sh"
expect "spinel pin: a design with no section ## Adoption judgments at the pin fails the adopt-places group" 1 '^fail: .* holds no section ## Adoption judgments at the pin$' sh -c 'cd "$1" && sh "$2" adopt-places' _ "$work/spinel_gate_bare" "$here/spinel_pin_test.sh"
mkdir -p "$work/spinel_adopt_ok" "$work/spinel_adopt_loop" "$work/spinel_adopt_noreason" "$work/spinel_adopt_none"
for kind in ok loop noreason none; do
  mkdir -p "$work/spinel_adopt_$kind/openspec/changes/spinel-bump-four" "$work/spinel_adopt_$kind/carat/domain"
  {
    printf '# Design\n\n## Adoption judgments at the pin\n\nPinned at %s.\n\n' "$cc_pin"
    for name in 'BufferList#restore_recent' 'BufferWords' 'JsonRpcLanguageGateway' 'ListTree' 'Explorer::Tree#visible' 'VimPattern.escape' 'Json#write_escape' 'FileUri.uri_of' 'LinePainter#hex_digit' 'Keymap#group_key' 'GlobalCommand#listed' 'PrintCommandHandler' 'flatten!' 'Integer.sqrt' 'const_defined?' 'Array#chunk' 'Array#slice_before' 'Process.waitall' 'Module#const_get with a path' 'Struct with Comparable' '--embed-file'; do
      case $kind:$name in
        none:'Keymap#group_key') printf -- '- `%s`: left, because it keeps behavior.\n' "$name" ;;
        noreason:'ListTree') printf -- '- `%s`: left.\n' "$name" ;;
        *:'Keymap#group_key') printf -- '- `%s`: adopted at 22c7b3d3, kept, because join says it in one line.\n' "$name" ;;
        *) printf -- '- `%s`: left, because the loop stops early.\n' "$name" ;;
      esac
    done
  } > "$work/spinel_adopt_$kind/openspec/changes/spinel-bump-four/design.md"
  if [ "$kind" = loop ]; then
    printf '      def group_key(codes)\n        text = +""\n        text << " " if i > 0\n      end\n' > "$work/spinel_adopt_$kind/carat/domain/keymap.rb"
  else
    printf '      def group_key(codes)\n        codes.join(" ")\n      end\n' > "$work/spinel_adopt_$kind/carat/domain/keymap.rb"
  fi
done
expect "spinel pin: a design adopting the join of group_key, and the code that joins, pass the adopt-places group" 0 '^ok   spinel pin: adopt-places$' sh -c 'cd "$1" && sh "$2" adopt-places' _ "$work/spinel_adopt_ok" "$here/spinel_pin_test.sh"
expect "spinel pin: a keymap that still joins by hand fails the adopt-places group" 1 '^fail: carat/domain/keymap[.]rb still joins the codes of a group key by hand: use codes.join$' sh -c 'cd "$1" && sh "$2" adopt-places' _ "$work/spinel_adopt_loop" "$here/spinel_pin_test.sh"
expect "spinel pin: a place with no reason fails the adopt-places group" 1 '^fail: the line of ListTree gives no reason [(]because ...[)]$' sh -c 'cd "$1" && sh "$2" adopt-places' _ "$work/spinel_adopt_noreason" "$here/spinel_pin_test.sh"
mkdir -p "$work/spinel_adopt_notes/docs" "$work/spinel_adopt_notes/test"
cp -R "$work/spinel_adopt_ok/." "$work/spinel_adopt_notes/"
printf -- '- No `eval`, or `const_get` with a runtime name.\n' > "$work/spinel_adopt_notes/docs/spinel-notes.md"
printf '    ["const_get", "runtime constant lookup is not compiled by Spinel"],\n' > "$work/spinel_adopt_notes/test/lint.rb"
expect "spinel pin: a note listing const_get with a runtime name as unsupported fails the adopt-places group" 1 '^fail: docs/spinel-notes[.]md still lists const_get with a runtime name as unsupported' sh -c 'cd "$1" && sh "$2" adopt-places' _ "$work/spinel_adopt_notes" "$here/spinel_pin_test.sh"
expect "spinel pin: a lint message calling the runtime constant lookup not compiled fails the adopt-places group" 1 '^fail: test/lint[.]rb still says a runtime constant lookup is not compiled by Spinel$' sh -c 'cd "$1" && sh "$2" adopt-places' _ "$work/spinel_adopt_notes" "$here/spinel_pin_test.sh"
expect "spinel pin: a design adopting no place fails the adopt-places group" 1 '^fail: ## Adoption judgments at the pin adopts no place' sh -c 'cd "$1" && sh "$2" adopt-places' _ "$work/spinel_adopt_none" "$here/spinel_pin_test.sh"

# The timing group: the compile-time note gives the new pin's seconds beside
# the old pin's, measured in the same tree.
mkdir -p "$work/spinel_timing_ok/docs" "$work/spinel_timing_bare/docs"
printf -- '- Spinel 2440954d1 is a regression. At 22c7b3d3, make test-build took 100 s and make diagnose took 273 s. At 26bc71e3, make test-build took 94 s against 100 s at 22c7b3d3, and make diagnose took 270 s against 273 s at 22c7b3d3.\n' > "$work/spinel_timing_ok/docs/spinel-notes.md"
printf -- '- Spinel 2440954d1 is a regression. At 22c7b3d3, make test-build took 100 s and make diagnose took 273 s. At 26bc71e3, make test-build took 94 s and make diagnose took 270 s.\n' > "$work/spinel_timing_bare/docs/spinel-notes.md"
expect "spinel pin: a note with each figure against the old pin's passes the timing group" 0 '^ok   spinel pin: timing$' sh -c 'cd "$1" && sh "$2" timing' _ "$work/spinel_timing_ok" "$here/spinel_pin_test.sh"
expect "spinel pin: a note with no figure against the old pin's fails the timing group" 1 '^fail: the compile-time note gives no figure against the old pin.s: make test-build took N s against N s at 22c7b3d3 ' sh -c 'cd "$1" && sh "$2" timing' _ "$work/spinel_timing_bare" "$here/spinel_pin_test.sh"

# The baseline group: the design records, under ## The build-time baseline, a row
# of the table for the test and the runner, cold and warm, at each pin.
expect "spinel pin: a directory without the change's design fails the baseline group" 1 '^fail: no design[.]md for the change spinel-bump-four$' sh -c 'cd "$1" && sh "$2" baseline' _ "$work/spinel_pin" "$here/spinel_pin_test.sh"
expect "spinel pin: a design with no section ## The build-time baseline fails the baseline group" 1 '^fail: .* holds no section ## The build-time baseline$' sh -c 'cd "$1" && sh "$2" baseline' _ "$work/spinel_gate_bare" "$here/spinel_pin_test.sh"
mkdir -p "$work/spinel_base_ok" "$work/spinel_base_missing" "$work/spinel_base_blank"
for kind in ok missing blank; do
  mkdir -p "$work/spinel_base_$kind/openspec/changes/spinel-bump-four"
  {
    printf '# Design\n\n## The build-time baseline\n\n'
    printf '| pin | compile | cache | wall s | frontend | an_* | analysis | an_cls_facts | an_fixpoint | codegen_program | cc_compile | C bytes | widened | peak MB |\n| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |\n'
    for pin in 22c7b3d3 26bc71e3; do
      for compile in test runner; do
        for cache in cold warm; do
          [ "$kind" = missing ] && [ "$pin" = 26bc71e3 ] && [ "$compile" = runner ] && [ "$cache" = warm ] && continue
          if [ "$kind" = blank ] && [ "$pin" = 22c7b3d3 ] && [ "$compile" = test ] && [ "$cache" = cold ]; then
            printf '| %s | %s | %s | 9 | 1 | 2 | 3 | 4 | 5 | 6 | ? | 1000 | 2 | 300 |\n' "$pin" "$compile" "$cache"
          else
            printf '| %s | %s | %s | 9 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 1000 | 2 | 300 |\n' "$pin" "$compile" "$cache"
          fi
        done
      done
    done
  } > "$work/spinel_base_$kind/openspec/changes/spinel-bump-four/design.md"
done
expect "spinel pin: a design with the eight rows passes the baseline group" 0 '^ok   spinel pin: baseline$' sh -c 'cd "$1" && sh "$2" baseline' _ "$work/spinel_base_ok" "$here/spinel_pin_test.sh"
expect "spinel pin: a design with no warm row of the runner at the new pin fails the baseline group" 1 '^fail: ## The build-time baseline has no row of 26bc71e3, runner, warm$' sh -c 'cd "$1" && sh "$2" baseline' _ "$work/spinel_base_missing" "$here/spinel_pin_test.sh"
expect "spinel pin: a row holding a question mark fails the baseline group" 1 '^fail: the row of 22c7b3d3, test, cold holds a figure that is no number$' sh -c 'cd "$1" && sh "$2" baseline' _ "$work/spinel_base_blank" "$here/spinel_pin_test.sh"

# The escape-rows group: the rows of tools/escape_budget.txt are the figures the
# design records at the pin.
expect "spinel pin: a directory without the change's design fails the escape-rows group" 1 '^fail: no design[.]md for the change spinel-bump-four$' sh -c 'cd "$1" && sh "$2" escape-rows' _ "$work/spinel_pin" "$here/spinel_pin_test.sh"
expect "spinel pin: a design with no section ## The escape rows at the pin fails the escape-rows group" 1 '^fail: .* holds no section ## The escape rows at the pin$' sh -c 'cd "$1" && sh "$2" escape-rows' _ "$work/spinel_gate_bare" "$here/spinel_pin_test.sh"
mkdir -p "$work/spinel_rows_ok" "$work/spinel_rows_high"
for kind in ok high; do
  mkdir -p "$work/spinel_rows_$kind/openspec/changes/spinel-bump-four" "$work/spinel_rows_$kind/tools"
  {
    printf '# Design\n\n## The pin\n\n- Pinned: %s (a merge), found with git ls-remote\n\n## The escape rows at the pin\n\nAt %s:\n\n' "$cc_pin" "$cc_pin"
    printf -- '- bin/carat.rb never-bound 2\n- test/runner/shard_1.rb untraced-whole 94\n'
  } > "$work/spinel_rows_$kind/openspec/changes/spinel-bump-four/design.md"
  printf '# the rows\nbin/carat.rb never-bound 2\ntest/runner/shard_1.rb untraced-whole 94\n' > "$work/spinel_rows_$kind/tools/escape_budget.txt"
done
printf '# the rows\nbin/carat.rb never-bound 2\ntest/runner/shard_1.rb untraced-whole 95\n' > "$work/spinel_rows_high/tools/escape_budget.txt"
expect "spinel pin: rows equal to the recorded figures pass the escape-rows group" 0 '^ok   spinel pin: escape-rows$' sh -c 'cd "$1" && sh "$2" escape-rows' _ "$work/spinel_rows_ok" "$here/spinel_pin_test.sh"
mkdir -p "$work/spinel_rows_nopin/openspec/changes/spinel-bump-four" "$work/spinel_rows_nopin/tools"
sed 's/^- Pinned: [0-9a-f]* /- Pinned: 0123456789abcdef0123456789abcdef01234567 /' "$work/spinel_rows_ok/openspec/changes/spinel-bump-four/design.md" > "$work/spinel_rows_nopin/openspec/changes/spinel-bump-four/design.md"
cp "$work/spinel_rows_ok/tools/escape_budget.txt" "$work/spinel_rows_nopin/tools/escape_budget.txt"
expect "spinel pin: rows recorded at another commit than the design's pin fail the escape-rows group" 1 '^fail: ## The escape rows at the pin does not name the pin 0123456789abcdef0123456789abcdef01234567 in full$' sh -c 'cd "$1" && sh "$2" escape-rows' _ "$work/spinel_rows_nopin" "$here/spinel_pin_test.sh"
expect "spinel pin: a row above the recorded figure fails the escape-rows group" 1 "^fail: tools/escape_budget.txt holds 'test/runner/shard_1.rb untraced-whole 95', which ## The escape rows at the pin does not record$" sh -c 'cd "$1" && sh "$2" escape-rows' _ "$work/spinel_rows_high" "$here/spinel_pin_test.sh"

# The recorded-pins group: the figures tests of the typing changes check their
# designs' figures at the pin they were measured at, not at the Makefile's.
mkdir -p "$work/spinel_rec_ok/tools" "$work/spinel_rec_reads/tools" "$work/spinel_rec_bare/tools"
for kind in ok reads bare; do
  for name in adapters domain helpers plugins strict tests use_cases; do
    case $kind in
      ok) printf '  pin=d6d4a5f0\n' ;;
      reads) printf "  pin=\$(sed -n 's/^SPINEL_REF *?*= *\\(........\\).*/\\1/p' Makefile)\n  pin=d6d4a5f0\n" ;;
      bare) printf '  echo no pin here\n' ;;
    esac > "$work/spinel_rec_$kind/tools/rbs_${name}_test.sh"
  done
done
expect "spinel pin: figures tests that name the recorded pin pass the recorded-pins group" 0 '^ok   spinel pin: recorded-pins$' sh -c 'cd "$1" && sh "$2" recorded-pins' _ "$work/spinel_rec_ok" "$here/spinel_pin_test.sh"
expect "spinel pin: a figures test that reads the Makefile's pin fails the recorded-pins group" 1 '^fail: tools/rbs_adapters_test[.]sh reads the pin of the figures it checks from the Makefile: a bump moves it, and the figures the design records stay at d6d4a5f0$' sh -c 'cd "$1" && sh "$2" recorded-pins' _ "$work/spinel_rec_reads" "$here/spinel_pin_test.sh"
expect "spinel pin: a figures test that names no pin fails the recorded-pins group" 1 '^fail: tools/rbs_use_cases_test[.]sh does not name the pin d6d4a5f0 of the figures it checks$' sh -c 'cd "$1" && sh "$2" recorded-pins' _ "$work/spinel_rec_bare" "$here/spinel_pin_test.sh"
expect "spinel pin: a missing figures test fails the recorded-pins group" 1 '^fail: tools/rbs_helpers_test[.]sh does not exist$' sh -c 'cd "$1" && sh "$2" recorded-pins' _ "$work/spinel_pin" "$here/spinel_pin_test.sh"
# The live-pin group: the figures tests read the Makefile's pin in the row that says so.
expect "spinel pin: the figures tests measure the pin of the Makefile in their pin row" 0 '^ok   spinel pin: live-pin$' sh -c 'cd "$1" && sh tools/spinel_pin_test.sh live-pin' _ "$here/.."
expect "spinel pin: a missing figures test fails the live-pin group" 1 '^fail: tools/rbs_adapters_test[.]sh does not exist$' sh -c 'cd "$1" && sh "$2" live-pin' _ "$work/spinel_pin" "$here/spinel_pin_test.sh"

# The architecture-and-map sprint's test (tools/architecture_map_test.sh): an
# unknown group is refused, and each group runs on trees it builds itself.
expect "architecture map: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/architecture_map_test.sh" nope
expect "architecture map: the refs group passes" 0 "^ok   architecture map: refs$" sh "$here/architecture_map_test.sh" refs
expect "architecture map: the stages group passes" 0 "^ok   architecture map: stages$" sh "$here/architecture_map_test.sh" stages
expect "architecture map: the moved group passes" 0 "^ok   architecture map: moved$" sh "$here/architecture_map_test.sh" moved
expect "architecture map: the rules group passes" 0 "^ok   architecture map: rules$" sh "$here/architecture_map_test.sh" rules
expect "architecture map: the tree-refs group passes" 0 "^ok   architecture map: tree-refs$" sh "$here/architecture_map_test.sh" tree-refs
expect "architecture map: the new-groups group passes" 0 "^ok   architecture map: new-groups$" sh "$here/architecture_map_test.sh" new-groups
expect "architecture map: the new-uses group passes" 0 "^ok   architecture map: new-uses$" sh "$here/architecture_map_test.sh" new-uses
expect "architecture map: the generator-text group passes" 0 "^ok   architecture map: generator-text$" sh "$here/architecture_map_test.sh" generator-text
expect "architecture map: the conventions group passes" 0 "^ok   architecture map: conventions$" sh "$here/architecture_map_test.sh" conventions
expect "architecture map: the concurrency-tags group passes" 0 "^ok   architecture map: concurrency-tags$" sh "$here/architecture_map_test.sh" concurrency-tags
expect "architecture map: the refs-fence group passes" 0 "^ok   architecture map: refs-fence$" sh "$here/architecture_map_test.sh" refs-fence
expect "architecture map: the change-notes group passes" 0 "^ok   architecture map: change-notes$" sh "$here/architecture_map_test.sh" change-notes
expect "architecture map: the cruby-scope group passes" 0 "^ok   architecture map: cruby-scope$" sh "$here/architecture_map_test.sh" cruby-scope
expect "architecture map: the queue-groups group passes" 0 "^ok   architecture map: queue-groups$" sh "$here/architecture_map_test.sh" queue-groups
expect "architecture map: the thread-kinds group passes" 0 "^ok   architecture map: thread-kinds$" sh "$here/architecture_map_test.sh" thread-kinds
expect "architecture map: the deferred-tests group passes" 0 "^ok   architecture map: deferred-tests$" sh "$here/architecture_map_test.sh" deferred-tests
expect "architecture map: the guard-group group passes" 0 "^ok   architecture map: guard-group$" sh "$here/architecture_map_test.sh" guard-group

# The build-time baseline (tools/build_baseline.sh and its test,
# tools/build_baseline_test.sh): an unknown group is refused, and each group
# runs on a stub toolchain and trees it builds itself.
expect "build baseline: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/build_baseline_test.sh" nope
expect "build baseline: the rows group passes" 0 "^ok   build baseline: rows$" sh "$here/build_baseline_test.sh" rows
expect "build baseline: the compiles group passes" 0 "^ok   build baseline: compiles$" sh "$here/build_baseline_test.sh" compiles
expect "build baseline: the target group passes" 0 "^ok   build baseline: target$" sh -c 'cd "$1" && sh tools/build_baseline_test.sh target' _ "$here/.."
expect "build baseline: the design group passes" 0 "^ok   build baseline: design$" sh -c 'cd "$1" && sh tools/build_baseline_test.sh design' _ "$here/.."
expect "build baseline: the refusals group passes" 0 "^ok   build baseline: refusals$" sh "$here/build_baseline_test.sh" refusals
expect "build baseline: the bare-dirs group passes" 0 "^ok   build baseline: bare-dirs$" sh "$here/build_baseline_test.sh" bare-dirs
expect "build baseline: the outside-dirs group passes" 0 "^ok   build baseline: outside-dirs$" sh -c 'cd "$1" && sh tools/build_baseline_test.sh outside-dirs' _ "$here/.."
expect "build baseline: the symlink-dirs group passes" 0 "^ok   build baseline: symlink-dirs$" sh -c 'cd "$1" && sh tools/build_baseline_test.sh symlink-dirs' _ "$here/.."
expect "build baseline: the symlink-edit group passes" 0 "^ok   build baseline: symlink-edit$" sh -c 'cd "$1" && sh tools/build_baseline_test.sh symlink-edit' _ "$here/.."
expect "build baseline: the edit-left-out group passes" 0 "^ok   build baseline: edit-left-out$" sh -c 'cd "$1" && sh tools/build_baseline_test.sh edit-left-out' _ "$here/.."
expect "build baseline: the space-tree group passes" 0 "^ok   build baseline: space-tree$" sh -c 'cd "$1" && sh tools/build_baseline_test.sh space-tree' _ "$here/.."

# The build-repeats test (tools/build_repeats_test.sh): an unknown group is
# refused, and each group runs on a stub toolchain or reads the files it names.
expect "build repeats: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/build_repeats_test.sh" nope
expect "build repeats: the unresolved-dev group passes" 0 "^ok   build repeats: unresolved-dev$" sh "$here/build_repeats_test.sh" unresolved-dev
expect "build repeats: the unresolved-others group passes" 0 "^ok   build repeats: unresolved-others$" sh "$here/build_repeats_test.sh" unresolved-others
expect "build repeats: the stages group passes" 0 "^ok   build repeats: stages$" sh "$here/build_repeats_test.sh" stages
expect "build repeats: the workflow-stages group passes" 0 "^ok   build repeats: workflow-stages$" sh "$here/build_repeats_test.sh" workflow-stages
expect "build repeats: the diagnose-docs group passes" 0 "^ok   build repeats: diagnose-docs$" sh "$here/build_repeats_test.sh" diagnose-docs
expect "build repeats: the tests-order group passes" 0 "^ok   build repeats: tests-order$" sh "$here/build_repeats_test.sh" tests-order
expect "build repeats: the tests-four group passes" 0 "^ok   build repeats: tests-four$" sh "$here/build_repeats_test.sh" tests-four
expect "build repeats: the tests-docs group passes" 0 "^ok   build repeats: tests-docs$" sh "$here/build_repeats_test.sh" tests-docs
expect "build repeats: the ci-jobs group passes" 0 "^ok   build repeats: ci-jobs$" sh "$here/build_repeats_test.sh" ci-jobs
expect "build repeats: the ci-job-setup group passes" 0 "^ok   build repeats: ci-job-setup$" sh "$here/build_repeats_test.sh" ci-job-setup
expect "build repeats: the ci-docs group passes" 0 "^ok   build repeats: ci-docs$" sh "$here/build_repeats_test.sh" ci-docs
expect "build repeats: the budget-ratio group passes" 0 "^ok   build repeats: budget-ratio$" sh "$here/build_repeats_test.sh" budget-ratio
expect "build repeats: the budget-bounds group passes" 0 "^ok   build repeats: budget-bounds$" sh "$here/build_repeats_test.sh" budget-bounds
expect "build repeats: the metrics-fields group passes" 0 "^ok   build repeats: metrics-fields$" sh "$here/build_repeats_test.sh" metrics-fields
expect "build repeats: the baseline-analysis group passes" 0 "^ok   build repeats: baseline-analysis$" sh "$here/build_repeats_test.sh" baseline-analysis
expect "build repeats: the budget-memory group passes" 0 "^ok   build repeats: budget-memory$" sh "$here/build_repeats_test.sh" budget-memory
expect "build repeats: the budget-figures group passes" 0 "^ok   build repeats: budget-figures$" sh "$here/build_repeats_test.sh" budget-figures
expect "build repeats: the review-test-files-dir group passes" 0 "^ok   build repeats: review-test-files-dir$" sh "$here/build_repeats_test.sh" review-test-files-dir
expect "build repeats: the review-ratio-repeat group passes" 0 "^ok   build repeats: review-ratio-repeat$" sh "$here/build_repeats_test.sh" review-ratio-repeat
expect "build repeats: the review-repeat-strict group passes" 0 "^ok   build repeats: review-repeat-strict$" sh "$here/build_repeats_test.sh" review-repeat-strict
expect "build repeats: the review-ratio-comment group passes" 0 "^ok   build repeats: review-ratio-comment$" sh "$here/build_repeats_test.sh" review-ratio-comment
expect "build repeats: the review-generators-ratio group passes" 0 "^ok   build repeats: review-generators-ratio$" sh "$here/build_repeats_test.sh" review-generators-ratio
expect "build repeats: the review-tools-rows group passes" 0 "^ok   build repeats: review-tools-rows$" sh "$here/build_repeats_test.sh" review-tools-rows
expect "build repeats: the verify-retired group passes" 0 "^ok   build repeats: verify-retired$" sh "$here/build_repeats_test.sh" verify-retired

# The widening origins (tools/widen_origins.sh and its test,
# tools/widen_origins_test.sh): an unknown group is refused, and the count
# group runs on a fixed output and a stub toolchain.
expect "widen origins: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/widen_origins_test.sh" nope
expect "widen origins: the count group passes" 0 "^ok   widen origins: count$" sh "$here/widen_origins_test.sh" count
expect "widen origins: the target group passes" 0 "^ok   widen origins: target$" sh -c 'cd "$1" && sh tools/widen_origins_test.sh target' _ "$here/.."
expect "widen origins: the design group passes" 0 "^ok   widen origins: design$" sh -c 'cd "$1" && sh tools/widen_origins_test.sh design' _ "$here/.."
expect "widen origins: the queue group passes" 0 "^ok   widen origins: queue$" sh -c 'cd "$1" && sh tools/widen_origins_test.sh queue' _ "$here/.."

# The strict RBS of every compile (tools/rbs_strict_test.sh): the groups that
# need no compile of the real toolchain; the ones that do (runner-once,
# header, probes) are run by name, the probes by make tools-test itself.
expect "rbs strict: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/rbs_strict_test.sh" nope
expect "rbs strict: the guard group passes" 0 "^ok   rbs strict: guard$" sh -c 'cd "$1" && sh tools/rbs_strict_test.sh guard' _ "$here/.."
expect "rbs strict: the once group passes" 0 "^ok   rbs strict: once$" sh -c 'cd "$1" && sh tools/rbs_strict_test.sh once' _ "$here/.."
expect "rbs strict: the measures group passes" 0 "^ok   rbs strict: measures$" sh -c 'cd "$1" && sh tools/rbs_strict_test.sh measures' _ "$here/.."
expect "rbs strict: the wired group passes" 0 "^ok   rbs strict: wired$" sh -c 'cd "$1" && sh tools/rbs_strict_test.sh wired' _ "$here/.."
expect "rbs strict: the docs-rule group passes" 0 "^ok   rbs strict: docs-rule$" sh -c 'cd "$1" && sh tools/rbs_strict_test.sh docs-rule' _ "$here/.."
expect "rbs strict: the deferred group passes" 0 "^ok   rbs strict: deferred$" sh -c 'cd "$1" && sh tools/rbs_strict_test.sh deferred' _ "$here/.."
expect "rbs strict: the tighten group passes" 0 "^ok   rbs strict: tighten$" sh -c 'cd "$1" && sh tools/rbs_strict_test.sh tighten' _ "$here/.."
expect "rbs strict: the figures group passes" 0 "^ok   rbs strict: figures$" sh -c 'cd "$1" && sh tools/rbs_strict_test.sh figures' _ "$here/.."
expect "rbs strict: the anchor group passes" 0 "^ok   rbs strict: anchor$" sh -c 'cd "$1" && sh tools/rbs_strict_test.sh anchor' _ "$here/.."
expect "rbs strict: the ignore group passes" 0 "^ok   rbs strict: ignore$" sh -c 'cd "$1" && sh tools/rbs_strict_test.sh ignore' _ "$here/.."
expect "rbs strict: the strict-var group passes" 0 "^ok   rbs strict: strict-var$" sh -c 'cd "$1" && sh tools/rbs_strict_test.sh strict-var' _ "$here/.."
expect "rbs strict: the profile group passes" 0 "^ok   rbs strict: profile$" sh -c 'cd "$1" && sh tools/rbs_strict_test.sh profile' _ "$here/.."
expect "rbs strict: the no-spinel group passes" 0 "^ok   rbs strict: no-spinel$" sh -c 'cd "$1" && sh tools/rbs_strict_test.sh no-spinel' _ "$here/.."
expect "rbs strict: the once-report group passes" 0 "^ok   rbs strict: once-report$" sh -c 'cd "$1" && sh tools/rbs_strict_test.sh once-report' _ "$here/.."
expect "rbs strict: the deferred-where group passes" 0 "^ok   rbs strict: deferred-where$" sh -c 'cd "$1" && sh tools/rbs_strict_test.sh deferred-where' _ "$here/.."
expect "rbs strict: the design-groups group passes" 0 "^ok   rbs strict: design-groups$" sh -c 'cd "$1" && sh tools/rbs_strict_test.sh design-groups' _ "$here/.."
expect "rbs strict: the classify-note group passes" 0 "^ok   rbs strict: classify-note$" sh -c 'cd "$1" && sh tools/rbs_strict_test.sh classify-note' _ "$here/.."
expect "rbs strict: the notes-scope group passes" 0 "^ok   rbs strict: notes-scope$" sh -c 'cd "$1" && sh tools/rbs_strict_test.sh notes-scope' _ "$here/.."
expect "rbs strict: the notes-wherever group passes" 0 "^ok   rbs strict: notes-wherever$" sh -c 'cd "$1" && sh tools/rbs_strict_test.sh notes-wherever' _ "$here/.."

# What the review of compile-root-cause found (tools/compile_review_test.sh):
# an unknown group is refused, and each group passes.
expect "compile review: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/compile_review_test.sh" nope
expect "compile review: the header group passes" 0 "^ok   compile review: header$" sh -c 'cd "$1" && sh tools/compile_review_test.sh header' _ "$here/.."
expect "compile review: the stubs group passes" 0 "^ok   compile review: stubs$" sh -c 'cd "$1" && sh tools/compile_review_test.sh stubs' _ "$here/.."
expect "compile review: the conventions group passes" 0 "^ok   compile review: conventions$" sh -c 'cd "$1" && sh tools/compile_review_test.sh conventions' _ "$here/.."
expect "compile review: the run-tests group passes" 0 "^ok   compile review: run-tests$" sh -c 'cd "$1" && sh tools/compile_review_test.sh run-tests' _ "$here/.."
expect "compile review: the tools-re group passes" 0 "^ok   compile review: tools-re$" sh -c 'cd "$1" && sh tools/compile_review_test.sh tools-re' _ "$here/.."
expect "compile review: the backlog group passes" 0 "^ok   compile review: backlog$" sh -c 'cd "$1" && sh tools/compile_review_test.sh backlog' _ "$here/.."
expect "compile review: the pr-title group passes" 0 "^ok   compile review: pr-title$" sh -c 'cd "$1" && sh tools/compile_review_test.sh pr-title' _ "$here/.."
expect "compile review: the ci-spinel-source group passes" 0 "^ok   compile review: ci-spinel-source$" sh -c 'cd "$1" && sh tools/compile_review_test.sh ci-spinel-source' _ "$here/.."
expect "compile review: the pr-title-third group passes" 0 "^ok   compile review: pr-title-third$" sh -c 'cd "$1" && sh tools/compile_review_test.sh pr-title-third' _ "$here/.."
expect "compile review: the pr-body group passes" 0 "^ok   compile review: pr-body$" sh -c 'cd "$1" && sh tools/compile_review_test.sh pr-body' _ "$here/.."

# The probes of the compile root cause (tools/compile_root_cause_test.sh): the
# groups that read the design and the notes run everywhere; the ones that
# compile a probe run when the toolchain is installed, as the rbs probes of
# make tools-test do, since a documentation-only change leaves it out.
expect "compile root cause: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/compile_root_cause_test.sh" nope
expect "compile root cause: the figures group passes" 0 "^ok   compile root cause: figures$" sh -c 'cd "$1" && sh tools/compile_root_cause_test.sh figures' _ "$here/.."
expect "compile root cause: the bisect group passes" 0 "^ok   compile root cause: bisect$" sh -c 'cd "$1" && sh tools/compile_root_cause_test.sh bisect' _ "$here/.."
expect "compile root cause: the wired group passes" 0 "^ok   compile root cause: wired$" sh -c 'cd "$1" && sh tools/compile_root_cause_test.sh wired' _ "$here/.."
expect "compile root cause: the note group passes" 0 "^ok   compile root cause: note$" sh -c 'cd "$1" && sh tools/compile_root_cause_test.sh note' _ "$here/.."
if command -v spinel > /dev/null 2>&1 && command -v spin > /dev/null 2>&1; then
  expect "compile root cause: the required probe passes" 0 "^ok   compile root cause: required$" sh -c 'cd "$1" && sh tools/compile_root_cause_test.sh required' _ "$here/.."
  expect "compile root cause: the rerun probe passes" 0 "^ok   compile root cause: rerun$" sh -c 'cd "$1" && sh tools/compile_root_cause_test.sh rerun' _ "$here/.."
fi

# The note on Spinel's class-flow solve (tools/cf_solve_notes_test.sh): it
# reads documents only, so every group runs everywhere.
expect "cf solve notes: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/cf_solve_notes_test.sh" nope
expect "cf solve notes: the note group passes" 0 "^ok   cf solve notes: note$" sh -c 'cd "$1" && sh tools/cf_solve_notes_test.sh note' _ "$here/.."
expect "cf solve notes: the ideas group passes" 0 "^ok   cf solve notes: ideas$" sh -c 'cd "$1" && sh tools/cf_solve_notes_test.sh ideas' _ "$here/.."
expect "cf solve notes: the links group passes" 0 "^ok   cf solve notes: links$" sh -c 'cd "$1" && sh tools/cf_solve_notes_test.sh links' _ "$here/.."
expect "cf solve notes: the wired group passes" 0 "^ok   cf solve notes: wired$" sh -c 'cd "$1" && sh tools/cf_solve_notes_test.sh wired' _ "$here/.."
expect "cf solve notes: the pointer group passes" 0 "^ok   cf solve notes: pointer$" sh -c 'cd "$1" && sh tools/cf_solve_notes_test.sh pointer' _ "$here/.."
expect "cf solve notes: the prtext group passes" 0 "^ok   cf solve notes: prtext$" sh -c 'cd "$1" && sh tools/cf_solve_notes_test.sh prtext' _ "$here/.."

# The dropped seeds of the fixpoint (tools/seed_reruns_test.sh): the groups
# that read the check, the design, and the sources run everywhere; the ones
# that compile a program run when the toolchain is installed.
expect "seed reruns: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/seed_reruns_test.sh" nope
expect "seed reruns: the guard group passes" 0 "^ok   seed reruns: guard$" sh -c 'cd "$1" && sh tools/seed_reruns_test.sh guard' _ "$here/.."
expect "seed reruns: the figures group passes" 0 "^ok   seed reruns: figures$" sh -c 'cd "$1" && sh tools/seed_reruns_test.sh figures' _ "$here/.."
expect "seed reruns: the library group passes" 0 "^ok   seed reruns: library$" sh -c 'cd "$1" && sh tools/seed_reruns_test.sh library' _ "$here/.."
printf 'spinel-timing: pass=an_settle_seed_boxes ms=1.0 calls=7 changed=3\n' > "$work/settled.timing"
printf 'spinel-timing: pass=an_settle_seed_boxes ms=1.0 calls=1 changed=0\n' > "$work/untouched.timing"
expect "seed reruns: the search names a root whose report settled a slot" 0 "settled.timing: an_settle_seed_boxes changed 3 slot" sh "$here/seed_reruns_test.sh" named "$work/untouched.timing" "$work/settled.timing"
expect "seed reruns: the search finds none in a report that settled nothing" 1 "^$" sh "$here/seed_reruns_test.sh" named "$work/untouched.timing"
if command -v spinel > /dev/null 2>&1 && command -v spin > /dev/null 2>&1; then
  expect "seed reruns: the host group passes" 0 "^ok   seed reruns: host$" sh -c 'cd "$1" && sh tools/seed_reruns_test.sh host' _ "$here/.."
fi

# The narrower loads (tools/narrow_loads_test.sh): an unknown group is refused,
# and the groups that compile a program run when the toolchain is installed.
expect "narrow loads: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/narrow_loads_test.sh" nope
expect "narrow loads: the budget group passes" 0 "^ok   narrow loads: budget$" sh -c 'cd "$1" && sh tools/narrow_loads_test.sh budget' _ "$here/.."
expect "narrow loads: the domain group passes" 0 "^ok   narrow loads: domain$" sh -c 'cd "$1" && sh tools/narrow_loads_test.sh domain' _ "$here/.."
expect "narrow loads: the scenario group passes" 0 "^ok   narrow loads: scenario$" sh -c 'cd "$1" && sh tools/narrow_loads_test.sh scenario' _ "$here/.."
expect "narrow loads: the rest group passes" 0 "^ok   narrow loads: rest$" sh -c 'cd "$1" && sh tools/narrow_loads_test.sh rest' _ "$here/.."
expect "load budget: every sampled program loads the files of its budget" 0 "^$" sh "$here/load_budget.sh" check
expect "load budget: an unknown command is refused" 2 "^usage: sh tools/load_budget.sh" sh "$here/load_budget.sh" nope

# The shards of the test runner (tools/runner_shards_test.sh): an unknown group
# is refused, and each group passes.
expect "runner shards: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/runner_shards_test.sh" nope
expect "runner shards: the decision group passes" 0 "^ok   runner shards: decision$" sh -c 'cd "$1" && sh tools/runner_shards_test.sh decision' _ "$here/.."
expect "runner shards: the coverage group passes" 0 "^ok   runner shards: coverage$" sh -c 'cd "$1" && sh tools/runner_shards_test.sh coverage' _ "$here/.."
expect "runner shards: the build group passes" 0 "^ok   runner shards: build$" sh -c 'cd "$1" && sh tools/runner_shards_test.sh build' _ "$here/.."
expect "runner shards: the generator group passes" 0 "^ok   runner shards: generator$" sh -c 'cd "$1" && sh tools/runner_shards_test.sh generator' _ "$here/.."
expect "runner shards: the docs group passes" 0 "^ok   runner shards: docs$" sh -c 'cd "$1" && sh tools/runner_shards_test.sh docs' _ "$here/.."
expect "runner shards: every test of the repository is in one shard" 0 "^shards: [0-9]+ tests in 4 shards, each in one$" sh "$here/shards.sh" check
expect "runner shards: an unknown command is refused" 2 "^usage: sh tools/shards.sh " sh "$here/shards.sh" nope

# The placement of the plugins (tools/plugins_out_test.sh): an unknown group is
# refused, and the decision group passes.
expect "plugins out: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/plugins_out_test.sh" nope
expect "plugins out: the decision group passes" 0 "^ok   plugins out: decision$" sh -c 'cd "$1" && sh tools/plugins_out_test.sh decision' _ "$here/.."

# The upstream probes of the pin test (tools/spinel_pin_test.sh, upstream-*):
# each runs the reduced probe of an entry of the deferred list when the
# toolchain is installed.

# The upstream requests (tools/upstream_requests_test.sh): an unknown group is
# refused, and the groups read the deferred list.
expect "upstream requests: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/upstream_requests_test.sh" nope
expect "upstream requests: the entries group passes" 0 "^ok   upstream requests: entries$" sh -c 'cd "$1" && sh tools/upstream_requests_test.sh entries' _ "$here/.."
expect "upstream requests: the probes group passes" 0 "^ok   upstream requests: probes$" sh -c 'cd "$1" && sh tools/upstream_requests_test.sh probes' _ "$here/.."
expect "upstream requests: the patches group passes" 0 "^ok   upstream requests: patches$" sh -c 'cd "$1" && sh tools/upstream_requests_test.sh patches' _ "$here/.."

# The constructs that balloon the analysis (tools/balloon_fixes_test.sh): an
# unknown group is refused, and the groups that compile a program run when
# the toolchain is installed.
expect "balloon fixes: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/balloon_fixes_test.sh" nope
expect "balloon fixes: the tighten group passes" 0 "^ok   balloon fixes: tighten$" sh -c 'cd "$1" && sh tools/balloon_fixes_test.sh tighten' _ "$here/.."
expect "balloon fixes: the figures group passes" 0 "^ok   balloon fixes: figures$" sh -c 'cd "$1" && sh tools/balloon_fixes_test.sh figures' _ "$here/.."

# The build parts left (tools/build_wiring_test.sh): an unknown group is
# refused, and each group passes; the groups run on a stub toolchain or read
# the files they name.
expect "build wiring: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/build_wiring_test.sh" nope
expect "build wiring: the measured group passes" 0 "^ok   build wiring: measured$" sh -c 'cd "$1" && sh tools/build_wiring_test.sh measured' _ "$here/.."
expect "build wiring: the fresh group passes" 0 "^ok   build wiring: fresh$" sh -c 'cd "$1" && sh tools/build_wiring_test.sh fresh' _ "$here/.."
expect "build wiring: the inputs group passes" 0 "^ok   build wiring: inputs$" sh -c 'cd "$1" && sh tools/build_wiring_test.sh inputs' _ "$here/.."
expect "build wiring: the subsets group passes" 0 "^ok   build wiring: subsets$" sh -c 'cd "$1" && sh tools/build_wiring_test.sh subsets' _ "$here/.."
expect "build wiring: the diagnose group passes" 0 "^ok   build wiring: diagnose$" sh -c 'cd "$1" && sh tools/build_wiring_test.sh diagnose' _ "$here/.."
expect "build wiring: the tdd group passes" 0 "^ok   build wiring: tdd$" sh -c 'cd "$1" && sh tools/build_wiring_test.sh tdd' _ "$here/.."

# The scoped guard of Spinel's checks (tools/rbs_guard_test.sh): an unknown
# group is refused, and each group passes.
expect "rbs guard: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/rbs_guard_test.sh" nope
expect "rbs guard: the widen group passes" 0 "^ok   rbs guard: widen$" sh -c 'cd "$1" && sh tools/rbs_guard_test.sh widen' _ "$here/.."
expect "rbs guard: the strict group passes" 0 "^ok   rbs guard: strict$" sh -c 'cd "$1" && sh tools/rbs_guard_test.sh strict' _ "$here/.."
expect "rbs guard: the targets group passes" 0 "^ok   rbs guard: targets$" sh -c 'cd "$1" && sh tools/rbs_guard_test.sh targets' _ "$here/.."
expect "rbs guard: the design group passes" 0 "^ok   rbs guard: design$" sh -c 'cd "$1" && sh tools/rbs_guard_test.sh design' _ "$here/.."
expect "rbs guard: the origin group passes" 0 "^ok   rbs guard: origin$" sh -c 'cd "$1" && sh tools/rbs_guard_test.sh origin' _ "$here/.."
expect "rbs guard: the unplaced group passes" 0 "^ok   rbs guard: unplaced$" sh -c 'cd "$1" && sh tools/rbs_guard_test.sh unplaced' _ "$here/.."
expect "rbs guard: the reasoned group passes" 0 "^ok   rbs guard: reasoned$" sh -c 'cd "$1" && sh tools/rbs_guard_test.sh reasoned' _ "$here/.."
expect "rbs guard: the reasoned-defaults group passes" 0 "^ok   rbs guard: reasoned-defaults$" sh -c 'cd "$1" && sh tools/rbs_guard_test.sh reasoned-defaults' _ "$here/.."
expect "rbs guard: the exported group passes" 0 "^ok   rbs guard: exported$" sh -c 'cd "$1" && sh tools/rbs_guard_test.sh exported' _ "$here/.."

# The escapes of the RBS (tools/rbs_escapes_test.sh): an unknown group is
# refused, and each group passes.
expect "rbs escapes: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/rbs_escapes_test.sh" nope
expect "rbs escapes: the classes group passes" 0 "^ok   rbs escapes: classes$" sh -c 'cd "$1" && sh tools/rbs_escapes_test.sh classes' _ "$here/.."
expect "rbs escapes: the table group passes" 0 "^ok   rbs escapes: table$" sh -c 'cd "$1" && sh tools/rbs_escapes_test.sh table' _ "$here/.."
expect "rbs escapes: the closed group passes" 0 "^ok   rbs escapes: closed$" sh -c 'cd "$1" && sh tools/rbs_escapes_test.sh closed' _ "$here/.."
expect "rbs escapes: the ratchet group passes" 0 "^ok   rbs escapes: ratchet$" sh -c 'cd "$1" && sh tools/rbs_escapes_test.sh ratchet' _ "$here/.."
expect "rbs escapes: the budget_env group passes" 0 "^ok   rbs escapes: budget_env$" sh -c 'cd "$1" && sh tools/rbs_escapes_test.sh budget_env' _ "$here/.."
expect "rbs escapes: the deferred group passes" 0 "^ok   rbs escapes: deferred$" sh -c 'cd "$1" && sh tools/rbs_escapes_test.sh deferred' _ "$here/.."
expect "rbs escapes: the generators group passes" 0 "^ok   rbs escapes: generators$" sh -c 'cd "$1" && sh tools/rbs_escapes_test.sh generators' _ "$here/.."
expect "rbs escapes: the wired group passes" 0 "^ok   rbs escapes: wired$" sh -c 'cd "$1" && sh tools/rbs_escapes_test.sh wired' _ "$here/.."
expect "rbs escapes: the archived group passes" 0 "^ok   rbs escapes: archived$" sh -c 'cd "$1" && sh tools/rbs_escapes_test.sh archived' _ "$here/.."
expect "rbs escapes: the marker_words group passes" 0 "^ok   rbs escapes: marker_words$" sh -c 'cd "$1" && sh tools/rbs_escapes_test.sh marker_words' _ "$here/.."
expect "rbs escapes: the docs group passes" 0 "^ok   rbs escapes: docs$" sh -c 'cd "$1" && sh tools/rbs_escapes_test.sh docs' _ "$here/.."
expect "rbs escapes: the bench_compile group passes" 0 "^ok   rbs escapes: bench_compile$" sh -c 'cd "$1" && sh tools/rbs_escapes_test.sh bench_compile' _ "$here/.."
expect "rbs escapes: the pr_text group passes" 0 "^ok   rbs escapes: pr_text$" sh -c 'cd "$1" && sh tools/rbs_escapes_test.sh pr_text' _ "$here/.."
expect "rbs escapes: the pr_review_count group passes" 0 "^ok   rbs escapes: pr_review_count$" sh -c 'cd "$1" && sh tools/rbs_escapes_test.sh pr_review_count' _ "$here/.."

# The typed test helpers (tools/rbs_helpers_test.sh): the groups that need no
# compile. The groups testing and doubles compile with the real toolchain,
# which this test does not have, and no stage runs them; the guard of every
# compile holds the same rule, since both scopes name the helpers, and the
# two groups are run by hand.
expect "rbs helpers: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/rbs_helpers_test.sh" nope
expect "rbs helpers: the scopes group passes" 0 "^ok   rbs helpers: scopes$" sh -c 'cd "$1" && sh tools/rbs_helpers_test.sh scopes' _ "$here/.."
expect "rbs helpers: the deferred group passes" 0 "^ok   rbs helpers: deferred$" sh -c 'cd "$1" && sh tools/rbs_helpers_test.sh deferred' _ "$here/.."
expect "rbs helpers: the figures group passes" 0 "^ok   rbs helpers: figures$" sh -c 'cd "$1" && sh tools/rbs_helpers_test.sh figures' _ "$here/.."
expect "rbs helpers: the shallow group passes" 0 "^ok   rbs helpers: shallow$" sh -c 'cd "$1" && sh tools/rbs_helpers_test.sh shallow' _ "$here/.."

# The typed plugin layer (tools/rbs_plugins_test.sh): the groups that need no
# compile. The groups that compile (git, explorer, containers, finder, tokens,
# layer) use the real toolchain, which this test does not have; the guard of
# every compile holds the same rule, since the widening scope names the layer,
# and they are run by hand.
expect "rbs plugins: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/rbs_plugins_test.sh" nope
expect "rbs plugins: the widen-scope group passes" 0 "^ok   rbs plugins: widen-scope$" sh -c 'cd "$1" && sh tools/rbs_plugins_test.sh widen-scope' _ "$here/.."
expect "rbs plugins: the strict-scope group passes" 0 "^ok   rbs plugins: strict-scope$" sh -c 'cd "$1" && sh tools/rbs_plugins_test.sh strict-scope' _ "$here/.."
expect "rbs plugins: the pitfall-cause group passes" 0 "^ok   rbs plugins: pitfall-cause$" sh -c 'cd "$1" && sh tools/rbs_plugins_test.sh pitfall-cause' _ "$here/.."
expect "rbs plugins: the pitfall-builtin group passes" 0 "^ok   rbs plugins: pitfall-builtin$" sh -c 'cd "$1" && sh tools/rbs_plugins_test.sh pitfall-builtin' _ "$here/.."
expect "rbs plugins: the untyped group passes" 0 "^ok   rbs plugins: untyped$" sh -c 'cd "$1" && sh tools/rbs_plugins_test.sh untyped' _ "$here/.."
expect "rbs plugins: the docs group passes" 0 "^ok   rbs plugins: docs$" sh -c 'cd "$1" && sh tools/rbs_plugins_test.sh docs' _ "$here/.."
expect "rbs plugins: the deferred group passes" 0 "^ok   rbs plugins: deferred$" sh -c 'cd "$1" && sh tools/rbs_plugins_test.sh deferred' _ "$here/.."
expect "rbs plugins: the figures group passes" 0 "^ok   rbs plugins: figures$" sh -c 'cd "$1" && sh tools/rbs_plugins_test.sh figures' _ "$here/.."
expect "rbs plugins: the wired group passes" 0 "^ok   rbs plugins: wired$" sh -c 'cd "$1" && sh tools/rbs_plugins_test.sh wired' _ "$here/.."
expect "rbs plugins: the shallow group passes" 0 "^ok   rbs plugins: shallow$" sh -c 'cd "$1" && sh tools/rbs_plugins_test.sh shallow' _ "$here/.."
expect "rbs plugins: the pr-text group passes" 0 "^ok   rbs plugins: pr-text$" sh -c 'cd "$1" && sh tools/rbs_plugins_test.sh pr-text' _ "$here/.."
expect "rbs plugins: the pr-findings group passes" 0 "^ok   rbs plugins: pr-findings$" sh -c 'cd "$1" && sh tools/rbs_plugins_test.sh pr-findings' _ "$here/.."
expect "rbs plugins: the notes-strict group passes" 0 "^ok   rbs plugins: notes-strict$" sh -c 'cd "$1" && sh tools/rbs_plugins_test.sh notes-strict' _ "$here/.."
expect "rbs plugins: the deferred-comma group passes" 0 "^ok   rbs plugins: deferred-comma$" sh -c 'cd "$1" && sh tools/rbs_plugins_test.sh deferred-comma' _ "$here/.."
expect "rbs plugins: the pr-groups group passes" 0 "^ok   rbs plugins: pr-groups$" sh -c 'cd "$1" && sh tools/rbs_plugins_test.sh pr-groups' _ "$here/.."
expect "rbs plugins: the archived group passes" 0 "^ok   rbs plugins: archived$" sh -c 'cd "$1" && sh tools/rbs_plugins_test.sh archived' _ "$here/.."

# The typed adapters and drivers (tools/rbs_adapters_test.sh): the groups that
# need no compile. The groups scopes, strict, and use-cases-strict compile
# with the real toolchain, which this test does not have, and no stage runs
# them; the guard of every compile holds the same rules, since the widening
# scope and the strict scope name the two directories, and the groups are run
# by hand.
expect "rbs adapters: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/rbs_adapters_test.sh" nope
expect "rbs adapters: the deferred group passes" 0 "^ok   rbs adapters: deferred$" sh -c 'cd "$1" && sh tools/rbs_adapters_test.sh deferred' _ "$here/.."
expect "rbs adapters: the figures group passes" 0 "^ok   rbs adapters: figures$" sh -c 'cd "$1" && sh tools/rbs_adapters_test.sh figures' _ "$here/.."
expect "rbs adapters: the strict-figures group passes" 0 "^ok   rbs adapters: strict-figures$" sh -c 'cd "$1" && sh tools/rbs_adapters_test.sh strict-figures' _ "$here/.."
expect "rbs adapters: the blank-ends group passes" 0 "^ok   rbs adapters: blank-ends$" sh -c 'cd "$1" && sh tools/rbs_adapters_test.sh blank-ends' _ "$here/.."
expect "rbs adapters: the wired-blank-ends group passes" 0 "^ok   rbs adapters: wired-blank-ends$" sh -c 'cd "$1" && sh tools/rbs_adapters_test.sh wired-blank-ends' _ "$here/.."
expect "rbs adapters: the wired-recorded group passes" 0 "^ok   rbs adapters: wired-recorded$" sh -c 'cd "$1" && sh tools/rbs_adapters_test.sh wired-recorded' _ "$here/.."
expect "rbs adapters: the blank-ends-comment group passes" 0 "^ok   rbs adapters: blank-ends-comment$" sh -c 'cd "$1" && sh tools/rbs_adapters_test.sh blank-ends-comment' _ "$here/.."
expect "rbs adapters: the map-order group passes" 0 "^ok   rbs adapters: map-order$" sh -c 'cd "$1" && sh tools/rbs_adapters_test.sh map-order' _ "$here/.."
expect "rbs adapters: the comment-block group passes" 0 "^ok   rbs adapters: comment-block$" sh -c 'cd "$1" && sh tools/rbs_adapters_test.sh comment-block' _ "$here/.."
expect "rbs adapters: the drain-queue group passes" 0 "^ok   rbs adapters: drain-queue$" sh -c 'cd "$1" && sh tools/rbs_adapters_test.sh drain-queue' _ "$here/.."
expect "rbs adapters: the publish-open group passes" 0 "^ok   rbs adapters: publish-open$" sh -c 'cd "$1" && sh tools/rbs_adapters_test.sh publish-open' _ "$here/.."
expect "rbs adapters: the wired-publish-open group passes" 0 "^ok   rbs adapters: wired-publish-open$" sh -c 'cd "$1" && sh tools/rbs_adapters_test.sh wired-publish-open' _ "$here/.."
expect "rbs adapters: the shallow-ancestry group passes" 0 "^ok   rbs adapters: shallow-ancestry$" sh -c 'cd "$1" && sh tools/rbs_adapters_test.sh shallow-ancestry' _ "$here/.."
expect "rbs adapters: the wired-shallow-ancestry group passes" 0 "^ok   rbs adapters: wired-shallow-ancestry$" sh -c 'cd "$1" && sh tools/rbs_adapters_test.sh wired-shallow-ancestry' _ "$here/.."
expect "rbs adapters: the pr-text group passes" 0 "^ok   rbs adapters: pr-text$" sh -c 'cd "$1" && sh tools/rbs_adapters_test.sh pr-text' _ "$here/.."
expect "rbs adapters: the wired-pr-text group passes" 0 "^ok   rbs adapters: wired-pr-text$" sh -c 'cd "$1" && sh tools/rbs_adapters_test.sh wired-pr-text' _ "$here/.."
expect "rbs adapters: the pr-rounds group passes" 0 "^ok   rbs adapters: pr-rounds$" sh -c 'cd "$1" && sh tools/rbs_adapters_test.sh pr-rounds' _ "$here/.."
expect "rbs adapters: the cases-comment group passes" 0 "^ok   rbs adapters: cases-comment$" sh -c 'cd "$1" && sh tools/rbs_adapters_test.sh cases-comment' _ "$here/.."

# What the review of rbs-foundations found (tools/rbs_review_test.sh).
expect "rbs review: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/rbs_review_test.sh" nope
expect "rbs review: the wired group passes" 0 "^ok   rbs review: wired$" sh -c 'cd "$1" && sh tools/rbs_review_test.sh wired' _ "$here/.."
expect "rbs review: the release group passes" 0 "^ok   rbs review: release$" sh -c 'cd "$1" && sh tools/rbs_review_test.sh release' _ "$here/.."
expect "rbs review: the copy-comment group passes" 0 "^ok   rbs review: copy-comment$" sh -c 'cd "$1" && sh tools/rbs_review_test.sh copy-comment' _ "$here/.."
expect "rbs review: the cat-comment group passes" 0 "^ok   rbs review: cat-comment$" sh -c 'cd "$1" && sh tools/rbs_review_test.sh cat-comment' _ "$here/.."
expect "rbs review: the baseline group passes" 0 "^ok   rbs review: baseline$" sh -c 'cd "$1" && sh tools/rbs_review_test.sh baseline' _ "$here/.."
expect "rbs review: the gateway-pins group passes" 0 "^ok   rbs review: gateway-pins$" sh -c 'cd "$1" && sh tools/rbs_review_test.sh gateway-pins' _ "$here/.."
expect "rbs review: the guard-wrap group passes" 0 "^ok   rbs review: guard-wrap$" sh -c 'cd "$1" && sh tools/rbs_review_test.sh guard-wrap' _ "$here/.."
expect "rbs review: the notes-row group passes" 0 "^ok   rbs review: notes-row$" sh -c 'cd "$1" && sh tools/rbs_review_test.sh notes-row' _ "$here/.."
expect "rbs review: the wired-more group passes" 0 "^ok   rbs review: wired-more$" sh -c 'cd "$1" && sh tools/rbs_review_test.sh wired-more' _ "$here/.."
expect "rbs review: the baseline-wrap group passes" 0 "^ok   rbs review: baseline-wrap$" sh -c 'cd "$1" && sh tools/rbs_review_test.sh baseline-wrap' _ "$here/.."
expect "rbs review: the helpers-comment group passes" 0 "^ok   rbs review: helpers-comment$" sh -c 'cd "$1" && sh tools/rbs_review_test.sh helpers-comment' _ "$here/.."
expect "rbs review: the testing-wrap group passes" 0 "^ok   rbs review: testing-wrap$" sh -c 'cd "$1" && sh tools/rbs_review_test.sh testing-wrap' _ "$here/.."
expect "rbs review: the round-heads group passes" 0 "^ok   rbs review: round-heads$" sh -c 'cd "$1" && sh tools/rbs_review_test.sh round-heads' _ "$here/.."

# The RBS typing of the domain layer (tools/rbs_domain_test.sh): the groups
# that need no compile; the file groups are proved by make test-one.
expect "rbs domain: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/rbs_domain_test.sh" nope
expect "rbs domain: the before group passes" 0 "^ok   rbs domain: before$" sh -c 'cd "$1" && sh tools/rbs_domain_test.sh before' _ "$here/.."
expect "rbs domain: the guard-rule group passes" 0 "^ok   rbs domain: guard-rule$" sh -c 'cd "$1" && sh tools/rbs_domain_test.sh guard-rule' _ "$here/.."
expect "rbs domain: the after group passes" 0 "^ok   rbs domain: after$" sh -c 'cd "$1" && sh tools/rbs_domain_test.sh after' _ "$here/.."
expect "rbs domain: the deferred group passes" 0 "^ok   rbs domain: deferred$" sh -c 'cd "$1" && sh tools/rbs_domain_test.sh deferred' _ "$here/.."
expect "rbs domain: the docs group passes" 0 "^ok   rbs domain: docs$" sh -c 'cd "$1" && sh tools/rbs_domain_test.sh docs' _ "$here/.."
expect "rbs domain: the strict-design group passes" 0 "^ok   rbs domain: strict-design$" sh -c 'cd "$1" && sh tools/rbs_domain_test.sh strict-design' _ "$here/.."
expect "rbs domain: the queue-budget group passes" 0 "^ok   rbs domain: queue-budget$" sh -c 'cd "$1" && sh tools/rbs_domain_test.sh queue-budget' _ "$here/.."
expect "rbs domain: the sweep-slots group passes" 0 "^ok   rbs domain: sweep-slots$" sh -c 'cd "$1" && sh tools/rbs_domain_test.sh sweep-slots' _ "$here/.."
expect "rbs domain: the use-cases-figures group passes" 0 "^ok   rbs domain: use-cases-figures$" sh -c 'cd "$1" && sh tools/rbs_domain_test.sh use-cases-figures' _ "$here/.."

# The typed use cases and ports (tools/rbs_use_cases_test.sh): the groups that
# need no compile. The groups that compile (events, jobs, handlers, edits,
# files, strict) use the real toolchain, which this test does not have; the
# guard of every compile holds the same rule, since both scopes name the
# layer, and `sh tools/rbs_use_cases_test.sh wired` fails when a group that
# needs no compile has no case here.
expect "rbs use cases: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/rbs_use_cases_test.sh" nope
expect "rbs use cases: the scope-widen group passes" 0 "^ok   rbs use cases: scope-widen$" sh -c 'cd "$1" && sh tools/rbs_use_cases_test.sh scope-widen' _ "$here/.."
expect "rbs use cases: the scope-strict group passes" 0 "^ok   rbs use cases: scope-strict$" sh -c 'cd "$1" && sh tools/rbs_use_cases_test.sh scope-strict' _ "$here/.."
expect "rbs use cases: the reasons group passes" 0 "^ok   rbs use cases: reasons$" sh -c 'cd "$1" && sh tools/rbs_use_cases_test.sh reasons' _ "$here/.."
expect "rbs use cases: the wired group passes" 0 "^ok   rbs use cases: wired$" sh -c 'cd "$1" && sh tools/rbs_use_cases_test.sh wired' _ "$here/.."
expect "rbs use cases: the deferred group passes" 0 "^ok   rbs use cases: deferred$" sh -c 'cd "$1" && sh tools/rbs_use_cases_test.sh deferred' _ "$here/.."
expect "rbs use cases: the figures group passes" 0 "^ok   rbs use cases: figures$" sh -c 'cd "$1" && sh tools/rbs_use_cases_test.sh figures' _ "$here/.."
expect "rbs use cases: the shallow group passes" 0 "^ok   rbs use cases: shallow$" sh -c 'cd "$1" && sh tools/rbs_use_cases_test.sh shallow' _ "$here/.."
expect "rbs use cases: the pr-text group passes" 0 "^ok   rbs use cases: pr-text$" sh -c 'cd "$1" && sh tools/rbs_use_cases_test.sh pr-text' _ "$here/.."
expect "rbs use cases: the docs group passes" 0 "^ok   rbs use cases: docs$" sh -c 'cd "$1" && sh tools/rbs_use_cases_test.sh docs' _ "$here/.."

# The reasons on untyped (tools/untyped_reasons.sh and its test,
# tools/untyped_reasons_test.sh): an unknown group is refused, and each group
# passes.
expect "untyped reasons: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/untyped_reasons_test.sh" nope
expect "untyped reasons: the count group passes" 0 "^ok   untyped reasons: count$" sh -c 'cd "$1" && sh tools/untyped_reasons_test.sh count' _ "$here/.."
expect "untyped reasons: the sweep group passes" 0 "^ok   untyped reasons: sweep$" sh -c 'cd "$1" && sh tools/untyped_reasons_test.sh sweep' _ "$here/.."
expect "untyped reasons: the docs group passes" 0 "^ok   untyped reasons: docs$" sh -c 'cd "$1" && sh tools/untyped_reasons_test.sh docs' _ "$here/.."
expect "untyped reasons: the recorded group passes" 0 "^ok   untyped reasons: recorded$" sh -c 'cd "$1" && sh tools/untyped_reasons_test.sh recorded' _ "$here/.."
expect "untyped reasons: the figure group passes" 0 "^ok   untyped reasons: figure$" sh -c 'cd "$1" && sh tools/untyped_reasons_test.sh figure' _ "$here/.."
expect "untyped reasons: the wired group passes" 0 "^ok   untyped reasons: wired$" sh -c 'cd "$1" && sh tools/untyped_reasons_test.sh wired' _ "$here/.."

# The async port sprint's document test (tools/async_port_test.sh): an unknown
# group is refused, and a directory without the architecture fails its group.
expect "async port: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/async_port_test.sh" nope
mkdir -p "$work/async_port"
expect "async port: a directory without the architecture fails the architecture group" 1 '^fail: docs/architecture[.]md holds no section ## Principles$' sh -c 'cd "$1" && sh "$2" architecture' _ "$work/async_port" "$here/async_port_test.sh"
expect "async port: a directory without the architecture fails the architecture-kept group" 1 '^fail: docs/architecture[.]md does not keep: where Neovim behavior is obscure' sh -c 'cd "$1" && sh "$2" architecture-kept' _ "$work/async_port" "$here/async_port_test.sh"
expect "async port: a directory without the plugin API fails the plugin-version group" 1 '^fail: carat/plugin_api[.]rb does not say MINOR = 24$' sh -c 'cd "$1" && sh "$2" plugin-version' _ "$work/async_port" "$here/async_port_test.sh"
expect "async port: a directory without the idle task fails the idle-wording group" 1 '^fail: the header of carat/adapters/idle_task[.]rb does not say: next pass$' sh -c 'cd "$1" && sh "$2" idle-wording' _ "$work/async_port" "$here/async_port_test.sh"
expect "async port: a directory without the idle task fails the idle-wrap group" 1 '^fail: carat/adapters/idle_task[.]rb does not exist$' sh -c 'cd "$1" && sh "$2" idle-wrap' _ "$work/async_port" "$here/async_port_test.sh"
expect "async port: a directory without the AsyncTask fails the crash-doc group" 1 '^fail: the header of carat/domain/async_task[.]rb does not say: cancels itself is abandoned once$' sh -c 'cd "$1" && sh "$2" crash-doc' _ "$work/async_port" "$here/async_port_test.sh"
expect "async port: a header that says a self-cancelling task is applied fails the crash-doc group" 1 '^fail: the header of carat/domain/async_task[.]rb does not say: neither told it crashed nor applied$' sh -c 'rm -rf "$1/mutant" && mkdir -p "$1/mutant/carat/domain" && printf "%s\n" "# A task that cancels itself is abandoned once and is applied, crashed or not." "class AsyncTask" > "$1/mutant/carat/domain/async_task.rb" && cd "$1/mutant" && sh "$2" crash-doc' _ "$work/async_port" "$here/async_port_test.sh"
expect "async port: a directory without the process runner fails the blank-lines group" 1 '^fail: carat/drivers/process_runner[.]rb does not exist$' sh -c 'cd "$1" && sh "$2" blank-lines' _ "$work/async_port" "$here/async_port_test.sh"
expect "async port: a process runner with two blank lines in a row fails the blank-lines group" 1 '^fail: carat/drivers/process_runner[.]rb has 1 blank line[(]s[)] that follow a blank line$' sh -c 'rm -rf "$1/blank" && mkdir -p "$1/blank/carat/drivers" && printf "%s\n" "class ProcessRunner" "" "" "end" > "$1/blank/carat/drivers/process_runner.rb" && cd "$1/blank" && sh "$2" blank-lines' _ "$work/async_port" "$here/async_port_test.sh"
expect "async port: a test plugin that submits a task and declares 2.17 fails the test-versions group" 1 '^fail: test/old[.]rb submits a task but declares api_version 2[.]17$' sh -c 'rm -rf "$1/old" && mkdir -p "$1/old/test" && printf "%s\n" "host.submit_task" "api_version: \"2.17\"," > "$1/old/test/old.rb" && cd "$1/old" && sh "$2" test-versions' _ "$work/async_port" "$here/async_port_test.sh"
expect "async port: a test plugin that submits a task and declares 2.18 passes the test-versions group" 0 '^ok   async port: test-versions$' sh -c 'rm -rf "$1/new" && mkdir -p "$1/new/test" && printf "%s\n" "host.submit_task" "api_version: \"2.18\"," > "$1/new/test/new.rb" && cd "$1/new" && sh "$2" test-versions' _ "$work/async_port" "$here/async_port_test.sh"
expect "async port: a directory without the plugin task fails the requires group" 1 '^fail: carat/use_cases/plugins/plugin_task[.]rb does not exist$' sh -c 'cd "$1" && sh "$2" requires' _ "$work/async_port" "$here/async_port_test.sh"
expect "async port: a plugin task that requires task_requests fails the requires group" 1 '^fail: carat/use_cases/plugins/plugin_task[.]rb requires task_requests, which requires it back$' sh -c 'rm -rf "$1/req" && mkdir -p "$1/req/carat/use_cases/plugins" && printf "%s\n" "require_relative \"task_requests\"" > "$1/req/carat/use_cases/plugins/plugin_task.rb" && cd "$1/req" && sh "$2" requires' _ "$work/async_port" "$here/async_port_test.sh"

# The guard lows' test (tools/guard_lows_test.sh): an unknown group is refused,
# and each group passes.
expect "guard lows: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/guard_lows_test.sh" nope
expect "guard lows: the skill-guard group passes" 0 '^ok   guard lows: skill-guard$' sh "$here/guard_lows_test.sh" skill-guard
expect "guard lows: the skill-matchers group passes" 0 '^ok   guard lows: skill-matchers$' sh "$here/guard_lows_test.sh" skill-matchers
expect "guard lows: the skill-docs group passes" 0 '^ok   guard lows: skill-docs$' sh "$here/guard_lows_test.sh" skill-docs
expect "guard lows: the pager group passes" 0 '^ok   guard lows: pager$' sh "$here/guard_lows_test.sh" pager
expect "guard lows: the openspec-cmd group passes" 0 '^ok   guard lows: openspec-cmd$' sh "$here/guard_lows_test.sh" openspec-cmd
expect "guard lows: the spec-range group passes" 0 '^ok   guard lows: spec-range$' sh "$here/guard_lows_test.sh" spec-range
expect "guard lows: the prefix-docs group passes" 0 '^ok   guard lows: prefix-docs$' sh "$here/guard_lows_test.sh" prefix-docs
expect "guard lows: the map-order group passes" 0 '^ok   guard lows: map-order$' sh "$here/guard_lows_test.sh" map-order
expect "guard lows: the count-docs group passes" 0 '^ok   guard lows: count-docs$' sh "$here/guard_lows_test.sh" count-docs
expect "guard lows: the paste-docs group passes" 0 '^ok   guard lows: paste-docs$' sh "$here/guard_lows_test.sh" paste-docs
expect "guard lows: the openspec-words group passes" 0 '^ok   guard lows: openspec-words$' sh "$here/guard_lows_test.sh" openspec-words
expect "guard lows: the design-parent group passes" 0 '^ok   guard lows: design-parent$' sh "$here/guard_lows_test.sh" design-parent
expect "guard lows: the paste-reads group passes" 0 '^ok   guard lows: paste-reads$' sh "$here/guard_lows_test.sh" paste-reads
expect "guard lows: the deferred-links group passes" 0 '^ok   guard lows: deferred-links$' sh "$here/guard_lows_test.sh" deferred-links
expect "guard lows: the scenario-names group passes" 0 '^ok   guard lows: scenario-names$' sh "$here/guard_lows_test.sh" scenario-names
expect "guard lows: the readme-ranges group passes" 0 '^ok   guard lows: readme-ranges$' sh "$here/guard_lows_test.sh" readme-ranges
expect "guard lows: the task-ids group passes" 0 '^ok   guard lows: task-ids$' sh "$here/guard_lows_test.sh" task-ids
expect "guard lows: the commit-scopes group passes" 0 '^ok   guard lows: commit-scopes$' sh "$here/guard_lows_test.sh" commit-scopes
expect "guard lows: the commit-scopes-proofs group passes" 0 '^ok   guard lows: commit-scopes-proofs$' sh "$here/guard_lows_test.sh" commit-scopes-proofs
expect "guard lows: the commit-scopes-once group passes" 0 '^ok   guard lows: commit-scopes-once$' sh "$here/guard_lows_test.sh" commit-scopes-once

# The commit-scopes group judges the task scopes of a branch against the
# tasks.md of the change the branch adds, whatever the branch is named; a
# branch that adds none, with task scopes, fails.
scopes_case() {
  fresh "$1"
  cp "$here/guard_lows_test.sh" tools/guard_lows_test.sh
  commit "chore: add the guard lows test"
  if [ "$2" = own ]; then
    mkdir -p openspec/changes/archive/2026-01-01-other-name
    printf '%s\n' "- [x] 3.2 Do the thing" > openspec/changes/archive/2026-01-01-other-name/tasks.md
  fi
  echo x > file.txt
  commit "fix(t$3): do the thing"
  BASE=main sh tools/guard_lows_test.sh commit-scopes
}
expect "guard lows: a branch whose own change holds its task numbers passes commit-scopes" 0 '^ok   guard lows: commit-scopes$' scopes_case scopes-own own 3-2
expect "guard lows: a branch whose own change lacks a task number fails commit-scopes" 1 '^  \|  t3-9$' scopes_case scopes-lack own 3-9
expect "guard lows: a branch that adds no change fails commit-scopes" 1 '^  \| .*t3-2$' scopes_case scopes-none none 3-2

# A task line that records a scope of an earlier run, as a duplicate of a task
# or a search that finds nothing, is a task of the change like any other.
scopes_record_case() {
  fresh "$1"
  cp "$here/guard_lows_test.sh" tools/guard_lows_test.sh
  commit "chore: add the guard lows test"
  mkdir -p openspec/changes/own-change
  {
    printf '%s\n' "- [x] 3.2 Pin the thing [sprint 3] (dup-of: 7.3)"
    printf '%s\n' "- [x] 3.3 Fix the line [review] [sprint 3] (gone: test -e missing.rb)"
  } > openspec/changes/own-change/tasks.md
  echo x > file.txt
  commit "fix(t3-2): do the thing"
  echo y > file.txt
  commit "fix(t3-3): do the other thing"
  BASE=main sh tools/guard_lows_test.sh commit-scopes
}
expect "guard lows: a branch whose change records its scopes as a dup-of and a gone passes commit-scopes" 0 '^ok   guard lows: commit-scopes$' scopes_record_case scopes-record

# The commit subject guard's test (tools/commit_subject_guard_test.sh): an
# unknown group is refused, and each group passes. A group added to that
# test gets its case here in the same commit (review-tools-case checks it).
expect "commit subject guard: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/commit_subject_guard_test.sh" nope
expect "commit subject guard: the subject-m group passes" 0 '^ok   commit subject guard: subject-m$' sh "$here/commit_subject_guard_test.sh" subject-m
expect "commit subject guard: the subject-file group passes" 0 '^ok   commit subject guard: subject-file$' sh "$here/commit_subject_guard_test.sh" subject-file
expect "commit subject guard: the subject-docs group passes" 0 '^ok   commit subject guard: subject-docs$' sh "$here/commit_subject_guard_test.sh" subject-docs
expect "commit subject guard: the review-cd group passes" 0 '^ok   commit subject guard: review-cd$' sh "$here/commit_subject_guard_test.sh" review-cd
expect "commit subject guard: the review-semicolon group passes" 0 '^ok   commit subject guard: review-semicolon$' sh "$here/commit_subject_guard_test.sh" review-semicolon
expect "commit subject guard: the review-leading-break group passes" 0 '^ok   commit subject guard: review-leading-break$' sh "$here/commit_subject_guard_test.sh" review-leading-break
expect "commit subject guard: the review-paragraph group passes" 0 '^ok   commit subject guard: review-paragraph$' sh "$here/commit_subject_guard_test.sh" review-paragraph
expect "commit subject guard: the review-header-width group passes" 0 '^ok   commit subject guard: review-header-width$' sh "$here/commit_subject_guard_test.sh" review-header-width
expect "commit subject guard: the review-design-subject group passes" 0 '^ok   commit subject guard: review-design-subject$' sh "$here/commit_subject_guard_test.sh" review-design-subject
expect "commit subject guard: the review-stale-file group passes" 0 '^ok   commit subject guard: review-stale-file$' sh "$here/commit_subject_guard_test.sh" review-stale-file
expect "commit subject guard: the review-git-write group passes" 0 '^ok   commit subject guard: review-git-write$' sh "$here/commit_subject_guard_test.sh" review-git-write
expect "commit subject guard: the review-script-write group passes" 0 '^ok   commit subject guard: review-script-write$' sh "$here/commit_subject_guard_test.sh" review-script-write
expect "commit subject guard: the review-tools-case group passes" 0 '^ok   commit subject guard: review-tools-case$' sh "$here/commit_subject_guard_test.sh" review-tools-case
expect "commit subject guard: the review-comment-width group passes" 0 '^ok   commit subject guard: review-comment-width$' sh "$here/commit_subject_guard_test.sh" review-comment-width
expect "commit subject guard: the review-blank-m group passes" 0 '^ok   commit subject guard: review-blank-m$' sh "$here/commit_subject_guard_test.sh" review-blank-m
expect "commit subject guard: the review-worktree-write group passes" 0 '^ok   commit subject guard: review-worktree-write$' sh "$here/commit_subject_guard_test.sh" review-worktree-write
expect "commit subject guard: the review-design-missing-file group passes" 0 '^ok   commit subject guard: review-design-missing-file$' sh "$here/commit_subject_guard_test.sh" review-design-missing-file
expect "commit subject guard: the review-ci-config group passes" 0 '^ok   commit subject guard: review-ci-config$' sh "$here/commit_subject_guard_test.sh" review-ci-config

# The README rewrite's test (tools/readme_rewrite_test.sh): an unknown group is
# refused, and each group reads the documents the old README's text moved to.
expect "readme rewrite: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/readme_rewrite_test.sh" nope
expect "readme rewrite: the targets group passes" 0 '^ok   readme rewrite: targets$' sh "$here/readme_rewrite_test.sh" targets
expect "readme rewrite: the workflow-docs group passes" 0 '^ok   readme rewrite: workflow-docs$' sh "$here/readme_rewrite_test.sh" workflow-docs
expect "readme rewrite: the config-docs group passes" 0 '^ok   readme rewrite: config-docs$' sh "$here/readme_rewrite_test.sh" config-docs
expect "readme rewrite: the ex-docs group passes" 0 '^ok   readme rewrite: ex-docs$' sh "$here/readme_rewrite_test.sh" ex-docs
expect "readme rewrite: the view-docs group passes" 0 '^ok   readme rewrite: view-docs$' sh "$here/readme_rewrite_test.sh" view-docs
expect "readme rewrite: the key-docs group passes" 0 '^ok   readme rewrite: key-docs$' sh "$here/readme_rewrite_test.sh" key-docs
expect "readme rewrite: the summary-docs group passes" 0 '^ok   readme rewrite: summary-docs$' sh "$here/readme_rewrite_test.sh" summary-docs
expect "readme rewrite: the readme group passes" 0 '^ok   readme rewrite: readme$' sh "$here/readme_rewrite_test.sh" readme
expect "readme rewrite: the budget group passes" 0 '^ok   readme rewrite: budget$' sh "$here/readme_rewrite_test.sh" budget
expect "readme rewrite: the paragraphs group passes" 0 '^ok   readme rewrite: paragraphs$' sh "$here/readme_rewrite_test.sh" paragraphs
expect "readme rewrite: the mermaid group passes" 0 '^ok   readme rewrite: mermaid$' sh "$here/readme_rewrite_test.sh" mermaid
expect "readme rewrite: the gates group passes" 0 '^ok   readme rewrite: gates$' sh "$here/readme_rewrite_test.sh" gates
expect "readme rewrite: the commit-scopes group passes" 0 '^ok   readme rewrite: commit-scopes$' sh "$here/readme_rewrite_test.sh" commit-scopes
expect "readme rewrite: the backlog-closed group passes" 0 '^ok   readme rewrite: backlog-closed$' sh "$here/readme_rewrite_test.sh" backlog-closed
expect "readme rewrite: the backlog-moved group passes, reading the folder sweeps and sweep eight" 0 '^ok   readme rewrite: backlog-moved$' sh "$here/readme_rewrite_test.sh" backlog-moved
expect "readme rewrite: the review-docs-lint group passes" 0 '^ok   readme rewrite: review-docs-lint$' sh "$here/readme_rewrite_test.sh" review-docs-lint
expect "readme rewrite: the review-scopes group passes" 0 '^ok   readme rewrite: review-scopes$' sh "$here/readme_rewrite_test.sh" review-scopes
expect "readme rewrite: the review-scopes-none group passes" 0 '^ok   readme rewrite: review-scopes-none$' sh "$here/readme_rewrite_test.sh" review-scopes-none
expect "readme rewrite: the review-scopes-space group passes" 0 '^ok   readme rewrite: review-scopes-space$' sh "$here/readme_rewrite_test.sh" review-scopes-space
expect "readme rewrite: the review-backlog group passes, reading sweep six" 0 '^ok   readme rewrite: review-backlog$' sh "$here/readme_rewrite_test.sh" review-backlog

# The tools-backlog change's test (tools/tools_backlog_test.sh): an unknown
# group is refused, and each group passes. A group added to that test gets
# its case here in the same commit.
expect "tools backlog: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/tools_backlog_test.sh" nope
expect "tools backlog: the redirect-read group passes" 0 '^ok   tools backlog: redirect-read$' sh "$here/tools_backlog_test.sh" redirect-read
expect "tools backlog: the cp-target group passes" 0 '^ok   tools backlog: cp-target$' sh "$here/tools_backlog_test.sh" cp-target
expect "tools backlog: the openspec-pin group passes" 0 '^ok   tools backlog: openspec-pin$' sh "$here/tools_backlog_test.sh" openspec-pin
expect "tools backlog: the modules group passes" 0 '^ok   tools backlog: modules$' sh "$here/tools_backlog_test.sh" modules
expect "tools backlog: the hook-cwd group passes" 0 '^ok   tools backlog: hook-cwd$' sh "$here/tools_backlog_test.sh" hook-cwd
expect "tools backlog: the json-escapes group passes" 0 '^ok   tools backlog: json-escapes$' sh "$here/tools_backlog_test.sh" json-escapes
expect "tools backlog: the tilde group passes" 0 '^ok   tools backlog: tilde$' sh "$here/tools_backlog_test.sh" tilde
expect "tools backlog: the uniq-value group passes" 0 '^ok   tools backlog: uniq-value$' sh "$here/tools_backlog_test.sh" uniq-value
expect "tools backlog: the cd-relative group passes" 0 '^ok   tools backlog: cd-relative$' sh "$here/tools_backlog_test.sh" cd-relative
expect "tools backlog: the change-lookup group passes" 0 '^ok   tools backlog: change-lookup$' sh "$here/tools_backlog_test.sh" change-lookup
expect "tools backlog: the printf-header group passes" 0 '^ok   tools backlog: printf-header$' sh "$here/tools_backlog_test.sh" printf-header
expect "tools backlog: the dangling-link group passes" 0 '^ok   tools backlog: dangling-link$' sh "$here/tools_backlog_test.sh" dangling-link
expect "tools backlog: the worktree-once group passes" 0 '^ok   tools backlog: worktree-once$' sh "$here/tools_backlog_test.sh" worktree-once
expect "tools backlog: the ruby-guard group passes" 0 '^ok   tools backlog: ruby-guard$' sh "$here/tools_backlog_test.sh" ruby-guard
expect "tools backlog: the trailer-copies group passes" 0 '^ok   tools backlog: trailer-copies$' sh "$here/tools_backlog_test.sh" trailer-copies
expect "tools backlog: the binary-scan group passes" 0 '^ok   tools backlog: binary-scan$' sh "$here/tools_backlog_test.sh" binary-scan
expect "tools backlog: the gate-paths group passes" 0 '^ok   tools backlog: gate-paths$' sh "$here/tools_backlog_test.sh" gate-paths
expect "tools backlog: the replace-refs group passes" 0 '^ok   tools backlog: replace-refs$' sh "$here/tools_backlog_test.sh" replace-refs
expect "tools backlog: the merge-resolution group passes" 0 '^ok   tools backlog: merge-resolution$' sh "$here/tools_backlog_test.sh" merge-resolution
expect "tools backlog: the fail-count group passes" 0 '^ok   tools backlog: fail-count$' sh "$here/tools_backlog_test.sh" fail-count
expect "tools backlog: the scanner-status group passes" 0 '^ok   tools backlog: scanner-status$' sh "$here/tools_backlog_test.sh" scanner-status
expect "tools backlog: the attribution-block group passes" 0 '^ok   tools backlog: attribution-block$' sh "$here/tools_backlog_test.sh" attribution-block
expect "tools backlog: the scenario-names group passes" 0 '^ok   tools backlog: scenario-names$' sh "$here/tools_backlog_test.sh" scenario-names
expect "tools backlog: the docs-one-fail group passes" 0 '^ok   tools backlog: docs-one-fail$' sh "$here/tools_backlog_test.sh" docs-one-fail
expect "tools backlog: the session-line group passes" 0 '^ok   tools backlog: session-line$' sh "$here/tools_backlog_test.sh" session-line
expect "tools backlog: the shared-helpers group passes" 0 '^ok   tools backlog: shared-helpers$' sh "$here/tools_backlog_test.sh" shared-helpers
expect "tools backlog: the gates-header group passes" 0 '^ok   tools backlog: gates-header$' sh "$here/tools_backlog_test.sh" gates-header
expect "tools backlog: the unused-vars group passes" 0 '^ok   tools backlog: unused-vars$' sh "$here/tools_backlog_test.sh" unused-vars
expect "tools backlog: the hosted-origin group passes" 0 '^ok   tools backlog: hosted-origin$' sh "$here/tools_backlog_test.sh" hosted-origin
expect "tools backlog: the ci-scope group passes" 0 '^ok   tools backlog: ci-scope$' sh "$here/tools_backlog_test.sh" ci-scope
expect "tools backlog: the ci-scope-renames group passes" 0 '^ok   tools backlog: ci-scope-renames$' sh "$here/tools_backlog_test.sh" ci-scope-renames
expect "tools backlog: the ci-scope-one-call group passes" 0 '^ok   tools backlog: ci-scope-one-call$' sh "$here/tools_backlog_test.sh" ci-scope-one-call
expect "tools backlog: the ci-scope-spin-passed group passes" 0 '^ok   tools backlog: ci-scope-spin-passed$' sh "$here/tools_backlog_test.sh" ci-scope-spin-passed
expect "tools backlog: the ci-scope-sha-case group passes" 0 '^ok   tools backlog: ci-scope-sha-case$' sh "$here/tools_backlog_test.sh" ci-scope-sha-case
expect "tools backlog: the ci-scope-defaults group passes" 0 '^ok   tools backlog: ci-scope-defaults$' sh "$here/tools_backlog_test.sh" ci-scope-defaults
expect "tools backlog: the ci-scope-answer-comment group passes" 0 '^ok   tools backlog: ci-scope-answer-comment$' sh "$here/tools_backlog_test.sh" ci-scope-answer-comment
expect "tools backlog: the ci-scope-environment group passes" 0 '^ok   tools backlog: ci-scope-environment$' sh "$here/tools_backlog_test.sh" ci-scope-environment
expect "tools backlog: the open-pr-branch-read group passes" 0 '^ok   tools backlog: open-pr-branch-read$' sh "$here/tools_backlog_test.sh" open-pr-branch-read
expect "tools backlog: the open-pr-branch-types group passes" 0 '^ok   tools backlog: open-pr-branch-types$' sh "$here/tools_backlog_test.sh" open-pr-branch-types
expect "tools backlog: the open-pr-same-part group passes" 0 '^ok   tools backlog: open-pr-same-part$' sh "$here/tools_backlog_test.sh" open-pr-same-part
expect "tools backlog: the open-pr-view-once group passes" 0 '^ok   tools backlog: open-pr-view-once$' sh "$here/tools_backlog_test.sh" open-pr-view-once
expect "tools backlog: the open-pr-scanner-status group passes" 0 '^ok   tools backlog: open-pr-scanner-status$' sh "$here/tools_backlog_test.sh" open-pr-scanner-status
expect "tools backlog: the open-pr-whole-match group passes" 0 '^ok   tools backlog: open-pr-whole-match$' sh "$here/tools_backlog_test.sh" open-pr-whole-match
expect "tools backlog: the risky-config group passes" 0 '^ok   tools backlog: risky-config$' sh "$here/tools_backlog_test.sh" risky-config
expect "tools backlog: the config-formats group passes" 0 '^ok   tools backlog: config-formats$' sh "$here/tools_backlog_test.sh" config-formats
expect "tools backlog: the scan-missing-file group passes" 0 '^ok   tools backlog: scan-missing-file$' sh "$here/tools_backlog_test.sh" scan-missing-file
expect "tools backlog: the scan-scheme-host group passes" 0 '^ok   tools backlog: scan-scheme-host$' sh "$here/tools_backlog_test.sh" scan-scheme-host
expect "tools backlog: the bare-assign-compare group passes" 0 '^ok   tools backlog: bare-assign-compare$' sh "$here/tools_backlog_test.sh" bare-assign-compare
expect "tools backlog: the scan-log-once group passes" 0 '^ok   tools backlog: scan-log-once$' sh "$here/tools_backlog_test.sh" scan-log-once
expect "tools backlog: the shared-patterns group passes" 0 '^ok   tools backlog: shared-patterns$' sh "$here/tools_backlog_test.sh" shared-patterns
expect "tools backlog: the rules-header group passes" 0 '^ok   tools backlog: rules-header$' sh "$here/tools_backlog_test.sh" rules-header
expect "tools backlog: the documentation-comment group passes" 0 '^ok   tools backlog: documentation-comment$' sh "$here/tools_backlog_test.sh" documentation-comment

expect "tools backlog: the spec-preview-kept group passes" 0 '^ok   tools backlog: spec-preview-kept$' sh "$here/tools_backlog_test.sh" spec-preview-kept
expect "tools backlog: the spec-pin-makefile group passes" 0 '^ok   tools backlog: spec-pin-makefile$' sh "$here/tools_backlog_test.sh" spec-pin-makefile
expect "tools backlog: the run-tests-usage group passes" 0 '^ok   tools backlog: run-tests-usage$' sh "$here/tools_backlog_test.sh" run-tests-usage
expect "tools backlog: the spinel-trap group passes" 0 '^ok   tools backlog: spinel-trap$' sh "$here/tools_backlog_test.sh" spinel-trap
expect "tools backlog: the docs-lint-budget-comment group passes" 0 '^ok   tools backlog: docs-lint-budget-comment$' sh "$here/tools_backlog_test.sh" docs-lint-budget-comment
expect "tools backlog: the docs-lint-sprint-once group passes" 0 '^ok   tools backlog: docs-lint-sprint-once$' sh "$here/tools_backlog_test.sh" docs-lint-sprint-once
expect "tools backlog: the docs-lint-own-change group passes" 0 '^ok   tools backlog: docs-lint-own-change$' sh "$here/tools_backlog_test.sh" docs-lint-own-change
expect "tools backlog: the docs-lint-header-lanes group passes" 0 '^ok   tools backlog: docs-lint-header-lanes$' sh "$here/tools_backlog_test.sh" docs-lint-header-lanes
expect "tools backlog: the metrics-compare-missing group passes" 0 '^ok   tools backlog: metrics-compare-missing$' sh "$here/tools_backlog_test.sh" metrics-compare-missing
expect "tools backlog: the metrics-field-read group passes" 0 '^ok   tools backlog: metrics-field-read$' sh "$here/tools_backlog_test.sh" metrics-field-read
expect "tools backlog: the metrics-field-glob group passes" 0 '^ok   tools backlog: metrics-field-glob$' sh "$here/tools_backlog_test.sh" metrics-field-glob
expect "tools backlog: the metrics-pickers group passes" 0 '^ok   tools backlog: metrics-pickers$' sh "$here/tools_backlog_test.sh" metrics-pickers
expect "tools backlog: the metrics-grep-lowest group passes" 0 '^ok   tools backlog: metrics-grep-lowest$' sh "$here/tools_backlog_test.sh" metrics-grep-lowest
expect "tools backlog: the analysis-rounds-digits group passes" 0 '^ok   tools backlog: analysis-rounds-digits$' sh "$here/tools_backlog_test.sh" analysis-rounds-digits
expect "tools backlog: the generators-compile group passes" 0 '^ok   tools backlog: generators-compile$' sh "$here/tools_backlog_test.sh" generators-compile
expect "tools backlog: the generators-header group passes" 0 '^ok   tools backlog: generators-header$' sh "$here/tools_backlog_test.sh" generators-header
expect "tools backlog: the docs-lint-placeholders group passes" 0 '^ok   tools backlog: docs-lint-placeholders$' sh "$here/tools_backlog_test.sh" docs-lint-placeholders
expect "tools backlog: the new-comment-wrap group passes" 0 '^ok   tools backlog: new-comment-wrap$' sh "$here/tools_backlog_test.sh" new-comment-wrap
expect "tools backlog: the new-fill-comment group passes" 0 '^ok   tools backlog: new-fill-comment$' sh "$here/tools_backlog_test.sh" new-fill-comment
expect "tools backlog: the gen-rows-typed group passes" 0 '^ok   tools backlog: gen-rows-typed$' sh "$here/tools_backlog_test.sh" gen-rows-typed
expect "tools backlog: the gen-one-lookup group passes" 0 '^ok   tools backlog: gen-one-lookup$' sh "$here/tools_backlog_test.sh" gen-one-lookup
expect "tools backlog: the tools-test-scope-fallbacks group passes" 0 '^ok   tools backlog: tools-test-scope-fallbacks$' sh "$here/tools_backlog_test.sh" tools-test-scope-fallbacks
expect "tools backlog: the tools-test-scope-filters group passes" 0 '^ok   tools backlog: tools-test-scope-filters$' sh "$here/tools_backlog_test.sh" tools-test-scope-filters
expect "tools backlog: the tools-test-scope-alone group passes" 0 '^ok   tools backlog: tools-test-scope-alone$' sh "$here/tools_backlog_test.sh" tools-test-scope-alone
expect "tools backlog: the tools-test-blank-line group passes" 0 '^ok   tools backlog: tools-test-blank-line$' sh "$here/tools_backlog_test.sh" tools-test-blank-line
expect "tools backlog: the tools-test-open-pr-refusals group passes" 0 '^ok   tools backlog: tools-test-open-pr-refusals$' sh "$here/tools_backlog_test.sh" tools-test-open-pr-refusals
expect "tools backlog: the tools-test-forged-git group passes" 0 '^ok   tools backlog: tools-test-forged-git$' sh "$here/tools_backlog_test.sh" tools-test-forged-git
expect "tools backlog: the tools-test-hook-count group passes" 0 '^ok   tools backlog: tools-test-hook-count$' sh "$here/tools_backlog_test.sh" tools-test-hook-count
expect "tools backlog: the tools-test-hook-tmpdir group passes" 0 '^ok   tools backlog: tools-test-hook-tmpdir$' sh "$here/tools_backlog_test.sh" tools-test-hook-tmpdir
expect "tools backlog: the tools-test-spec-cases group passes" 0 '^ok   tools backlog: tools-test-spec-cases$' sh "$here/tools_backlog_test.sh" tools-test-spec-cases
expect "tools backlog: the tools-test-bare-boundary group passes" 0 '^ok   tools backlog: tools-test-bare-boundary$' sh "$here/tools_backlog_test.sh" tools-test-bare-boundary
expect "tools backlog: the tools-test-records-once group passes" 0 '^ok   tools backlog: tools-test-records-once$' sh "$here/tools_backlog_test.sh" tools-test-records-once
expect "tools backlog: the tools-test-line-start group passes" 0 '^ok   tools backlog: tools-test-line-start$' sh "$here/tools_backlog_test.sh" tools-test-line-start
expect "tools backlog: the tools-test-wrapper-status group passes" 0 '^ok   tools backlog: tools-test-wrapper-status$' sh "$here/tools_backlog_test.sh" tools-test-wrapper-status
expect "tools backlog: the tools-test-none-copy group passes" 0 '^ok   tools backlog: tools-test-none-copy$' sh "$here/tools_backlog_test.sh" tools-test-none-copy
expect "tools backlog: the tools-test-pr-scan-name group passes" 0 '^ok   tools backlog: tools-test-pr-scan-name$' sh "$here/tools_backlog_test.sh" tools-test-pr-scan-name
expect "tools backlog: the tools-test-toolchain-case group passes" 0 '^ok   tools backlog: tools-test-toolchain-case$' sh "$here/tools_backlog_test.sh" tools-test-toolchain-case
expect "tools backlog: the tools-test-refspec-once group passes" 0 '^ok   tools backlog: tools-test-refspec-once$' sh "$here/tools_backlog_test.sh" tools-test-refspec-once
expect "tools backlog: the tools-test-compare-message group passes" 0 '^ok   tools backlog: tools-test-compare-message$' sh "$here/tools_backlog_test.sh" tools-test-compare-message
expect "tools backlog: the count-names group passes" 0 '^ok   tools backlog: count-names$' sh "$here/tools_backlog_test.sh" count-names
expect "tools backlog: the spec-package-words group passes" 0 '^ok   tools backlog: spec-package-words$' sh "$here/tools_backlog_test.sh" spec-package-words
expect "tools backlog: the check-help-stage group passes" 0 '^ok   tools backlog: check-help-stage$' sh "$here/tools_backlog_test.sh" check-help-stage
expect "tools backlog: the gates-header-wrap group passes" 0 '^ok   tools backlog: gates-header-wrap$' sh "$here/tools_backlog_test.sh" gates-header-wrap
expect "tools backlog: the scan-header-wrap group passes" 0 '^ok   tools backlog: scan-header-wrap$' sh "$here/tools_backlog_test.sh" scan-header-wrap
expect "tools backlog: the bare-assign-flow group passes" 0 '^ok   tools backlog: bare-assign-flow$' sh "$here/tools_backlog_test.sh" bare-assign-flow
expect "tools backlog: the url-userinfo group passes" 0 '^ok   tools backlog: url-userinfo$' sh "$here/tools_backlog_test.sh" url-userinfo
expect "tools backlog: the url-userinfo-colon group passes" 0 '^ok   tools backlog: url-userinfo-colon$' sh "$here/tools_backlog_test.sh" url-userinfo-colon
expect "tools backlog: the header-wrap-76 group passes" 0 '^ok   tools backlog: header-wrap-76$' sh "$here/tools_backlog_test.sh" header-wrap-76
expect "tools backlog: the origin-url-lines group passes" 0 '^ok   tools backlog: origin-url-lines$' sh "$here/tools_backlog_test.sh" origin-url-lines
expect "tools backlog: the default-groups group passes" 0 '^ok   tools backlog: default-groups$' sh "$here/tools_backlog_test.sh" default-groups
expect "tools backlog: the grep-runs-digits group passes" 0 '^ok   tools backlog: grep-runs-digits$' sh "$here/tools_backlog_test.sh" grep-runs-digits
expect "tools backlog: the attribution-one-line group passes" 0 '^ok   tools backlog: attribution-one-line$' sh "$here/tools_backlog_test.sh" attribution-one-line
expect "tools backlog: the grep-runs-zero group passes" 0 '^ok   tools backlog: grep-runs-zero$' sh "$here/tools_backlog_test.sh" grep-runs-zero
expect "tools backlog: the origin-url-first group passes" 0 '^ok   tools backlog: origin-url-first$' sh "$here/tools_backlog_test.sh" origin-url-first
expect "tools backlog: the hook-cwd-relative group passes" 0 '^ok   tools backlog: hook-cwd-relative$' sh "$here/tools_backlog_test.sh" hook-cwd-relative
expect "tools backlog: the modules-worktree group passes" 0 '^ok   tools backlog: modules-worktree$' sh "$here/tools_backlog_test.sh" modules-worktree
expect "tools backlog: the comment-wrap-76 group passes" 0 '^ok   tools backlog: comment-wrap-76$' sh "$here/tools_backlog_test.sh" comment-wrap-76
expect "tools backlog: the stray-new-file group passes" 0 '^ok   tools backlog: stray-new-file$' sh "$here/tools_backlog_test.sh" stray-new-file
expect "tools backlog: the script-modes group passes" 0 '^ok   tools backlog: script-modes$' sh "$here/tools_backlog_test.sh" script-modes
expect "tools backlog: the added-comment-wrap-76 group passes" 0 '^ok   tools backlog: added-comment-wrap-76$' sh "$here/tools_backlog_test.sh" added-comment-wrap-76
expect "tools backlog: the scopes-comment group passes" 0 '^ok   tools backlog: scopes-comment$' sh "$here/tools_backlog_test.sh" scopes-comment
expect "tools backlog: the replace-refs-identity group passes" 0 '^ok   tools backlog: replace-refs-identity$' sh "$here/tools_backlog_test.sh" replace-refs-identity
expect "tools backlog: the identity-comment-wrap group passes" 0 '^ok   tools backlog: identity-comment-wrap$' sh "$here/tools_backlog_test.sh" identity-comment-wrap
expect "tools backlog: the generators-probe-action group passes" 0 '^ok   tools backlog: generators-probe-action$' sh "$here/tools_backlog_test.sh" generators-probe-action
expect "tools backlog: the generators-probe-git group passes" 0 '^ok   tools backlog: generators-probe-git$' sh "$here/tools_backlog_test.sh" generators-probe-git
expect "tools backlog: the generators-probe-ex group passes" 0 '^ok   tools backlog: generators-probe-ex$' sh "$here/tools_backlog_test.sh" generators-probe-ex

# The backlog-sweep change's test (tools/backlog_sweep_test.sh): an unknown
# group is refused, and each group passes. A group added to that test gets
# its case here in the same commit.
expect "backlog sweep: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/backlog_sweep_test.sh" nope
expect "backlog sweep: the delivered-list group passes" 0 '^ok   backlog sweep: delivered-list$' sh "$here/backlog_sweep_test.sh" delivered-list
expect "backlog sweep: the editor-state-comment group passes" 0 '^ok   backlog sweep: editor-state-comment$' sh "$here/backlog_sweep_test.sh" editor-state-comment
expect "backlog sweep: the bin-requires group passes" 0 '^ok   backlog sweep: bin-requires$' sh "$here/backlog_sweep_test.sh" bin-requires
expect "backlog sweep: the buffer-blanks group passes" 0 '^ok   backlog sweep: buffer-blanks$' sh "$here/backlog_sweep_test.sh" buffer-blanks
expect "backlog sweep: the readme-node group passes" 0 '^ok   backlog sweep: readme-node$' sh "$here/backlog_sweep_test.sh" readme-node
expect "backlog sweep: the gateway-comments group passes" 0 '^ok   backlog sweep: gateway-comments$' sh "$here/backlog_sweep_test.sh" gateway-comments
expect "backlog sweep: the gateway-tidy group passes" 0 '^ok   backlog sweep: gateway-tidy$' sh "$here/backlog_sweep_test.sh" gateway-tidy
expect "backlog sweep: the gateway-split group passes" 0 '^ok   backlog sweep: gateway-split$' sh "$here/backlog_sweep_test.sh" gateway-split
expect "backlog sweep: the slab-moved group passes" 0 '^ok   backlog sweep: slab-moved$' sh "$here/backlog_sweep_test.sh" slab-moved
expect "backlog sweep: the diagnostics-moved group passes" 0 '^ok   backlog sweep: diagnostics-moved$' sh "$here/backlog_sweep_test.sh" diagnostics-moved
expect "backlog sweep: the state-file-moved group passes" 0 '^ok   backlog sweep: state-file-moved$' sh "$here/backlog_sweep_test.sh" state-file-moved
expect "backlog sweep: the image-viewer-deferred group passes" 0 '^ok   backlog sweep: image-viewer-deferred$' sh "$here/backlog_sweep_test.sh" image-viewer-deferred
expect "backlog sweep: the copies-tab-width group passes" 0 '^ok   backlog sweep: copies-tab-width$' sh "$here/backlog_sweep_test.sh" copies-tab-width
expect "backlog sweep: the copies-clamp group passes" 0 '^ok   backlog sweep: copies-clamp$' sh "$here/backlog_sweep_test.sh" copies-clamp
expect "backlog sweep: the copies-digits group passes" 0 '^ok   backlog sweep: copies-digits$' sh "$here/backlog_sweep_test.sh" copies-digits
expect "backlog sweep: the undo-redo-seq group passes" 0 '^ok   backlog sweep: undo-redo-seq$' sh "$here/backlog_sweep_test.sh" undo-redo-seq
expect "backlog sweep: the types-rbs group passes" 0 '^ok   backlog sweep: types-rbs$' sh "$here/backlog_sweep_test.sh" types-rbs
expect "backlog sweep: the spinel-moved group passes" 0 '^ok   backlog sweep: spinel-moved$' sh "$here/backlog_sweep_test.sh" spinel-moved
expect "backlog sweep: the toolchain-clean group passes" 0 '^ok   backlog sweep: toolchain-clean$' sh "$here/backlog_sweep_test.sh" toolchain-clean
expect "backlog sweep: the phony group passes" 0 '^ok   backlog sweep: phony$' sh "$here/backlog_sweep_test.sh" phony
expect "backlog sweep: the build-bins group passes" 0 '^ok   backlog sweep: build-bins$' sh "$here/backlog_sweep_test.sh" build-bins
expect "backlog sweep: the spinel-run group passes" 0 '^ok   backlog sweep: spinel-run$' sh "$here/backlog_sweep_test.sh" spinel-run
expect "backlog sweep: the dev-compile group passes" 0 '^ok   backlog sweep: dev-compile$' sh "$here/backlog_sweep_test.sh" dev-compile
expect "backlog sweep: the spinel-rev group passes" 0 '^ok   backlog sweep: spinel-rev$' sh "$here/backlog_sweep_test.sh" spinel-rev
expect "backlog sweep: the snapshots-crash group passes" 0 '^ok   backlog sweep: snapshots-crash$' sh "$here/backlog_sweep_test.sh" snapshots-crash
expect "backlog sweep: the doctor-tools group passes" 0 '^ok   backlog sweep: doctor-tools$' sh "$here/backlog_sweep_test.sh" doctor-tools
expect "backlog sweep: the help-tools-test group passes" 0 '^ok   backlog sweep: help-tools-test$' sh "$here/backlog_sweep_test.sh" help-tools-test
expect "backlog sweep: the makefile-comments group passes" 0 '^ok   backlog sweep: makefile-comments$' sh "$here/backlog_sweep_test.sh" makefile-comments
expect "backlog sweep: the scenario-budgets group passes" 0 '^ok   backlog sweep: scenario-budgets$' sh "$here/backlog_sweep_test.sh" scenario-budgets
expect "backlog sweep: the help-variables group passes" 0 '^ok   backlog sweep: help-variables$' sh "$here/backlog_sweep_test.sh" help-variables
expect "backlog sweep: the checkout-config group passes" 0 '^ok   backlog sweep: checkout-config$' sh "$here/backlog_sweep_test.sh" checkout-config
expect "backlog sweep: the bench-grep-once group passes" 0 '^ok   backlog sweep: bench-grep-once$' sh "$here/backlog_sweep_test.sh" bench-grep-once
expect "backlog sweep: the cmdline-budget group passes" 0 '^ok   backlog sweep: cmdline-budget$' sh "$here/backlog_sweep_test.sh" cmdline-budget
expect "backlog sweep: the openspec-deferred group passes" 0 '^ok   backlog sweep: openspec-deferred$' sh "$here/backlog_sweep_test.sh" openspec-deferred
expect "backlog sweep: the makefile-backlog group passes" 0 '^ok   backlog sweep: makefile-backlog$' sh "$here/backlog_sweep_test.sh" makefile-backlog
expect "backlog sweep: the architecture-floats group passes" 0 '^ok   backlog sweep: architecture-floats$' sh "$here/backlog_sweep_test.sh" architecture-floats
expect "backlog sweep: the one-shot-capture group passes" 0 '^ok   backlog sweep: one-shot-capture$' sh "$here/backlog_sweep_test.sh" one-shot-capture
expect "backlog sweep: the terminal-row group passes" 0 '^ok   backlog sweep: terminal-row$' sh "$here/backlog_sweep_test.sh" terminal-row
expect "backlog sweep: the messages-moved group passes" 0 '^ok   backlog sweep: messages-moved$' sh "$here/backlog_sweep_test.sh" messages-moved
expect "backlog sweep: the completion-lookup-once group passes" 0 '^ok   backlog sweep: completion-lookup-once$' sh "$here/backlog_sweep_test.sh" completion-lookup-once
expect "backlog sweep: the hints-guard group passes" 0 '^ok   backlog sweep: hints-guard$' sh "$here/backlog_sweep_test.sh" hints-guard
expect "backlog sweep: the named-bytes group passes" 0 '^ok   backlog sweep: named-bytes$' sh "$here/backlog_sweep_test.sh" named-bytes
expect "backlog sweep: the step-clear-once group passes" 0 '^ok   backlog sweep: step-clear-once$' sh "$here/backlog_sweep_test.sh" step-clear-once
expect "backlog sweep: the paste-replace-gap group passes" 0 '^ok   backlog sweep: paste-replace-gap$' sh "$here/backlog_sweep_test.sh" paste-replace-gap
expect "backlog sweep: the gates-header group passes" 0 '^ok   backlog sweep: gates-header$' sh "$here/backlog_sweep_test.sh" gates-header
expect "backlog sweep: the readerless-doc group passes" 0 '^ok   backlog sweep: readerless-doc$' sh "$here/backlog_sweep_test.sh" readerless-doc
expect "backlog sweep: the constructor-exemption group passes" 0 '^ok   backlog sweep: constructor-exemption$' sh "$here/backlog_sweep_test.sh" constructor-exemption
expect "backlog sweep: the stack-node group passes" 0 '^ok   backlog sweep: stack-node$' sh "$here/backlog_sweep_test.sh" stack-node
expect "backlog sweep: the doctor-spinel-doctor group passes" 0 '^ok   backlog sweep: doctor-spinel-doctor$' sh "$here/backlog_sweep_test.sh" doctor-spinel-doctor
expect "backlog sweep: the keymap-bind group passes" 0 '^ok   backlog sweep: keymap-bind$' sh "$here/backlog_sweep_test.sh" keymap-bind
expect "backlog sweep: the keymap-private group passes" 0 '^ok   backlog sweep: keymap-private$' sh "$here/backlog_sweep_test.sh" keymap-private
expect "backlog sweep: the keymap-one-parse group passes" 0 '^ok   backlog sweep: keymap-one-parse$' sh "$here/backlog_sweep_test.sh" keymap-one-parse
expect "backlog sweep: the keymap-unbind-once group passes" 0 '^ok   backlog sweep: keymap-unbind-once$' sh "$here/backlog_sweep_test.sh" keymap-unbind-once
expect "backlog sweep: the keymap-requires group passes" 0 '^ok   backlog sweep: keymap-requires$' sh "$here/backlog_sweep_test.sh" keymap-requires
expect "backlog sweep: the tidy-moved group passes" 0 '^ok   backlog sweep: tidy-moved$' sh "$here/backlog_sweep_test.sh" tidy-moved
expect "backlog sweep: the buffer-list-dead group passes" 0 '^ok   backlog sweep: buffer-list-dead$' sh "$here/backlog_sweep_test.sh" buffer-list-dead
expect "backlog sweep: the buffer-list-flag group passes" 0 '^ok   backlog sweep: buffer-list-flag$' sh "$here/backlog_sweep_test.sh" buffer-list-flag
expect "backlog sweep: the buffer-list-step group passes" 0 '^ok   backlog sweep: buffer-list-step$' sh "$here/backlog_sweep_test.sh" buffer-list-step
expect "backlog sweep: the buffer-list-comments group passes" 0 '^ok   backlog sweep: buffer-list-comments$' sh "$here/backlog_sweep_test.sh" buffer-list-comments
expect "backlog sweep: the buffer-list-first-last group passes" 0 '^ok   backlog sweep: buffer-list-first-last$' sh "$here/backlog_sweep_test.sh" buffer-list-first-last
expect "backlog sweep: the buffer-list-reuse group passes" 0 '^ok   backlog sweep: buffer-list-reuse$' sh "$here/backlog_sweep_test.sh" buffer-list-reuse
expect "backlog sweep: the buffer-list-jump group passes" 0 '^ok   backlog sweep: buffer-list-jump$' sh "$here/backlog_sweep_test.sh" buffer-list-jump
expect "backlog sweep: the buffer-list-withdraw group passes" 0 '^ok   backlog sweep: buffer-list-withdraw$' sh "$here/backlog_sweep_test.sh" buffer-list-withdraw
expect "backlog sweep: the buffer-list-slots group passes" 0 '^ok   backlog sweep: buffer-list-slots$' sh "$here/backlog_sweep_test.sh" buffer-list-slots
expect "backlog sweep: the buffer-list-private group passes" 0 '^ok   backlog sweep: buffer-list-private$' sh "$here/backlog_sweep_test.sh" buffer-list-private
expect "backlog sweep: the bench-report group passes" 0 '^ok   backlog sweep: bench-report$' sh "$here/backlog_sweep_test.sh" bench-report
expect "backlog sweep: the bench-scenarios group passes" 0 '^ok   backlog sweep: bench-scenarios$' sh "$here/backlog_sweep_test.sh" bench-scenarios
expect "backlog sweep: the bench-budgets-empty group passes" 0 '^ok   backlog sweep: bench-budgets-empty$' sh "$here/backlog_sweep_test.sh" bench-budgets-empty
expect "backlog sweep: the bench-tools-re group passes" 0 '^ok   backlog sweep: bench-tools-re$' sh "$here/backlog_sweep_test.sh" bench-tools-re
expect "backlog sweep: the bench-budget-moved group passes" 0 '^ok   backlog sweep: bench-budget-moved$' sh "$here/backlog_sweep_test.sh" bench-budget-moved
expect "backlog sweep: the gateway-class-end group passes" 0 '^ok   backlog sweep: gateway-class-end$' sh "$here/backlog_sweep_test.sh" gateway-class-end
expect "backlog sweep: the clean-refuse group passes" 0 '^ok   backlog sweep: clean-refuse$' sh "$here/backlog_sweep_test.sh" clean-refuse
expect "backlog sweep: the clean-doc-row group passes" 0 '^ok   backlog sweep: clean-doc-row$' sh "$here/backlog_sweep_test.sh" clean-doc-row
expect "backlog sweep: the bench-doc-cmdline group passes" 0 '^ok   backlog sweep: bench-doc-cmdline$' sh "$here/backlog_sweep_test.sh" bench-doc-cmdline
expect "backlog sweep: the utf8-comment-wrap group passes" 0 '^ok   backlog sweep: utf8-comment-wrap$' sh "$here/backlog_sweep_test.sh" utf8-comment-wrap
expect "backlog sweep: the utf8-comment-stale group passes" 0 '^ok   backlog sweep: utf8-comment-stale$' sh "$here/backlog_sweep_test.sh" utf8-comment-stale
expect "backlog sweep: the readme-pins group passes" 0 '^ok   backlog sweep: readme-pins$' sh "$here/backlog_sweep_test.sh" readme-pins
expect "backlog sweep: the scenario-names group passes" 0 '^ok   backlog sweep: scenario-names$' sh "$here/backlog_sweep_test.sh" scenario-names
expect "backlog sweep: the scenario-names-no-base group passes" 0 '^ok   backlog sweep: scenario-names-no-base$' sh "$here/backlog_sweep_test.sh" scenario-names-no-base
expect "backlog sweep: the design-inside-root group passes" 0 '^ok   backlog sweep: design-inside-root$' sh "$here/backlog_sweep_test.sh" design-inside-root
expect "backlog sweep: the clean-slashes group passes" 0 '^ok   backlog sweep: clean-slashes$' sh "$here/backlog_sweep_test.sh" clean-slashes
expect "backlog sweep: the tools-test-cases group passes" 0 '^ok   backlog sweep: tools-test-cases$' sh "$here/backlog_sweep_test.sh" tools-test-cases
expect "backlog sweep: the archived-paths group passes" 0 '^ok   backlog sweep: archived-paths$' sh "$here/backlog_sweep_test.sh" archived-paths
expect "backlog sweep: the clean-refuse-scratch group passes" 0 '^ok   backlog sweep: clean-refuse-scratch$' sh "$here/backlog_sweep_test.sh" clean-refuse-scratch
expect "backlog sweep: the usage-groups group passes" 0 '^ok   backlog sweep: usage-groups$' sh "$here/backlog_sweep_test.sh" usage-groups
expect "backlog sweep: the archived-decoy group passes" 0 '^ok   backlog sweep: archived-decoy$' sh "$here/backlog_sweep_test.sh" archived-decoy

# The guard against a returning sprint directory (tools/sprints_guard.sh): the repository
# passes, and a directory holding the old sprint directory fails.
expect "sprints guard: the repository passes" 0 '^ok   sprints guard' sh "$here/sprints_guard.sh" "$here/.."
mkdir -p "$work/sprints_guard/docs/sp""rints"
expect "sprints guard: a directory holding the old sprint directory fails" 1 '^sprints guard: the directory exists$' sh "$here/sprints_guard.sh" "$work/sprints_guard"

# The reading-look change's document test (tools/reading_look_test.sh): an
# unknown group is refused, and a directory without the design or the
# compatibility page fails each group's cited text.
expect "reading look: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/reading_look_test.sh" nope
mkdir -p "$work/reading_look"
expect "reading look: a directory without the design fails the design-rows group" 1 "^fail: section 4 holds no row for " sh -c 'cd "$1" && sh "$2" design-rows' _ "$work/reading_look" "$here/reading_look_test.sh"
expect "reading look: a directory without the compatibility page fails the compat-rows group" 1 "^fail: docs/compatibility.md holds no reading-view sentence$" sh -c 'cd "$1" && sh "$2" compat-rows' _ "$work/reading_look" "$here/reading_look_test.sh"

# The backlog sweeps' wording test (tools/backlog_sweeps_sprint_test.sh): an
# unknown group is refused, and a directory without the sprint fails each group's cited text.
expect "backlog sweeps sprint: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/backlog_sweeps_sprint_test.sh" nope
mkdir -p "$work/backlog_sweeps"
expect "backlog sweeps sprint: a directory without the sprint fails the path group" 1 "^fail: task 1 of the sprint does not say: " sh -c 'cd "$1" && sh "$2" path' _ "$work/backlog_sweeps" "$here/backlog_sweeps_sprint_test.sh"
expect "backlog sweeps sprint: a directory without the sprint fails the capture group" 1 "^fail: task 9 of the sprint does not say: " sh -c 'cd "$1" && sh "$2" capture' _ "$work/backlog_sweeps" "$here/backlog_sweeps_sprint_test.sh"

# The Glass warm plan's wording test (tools/glass_warm_plan_test.sh): an
# unknown group is refused, and a directory without the deferred list fails the title group's cited text.
expect "glass warm plan: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/glass_warm_plan_test.sh" nope
mkdir -p "$work/glass_warm_plan"
expect "glass warm plan: a directory without the deferred list fails the title group" 1 "^fail: N8's Accepted when does not say: " sh -c 'cd "$1" && sh "$2" title' _ "$work/glass_warm_plan" "$here/glass_warm_plan_test.sh"

# The code band docs test (tools/code_band_docs_test.sh): an
# unknown group is refused, and a directory without design.md fails the design group, without the sources the comments and layout groups, without the map the map group, without the test the rowcomment group.
expect "code band docs: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/code_band_docs_test.sh" nope
mkdir -p "$work/code_band_docs"
expect "code band docs: a directory without design.md fails the design group" 1 "^fail: the reading view line does not say: " sh -c 'cd "$1" && sh "$2" design' _ "$work/code_band_docs" "$here/code_band_docs_test.sh"
expect "code band docs: a directory without the sources fails the comments group" 1 "^fail: reading_state.rb or markdown_text.rb is missing$" sh -c 'cd "$1" && sh "$2" comments' _ "$work/code_band_docs" "$here/code_band_docs_test.sh"
expect "code band docs: a directory without the sources fails the layout group" 1 "^fail: markdown_text.rb is missing$" sh -c 'cd "$1" && sh "$2" layout' _ "$work/code_band_docs" "$here/code_band_docs_test.sh"
expect "code band docs: a directory without the map fails the map group" 1 "^fail: codebase-map.md is missing$" sh -c 'cd "$1" && sh "$2" map' _ "$work/code_band_docs" "$here/code_band_docs_test.sh"
expect "code band docs: a directory without the test fails the rowcomment group" 1 "^fail: domain_reading_item_end.rb is missing$" sh -c 'cd "$1" && sh "$2" rowcomment' _ "$work/code_band_docs" "$here/code_band_docs_test.sh"
expect "code band docs: every group of the test has a refusal row here" 0 "^none missing$" sh -c 'out=; for g in $(sed -n "s/^# Usage: .*groups: //p" "$1/code_band_docs_test.sh"); do grep -q "fails the $g group" "$1/tools_test.sh" || out="$out $g"; done; echo "${out:-none missing}"' _ "$here"

# The Glass warm look's wording test (tools/glass_warm_docs_test.sh): an
# unknown group is refused, and a directory without docs/design.md fails the design group.
expect "glass warm docs: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/glass_warm_docs_test.sh" nope
mkdir -p "$work/glass_warm_docs"
expect "glass warm docs: a directory without design.md fails the design group" 1 "^fail: the title does not say: " sh -c 'cd "$1" && sh "$2" design' _ "$work/glass_warm_docs" "$here/glass_warm_docs_test.sh"
expect "glass warm docs: a directory without compatibility.md fails the compat group" 1 "^fail: the status bar row does not say: " sh -c 'cd "$1" && sh "$2" compat' _ "$work/glass_warm_docs" "$here/glass_warm_docs_test.sh"
expect "glass warm docs: a directory without the status bar fails the status-comment group" 1 "^fail: the status bar's header does not say: " sh -c 'cd "$1" && sh "$2" status-comment' _ "$work/glass_warm_docs" "$here/glass_warm_docs_test.sh"
expect "glass warm docs: a directory without the plugin API fails the api-comment group" 1 "^fail: the syntax_group comment does not say: " sh -c 'cd "$1" && sh "$2" api-comment' _ "$work/glass_warm_docs" "$here/glass_warm_docs_test.sh"
expect "glass warm docs: a directory without the change's tasks fails the tasks group" 1 "^fail: task 7.1 does not say: " sh -c 'cd "$1" && sh "$2" tasks' _ "$work/glass_warm_docs" "$here/glass_warm_docs_test.sh"
expect "glass warm docs: a directory without the code comments fails the accent-comments group" 1 "^fail: carat/plugins/finder/plugin.rb does not say: " sh -c 'cd "$1" && sh "$2" accent-comments' _ "$work/glass_warm_docs" "$here/glass_warm_docs_test.sh"
expect "glass warm docs: a directory without the benchmark fails the bench-terminal group" 1 "^fail: carat/ports/terminal_port[.]rb names no method of TerminalPort$" sh -c 'cd "$1" && sh "$2" bench-terminal' _ "$work/glass_warm_docs" "$here/glass_warm_docs_test.sh"

# The Glass warm grid's wording test (tools/glass_warm_grid_test.sh): an
# unknown group is refused, and a directory without docs/design.md fails each group's cited text.
expect "glass warm grid: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/glass_warm_grid_test.sh" nope
mkdir -p "$work/glass_warm_grid"
expect "glass warm grid: a directory without design.md fails the grid group" 1 "^fail: section 9 does not say: " sh -c 'cd "$1" && sh "$2" grid' _ "$work/glass_warm_grid" "$here/glass_warm_grid_test.sh"
expect "glass warm grid: a directory without design.md fails the agree group" 1 "^fail: section 1 does not say: " sh -c 'cd "$1" && sh "$2" agree' _ "$work/glass_warm_grid" "$here/glass_warm_grid_test.sh"
expect "glass warm grid: every group of the test has a refusal row here" 0 "^none missing$" sh -c 'out=; for g in $(sed -n "s/^# Usage: .*groups: //p" "$1/glass_warm_grid_test.sh"); do grep -q "fails the $g group" "$1/tools_test.sh" || out="$out $g"; done; echo "${out:-none missing}"' _ "$here"

# The Glass warm floats' wording test (tools/glass_warm_floats_test.sh): an
# unknown group is refused, and a directory without docs/design.md fails the group's cited text.
expect "glass warm floats: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/glass_warm_floats_test.sh" nope
mkdir -p "$work/glass_warm_floats"
expect "glass warm floats: a directory without design.md fails the shadow group" 1 "^fail: section 1 does not say: " sh -c 'cd "$1" && sh "$2" shadow' _ "$work/glass_warm_floats" "$here/glass_warm_floats_test.sh"
expect "glass warm floats: every group of the test has a refusal row here" 0 "^none missing$" sh -c 'out=; for g in $(sed -n "s/^# Usage: .*groups: //p" "$1/glass_warm_floats_test.sh"); do grep -q "fails the $g group" "$1/tools_test.sh" || out="$out $g"; done; echo "${out:-none missing}"' _ "$here"

# The Glass warm review's wording test (tools/glass_warm_review_test.sh): an
# unknown group is refused, and a directory without docs/compatibility.md fails each group's cited text.
expect "glass warm review: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/glass_warm_review_test.sh" nope
mkdir -p "$work/glass_warm_review"
expect "glass warm review: a directory without compatibility.md fails the visual group" 1 "^fail: the visual-mode paragraph does not say: " sh -c 'cd "$1" && sh "$2" visual' _ "$work/glass_warm_review" "$here/glass_warm_review_test.sh"
expect "glass warm review: a directory without design.md fails the drop group" 1 "^fail: section 8 does not say: " sh -c 'cd "$1" && sh "$2" drop' _ "$work/glass_warm_review" "$here/glass_warm_review_test.sh"
expect "glass warm review: a directory without compatibility.md fails the encoding group" 1 "^fail: the status bar paragraph does not say: " sh -c 'cd "$1" && sh "$2" encoding' _ "$work/glass_warm_review" "$here/glass_warm_review_test.sh"
expect "glass warm review: a directory without compatibility.md fails the signcolumn group" 1 "^fail: the sign column paragraph does not say: " sh -c 'cd "$1" && sh "$2" signcolumn' _ "$work/glass_warm_review" "$here/glass_warm_review_test.sh"
expect "glass warm review: a directory without compatibility.md fails the cursorshape group" 1 "^fail: the cursor shape paragraph does not say: " sh -c 'cd "$1" && sh "$2" cursorshape' _ "$work/glass_warm_review" "$here/glass_warm_review_test.sh"
expect "glass warm review: a directory without plugins.md fails the plugins group" 1 "^fail: the set_segment row does not say: " sh -c 'cd "$1" && sh "$2" plugins' _ "$work/glass_warm_review" "$here/glass_warm_review_test.sh"
expect "glass warm review: a directory without compatibility.md fails the cursorend group" 1 "^fail: the cursor and the terminal paragraph does not say: " sh -c 'cd "$1" && sh "$2" cursorend' _ "$work/glass_warm_review" "$here/glass_warm_review_test.sh"
expect "glass warm review: every group of the test has a refusal row here" 0 "^none missing$" sh -c 'out=; for g in $(sed -n "s/^# Usage: .*groups: //p" "$1/glass_warm_review_test.sh"); do grep -q "fails the $g group" "$1/tools_test.sh" || out="$out $g"; done; echo "${out:-none missing}"' _ "$here"
# The preview-thirds review test (tools/preview_thirds_review_test.sh): an unknown group is refused, and a
# directory without the change's delta spec fails the spec group.
expect "preview thirds review: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/preview_thirds_review_test.sh" nope
mkdir -p "$work/preview_thirds_review"
expect "preview thirds review: a directory without the delta spec fails the spec group" 1 "^fail: the plugin-host delta spec does not say: " sh -c 'cd "$1" && sh "$2" spec' _ "$work/preview_thirds_review" "$here/preview_thirds_review_test.sh"

# Every group the Glass warm docs test lists has its refusal row above.
expect "glass warm docs: every group of the test has a refusal row here" 0 "^none missing$" sh -c 'out=; for g in $(sed -n "s/^# Usage: .*groups: //p" "$1/glass_warm_docs_test.sh"); do grep -q "fails the $g group" "$1/tools_test.sh" || out="$out $g"; done; echo "${out:-none missing}"' _ "$here"

# The typed test programs (tools/rbs_tests_test.sh): the groups that need no
# compile. The groups that compile (unwidened-*, strict) use the real toolchain,
# which this test does not have, and are run by hand; the group wired of the
# test checks that every other group has its case here.
expect "rbs tests: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/rbs_tests_test.sh" nope
expect "rbs tests: the bench group passes" 0 "^ok   rbs tests: bench$" sh -c 'cd "$1" && sh tools/rbs_tests_test.sh bench' _ "$here/.."
expect "rbs tests: the sign-domain group passes" 0 "^ok   rbs tests: sign-domain$" sh -c 'cd "$1" && sh tools/rbs_tests_test.sh sign-domain' _ "$here/.."
expect "rbs tests: the sign-adapters group passes" 0 "^ok   rbs tests: sign-adapters$" sh -c 'cd "$1" && sh tools/rbs_tests_test.sh sign-adapters' _ "$here/.."
expect "rbs tests: the sign-use group passes" 0 "^ok   rbs tests: sign-use$" sh -c 'cd "$1" && sh tools/rbs_tests_test.sh sign-use' _ "$here/.."
expect "rbs tests: the sign-editor-ae group passes" 0 "^ok   rbs tests: sign-editor-ae$" sh -c 'cd "$1" && sh tools/rbs_tests_test.sh sign-editor-ae' _ "$here/.."
expect "rbs tests: the sign-editor-f group passes" 0 "^ok   rbs tests: sign-editor-f$" sh -c 'cd "$1" && sh tools/rbs_tests_test.sh sign-editor-f' _ "$here/.."
expect "rbs tests: the sign-editor-gz group passes" 0 "^ok   rbs tests: sign-editor-gz$" sh -c 'cd "$1" && sh tools/rbs_tests_test.sh sign-editor-gz' _ "$here/.."
expect "rbs tests: the sign-lint group passes" 0 "^ok   rbs tests: sign-lint$" sh -c 'cd "$1" && sh tools/rbs_tests_test.sh sign-lint' _ "$here/.."
expect "rbs tests: the untyped group passes" 0 "^ok   rbs tests: untyped$" sh -c 'cd "$1" && sh tools/rbs_tests_test.sh untyped' _ "$here/.."
expect "rbs tests: the docs-rule group passes" 0 "^ok   rbs tests: docs-rule$" sh -c 'cd "$1" && sh tools/rbs_tests_test.sh docs-rule' _ "$here/.."
expect "rbs tests: the widen-scope group passes" 0 "^ok   rbs tests: widen-scope$" sh -c 'cd "$1" && sh tools/rbs_tests_test.sh widen-scope' _ "$here/.."
expect "rbs tests: the strict-scope group passes" 0 "^ok   rbs tests: strict-scope$" sh -c 'cd "$1" && sh tools/rbs_tests_test.sh strict-scope' _ "$here/.."
expect "rbs tests: the deferred group passes" 0 "^ok   rbs tests: deferred$" sh -c 'cd "$1" && sh tools/rbs_tests_test.sh deferred' _ "$here/.."
expect "rbs tests: the figures group passes" 0 "^ok   rbs tests: figures$" sh -c 'cd "$1" && sh tools/rbs_tests_test.sh figures' _ "$here/.."
expect "rbs tests: the generated group passes" 0 "^ok   rbs tests: generated$" sh -c 'cd "$1" && sh tools/rbs_tests_test.sh generated' _ "$here/.."

# The job pool (tools/job_pool.sh) the self-contained cases run through, so
# make tools-test finishes within the ten minutes a verify may take: an unknown
# group is refused, and each group passes.
expect "job pool: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/job_pool_test.sh" nope
expect "job pool: the fits group passes" 0 "^ok   job pool: fits$" sh "$here/job_pool_test.sh" fits
expect "job pool: the order group passes" 0 "^ok   job pool: order$" sh "$here/job_pool_test.sh" order
expect "job pool: the bounded group passes" 0 "^ok   job pool: bounded$" sh "$here/job_pool_test.sh" bounded
expect "job pool: the status group passes" 0 "^ok   job pool: status$" sh "$here/job_pool_test.sh" status
expect "job pool: the timed group passes" 0 "^ok   job pool: timed$" sh "$here/job_pool_test.sh" timed

# The toolchain on the PATH of the test scripts of the change
# compile-root-cause (tools/toolchain_path_test.sh): each runs alone, as the
# proof of tdd runs it, and its archived task commands say so. An unknown
# group is refused, and each group passes.
expect "toolchain path: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/toolchain_path_test.sh" nope
expect "toolchain path: the compile-root-cause group passes" 0 "^ok   toolchain path: compile-root-cause$" sh "$here/toolchain_path_test.sh" compile-root-cause
expect "toolchain path: the narrow-loads group passes" 0 "^ok   toolchain path: narrow-loads$" sh "$here/toolchain_path_test.sh" narrow-loads
expect "toolchain path: the balloon-fixes group passes" 0 "^ok   toolchain path: balloon-fixes$" sh "$here/toolchain_path_test.sh" balloon-fixes
expect "toolchain path: the runner-shards group passes" 0 "^ok   toolchain path: runner-shards$" sh "$here/toolchain_path_test.sh" runner-shards
expect "toolchain path: the seed-reruns group passes" 0 "^ok   toolchain path: seed-reruns$" sh "$here/toolchain_path_test.sh" seed-reruns
expect "toolchain path: the commands group passes" 0 "^ok   toolchain path: commands$" sh "$here/toolchain_path_test.sh" commands

# The readme-demo test (tools/readme_demo_test.sh): an unknown group is
# refused, and the recording script refuses to record, running no ruby-lsp,
# without ruby-lsp, the renderer, or a built carat.
expect "readme demo: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/readme_demo_test.sh" nope
expect "readme demo: the refusals group passes" 0 '^ok   readme demo: refusals$' sh "$here/readme_demo_test.sh" refusals
expect "readme demo: the readme group passes" 0 '^ok   readme demo: readme$' sh "$here/readme_demo_test.sh" readme
expect "readme demo: the docs group passes" 0 '^ok   readme demo: docs$' sh "$here/readme_demo_test.sh" docs
expect "readme demo: the copy group passes" 0 '^ok   readme demo: copy$' sh "$here/readme_demo_test.sh" copy
expect "readme demo: the gif group passes" 0 '^ok   readme demo: gif$' sh "$here/readme_demo_test.sh" gif
expect "readme demo: the gif-clean group passes" 0 '^ok   readme demo: gif-clean$' sh "$here/readme_demo_test.sh" gif-clean
expect "readme demo: the copy-nested group passes" 0 '^ok   readme demo: copy-nested$' sh "$here/readme_demo_test.sh" copy-nested
expect "readme demo: the docs-branch group passes" 0 '^ok   readme demo: docs-branch$' sh "$here/readme_demo_test.sh" docs-branch
expect "readme demo: the gif-clean-own group passes" 0 '^ok   readme demo: gif-clean-own$' sh "$here/readme_demo_test.sh" gif-clean-own
expect "readme demo: the privacy group passes" 0 '^ok   readme demo: privacy$' sh "$here/readme_demo_test.sh" privacy
expect "readme demo: the gif-clean-utf8 group passes" 0 '^ok   readme demo: gif-clean-utf8$' sh "$here/readme_demo_test.sh" gif-clean-utf8
expect "readme demo: the pr-groups group passes" 0 '^ok   readme demo: pr-groups$' sh "$here/readme_demo_test.sh" pr-groups
expect "readme demo: the pr-claims group passes" 0 '^ok   readme demo: pr-claims$' sh "$here/readme_demo_test.sh" pr-claims
expect "readme demo: the design-gif group passes" 0 '^ok   readme demo: design-gif$' sh "$here/readme_demo_test.sh" design-gif
expect "readme demo: the pr-tdd group passes" 0 '^ok   readme demo: pr-tdd$' sh "$here/readme_demo_test.sh" pr-tdd

# The scanner reads bytes in the C locale (tools/scan_locale_test.sh): a
# range of invalid UTF-8 bytes, a failing step, and the pull request scan.
expect "scan locale: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/scan_locale_test.sh" nope
expect "scan locale: the bytes group passes" 0 "^ok   scan locale: bytes$" sh "$here/scan_locale_test.sh" bytes
expect "scan locale: the steps group passes" 0 "^ok   scan locale: steps$" sh "$here/scan_locale_test.sh" steps
expect "scan locale: the pr-failure group passes" 0 "^ok   scan locale: pr-failure$" sh "$here/scan_locale_test.sh" pr-failure
expect "scan locale: the pr-locale group passes" 0 "^ok   scan locale: pr-locale$" sh "$here/scan_locale_test.sh" pr-locale
expect "scan locale: the docs group passes" 0 "^ok   scan locale: docs$" sh "$here/scan_locale_test.sh" docs
expect "scan locale: the backlog group passes" 0 "^ok   scan locale: backlog$" sh "$here/scan_locale_test.sh" backlog

# The change tools-test-speed (tools/tools_speed_test.sh): the tools tests keep off
# the real build stamp, TOOLS_TEST_ONLY scopes a run, and an unknown group is refused.
expect "tools speed: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/tools_speed_test.sh" nope
expect "tools speed: the stamp group passes" 0 "^ok   tools speed: stamp$" sh "$here/tools_speed_test.sh" stamp
expect "tools speed: the filter group passes" 0 "^ok   tools speed: filter$" sh "$here/tools_speed_test.sh" filter
expect "tools speed: the scope-map group passes" 0 "^ok   tools speed: scope-map$" sh "$here/tools_speed_test.sh" scope-map
expect "tools speed: the scope-all group passes" 0 "^ok   tools speed: scope-all$" sh "$here/tools_speed_test.sh" scope-all
expect "tools speed: the changed group passes" 0 "^ok   tools speed: changed$" sh "$here/tools_speed_test.sh" changed
expect "tools speed: the full group passes" 0 "^ok   tools speed: full$" sh "$here/tools_speed_test.sh" full
expect "tools speed: the contributor group passes" 0 "^ok   tools speed: contributor$" sh "$here/tools_speed_test.sh" contributor
expect "tools speed: the scoped-docs group passes" 0 "^ok   tools speed: scoped-docs$" sh "$here/tools_speed_test.sh" scoped-docs
expect "tools speed: the times group passes" 0 "^ok   tools speed: times$" sh "$here/tools_speed_test.sh" times
expect "tools speed: the workflow-shards group passes" 0 "^ok   tools speed: workflow-shards$" sh "$here/tools_speed_test.sh" workflow-shards
expect "tools speed: the design group passes" 0 "^ok   tools speed: design$" sh "$here/tools_speed_test.sh" design
expect "tools speed: the order group passes" 0 "^ok   tools speed: order$" sh "$here/tools_speed_test.sh" order
expect "tools speed: the order-slices group passes" 0 "^ok   tools speed: order-slices$" sh "$here/tools_speed_test.sh" order-slices
expect "tools speed: the wired group passes" 0 "^ok   tools speed: wired$" sh "$here/tools_speed_test.sh" wired
expect "tools speed: the workflow-empty group passes" 0 "^ok   tools speed: workflow-empty$" sh "$here/tools_speed_test.sh" workflow-empty

# What a case sees of the scoping: none of it (tools/tools_speed_test.sh env).
section env_check
expect "tools-test: a case sees no TOOLS_TEST_ONLY, TOOLS_TEST_LIST, or TOOLS_TEST_TIMES" 0 '^none none none$' sh -c 'echo "${TOOLS_TEST_ONLY:-none} ${TOOLS_TEST_LIST:-none} ${TOOLS_TEST_TIMES:-none}"'
expect "tools speed: the env group passes" 0 "^ok   tools speed: env$" sh "$here/tools_speed_test.sh" env
expect "tools speed: the rows group passes" 0 "^ok   tools speed: rows$" sh "$here/tools_speed_test.sh" rows

# The tools tests the way CI runs them (tools/tools_ci.sh, make tools-test-ci).
expect "tools speed: the ci-source group passes" 0 "^ok   tools speed: ci-source$" sh "$here/tools_speed_test.sh" ci-source
expect "tools speed: the ci-real-spinel group passes" 0 "^ok   tools speed: ci-real-spinel$" sh "$here/tools_speed_test.sh" ci-real-spinel
expect "tools speed: the ci-fixture group passes" 0 "^ok   tools speed: ci-fixture$" sh "$here/tools_speed_test.sh" ci-fixture
expect "tools speed: the ci-shallow group passes" 0 "^ok   tools speed: ci-shallow$" sh "$here/tools_speed_test.sh" ci-shallow
expect "tools speed: the ci-docs group passes" 0 "^ok   tools speed: ci-docs$" sh "$here/tools_speed_test.sh" ci-docs
expect "tools speed: the ci-make-env group passes" 0 "^ok   tools speed: ci-make-env$" sh "$here/tools_speed_test.sh" ci-make-env
expect "tools speed: the ci-env group passes" 0 "^ok   tools speed: ci-env$" sh "$here/tools_speed_test.sh" ci-env
expect "tools speed: the ci-trap group passes" 0 "^ok   tools speed: ci-trap$" sh "$here/tools_speed_test.sh" ci-trap
expect "tools speed: the scope-deleted group passes" 0 "^ok   tools speed: scope-deleted$" sh "$here/tools_speed_test.sh" scope-deleted
expect "tools speed: the times-relative group passes" 0 "^ok   tools speed: times-relative$" sh "$here/tools_speed_test.sh" times-relative
expect "tools speed: the stamp-trap group passes" 0 "^ok   tools speed: stamp-trap$" sh "$here/tools_speed_test.sh" stamp-trap
expect "tools speed: the scope-empty group passes" 0 "^ok   tools speed: scope-empty$" sh "$here/tools_speed_test.sh" scope-empty
expect "tools speed: the ci-trap-fg group passes" 0 "^ok   tools speed: ci-trap-fg$" sh "$here/tools_speed_test.sh" ci-trap-fg
expect "tools speed: the stamp-lock group passes" 0 "^ok   tools speed: stamp-lock$" sh "$here/tools_speed_test.sh" stamp-lock
expect "tools speed: the stamp-steal group passes" 0 "^ok   tools speed: stamp-steal$" sh "$here/tools_speed_test.sh" stamp-steal
expect "tools speed: the workflow-shards-bad group passes" 0 "^ok   tools speed: workflow-shards-bad$" sh "$here/tools_speed_test.sh" workflow-shards-bad
expect "tools speed: the design-found group passes" 0 "^ok   tools speed: design-found$" sh "$here/tools_speed_test.sh" design-found
expect "tools speed: the stamp-serial group passes" 0 "^ok   tools speed: stamp-serial$" sh "$here/tools_speed_test.sh" stamp-serial
expect "tools speed: the deferred-served group passes" 0 "^ok   tools speed: deferred-served$" sh "$here/tools_speed_test.sh" deferred-served

# The measurement of the change make-test-workflow (tools/test_timing_test.sh):
# the seconds of each test, make test-one's report, the report and the ranking
# of tools/test_timing.sh, make test-timing, the counts of assertions.
section test_timing
expect "test timing: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/test_timing_test.sh" nope
expect "test timing: the run-times group passes" 0 "^ok   test timing: run-times$" sh "$here/test_timing_test.sh" run-times
expect "test timing: the one-report group passes" 0 "^ok   test timing: one-report$" sh "$here/test_timing_test.sh" one-report
expect "test timing: the report group passes" 0 "^ok   test timing: report$" sh "$here/test_timing_test.sh" report
expect "test timing: the slowest group passes" 0 "^ok   test timing: slowest$" sh "$here/test_timing_test.sh" slowest
expect "test timing: the target group passes" 0 "^ok   test timing: target$" sh "$here/test_timing_test.sh" target
expect "test timing: the counts group passes" 0 "^ok   test timing: counts$" sh "$here/test_timing_test.sh" counts
expect "test timing: the design group passes" 0 "^ok   test timing: design$" sh "$here/test_timing_test.sh" design
# the record of the assertions: no test of the tree has fewer than at the base of the branch
expect "test timing: no test lost an assertion against the base" 0 "^counts: " sh -c 'cd "$1" && sh tools/test_timing.sh counts row' _ "$here/.."

# The up-to-date check of the change make-test-workflow (tools/up_to_date.sh):
# when a compiled binary is current for everything its program loads, and the
# compiles of the Makefile that skip one nothing changed.
section up_to_date
expect "up to date: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/up_to_date_test.sh" nope
expect "up to date: the check group passes" 0 "^ok   up to date: check$" sh "$here/up_to_date_test.sh" check
expect "up to date: the stamp group passes" 0 "^ok   up to date: stamp$" sh "$here/up_to_date_test.sh" stamp
expect "up to date: the test-one group passes" 0 "^ok   up to date: test-one$" sh "$here/up_to_date_test.sh" test-one
expect "up to date: the docs-one group passes" 0 "^ok   up to date: docs-one$" sh "$here/up_to_date_test.sh" docs-one
expect "up to date: the figures-one group passes" 0 "^ok   up to date: figures-one$" sh "$here/up_to_date_test.sh" figures-one
expect "up to date: the dev-compile group passes" 0 "^ok   up to date: dev-compile$" sh "$here/up_to_date_test.sh" dev-compile
expect "up to date: the types-gen-config group passes" 0 "^ok   up to date: types-gen-config$" sh "$here/up_to_date_test.sh" types-gen-config
expect "up to date: the steps group passes" 0 "^ok   up to date: steps$" sh "$here/up_to_date_test.sh" steps
expect "up to date: the docs-makefile group passes" 0 "^ok   up to date: docs-makefile$" sh "$here/up_to_date_test.sh" docs-makefile
expect "up to date: the figures-makefile group passes" 0 "^ok   up to date: figures-makefile$" sh "$here/up_to_date_test.sh" figures-makefile
expect "up to date: the runner-path group passes" 0 "^ok   up to date: runner-path$" sh "$here/up_to_date_test.sh" runner-path
expect "up to date: the single-path group passes" 0 "^ok   up to date: single-path$" sh "$here/up_to_date_test.sh" single-path
expect "up to date: the both-paths group passes" 0 "^ok   up to date: both-paths$" sh "$here/up_to_date_test.sh" both-paths
expect "up to date: the docs-runner group passes" 0 "^ok   up to date: docs-runner$" sh "$here/up_to_date_test.sh" docs-runner
expect "up to date: the figures-runner group passes" 0 "^ok   up to date: figures-runner$" sh "$here/up_to_date_test.sh" figures-runner
expect "up to date: the guard-key group passes" 0 "^ok   up to date: guard-key$" sh "$here/up_to_date_test.sh" guard-key

# The faster suite of the change make-test-workflow (tools/suite_faster_test.sh):
# the row that fails when the assertions of a test dropped against the record,
# and each gain the design names for the tools tests, the generators check,
# and the test run.
section suite_faster
expect "suite faster: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/suite_faster_test.sh" nope
expect "suite faster: the counts-row group passes" 0 "^ok   suite faster: counts-row$" sh "$here/suite_faster_test.sh" counts-row
expect "suite faster: the tools-gain group passes" 0 "^ok   suite faster: tools-gain$" sh "$here/suite_faster_test.sh" tools-gain
expect "suite faster: the generators-gain group passes" 0 "^ok   suite faster: generators-gain$" sh "$here/suite_faster_test.sh" generators-gain
expect "suite faster: the harness-gain group passes" 0 "^ok   suite faster: harness-gain$" sh "$here/suite_faster_test.sh" harness-gain
expect "suite faster: the deferred-frame group passes" 0 "^ok   suite faster: deferred-frame$" sh "$here/suite_faster_test.sh" deferred-frame
expect "suite faster: the generators-owner group passes" 0 "^ok   suite faster: generators-owner$" sh "$here/suite_faster_test.sh" generators-owner
expect "suite faster: the generators-takeover group passes" 0 "^ok   suite faster: generators-takeover$" sh "$here/suite_faster_test.sh" generators-takeover
expect "suite faster: the deferred-stamps group passes" 0 "^ok   suite faster: deferred-stamps$" sh "$here/suite_faster_test.sh" deferred-stamps
expect "suite faster: the gitconfig-count group passes" 0 "^ok   suite faster: gitconfig-count$" sh "$here/suite_faster_test.sh" gitconfig-count
expect "suite faster: the generators-nopid group passes" 0 "^ok   suite faster: generators-nopid$" sh "$here/suite_faster_test.sh" generators-nopid
expect "suite faster: the gitconfig-zeros group passes" 0 "^ok   suite faster: gitconfig-zeros$" sh "$here/suite_faster_test.sh" gitconfig-zeros
expect "suite faster: the generators-staleclaim group passes" 0 "^ok   suite faster: generators-staleclaim$" sh "$here/suite_faster_test.sh" generators-staleclaim
expect "suite faster: the generators-reapclaim group passes" 0 "^ok   suite faster: generators-reapclaim$" sh "$here/suite_faster_test.sh" generators-reapclaim
expect "suite faster: the generators-pidreuse group passes" 0 "^ok   suite faster: generators-pidreuse$" sh "$here/suite_faster_test.sh" generators-pidreuse

# The workflow's own steps of the change make-test-workflow
# (tools/workflow_steps_test.sh): the proposals with their seconds per
# delivery, the documented commands, and the approval each change to
# deliver.js or tools/workflow.sh waits for.
section workflow_steps
expect "workflow steps: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/workflow_steps_test.sh" nope
expect "workflow steps: the proposals group passes" 0 "^ok   workflow steps: proposals$" sh "$here/workflow_steps_test.sh" proposals
expect "workflow steps: the docs-commands group passes" 0 "^ok   workflow steps: docs-commands$" sh "$here/workflow_steps_test.sh" docs-commands
expect "workflow steps: the approved-or-deferred group passes" 0 "^ok   workflow steps: approved-or-deferred$" sh "$here/workflow_steps_test.sh" approved-or-deferred

# The change grep-speed (tools/grep_speed_test.sh): the figures its design records for the grep
# picker and for a paste into the command line, and the budgets that follow them.
expect "grep speed: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/grep_speed_test.sh" nope
expect "grep speed: the grep-before group passes" 0 "^ok   grep speed: grep-before$" sh "$here/grep_speed_test.sh" grep-before
expect "grep speed: the grep-after group passes" 0 "^ok   grep speed: grep-after$" sh "$here/grep_speed_test.sh" grep-after
expect "grep speed: the paste-scenario group passes" 0 "^ok   grep speed: paste-scenario$" sh "$here/grep_speed_test.sh" paste-scenario
expect "grep speed: the paste-after group passes" 0 "^ok   grep speed: paste-after$" sh "$here/grep_speed_test.sh" paste-after
expect "grep speed: the budget-order group passes" 0 "^ok   grep speed: budget-order$" sh "$here/grep_speed_test.sh" budget-order
expect "grep speed: the usage-groups group passes" 0 "^ok   grep speed: usage-groups$" sh "$here/grep_speed_test.sh" usage-groups
expect "grep speed: the rows-run group passes" 0 "^ok   grep speed: rows-run$" sh "$here/grep_speed_test.sh" rows-run
expect "grep speed: the budgets-comment group passes" 0 "^ok   grep speed: budgets-comment$" sh "$here/grep_speed_test.sh" budgets-comment
expect "grep speed: the conventions-paste group passes" 0 "^ok   grep speed: conventions-paste$" sh "$here/grep_speed_test.sh" conventions-paste
expect "grep speed: the deferred-budget group passes" 0 "^ok   grep speed: deferred-budget$" sh "$here/grep_speed_test.sh" deferred-budget
expect "grep speed: the closed-change group passes" 0 "^ok   grep speed: closed-change$" sh "$here/grep_speed_test.sh" closed-change
expect "grep speed: the retuned-budget group passes" 0 "^ok   grep speed: retuned-budget$" sh "$here/grep_speed_test.sh" retuned-budget

# The deferred change (tools/deferred_test.sh): what the guard refuses above the merger's message file.
expect "deferred: an unknown group is refused" 2 "^unknown group: nope$" sh "$here/deferred_test.sh" nope
expect "deferred: the guard-message-parents group passes" 0 "^ok   deferred: guard-message-parents$" sh "$here/deferred_test.sh" guard-message-parents
expect "deferred: the guard-message-docs group passes" 0 "^ok   deferred: guard-message-docs$" sh "$here/deferred_test.sh" guard-message-docs
expect "deferred: the guard-tmp-ancestor group passes" 0 "^ok   deferred: guard-tmp-ancestor$" sh "$here/deferred_test.sh" guard-tmp-ancestor
expect "deferred: the tasks-docs group passes" 0 "^ok   deferred: tasks-docs$" sh "$here/deferred_test.sh" tasks-docs
expect "deferred: the controller-tasks-opened group passes" 0 "^ok   deferred: controller-tasks-opened$" sh "$here/deferred_test.sh" controller-tasks-opened
expect "deferred: the tasks-test-pertask group passes" 0 "^ok   deferred: tasks-test-pertask$" sh "$here/deferred_test.sh" tasks-test-pertask
expect "deferred: the concurrency-clause group passes" 0 "^ok   deferred: concurrency-clause$" sh "$here/deferred_test.sh" concurrency-clause
expect "deferred: the fiber-comments group passes" 0 "^ok   deferred: fiber-comments$" sh "$here/deferred_test.sh" fiber-comments

settle_pool
if [ -n "$only" ]; then
  echo "scoped to: $only (ran groups:$ran; $skipped rows of other groups not run)"
fi
if [ -n "$only" ] && [ "$total" -eq 0 ]; then
  # a group the map knows (a new tools test script) that no row runs
  echo "no row runs group: $only"
  exit 1
fi
if [ -n "$list_mode" ]; then
  echo "$total rows listed"
  exit 0
fi
echo "$passed/$total passed"
test "$passed" -eq "$total"

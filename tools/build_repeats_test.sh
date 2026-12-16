#!/bin/sh
# Tests the build-repeats change: make's compiles that print Spinel's
# unresolved-call warnings, the stage lists without diagnose, the tests
# run 4 at a time, the second CI job, and the analysis regression guard,
# with the figures and the words its design and docs record.
# Usage: sh tools/build_repeats_test.sh [GROUP...]   with no group, every group runs;
# groups: unresolved-dev unresolved-others stages workflow-stages diagnose-docs
#   tests-order tests-four tests-docs ci-jobs ci-job-setup ci-docs budget-ratio budget-bounds
#   metrics-fields baseline-analysis budget-memory budget-figures review-test-files-dir review-ratio-repeat
#   review-repeat-strict review-ratio-comment review-generators-ratio review-tools-rows verify-retired
# Run from the repository root or anywhere: it finds the repository from its own path.
set -u
# A stub toolchain's slots are no measure of the editor's: its compiles of the
# real roots are held by no row of tools/escape_budget.txt.
export ESCAPE_BUDGET=/dev/null
export CARAT_TOOLS_TEST=1
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-build-repeats-test.XXXXXX")
trap 'rm -rf "$work"' EXIT

# same NAME WANT GOT: report a difference between two texts.
same() {
  if [ "$2" != "$3" ]; then
    echo "fail: $1"
    printf 'wanted: %s\n' "$2"
    printf 'got:    %s\n' "$3"
    fail=1
  fi
}

# stub_toolchain: a stub spin, spinel, and spinel-doctor under $work/tc,
# which make's PATH puts first. The stub spinel writes its -o file, prints
# the timing lines of a report when SP_TIMING is set (an_cls_facts of
# STUB_CLS_MS milliseconds, analysis of STUB_ANALYSIS_MS), and prints one
# unresolved-call warning, the line Spinel prints for it, only when both
# SPINEL_WARN_UNRESOLVED and STUB_UNRESOLVED are set, as the real compiler
# prints it only when asked.
stub_toolchain() {
  tc="$work/tc"
  mkdir -p "$tc/bin" "$tc/out"
  cat > "$tc/bin/spinel" <<'STUB'
#!/bin/sh
out=
all="$*"
# STUB_REFUSE_STRICT: refuse the whole compile for --strict-rbs, as Spinel does
# for an error anywhere: one error line, nothing written, status 1.
if [ -n "${STUB_REFUSE_STRICT:-}" ]; then
  for a in "$@"; do
    if [ "$a" = --strict-rbs ]; then
      echo 'spinel: x.rb:1: --strict-rbs: a stub error' >&2
      exit 1
    fi
  done
fi
while [ $# -gt 0 ]; do [ "$1" = -o ] && out=$2; shift; done
[ -n "$out" ] && { : > "$out"; chmod +x "$out"; }
analysis=${STUB_ANALYSIS_MS:-1000}
case $out in
  *.repeat*)
    : > "${STUB_OUT:-.}/repeat-ran"
    echo "$all" > "${STUB_OUT:-.}/repeat-args"
    analysis=${STUB_REPEAT_ANALYSIS_MS:-$analysis} ;;
esac
[ -n "${SP_TIMING:-}" ] && printf 'spinel-timing: phase=an_cls_facts ms=%s\nspinel-timing: phase=analysis ms=%s\nspinel-timing: phase=analysis_renarrow rounds=0\n' "${STUB_CLS_MS:-1000}" "$analysis" >&2
if [ -n "${SPINEL_WARN_UNRESOLVED:-}" ] && [ -n "${STUB_UNRESOLVED:-}" ]; then
  echo 'spinel: x.rb:1: warning: unresolved call `frob` on a stub receiver' >&2
fi
exit 0
STUB
  cat > "$tc/bin/spin" <<'STUB'
#!/bin/sh
[ "$1" = build ] && [ "${2:-}" = carat-gen-config ] && exec spinel bin/carat-gen-config.rb -o "$STUB_OUT/gen-config"
[ "$1" = build ] && exec spinel bin/carat.rb -o "$STUB_OUT/carat"
exit 0
STUB
  cat > "$tc/bin/spinel-doctor" <<'STUB'
#!/bin/sh
echo "spinel-doctor: clean"
STUB
  chmod +x "$tc/bin/spinel" "$tc/bin/spin" "$tc/bin/spinel-doctor"
}

# stub_make TARGET [VAR=VALUE...]: the repository's make TARGET on the stubs.
stub_make() {
  target=$1
  shift
  env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL STUB_OUT="$tc/out" "$@" make -s --no-print-directory -C "$repo" \
    PREFIX="$tc" DEV_BIN="$tc/out/dev" TEST_BIN="$tc/out/run_all" BUILD_LOG="$tc/out/release.log" \
    DIAGNOSE_LOG="$tc/out/warnings.log" GEN_CONFIG_LOG="$tc/out/gen-config.log" ONE_DIR="$tc/out/one" \
    BUILD_BINS="$tc/out/carat" BUILD_STAMP="$tc/out/build.stamp" GEN_CONFIG_BIN="$tc/out/gen-config" "$target"
}

# status_of TARGET [VAR=VALUE...]: the exit status of stub_make, its output
# in $work/out.
status_of() {
  stub_make "$@" > "$work/out" 2>&1
  return $?
}

# fails_unresolved NAME TARGET [VAR=VALUE...]: the target fails on the
# unresolved warning and says the summary line of its label.
fails_unresolved() {
  name=$1
  label=$2
  shift 2
  status_of "$@" STUB_UNRESOLVED=1
  same "$name: fails on an unresolved warning" 2 "$?"
  # make test-build compiles four shards, each of which says its summary
  n=1
  [ "$label" = test-build ] && n=4
  same "$name: says its summary" "$n" "$(grep -c "^$label: Spinel printed 1 warning" "$work/out")"
}

# passes_clean NAME TARGET [VAR=VALUE...]: the target passes when Spinel
# prints no unresolved warning.
passes_clean() {
  name=$1
  shift
  status_of "$@"
  same "$name: passes without an unresolved warning" 0 "$?"
}

# group_unresolved_dev: dev-build and test-build compile with
# SPINEL_WARN_UNRESOLVED=1, so an unresolved warning fails them, and a
# compile without one passes.
group_unresolved_dev() {
  stub_toolchain
  fails_unresolved "make dev-build" dev-build dev-build
  fails_unresolved "make test-build" test-build test-build
  passes_clean "make dev-build" dev-build
  passes_clean "make test-build" test-build
}

# group_unresolved_others: test-one, build, and gen-config compile with
# SPINEL_WARN_UNRESOLVED=1 too, so an unresolved warning fails each of them,
# and a build and a gen-config without one pass.
group_unresolved_others() {
  stub_toolchain
  fails_unresolved "make test-one" test-one test-one T=test/lint.rb
  fails_unresolved "make build" build build
  fails_unresolved "make gen-config" gen-config gen-config
  passes_clean "make build" build
  passes_clean "make gen-config" gen-config
}

# words_of VAR: the words the Makefile's line "VAR := ..." holds.
words_of() {
  sed -n "s/^$1 := //p" "$repo/Makefile"
}

# has_word WORD WORDS...: whether the word is one of the words.
has_word() {
  w=$1
  shift
  for x in "$@"; do [ "$x" = "$w" ] && return 0; done
  return 1
}

# group_stages: diagnose is in neither stage list, so the push, make check,
# and the workflow's verify do not analyze every root again, and make
# diagnose and make diagnose-one stay, as targets to run by hand.
group_stages() {
  # shellcheck disable=SC2046
  has_word diagnose $(words_of FAST_STAGES)
  same "FAST_STAGES holds no diagnose" 1 "$?"
  # shellcheck disable=SC2046
  has_word diagnose $(words_of CHECK_STAGES)
  same "CHECK_STAGES holds no diagnose" 1 "$?"
  # shellcheck disable=SC2046
  has_word tools-test $(words_of FAST_STAGES)
  same "FAST_STAGES keeps tools-test" 0 "$?"
  same "make stages prints no diagnose" 0 "$(make -s --no-print-directory -C "$repo" stages | tr ' ' '\n' | grep -c -x diagnose)"
  same "the diagnose target stays" 1 "$(grep -c '^diagnose:$' "$repo/Makefile")"
  same "the diagnose-one target stays" 1 "$(grep -c '^diagnose-one:$' "$repo/Makefile")"
  phony=$(sed -n 's/^\.PHONY: //p' "$repo/Makefile")
  # shellcheck disable=SC2086
  has_word diagnose $phony
  same "diagnose stays phony" 0 "$?"
  # shellcheck disable=SC2086
  has_word diagnose-one $phony
  same "diagnose-one stays phony" 0 "$?"
}

# git_q ARG...: git with an identity, for the repositories the groups build.
git_q() { git -c user.name=Claude -c user.email=noreply@anthropic.com -c init.defaultBranch=main "$@"; }

# stages_of PATH: what tools/workflow.sh stages prints for a diff that
# touches the one PATH, in a repository of its own.
stages_of() {
  d="$work/stages-repo"
  rm -rf "$d"
  mkdir -p "$d"
  (
    cd "$d" || exit 1
    git_q init -q
    echo base > README
    git_q add -A
    git_q commit -q -m "chore: base"
    git_q tag base
    mkdir -p "$(dirname "$1")"
    echo x > "$1"
    git_q add -A
    git_q commit -q -m "chore: touch"
    BASE=base sh "$here/workflow.sh" stages
  )
}

# group_workflow_stages: the stages tools/workflow.sh names for a code
# change, which the workflow's verify runs one by one, are the fast stages
# without diagnose.
group_workflow_stages() {
  same "a carat change names the fast stages without diagnose" \
    "build docs-lint dev-build test-build test-run bench-budget metrics tools-test gates" "$(stages_of carat/x.rb)"
  same "a test change names them too" \
    "build docs-lint dev-build test-build test-run bench-budget metrics tools-test gates" "$(stages_of test/x.rb)"
  same "make stages and the workflow's list agree on the stages after build" \
    "$(make -s --no-print-directory -C "$repo" stages)" "$(stages_of carat/x.rb | sed 's/^build //')"
  same "the header of tools/workflow.sh names no diagnose stage" 0 "$(sed -n '1,/^set -u/p' "$here/workflow.sh" | grep -c 'diagnose')"
}

# change_file NAME: the path of NAME in the change build-repeats, open or
# archived.
change_file() {
  for dir in "$repo/openspec/changes/build-repeats" "$repo"/openspec/changes/archive/*-build-repeats; do
    [ -f "$dir/$1" ] && { echo "$dir/$1"; return 0; }
  done
  echo "$repo/openspec/changes/build-repeats/$1"
}

# section FILE HEADING: the lines of the section the heading starts, up to
# the next heading of its level.
section() {
  awk -v h="## $2" '$0 == h { on = 1; next } /^## / { on = 0 } on' "$1"
}

# group_diagnose_docs: the design records why each leg of make diagnose is
# covered, with the seconds of verify before and after at d6d4a5f0 and the
# load of the machine, and docs/conventions.md says the new rule.
group_diagnose_docs() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  sec=$(section "$design" 'Fold diagnose into the compiles (task 2)')
  for leg in 'unsupported constructs' 'unresolved calls' 'the build leg' 'the inference leg' 'the advice leg' 'the behavior leg'; do
    same "the design covers $leg" 1 "$(printf '%s\n' "$sec" | grep -c "^- $leg: .\{20,\}")"
  done
  same "the design records the seconds of verify before" 1 "$(printf '%s\n' "$sec" | grep -c '^- verify before: .*[0-9][0-9]* s.*d6d4a5f0')"
  same "the design records the seconds of verify after" 1 "$(printf '%s\n' "$sec" | grep -c '^- verify after: .*[0-9][0-9]* s.*d6d4a5f0')"
  same "the design names the load beside the figures" 1 "$(printf '%s\n' "$sec" | grep -c '^- load: .*load average')"
  conv="$repo/docs/conventions.md"
  same "conventions says the compiles set SPINEL_WARN_UNRESOLVED" 1 "$(grep -c 'SPINEL_WARN_UNRESOLVED' "$conv")"
  same "conventions says make diagnose is in no stage" 1 "$(grep -c 'make diagnose.* runs in no stage' "$conv")"
  same "conventions no longer says make check runs diagnose" 0 "$(grep -c 'make check. also skips the build leg' "$conv")"
  same "conventions says CI leaves out one stage" 0 "$(grep -c 'why CI leaves out two' "$conv")"
  same "conventions names no diagnose among CI's left-out stages" 0 "$(grep -c "stages but diagnose" "$conv")"
}

# stub_tests: a repository of its own under $work/rt with the snapshots of
# five stub tests and a stub runner that behaves by the name it is given:
# slow waits (when STUB_PEER is set) until fast has started, so it passes
# only when two tests run at once, and says so when it waited in vain; fast
# marks its start; mid sleeps a second; bad exits 1 with other output than
# its snapshot; drift exits 0 with other output; nosnap has no snapshot.
# The stub also counts the runs at the same time in $STUB_DIR/seen.PID and
# notes its own process id in $STUB_DIR/pid.NAME; any other name sleeps two
# seconds and passes.
stub_tests() {
  rt="$work/rt"
  rm -rf "$rt"
  mkdir -p "$rt/test" "$rt/bin" "$rt/state"
  for n in slow fast mid bad drift; do printf '%s ok\n' "$n" > "$rt/test/$n.rb.expected"; done
  cat > "$rt/bin/stub" <<'STUB'
#!/bin/sh
name=$1
d=$STUB_DIR
: > "$d/running.$$"
echo "$$" > "$d/pid.$name"
[ -d build/test-files ] && : > "$d/dir.$name"
ls "$d" | grep -c '^running\.' > "$d/seen.$$"
case $name in
  slow)
    if [ -n "${STUB_PEER:-}" ]; then
      n=0
      while [ ! -f "$d/fast.started" ] && [ "$n" -lt 5 ]; do sleep 1; n=$((n + 1)); done
      if [ ! -f "$d/fast.started" ]; then echo "slow: no peer"; rm -f "$d/running.$$"; exit 1; fi
    fi
    echo "slow ok" ;;
  fast) : > "$d/fast.started"; echo "fast ok" ;;
  mid) sleep 1; echo "mid ok" ;;
  bad) echo "boom"; rm -f "$d/running.$$"; exit 1 ;;
  drift) echo "drifted" ;;
  *) sleep 2; echo "$name ok" ;;
esac
rm -f "$d/running.$$"
exit 0
STUB
  chmod +x "$rt/bin/stub"
}

# run_stub_tests [VAR=VALUE...] -- NAME...: tools/run_tests.sh on the stub
# runner for the named stub tests, in the repository of stub_tests, with a
# fresh state directory; the output is in $work/rt.out and the status is
# returned.
run_stub_tests() {
  vars=
  while [ "$1" != -- ]; do vars="$vars $1"; shift; done
  shift
  rm -rf "$rt/state"
  mkdir -p "$rt/state"
  paths=
  for n in "$@"; do paths="$paths test/$n.rb"; done
  # shellcheck disable=SC2086
  (cd "$rt" && env STUB_DIR="$rt/state" $vars sh "$here/run_tests.sh" "$rt/bin/stub" $paths) > "$work/rt.out" 2>&1
}

# stable_out: $work/rt.out without the file times of the diff headers, the
# one thing two runs never print alike.
stable_out() {
  sed 's/^\(  [-+][-+][-+] .*\)\t[0-9][-0-9]* [0-9:.]* [-+0-9]*$/\1/' "$work/rt.out"
}

# group_tests_order: with 4 jobs the lines, the diffs, the summary, and the
# exit status are those of one job, though the first test ends last (slow
# waits for fast, which only a run of two at once lets it see).
group_tests_order() {
  stub_tests
  run_stub_tests RUN_TESTS_JOBS=1 -- slow bad nosnap fast mid drift
  one_status=$?
  one=$(stable_out)
  same "one job: the exit status is 1" 1 "$one_status"
  same "one job: the summary line" "3/6 passed" "$(printf '%s\n' "$one" | tail -1)"
  same "one job: the lines come in the order of the arguments" "slow bad nosnap fast mid drift " \
    "$(printf '%s\n' "$one" | sed -n 's/^\(ok  \|FAIL\) \([a-z]*\)\.rb.*/\2/p' | tr '\n' ' ')"
  same "one job: a failing test shows its diff" 1 "$(printf '%s\n' "$one" | grep -c '^  +drifted$')"
  run_stub_tests RUN_TESTS_JOBS=4 STUB_PEER=1 -- slow bad nosnap fast mid drift
  same "four jobs: the exit status is that of one job" "$one_status" "$?"
  same "four jobs: the output is that of one job, byte for byte" "$one" "$(stable_out)"
}

# max_seen: the most stub tests that were running at the same time.
max_seen() {
  cat "$rt"/state/seen.* | sort -n | tail -1
}

# group_tests_four: without a job count 4 tests run at once, not more, each
# in a process of its own, and RUN_TESTS_JOBS sets another count.
group_tests_four() {
  stub_tests
  for n in t1 t2 t3 t4 t5 t6 t7 t8; do echo "$n ok" > "$rt/test/$n.rb.expected"; done
  run_stub_tests -- t1 t2 t3 t4 t5 t6 t7 t8
  same "eight tests pass" 0 "$?"
  same "eight tests say their summary" "8/8 passed" "$(tail -1 "$work/rt.out")"
  same "4 tests ran at the same time, not more" 4 "$(max_seen)"
  same "every test ran in a process of its own" 8 "$(cat "$rt"/state/pid.t* | sort -u | wc -l | tr -d ' ')"
  run_stub_tests RUN_TESTS_JOBS=2 -- t1 t2 t3 t4
  same "RUN_TESTS_JOBS=2 ran 2 at the same time" 2 "$(max_seen)"
  run_stub_tests RUN_TESTS_JOBS=0 -- t1
  same "RUN_TESTS_JOBS=0 is refused" 1 "$?"
}

# group_tests_docs: the design records the seconds of make test-run before
# and after at d6d4a5f0 with the load of the machine, and docs/conventions.md
# and the Makefile say the 4 tests at once.
group_tests_docs() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  sec=$(section "$design" 'The tests 4 at a time (task 3)')
  same "the design records the seconds of make test-run before" 1 "$(printf '%s\n' "$sec" | grep -c '^- make test-run before: .*[0-9][0-9]* s.*d6d4a5f0')"
  same "the design records the seconds of make test-run after" 1 "$(printf '%s\n' "$sec" | grep -c '^- make test-run after: .*[0-9][0-9]* s.*d6d4a5f0')"
  same "the design names the load beside the figures" 1 "$(printf '%s\n' "$sec" | grep -c '^- load: .*load average')"
  same "the design says the order and the status of one job" 1 "$(printf '%s\n' "$sec" | grep -c '^- order: .\{20,\}')"
  conv="$repo/docs/conventions.md"
  same "conventions says make test-run runs 4 tests at a time" 1 "$(grep -c 'runs 4 tests at a time' "$conv")"
  same "conventions names RUN_TESTS_JOBS" 1 "$(grep -c 'RUN_TESTS_JOBS' "$conv")"
  same "the Makefile's test-run help says 4 at a time" 1 "$(grep -c '^## test-run: .*4 at a time' "$repo/Makefile")"
}

# job_lines FILE JOB: the lines of the job JOB of a workflow, from its
# "  JOB:" line to the next job.
job_lines() {
  awk -v h="  $2:" '$0 == h { on = 1; print; next } /^  [a-z][-a-z]*:$/ { on = 0 } /^[a-z]/ { on = 0 } on' "$1"
}

# group_ci_jobs: ci.yml runs make generators-check in a job of its own,
# generators, and in no other; the job checks runs the rest of the full
# checks; and spin, the required check, only joins them: it runs after both
# whatever they say and fails unless they and the job tools succeeded, so a
# failing generators job still fails the check branch protection requires.
group_ci_jobs() {
  ci="$repo/.github/workflows/ci.yml"
  same "ci.yml runs make generators-check once" 1 "$(grep -c '^        run: make generators-check' "$ci")"
  same "the job generators runs make generators-check" 1 "$(job_lines "$ci" generators | grep -c '^        run: make generators-check')"
  same "the job generators is a job" 1 "$(grep -c '^  generators:$' "$ci")"
  same "the job checks is a job" 1 "$(grep -c '^  checks:$' "$ci")"
  same "the job checks runs no generators-check" 0 "$(job_lines "$ci" checks | grep -c 'run: make generators-check')"
  same "the job spin runs no generators-check" 0 "$(job_lines "$ci" spin | grep -c 'generators-check')"
  same "the job checks still runs make test-build" 1 "$(job_lines "$ci" checks | grep -c '^        run: make test-build$')"
  same "the job generators does not run make test-build" 0 "$(job_lines "$ci" generators | grep -c '^        run: make test-build$')"
  same "the required check spin stays a job" 1 "$(grep -c '^  spin:$' "$ci")"
  spin=$(job_lines "$ci" spin)
  same "spin runs after checks, generators, and tools" 1 "$(printf '%s\n' "$spin" | grep -c '^    needs: \[checks, generators, tools\]$')"
  same "spin runs whatever they say" 1 "$(printf '%s\n' "$spin" | grep -c '^    if: always()$')"
  same "spin fails unless checks succeeded" 1 "$(printf '%s\n' "$spin" | grep -c 'needs[.]checks[.]result')"
  same "spin fails unless generators succeeded" 1 "$(printf '%s\n' "$spin" | grep -c 'needs[.]generators[.]result')"
  same "spin fails unless tools succeeded" 1 "$(printf '%s\n' "$spin" | grep -c 'needs[.]tools[.]result')"
  same "spin checks out and compiles nothing" 0 "$(printf '%s\n' "$spin" | grep -c 'actions/checkout\|run: make')"
}

# step_text FILE JOB NAME: the lines of the step NAME of the job JOB, its
# comments left out, up to the step's last line.
step_text() {
  job_lines "$1" "$2" | awk -v h="      - name: $3" '
    $0 == h { on = 1 }
    on && /^      - name:/ && $0 != h { on = 0 }
    on && /^$/ { on = 0 }
    on && !/^ *#/'
}

# group_ci_job_setup: the job generators has the setup of checks, step for
# step: the checkout, the base's scope decision (tools/ci_scope.sh), the
# toolchain from the same cache and its cold build without Ruby, and the
# doctor that fails unless the ruby every target reaches is the refusing
# stub; its units of C come from the compile cache of checks, read and never
# saved, so the entry checks saves, which holds the units of all three of
# its builds, is never taken by the editor's alone. Every step but the
# checkout and the scope runs only when the scope says so.
group_ci_job_setup() {
  ci="$repo/.github/workflows/ci.yml"
  for name in 'Check out carat' 'Scope' 'Resolve the Spinel commit' 'Restore the toolchain from cache' \
    'Build and install the toolchain without Ruby' 'Doctor'; do
    a=$(step_text "$ci" checks "$name")
    b=$(step_text "$ci" generators "$name")
    if [ -z "$b" ]; then echo "fail: the job generators has no step $name"; fail=1; continue; fi
    same "the step $name is the one of checks" "$a" "$b"
  done
  with_of() { step_text "$ci" "$1" 'Restore the compile cache' | sed -n '/^        with:$/,$p'; }
  same "the compile cache restores the key of checks" "$(with_of checks)" "$(with_of generators)"
  same "the compile cache is only read by generators" 1 "$(step_text "$ci" generators 'Restore the compile cache' | grep -c '^        uses: actions/cache/restore@v4$')"
  same "the job checks still saves the compile cache" 1 "$(step_text "$ci" checks 'Restore the compile cache' | grep -c '^        uses: actions/cache@v4$')"
  same "the job generators sets the optimization level" 1 "$(job_lines "$ci" generators | grep -c '^      TEST_OPT: "0"$')"
  gen=$(job_lines "$ci" generators)
  steps=$(printf '%s\n' "$gen" | grep -c '^      - name:')
  gated=$(printf '%s\n' "$gen" | grep -c "^        if: steps[.]scope[.]outputs[.]run == 'true'")
  same "every step of generators but the checkout and the scope is gated by the scope" "$((steps - 2))" "$gated"
  order=$(printf '%s\n' "$gen" | sed -n 's/^      - name: //p' | tr '\n' ',')
  same "the steps of generators, in order" \
    "Check out carat,Scope,Resolve the Spinel commit,Restore the toolchain from cache,Build and install the toolchain without Ruby,Restore the compile cache,Doctor,Build the editor for the smoke test,Generators," "$order"
}

# group_ci_docs: the design says how the second job reports to the required
# check (spin joins the jobs, whatever they say), why the second job builds
# the editor and only reads the compile cache, and docs/conventions.md and
# the Makefile say the jobs.
group_ci_docs() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  sec=$(section "$design" 'The second CI job (task 4)')
  same "the design names the three jobs" 1 "$(printf '%s\n' "$sec" | grep -c '^- jobs: .*`checks`.*`generators`.*`spin`')"
  same "the design says how the second job reports" 1 "$(printf '%s\n' "$sec" | grep -c '^- reports: .*`needs`.*`always()`.*skipped.\{20,\}')"
  same "the design says why the editor is built in the second job" 1 "$(printf '%s\n' "$sec" | grep -c '^- the editor: .*dev-build.\{20,\}')"
  same "the design says the compile cache is only read" 1 "$(printf '%s\n' "$sec" | grep -c '^- the cache: .*restore.\{20,\}')"
  same "the design says what is not measured here" 1 "$(printf '%s\n' "$sec" | grep -c '^- seconds: .*pull request.\{20,\}')"
  conv="$repo/docs/conventions.md"
  same "conventions says the jobs checks, generators, and tools" 1 "$(grep -c 'three jobs, `checks`, `generators`, and `tools`' "$conv")"
  same "conventions says spin joins them" 1 "$(grep -c 'the required job `spin`, which joins them' "$conv")"
  same "conventions says generators-check runs in the second job" 1 "$(grep -c 'make generators-check. | .*the job .generators. of CI' "$conv")"
  same "the Makefile says CI runs generators-check in a job of its own" 1 "$(grep -c 'CI runs it in the job generators beside the tests' "$repo/Makefile")"
}

# report PIN ROOT: the lines of the phase report SP_TIMING=1 printed for the
# compile of ROOT (carat or runner) at the toolchain PIN, as they were
# printed: the phases the analysis budget and the metrics read and the two
# passes the metrics compare. The d6d4a5f0 reports are those of this
# worktree's make dev-build and make test-build on 2026-12-13; the 5d4a2888
# reports are those of the bump's delivery on 2026-12-11, whose tree held
# less of carat, so their call counts are those of that tree.
report() {
  case "$1 $2" in
    "d6d4a5f0 runner") cat <<'LINES'
spinel-timing: phase=an_cls_facts ms=16302.5
spinel-timing: phase=analysis_fixpoint ms=49260.7 rounds=4
spinel-timing: phase=analysis_renarrow ms=4821.8 rounds=2
spinel-timing: pass=infer_write_types ms=11355.3 calls=26 changed=17
spinel-timing: pass=an_settle_seed_boxes ms=270.9 calls=3 changed=1
spinel-timing: phase=analysis ms=96410.2
LINES
      ;;
    "d6d4a5f0 carat") cat <<'LINES'
spinel-timing: phase=an_cls_facts ms=6888.6
spinel-timing: phase=analysis_fixpoint ms=11095.1 rounds=7
spinel-timing: phase=analysis_renarrow ms=1064.3 rounds=1
spinel-timing: pass=infer_write_types ms=2517.7 calls=14 changed=9
spinel-timing: pass=an_settle_seed_boxes ms=129.9 calls=1 changed=0
spinel-timing: phase=analysis ms=27941.8
LINES
      ;;
    "5d4a2888 runner") cat <<'LINES'
spinel-timing: phase=an_cls_facts ms=19181.6
spinel-timing: phase=analysis_fixpoint ms=351749.8 rounds=4
spinel-timing: phase=analysis_renarrow ms=49550.2 rounds=2
spinel-timing: pass=infer_write_types ms=117881.2 calls=26 changed=17
spinel-timing: pass=an_settle_seed_boxes ms=1173.7 calls=3 changed=1
spinel-timing: phase=analysis ms=541594.4
LINES
      ;;
    "5d4a2888 carat") cat <<'LINES'
spinel-timing: phase=an_cls_facts ms=7410.8
spinel-timing: phase=analysis_fixpoint ms=44099.5 rounds=3
spinel-timing: phase=analysis_renarrow ms=7233.3 rounds=2
spinel-timing: pass=infer_write_types ms=16003.6 calls=20 changed=12
spinel-timing: pass=an_settle_seed_boxes ms=167.8 calls=3 changed=1
spinel-timing: phase=analysis ms=78482.7
LINES
      ;;
  esac
}

# budget PIN KIND ROOT [VAR=VALUE...]: tools/analysis_budget.sh --check with
# the rounds budget of the Makefile (2) and a time warning at 45000 ms over
# the real report of KIND (carat or runner) at PIN, named ROOT in its
# messages, the variables in its environment; the status is the script's and
# its output is in $work/out. The reports are judged for their ratio alone, so
# the line of the pass an_settle_seed_boxes is left out: the roots of those
# days dropped seeds, which the check of tools/seed_reruns_test.sh fails.
budget() {
  pin=$1
  kind=$2
  root=$3
  shift 3
  report "$pin" "$kind" | grep -v an_settle_seed_boxes > "$work/$pin-$kind.timing"
  env "$@" sh "$repo/tools/analysis_budget.sh" --check 2 45000 "$root" "$work/$pin-$kind.timing" > "$work/out" 2>&1
}

# group_budget_ratio: tools/analysis_budget.sh fails a root whose analysis
# milliseconds over its an_cls_facts milliseconds exceed the bound named in
# MAX_RATIO (MAX_RATIO_FOR names a bound of its own for a root), the real
# d6d4a5f0 reports passing and the real 5d4a2888 ones failing, and checks no
# ratio when no bound is named.
group_budget_ratio() {
  budget d6d4a5f0 runner test/runner/run_all.rb MAX_RATIO=6.2
  same "the d6d4a5f0 runner (5.9) is within a bound of 6.2" 0 "$?"
  same "its line names the ratio" 1 "$(grep -c 'ratio 5[.]9' "$work/out")"
  budget d6d4a5f0 carat bin/carat.rb MAX_RATIO=4.4
  same "the d6d4a5f0 editor (4.1) is within a bound of 4.4" 0 "$?"
  budget 5d4a2888 runner test/runner/run_all.rb MAX_RATIO=6.2
  same "the 5d4a2888 runner (28.2) is over a bound of 6.2" 1 "$?"
  same "the failure names the root, the ratio, and the bound" 1 "$(grep -c 'test/runner/run_all.rb.*ratio 28[.]2.*more than 6[.]2' "$work/out")"
  budget 5d4a2888 carat bin/carat.rb MAX_RATIO=4.4
  same "the 5d4a2888 editor (10.6) is over a bound of 4.4" 1 "$?"
  budget d6d4a5f0 runner test/runner/run_all.rb MAX_RATIO=4.4
  same "the d6d4a5f0 runner is over the bound of the other roots" 1 "$?"
  budget d6d4a5f0 runner test/runner/run_all.rb MAX_RATIO=4.4 MAX_RATIO_FOR=test/runner/run_all.rb=6.2
  same "a bound of its own for the runner wins over the general one" 0 "$?"
  budget d6d4a5f0 carat bin/carat.rb MAX_RATIO=4.4 MAX_RATIO_FOR=test/runner/run_all.rb=6.2
  same "a bound of the runner leaves the editor on the general one" 0 "$?"
  budget 5d4a2888 carat bin/carat.rb MAX_RATIO=4.4 MAX_RATIO_FOR=test/runner/run_all.rb=6.2
  same "a bound of the runner leaves the editor failing on the general one" 1 "$?"
  budget 5d4a2888 runner test/runner/run_all.rb
  same "without a bound no ratio is checked" 0 "$?"
  printf 'spinel-timing: phase=analysis ms=5.0\nspinel-timing: phase=analysis_renarrow rounds=1\n' > "$work/short.timing"
  MAX_RATIO=6.2 sh "$repo/tools/analysis_budget.sh" --check 2 45000 root "$work/short.timing" > "$work/out" 2>&1
  same "a report with no an_cls_facts fails when a bound is named" 1 "$?"
  same "and says which figure it lacks" 1 "$(grep -c 'no analysis or an_cls_facts figure' "$work/out")"
  MAX_RATIO=six sh "$repo/tools/analysis_budget.sh" --check 2 45000 root "$work/short.timing" > "$work/out" 2>&1
  same "a bound that is not a number is refused" 2 "$?"
}

# ratio_status TARGET ANALYSIS_MS [VAR=VALUE...]: the exit status of the
# stub make TARGET when the stub Spinel reports an an_cls_facts phase of 1000
# ms and an analysis of ANALYSIS_MS ms, so the ratio is ANALYSIS_MS / 1000;
# the output is in $work/out.
ratio_status() {
  target=$1
  ms=$2
  shift 2
  status_of "$target" STUB_ANALYSIS_MS="$ms" "$@"
}

# group_budget_bounds: the Makefile holds the bounds, the runner's (6.2) and
# the other roots' (4.4), set at the d6d4a5f0 figures (the runner 5.9, the
# editor 4.1), and every compile that checks a report and make
# analysis-budget fail a root over its own.
group_budget_bounds() {
  stub_toolchain
  ratio_status test-build 5900
  same "make test-build passes at the d6d4a5f0 runner ratio of 5.9" 0 "$?"
  ratio_status test-build 6300
  same "make test-build fails at a ratio of 6.3" 2 "$?"
  same "and the failure names the bound of the runner" 4 "$(grep -c 'ratio 6[.]30, more than 6[.]2' "$work/out")"
  ratio_status dev-build 4100
  same "make dev-build passes at the d6d4a5f0 editor ratio of 4.1" 0 "$?"
  ratio_status dev-build 4500
  same "make dev-build fails at a ratio of 4.5, over the bound of the other roots" 2 "$?"
  same "and the failure names that bound" 1 "$(grep -c 'ratio 4[.]50, more than 4[.]4' "$work/out")"
  ratio_status dev-build 5900
  same "the runner's bound is not the editor's: 5.9 fails make dev-build" 2 "$?"
  ratio_status analysis-budget 5900 ANALYSIS_ROOTS=test/runner/run_all.rb
  same "make analysis-budget passes the runner at 5.9" 0 "$?"
  ratio_status analysis-budget 6300 ANALYSIS_ROOTS=test/runner/run_all.rb
  same "make analysis-budget fails the runner at 6.3" 2 "$?"
  ratio_status analysis-budget 5900 ANALYSIS_ROOTS=bin/carat.rb
  same "make analysis-budget fails the editor at 5.9" 2 "$?"
  ratio_status analysis-budget 4100 "ANALYSIS_ROOTS=bin/carat.rb test/runner/run_all.rb"
  same "make analysis-budget passes both roots at 4.1" 0 "$?"
  ratio_status analysis-budget 5000 "ANALYSIS_ROOTS=bin/carat.rb test/runner/run_all.rb"
  same "make analysis-budget fails the editor of two roots at 5.0" 2 "$?"
  same "and names the editor, not the runner" "1 0" "$(grep -c 'bin/carat.rb has an analysis' "$work/out") $(grep -c 'run_all.rb has an analysis' "$work/out")"
  same "the Makefile names both bounds" "ANALYSIS_RATIO ?= 4.4 ANALYSIS_RATIO_RUNNER ?= 6.2" "$(sed -n 's/^\(ANALYSIS_RATIO[A-Z_]*\) *?= *\([0-9.]*\)$/\1 ?= \2/p' "$repo/Makefile" | tr '\n' ' ' | sed 's/ $//')"
}

# measure PIN OUT: tools/metrics.sh measure at the real reports of PIN, with
# a stub benchmark, into the file OUT; the output is in $work/out.
measure() {
  report "$1" carat > "$work/m-carat.timing"
  report "$1" runner > "$work/m-runner.timing"
  printf '#!/bin/sh\nfor s in "$@"; do echo "$s lines=1 total=   5.0us allocs=1.0"; done\n' > "$work/bench"
  CARAT_TIMING="$work/m-carat.timing" RUNNER_TIMING="$work/m-runner.timing" BENCH_RUN="sh $work/bench" \
    sh "$repo/tools/metrics.sh" measure "$2" lh > "$work/out" 2>&1
}

# group_metrics_fields: tools/metrics.sh records the total rounds (fixpoint
# and re-narrowing), the slots an_settle_seed_boxes changed, and the calls of
# infer_write_types, for the editor and for the runner, and compares them
# with main: a value that grew or was not measured fails. The real d6d4a5f0
# reports against themselves pass; the real 5d4a2888 report of the editor
# fails, its infer_write_types calls grown from 14 to 20 and its
# an_settle_seed_boxes changed from 0 to 1.
group_metrics_fields() {
  measure d6d4a5f0 "$work/d6.tsv"
  same "measure at d6d4a5f0 succeeds" 0 "$?"
  same "the editor's total rounds are the fixpoint's 7 and the re-narrowing's 1" "total_rounds.carat	8" "$(grep '^total_rounds[.]carat' "$work/d6.tsv")"
  same "the editor's settle changed" "settle_changed.carat	0" "$(grep '^settle_changed[.]carat' "$work/d6.tsv")"
  same "the editor's infer_write_types calls" "write_calls.carat	14" "$(grep '^write_calls[.]carat' "$work/d6.tsv")"
  same "the runner's total rounds" "total_rounds.runner	6" "$(grep '^total_rounds[.]runner' "$work/d6.tsv")"
  same "the runner's settle changed" "settle_changed.runner	1" "$(grep '^settle_changed[.]runner' "$work/d6.tsv")"
  same "the runner's infer_write_types calls" "write_calls.runner	26" "$(grep '^write_calls[.]runner' "$work/d6.tsv")"
  measure 5d4a2888 "$work/5d.tsv"
  same "measure at 5d4a2888 succeeds" 0 "$?"
  sh "$repo/tools/metrics.sh" compare "$work/d6.tsv" "$work/d6.tsv" > "$work/out" 2>&1
  same "the d6d4a5f0 figures against themselves pass" 0 "$?"
  sh "$repo/tools/metrics.sh" compare "$work/d6.tsv" "$work/5d.tsv" > "$work/out" 2>&1
  same "the 5d4a2888 figures against d6d4a5f0 fail" 1 "$?"
  same "the failure names the calls of infer_write_types" 1 "$(grep -c '^FAIL .*write_calls[.]carat .*14 -> 20' "$work/out")"
  same "the failure names the slots an_settle_seed_boxes changed" 1 "$(grep -c '^FAIL .*settle_changed[.]carat .*0 -> 1' "$work/out")"
  same "a total of rounds that fell does not fail" 1 "$(grep -c '^ok .*total_rounds[.]carat .*8 -> 5' "$work/out")"
  printf 'total_rounds.carat\t8\n' > "$work/base.tsv"
  printf 'total_rounds.carat\t9\n' > "$work/cur.tsv"
  sh "$repo/tools/metrics.sh" compare "$work/base.tsv" "$work/cur.tsv" > "$work/out" 2>&1
  same "a total of rounds that grew fails" 1 "$?"
  printf 'total_rounds.carat\t8\n' > "$work/base.tsv"
  printf 'total_rounds.carat\t?\n' > "$work/cur.tsv"
  sh "$repo/tools/metrics.sh" compare "$work/base.tsv" "$work/cur.tsv" > "$work/out" 2>&1
  same "a total of rounds that was not measured fails" 1 "$?"
  printf 'write_calls.runner\t26\n' > "$work/base.tsv"
  : > "$work/cur.tsv"
  sh "$repo/tools/metrics.sh" compare "$work/base.tsv" "$work/cur.tsv" > "$work/out" 2>&1
  same "a recorded count the run lacks fails" 1 "$?"
  grep -v '^\(total_rounds\|settle_changed\|write_calls\)' "$work/d6.tsv" > "$work/old.tsv"
  sh "$repo/tools/metrics.sh" compare "$work/old.tsv" "$work/d6.tsv" > "$work/out" 2>&1
  same "a base of main from before the counts passes, the names new" 0 "$?"
  same "and prints them as new" 1 "$(grep -c '^new .*write_calls[.]carat' "$work/out")"
  report d6d4a5f0 carat > "$work/c.timing"
  sh "$repo/tools/analysis_budget.sh" --counts "$work/c.timing" > "$work/out" 2>&1
  same "analysis_budget --counts prints total rounds, settle changed, and write calls" "8 0 14" "$(cat "$work/out")"
  sh "$repo/tools/analysis_budget.sh" --counts "$work/absent.timing" > "$work/out" 2>&1
  same "analysis_budget --counts of an absent report prints three question marks" "? ? ?" "$(cat "$work/out")"
}

# group_baseline_analysis: tools/build_baseline.sh has a column of the
# analysis phase itself, which the an_* column is not: the an_ phases leave
# out analysis_fixpoint and analysis_renarrow, the passes that make most of
# the analysis (48,014 ms of an_ phases against an analysis of 96,410 ms in
# the real report of the runner at d6d4a5f0, below), so the sum read as the
# analysis by half. The report is that of make test-build at d6d4a5f0, its
# phase lines from frontend to cc_compile.
group_baseline_analysis() {
  cat > "$work/phases.report" <<'PHASES'
spinel-timing: phase=frontend ms=733.0
spinel-timing: phase=an_elab_record ms=347.2
spinel-timing: phase=an_desugar_register ms=4150.5
spinel-timing: phase=an_class_structure ms=963.4
spinel-timing: phase=an_block_inline ms=81.6
spinel-timing: phase=an_pre_fixpoint ms=2271.6
spinel-timing: phase=an_cls_facts ms=16302.5
spinel-timing: phase=analysis_fixpoint ms=49260.7 rounds=4
spinel-timing: phase=analysis_renarrow ms=4821.8 rounds=2
spinel-timing: phase=an_post_fixpoint ms=900.7
spinel-timing: phase=an_enum_late ms=115.4
spinel-timing: phase=an_procs ms=787.2
spinel-timing: phase=an_method_backstops ms=5015.7
spinel-timing: phase=an_late_widen ms=4148.5
spinel-timing: phase=an_nullable_returns ms=6926.4
spinel-timing: phase=an_procs_settled ms=136.0
spinel-timing: phase=an_proc_returns ms=164.3
spinel-timing: phase=an_storage ms=163.4
spinel-timing: phase=an_value_types ms=2020.3
spinel-timing: phase=an_env_value_recv_check ms=5.1
spinel-timing: phase=an_env_value_flows ms=0.9
spinel-timing: phase=an_reconcile_check ms=1368.6
spinel-timing: phase=an_operand_order ms=515.8
spinel-timing: phase=an_arm_facts ms=9.6
spinel-timing: phase=an_raise_facts ms=340.0
spinel-timing: phase=analysis ms=96410.2
spinel-timing: phase=an_elab_points ms=1279.6 builds=23 extends=6
spinel-timing: phase=codegen_program ms=108466.7
spinel-timing: phase=cc_compile ms=20642.5 units=291 miss=146 jobs=4
PHASES
  head=$(sh "$repo/tools/build_baseline.sh" header 2>&1 | sed -n 1p)
  same "the head names the analysis column after the sum of the an_ phases" \
    "| pin | compile | cache | wall s | frontend | an_* | analysis | an_cls_facts | an_fixpoint | codegen_program | cc_compile | C bytes | widened | peak MB |" "$head"
  got=$(sh "$repo/tools/build_baseline.sh" row d6d4a5f0 runner cold 171 "$work/phases.report" 65128803 3311 2>&1)
  same "the row holds the analysis phase itself, 96410 ms, beside the an_ sum of 48014 ms" \
    "| d6d4a5f0 | runner | cold | 171 | 733 | 48014 | 96410 | 16302 | 49261 | 108467 | 20642 | 65128803 | 3311 | ? |" "$got"
  grep -v '^spinel-timing: phase=analysis ' "$work/phases.report" > "$work/phases.noanalysis"
  got=$(sh "$repo/tools/build_baseline.sh" row d6d4a5f0 runner cold 171 "$work/phases.noanalysis" 65128803 3311 2>&1)
  same "a report without the analysis phase reads ? in its column" \
    "| d6d4a5f0 | runner | cold | 171 | 733 | 48014 | ? | 16302 | 49261 | 108467 | 20642 | 65128803 | 3311 | ? |" "$got"
  same "the header comment of the script says the analysis phase itself" 1 "$(sed -n '1,25p' "$repo/tools/build_baseline.sh" | grep -c 'the analysis phase itself')"
}

# group_budget_memory: the Makefile's comment on the development build says
# the measured analysis, about 28 s (27.9 s of analysis at d6d4a5f0), not
# 14 s, and the peak memory of each compile of make build-baseline is a
# column of its rows: tools/build_baseline.sh reads the high-water mark of
# the Spinel process (VmHWM of /proc, so "?" where there is no /proc) and
# prints it in whole megabytes. A stub Spinel that holds about 70 MB (an awk
# that doubles a string) shows a figure in the rows of a run.
group_budget_memory() {
  same "the Makefile says the analysis takes about 28 s" 1 "$(grep -c 'the analysis, about 28 s, is the same for both' "$repo/Makefile")"
  same "the Makefile no longer says about 14 s" 0 "$(grep -c 'about 14 s' "$repo/Makefile")"
  same "the build-baseline help names the peak memory" 1 "$(grep '^## build-baseline:' "$repo/Makefile" | grep -c 'peak memory')"
  head=$(sh "$repo/tools/build_baseline.sh" header 2>&1 | sed -n 1p)
  same "the head ends in the peak memory column" "| C bytes | widened | peak MB |" "$(printf '%s\n' "$head" | sed 's/.*\(| C bytes | widened | peak MB |\)$/\1/')"
  printf 'spinel-timing: phase=analysis ms=1.0\n' > "$work/p.report"
  got=$(sh "$repo/tools/build_baseline.sh" row d6d4a5f0 runner cold 171 "$work/p.report" 100 3 612 2>&1)
  same "a row prints the peak it is given" "| d6d4a5f0 | runner | cold | 171 | ? | ? | 1 | ? | ? | ? | ? | 100 | 3 | 612 |" "$got"
  got=$(sh "$repo/tools/build_baseline.sh" row d6d4a5f0 runner cold 171 "$work/p.report" 100 3 2>&1)
  same "a row without a peak prints ?" "| d6d4a5f0 | runner | cold | 171 | ? | ? | 1 | ? | ? | ? | ? | 100 | 3 | ? |" "$got"
  tree="$work/ptree"
  mkdir -p "$tree/carat/domain" "$tree/test/runner" "$tree/build" "$work/ptc"
  echo '# buffer' > "$tree/carat/domain/buffer.rb"
  : > "$tree/test/editor_motions.rb"
  : > "$tree/test/runner/run_all.rb"
  cat > "$work/ptc/spinel" <<'STUB'
#!/bin/sh
if [ "${1:-}" = -v ]; then echo "spinel unreleased (abcdef0123) [gcc 13.3.0 (cc)]"; exit 0; fi
out=
prev=
for a in "$@"; do
  [ "$prev" = -o ] && out=$a
  prev=$a
done
[ -z "$out" ] || : > "$out"
echo 'spinel-timing: phase=analysis ms=1.0' >&2
exec awk 'BEGIN { s = "x"; for (i = 0; i < 26; i++) s = s s; system("sleep 1") }'
STUB
  printf '#!/bin/sh\n[ "${1:-}" = flags ] && echo "--stub-flag"\nexit 0\n' > "$work/ptc/spin"
  chmod +x "$work/ptc/spinel" "$work/ptc/spin"
  (cd "$tree" && PATH="$work/ptc:$PATH" sh "$repo/tools/build_baseline.sh" run test/editor_motions.rb test/runner/run_all.rb carat/domain/buffer.rb build/baseline -O 0) > "$work/out" 2> "$work/err"
  same "a run with a stub Spinel passes" 0 "$?"
  same "the table is its head and six rows" 8 "$(wc -l < "$work/out" | tr -d ' ')"
  peaks=$(sed -n '3,$p' "$work/out" | awk -F'|' '{ gsub(/ /, "", $(NF - 1)); print $(NF - 1) }' | paste -s -d' ' -)
  if [ -r /proc/self/status ]; then
    ok=$(printf '%s\n' "$peaks" | tr ' ' '\n' | awk '$1 ~ /^[0-9]+$/ && $1 >= 60 && $1 <= 2000 { n++ } END { print n + 0 }')
    same "each of the six compiles read a peak between 60 and 2000 MB (read $peaks)" 6 "$ok"
  else
    same "without /proc each peak reads ?" "? ? ? ? ? ?" "$peaks"
  fi
}

# group_budget_figures: the design records the figures each bound was set
# from, at d6d4a5f0 and at 5d4a2888, the counts the metrics compare, the
# peak memory, and the load of the machine, and says the bounds are only
# ever tightened; docs/conventions.md says the ratio bound and the counts.
group_budget_figures() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  sec=$(section "$design" 'The analysis regression guard (task 5)')
  same "the design names the bounds and the measures they were set above" 1 "$(printf '%s\n' "$sec" | grep -c '^- bounds: .*6[.]2.*5[.]91.*4[.]4.*4[.]19')"
  same "the design says the sprint's 3.8 is below the editor's measured figures" 1 "$(printf '%s\n' "$sec" | grep -c '^- the sprint named 3[.]8: .*4[.]06.*3[.]94.*4[.]4')"
  same "the design records the d6d4a5f0 runner" 1 "$(printf '%s\n' "$sec" | grep -c '^- d6d4a5f0, the runner: .*96,410.*16,303.*5[.]91')"
  same "the design records the d6d4a5f0 editor" 1 "$(printf '%s\n' "$sec" | grep -c '^- d6d4a5f0, the editor: .*27,942.*6,889.*4[.]06')"
  same "the design records the earlier d6d4a5f0 runs" 1 "$(printf '%s\n' "$sec" | grep -c '^- earlier d6d4a5f0 runs: .*5[.]50.*5[.]84.*4[.]80.*3[.]94.*4[.]19')"
  same "the design records the 5d4a2888 runner" 1 "$(printf '%s\n' "$sec" | grep -c '^- 5d4a2888, the runner: .*541,594.*19,182.*28[.]24')"
  same "the design records the 5d4a2888 editor" 1 "$(printf '%s\n' "$sec" | grep -c '^- 5d4a2888, the editor: .*78,483.*7,411.*10[.]59')"
  same "the design records the counts of both pins" 1 "$(printf '%s\n' "$sec" | grep -c '^- counts: .*write_calls.*14.*20.*settle_changed.*0.*1.*total_rounds.*8.*5')"
  same "the design records the peak memory" 1 "$(printf '%s\n' "$sec" | grep -c '^- peak memory: .*[0-9] MB.*d6d4a5f0')"
  same "the design says the bounds are only tightened" 1 "$(printf '%s\n' "$sec" | grep -c '^- tightening: .*only ever tightened.*never raised')"
  same "the design names the load of the machine" 1 "$(printf '%s\n' "$sec" | grep -c '^- load: .*load average')"
  conv="$repo/docs/conventions.md"
  same "conventions says the ratio bound of the analysis budget" 1 "$(grep -c 'ratio of its analysis milliseconds to its an_cls_facts milliseconds.*ANALYSIS_RATIO_RUNNER' "$conv")"
  same "conventions says metrics-compare fails on the counts" 1 "$(grep -c 'metrics-compare. (fails on more allocations, rounds, or total rounds' "$conv")"
}

# group_review_test_files_dir: tools/run_tests.sh makes the shared directory
# build/test-files, which many tests create by checking and then making it,
# once before it starts the first test, so no two of 4 tests at once race to
# make it.
group_review_test_files_dir() {
  stub_tests
  for n in t1 t2 t3 t4; do echo "$n ok" > "$rt/test/$n.rb.expected"; done
  run_stub_tests -- t1 t2 t3 t4
  same "four tests pass" 0 "$?"
  same "the directory build/test-files existed when each test started" 4 "$(ls "$rt"/state | grep -c '^dir[.]t')"
}

# repeated TARGET FIRST SECOND [VAR=VALUE...]: the exit status of the stub make
# TARGET when the first compile has an analysis of FIRST ms and the repeat a
# compile makes of a ratio over its bound has SECOND ms, over an an_cls_facts
# of 1000 ms; the output is in $work/out, and $work/ran says whether a
# repeat ran.
repeated() {
  target=$1
  first=$2
  second=$3
  shift 3
  rm -f "$tc/out/repeat-ran"
  ratio_status "$target" "$first" STUB_REPEAT_ANALYSIS_MS="$second" "$@"
  status=$?
  if [ -f "$tc/out/repeat-ran" ]; then echo yes > "$work/ran"; else echo no > "$work/ran"; fi
  return "$status"
}

# group_review_ratio_repeat: a ratio over its bound fails only when a second
# compile of the same root is over it too, the best of the two compiles
# counting, so a run that lands a few percent high on a busy machine does not
# fail a tree that has not regressed; a ratio within its bound runs no second
# compile, and a real regression, over the bound in both, still fails and
# names the better ratio.
group_review_ratio_repeat() {
  stub_toolchain
  repeated test-build 6300 5900
  same "make test-build passes when the repeat is within the runner's 6.2" 0 "$?"
  same "and the repeat ran" yes "$(cat "$work/ran")"
  same "and says both ratios" 4 "$(grep -c 'ratio 6[.]30 over .*repeated.*ratio 5[.]90' "$work/out")"
  repeated test-build 6300 6400
  same "make test-build fails when both compiles are over 6.2" 2 "$?"
  same "and names the better ratio and the bound" 4 "$(grep -c 'ratio 6[.]30, more than 6[.]2' "$work/out")"
  repeated test-build 6400 6300
  same "make test-build fails when the repeat is the better and over" 2 "$?"
  same "and names the repeat's ratio" 4 "$(grep -c 'ratio 6[.]30, more than 6[.]2' "$work/out")"
  repeated test-build 5900 9000
  same "make test-build passes at 5.9 without a repeat" 0 "$?"
  same "and no repeat ran" no "$(cat "$work/ran")"
  repeated dev-build 4500 4100
  same "make dev-build passes when the repeat is within the bound of 4.4" 0 "$?"
  repeated dev-build 4500 4600
  same "make dev-build fails when both compiles are over 4.4" 2 "$?"
  same "and names the better ratio" 1 "$(grep -c 'ratio 4[.]50, more than 4[.]4' "$work/out")"
  repeated analysis-budget 6300 5900 ANALYSIS_ROOTS=test/runner/run_all.rb
  same "make analysis-budget passes the runner when the repeat is within 6.2" 0 "$?"
  repeated analysis-budget 6300 6400 ANALYSIS_ROOTS=test/runner/run_all.rb
  same "make analysis-budget fails the runner when both compiles are over 6.2" 2 "$?"
  repeated analysis-budget 4100 9000 ANALYSIS_ROOTS=bin/carat.rb
  same "make analysis-budget passes the editor at 4.1" 0 "$?"
  same "and runs no repeat" no "$(cat "$work/ran")"
  printf 'spinel-timing: phase=an_cls_facts ms=1000\nspinel-timing: phase=analysis ms=6300\nspinel-timing: phase=analysis_renarrow rounds=0\n' > "$work/over.timing"
  MAX_RATIO=6.2 sh "$repo/tools/analysis_budget.sh" --check 2 45000 root "$work/over.timing" > "$work/out" 2>&1
  same "a report checked with no repeat command fails over its bound, as before" 1 "$?"
}

# group_review_repeat_strict: the repeat compile of a ratio over its bound is
# made with both flags of every compile, --warn-widen and --strict-rbs, since
# there is no scope and no second compile without the flag: Spinel refuses a
# compile for a --strict-rbs error anywhere, so a first compile it refuses
# fails the build and no repeat is made.
group_review_repeat_strict() {
  stub_toolchain
  repeated test-build 6300 5900
  same "make test-build passes when the repeat is within 6.2" 0 "$?"
  same "and the repeat ran" yes "$(cat "$work/ran")"
  same "and says both ratios" 4 "$(grep -c 'ratio 6[.]30 over .*repeated.*ratio 5[.]90' "$work/out")"
  same "the repeat carries both flags" 1 "$(grep -c -e '--warn-widen --strict-rbs' "$tc/out/repeat-args")"
  repeated test-build 6300 6400
  same "make test-build fails when both compiles are over 6.2" 2 "$?"
  same "and the repeat carries both flags" 1 "$(grep -c -e '--warn-widen --strict-rbs' "$tc/out/repeat-args")"
  repeated test-build 6300 5900 STUB_REFUSE_STRICT=1
  same "make test-build fails on a refusing spinel" 2 "$?"
  same "and no repeat ran" no "$(cat "$work/ran")"
}

# group_review_ratio_comment: the Makefile comment of the bounds gives the
# runner's measured figures as the design records them, 4.8 to 6.1.
group_review_ratio_comment() {
  same "the Makefile says the runner measured 4.8 to 6.1" 1 "$(grep -c 'test runner (measured 4[.]8 to 6[.]1)' "$repo/Makefile")"
  same "and no longer says 5.5 to 5.9" 0 "$(grep -c 'measured 5[.]5 to 5[.]9' "$repo/Makefile")"
}

# group_review_generators_ratio: the design says the generators job runs make
# dev-build, so the ratio check and its repeat run in both jobs, and why that
# is accepted.
group_review_generators_ratio() {
  design="$repo/openspec/changes/build-repeats/design.md"
  [ -f "$design" ] || design=$(ls "$repo"/openspec/changes/archive/*build-repeats/design.md 2>/dev/null | head -1)
  same "the design says the generators job runs the ratio check and its repeat too" 1 "$(grep -c 'the generators job runs the ratio check and its repeat too' "$design")"
  same "and says the repeat is why it is accepted" 1 "$(grep -c 'the generators job runs the ratio check and its repeat too.*accepted' "$design")"
}

# group_review_tools_rows: tools/tools_test.sh, which make tools-test runs,
# holds one row for each group this file runs by default, so a later change
# that breaks a group cannot leave make tools-test, FAST_STAGES, and CI green.
group_review_tools_rows() {
  list=$(sed -n 's/^groups=\${\*:-\(.*\)}$/\1/p' "$here/build_repeats_test.sh")
  same "the default groups are read" yes "$([ -n "$list" ] && echo yes)"
  missing=
  for g in $list; do
    row='build repeats: '"$g"'$" sh "$here/build_repeats_test.sh" '"$g"
    [ "$(grep -c -F -e "$row" "$repo/tools/tools_test.sh")" = 1 ] || missing="$missing $g"
  done
  same "every group has its row in tools_test.sh" "" "$missing"
}

# group_verify_retired: the verify of a delivery runs the stages of main's
# copy of tools/workflow.sh, which names diagnose until this change lands, so
# make check-stage S=diagnose passes with a notice that says it is no stage
# and runs nothing, and a name that never was a stage is still refused.
group_verify_retired() {
  out=$(make -s --no-print-directory -C "$repo" check-stage S=diagnose 2>&1)
  same "check-stage S=diagnose passes" 0 "$?"
  same "check-stage S=diagnose says it is no stage and runs nothing" "diagnose: no longer a stage, run make diagnose by hand" "$out"
  out=$(make -s --no-print-directory -C "$repo" check-stage S=nonesuch 2>&1)
  same "check-stage S=nonesuch is refused" 2 "$?"
  same "the refusal names the stages, without diagnose" "usage: make check-stage S=STAGE, one of: $(words_of CHECK_STAGES)" "$(printf '%s\n' "$out" | sed -n 1p)"
}

groups=${*:-unresolved-dev unresolved-others stages workflow-stages diagnose-docs tests-order tests-four tests-docs ci-jobs ci-job-setup ci-docs budget-ratio budget-bounds metrics-fields baseline-analysis budget-memory budget-figures review-test-files-dir review-ratio-repeat review-repeat-strict review-ratio-comment review-generators-ratio review-tools-rows verify-retired}
for g in $groups; do
  case $g in
    unresolved-dev) group_unresolved_dev ;;
    unresolved-others) group_unresolved_others ;;
    stages) group_stages ;;
    workflow-stages) group_workflow_stages ;;
    diagnose-docs) group_diagnose_docs ;;
    tests-order) group_tests_order ;;
    tests-four) group_tests_four ;;
    tests-docs) group_tests_docs ;;
    ci-jobs) group_ci_jobs ;;
    ci-job-setup) group_ci_job_setup ;;
    ci-docs) group_ci_docs ;;
    budget-ratio) group_budget_ratio ;;
    budget-bounds) group_budget_bounds ;;
    metrics-fields) group_metrics_fields ;;
    baseline-analysis) group_baseline_analysis ;;
    budget-memory) group_budget_memory ;;
    budget-figures) group_budget_figures ;;
    review-test-files-dir) group_review_test_files_dir ;;
    review-ratio-repeat) group_review_ratio_repeat ;;
    review-repeat-strict) group_review_repeat_strict ;;
    review-ratio-comment) group_review_ratio_comment ;;
    review-generators-ratio) group_review_generators_ratio ;;
    review-tools-rows) group_review_tools_rows ;;
    verify-retired) group_verify_retired ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   build repeats: $groups"; fi
exit "$fail"

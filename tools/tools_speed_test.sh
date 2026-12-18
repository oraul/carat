#!/bin/sh
# Tests the change tools-test-speed: the tools tests kept off the real build
# stamp, the scoped run of make tools-test (TOOLS_TEST_ONLY, the map of
# tools/tools_scope.sh, make tools-test-changed), the seconds of each case,
# and the figures the design records.
# Usage: sh tools/tools_speed_test.sh [GROUP...]   with no group, every group runs;
# groups: stamp filter scope-map scope-all changed full contributor
# scoped-docs times workflow-shards env rows design order order-slices wired
# workflow-empty ci-source ci-real-spinel ci-fixture ci-shallow ci-docs ci-make-env ci-env
# ci-trap scope-deleted times-relative stamp-trap scope-empty ci-trap-fg stamp-lock stamp-steal workflow-shards-bad design-found stamp-serial deferred-served
# Run from anywhere: it finds the repository from its own path.
set -u
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-tools-speed-test.XXXXXX")
# the stamp group plants a stamp in the real build/, so a TERM, INT, or HUP
# that ends the run puts the stamp back too (stamp_restore, idempotent)
stamp_planted=no
stamp_restore() {
  [ "$stamp_planted" = yes ] || return 0
  stamp_planted=no
  if [ "$had" = yes ]; then
    cp -p "$keep" "$stamp"
  else
    rm -f "$stamp"
  fi
}
# stamp_lock, stamp_unlock: the groups that plant the real build/build.stamp
# (stamp, stamp-trap) take build/.stamp-lock first, a directory made with
# mkdir whose pid file names the holder, so two of them never plant, copy, and
# restore the stamp over each other (the pool of tools_test.sh runs both). A
# run waits while a live holder has it, takes over a lock whose holder is gone
# (its pid is dead, or its pid file stays empty for 5 looks, the holder gone
# between mkdir and the pid write), and gives up after 300 seconds (a failure,
# the group not run). A run that its parent started with TOOLS_STAMP_LOCKED=yes
# is inside its parent's hold and takes none.
# A takeover claims the holder first with mkdir of build/.stamp-lock.take.PID
# (PID the dead holder's, none for an empty file): one run wins it, looks at
# the pid file once more, and only then removes the lock; the claim stays until
# the winner's stamp_unlock, so a run that read the same dead pid long before
# can neither win it nor remove the lock the winner made since.
stamp_locked=no
stamp_took=
stamp_takeover() {
  stk="$root/build/.stamp-lock.take.${1:-none}"
  mkdir "$stk" 2> /dev/null || return 1
  if [ "$(cat "$slock/pid" 2> /dev/null)" = "$1" ]; then
    rm -rf "$slock"
    stamp_took="$stamp_took ${1:-none}"
    return 0
  fi
  rmdir "$stk"
  return 1
}
stamp_lock() {
  [ "${TOOLS_STAMP_LOCKED:-}" = yes ] && return 0
  slock="$root/build/.stamp-lock"
  mkdir -p "$root/build"
  sn=0
  se=0
  until mkdir "$slock" 2> /dev/null; do
    holder=$(cat "$slock/pid" 2> /dev/null)
    gone=no
    if [ -z "$holder" ]; then
      se=$((se + 1))
      [ "$se" -ge 5 ] && gone=yes
    else
      se=0
      kill -0 "$holder" 2> /dev/null || gone=yes
    fi
    if [ "$gone" = yes ] && stamp_takeover "$holder"; then
      se=0
      continue
    fi
    sn=$((sn + 1))
    if [ "$sn" -ge 300 ]; then
      echo "fail: the stamp lock is held by another run for 300 seconds"
      fail=1
      return 1
    fi
    sleep 1
  done
  printf '%s\n' "$$" > "$slock/pid"
  stamp_locked=yes
}
stamp_unlock() {
  if [ "$stamp_locked" = yes ]; then
    stamp_locked=no
    rm -rf "$root/build/.stamp-lock"
  fi
  for stt in $stamp_took; do
    rmdir "$root/build/.stamp-lock.take.$stt" 2> /dev/null
  done
  stamp_took=
}
trap 'stamp_restore; stamp_unlock; rm -rf "$work"' EXIT
trap 'exit 1' HUP INT TERM

# same NAME WANT GOT: report a difference between two texts.
same() {
  if [ "$2" != "$3" ]; then
    echo "fail: $1"
    printf 'wanted: %s\n' "$2"
    printf 'got:    %s\n' "$3"
    fail=1
  fi
}

# group_stamp: the stub of every test that runs make build in this
# repository keeps its stamp in its own stub directory, so a run of their
# build groups leaves build/build.stamp as it was: its bytes and its
# modification time. The test plants a stamp of its own first, puts the
# stamp it found back whatever the run did, and a run with no stamp found
# leaves none.
group_stamp() {
  stamp_lock || return 0
  stamp="$root/build/build.stamp"
  keep="$work/keep.stamp"
  had=no
  if [ -f "$stamp" ]; then
    had=yes
    cp -p "$stamp" "$keep"
  fi
  stamp_planted=yes
  printf 'planted by tools_speed_test.sh\n' > "$stamp"
  cp -p "$stamp" "$work/planted.stamp"
  (
    cd "$root" || exit 1
    sh "$here/build_repeats_test.sh" unresolved-others
    sh "$here/rbs_guard_test.sh" targets
    sh "$here/rbs_strict_test.sh" guard
  ) > "$work/run.log" 2>&1
  same "the build groups of the three scripts pass" 0 "$?"
  if [ -f "$stamp" ]; then
    now=present
  else
    now=absent
  fi
  same "the real build stamp is still there" present "$now"
  if [ "$now" = present ]; then
    same "the real build stamp keeps its bytes" same "$(cmp -s "$stamp" "$work/planted.stamp" && echo same || echo changed)"
    same "the real build stamp keeps its modification time" same "$({ [ "$stamp" -nt "$work/planted.stamp" ] || [ "$work/planted.stamp" -nt "$stamp" ]; } && echo changed || echo same)"
  fi
  stamp_restore
  stamp_unlock
}

# matches NAME PATTERN TEXT: the text holds a line the extended pattern matches.
matches() {
  if ! printf '%s\n' "$3" | grep -q -E -e "$2"; then
    echo "fail: $1"
    printf 'wanted a line matching: %s\n' "$2"
    printf 'got:\n%s\n' "$3"
    fail=1
  fi
}

# tools_test ARGS...: tools/tools_test.sh with the filter variables of the run
# it was started from taken out, then set as the arguments say (NAME=VALUE);
# its output and status in $out and $st.
tools_test() {
  # a run that ignores the filter is the whole suite: give up on it after
  # 300 seconds, its process group ended (setsid), so a missing filter fails
  # fast; a scoped run takes 20 to 70 s alone, and proofs that run side by
  # side on a busy machine take several times that, so 100 s was too short
  grp=
  command -v setsid > /dev/null 2>&1 && grp=setsid
  $grp env -u TOOLS_TEST_ONLY -u TOOLS_TEST_LIST -u TOOLS_TEST_TIMES "$@" sh "$here/tools_test.sh" > "$work/tt.out" 2>&1 &
  pid=$!
  n=0
  while kill -0 "$pid" 2> /dev/null && [ "$n" -lt 300 ]; do
    sleep 1
    n=$((n + 1))
  done
  if kill -0 "$pid" 2> /dev/null; then
    if [ -n "$grp" ]; then kill -s TERM -- "-$pid" 2> /dev/null; else kill -TERM "$pid" 2> /dev/null; fi
    sleep 2
    if [ -n "$grp" ]; then kill -s KILL -- "-$pid" 2> /dev/null; fi
    st=124
  else
    wait "$pid"
    st=$?
  fi
  out=$(cat "$work/tt.out")
}

# group_filter: TOOLS_TEST_ONLY, a list of groups (the tools test script a row
# runs, or the section it sits in), makes tools_test.sh run only the rows of
# those groups and print which ran; an unknown group is refused with exit 2;
# TOOLS_TEST_LIST=1 lists the rows with their group and runs none, and with
# nothing set lists every row, at least the 1302 of the start.
group_filter() {
  want=$(grep -c -E '^expect .*job_pool_test[.]sh' "$here/tools_test.sh")
  tools_test TOOLS_TEST_ONLY=job_pool_test
  same "a run scoped to job_pool_test exits 0" 0 "$st"
  [ "$st" -eq 124 ] && { echo "fail: the run did not end in 300 s, so it ran rows of other groups"; return; }
  same "it runs the rows of that group and no other" "$want/$want passed" "$(printf '%s\n' "$out" | grep -E '^[0-9]+/[0-9]+ passed$')"
  matches "it prints which groups ran" '^scoped to: .*job_pool_test' "$out"
  tools_test TOOLS_TEST_ONLY=nope
  same "an unknown group is refused with exit 2" 2 "$st"
  matches "the refusal names the group" '^unknown group: nope$' "$out"
  tab=$(printf '\t')
  tools_test TOOLS_TEST_LIST=1
  all=$(printf '%s\n' "$out" | grep -c "$tab")
  same "a list with no filter holds every row, as many as the start" yes "$([ "$all" -ge 1302 ] && echo yes || echo no)"
  same "a list with no filter holds the rows of job_pool_test" "$want" "$(printf '%s\n' "$out" | grep -c "^job_pool_test$tab")"
  bench=$(printf '%s\n' "$out" | grep -c "^bench_run$tab")
  same "a section holds rows" yes "$([ "$bench" -gt 0 ] && echo yes || echo no)"
  tools_test TOOLS_TEST_LIST=1 TOOLS_TEST_ONLY="job_pool_test,bench_run"
  same "a list of a group and a section holds the rows of both and no other" "$((want + bench))" "$(printf '%s\n' "$out" | grep -c "$tab")"
}

# scope ARGS...: the map of tools/tools_scope.sh on the command line.
scope() {
  sh "$here/tools_scope.sh" "$@" 2>&1
}

# has NAME TEXT LINE: the lines of TEXT include LINE.
has() {
  same "$1" yes "$(printf '%s\n' "$2" | grep -q -x -F -e "$3" && echo yes || echo no)"
}

# lacks NAME TEXT LINE: the lines of TEXT do not include LINE.
lacks() {
  same "$1" no "$(printf '%s\n' "$2" | grep -q -x -F -e "$3" && echo yes || echo no)"
}

# group_scope_map: tools_scope.sh of PATH... prints the groups that read the
# paths, one a line, sorted, no group twice: a tools test script is its own
# group; a tools script is the section of its name and each tools test script
# that names it; a file of a change is each script that names the change; a
# path no script reads prints none.
group_scope_map() {
  known=$(scope groups)
  same "a tools test script maps to its own group" "build_repeats_test" "$(scope of tools/build_repeats_test.sh)"
  same "another tools test script maps to its own group" "job_pool_test" "$(scope of tools/job_pool_test.sh)"
  out=$(scope of tools/ci_scope.sh)
  has "a tools script maps to the section of its name" "$out" ci_scope
  has "a tools script maps to a script that names it" "$out" tools_backlog_test
  lacks "a tools script maps to no script that does not name it" "$out" job_pool_test
  lacks "a tools script maps to no group twice" "$(printf '%s\n' "$out" | sort | uniq -d)" ci_scope
  out=$(scope of tools/metrics.sh)
  has "metrics.sh maps to its section" "$out" metrics
  lacks "metrics.sh does not map to the ci_scope section" "$out" ci_scope
  for g in $(scope of tools/ci_scope.sh tools/metrics.sh); do
    has "the group $g is one tools_test.sh knows" "$known" "$g"
  done
  has "a file of a change maps to the script that names the change" "$(scope of openspec/changes/tools-test-speed/design.md)" tools_speed_test
  same "a file of a change no script names maps to none" none "$(scope of openspec/changes/zz-nothing-names""-this/tasks.md)"
  same "two paths map to their two groups" "build_repeats_test
job_pool_test" "$(scope of tools/job_pool_test.sh tools/build_repeats_test.sh)"
}

# group_scope_all: docs/, the Makefile, .claude/, the shared helpers, the
# tools tests' own runner, and any path the map does not know map to every
# group (the word all); one such path among others makes the whole answer
# all; a diff of documents alone is all.
group_scope_all() {
  for p in docs/architecture.md docs/workflow.md Makefile .claude/agents/contributor.md .claude/workflows/deliver.js \
    tools/job_pool.sh tools/rules.sh tools/workflow.sh tools/tools_test.sh carat/domain/buffer.rb unknown/path.txt tools/zz_unk""nown.sh; do
    same "$p maps to every group" all "$(scope of "$p")"
  done
  same "one path of every group among others makes all" all "$(scope of tools/job_pool_test.sh docs/a.md)"
  repo="$work/docs-only"
  mkdir -p "$repo/docs"
  git -C "$repo" init -q -b main
  printf 'one\n' > "$repo/docs/a.md"
  git -C "$repo" add -A
  git -C "$repo" -c user.name=Claude -c user.email=noreply@anthropic.com commit -q -m base
  git -C "$repo" checkout -q -b chore/x
  printf 'two\n' > "$repo/docs/a.md"
  git -C "$repo" -c user.name=Claude -c user.email=noreply@anthropic.com commit -q -a -m docs
  same "a diff of documents alone is every group" all "$(cd "$repo" && sh "$here/tools_scope.sh" diff main 2>&1)"
}


# git_q ARGS...: git in the repository $repo, with an identity.
git_q() {
  git -C "$repo" -c user.name=Claude -c user.email=noreply@anthropic.com "$@"
}

# changed_make: make tools-test-changed in $repo, from main, that says what
# it would run and runs nothing (TOOLS_SCOPE_DRY).
changed_make() {
  env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -s -C "$repo" tools-test-changed BASE=main TOOLS_SCOPE_DRY=1 2>&1
}

# group_changed: make tools-test-changed runs the groups of the diff from BASE
# (default origin/main): of the commits since the merge base, the working
# tree, and the files no commit holds; none when no tools test reads the
# diff, every group when a shared path changed.
group_changed() {
  repo="$work/changed"
  mkdir -p "$repo/docs"
  cp -r "$here" "$repo/tools"
  cp "$root/Makefile" "$repo/Makefile"
  printf 'one\n' > "$repo/docs/a.md"
  git -C "$repo" init -q -b main
  git_q add -A
  git_q commit -q -m base
  git_q checkout -q -b chore/x
  matches "a branch with no change reaches no group" '^tools-test-changed: no tools test reads the diff from main$' "$(changed_make)"
  printf '# a line\n' >> "$repo/tools/job_pool_test.sh"
  git_q commit -q -a -m "edit a test"
  matches "a committed edit of a tools test reaches its group" '^tools-test-changed: the diff from main reaches the groups: job_pool_test$' "$(changed_make)"
  printf '# a line\n' >> "$repo/tools/build_repeats_test.sh"
  printf '#!/bin/sh\n' > "$repo/tools/new_one_test.sh"
  matches "a working-tree edit and an untracked file reach their groups too" '^tools-test-changed: the diff from main reaches the groups: build_repeats_test job_pool_test new_one_test$' "$(changed_make)"
  printf 'two\n' > "$repo/docs/a.md"
  matches "a changed document reaches every group" '^tools-test-changed: the diff from main reaches every group$' "$(changed_make)"
  git_q reset -q --hard main
  git_q clean -q -f -d
  mkdir -p "$repo/openspec/changes/zz-no""-reader"
  printf 'x\n' > "$repo/openspec/changes/zz-no""-reader/tasks.md"
  matches "a file only the change holds reaches no group" '^tools-test-changed: no tools test reads the diff from main$' "$(changed_make)"
}


# group_full: the tools-test stage of verify (make check-stage S=tools-test),
# make tools-test, and CI's step run every row: the recipe takes
# TOOLS_TEST_ONLY and TOOLS_TEST_LIST out of the environment it runs in, so a
# scoped variable left in a shell cannot shrink a verify, and no workflow file
# or tool of the pipeline sets either.
group_full() {
  dry=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -n -C "$root" tools-test 2>&1)
  matches "make tools-test runs tools_test.sh with no TOOLS_TEST_ONLY and no TOOLS_TEST_LIST" '^env -u TOOLS_TEST_ONLY -u TOOLS_TEST_LIST sh tools/tools_test[.]sh$' "$dry"
  dry=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL TOOLS_TEST_ONLY=job_pool_test make -n -C "$root" check-stage S=tools-test 2>&1)
  matches "the tools-test stage runs make tools-test" 'tools-test' "$dry"
  same "the stage passes no TOOLS_TEST_ONLY of its own" 0 "$(printf '%s\n' "$dry" | grep -c -E '(^|[[:space:]])TOOLS_TEST_ONLY=')"
  for f in "$root"/.github/workflows/*.yml "$here/workflow.sh" "$root/.claude/workflows/deliver.js"; do
    same "$(basename "$f") sets no TOOLS_TEST_ONLY and no TOOLS_TEST_LIST" 0 "$(grep -c -E 'TOOLS_TEST_(ONLY|LIST)' "$f")"
  done
  same "CI runs make tools-test whole" yes "$(grep -q -E 'run: make tools-test$' "$root/.github/workflows/ci.yml" && echo yes || echo no)"
}


# group_contributor: the contributor's file tells it to iterate on its task's
# own command plus make tools-test-changed and to leave the whole make
# tools-test to verify, and stays within its budget of 8 KiB.
group_contributor() {
  f="$root/.claude/agents/contributor.md"
  same "contributor.md names make tools-test-changed" 1 "$(grep -c -F 'make tools-test-changed' "$f")"
  same "contributor.md leaves the whole make tools-test to verify" 1 "$(grep -c -F 'leave the whole `make tools-test` to verify' "$f")"
  same "contributor.md stays within 8192 bytes" yes "$([ "$(wc -c < "$f")" -le 8192 ] && echo yes || echo no)"
}

# group_scoped_docs: docs/conventions.md and docs/workflow.md name make
# tools-test-changed, TOOLS_TEST_ONLY, and that verify and CI run the whole
# suite.
group_scoped_docs() {
  for d in conventions workflow; do
    f="$root/docs/$d.md"
    same "docs/$d.md names make tools-test-changed" 1 "$([ "$(grep -c -F 'make tools-test-changed' "$f")" -ge 1 ] && echo 1 || echo 0)"
    same "docs/$d.md names TOOLS_TEST_ONLY" 1 "$([ "$(grep -c -F 'TOOLS_TEST_ONLY' "$f")" -ge 1 ] && echo 1 || echo 0)"
    same "docs/$d.md says verify and CI run the whole suite" 1 "$([ "$(grep -c -F 'verify and CI run the whole' "$f")" -ge 1 ] && echo 1 || echo 0)"
  done
  same "docs/conventions.md lists the target in its commands table" 1 "$(grep -c -F '| `make tools-test-changed` |' "$root/docs/conventions.md")"
  same "docs/workflow.md names the map" 1 "$([ "$(grep -c -F 'tools/tools_scope.sh' "$root/docs/workflow.md")" -ge 1 ] && echo 1 || echo 0)"
}


# group_times: TOOLS_TEST_TIMES=FILE makes tools_test.sh write a line a case,
# the whole seconds, the group, and the name apart by tabs, for the cases
# started in the pool (job_pool.sh keeps their seconds) and the serial ones.
group_times() {
  times="$work/times.tsv"
  want=$(grep -c -E '^expect .*job_pool_test[.]sh' "$here/tools_test.sh")
  tools_test TOOLS_TEST_ONLY="job_pool_test bench_run" TOOLS_TEST_TIMES="$times"
  same "a run that records its seconds exits 0" 0 "$st"
  tab=$(printf '\t')
  same "the file holds a line for each pooled case of job_pool_test" "$want" "$(grep -c "^[0-9][0-9]*$tab"'job_pool_test'"$tab" "$times" 2> /dev/null)"
  bench=$(grep -c "^[0-9][0-9]*$tab"'bench_run'"$tab" "$times" 2> /dev/null)
  same "the file holds a line for each serial case of bench_run" yes "$([ "${bench:-0}" -gt 0 ] && echo yes || echo no)"
  same "every line is seconds, group, and name" 0 "$(grep -c -v -E "^[0-9]+${tab}[a-z_0-9]+${tab}.+" "$times" 2> /dev/null)"
  same "the lines are as many as the cases that ran" "$((want + ${bench:-0}))" "$(grep -c . "$times" 2> /dev/null)"
}


# group_times_relative: a relative TOOLS_TEST_TIMES path names one file for the
# whole run: tools_test.sh makes it absolute where it starts, so the lines land
# in the directory the run started in and not in its scratch directory, which
# the run deletes when it ends.
group_times_relative() {
  want=$(grep -c -E '^expect .*job_pool_test[.]sh' "$here/tools_test.sh")
  mkdir -p "$work/rel"
  (
    cd "$work/rel" || exit 1
    env -u TOOLS_TEST_LIST TOOLS_TEST_ONLY=job_pool_test TOOLS_TEST_TIMES=times.tsv sh "$here/tools_test.sh" > run.out 2>&1
  )
  same "a run with a relative times path exits 0" 0 "$?"
  same "the relative file is in the directory the run started in, a line a case" "$want" "$(grep -c . "$work/rel/times.tsv" 2> /dev/null)"
}


# group_stamp_trap: a run of the stamp group that TERM ends after it planted its
# stamp puts the real build/build.stamp back as it found it (bytes, or none),
# as a run that fails does; this test keeps its own copy of the stamp and puts
# it back too, so a group that does not leaves the developer's stamp alone.
group_stamp_trap() {
  stamp_lock || return 0
  stamp="$root/build/build.stamp"
  mine="$work/trap.keep"
  mine_had=no
  if [ -f "$stamp" ]; then
    mine_had=yes
    cp -p "$stamp" "$mine"
  fi
  mkdir -p "$work/inner"
  grp=
  command -v setsid > /dev/null 2>&1 && grp=setsid
  env TOOLS_STAMP_LOCKED=yes TMPDIR="$work/inner" $grp sh "$here/tools_speed_test.sh" stamp > "$work/trap.out" 2>&1 &
  pid=$!
  n=0
  planted=no
  while [ "$n" -lt 60 ] && kill -0 "$pid" 2> /dev/null; do
    if grep -q -F 'planted by tools_speed_test.sh' "$stamp" 2> /dev/null; then
      planted=yes
      break
    fi
    sleep 1
    n=$((n + 1))
  done
  same "the stamp group planted its stamp before the end" yes "$planted"
  if kill -0 "$pid" 2> /dev/null; then
    if [ -n "$grp" ]; then kill -s TERM -- "-$pid" 2> /dev/null; else kill -TERM "$pid" 2> /dev/null; fi
  fi
  n=0
  while [ "$n" -lt 30 ] && kill -0 "$pid" 2> /dev/null; do
    sleep 1
    n=$((n + 1))
  done
  if kill -0 "$pid" 2> /dev/null; then
    if [ -n "$grp" ]; then kill -s KILL -- "-$pid" 2> /dev/null; else kill -KILL "$pid" 2> /dev/null; fi
  fi
  wait "$pid" 2> /dev/null
  if [ "$mine_had" = yes ]; then
    same "the interrupted run put the real stamp back with its bytes" same "$(cmp -s "$stamp" "$mine" && echo same || echo changed)"
    cp -p "$mine" "$stamp"
  else
    same "the interrupted run left no stamp where there was none" absent "$([ -f "$stamp" ] && echo present || echo absent)"
    rm -f "$stamp"
  fi
  stamp_unlock
}


# group_scope_empty: a scoped run that holds no row is no green run: a new
# tools test script (a group the map knows because the file exists) that
# tools_test.sh does not run ends with "no row runs" naming the group and exit
# 1, not "0/0 passed" and exit 0, so make tools-test-changed never reports
# green for a script that never ran.
group_scope_empty() {
  repo="$work/empty"
  mkdir -p "$repo/docs"
  cp -r "$here" "$repo/tools"
  cp "$root/Makefile" "$repo/Makefile"
  printf 'echo ok\n' > "$repo/tools/zz_new_test.sh"
  same "the map knows the new script as a group" zz_new_test "$(sh "$repo/tools/tools_scope.sh" of tools/zz_new_test.sh)"
  env -u TOOLS_TEST_LIST -u TOOLS_TEST_TIMES TOOLS_TEST_ONLY=zz_new_test sh "$repo/tools/tools_test.sh" > "$work/empty.out" 2>&1
  same "a scoped run that holds no row exits 1" 1 "$?"
  matches "it names the group no row runs" '^no row runs group: zz_new_test$' "$(cat "$work/empty.out")"
  same "it prints no passed total of 0/0" 0 "$(grep -c -E '^0/0 passed$' "$work/empty.out")"
}


# alive PATTERN: whether a process whose command line holds PATTERN runs.
alive() {
  pgrep -f -- "$1" > /dev/null 2>&1
}

# group_workflow_shards: a run of tools/workflow_test.sh with no group runs its
# default list in shares side by side, each share a process of its own named
# after its groups: the first three groups of the default list start three
# processes that run at the same time, so the slowest group, not the sum of
# them all, bounds the run (270 s in one process, the figure of the design).
group_workflow_shards() {
  list=$(sed -n 's/^for g in \${\*:-\(.*\)}; do$/\1/p' "$here/workflow_test.sh")
  # shellcheck disable=SC2086
  set -- $list
  a=$1 b=$2 c=$3
  grp=
  command -v setsid > /dev/null 2>&1 && grp=setsid
  $grp env WORKFLOW_TEST_SHARDS=3 sh "$here/workflow_test.sh" > "$work/shards.out" 2>&1 &
  pid=$!
  n=0
  seen=no
  while [ "$n" -lt 15 ]; do
    if alive "$here/workflow_test.sh $a " && alive "$here/workflow_test.sh $b " && alive "$here/workflow_test.sh $c "; then
      seen=yes
      break
    fi
    sleep 1
    n=$((n + 1))
  done
  if [ -n "$grp" ]; then kill -s TERM -- "-$pid" 2> /dev/null; else kill -TERM "$pid" 2> /dev/null; fi
  sleep 1
  if [ -n "$grp" ]; then kill -s KILL -- "-$pid" 2> /dev/null; fi
  same "the first three groups of the default list run at the same time" yes "$seen"
}


# group_env: a case of tools_test.sh sees none of TOOLS_TEST_ONLY,
# TOOLS_TEST_LIST, and TOOLS_TEST_TIMES, so a tools_test.sh a case runs (a
# nested run of a copy of the tree) is whole and writes no file of this run's:
# the section env_check holds the one row that prints them, and a run scoped
# to it passes alone, its record holding that row.
group_env() {
  tools_test TOOLS_TEST_ONLY=env_check TOOLS_TEST_TIMES="$work/env.tsv"
  same "a run scoped to env_check exits 0" 0 "$st"
  same "its one case passes" "1/1 passed" "$(printf '%s\n' "$out" | grep -E '^[0-9]+/[0-9]+ passed$')"
  same "its record holds one line" 1 "$(grep -c . "$work/env.tsv" 2> /dev/null)"
}


# design_file: the design of this change, open or archived.
design_file() {
  for d in "$root/openspec/changes/tools-test-speed" "$root"/openspec/changes/archive/????-??-??-tools-test-speed; do
    [ -f "$d/design.md" ] && { printf '%s' "$d/design.md"; return; }
  done
}

# calls FILE: the assertion calls of a tools test script, as design.md counts
# them: the lines that set fail=1 or call a helper that reports (expect, same,
# matches, check, has, lacks, says, unsays, holds, refuse, need_in, verdict).
calls() {
  grep -c -E 'fail=1|^[[:space:]]*(expect|same|matches|check|has|lacks|says|unsays|holds|refuse|need_in|verdict)[[:space:]]' "$1"
}

# group_rows: no tools test script holds fewer assertion calls than the list
# of design.md, "- tools/NAME_test.sh: N", whose figures are the counts at the
# start, so an edit of this change loses no row of a script.
group_rows() {
  d=$(design_file)
  [ -n "$d" ] || { same "the design of the change is found" yes no; return; }
  listed=$(grep -c -E '^- tools/[a-z0-9_]+_test[.]sh: [0-9]+$' "$d")
  same "the design lists the row counts of at least 40 scripts" yes "$([ "$listed" -ge 40 ] && echo yes || echo no)"
  grep -E '^- tools/[a-z0-9_]+_test[.]sh: [0-9]+$' "$d" | while IFS= read -r line; do
    f=${line#- }
    f=${f%%:*}
    want=${line##*: }
    got=$(calls "$root/$f" 2> /dev/null)
    if [ "${got:-0}" -lt "$want" ]; then
      echo "fail: $f holds $got assertion calls, the design lists $want"
    fi
  done > "$work/rows.out"
  same "no script holds fewer assertion calls than the design lists" "" "$(cat "$work/rows.out")"
}


# group_order: the timed probes of the pin test (the rows "the upstream-NAME
# probe passes"), which wait for
# every running job and then run alone, are the first rows of tools_test.sh,
# before any job starts, so they never wait for a long one; the every-group row
# of workflow_test.sh, the longest case, follows them at once. Without a
# toolchain the probes are not there and the workflow row is the first.
group_order() {
  # a stub spinel and spin on the PATH of the listing, so the probes are
  # listed whether or not the machine holds the toolchain
  mkdir -p "$work/order_bin"
  printf '#!/bin/sh\nexit 0\n' > "$work/order_bin/spinel"
  cp "$work/order_bin/spinel" "$work/order_bin/spin"
  chmod +x "$work/order_bin/spinel" "$work/order_bin/spin"
  tools_test TOOLS_TEST_LIST=1 PATH="$work/order_bin:$PATH"
  rows=$(printf '%s\n' "$out" | grep "$(printf '\t')")
  # a probe row is named "the upstream-NAME probe passes"; the rows of the
  # upstream-pin group name that group and are no timed probe
  probe='the upstream-[a-z]* probe passes'
  same "the first seven rows are the timed probes" 7 "$(printf '%s\n' "$rows" | head -n 7 | grep -c "$probe")"
  same "no timed probe comes after them" 7 "$(printf '%s\n' "$rows" | grep -c "$probe")"
  same "the every-group row of workflow_test.sh is among the first fifteen" 1 "$(printf '%s\n' "$rows" | head -n 15 | grep -c 'workflow: tools/workflow_test.sh passes every group')"
}


# group_design: the design records, at the pin, the seconds of the whole
# tools tests and of the check stage at the start and at the head, the slowest
# cases with their seconds, and the builds and rbs probe compiles a run
# repeats, each in a line of its section "Figures at the start".
group_design() {
  d=$(design_file)
  [ -n "$d" ] || { same "the design of the change is found" yes no; return; }
  sec=$(awk '/^## Figures at the start$/ { on = 1; next } /^## / { on = 0 } on' "$d")
  has_line() { printf '%s\n' "$sec" | grep -c -E "$1"; }
  same "the figures name the pin" 1 "$(has_line '^- pin: Spinel d6d4a5f0, .*four cores$')"
  same "sh tools/tools_test.sh has its seconds at the start and at the head" 1 "$(has_line '^- sh tools/tools_test[.]sh: [0-9]+ s at the start, [0-9]+ s at the head$')"
  same "make check-stage S=tools-test has its seconds at the start and at the head" 1 "$(has_line '^- make check-stage S=tools-test: [0-9]+ s at the start, [0-9]+ s at the head$')"
  slow=$(has_line '^- slowest case [0-9]+ s: [a-z_:]+: ')
  same "the design names at least ten of the slowest cases" yes "$([ "$slow" -ge 10 ] && echo yes || echo no)"
  same "the repeated builds are counted" 1 "$(has_line '^- repeated builds: [0-9]+ ')"
  same "the rbs probe compiles are counted" 1 "$(has_line '^- rbs probe compiles: [0-9]+ ')"
  same "the figures hold a line for each gain" yes "$([ "$(has_line '^- gain: ')" -ge 3 ] && echo yes || echo no)"
}


# group_order_slices: the slices of tools_backlog_test.sh (slice_run) keep the
# header of tools_test.sh up to its first banner line and run it with the
# cases of one section, so the slow rows that run first sit below that banner,
# after it and before the first section's own code: a slice never holds them.
group_order_slices() {
  t="$root/tools/tools_test.sh"
  banner=$(grep -n -m 1 '^# -\{20,\}' "$t" | cut -d: -f1)
  first=$(grep -n -m 1 '^  expect "spinel pin: the upstream-cache probe passes' "$t" | cut -d: -f1)
  last=$(grep -n -m 1 '^expect "workflow: tools/workflow_test.sh passes every group' "$t" | cut -d: -f1)
  same "the first row that runs first is below the first banner" yes "$([ "$first" -gt "$banner" ] && echo yes || echo no)"
  same "the every-group row of workflow_test.sh is below it too" yes "$([ "$last" -gt "$banner" ] && echo yes || echo no)"
  same "the header above the banner holds no case of the pin test" 0 "$(sed -n "1,${banner}p" "$t" | grep -c 'spinel_pin_test[.]sh')"
}


# group_wired: every group of this script's default list has its own row in
# tools_test.sh, so make tools-test, verify's tools-test stage, and CI run it:
# the listing of the rows names "tools speed: the GROUP group passes" for each.
group_wired() {
  tools_test TOOLS_TEST_LIST=1
  rows=$(printf '%s\n' "$out" | grep "$(printf '\t')")
  list=$(sed -n 's/^groups=\${\*:-\(.*\)}$/\1/p' "$here/tools_speed_test.sh")
  same "the default list of groups is read" yes "$([ -n "$list" ] && echo yes || echo no)"
  for g in $list; do
    same "tools_test.sh has a row for the $g group" 1 "$(printf '%s\n' "$rows" | grep -c -F "tools speed: the $g group passes")"
  done
}


# group_workflow_empty: a run of workflow_test.sh with no group whose default
# list cannot be read (the for line reformatted, here wrapped) fails with a
# FAIL line and exit 1 before it starts a share, instead of printing 0/0
# passed; and the row of tools_test.sh that runs it refuses a total of 0.
group_workflow_empty() {
  mkdir -p "$work/wt/tools"
  awk '/^for g in \$\{\*:-.*\}; do$/ { sub(/; do$/, ""); print; print "do"; next } { print }' "$here/workflow_test.sh" > "$work/wt/tools/workflow_test.sh"
  same "the copy holds the wrapped for line" 1 "$(grep -c '^do$' "$work/wt/tools/workflow_test.sh")"
  env -u WORKFLOW_TEST_SHARDS sh "$work/wt/tools/workflow_test.sh" > "$work/wt.out" 2>&1
  same "a list that cannot be read exits 1" 1 "$?"
  matches "it says so in a FAIL line" '^FAIL .*list' "$(cat "$work/wt.out")"
  same "it prints no total" 0 "$(grep -c -E '^[0-9]+/[0-9]+ passed$' "$work/wt.out")"
  pat=$(sed -n "s/^expect \"workflow: tools\/workflow_test[.]sh passes every group\" 0 '\([^']*\)' .*/\1/p" "$here/tools_test.sh")
  same "the row of the every-group run is found" 1 "$(printf '%s\n' "$pat" | grep -c .)"
  same "its pattern refuses 0/0 passed" 0 "$(printf '0/0 passed\n' | grep -c -E -e "$pat")"
  same "its pattern takes 7/7 passed" 1 "$(printf '7/7 passed\n' | grep -c -E -e "$pat")"
  same "its pattern takes 120/130 passed" 1 "$(printf '120/130 passed\n' | grep -c -E -e "$pat")"
}


# group_workflow_shards_bad: a run of workflow_test.sh with no group refuses a
# shard count that is not a number of 1 or more (0, x, 1x, negative)
# with exit 2 and no total line, and fails when the shares' total is not a
# positive T (here shares that print no total line). A copy with one stub group
# stands for the script, a control run of it passes with 1/1.
group_workflow_shards_bad() {
  mkdir -p "$work/ws/tools"
  awk '/^for g in \$\{\*:-.*\}; do$/ { print "group_stub() { total=$((total + 1)); passed=$((passed + 1)); echo \"ok   stub\"; }"; print "for g in ${*:-stub}; do"; next } { print }' "$here/workflow_test.sh" > "$work/ws/tools/ok.sh"
  grep -v '^echo "\$passed/\$total passed"$' "$work/ws/tools/ok.sh" > "$work/ws/tools/mute.sh"
  same "the copy holds the stub list" 1 "$(grep -c '^for g in \${\*:-stub}; do$' "$work/ws/tools/ok.sh")"
  same "the mute copy lost the final total line" 1 "$(( $(grep -c 'passed"$' "$work/ws/tools/ok.sh") - $(grep -c 'passed"$' "$work/ws/tools/mute.sh") ))"
  env WORKFLOW_TEST_SHARDS=1 sh "$work/ws/tools/ok.sh" > "$work/ws.ok" 2>&1
  same "a control run of the copy exits 0" 0 "$?"
  matches "a control run totals 1/1" '^1/1 passed$' "$(cat "$work/ws.ok")"
  for bad in 0 x 1x -1; do
    env WORKFLOW_TEST_SHARDS="$bad" sh "$work/ws/tools/ok.sh" > "$work/ws.bad" 2>&1
    same "a shard count of '$bad' exits 2" 2 "$?"
    same "a shard count of '$bad' prints no total" 0 "$(grep -c -E 'passed$' "$work/ws.bad")"
    same "a shard count of '$bad' runs no shell error" 0 "$(grep -c -E 'Illegal number|No such file' "$work/ws.bad")"
    matches "a shard count of '$bad' is refused in a FAIL line" '^FAIL .*WORKFLOW_TEST_SHARDS' "$(cat "$work/ws.bad")"
  done
  env WORKFLOW_TEST_SHARDS=1 sh "$work/ws/tools/mute.sh" > "$work/ws.mute" 2>&1
  same "shares that print no total exit 1" 1 "$?"
  matches "it says so in a FAIL line" '^FAIL .*total' "$(cat "$work/ws.mute")"
}

# ci_git DIR ARGS...: git in DIR with an identity.
ci_git() {
  d=$1
  shift
  git -C "$d" -c user.name=Claude -c user.email=noreply@anthropic.com "$@"
}

# ci_fixture: the repositories of the checks of tools/tools_ci.sh, made once:
# $ci_real stands for the real Spinel checkout, one commit that holds
# src/probe.c, its commit in $ci_pin; $ci_tree stands for the repository the
# check clones, three commits in a line, so a clone at depth 2 holds two.
ci_fixture() {
  [ -z "${ci_ready:-}" ] || return 0
  ci_ready=1
  ci_real="$work/ci-real"
  ci_tree="$work/ci-tree"
  mkdir -p "$ci_real/src" "$ci_tree"
  printf 'marker: the line a tools test reads\n' > "$ci_real/src/probe.c"
  git -C "$ci_real" init -q -b main
  ci_git "$ci_real" add -A
  ci_git "$ci_real" commit -q -m "the pin"
  ci_pin=$(git -C "$ci_real" rev-parse HEAD)
  git -C "$ci_tree" init -q -b main
  for n in one two three; do
    printf '%s\n' "$n" > "$ci_tree/$n.txt"
    ci_git "$ci_tree" add -A
    ci_git "$ci_tree" commit -q -m "$n"
  done
}

# group_ci_trap: a check killed by TERM while its command runs leaves none
# of its scratch directories (the clone of the head, the Spinel source) in
# TMPDIR, as when it ends by itself: the script traps the signals as well as
# its exit.
group_ci_trap() {
  ci_fixture
  mkdir -p "$work/cit"
  env TMPDIR="$work/cit" TOOLS_CI_CMD="touch $work/cit.started; sleep 60" TOOLS_CI_REAL_SPINEL="$ci_real" TOOLS_CI_REF="$ci_pin" TOOLS_CI_TREE="$ci_tree" sh "$here/tools_ci.sh" run > "$work/cit.out" 2>&1 &
  pid=$!
  n=0
  while [ ! -f "$work/cit.started" ] && [ "$n" -lt 40 ]; do
    sleep 0.5
    n=$((n + 1))
  done
  same "the command of the check started" yes "$([ -f "$work/cit.started" ] && echo yes || echo no)"
  same "the clone is in TMPDIR while it runs" yes "$([ -n "$(ls "$work/cit")" ] && echo yes || echo no)"
  kill -s TERM "$pid" 2> /dev/null
  wait "$pid"
  same "the check ends with a failing status" yes "$([ "$?" -ne 0 ] && echo yes || echo no)"
  same "no scratch directory is left in TMPDIR" "" "$(ls "$work/cit")"
}


# group_ci_trap_fg: a TERM sent to the script alone (its pid, not its process
# group) while a long command runs ends the check at once, the command's
# process with it, and removes the scratch directories: a shell holds a trap
# until its foreground child ends, so the command runs in the background and
# the trap ends its group.
group_ci_trap_fg() {
  ci_fixture
  mkdir -p "$work/citf"
  env TMPDIR="$work/citf" TOOLS_CI_CMD="echo \$\$ > $work/citf.pid; touch $work/citf.started; exec sleep 60" TOOLS_CI_REAL_SPINEL="$ci_real" TOOLS_CI_REF="$ci_pin" TOOLS_CI_TREE="$ci_tree" sh "$here/tools_ci.sh" run > "$work/citf.out" 2>&1 &
  pid=$!
  n=0
  while [ ! -f "$work/citf.started" ] && [ "$n" -lt 40 ]; do
    sleep 0.5
    n=$((n + 1))
  done
  same "the long command of the check started" yes "$([ -f "$work/citf.started" ] && echo yes || echo no)"
  kill -s TERM "$pid" 2> /dev/null
  n=0
  while kill -0 "$pid" 2> /dev/null && [ "$n" -lt 20 ]; do
    sleep 0.5
    n=$((n + 1))
  done
  alive=no
  kill -0 "$pid" 2> /dev/null && alive=yes
  same "the check ends within 10 seconds of a TERM sent to its pid alone" no "$alive"
  sleeper=$(cat "$work/citf.pid" 2> /dev/null)
  if [ "$alive" = yes ]; then
    kill -s KILL "$pid" 2> /dev/null
  fi
  wait "$pid" 2> /dev/null
  sleep 1
  sl=no
  [ -n "$sleeper" ] && kill -0 "$sleeper" 2> /dev/null && sl=yes
  same "the command's process is ended with the check" no "$sl"
  if [ "$sl" = yes ]; then
    kill -s KILL "$sleeper" 2> /dev/null
  fi
  same "no scratch directory is left in TMPDIR" "" "$(ls "$work/citf")"
}


# group_stamp_lock: the groups that plant the real build/build.stamp (stamp
# and stamp-trap) never overlap: each takes build/.stamp-lock (a directory
# made with mkdir, its pid file the holder's) before it touches the stamp and
# waits while another holds it, so a run started while the lock is held plants
# nothing until the lock goes; a lock whose holder is gone is taken over; and
# the lock is gone when the group ends.
# stamp_lock_run GROUP: the group in a run of its own while this test holds
# the lock; what it did meanwhile and how it ended are checked.
stamp_lock_run() {
  stamp_lock || return 0
  mkdir -p "$work/sl"
  grp=
  command -v setsid > /dev/null 2>&1 && grp=setsid
  env -u TOOLS_STAMP_LOCKED TMPDIR="$work/sl" $grp sh "$here/tools_speed_test.sh" "$1" > "$work/sl.out" 2>&1 &
  slpid=$!
  planted=no
  n=0
  while [ "$n" -lt 12 ]; do
    grep -q -F 'planted by tools_speed_test.sh' "$root/build/build.stamp" 2> /dev/null && planted=yes
    sleep 0.25
    n=$((n + 1))
  done
  alive=no
  kill -0 "$slpid" 2> /dev/null && alive=yes
  same "the $1 group plants nothing while another run holds the lock" no "$planted"
  same "the $1 group waits while another run holds the lock" yes "$alive"
  stamp_unlock
  n=0
  while kill -0 "$slpid" 2> /dev/null && [ "$n" -lt 120 ]; do
    sleep 1
    n=$((n + 1))
  done
  if kill -0 "$slpid" 2> /dev/null; then
    if [ -n "$grp" ]; then kill -s KILL -- "-$slpid" 2> /dev/null; else kill -s KILL "$slpid" 2> /dev/null; fi
  fi
  wait "$slpid"
  same "the $1 group passes once the lock is released" 0 "$?"
  matches "the $1 group reports its pass" "^ok   tools speed: $1\$" "$(cat "$work/sl.out")"
  same "the lock is gone when the $1 group ends" absent "$([ -d "$root/build/.stamp-lock" ] && echo present || echo absent)"
}

group_stamp_lock() {
  stamp_lock_run stamp
  stamp_lock_run stamp-trap
  # a lock whose holder is gone does not block the next run
  stamp_lock || return 0
  dead=$(sh -c 'echo $$')
  printf '%s\n' "$dead" > "$root/build/.stamp-lock/pid"
  stamp_locked=no
  env -u TOOLS_STAMP_LOCKED TMPDIR="$work/sl" sh "$here/tools_speed_test.sh" stamp > "$work/sl.out" 2>&1
  same "a lock of a holder that is gone is taken over and the group passes" 0 "$?"
  same "the taken-over lock is gone when the group ends" absent "$([ -d "$root/build/.stamp-lock" ] && echo present || echo absent)"
  rm -rf "$root/build/.stamp-lock"
}


# group_stamp_steal: taking over the stamp lock of a holder that is gone
# never removes the lock of a live run, and never waits for a lock that
# holds no pid. Two runs find the lock of a dead holder; a stand-in for cat
# stops the first at its second read of the pid file (the one before its
# takeover) while the second looks at the lock: the second must not take the
# lock the first has not yet removed, and no pid but the first's may name the
# lock while both run. A lock with no pid file, its holder gone between mkdir
# and the pid write, is taken over after a few seconds, not after 300.
group_stamp_steal() {
  stamp_lock || return 0
  stamp="$root/build/build.stamp"
  keep="$work/keep.stamp"
  had=no
  if [ -f "$stamp" ]; then
    had=yes
    cp -p "$stamp" "$keep"
  fi
  stamp_planted=yes
  grp=
  command -v setsid > /dev/null 2>&1 && grp=setsid
  # a lock with no pid file
  rm -f "$root/build/.stamp-lock/pid"
  stamp_locked=no
  mkdir -p "$work/ss0"
  env -u TOOLS_STAMP_LOCKED TMPDIR="$work/ss0" $grp sh "$here/tools_speed_test.sh" stamp > "$work/ss0.out" 2>&1 &
  zpid=$!
  n=0
  while kill -0 "$zpid" 2> /dev/null && [ "$n" -lt 40 ]; do
    sleep 1
    n=$((n + 1))
  done
  if kill -0 "$zpid" 2> /dev/null; then
    echo "fail: a lock with no pid file was not taken over in 40 seconds"
    fail=1
    if [ -n "$grp" ]; then kill -s KILL -- "-$zpid" 2> /dev/null; else kill -s KILL "$zpid" 2> /dev/null; fi
  fi
  wait "$zpid"
  same "a lock with no pid file is taken over and the group passes" 0 "$?"
  rm -rf "$root/build/.stamp-lock" "$root"/build/.stamp-lock.take.*
  # two runs find the lock of a dead holder
  stamp_lock || return 0
  dead=$(sh -c 'echo $$')
  printf '%s\n' "$dead" > "$root/build/.stamp-lock/pid"
  stamp_locked=no
  state="$work/shim-state"
  mkdir -p "$work/shim" "$state" "$work/ssa" "$work/ssb"
  cat > "$work/shim/cat" <<'SHIM'
#!/bin/sh
# the pid file of the stamp lock: the second read of any run stops until the
# file go exists; every read is counted in the state directory
case "${1:-}" in
  */.stamp-lock/pid)
    n=1
    until mkdir "$SHIM_STATE/r$n" 2> /dev/null; do n=$((n + 1)); done
    v=$("$SHIM_REAL" "$@" 2> /dev/null)
    s=$?
    if [ "$n" -eq 2 ]; then
      : > "$SHIM_STATE/paused"
      w=0
      while [ ! -e "$SHIM_STATE/go" ] && [ "$w" -lt 600 ]; do
        sleep 0.1
        w=$((w + 1))
      done
    fi
    printf '%s\n' "$v"
    exit "$s"
    ;;
esac
exec "$SHIM_REAL" "$@"
SHIM
  chmod +x "$work/shim/cat"
  realcat=$(command -v cat)
  env -u TOOLS_STAMP_LOCKED PATH="$work/shim:$PATH" SHIM_STATE="$state" SHIM_REAL="$realcat" TMPDIR="$work/ssa" $grp sh "$here/tools_speed_test.sh" stamp > "$work/ssa.out" 2>&1 &
  apid=$!
  n=0
  while [ ! -e "$state/paused" ] && [ "$n" -lt 150 ]; do
    sleep 0.1
    n=$((n + 1))
  done
  same "the first run reads the lock of the dead holder twice" yes "$([ -e "$state/paused" ] && echo yes || echo no)"
  env -u TOOLS_STAMP_LOCKED PATH="$work/shim:$PATH" SHIM_STATE="$state" SHIM_REAL="$realcat" TMPDIR="$work/ssb" $grp sh "$here/tools_speed_test.sh" stamp > "$work/ssb.out" 2>&1 &
  bpid=$!
  n=0
  while [ ! -d "$state/r3" ] && [ "$n" -lt 150 ]; do
    sleep 0.1
    n=$((n + 1))
  done
  same "the second run looks at the lock" yes "$([ -d "$state/r3" ] && echo yes || echo no)"
  sleep 1.5
  : > "$state/go"
  seen=
  n=0
  while [ "$n" -lt 100 ]; do
    p=$(cat "$root/build/.stamp-lock/pid" 2> /dev/null)
    if [ -n "$p" ] && [ "$p" != "$dead" ] && kill -0 "$apid" 2> /dev/null && kill -0 "$bpid" 2> /dev/null; then
      case " $seen " in
        *" $p "*) ;;
        *) seen="$seen $p" ;;
      esac
    fi
    if ! kill -0 "$apid" 2> /dev/null || ! kill -0 "$bpid" 2> /dev/null; then
      break
    fi
    sleep 0.1
    n=$((n + 1))
  done
  same "no pid but one names the lock while both runs live" yes "$([ "$(printf '%s\n' $seen | grep -c .)" -le 1 ] && echo yes || echo no)"
  n=0
  while { kill -0 "$apid" 2> /dev/null || kill -0 "$bpid" 2> /dev/null; } && [ "$n" -lt 120 ]; do
    sleep 1
    n=$((n + 1))
  done
  for k in "$apid" "$bpid"; do
    if kill -0 "$k" 2> /dev/null; then
      if [ -n "$grp" ]; then kill -s KILL -- "-$k" 2> /dev/null; else kill -s KILL "$k" 2> /dev/null; fi
    fi
  done
  wait "$apid"
  same "the first run passes" 0 "$?"
  wait "$bpid"
  same "the second run passes" 0 "$?"
  rm -rf "$root/build/.stamp-lock" "$root"/build/.stamp-lock.take.*
  # the stamp the runs left is the one that was there
  stamp_lock || return 0
  stamp_restore
  stamp_unlock
}


# group_scope_deleted: a tools test script the branch deletes or renames is no
# group any more: its path maps to none, so make tools-test-changed never
# hands tools_test.sh a group it refuses as unknown; one that still exists
# keeps its own group.
group_scope_deleted() {
  same "a tools test script that does not exist maps to none" none "$(scope of tools/zz_gone""_test.sh)"
  same "a deleted one among others leaves the others" job_pool_test "$(scope of tools/zz_gone""_test.sh tools/job_pool_test.sh)"
  same "a tools test script that exists still maps to its group" job_pool_test "$(scope of tools/job_pool_test.sh)"
  repo="$work/deleted"
  mkdir -p "$repo/docs"
  cp -r "$here" "$repo/tools"
  cp "$root/Makefile" "$repo/Makefile"
  printf 'one\n' > "$repo/docs/a.md"
  git -C "$repo" init -q -b main
  git_q add -A
  git_q commit -q -m base
  git_q checkout -q -b chore/x
  git_q rm -q tools/job_pool_test.sh
  git_q commit -q -m "delete a test"
  matches "a branch that deletes a tools test reaches no group" '^tools-test-changed: no tools test reads the diff from main$' "$(changed_make)"
  git_q mv tools/build_repeats_test.sh tools/zz_renamed_test.sh
  git_q commit -q -m "rename a test"
  matches "a branch that renames a tools test reaches the new name only" '^tools-test-changed: the diff from main reaches the groups: zz_renamed_test$' "$(changed_make)"
}


# ci_run CMD [NAME=VALUE...]: sh tools/tools_ci.sh run on the fixtures, with
# CMD as the command of the check and the variables set as given; its status
# in $st, its output in $out.
ci_run() {
  ci_fixture
  cmd=$1
  shift
  env TOOLS_CI_CMD="$cmd" TOOLS_CI_REAL_SPINEL="$ci_real" TOOLS_CI_REF="$ci_pin" TOOLS_CI_TREE="$ci_tree" "$@" sh "$here/tools_ci.sh" run > "$work/ci.out" 2>&1
  st=$?
  out=$(cat "$work/ci.out")
}

# group_ci_source: the check named tools-test-ci (tools/tools_ci.sh) runs its
# command, make tools-test, with SPINEL_SRC at an empty directory of its own,
# never the real checkout and never the one the caller had, and with no
# TOOLS_TEST_ONLY, TOOLS_TEST_LIST, or TOOLS_TEST_TIMES, so it runs every row;
# a test that reads Spinel's sources CI does not provide fails there.
group_ci_source() {
  ci_run 'echo "src=$SPINEL_SRC"; echo "count=$(ls -A "$SPINEL_SRC" | wc -l | tr -d " ")"; echo "only=${TOOLS_TEST_ONLY:-none} list=${TOOLS_TEST_LIST:-none} times=${TOOLS_TEST_TIMES:-none}"' \
    TOOLS_TEST_ONLY=job_pool_test TOOLS_TEST_LIST=1 TOOLS_TEST_TIMES=/dev/null SPINEL_SRC="$root/tmp/.spinel"
  same "the check runs its command and passes" 0 "$st"
  matches "SPINEL_SRC is an empty directory" '^count=0$' "$out"
  matches "the check's command sees no filter of the scoped run" '^only=none list=none times=none$' "$out"
  src=$(printf '%s\n' "$out" | sed -n 's/^src=//p')
  same "SPINEL_SRC is not the one the caller had" no "$([ "$src" = "$root/tmp/.spinel" ] && echo yes || echo no)"
  same "SPINEL_SRC is not the real checkout" no "$([ "$src" = "$ci_real" ] && echo yes || echo no)"
  same "SPINEL_SRC is gone when the check ends" no "$([ -e "$src" ] && echo yes || echo no)"
  ci_run 'exit 3'
  same "the command's own status is the check's" 3 "$st"
  plan=$(sh "$here/tools_ci.sh" plan 2>&1)
  matches "the plan names the empty SPINEL_SRC" '^SPINEL_SRC: an empty directory' "$plan"
  matches "the plan runs the whole tools tests" '^would run: make tools-test$' "$plan"
  same "a word the check does not know is refused with exit 2" 2 "$(sh "$here/tools_ci.sh" nope > /dev/null 2>&1; echo $?)"
}


# ci_snap DIR: what a checkout of Spinel shows of itself: its listing, down to
# two levels, its checked-out commit, and the files git sees changed in it.
ci_snap() {
  find "$1/" -maxdepth 2 | sort | cksum
  git -C "$1" rev-parse HEAD
  git -C "$1" status --porcelain | wc -l
}

# group_ci_real_spinel: the check reads the pin from the real Spinel checkout
# (TOOLS_CI_SOURCE=pin, the way CI's make spinel-source fills SPINEL_SRC) into
# its empty directory and never touches the real one: its listing and its
# checked-out commit are the same before and after, and the tests read the
# copy.
group_ci_real_spinel() {
  ci_fixture
  before=$(ci_snap "$ci_real")
  ci_run 'cat "$SPINEL_SRC/src/probe.c"; git -C "$SPINEL_SRC" rev-parse HEAD; git -C "$SPINEL_SRC" rev-parse --is-shallow-repository' TOOLS_CI_SOURCE=pin
  same "the check with the pin passes" 0 "$st"
  matches "the tests read the pin's source in SPINEL_SRC" '^marker: the line a tools test reads$' "$out"
  matches "SPINEL_SRC is at the pin" "^$ci_pin\$" "$out"
  same "the real checkout keeps its listing, its commit, and its changes" "$before" "$(ci_snap "$ci_real")"
  # the real checkout of this repository, when it is at the pin: the same
  real="$root/tmp/.spinel"
  pin=$(make --no-print-directory -s -C "$root" spinel-rev 2> /dev/null)
  if [ -d "$real/.git" ] && [ "$(git -C "$real" rev-parse HEAD 2> /dev/null)" = "$pin" ]; then
    before=$(ci_snap "$real")
    env TOOLS_CI_CMD='ls "$SPINEL_SRC/Makefile"' TOOLS_CI_SOURCE=pin TOOLS_CI_TREE="$ci_tree" sh "$here/tools_ci.sh" run > "$work/ci.out" 2>&1
    same "the check takes the pin from tmp/.spinel" 0 "$?"
    same "tmp/.spinel keeps its listing, its commit, and its changes" "$before" "$(ci_snap "$real")"
  fi
}


# group_ci_fixture: a tools test that reads Spinel's sources (the fixture
# greps src/probe.c of SPINEL_SRC, the way the upstream probes of
# spinel_pin_test.sh read their sites) fails under the check named
# tools-test-ci with SPINEL_SRC left empty, which is what CI had before its
# step make spinel-source, and passes when the check provides the source,
# which is what make tools-test-ci does.
group_ci_fixture() {
  ci_fixture
  reads='grep -q "marker: the line" "$SPINEL_SRC/src/probe.c"'
  env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL TOOLS_CI_CMD="$reads" TOOLS_CI_SOURCE=none TOOLS_CI_REAL_SPINEL="$ci_real" TOOLS_CI_REF="$ci_pin" TOOLS_CI_TREE="$ci_tree" make -s -C "$root" tools-test-ci > "$work/ci.out" 2>&1
  same "a test that reads Spinel's source fails under the check with no source" yes "$([ "$?" -ne 0 ] && echo yes || echo no)"
  env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL TOOLS_CI_CMD="$reads" TOOLS_CI_REAL_SPINEL="$ci_real" TOOLS_CI_REF="$ci_pin" TOOLS_CI_TREE="$ci_tree" make -s -C "$root" tools-test-ci > "$work/ci.out" 2>&1
  same "it passes when the check provides the source, as make tools-test-ci does" 0 "$?"
  ci_run "$reads" TOOLS_CI_SOURCE=pin
  same "it passes with the source from the script too" 0 "$st"
  ci_run "$reads" TOOLS_CI_SOURCE=none
  same "it fails with no source from the script too" yes "$([ "$st" -ne 0 ] && echo yes || echo no)"
  ci_run "$reads" TOOLS_CI_SOURCE=nope
  same "a source that is neither pin nor none is refused with exit 2" 2 "$st"
}


# group_ci_shallow: the check runs in a clone of the committed head at depth
# 2, CI's fetch-depth, so a test that reads history past a commit's first
# parent fails there (the fixture counts three commits and the clone holds
# two) and passes in a full clone (TOOLS_CI_DEPTH=0). The clone is a copy: the
# repository it is made from is not written.
group_ci_shallow() {
  ci_fixture
  deep='[ "$(git rev-list --count HEAD)" -ge 3 ]'
  ci_run "$deep"
  same "a test that reads the third commit fails in the check, at depth 2" yes "$([ "$st" -ne 0 ] && echo yes || echo no)"
  ci_run "$deep" TOOLS_CI_DEPTH=0
  same "it passes in a full clone" 0 "$st"
  ci_run 'echo "shallow=$(git rev-parse --is-shallow-repository) commits=$(git rev-list --count HEAD) top=$(git rev-parse --show-toplevel) file=$(ls three.txt)"; touch scratch.txt'
  matches "the clone is shallow and holds two commits and the head's files" '^shallow=true commits=2 top=.* file=three[.]txt$' "$out"
  top=$(printf '%s\n' "$out" | sed -n 's/.* top=\(.*\) file=.*/\1/p')
  same "the clone is not the repository it was made from" no "$([ "$top" = "$ci_tree" ] && echo yes || echo no)"
  same "the repository it was made from is not written" no "$([ -e "$ci_tree/scratch.txt" ] && echo yes || echo no)"
  ci_run 'git rev-parse --is-shallow-repository' TOOLS_CI_DEPTH=0
  matches "a depth of 0 is a full clone" '^false$' "$out"
  ci_run 'true' TOOLS_CI_DEPTH=deep
  same "a depth that is no number is refused with exit 2" 2 "$st"
  matches "the plan says the depth" '^clone: .* at depth 2' "$(sh "$here/tools_ci.sh" plan 2>&1)"
}


# group_ci_docs: docs/conventions.md names make tools-test-ci, what it does,
# and when to run it; the target runs the script with no filter, so it runs
# every row of make tools-test, none skipped; the design records the seconds
# of the check and of its clone, the reason depth 2 is kept.
group_ci_docs() {
  c="$root/docs/conventions.md"
  same "conventions.md names make tools-test-ci in its checks line" 1 "$(grep -c -E '^- Checks: .*`make tools-test-ci`' "$c")"
  same "it says to run it before the push, when a test reads Spinel's source or history" 1 "$(grep -c -E '^- Checks: .*`make tools-test-ci`.*before the push' "$c")"
  same "its commands table has a row for make tools-test-ci" 1 "$(grep -c -F '| `make tools-test-ci` |' "$c")"
  dry=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -n -C "$root" tools-test-ci 2>&1)
  matches "the target runs tools/tools_ci.sh" 'sh tools/tools_ci[.]sh run' "$dry"
  same "the target sets no filter of its own" 0 "$(printf '%s\n' "$dry" | grep -c -E 'TOOLS_TEST_(ONLY|LIST|TIMES)')"
  plan=$(env -u TOOLS_CI_CMD sh "$here/tools_ci.sh" plan 2>&1)
  matches "the check's command is the whole make tools-test" '^would run: make tools-test$' "$plan"
  d=$(design_file)
  [ -n "$d" ] || { same "the design of the change is found" yes no; return; }
  matches "the design records the seconds of the check and of its clone" '^- tools-test-ci: [0-9]+ s at the head, the clone and the pin [0-9]+ s of it, depth 2 affordable$' "$(awk '/^## Figures at the start$/ { on = 1; next } /^## / { on = 0 } on' "$d")"
}


# group_ci_make_env: the check's command sees no variable of the make that
# started it (MAKELEVEL, MAKEFLAGS, MFLAGS), as in CI, where nothing wraps the
# step: a nested make there would print "Entering directory" lines and run
# silent, and a test that reads a make's output fails on that alone.
group_ci_make_env() {
  ci_fixture
  env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL TOOLS_CI_CMD='echo "level=${MAKELEVEL:-none} flags=${MAKEFLAGS:-none} mflags=${MFLAGS:-none}"' TOOLS_CI_SOURCE=none TOOLS_CI_REAL_SPINEL="$ci_real" TOOLS_CI_REF="$ci_pin" TOOLS_CI_TREE="$ci_tree" make -s -C "$root" tools-test-ci > "$work/ci.out" 2>&1
  same "the check started by make passes" 0 "$?"
  matches "its command sees no make variable" '^level=none flags=none mflags=none$' "$(cat "$work/ci.out")"
  ci_run 'echo "level=${MAKELEVEL:-none} flags=${MAKEFLAGS:-none}"' MAKELEVEL=2 MAKEFLAGS=ks
  matches "the script takes them out whoever set them" '^level=none flags=none$' "$out"
}


# group_ci_env: the check's command sees none of the check's own variables
# (TOOLS_CI_*), so the tools tests of the check, which run inside make
# tools-test-ci with the pin's source, find the defaults they test, and a
# nested check starts clean.
group_ci_env() {
  ci_run 'echo "env: ${TOOLS_CI_CMD:-none} ${TOOLS_CI_SOURCE:-none} ${TOOLS_CI_DEPTH:-none} ${TOOLS_CI_TREE:-none} ${TOOLS_CI_REAL_SPINEL:-none} ${TOOLS_CI_REF:-none}"' TOOLS_CI_SOURCE=pin TOOLS_CI_DEPTH=0
  same "the check passes" 0 "$st"
  matches "its command sees no TOOLS_CI variable" '^env: none none none none none none$' "$out"
  ci_run "sh $here/tools_speed_test.sh ci-source" TOOLS_CI_SOURCE=pin TOOLS_CI_DEPTH=0
  nested=$out
  matches "the group of the check passes inside the check, whose variables are set" '^ok   tools speed: ci-source$' "$nested"
}

# group_design_found: design_file finds the design of this change and no other
# whose directory name ends the same: the planning change of it
# (plan-tools-test-speed, archived beside it) is no design of this one, and the
# file found holds the section of the figures.
group_design_found() {
  d=$(design_file)
  case $d in
    */openspec/changes/tools-test-speed/design.md | */openspec/changes/archive/????-??-??-tools-test-speed/design.md) found=yes ;;
    *) found=no ;;
  esac
  same "the design found is the one of the change, not of its planning" yes "$found"
  same "the design found holds the figures at the start" 1 "$(grep -c '^## Figures at the start$' "$d" 2> /dev/null)"
}

# group_stamp_serial: the groups that take, plant, or forge the real stamp lock
# (stamp, stamp-trap, stamp-lock, stamp-steal) never run side by side in the
# pool of tools_test.sh: run together, stamp-lock and stamp-steal remove and
# forge the lock a sibling holds, so the pool runs them in turn (pool_fits
# says no), by path as tools_test.sh runs them and by name; any other group
# of this script, and a script of another name, still fits.
group_stamp_serial() {
  . "$here/job_pool.sh"
  for g in stamp stamp-trap stamp-lock stamp-steal; do
    if pool_fits sh "$here/tools_speed_test.sh" "$g"; then got=yes; else got=no; fi
    same "the pool runs the $g row in turn" no "$got"
  done
  if pool_fits sh "$here/tools_speed_test.sh" design; then got=yes; else got=no; fi
  same "the pool still runs the design row beside others" yes "$got"
  if pool_fits sh "$here/other_test.sh" stamp; then got=yes; else got=no; fi
  same "the pool still runs a stamp group of another script beside others" yes "$got"
  # every row of the four is in tools_test.sh, so none escapes the rule
  for g in stamp stamp-trap stamp-lock stamp-steal; do
    same "tools_test.sh runs the $g group by the path the rule names" 1 "$(grep -c -E -e "^expect .*tools_speed_test[.]sh\" $g\$" "$here/tools_test.sh")"
  done
}


# group_deferred_served: every task of the plan is served by a task of the
# change's tasks.md tagged [sprint N] for it (the tag tools/workflow.sh outcome
# reads), so the plan's tasks the delivery finished are never reported as
# having no task, and docs/deferred.md holds no entry of this plan's tasks.
group_deferred_served() {
  for d in "$root/openspec/changes/tools-test-speed" "$root"/openspec/changes/archive/????-??-??-tools-test-speed; do
    [ -f "$d/plan.md" ] && [ -f "$d/tasks.md" ] && break
  done
  same "the plan and the tasks of the change are found" yes "$([ -f "$d/plan.md" ] && [ -f "$d/tasks.md" ] && echo yes || echo no)"
  for n in $(sed -n -E 's/^## Task ([0-9]+): .*/\1/p' "$d/plan.md"); do
    same "a task of tasks.md is tagged [sprint $n]" yes "$(grep -q -E "^- \[[ x]\] [0-9][0-9.]* .*\[sprint $n\]" "$d/tasks.md" && echo yes || echo no)"
  done
  same "docs/deferred.md holds no entry from the plan of the change" 0 "$(grep -c -x -F -e '- From: openspec/changes/tools-test-speed/plan.md' "$root/docs/deferred.md")"
}

groups=${*:-stamp filter scope-map scope-all changed full contributor scoped-docs times workflow-shards env rows design order order-slices wired workflow-empty ci-source ci-real-spinel ci-fixture ci-shallow ci-docs ci-make-env ci-env ci-trap scope-deleted times-relative stamp-trap scope-empty ci-trap-fg stamp-lock stamp-steal workflow-shards-bad design-found stamp-serial deferred-served}
for g in $groups; do
  case $g in
    stamp) group_stamp ;;
    filter) group_filter ;;
    scope-map) group_scope_map ;;
    scope-all) group_scope_all ;;
    changed) group_changed ;;
    full) group_full ;;
    contributor) group_contributor ;;
    scoped-docs) group_scoped_docs ;;
    times) group_times ;;
    workflow-shards) group_workflow_shards ;;
    env) group_env ;;
    rows) group_rows ;;
    design) group_design ;;
    order) group_order ;;
    order-slices) group_order_slices ;;
    wired) group_wired ;;
    workflow-empty) group_workflow_empty ;;
    ci-source) group_ci_source ;;
    ci-real-spinel) group_ci_real_spinel ;;
    ci-fixture) group_ci_fixture ;;
    ci-shallow) group_ci_shallow ;;
    ci-docs) group_ci_docs ;;
    ci-make-env) group_ci_make_env ;;
    ci-env) group_ci_env ;;
    ci-trap) group_ci_trap ;;
    ci-trap-fg) group_ci_trap_fg ;;
    stamp-lock) group_stamp_lock ;;
    stamp-steal) group_stamp_steal ;;
    workflow-shards-bad) group_workflow_shards_bad ;;
    design-found) group_design_found ;;
    stamp-serial) group_stamp_serial ;;
    deferred-served) group_deferred_served ;;
    scope-deleted) group_scope_deleted ;;
    times-relative) group_times_relative ;;
    stamp-trap) group_stamp_trap ;;
    scope-empty) group_scope_empty ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   tools speed: $g"
done

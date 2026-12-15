#!/bin/sh
# Tests the faster suite of the change make-test-workflow: the row of
# tools-test that fails when the assertions of a test dropped against the
# record, and each gain the design names for the tools tests, the generators
# check, and the test run, with the seconds the design records before and
# after.
# Usage: sh tools/suite_faster_test.sh [GROUP...]   with no group, every group runs;
# groups: counts-row tools-gain generators-gain harness-gain deferred-frame
# generators-owner generators-takeover deferred-stamps gitconfig-count generators-nopid
# gitconfig-zeros generators-staleclaim generators-reapclaim generators-pidreuse
# Run from anywhere: it finds the repository from its own path.
set -u

here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-suite-faster-test.XXXXXX")
trap 'rm -rf "$work"' EXIT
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

# git_q ARGS...: git with an identity, no hooks, no signing.
git_q() {
  git -c user.name=probe -c user.email=probe -c commit.gpgsign=false -c core.hooksPath=/dev/null "$@"
}

# group_counts_row: tools/test_timing.sh counts row compares the snapshots of
# the tree with those of the base, the merge base of HEAD and origin/main
# (COUNTS_BASE names another), and fails a test whose count dropped or whose
# snapshot vanished; tools/tools_test.sh holds the row that runs it.
group_counts_row() {
  script=$here/test_timing.sh
  same "tools/tools_test.sh holds a row that runs counts row" 1 "$(grep -c -E '^expect .*test_timing[.]sh counts row' "$here/tools_test.sh" | tr -d ' ')"
  d=$work/counts-row
  rm -rf "$d"
  mkdir -p "$d/test"
  git_q -C "$d" init -q
  printf 'ok   one\na: 5 passed, 0 failed\n' > "$d/test/a.rb.expected"
  printf 'ok   one\nb: 3 passed, 0 failed\n' > "$d/test/b.rb.expected"
  git_q -C "$d" add -A
  git_q -C "$d" commit -q -m base
  base=$(git -C "$d" rev-parse HEAD)
  git -C "$d" update-ref refs/remotes/origin/main "$base"
  (cd "$d" && sh "$script" counts row) > "$work/counts-row.out" 2>&1
  same "a tree equal to the base loses nothing" 0 "$?"
  same "the clean line names the base" "counts: 2 tests, 8 assertions, none lost against $base" "$(cat "$work/counts-row.out")"
  # a dropped count and a vanished snapshot fail the row, a new test does not
  printf 'ok   one\na: 4 passed, 0 failed\n' > "$d/test/a.rb.expected"
  rm "$d/test/b.rb.expected"
  printf 'c: 2 passed, 0 failed\n' > "$d/test/c.rb.expected"
  git_q -C "$d" add -A
  git_q -C "$d" commit -q -m drop
  (cd "$d" && sh "$script" counts row) > "$work/counts-row.out" 2>&1
  same "a dropped count and a vanished snapshot fail the row" 1 "$?"
  same "the dropped test is named" 1 "$(grep -c '^FAIL a: 5 assertions at '"$base"', 4 now$' "$work/counts-row.out")"
  same "the vanished test is named" 1 "$(grep -c '^FAIL b: no snapshot now, 3 assertions at '"$base"'$' "$work/counts-row.out")"
  same "a new test is no failure" 0 "$(grep -c 'FAIL c' "$work/counts-row.out")"
  # main moves ahead with a higher count: the base is the merge base, so a
  # branch behind main is not told it lost what main gained
  git_q -C "$d" checkout -q -b ahead "$base"
  printf 'ok   one\na: 9 passed, 0 failed\n' > "$d/test/a.rb.expected"
  git_q -C "$d" add -A
  git_q -C "$d" commit -q -m ahead
  git -C "$d" update-ref refs/remotes/origin/main "$(git -C "$d" rev-parse HEAD)"
  git_q -C "$d" checkout -q master 2> /dev/null || git_q -C "$d" checkout -q main
  git_q -C "$d" reset -q --hard "$base"
  printf 'ok   one\na: 6 passed, 0 failed\n' > "$d/test/a.rb.expected"
  git_q -C "$d" add -A
  git_q -C "$d" commit -q -m branch
  (cd "$d" && sh "$script" counts row) > "$work/counts-row.out" 2>&1
  same "a branch behind main is compared with the merge base, not with main" 0 "$?"
  # COUNTS_BASE names the base
  (cd "$d" && COUNTS_BASE=origin/main sh "$script" counts row) > "$work/counts-row.out" 2>&1
  same "COUNTS_BASE names the base" 1 "$?"
  same "a count lower than the named base is named" 1 "$(grep -c '^FAIL a: 9 assertions at origin/main, 6 now$' "$work/counts-row.out")"
  # no origin/main: nothing to compare, said, and the row passes
  git -C "$d" update-ref -d refs/remotes/origin/main
  (cd "$d" && sh "$script" counts row) > "$work/counts-row.out" 2>&1
  same "a tree with no origin/main passes" 0 "$?"
  same "and says so" 1 "$(grep -c '^counts: origin/main is no commit, nothing compared$' "$work/counts-row.out")"
}

# group_tools_gain: the fixture commits of tools/tools_test.sh, and of every
# tools test script a row runs, are never signed, whatever the user's git
# configuration says: a signer costs about 70 ms a commit and a test of a
# tool has no use for a signature. The configuration of the run here signs
# with a signer that logs each call and refuses; no call reaches it. The list
# holds every row of the start, and design.md records the seconds before and
# after.
group_tools_gain() {
  signer=$work/signer
  printf '#!/bin/sh\necho "$*" >> "%s"\nexit 1\n' "$work/signer.log" > "$signer"
  chmod +x "$signer"
  : > "$work/signer.log"
  printf '[commit]\n\tgpgsign = true\n[gpg]\n\tformat = ssh\n[gpg "ssh"]\n\tprogram = %s\n[user]\n\tsigningkey = %s\n' "$signer" "$work/key.pub" > "$work/gitconfig"
  env -u TOOLS_TEST_ONLY -u TOOLS_TEST_TIMES GIT_CONFIG_GLOBAL="$work/gitconfig" TOOLS_TEST_LIST=1 sh "$here/tools_test.sh" > "$work/list.out" 2>&1
  same "a list of the rows ends with status 0" 0 "$?"
  rows=$(sed -n 's/^\([0-9][0-9]*\) rows listed$/\1/p' "$work/list.out")
  same "the list holds at least the 1358 rows of the start" yes "$([ "${rows:-0}" -ge 1358 ] && echo yes || echo "no (${rows:-0})")"
  same "the list prints a line a row" "${rows:-0}" "$(grep -c "$(printf '\t')" "$work/list.out" | tr -d ' ')"
  same "a fixture commit never reaches the signer of the user's configuration" 0 "$(grep -c . "$work/signer.log" | tr -d ' ')"
  design=$(ls "$root"/openspec/changes/archive/????-??-??-make-test-workflow/design.md "$root"/openspec/changes/make-test-workflow/design.md 2> /dev/null | sed -n 1p)
  sec=$(sed -n '/^## Figures of the faster tools tests$/,/^## /p' "$design")
  [ -n "$sec" ] || { echo "fail: design.md has no section Figures of the faster tools tests"; fail=1; return; }
  for key in 'the list of the rows' 'a scoped run of job_pool_test' 'the filter group of tools_speed_test' 'the whole tools-test run'; do
    line=$(printf '%s\n' "$sec" | grep -e "^- $key: before [0-9.]* s, after [0-9.]* s")
    same "the section has the line: $key" 1 "$(printf '%s\n' "$line" | grep -c . | tr -d ' ')"
    before=$(printf '%s\n' "$line" | sed -n 's/.*before \([0-9.]*\) s.*/\1/p')
    after=$(printf '%s\n' "$line" | sed -n 's/.*after \([0-9.]*\) s.*/\1/p')
    same "$key is faster after" yes "$(awk -v b="${before:-0}" -v a="${after:-1}" 'BEGIN { print (a < b) ? "yes" : "no" }')"
    same "$key names the pin and the load of the run" 1 "$(printf '%s\n' "$line" | grep -e 'd6d4a5f0' | grep -c 'load' | tr -d ' ')"
  done
  same "the section says the rows kept" 1 "$(printf '%s\n' "$sec" | grep -c -e '^- rows: 1358 of the start, none lost')"
}

# gen_run ROOT LOG [ENV=VALUE...]: tools/generators_check.sh generators on the
# root ROOT with a make that writes the directory it runs in (the copy) to LOG
# and, with GEN_HOLD set to a file, waits at the target test-build while the
# file exists (it writes GEN_HOLD.started first); prints the status. The
# temporary directory is $work/gen-tmp.
gen_run() {
  cat > "$work/make" <<'STUB'
#!/bin/sh
[ -f "$GEN_LOG" ] || pwd > "$GEN_LOG"
if [ "$1" = test-build ] && [ -n "${GEN_HOLD:-}" ]; then
  : > "$GEN_HOLD.started"
  n=0
  while [ -f "$GEN_HOLD" ] && [ "$n" -lt 600 ]; do sleep 0.1; n=$((n + 1)); done
fi
exit 0
STUB
  chmod +x "$work/make"
  gr=$1
  gl=$2
  shift 2
  (cd "$gr" && env TMPDIR="$work/gen-tmp" GEN_LOG="$gl" MAKE="$work/make" PREFIX="$work/tc" CARAT_BIN=/nonexistent "$@" sh tools/generators_check.sh generators "$gr") > "$gl.out" 2>&1
  echo $?
}

# group_generators_gain: the copy of tools/generators_check.sh is made at a
# directory that names its root, the same one on every run, so the units of C
# that Spinel's compile cache keeps (their text holds the path of the source)
# are served on the next run; a run that finds the directory taken by another
# run of the same root (a lock holding a live process) makes its copy at a
# directory of its own, and a lock whose process is gone is taken over. The
# generators wire carat.rb, which every shard loads, so no shard is left
# uncompiled in the copy: the figures of design.md say that and the seconds of
# a rerun before and after.
group_generators_gain() {
  r=$work/gen-root
  rm -rf "$r"
  mkdir -p "$r" "$work/gen-tmp"
  (cd "$root" && tar -cf - --exclude=./.git --exclude=./tmp --exclude=./build .) | (cd "$r" && tar -xf -)
  same "a first run ends with status 0" 0 "$(gen_run "$r" "$work/g1.log")"
  same "a second run ends with status 0" 0 "$(gen_run "$r" "$work/g2.log")"
  same "two runs on one root copy the tree to the same directory" "$(cat "$work/g1.log")" "$(cat "$work/g2.log")"
  same "the directory is under the temporary directory" 1 "$(grep -c "^$work/gen-tmp/carat-generators" "$work/g1.log" | tr -d ' ')"
  same "the copy is removed at the end of a run" no "$([ -d "$(cat "$work/g1.log")" ] && echo yes || echo no)"
  same "no lock is left at the end of a run" 0 "$(find "$work/gen-tmp" -name '*lock*' | grep -c . | tr -d ' ')"
  ln -s "$r" "$work/gen-link"
  same "a run on another root ends with status 0" 0 "$(gen_run "$work/gen-link" "$work/g3.log")"
  same "another root copies to another directory" yes "$([ "$(cat "$work/g1.log")" != "$(cat "$work/g3.log")" ] && echo yes || echo no)"
  # a run while another run of the same root holds the directory
  : > "$work/hold"
  gen_run "$r" "$work/g4.log" GEN_HOLD="$work/hold" > "$work/g4.status" &
  holder=$!
  n=0
  while [ ! -f "$work/hold.started" ] && [ "$n" -lt 600 ]; do sleep 0.1; n=$((n + 1)); done
  same "a lock is held while the first run is in its copy" 1 "$(find "$work/gen-tmp" -name '*.lock' | grep -c . | tr -d ' ')"
  lock=$(find "$work/gen-tmp" -name '*.lock' | head -n 1)
  same "a second run while the first holds the directory ends with status 0" 0 "$(gen_run "$r" "$work/g5.log")"
  same "it copies to a directory of its own" yes "$([ "$(cat "$work/g4.log")" != "$(cat "$work/g5.log")" ] && echo yes || echo no)"
  rm -f "$work/hold"
  wait "$holder"
  same "the first run ends with status 0" 0 "$(cat "$work/g4.status")"
  same "the first run kept the directory of the earlier runs" "$(cat "$work/g1.log")" "$(cat "$work/g4.log")"
  # a lock whose process is gone is taken over
  sh -c 'exit 0' &
  dead=$!
  wait "$dead"
  mkdir "$lock"
  echo "$dead" > "$lock/pid"
  rm -f "$work/g6.log"
  same "a run on a lock of a process that is gone ends with status 0" 0 "$(gen_run "$r" "$work/g6.log")"
  same "it takes the directory over" "$(cat "$work/g1.log")" "$(cat "$work/g6.log")"
  same "and leaves no lock" 0 "$(find "$work/gen-tmp" -name '*lock*' | grep -c . | tr -d ' ')"
  design=$(ls "$root"/openspec/changes/archive/????-??-??-make-test-workflow/design.md "$root"/openspec/changes/make-test-workflow/design.md 2> /dev/null | sed -n 1p)
  sec=$(sed -n '/^## Figures of the faster generators check$/,/^## /p' "$design")
  [ -n "$sec" ] || { echo "fail: design.md has no section Figures of the faster generators check"; fail=1; return; }
  line=$(printf '%s\n' "$sec" | grep -e '^- make generators-check, a rerun: before [0-9.]* s, after [0-9.]* s')
  same "the section has the line of the rerun" 1 "$(printf '%s\n' "$line" | grep -c . | tr -d ' ')"
  before=$(printf '%s\n' "$line" | sed -n 's/.*before \([0-9.]*\) s.*/\1/p')
  after=$(printf '%s\n' "$line" | sed -n 's/.*after \([0-9.]*\) s.*/\1/p')
  same "the rerun is faster after" yes "$(awk -v b="${before:-0}" -v a="${after:-1}" 'BEGIN { print (a < b) ? "yes" : "no" }')"
  same "the line names the pin and the load of the run" 1 "$(printf '%s\n' "$line" | grep -e 'd6d4a5f0' | grep -c 'load' | tr -d ' ')"
  same "the section says the units the cache missed before and after" 1 "$(printf '%s\n' "$sec" | grep -c -e '^- units of C missed in the copy: before [0-9]* to [0-9]* a shard, after 0')"
  same "the section says why no shard is left uncompiled" 1 "$(printf '%s\n' "$sec" | grep -c -e '^- shards compiled in the copy: 4 of 4, the generators wire carat.rb')"
  same "the section says no step is lost" 1 "$(printf '%s\n' "$sec" | grep -c -e '^- steps kept: ')"
}

# group_harness_gain: tools/run_tests.sh starts the tests the slowest first,
# by the milliseconds the last runs recorded in times_history.tsv beside the
# outputs (a test it has no record of starts before them all: it may be the
# slowest), so the smoke test and lint no longer start last and hold the run
# at its end; the lines, the diffs, the summary, and times.tsv stay in the
# order of the arguments, the history keeps the tests a run did not run, and
# design.md records the seconds before and after.
group_harness_gain() {
  d=$work/harness-gain
  rm -rf "$d"
  mkdir -p "$d/test" "$d/bin"
  cat > "$d/bin/runner" <<'RUNNER'
#!/bin/sh
echo "$1" >> "$(dirname "$0")/started"
case $1 in slow) sleep 1 ;; esac
echo "$1 ran"
RUNNER
  chmod +x "$d/bin/runner"
  for n in a b c d slow; do
    : > "$d/test/$n.rb"
    echo "$n ran" > "$d/test/$n.rb.expected"
  done
  tab=$(printf '\t')
  # a history by hand: b slowest, then c, then a; d has no record; e is not run
  printf '5\ta\n900\tb\n30\tc\n77\te\n' > "$d/bin/times_history.tsv"
  (cd "$d" && RUN_TESTS_JOBS=1 sh "$here/run_tests.sh" bin/runner test/a.rb test/b.rb test/c.rb test/d.rb) > "$d/out" 2>&1
  same "the run passes" 0 "$?"
  same "a test with no record starts first, then the others by their milliseconds, the most first" "d b c a" "$(tr '\n' ' ' < "$d/bin/started" | sed 's/ $//')"
  same "the lines are printed in the order of the arguments" "ok   a.rb ok   b.rb ok   c.rb ok   d.rb 4/4 passed" "$(tr '\n' ' ' < "$d/out" | sed 's/ $//')"
  same "times.tsv holds the tests in the order of the arguments" "a b c d" "$(cut -f2 "$d/bin/times.tsv" | tr '\n' ' ' | sed 's/ $//')"
  same "the history holds a line for each test of the run and for the test it did not run" "a b c d e" "$(cut -f2 "$d/bin/times_history.tsv" | sort | tr '\n' ' ' | sed 's/ $//')"
  same "the history of a test of the run is the milliseconds of this run" "$(grep "${tab}b\$" "$d/bin/times.tsv" | cut -f1)" "$(grep "${tab}b\$" "$d/bin/times_history.tsv" | cut -f1)"
  same "the history keeps the milliseconds of the test the run did not run" 77 "$(grep "${tab}e\$" "$d/bin/times_history.tsv" | cut -f1)"
  # no history: the order of the arguments; the next run starts the slow test first
  rm -f "$d/bin/times_history.tsv" "$d/bin/started"
  (cd "$d" && RUN_TESTS_JOBS=1 sh "$here/run_tests.sh" bin/runner test/a.rb test/b.rb test/slow.rb) > /dev/null 2>&1
  same "with no history the tests start in the order of the arguments" "a b slow" "$(tr '\n' ' ' < "$d/bin/started" | sed 's/ $//')"
  rm -f "$d/bin/started"
  (cd "$d" && RUN_TESTS_JOBS=1 sh "$here/run_tests.sh" bin/runner test/a.rb test/b.rb test/slow.rb) > /dev/null 2>&1
  same "the slow test of the last run starts first" slow "$(sed -n 1p "$d/bin/started")"
  design=$(ls "$root"/openspec/changes/archive/????-??-??-make-test-workflow/design.md "$root"/openspec/changes/make-test-workflow/design.md 2> /dev/null | sed -n 1p)
  sec=$(sed -n '/^## Figures of the test run order$/,/^## /p' "$design")
  [ -n "$sec" ] || { echo "fail: design.md has no section Figures of the test run order"; fail=1; return; }
  line=$(printf '%s\n' "$sec" | grep -e '^- make test-run: before [0-9.]* s, after [0-9.]* s')
  same "the section has the line of make test-run" 1 "$(printf '%s\n' "$line" | grep -c . | tr -d ' ')"
  before=$(printf '%s\n' "$line" | sed -n 's/.*before \([0-9.]*\) s.*/\1/p')
  after=$(printf '%s\n' "$line" | sed -n 's/.*after \([0-9.]*\) s.*/\1/p')
  same "make test-run is faster after" yes "$(awk -v b="${before:-0}" -v a="${after:-1}" 'BEGIN { print (a < b) ? "yes" : "no" }')"
  same "the line names the pin and the load of the run" 1 "$(printf '%s\n' "$line" | grep -e 'd6d4a5f0' | grep -c 'load' | tr -d ' ')"
  same "the section says the repeated setup is not where the seconds go" 1 "$(printf '%s\n' "$sec" | grep -c -e '^- harness setup: ')"
  same "the section says no test, assertion, or snapshot is lost" 1 "$(printf '%s\n' "$sec" | grep -c -e '^- kept: ')"
}

# group_deferred_frame: docs/deferred.md holds the entry of the test that make
# test-one cannot compile alone in 1,200 s (test/adapters_frame_presenter.rb),
# whole (From, Source, Heading, Where, Accepted when, Entry) and with the
# figures of the design, for Spinel's side, which this project sends nothing
# to.
group_deferred_frame() {
  doc=$root/docs/deferred.md
  title='make test-one cannot compile adapters_frame_presenter alone in 1,200 s'
  same "docs/deferred.md has one section for the test" 1 "$(grep -c -x -e "## $title" "$doc" | tr -d ' ')"
  entry=$(awk -v t="## $title" '$0 == t { on = 1; next } /^## / { on = 0 } on' "$doc")
  for field in From Source Heading Where 'Accepted when' Entry; do
    same "the entry has its $field line" 1 "$(printf '%s\n' "$entry" | grep -c -e "^- $field: ")"
  done
  same "the Heading line is the title" 1 "$(printf '%s\n' "$entry" | grep -c -x -e "- Heading: $title")"
  for fig in 'd6d4a5f0' 'test/adapters_frame_presenter.rb' 'make test-one' '404 s of CPU' '1,200 s' '471 MB' 'sixth minute' 'twentieth' 'in 60 s' 'Spinel'; do
    same "the entry holds the figure: $fig" 1 "$([ "$(printf '%s\n' "$entry" | grep -c -F -e "$fig")" -ge 1 ] && echo 1 || echo 0)"
  done
  same "the entry says this project sends nothing to Spinel" 1 "$(printf '%s\n' "$entry" | grep -c -F -e 'sends nothing to Spinel')"
  same "the figures of the design are still there" 1 "$(grep -c -F -e 'no answer in 1,200 s' "$(ls "$root"/openspec/changes/archive/????-??-??-make-test-workflow/design.md "$root"/openspec/changes/make-test-workflow/design.md 2> /dev/null | sed -n 1p)" | tr -d ' ')"
}

# group_generators_owner: the stable directory of the generators copy is kept
# in a directory of its own, carat-generators-UID under the temporary
# directory, that the check uses only when it is a real directory owned by the
# user running it with mode 0700; a link, another mode, or another owner there
# sends the run to a fresh mktemp directory and touches nothing the planted
# path holds.
group_generators_owner() {
  r=$work/own-root
  rm -rf "$r"
  mkdir -p "$r"
  (cd "$root" && tar -cf - --exclude=./.git --exclude=./tmp --exclude=./build .) | (cd "$r" && tar -xf -)
  uid=$(id -u)
  # the ordinary run makes the directory with mode 700 and copies inside it
  t=$work/own-tmp
  mkdir -p "$t"
  same "an ordinary run ends with status 0" 0 "$(gen_run "$r" "$work/o1.log" TMPDIR="$t")"
  same "the directory of the user holds the copy" 1 "$(grep -c "^$t/carat-generators-$uid/" "$work/o1.log" | tr -d ' ')"
  same "the directory of the user has mode 700" 1 "$(find "$t/carat-generators-$uid" -maxdepth 0 -type d -perm 700 | grep -c . | tr -d ' ')"
  # a link at that path is not followed
  t=$work/own-tmp-link
  mkdir -p "$t" "$work/planted-link"
  : > "$work/planted-link/marker"
  ln -s "$work/planted-link" "$t/carat-generators-$uid"
  same "a run on a link at the directory ends with status 0" 0 "$(gen_run "$r" "$work/o2.log" TMPDIR="$t")"
  same "it copies to a directory of mktemp" 1 "$(grep -c "^$t/carat-generators[.]" "$work/o2.log" | tr -d ' ')"
  same "it leaves what the link points at as it was" marker "$(ls "$work/planted-link")"
  # a directory of another mode is not used
  t=$work/own-tmp-mode
  mkdir -p "$t"
  mkdir -m 777 "$t/carat-generators-$uid"
  : > "$t/carat-generators-$uid/marker"
  same "a run on a directory open to others ends with status 0" 0 "$(gen_run "$r" "$work/o3.log" TMPDIR="$t")"
  same "it copies to a directory of mktemp" 1 "$(grep -c "^$t/carat-generators[.]" "$work/o3.log" | tr -d ' ')"
  same "it leaves that directory as it was" marker "$(ls "$t/carat-generators-$uid")"
  # a directory of another user is not used (only where the test may change an owner)
  if [ "$uid" = 0 ]; then
    t=$work/own-tmp-user
    mkdir -p "$t"
    mkdir -m 700 "$t/carat-generators-$uid"
    : > "$t/carat-generators-$uid/marker"
    if chown 65534 "$t/carat-generators-$uid" 2> /dev/null; then
      same "a run on a directory of another user ends with status 0" 0 "$(gen_run "$r" "$work/o4.log" TMPDIR="$t")"
      same "it copies to a directory of mktemp" 1 "$(grep -c "^$t/carat-generators[.]" "$work/o4.log" | tr -d ' ')"
      same "it leaves that directory as it was" marker "$(ls "$t/carat-generators-$uid")"
    fi
  fi
}

# group_generators_takeover: a lock of a dead process is taken over only by
# the run that wins the claim LOCK.takeover.PID (one mkdir), after reading the
# pid again under the claim; a run that finds the claim made copies to a
# directory of its own and leaves the lock as it was, and a takeover leaves
# no claim.
group_generators_takeover() {
  r=$work/take-root
  rm -rf "$r"
  mkdir -p "$r" "$work/take-tmp"
  (cd "$root" && tar -cf - --exclude=./.git --exclude=./tmp --exclude=./build .) | (cd "$r" && tar -xf -)
  : > "$work/take-hold"
  gen_run "$r" "$work/t1.log" TMPDIR="$work/take-tmp" GEN_HOLD="$work/take-hold" > "$work/t1.status" &
  holder=$!
  n=0
  while [ ! -f "$work/take-hold.started" ] && [ "$n" -lt 600 ]; do sleep 0.1; n=$((n + 1)); done
  lock=$(find "$work/take-tmp" -name '*.lock' | head -n 1)
  rm -f "$work/take-hold"
  wait "$holder"
  same "the first run ends with status 0" 0 "$(cat "$work/t1.status")"
  [ -n "$lock" ] || { echo "fail: no lock was seen"; fail=1; return; }
  sh -c 'exit 0' &
  dead=$!
  wait "$dead"
  # another run is taking this lock over: its claim is made
  mkdir "$lock" "$lock.takeover.$dead"
  echo "$dead" > "$lock/pid"
  same "a run that finds the claim made ends with status 0" 0 "$(gen_run "$r" "$work/t2.log" TMPDIR="$work/take-tmp")"
  same "it copies to a directory of its own" yes "$([ "$(cat "$work/t2.log")" != "$(cat "$work/t1.log")" ] && echo yes || echo no)"
  same "it leaves the lock as it was" "$dead" "$(cat "$lock/pid")"
  same "it leaves the claim of the other run" yes "$([ -d "$lock.takeover.$dead" ] && echo yes || echo no)"
  rmdir "$lock.takeover.$dead"
  # no claim: the lock is taken over, and no claim is left
  rm -f "$work/t3.log"
  same "a run on a lock of a process that is gone ends with status 0" 0 "$(gen_run "$r" "$work/t3.log" TMPDIR="$work/take-tmp")"
  same "it takes the directory over" "$(cat "$work/t1.log")" "$(cat "$work/t3.log")"
  same "and leaves no lock and no claim" 0 "$(find "$work/take-tmp" -name '*lock*' | grep -c . | tr -d ' ')"
}

# group_gitconfig_zeros: a count with a leading zero (08, 09, 007) or one too
# long for the shell's arithmetic ends neither the run nor runs as text: the
# rows are listed with status 0, and a count of zeros alone is a count of 0.
group_gitconfig_zeros() {
  d=$work/gitconfig-zeros
  rm -rf "$d"
  mkdir -p "$d"
  for bad in 08 09 007 0 00 000000 99999999999999999999 123456; do
    (cd "$d" && env GIT_CONFIG_COUNT="$bad" TOOLS_TEST_LIST=1 sh "$here/tools_test.sh" > "$d/out" 2>&1)
    same "a count of $bad lists the rows" 0 "$?"
    same "a count of $bad prints no arithmetic error" 0 "$(grep -c -i 'illegal number' "$d/out" | tr -d ' ')"
  done
}

# group_generators_nopid: a lock with no pid file, which a run killed between
# making the lock and writing its pid leaves, is taken over once it is older
# than a minute, through the claim LOCK.takeover.none; a fresh one, or one
# whose claim another run made, is left as it was and the run copies to a
# directory of its own; a takeover leaves no lock and no claim.
group_generators_nopid() {
  r=$work/nopid-root
  rm -rf "$r"
  mkdir -p "$r" "$work/nopid-tmp"
  (cd "$root" && tar -cf - --exclude=./.git --exclude=./tmp --exclude=./build .) | (cd "$r" && tar -xf -)
  : > "$work/nopid-hold"
  gen_run "$r" "$work/n1.log" TMPDIR="$work/nopid-tmp" GEN_HOLD="$work/nopid-hold" > "$work/n1.status" &
  holder=$!
  n=0
  while [ ! -f "$work/nopid-hold.started" ] && [ "$n" -lt 600 ]; do sleep 0.1; n=$((n + 1)); done
  lock=$(find "$work/nopid-tmp" -name '*.lock' | head -n 1)
  rm -f "$work/nopid-hold"
  wait "$holder"
  same "the first run ends with status 0" 0 "$(cat "$work/n1.status")"
  [ -n "$lock" ] || { echo "fail: no lock was seen"; fail=1; return; }
  # a lock just made, its pid not written yet: left as it was
  mkdir "$lock"
  same "a run on a fresh lock with no pid ends with status 0" 0 "$(gen_run "$r" "$work/n2.log" TMPDIR="$work/nopid-tmp")"
  same "it copies to a directory of its own" yes "$([ "$(cat "$work/n2.log")" != "$(cat "$work/n1.log")" ] && echo yes || echo no)"
  same "it leaves the lock as it was" yes "$([ -d "$lock" ] && [ ! -e "$lock/pid" ] && echo yes || echo no)"
  # an old lock with no pid, another run holding the claim: left as it was
  touch -t 200001010000 "$lock"
  mkdir "$lock.takeover.none"
  rm -f "$work/n3.log"
  same "a run that finds the claim made ends with status 0" 0 "$(gen_run "$r" "$work/n3.log" TMPDIR="$work/nopid-tmp")"
  same "it copies to a directory of its own when the claim is made" yes "$([ "$(cat "$work/n3.log")" != "$(cat "$work/n1.log")" ] && echo yes || echo no)"
  same "it leaves the claim of the other run" yes "$([ -d "$lock.takeover.none" ] && echo yes || echo no)"
  rmdir "$lock.takeover.none"
  # an old lock with no pid, no claim: taken over, no lock and no claim left
  rm -f "$work/n4.log"
  same "a run on an old lock with no pid ends with status 0" 0 "$(gen_run "$r" "$work/n4.log" TMPDIR="$work/nopid-tmp")"
  same "it takes the directory over" "$(cat "$work/n1.log")" "$(cat "$work/n4.log")"
  same "and leaves no lock and no claim" 0 "$(find "$work/nopid-tmp" -name '*lock*' | grep -c . | tr -d ' ')"
}

# group_generators_staleclaim: a claim LOCK.takeover.PID (or .none) left by a
# run killed during a takeover, older than a minute, is removed by the next
# run, which then takes the dead lock over; a claim that is fresh is left as
# it was; a takeover leaves no lock and no claim.
group_generators_staleclaim() {
  r=$work/stale-root
  rm -rf "$r"
  mkdir -p "$r" "$work/stale-tmp"
  (cd "$root" && tar -cf - --exclude=./.git --exclude=./tmp --exclude=./build .) | (cd "$r" && tar -xf -)
  : > "$work/stale-hold"
  gen_run "$r" "$work/s1.log" TMPDIR="$work/stale-tmp" GEN_HOLD="$work/stale-hold" > "$work/s1.status" &
  holder=$!
  n=0
  while [ ! -f "$work/stale-hold.started" ] && [ "$n" -lt 600 ]; do sleep 0.1; n=$((n + 1)); done
  lock=$(find "$work/stale-tmp" -name '*.lock' | head -n 1)
  rm -f "$work/stale-hold"
  wait "$holder"
  same "the first run ends with status 0" 0 "$(cat "$work/s1.status")"
  [ -n "$lock" ] || { echo "fail: no lock was seen"; fail=1; return; }
  sh -c 'exit 0' &
  dead=$!
  wait "$dead"
  # a lock of a process that is gone, a claim just made: left as it was
  mkdir "$lock" "$lock.takeover.$dead"
  echo "$dead" > "$lock/pid"
  same "a run that finds a fresh claim ends with status 0" 0 "$(gen_run "$r" "$work/s2.log" TMPDIR="$work/stale-tmp")"
  same "it copies to a directory of its own" yes "$([ "$(cat "$work/s2.log")" != "$(cat "$work/s1.log")" ] && echo yes || echo no)"
  same "it leaves the fresh claim" yes "$([ -d "$lock.takeover.$dead" ] && echo yes || echo no)"
  # the same claim, older than a minute: removed, the lock taken over
  touch -t 200001010000 "$lock.takeover.$dead"
  rm -f "$work/s3.log"
  same "a run that finds an old claim ends with status 0" 0 "$(gen_run "$r" "$work/s3.log" TMPDIR="$work/stale-tmp")"
  same "it takes the directory over" "$(cat "$work/s1.log")" "$(cat "$work/s3.log")"
  same "and leaves no lock and no claim" 0 "$(find "$work/stale-tmp" -name '*lock*' | grep -c . | tr -d ' ')"
  # a lock with no pid, old, with an old claim .none: the same
  mkdir "$lock" "$lock.takeover.none"
  touch -t 200001010000 "$lock" "$lock.takeover.none"
  rm -f "$work/s4.log"
  same "a run that finds an old claim of a lock with no pid ends with status 0" 0 "$(gen_run "$r" "$work/s4.log" TMPDIR="$work/stale-tmp")"
  same "it takes that directory over" "$(cat "$work/s1.log")" "$(cat "$work/s4.log")"
  same "and leaves no lock and no claim for it" 0 "$(find "$work/stale-tmp" -name '*lock*' | grep -c . | tr -d ' ')"
}

# group_generators_reapclaim: an old claim of a killed takeover is removed
# only by the one run that wins the claim of the removal
# (LOCK.takeover.PID.reap), which checks the claim again under it, so two runs
# never both remove a claim and both take the lock over; a run that finds the
# claim of the removal made copies to a directory of its own and leaves both.
group_generators_reapclaim() {
  r=$work/reap-root
  rm -rf "$r"
  mkdir -p "$r" "$work/gen-tmp"
  (cd "$root" && tar -cf - --exclude=./.git --exclude=./tmp --exclude=./build .) | (cd "$r" && tar -xf -)
  : > "$work/reap-hold"
  gen_run "$r" "$work/r1.log" GEN_HOLD="$work/reap-hold" > "$work/r1.status" &
  holder=$!
  n=0
  while [ ! -f "$work/reap-hold.started" ] && [ "$n" -lt 600 ]; do sleep 0.1; n=$((n + 1)); done
  lock=$(find "$work/gen-tmp" -name '*.lock' | head -n 1)
  rm -f "$work/reap-hold"
  wait "$holder"
  same "the first run ends with status 0" 0 "$(cat "$work/r1.status")"
  [ -n "$lock" ] || { echo "fail: no lock was seen"; fail=1; return; }
  sh -c 'exit 0' &
  dead=$!
  wait "$dead"
  # an old claim and a claim of its removal just made (another run is
  # removing it): left as they were, the run copies to a directory of its own
  mkdir "$lock" "$lock.takeover.$dead" "$lock.takeover.$dead.reap"
  echo "$dead" > "$lock/pid"
  touch -t 200001010000 "$lock.takeover.$dead"
  same "a run that finds the claim of the removal ends with status 0" 0 "$(gen_run "$r" "$work/r2.log")"
  same "it copies to a directory of its own" yes "$([ "$(cat "$work/r2.log")" != "$(cat "$work/r1.log")" ] && echo yes || echo no)"
  same "it leaves the old claim" yes "$([ -d "$lock.takeover.$dead" ] && echo yes || echo no)"
  same "it leaves the claim of the removal" yes "$([ -d "$lock.takeover.$dead.reap" ] && echo yes || echo no)"
  same "it leaves the lock" yes "$([ -d "$lock" ] && echo yes || echo no)"
  # no claim of the removal: the old claim is removed, the lock taken over,
  # and nothing is left
  rmdir "$lock.takeover.$dead.reap"
  rm -f "$work/r3.log"
  same "a run that finds an old claim ends with status 0" 0 "$(gen_run "$r" "$work/r3.log")"
  same "it takes the directory over" "$(cat "$work/r1.log")" "$(cat "$work/r3.log")"
  same "and leaves no lock, no claim, and no claim of the removal" 0 "$(find "$work/gen-tmp" -name '*lock*' | grep -c . | tr -d ' ')"
  # a fresh claim of a dead lock is never removed, whatever the removal does
  mkdir "$lock" "$lock.takeover.$dead"
  echo "$dead" > "$lock/pid"
  same "a run that finds a fresh claim ends with status 0" 0 "$(gen_run "$r" "$work/r4.log")"
  same "it leaves the fresh claim" yes "$([ -d "$lock.takeover.$dead" ] && echo yes || echo no)"
  same "and makes no claim of the removal" no "$([ -e "$lock.takeover.$dead.reap" ] && echo yes || echo no)"
}

# group_generators_pidreuse: a lock older than an hour is dead whatever its
# pid, so a pid reused by another live process does not keep a lock for good;
# a lock with a live pid that is not that old is left as it was.
group_generators_pidreuse() {
  r=$work/reuse-root
  rm -rf "$r" "$work/gen-tmp"
  mkdir -p "$r" "$work/gen-tmp"
  (cd "$root" && tar -cf - --exclude=./.git --exclude=./tmp --exclude=./build .) | (cd "$r" && tar -xf -)
  : > "$work/reuse-hold"
  gen_run "$r" "$work/u1.log" GEN_HOLD="$work/reuse-hold" > "$work/u1.status" &
  holder=$!
  n=0
  while [ ! -f "$work/reuse-hold.started" ] && [ "$n" -lt 600 ]; do sleep 0.1; n=$((n + 1)); done
  lock=$(find "$work/gen-tmp" -name '*.lock' | head -n 1)
  rm -f "$work/reuse-hold"
  wait "$holder"
  same "the first run ends with status 0" 0 "$(cat "$work/u1.status")"
  [ -n "$lock" ] || { echo "fail: no lock was seen"; fail=1; return; }
  sleep 60 &
  live=$!
  # a live pid and a lock made a moment ago: the lock is live, left as it was
  mkdir "$lock"
  echo "$live" > "$lock/pid"
  same "a run that finds a live recent lock ends with status 0" 0 "$(gen_run "$r" "$work/u2.log")"
  same "it copies to a directory of its own" yes "$([ "$(cat "$work/u2.log")" != "$(cat "$work/u1.log")" ] && echo yes || echo no)"
  same "it leaves the lock" yes "$([ -d "$lock" ] && echo yes || echo no)"
  # the same live pid, the lock older than an hour: taken over
  touch -t 200001010000 "$lock"
  rm -f "$work/u3.log"
  same "a run that finds a live pid on an old lock ends with status 0" 0 "$(gen_run "$r" "$work/u3.log")"
  same "it takes the directory over" "$(cat "$work/u1.log")" "$(cat "$work/u3.log")"
  same "and leaves no lock and no claim" 0 "$(find "$work/gen-tmp" -name '*lock*' | grep -c . | tr -d ' ')"
  kill "$live" 2> /dev/null
  wait "$live" 2> /dev/null
}

# group_deferred_stamps: the entry of docs/deferred.md on content-keyed stamps
# says what the time key of make-test-workflow task 4 cannot see and that the
# entry stays open, and no longer waits on task 4; the design says the same.
group_deferred_stamps() {
  doc=$root/docs/deferred.md
  title='Content-keyed stamps for dev-build, test-build, and bench-budget (verify-speed)'
  entry=$(awk -v t="## $title" '$0 == t { on = 1; next } /^## / { on = 0 } on' "$doc")
  [ -n "$entry" ] || { echo "fail: docs/deferred.md has no entry $title"; fail=1; return; }
  same "the entry no longer waits on task 4" 0 "$(printf '%s\n' "$entry" | grep -c -F -e 'to be weighed after make-test-workflow')"
  for fig in 'modification times' 'load graph' 'cp -p' 'tar -p' 'older' 'stays open'; do
    same "the entry holds: $fig" 1 "$([ "$(printf '%s\n' "$entry" | grep -c -F -e "$fig")" -ge 1 ] && echo 1 || echo 0)"
  done
  design=$(ls "$root"/openspec/changes/archive/????-??-??-make-test-workflow/design.md "$root"/openspec/changes/make-test-workflow/design.md 2> /dev/null | sed -n 1p)
  same "design.md says the entry stays open" 1 "$([ "$(grep -c -F -e 'so the entry stays open' "$design")" -ge 1 ] && echo 1 || echo 0)"
}

# group_gitconfig_count: tools/tools_test.sh names its signing setting through
# GIT_CONFIG_COUNT, and a count that is text, not a number, is never run as a
# command (the run lists its rows, which runs none, so the test is quick); a
# count that is a number is kept.
group_gitconfig_count() {
  d=$work/gitconfig-count
  rm -rf "$d"
  mkdir -p "$d"
  for bad in "0; touch $d/ran" "\$(touch $d/ran)" "1 2" "-1" "x"; do
    rm -f "$d/ran"
    (cd "$d" && env GIT_CONFIG_COUNT="$bad" TOOLS_TEST_LIST=1 sh "$here/tools_test.sh" > "$d/out" 2>&1)
    same "a count of $bad lists the rows" 0 "$?"
    same "a count of $bad runs no text" no "$([ -e "$d/ran" ] && echo yes || echo no)"
  done
  (cd "$d" && env GIT_CONFIG_COUNT=2 GIT_CONFIG_KEY_0=a.b GIT_CONFIG_VALUE_0=c GIT_CONFIG_KEY_1=d.e GIT_CONFIG_VALUE_1=f TOOLS_TEST_LIST=1 sh "$here/tools_test.sh" > "$d/out" 2>&1)
  same "a count that is a number lists the rows" 0 "$?"
}

groups=${*:-counts-row tools-gain generators-gain harness-gain deferred-frame generators-owner generators-takeover deferred-stamps gitconfig-count generators-nopid gitconfig-zeros generators-staleclaim generators-reapclaim generators-pidreuse}
for g in $groups; do
  case $g in
    counts-row) group_counts_row ;;
    tools-gain) group_tools_gain ;;
    generators-gain) group_generators_gain ;;
    harness-gain) group_harness_gain ;;
    deferred-frame) group_deferred_frame ;;
    generators-owner) group_generators_owner ;;
    generators-takeover) group_generators_takeover ;;
    deferred-stamps) group_deferred_stamps ;;
    gitconfig-count) group_gitconfig_count ;;
    generators-nopid) group_generators_nopid ;;
    gitconfig-zeros) group_gitconfig_zeros ;;
    generators-staleclaim) group_generators_staleclaim ;;
    generators-reapclaim) group_generators_reapclaim ;;
    generators-pidreuse) group_generators_pidreuse ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   suite faster: $groups"; fi
exit "$fail"

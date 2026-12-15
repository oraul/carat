#!/bin/sh
# Tests the change tools-test-speed: the tools tests kept off the real build
# stamp, the scoped run of make tools-test (TOOLS_TEST_ONLY, the map of
# tools/tools_scope.sh, make tools-test-changed), the seconds of each case,
# and the figures the design records.
# Usage: sh tools/tools_speed_test.sh [GROUP...]   with no group, every group runs;
# groups: stamp filter
# Run from anywhere: it finds the repository from its own path.
set -u
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-tools-speed-test.XXXXXX")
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

# group_stamp: the stub of every test that runs make build in this
# repository keeps its stamp in its own stub directory, so a run of their
# build groups leaves build/build.stamp as it was: its bytes and its
# modification time. The test plants a stamp of its own first, puts the
# stamp it found back whatever the run did, and a run with no stamp found
# leaves none.
group_stamp() {
  stamp="$root/build/build.stamp"
  keep="$work/keep.stamp"
  had=no
  if [ -f "$stamp" ]; then
    had=yes
    cp -p "$stamp" "$keep"
  fi
  mkdir -p "$root/build"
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
  if [ "$had" = yes ]; then
    cp -p "$keep" "$stamp"
  else
    rm -f "$stamp"
  fi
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
  # 100 seconds, its process group ended (setsid), so a missing filter fails fast
  grp=
  command -v setsid > /dev/null 2>&1 && grp=setsid
  $grp env -u TOOLS_TEST_ONLY -u TOOLS_TEST_LIST -u TOOLS_TEST_TIMES "$@" sh "$here/tools_test.sh" > "$work/tt.out" 2>&1 &
  pid=$!
  n=0
  while kill -0 "$pid" 2> /dev/null && [ "$n" -lt 100 ]; do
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
  [ "$st" -eq 124 ] && { echo "fail: the run did not end in 100 s, so it ran rows of other groups"; return; }
  same "it runs the rows of that group and no other" "$want/$want passed" "$(printf '%s\n' "$out" | grep -E '^[0-9]+/[0-9]+ passed$')"
  matches "it prints which groups ran" '^scoped to: .*job_pool_test' "$out"
  tools_test TOOLS_TEST_ONLY=nope
  same "an unknown group is refused with exit 2" 2 "$st"
  matches "the refusal names the group" '^unknown group: nope$' "$out"
  tab=$(printf '\t')
  tools_test TOOLS_TEST_LIST=1 TOOLS_TEST_ONLY=job_pool_test
  same "a list scoped to a group holds its rows" "$want" "$(printf '%s\n' "$out" | grep -c "^job_pool_test$tab")"
  tools_test TOOLS_TEST_LIST=1 TOOLS_TEST_ONLY=bench_run
  bench=$(printf '%s\n' "$out" | grep -c "^bench_run$tab")
  same "a list scoped to a section holds its rows" yes "$([ "$bench" -gt 0 ] && echo yes || echo no)"
  tools_test TOOLS_TEST_LIST=1 TOOLS_TEST_ONLY="job_pool_test,bench_run"
  same "a list of two groups holds the rows of both" "$((want + bench))" "$(printf '%s\n' "$out" | grep -c "$tab")"
  tools_test TOOLS_TEST_LIST=1
  all=$(printf '%s\n' "$out" | grep -c "$tab")
  same "a list with no filter holds every row, as many as the start" yes "$([ "$all" -ge 1302 ] && echo yes || echo no)"
}

groups=${*:-stamp filter}
for g in $groups; do
  case $g in
    stamp) group_stamp ;;
    filter) group_filter ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   tools speed: $g"
done

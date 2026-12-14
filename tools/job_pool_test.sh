#!/bin/sh
# Tests tools/job_pool.sh, the pool of background jobs that tools/tools_test.sh
# runs its self-contained cases through, so make tools-test finishes within the
# ten minutes a verify may take: which commands fit the pool, that the jobs
# run side by side but never more than the limit, that each keeps its output
# and status, and that the results are read in the order the jobs started.
# Usage: sh tools/job_pool_test.sh [GROUP...]   with no group, every group runs;
# groups: fits order bounded status timed
# Run from anywhere: it finds the repository from its own path.
set -u
here=$(cd "$(dirname "$0")" && pwd)
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-job-pool-test.XXXXXX")
trap 'rm -rf "$work"' EXIT
. "$here/job_pool.sh"

# same NAME WANT GOT: report a difference between two texts.
same() {
  if [ "$2" != "$3" ]; then
    echo "fail: $1"
    printf 'wanted: %s\n' "$2"
    printf 'got:    %s\n' "$3"
    fail=1
  fi
}

# fits WANT ARG...: pool_fits answers WANT (yes or no) for the command ARG....
fits() {
  want=$1
  shift
  if pool_fits "$@"; then got=yes; else got=no; fi
  same "pool_fits $*" "$want" "$got"
}

# group_fits: a test script alone or with a group name, and a test script run
# from the root with sh -c, fit; a script given a path, more arguments, a
# script that is no test, the group that signals INT (a job in the
# background ignores INT, so its trap would never run), and any other
# command do not.
group_fits() {
  fits yes sh /x/a_test.sh
  fits yes sh /x/a_test.sh group
  fits yes sh -c 'cd "$1" && sh tools/a_test.sh group' _ /x/..
  fits no sh /x/a_test.sh /w/dir
  fits no sh /x/a_test.sh named /w/one /w/two
  fits no sh /x/gates.sh
  fits no sh -c 'cd "$1" && sh "$2" notes' _ /w /x/a_test.sh
  fits no sh -c 'cd "$1" && git status' _ /x/..
  fits no sh /x/tools_backlog_test.sh spinel-trap
  fits yes sh /x/tools_backlog_test.sh spinel-traps
  fits no git status
  fits no true
}

# group_order: five jobs that finish in the reverse order of their start are
# read in the order they started.
group_order() {
  pool_init "$work/order" 5
  i=1
  while [ "$i" -le 5 ]; do
    pool_start sh -c 'sleep "0.$((6 - $1))"; echo "job $1"' _ "$i"
    i=$((i + 1))
  done
  pool_wait
  got=""
  i=1
  while [ "$i" -le 5 ]; do
    got="$got$(pool_out "$i")|"
    i=$((i + 1))
  done
  same "the outputs come in the order of the starts" "job 1|job 2|job 3|job 4|job 5|" "$got"
}

# group_bounded: six jobs under a limit of three run side by side, never more
# than three at once. Each job counts the jobs that run while it does.
group_bounded() {
  pool_init "$work/bounded" 3
  mkdir "$work/running"
  i=1
  while [ "$i" -le 6 ]; do
    pool_start sh -c ': > "$2/$1"; sleep 0.5; ls "$2" | wc -l; rm "$2/$1"' _ "$i" "$work/running"
    i=$((i + 1))
  done
  pool_wait
  most=0
  i=1
  while [ "$i" -le 6 ]; do
    n=$(pool_out "$i")
    [ "$n" -gt "$most" ] && most=$n
    i=$((i + 1))
  done
  same "no more than three jobs run at once" 1 "$([ "$most" -le 3 ] && echo 1 || echo 0)"
  same "more than one job runs at once" 1 "$([ "$most" -ge 2 ] && echo 1 || echo 0)"
}

# group_status: a job keeps its status and its two streams, a job that cannot
# change into the home directory fails with status 1, and pool_home is where
# the jobs run.
group_status() {
  pool_init "$work/status" 2
  pool_start sh -c 'echo out; echo err >&2; exit 3'
  pool_start sh -c 'echo fine'
  pool_wait
  same "the status of a failing job" 3 "$(pool_status 1)"
  same "its output holds both streams" "out
err" "$(pool_out 1)"
  same "the status of a passing job" 0 "$(pool_status 2)"
  mkdir "$work/home"
  pool_init "$work/status2" 2
  pool_home=$work/home
  pool_start pwd
  pool_home=$work/missing
  pool_start pwd
  pool_wait
  same "a job runs in the pool home" "$work/home" "$(pool_out 1)"
  same "a job whose home is missing fails with 1" 1 "$(pool_status 2)"
  pool_home=
}

# group_timed: a probe of the pin test judged by a measured time (a group
# upstream-*) is never pooled, and pool_quiet waits for the running jobs before
# it, so the load of other compiles cannot move its ratio out of its band; any
# other command leaves the running jobs alone.
group_timed() {
  fits no sh /x/spinel_pin_test.sh upstream-reachable
  fits no sh -c 'cd "$1" && sh tools/spinel_pin_test.sh upstream-sga' _ /x/..
  fits yes sh /x/spinel_pin_test.sh pin
  fits yes sh -c 'cd "$1" && sh tools/spinel_pin_test.sh header' _ /x/..
  pool_init "$work/timed" 2
  pool_start sh -c 'sleep 0.5; echo late > "$1"' _ "$work/late"
  pool_quiet sh /x/a_test.sh
  same "a command that is no timed probe leaves a running job alone" no "$([ -f "$work/late" ] && echo yes || echo no)"
  pool_quiet sh -c 'cd "$1" && sh tools/spinel_pin_test.sh upstream-handed' _ /x/..
  same "a timed probe waits for the running job" yes "$([ -f "$work/late" ] && echo yes || echo no)"
  pool_wait
}

groups=${*:-fits order bounded status timed}
for g in $groups; do
  case $g in
    fits) group_fits ;;
    order) group_order ;;
    bounded) group_bounded ;;
    status) group_status ;;
    timed) group_timed ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   job pool: $g"
done

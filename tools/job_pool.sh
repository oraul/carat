#!/bin/sh
# A pool of background jobs, sourced by tools/tools_test.sh and
# tools/job_pool_test.sh: a slow suite starts its self-contained cases with
# pool_start, at most JOBS at once, and reads each one's output and status
# in the order it started once pool_wait has returned.

# pool_init DIR JOBS: keep the results in DIR (made if missing) and run at
# most JOBS jobs at once; pool_home, when set, is the directory the jobs run in.
pool_init() {
  pool_dir=$1
  pool_jobs=$2
  pool_n=0
  mkdir -p "$pool_dir"
}

# pool_finished: how many jobs have finished.
pool_finished() {
  find "$pool_dir" -name '*.status' | wc -l
}

# pool_fits COMMAND...: succeeds when COMMAND is self-contained, so it may run
# beside others: a test script of tools/ alone or with one group name, run by
# path or with sh -c from the root of the repository (its last argument ends
# with /..). A script given a path or more arguments reads what an earlier
# case wrote, so it runs in turn, and so does the group spinel-trap, which
# sends INT: a job in the background ignores INT, so a trap would never run.
# The groups of tools/tools_speed_test.sh that take, plant, or forge the real
# stamp lock (stamp, stamp-trap, stamp-lock, stamp-steal) run in turn too:
# side by side, stamp-lock and stamp-steal remove and forge the lock a sibling
# holds.
pool_fits() {
  if pool_timed "$@"; then
    return 1
  fi
  case "$#:${1:-}:${2:-}" in
    2:sh:*_test.sh) return 0 ;;
    3:sh:*_test.sh)
      case "$3" in
        */* | -* | spinel-trap) return 1 ;;
      esac
      case "$2:$3" in
        *tools_speed_test.sh:stamp | *tools_speed_test.sh:stamp-trap | *tools_speed_test.sh:stamp-lock | *tools_speed_test.sh:stamp-steal) return 1 ;;
      esac
      return 0 ;;
    5:sh:-c)
      case "$3:$5" in
        'cd "$1" && sh tools/'*_test.sh*:*/..) return 0 ;;
      esac ;;
  esac
  return 1
}

# pool_timed COMMAND...: succeeds when COMMAND is a probe of the pin test
# judged by a measured time (a group upstream-* of tools/spinel_pin_test.sh,
# run by path or with sh -c): the other compiles of a loaded machine move its
# ratio out of its band, so it never runs beside a job.
pool_timed() {
  case "$#:${1:-}" in
    3:sh)
      case "$2:$3" in
        */spinel_pin_test.sh:upstream-* | spinel_pin_test.sh:upstream-*) return 0 ;;
      esac ;;
    5:sh)
      case "$2:$3" in
        -c:*'sh tools/spinel_pin_test.sh upstream-'*) return 0 ;;
      esac ;;
  esac
  return 1
}

# pool_quiet COMMAND...: wait for the running jobs when COMMAND is a timed
# probe (pool_timed), so it runs alone; any other command leaves them be.
pool_quiet() {
  if pool_timed "$@"; then
    pool_wait
  fi
}

# pool_start COMMAND...: run COMMAND in the background, its output and status
# kept as job number pool_n, once fewer than pool_jobs jobs are running; with
# pool_times set, also the whole seconds it took (pool_secs N).
pool_start() {
  while [ $((pool_n - $(pool_finished))) -ge "$pool_jobs" ]; do
    sleep 0.1
  done
  pool_n=$((pool_n + 1))
  pool_id=$pool_n
  (
    [ -z "${pool_times:-}" ] || pool_t0=$(date +%s)
    if cd "${pool_home:-.}" 2> /dev/null; then
      "$@" > "$pool_dir/$pool_id.out" 2>&1 < /dev/null
      pool_got=$?
    else
      pool_got=1
    fi
    [ -z "${pool_times:-}" ] || echo $(($(date +%s) - pool_t0)) > "$pool_dir/$pool_id.secs"
    echo "$pool_got" > "$pool_dir/$pool_id.tmp"
    mv "$pool_dir/$pool_id.tmp" "$pool_dir/$pool_id.status"
  ) &
}

# pool_wait: return when every job has finished.
pool_wait() {
  wait
}

# pool_out N: the output of job N, standard error with it.
pool_out() {
  cat "$pool_dir/$1.out" 2> /dev/null
}

# pool_secs N: the whole seconds job N took, 0 when they were not kept.
pool_secs() {
  cat "$pool_dir/$1.secs" 2> /dev/null || echo 0
}

# pool_status N: the exit status of job N.
pool_status() {
  cat "$pool_dir/$1.status"
}

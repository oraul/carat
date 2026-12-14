#!/bin/sh
# A pool of background jobs, sourced. Stub: every job runs in the foreground.
pool_init() { pool_dir=$1; pool_jobs=$2; pool_n=0; mkdir -p "$pool_dir"; }
pool_fits() { return 1; }
pool_start() {
  pool_n=$((pool_n + 1))
  "$@" > "$pool_dir/$pool_n.out" 2>&1
  echo $? > "$pool_dir/$pool_n.status"
}
pool_wait() { :; }
pool_out() { cat "$pool_dir/$1.out"; }
pool_status() { cat "$pool_dir/$1.status"; }

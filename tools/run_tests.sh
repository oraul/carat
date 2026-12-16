#!/bin/sh
# The test step behind make test and make test-one: runs test programs from
# a compiled runner and compares each one's output with its committed
# snapshot, as spin test does.
#
#   tools/run_tests.sh RUNNER [test/NAME.rb ...]
#
# RUNNER is a program that takes a test name and runs that test: the
# dispatcher written by tools/shards.sh (build/test/run_all), which runs the
# test from the shard binary that holds it, or a single test compiled on its
# own, which ignores the name. With no test files, every
# test/*.rb is run. Each test runs in a process of its own; its standard
# output and standard error, merged, must equal test/NAME.rb.expected byte
# for byte, and it must exit 0. A test without a snapshot fails: nothing here
# ever compares against an interpreter. The outputs are kept next to the
# runner (build/test/) for inspection, or in RUN_TESTS_OUT when that names a
# directory (make test-one keeps its own under build/test-one, so a call of
# it never overwrites those of a run of the whole suite), with times.tsv, the
# milliseconds of each test of the run (the measurement of the change
# make-test-workflow: tools/test_timing.sh reads it), and times_history.tsv,
# the last milliseconds recorded of every test any run ran, by which the next
# run starts the slowest tests first.
#
# RUN_TESTS_JOBS (default 4) tests run at the same time, each in a process of
# its own; the lines, the diffs, the summary, and the exit status are printed
# in the order of the arguments once all have run, whatever order they ended
# in, so a run of many jobs prints what a run of one job prints.
set -u

if [ $# -eq 0 ]; then
  echo "usage: sh tools/run_tests.sh RUNNER [test/NAME.rb ...]" >&2
  exit 1
fi
runner=$1
shift
if [ ! -x "$runner" ]; then
  echo "run_tests: no runner at $runner; it did not compile" >&2
  exit 1
fi
if [ $# -eq 0 ]; then
  set -- test/*.rb
fi
out_dir=${RUN_TESTS_OUT:-$(dirname "$runner")}
mkdir -p "$out_dir"

jobs=${RUN_TESTS_JOBS:-4}
case $jobs in
  '' | *[!0-9]* | 0) echo "run_tests: RUN_TESTS_JOBS must be a positive number, got $jobs" >&2; exit 1 ;;
esac

# Run every test, $jobs at a time: each leaves its merged output in NAME.out
# and its exit status in NAME.status, and its milliseconds in NAME.ms.
for path in "$@"; do
  rm -f "$out_dir/$(basename "$path" .rb).status" "$out_dir/$(basename "$path" .rb).ms"
done
# Many tests make the shared directory build/test-files by checking that it
# is absent and then making it, which two tests at once can both do and one
# fails on: it is made here once, before the first test starts.
mkdir -p build/test-files
# The tests start the slowest first, by the milliseconds the last runs
# recorded in times_history.tsv (a test with no record starts before them
# all, it may be the slowest), so the longest tests do not start last and hold
# the run at its end; nothing else depends on the order they start in.
history=$out_dir/times_history.tsv
for path in "$@"; do
  basename "$path" .rb
done | awk -F '\t' -v h="$history" '
    BEGIN { while ((getline line < h) > 0) { split(line, a, "\t"); ms[a[2]] = a[1] + 0; known[a[2]] = 1 } }
    { if ($0 in known) print "1\t" ms[$0] "\t" NR "\t" $0; else print "0\t0\t" NR "\t" $0 }' |
  sort -t "$(printf '\t')" -k1,1n -k2,2nr -k3,3n | cut -f4 |
  xargs -n 1 -P "$jobs" sh -c 'now() { n=$(date +%s%N); case $n in *N) n=$(($(date +%s) * 1000000000)) ;; esac; echo $n; }; t=$(now); "$0" "$2" > "$1/$2.out" 2>&1; echo $? > "$1/$2.status"; echo $((($(now) - t) / 1000000)) > "$1/$2.ms"' "$runner" "$out_dir"

passed=0
failed=0
# times.tsv: the milliseconds and the name of each test of this run, apart by
# a tab, in the order of the arguments (tools/test_timing.sh reads it)
: > "$out_dir/times.tsv"
for path in "$@"; do
  name=$(basename "$path" .rb)
  printf '%s\t%s\n' "$(cat "$out_dir/$name.ms" 2>/dev/null || echo 0)" "$name" >> "$out_dir/times.tsv"
  expected="test/$name.rb.expected"
  actual="$out_dir/$name.out"
  status=$(cat "$out_dir/$name.status" 2>/dev/null || echo 1)
  if [ ! -f "$expected" ]; then
    echo "FAIL $name.rb: no snapshot $expected; write it with make snapshots and review it"
    failed=$((failed + 1))
  elif [ "$status" -ne 0 ] || ! cmp -s "$expected" "$actual"; then
    echo "FAIL $name.rb (exit $status)"
    diff -u "$expected" "$actual" | sed 's/^/  /'
    failed=$((failed + 1))
  else
    echo "ok   $name.rb"
    passed=$((passed + 1))
  fi
done
# the history: the milliseconds of this run, and what the earlier runs recorded
# of the tests this one did not run
{ cat "$out_dir/times.tsv"; cat "$history" 2> /dev/null; } | awk -F '\t' '!seen[$2]++' > "$history.new" && mv "$history.new" "$history"
echo "$passed/$((passed + failed)) passed"
test $failed -eq 0

#!/bin/sh
# Tests the measurement of the change make-test-workflow: the seconds of each
# test that tools/run_tests.sh records, make test-one's phase report, the
# report of tools/test_timing.sh (the seconds of each part, the slowest tests,
# the assertions of every test), make test-timing, and the figures the design
# records.
# Usage: sh tools/test_timing_test.sh [GROUP...]   with no group, every group runs;
# groups: run-times
# Run from anywhere: it finds the repository from its own path.
set -u

here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-test-timing-test.XXXXXX")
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

# group_run_times: tools/run_tests.sh records the milliseconds of each test in
# times.tsv beside the outputs, one line a test in the order the tests were
# given, the milliseconds and the name apart by a tab, and prints what it
# printed before.
group_run_times() {
  d=$work/run-times
  rm -rf "$d"
  mkdir -p "$d/test" "$d/bin"
  cat > "$d/bin/runner" <<'RUNNER'
#!/bin/sh
case $1 in slow) sleep 1 ;; esac
echo "$1 ran"
case $1 in bad) exit 1 ;; esac
RUNNER
  chmod +x "$d/bin/runner"
  for n in slow fast bad; do
    : > "$d/test/$n.rb"
    echo "$n ran" > "$d/test/$n.rb.expected"
  done
  (cd "$d" && RUN_TESTS_JOBS=2 sh "$here/run_tests.sh" bin/runner test/slow.rb test/fast.rb test/bad.rb) > "$d/out" 2>&1
  same "the run still fails on the failing test" 1 "$(grep -c '^FAIL bad.rb (exit 1)$' "$d/out")"
  same "the run still prints the ok line of the slow test" 1 "$(grep -c '^ok   slow.rb$' "$d/out")"
  if [ ! -f "$d/bin/times.tsv" ]; then
    echo "fail: tools/run_tests.sh wrote no times.tsv beside the runner"
    fail=1
    return
  fi
  same "times.tsv holds one line a test, in the order given" "slow
fast
bad" "$(cut -f2 "$d/bin/times.tsv")"
  slow=$(sed -n 1p "$d/bin/times.tsv" | cut -f1)
  fast=$(sed -n 2p "$d/bin/times.tsv" | cut -f1)
  case $slow in
    '' | *[!0-9]*) echo "fail: the milliseconds of the slow test are not a number: $slow"; fail=1; slow=0 ;;
  esac
  case $fast in
    '' | *[!0-9]*) echo "fail: the milliseconds of the fast test are not a number: $fast"; fail=1; fast=99999 ;;
  esac
  same "the slow test took a second or more" yes "$([ "$slow" -ge 900 ] && echo yes || echo "no ($slow ms)")"
  same "the fast test took under a second" yes "$([ "$fast" -lt 900 ] && echo yes || echo "no ($fast ms)")"
  # a second run of one test rewrites the file: it holds that test alone
  (cd "$d" && sh "$here/run_tests.sh" bin/runner test/fast.rb) > /dev/null 2>&1
  same "a later run holds only the tests it ran" "fast" "$(cut -f2 "$d/bin/times.tsv")"
}

groups=${*:-run-times}
for g in $groups; do
  case $g in
    run-times) group_run_times ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   test timing: $groups"; fi
exit "$fail"

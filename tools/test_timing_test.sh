#!/bin/sh
# Tests the measurement of the change make-test-workflow: the seconds of each
# test that tools/run_tests.sh records, make test-one's phase report, the
# report of tools/test_timing.sh (the seconds of each part, the slowest tests,
# the assertions of every test), make test-timing, and the figures the design
# records.
# Usage: sh tools/test_timing_test.sh [GROUP...]   with no group, every group runs;
# groups: run-times one-report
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

# stub_repo DIR: a copy of the Makefile with the repository's tools/ beside a
# one-test project (test/one.rb and an empty snapshot) and a stub toolchain
# under DIR/tc/bin, which prints the phase report SP_TIMING asks for: a
# frontend of 10 ms, an analysis of 2500 ms, C generation of 3000 ms, and a C
# compile of 800 ms that served 11 of 13 units and missed 2; the compile
# writes its -o file, an empty script, and logs its call to DIR/calls.
stub_repo() {
  d=$1
  rm -rf "$d"
  mkdir -p "$d/test" "$d/tc/bin"
  cp "$root/Makefile" "$d/Makefile"
  ln -s "$root/tools" "$d/tools"
  : > "$d/test/one.rb"
  : > "$d/test/one.rb.expected"
  cat > "$d/tc/bin/spinel" <<'STUB'
#!/bin/sh
out=
for a in "$@"; do
  [ "$prev" = -o ] && out=$a
  prev=$a
done
echo "$*" >> "${STUB_DIR:?}/calls"
[ -n "$out" ] && { printf '#!/bin/sh\n' > "$out"; chmod +x "$out"; }
if [ -n "${SP_TIMING:-}" ]; then
  printf 'spinel-timing: phase=frontend ms=10.0\nspinel-timing: phase=analysis ms=2500.0\nspinel-timing: phase=codegen_program ms=3000.0\nspinel-timing: phase=cc_compile ms=800.0 units=13 miss=2 jobs=4\n' >&2
fi
exit 0
STUB
  cat > "$d/tc/bin/spin" <<'STUB'
#!/bin/sh
[ "$1" = flags ] && echo "--strict-require"
exit 0
STUB
  chmod +x "$d/tc/bin/spinel" "$d/tc/bin/spin"
  : > "$d/calls"
}

# stub_run DIR TARGET [VAR=VALUE...]: make TARGET in the stub repository.
stub_run() {
  d=$1
  shift
  env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL STUB_DIR="$d" make -s --no-print-directory -C "$d" PREFIX="$d/tc" "$@"
}

# group_one_report: make test-one keeps the phase report of its compile
# beside the binary (build/test-one/NAME.timing) and prints the summary line
# make dev-build prints: the analysis, the C compile, the units it served
# from the cache and the units it missed.
group_one_report() {
  d=$work/one-report
  stub_repo "$d"
  stub_run "$d" test-one T=test/one.rb > "$d/out" 2>&1
  same "make test-one passes on the stub toolchain" 0 "$?"
  same "make test-one prints the unit summary" "analysis ms=2500.0, C compile ms=800.0 units=13 miss=2 jobs=4" "$(grep '^analysis ' "$d/out")"
  report=$d/build/test-one/one.timing
  if [ ! -f "$report" ]; then
    echo "fail: make test-one kept no phase report at build/test-one/one.timing"
    fail=1
    return
  fi
  same "the report holds the phase of the analysis" 1 "$(grep -c '^spinel-timing: phase=analysis ms=2500.0$' "$report")"
  same "the report holds the units the cache missed" 1 "$(grep -c 'phase=cc_compile ms=800.0 units=13 miss=2 jobs=4$' "$report")"
}

groups=${*:-run-times one-report}
for g in $groups; do
  case $g in
    run-times) group_run_times ;;
    one-report) group_one_report ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   test timing: $groups"; fi
exit "$fail"

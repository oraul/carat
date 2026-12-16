#!/bin/sh
# Tests the measurement of the change make-test-workflow: the seconds of each
# test that tools/run_tests.sh records, make test-one's phase report, the
# report of tools/test_timing.sh (the seconds of each part, the slowest tests,
# the assertions of every test), make test-timing, and the figures the design
# records.
# Usage: sh tools/test_timing_test.sh [GROUP...]   with no group, every group runs;
# groups: run-times one-report report slowest target counts design
# Run from anywhere: it finds the repository from its own path.
set -u
# A stub toolchain's slots are no measure of the editor's: its compiles of the
# real roots are held by no row of tools/escape_budget.txt.
export ESCAPE_BUDGET=/dev/null
export CARAT_TOOLS_TEST=1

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

# report_files DIR: a test directory and a test-one directory of fixed
# records: two shards (the second the slower), the seconds of three tests, two
# parts, and one test-one report.
report_files() {
  mkdir -p "$1/test" "$1/one"
  cat > "$1/test/run_all_1.timing" <<'REPORT'
spinel-timing: phase=frontend ms=300.0
spinel-timing: phase=analysis ms=38100.0
spinel-timing: phase=codegen_program ms=42000.0
spinel-timing: phase=cc_compile ms=20240.0 units=40 miss=30 jobs=4
REPORT
  cat > "$1/test/run_all_2.timing" <<'REPORT'
spinel-timing: phase=frontend ms=310.0
spinel-timing: phase=analysis ms=43560.0
spinel-timing: phase=codegen_program ms=47000.0
spinel-timing: phase=cc_compile ms=0.0 units=44 miss=0 jobs=4
REPORT
  printf '1500\tdomain_buffer\n250\tdomain_cell\n4300\teditor_motions\n' > "$1/test/times.tsv"
  printf 'test-build\t100.6\ntest-run\t27.2\n' > "$1/test/parts.tsv"
  cat > "$1/one/domain_buffer.timing" <<'REPORT'
spinel-timing: phase=frontend ms=54.8
spinel-timing: phase=analysis ms=3763.4
spinel-timing: phase=codegen_program ms=3950.6
spinel-timing: phase=cc_compile ms=0.0 units=13 miss=0 jobs=4
REPORT
}

# group_report: tools/test_timing.sh report prints the seconds of each part
# from fixed records, each figure to a tenth of a second.
group_report() {
  script=$here/test_timing.sh
  [ -f "$script" ] || { echo "fail: tools/test_timing.sh does not exist"; fail=1; return; }
  d=$work/report
  rm -rf "$d"
  report_files "$d"
  got=$(sh "$script" report "$d/test" "$d/one" 2>&1)
  same "the report" "compile shard 1: frontend 0.3 s, analysis 38.1 s, C generation 3.9 s, C compile 20.2 s, units 40 (served 10, missed 30)
compile shard 2: frontend 0.3 s, analysis 43.6 s, C generation 3.4 s, C compile 0.0 s, units 44 (served 44, missed 0)
compile: slowest shard 2, analysis 43.6 s
run: 3 tests, sum 6.1 s, longest 4.3 s (editor_motions)
part test-build: 100.6 s
part test-run: 27.2 s
one domain_buffer: frontend 0.1 s, analysis 3.8 s, C generation 0.2 s, C compile 0.0 s, units 13 (served 13, missed 0)" "$got"
  sh "$script" nonsense > /dev/null 2>&1
  same "an unknown command is refused with status 2" 2 "$?"
  # a directory without records prints nothing and passes
  mkdir -p "$d/empty"
  same "an empty directory prints nothing" "" "$(sh "$script" report "$d/empty" "$d/empty" 2>&1)"
}

# group_slowest: tools/test_timing.sh slowest ranks the tests to run by the
# seconds times.tsv holds and the tests to compile by what each loads, files
# and lines, which Spinel's load graph names (its analysis follows what a test
# loads), the most first, the first N only.
group_slowest() {
  script=$here/test_timing.sh
  [ -f "$script" ] || { echo "fail: tools/test_timing.sh does not exist"; fail=1; return; }
  d=$work/slowest
  rm -rf "$d"
  mkdir -p "$d/bin" "$d/lib" "$d/test"
  printf '1500\talpha\n250\tbeta\n4300\tgamma\n1500\tdelta\n' > "$d/times.tsv"
  same "the slowest tests to run, the most first, a tie by name" "4.3 s  gamma
1.5 s  alpha
1.5 s  delta" "$(sh "$script" slowest run 3 "$d/times.tsv" 2>&1)"
  same "N larger than the tests lists them all" 4 "$(sh "$script" slowest run 9 "$d/times.tsv" 2>&1 | wc -l | tr -d ' ')"
  # the files a test loads: lib/x.rb 3 lines, lib/y.rb 10 lines
  printf 'a\nb\nc\n' > "$d/lib/x.rb"
  printf '1\n2\n3\n4\n5\n6\n7\n8\n9\n10\n' > "$d/lib/y.rb"
  : > "$d/test/one.rb"
  : > "$d/test/two.rb"
  printf 'load graph: 2 files, 1 sites\nfile 0 %s/test/one.rb\nfile 1 %s/lib/x.rb\nsite 0:1 require_relative "x" -> 1\n' "$d" "$d" > "$d/bin/one.graph"
  printf 'load graph: 3 files, 2 sites\nfile 0 %s/test/two.rb\nfile 1 %s/lib/x.rb\nfile 2 %s/lib/y.rb\nsite 0:1 require_relative "x" -> 1\n' "$d" "$d" "$d" > "$d/bin/two.graph"
  cat > "$d/bin/spinel" <<'STUB'
#!/bin/sh
root=
for a in "$@"; do
  case $a in *.rb) root=$a ;; esac
done
n=${root##*/}
cat "${STUB_GRAPHS:?}/${n%.rb}.graph"
STUB
  cat > "$d/bin/spin" <<'STUB'
#!/bin/sh
[ "$1" = flags ] && echo "--strict-require"
exit 0
STUB
  chmod +x "$d/bin/spinel" "$d/bin/spin"
  same "the slowest tests to compile: the most lines loaded first" "3 files, 13 lines  two
2 files, 3 lines  one" "$(cd "$d" && PATH="$d/bin:$PATH" STUB_GRAPHS="$d/bin" sh "$script" slowest compile 2 test/one.rb test/two.rb 2>&1)"
  same "the first of the ranking is the heaviest" "3 files, 13 lines  two" "$(cd "$d" && PATH="$d/bin:$PATH" STUB_GRAPHS="$d/bin" sh "$script" slowest compile 1 test/one.rb test/two.rb 2>&1)"
}

# group_target: make test-timing runs each part of PARTS as a make target,
# times it, keeps going when one fails, and prints the report of
# tools/test_timing.sh with a line a part; its exit status is that of the
# worst part. tools/test_timing.sh part NAME COMMAND... runs the command and
# adds NAME and its seconds to build/test/parts.tsv.
group_target() {
  d=$work/target
  stub_repo "$d"
  cat >> "$d/Makefile" <<'EXTRA'
part-fast:
	@true
part-slow:
	@sleep 1
part-bad:
	@false
EXTRA
  stub_run "$d" test-timing PARTS="part-fast part-slow" > "$d/out" 2>&1
  same "make test-timing passes when every part passes" 0 "$?"
  same "the report names the fast part" 1 "$(grep -c '^part part-fast: 0\.[0-9] s$' "$d/out")"
  same "the report names the slow part" 1 "$(grep -c '^part part-slow: [1-9]\.[0-9] s$' "$d/out")"
  same "parts.tsv holds the parts in the order they ran" "part-fast
part-slow" "$(cut -f1 "$d/build/test/parts.tsv" 2> /dev/null)"
  stub_run "$d" test-timing PARTS="part-bad part-fast" > "$d/out" 2>&1
  same "make test-timing fails when a part fails" 2 "$?"
  same "a part after the failed one still runs and is reported" 1 "$(grep -c '^part part-fast: ' "$d/out")"
  same "the failed part is reported too" 1 "$(grep -c '^part part-bad: ' "$d/out")"
  same "a run starts a new parts.tsv" "part-bad
part-fast" "$(cut -f1 "$d/build/test/parts.tsv" 2> /dev/null)"
  (cd "$d" && sh "$here/test_timing.sh" part part-one true) > /dev/null 2>&1
  same "part adds its line to parts.tsv" "part-bad
part-fast
part-one" "$(cut -f1 "$d/build/test/parts.tsv" 2> /dev/null)"
}

# group_counts: tools/test_timing.sh counts prints the assertions of every
# test, the number its snapshot's last line says, and counts check BASE fails
# a test whose count dropped against the snapshot at BASE or whose snapshot
# vanished, and passes with a notice when BASE is no commit.
group_counts() {
  script=$here/test_timing.sh
  [ -f "$script" ] || { echo "fail: tools/test_timing.sh does not exist"; fail=1; return; }
  d=$work/counts
  rm -rf "$d"
  mkdir -p "$d/test"
  git -C "$d" init -q
  printf 'ok   one\na: 5 passed, 0 failed\n' > "$d/test/a.rb.expected"
  printf 'ok   one\nb: 3 passed, 0 failed\n' > "$d/test/b.rb.expected"
  : > "$d/test/a.rb"
  : > "$d/test/b.rb"
  git -C "$d" add -A
  git -C "$d" -c user.name=probe -c user.email=probe -c commit.gpgsign=false -c core.hooksPath=/dev/null commit -q -m base
  same "counts prints a line a test and the total" "a 5
b 3
total: 8 assertions in 2 tests" "$(cd "$d" && sh "$script" counts 2>&1)"
  (cd "$d" && sh "$script" counts check HEAD) > "$d/out" 2>&1
  same "an unchanged tree loses nothing" 0 "$?"
  same "the clean line" "counts: 2 tests, 8 assertions, none lost against HEAD" "$(cat "$d/out")"
  # a dropped count, a vanished test, and a new test
  printf 'ok   one\na: 4 passed, 0 failed\n' > "$d/test/a.rb.expected"
  rm "$d/test/b.rb.expected"
  printf 'c: 2 passed, 0 failed\n' > "$d/test/c.rb.expected"
  (cd "$d" && sh "$script" counts check HEAD) > "$d/out" 2>&1
  same "a drop and a vanished test fail" 1 "$?"
  same "the dropped test is named" 1 "$(grep -c '^FAIL a: 5 assertions at HEAD, 4 now$' "$d/out")"
  same "the vanished test is named" 1 "$(grep -c '^FAIL b: no snapshot now, 3 assertions at HEAD$' "$d/out")"
  same "a new test is no failure" 0 "$(grep -c 'FAIL c' "$d/out")"
  (cd "$d" && sh "$script" counts check no-such-commit) > "$d/out" 2>&1
  same "a BASE that is no commit passes" 0 "$?"
  same "and says so" 1 "$(grep -c '^counts: no-such-commit is no commit, nothing compared$' "$d/out")"
}

# group_design: openspec/changes/make-test-workflow/design.md records, in its
# section Figures at the start, the figures of the pin the delivery started
# from (the pin, the seconds of make test-one, of the runner's compile, of the
# tests, of the generators check, and of the tools tests, the slowest tests to
# run and to compile, the assertions of the suite, the setups the tests
# repeat), and, in Candidate gains, each gain for the contributor's inner loop
# and for CI with its measured seconds.
group_design() {
  design=$(ls "$root"/openspec/changes/archive/????-??-??-make-test-workflow/design.md "$root"/openspec/changes/make-test-workflow/design.md 2> /dev/null | sed -n 1p)
  [ -f "$design" ] || { echo "fail: the change has no design.md"; fail=1; return; }
  figures=$(sed -n '/^## Figures at the start$/,/^## /p' "$design")
  gains=$(sed -n '/^## Candidate gains$/,/^## /p' "$design")
  [ -n "$figures" ] || { echo "fail: design.md has no section Figures at the start"; fail=1; return; }
  [ -n "$gains" ] || { echo "fail: design.md has no section Candidate gains"; fail=1; return; }
  for key in 'pin: Spinel d6d4a5f0' 'make test-one' 'make test-build' 'make test-run' 'make generators-check' 'make tools-test' \
    'slowest to run' 'slowest to compile' 'assertions: 13,344 in 417 tests' 'repeated setup'; do
    same "Figures at the start holds a line for: $key" yes "$([ "$(printf '%s\n' "$figures" | grep -c -e "^- .*$key")" -ge 1 ] && echo yes || echo no)"
  done
  same "every figure line of a part names its seconds" 0 "$(printf '%s\n' "$figures" | grep -e '^- make ' | grep -v -c ' [0-9][0-9.]* s' | tr -d ' ')"
  n=$(printf '%s\n' "$gains" | grep -c '^- gain: ')
  same "Candidate gains lists at least five gains" yes "$([ "$n" -ge 5 ] && echo yes || echo "no ($n)")"
  same "each gain says whether it is for the inner loop or for CI" 0 "$(printf '%s\n' "$gains" | grep '^- gain: ' | grep -v -c -e 'inner loop' -e 'CI' | tr -d ' ')"
  same "each gain says its seconds" 0 "$(printf '%s\n' "$gains" | grep '^- gain: ' | grep -v -c ' [0-9][0-9.]* s' | tr -d ' ')"
}

groups=${*:-run-times one-report report slowest target counts design}
for g in $groups; do
  case $g in
    run-times) group_run_times ;;
    one-report) group_one_report ;;
    report) group_report ;;
    slowest) group_slowest ;;
    target) group_target ;;
    counts) group_counts ;;
    design) group_design ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   test timing: $groups"; fi
exit "$fail"

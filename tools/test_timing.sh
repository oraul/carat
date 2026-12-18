#!/bin/sh
# The measurement of the test suite and the inner loop (the change
# make-test-workflow): the seconds of each part, read from the records the
# builds and the runner already write, so a figure is the one the run
# measured and never a guess.
#
# Usage:
#   tools/test_timing.sh report [TEST_DIR [ONE_DIR]]
#       print, from the files under TEST_DIR (default build/test) and ONE_DIR
#       (default build/test-one):
#         compile SHARD: ...   one line a run_all_K.timing, the phase report of
#                              a shard of the runner (make test-build)
#         compile: slowest shard K, ...   the shard the wall time waits for
#         run: N tests, ...    the total, the longest test (times.tsv, which
#                              tools/run_tests.sh writes)
#         part NAME: S s       one line a line of parts.tsv, the seconds of a
#                              part (make test-timing)
#         one NAME: ...        one line a NAME.timing under ONE_DIR (make
#                              test-one)
#   tools/test_timing.sh part NAME COMMAND...
#       run COMMAND, add the line "NAME, a tab, the seconds" to PARTS_FILE
#       (default build/test/parts.tsv), and exit with COMMAND's status (make
#       test-timing runs each of its parts so)
#   tools/test_timing.sh counts
#       one line "NAME N" for each test/NAME.rb.expected, N the assertions
#       its last line says ("NAME: N passed, F failed"), then "total: T
#       assertions in K tests"
#   tools/test_timing.sh counts check BASE
#       fail, one "FAIL" line each, a test whose count is lower than in the
#       snapshot at the commit BASE and a test whose snapshot is gone; a new
#       test is no failure; a BASE that is no commit is said and passes (a
#       shallow checkout has none)
#   tools/test_timing.sh counts row
#       counts check against the base of the branch: COUNTS_BASE when set,
#       else the merge base of HEAD and origin/main (origin/main itself when
#       there is none, which a shallow checkout lacks, and which is then no
#       commit and passes with a notice); the row of tools/tools_test.sh that
#       fails when the assertions of a test dropped against the record
#   tools/test_timing.sh slowest run [N [TIMES]]
#       the N (default 10) slowest tests to run, the most first, a tie by
#       name, one line "SECONDS s  NAME", from TIMES (default
#       build/test/times.tsv)
#   tools/test_timing.sh slowest compile [N [TEST.rb...]]
#       the N (default 10) tests that load the most, the most lines first,
#       one line "F files, L lines  NAME", from Spinel's load graph of each
#       test (default every test/*.rb): the analysis of a test follows what
#       it loads, so this ranks what a compile costs without compiling; the
#       seconds of a compile are those of make test-one (the one lines of
#       report)
#       A compile line reads: frontend, analysis, C generation (the
#       codegen_program phase less the analysis it holds), C compile, and the
#       units of C, those the cache served and those it missed.
set -u

here=$(cd "$(dirname "$0")" && pwd)

usage() {
  sed -n '/^# Usage:/,/^set -u/p' "$0" | sed '$d; s/^# \{0,1\}//' >&2
  exit 2
}

# phases LABEL FILE: one line from the phase report FILE.
phases() {
  awk -v label="$1" '
    /^spinel-timing: phase=/ {
      name = $2
      sub(/^phase=/, "", name)
      for (i = 3; i <= NF; i++) {
        if ($i ~ /^ms=/) ms[name] = substr($i, 4) + 0
        if ($i ~ /^units=/) units = substr($i, 7) + 0
        if ($i ~ /^miss=/) miss = substr($i, 6) + 0
      }
      seen[name] = 1
    }
    function sec(n) { return seen[n] ? sprintf("%.1f", ms[n] / 1000 + 0.000001) : "?" }
    END {
      gen = "?"
      if (seen["codegen_program"] && seen["analysis"]) {
        g = ms["codegen_program"] - ms["analysis"]
        gen = sprintf("%.1f", (g < 0 ? 0 : g) / 1000 + 0.000001)
      }
      cache = "units ?"
      if (units != "") cache = sprintf("units %d (served %d, missed %d)", units, units - miss, miss)
      printf "%s: frontend %s s, analysis %s s, C generation %s s, C compile %s s, %s\n", label, sec("frontend"), sec("analysis"), gen, sec("cc_compile"), cache
    }' "$2"
}

report() {
  dir=${1:-build/test}
  one=${2:-build/test-one}
  for f in $(ls "$dir"/run_all_*.timing 2> /dev/null | sort -t_ -k3 -n); do
    k=${f##*run_all_}
    k=${k%.timing}
    phases "compile shard $k" "$f"
  done
  slow=$(for f in "$dir"/run_all_*.timing; do
    [ -f "$f" ] || continue
    k=${f##*run_all_}
    awk -v k="${k%.timing}" '/^spinel-timing: phase=analysis / { for (i = 3; i <= NF; i++) if ($i ~ /^ms=/) print substr($i, 4), k }' "$f"
  done | sort -n -r | head -n 1)
  if [ -n "$slow" ]; then
    awk -v s="$slow" 'BEGIN { split(s, a, " "); printf "compile: slowest shard %s, analysis %.1f s\n", a[2], a[1] / 1000 + 0.000001 }'
  fi
  if [ -f "$dir/times.tsv" ]; then
    awk -F '\t' '
      { n++; sum += $1; if ($1 > max) { max = $1; name = $2 } }
      END { if (n > 0) printf "run: %d tests, sum %.1f s, longest %.1f s (%s)\n", n, sum / 1000 + 0.000001, max / 1000, name }' "$dir/times.tsv"
  fi
  if [ -f "$dir/parts.tsv" ]; then
    awk -F '\t' '{ printf "part %s: %.1f s\n", $1, $2 + 0.000001 }' "$dir/parts.tsv"
  fi
  for f in $(ls "$one"/*.timing 2> /dev/null | sort); do
    n=${f##*/}
    phases "one ${n%.timing}" "$f"
  done
}

# now_ms: the milliseconds since the epoch, the seconds alone where date has
# no nanoseconds.
now_ms() {
  n=$(date +%s%N)
  case $n in *N) n=$(($(date +%s) * 1000000000)) ;; esac
  echo $((n / 1000000))
}

# part NAME COMMAND...
part() {
  name=$1
  shift
  file=${PARTS_FILE:-build/test/parts.tsv}
  mkdir -p "$(dirname "$file")"
  t=$(now_ms)
  "$@"
  status=$?
  ms=$(($(now_ms) - t))
  printf '%s\t%d.%03d\n' "$name" $((ms / 1000)) $((ms % 1000)) >> "$file"
  return $status
}

# count_of TEXT: the assertions of a snapshot's text, the number of its
# "NAME: N passed, F failed" line, 0 when it has none.
count_of() {
  printf '%s\n' "$1" | sed -n 's/^[A-Za-z0-9_]*: \([0-9][0-9]*\) passed, [0-9][0-9]* failed$/\1/p' | tail -n 1 | grep . || echo 0
}

counts() {
  total=0
  k=0
  for f in test/*.rb.expected; do
    [ -f "$f" ] || continue
    name=${f##*/}
    name=${name%.rb.expected}
    n=$(count_of "$(cat "$f")")
    echo "$name $n"
    total=$((total + n))
    k=$((k + 1))
  done
  echo "total: $total assertions in $k tests"
}

# counts_check BASE
counts_check() {
  base=$1
  if ! git rev-parse --verify --quiet "$base^{commit}" > /dev/null 2>&1; then
    echo "counts: $base is no commit, nothing compared"
    return 0
  fi
  bad=0
  k=0
  total=0
  for path in $(git ls-tree --name-only "$base" test/ | grep '[.]rb[.]expected$'); do
    name=${path##*/}
    name=${name%.rb.expected}
    before=$(count_of "$(git show "$base:$path")")
    k=$((k + 1))
    total=$((total + before))
    if [ ! -f "$path" ]; then
      echo "FAIL $name: no snapshot now, $before assertions at $base"
      bad=1
      continue
    fi
    now=$(count_of "$(cat "$path")")
    if [ "$now" -lt "$before" ]; then
      echo "FAIL $name: $before assertions at $base, $now now"
      bad=1
    fi
  done
  [ "$bad" -eq 0 ] || return 1
  echo "counts: $k tests, $total assertions, none lost against $base"
}

# counts_row: counts_check against the base of the branch, so a branch behind
# main is not told it lost what main gained since.
counts_row() {
  base=${COUNTS_BASE:-}
  if [ -z "$base" ]; then
    base=$(git merge-base HEAD origin/main 2> /dev/null) || base=origin/main
  fi
  counts_check "$base"
}

# slowest_run N TIMES
slowest_run() {
  [ -f "$2" ] || { echo "test_timing: no $2; make test-run writes it" >&2; exit 1; }
  sort -t "$(printf '\t')" -k1,1nr -k2,2 "$2" | head -n "$1" | awk -F '\t' '{ printf "%.1f s  %s\n", $1 / 1000 + 0.000001, $2 }'
}

# slowest_compile N TEST...
slowest_compile() {
  n=$1
  shift
  [ $# -gt 0 ] || set -- test/*.rb
  for t in "$@"; do
    graph=$(spinel $(spin flags) --dump-load-graph "$t" 2> /dev/null) || continue
    list=$(printf '%s\n' "$graph" | sed -n 's/^file [0-9]* //p')
    files=$(printf '%s\n' "$list" | wc -l | tr -d ' ')
    lines=$(printf '%s\n' "$list" | tr '\n' '\0' | xargs -0 cat 2> /dev/null | wc -l | tr -d ' ')
    printf '%s %s %s\n' "$lines" "$files" "$(basename "$t" .rb)"
  done | sort -k1,1nr -k3,3 | head -n "$n" | awk '{ printf "%d files, %d lines  %s\n", $2, $1, $3 }'
}

slowest() {
  kind=${1:-}
  [ $# -gt 0 ] && shift
  case $kind in
    run) slowest_run "${1:-10}" "${2:-build/test/times.tsv}" ;;
    compile) c=${1:-10}; [ $# -gt 0 ] && shift; slowest_compile "$c" "$@" ;;
    *) usage ;;
  esac
}

case "${1:-}" in
  report) shift; report "$@" ;;
  slowest) shift; slowest "$@" ;;
  counts)
    shift
    if [ "${1:-}" = check ]; then
      [ $# -eq 2 ] || usage
      counts_check "$2"
    elif [ "${1:-}" = row ]; then
      [ $# -eq 1 ] || usage
      counts_row
    else
      [ $# -eq 0 ] || usage
      counts
    fi ;;
  part) shift; [ $# -ge 2 ] || usage; part "$@" ;;
  *) usage ;;
esac

#!/bin/sh
# The measurements a change is compared on, and the comparison. Allocations
# per key, Spinel's re-narrowing rounds, its rounds in all, the slots its
# pass an_settle_seed_boxes changed, and the calls of its pass
# infer_write_types are the same on every machine for the same sources and
# compiler, so more of any of them than the base fails; time depends on the
# machine and the run, so time slower than the base by more than
# TIME_TOLERANCE percent only warns.
#
# Usage: sh tools/metrics.sh measure OUT [SCENARIO...]
#          write OUT, "name<TAB>value" lines: rounds.carat and
#          analysis_ms.carat from make dev-build's report, rounds.runner and
#          analysis_ms.runner from make test-build's, total_rounds.R (the
#          rounds of the fixpoint and of the re-narrowing together),
#          settle_changed.R (the slots an_settle_seed_boxes changed), and
#          write_calls.R (the calls of infer_write_types) for R carat and
#          runner from the same reports, and allocs.S (objects
#          per key) and us.S (microseconds per key, handling and rendering)
#          for each scenario S, from bench/run.sh on make bench-budget's
#          binary, the allocation runs of lh-float, finder, palette, and
#          grep at 20 and 120 keys as make bench-budget runs them, since a
#          grep key takes milliseconds; the scenarios default to
#          DEFAULT_SCENARIOS below
#        sh tools/metrics.sh compare BASE CURRENT
#          print every name with both values; fail when an allocs.* or
#          rounds.* value grew or was not measured, a name of BASE missing
#          from CURRENT included, and likewise for total_rounds.*,
#          settle_changed.*, and write_calls.*; warn when a us.* or
#          analysis_ms.* value grew by more than TIME_TOLERANCE percent; a
#          missing BASE is a notice and passes
#
# Environment: CARAT_TIMING (build/dev/carat.timing), RUNNER_TIMING
# (build/test/run_all.timing), BENCH_BIN (build/bench/keys-budget),
# BENCH_RUN (sh bench/run.sh), GREP_RUNS (3, the runs of the grep scenario,
# the fewest allocations kept), TIME_TOLERANCE (20), GITHUB_ACTIONS (when
# set, warnings and notices are also printed as annotations).
set -u

here=$(cd "$(dirname "$0")" && pwd)
# Cursor motion, scrolling, insert, delete and put, undo, repeat, the Ruby
# tokenizer, opening a file, the float over the middle of the window, the
# finder, the command palette, and the grep picker over 150,000 lines, its
# preview float drawn: about eleven seconds on four cores, and the grep
# scenario's runs besides.
DEFAULT_SCENARIOS="lh j insert ddp undo dot-ciw lh-ruby open-ruby lh-float finder palette grep"

die() {
  echo "metrics: $*" >&2
  exit 1
}

annotate() {
  [ -z "${GITHUB_ACTIONS:-}" ] || echo "::$1::$2"
}

measure() {
  out=$1
  shift
  scenarios=${*:-$DEFAULT_SCENARIOS}
  carat=${CARAT_TIMING:-build/dev/carat.timing}
  runner=${RUNNER_TIMING:-build/test/run_all.timing}
  for report in "$carat" "$runner"; do
    [ -f "$report" ] || die "$report is missing; make dev-build, test-build, and bench-budget write what this measures"
  done
  bin=${BENCH_BIN:-build/bench/keys-budget}
  run=${BENCH_RUN:-sh bench/run.sh}
  others=""
  pickers=""
  with_grep=""
  for scenario in $scenarios; do
    case "$scenario" in
      grep) with_grep=yes ;;
      lh-float | finder | palette) pickers="$pickers $scenario" ;;
      *) others="$others $scenario" ;;
    esac
  done
  # A GREP_RUNS that is not digits makes the loop's test fail, which
  # reads as false, and a zero skips the loop, so the grep scenario would
  # never be measured: both are refused first.
  case "${GREP_RUNS:-3}" in
    '' | *[!0-9]*) die "GREP_RUNS ${GREP_RUNS:-3} is not a number" ;;
    *[1-9]*) ;;
    *) die "GREP_RUNS ${GREP_RUNS:-3} is not a count of one or more" ;;
  esac
  lines=""
  if [ -n "$others" ]; then
    # shellcheck disable=SC2086
    lines=$(BENCH_BIN=$bin $run $others) || die "the benchmark failed for:$others"
  fi
  # The float, finder, and palette scenarios run at 20 and 120 keys, as make
  # bench-budget runs them against its maxima.
  if [ -n "$pickers" ]; then
    # shellcheck disable=SC2086
    more=$(BENCH_BIN=$bin BENCH_SMALL=20 BENCH_LARGE=120 $run $pickers) || die "the benchmark failed for:$pickers"
    lines="$lines
$more"
  fi
  # The grep scenario's count varies with the load of the machine, so it
  # runs GREP_RUNS times and the run of the fewest allocations is kept.
  if [ -n "$with_grep" ]; then
    run_number=0
    best=""
    while [ "$run_number" -lt "${GREP_RUNS:-3}" ]; do
      # shellcheck disable=SC2086
      more=$(BENCH_BIN=$bin BENCH_SMALL=20 BENCH_LARGE=120 $run grep) || die "the benchmark failed for: grep"
      best=$(printf '%s\n%s\n' "$best" "$more" | awk '
        NF {
          n = 1e18
          for (i = 2; i <= NF; i++) if ($i ~ /^allocs=/) n = substr($i, 8) + 0
          if (!kept || n < fewest) { fewest = n; line = $0; kept = 1 }
        }
        END { print line }')
      run_number=$((run_number + 1))
    done
    lines="$lines
$best"
  fi
  # Each report's "MS ROUNDS" (a ? for a figure that is absent, which a word
  # split would expand against the files of the directory), read before the
  # output file is opened, so a failure leaves no file.
  carat_fields=$(sh "$here/analysis_budget.sh" --fields "$carat") || die "the fields of $carat cannot be read"
  runner_fields=$(sh "$here/analysis_budget.sh" --fields "$runner") || die "the fields of $runner cannot be read"
  # Each report's "TOTAL SETTLE WRITES", read the same way.
  carat_counts=$(sh "$here/analysis_budget.sh" --counts "$carat") || die "the counts of $carat cannot be read"
  runner_counts=$(sh "$here/analysis_budget.sh" --counts "$runner") || die "the counts of $runner cannot be read"
  mkdir -p "$(dirname "$out")"
  {
    printf 'rounds.carat\t%s\nanalysis_ms.carat\t%s\n' "${carat_fields#* }" "${carat_fields%% *}"
    printf 'rounds.runner\t%s\nanalysis_ms.runner\t%s\n' "${runner_fields#* }" "${runner_fields%% *}"
    for root in carat runner; do
      if [ "$root" = carat ]; then counts=$carat_counts; else counts=$runner_counts; fi
      rest=${counts#* }
      printf 'total_rounds.%s\t%s\nsettle_changed.%s\t%s\nwrite_calls.%s\t%s\n' \
        "$root" "${counts%% *}" "$root" "${rest%% *}" "$root" "${rest#* }"
    done
    # A bench line: "NAME lines=... total=   68.7us ... allocs=27.0 ...".
    printf '%s\n' "$lines" | awk '
      NF {
        allocs = "?"; us = "?"
        for (i = 2; i <= NF; i++) {
          if ($i ~ /^allocs=/) allocs = substr($i, 8)
          else if ($i == "total=") us = $(i + 1)
          else if ($i ~ /^total=[0-9]/) us = substr($i, 7)
        }
        sub(/us$/, "", us)
        printf "allocs.%s\t%s\nus.%s\t%s\n", $1, allocs, $1, us
      }'
  } > "$out.tmp.$$" && mv "$out.tmp.$$" "$out" || { rm -f "$out.tmp.$$"; die "could not write $out"; }
  echo "metrics: wrote $out"
  cat "$out"
}

compare() {
  base=$1
  current=$2
  [ -f "$current" ] || die "$current is missing; run make metrics"
  if [ ! -f "$base" ]; then
    echo "metrics: no base measurement at $base; nothing compared"
    annotate notice "no measurement of main to compare with; nothing compared"
    return 0
  fi
  awk -F'\t' -v tol="${TIME_TOLERANCE:-20}" -v gh="${GITHUB_ACTIONS:-}" '
    BEGIN { split("allocs rounds total_rounds settle_changed write_calls", kinds, " "); for (i in kinds) exact[kinds[i]] = 1 }
    NR == FNR { base[$1] = $2; next }
    {
      name = $1; cur = $2
      seen[name] = 1
      kind = name; sub(/\..*/, "", kind)
      strict = (kind in exact)
      if (cur == "") cur = "?"
      if (!(name in base)) { printf "new      %-22s %s\n", name, cur; next }
      was = base[name]
      if (was == "") was = "?"
      if (strict && (cur == "?" || was == "?")) {
        printf "FAIL     %-22s %s -> %s: not measured\n", name, was, cur; failed = 1
      } else if (strict && cur + 0 > was + 0) {
        printf "FAIL     %-22s %s -> %s: more than main\n", name, was, cur; failed = 1
        if (gh) printf "::error::%s grew from %s to %s\n", name, was, cur
      } else if (!strict && was + 0 > 0 && cur != "?" && (cur - was) * 100 / was > tol + 0) {
        printf "warning  %-22s %s -> %s: %.0f%% slower, above %s%%\n", name, was, cur, (cur - was) * 100 / was, tol
        if (gh) printf "::warning::%s is %.0f%% slower than main (%s to %s)\n", name, (cur - was) * 100 / was, was, cur
      } else {
        printf "ok       %-22s %s -> %s\n", name, was, cur
      }
    }
    END {
      # A strict name of the base the run lacks was not measured.
      for (name in base) {
        kind = name; sub(/\..*/, "", kind)
        if ((kind in exact) && !(name in seen)) {
          printf "FAIL     %-22s %s -> ?: not measured\n", name, base[name]; failed = 1
        }
      }
      exit failed
    }' "$base" "$current" || { echo "metrics: allocations or analysis rounds grew or were not measured; see the FAIL lines"; return 1; }
  echo "metrics: no allocation or analysis-round regression"
}

[ $# -ge 1 ] || { sed -n '/^# Usage:/,/^# Environment:/p' "$0" | sed 's/^# \{0,1\}//' >&2; exit 2; }
command=$1
shift
case "$command" in
  measure) [ $# -ge 1 ] || die "usage: measure OUT [SCENARIO...]"; measure "$@" ;;
  compare) [ $# -eq 2 ] || die "usage: compare BASE CURRENT"; compare "$@" ;;
  *) echo "metrics: unknown command $command" >&2; exit 2 ;;
esac

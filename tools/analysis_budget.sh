#!/bin/sh
# The analysis budget. Spinel reports, with SP_TIMING=1, how long each
# phase of its analysis of a compile root took and how many rounds its
# fixpoint and its re-narrowing needed. The re-narrowing rounds are the
# budget: a value that widens to untyped and flows on through the program
# costs the analysis extra rounds over the whole library, and the count is
# the same on every machine for the same sources and compiler, so a root
# that needs more than MAX_ROUNDS fails. The analysis time depends on the
# machine, so a root slower than MAX_MS milliseconds is only a warning. A
# root compiled beside another compile (make dev-bench) is slowed by it, so
# the warning says which one, from ANALYSIS_BESIDE, the root of that other
# compile; with it empty or unset, the root was compiled alone and the warning
# says nothing of the kind.
#
# A root whose report shows the pass an_settle_seed_boxes changing a slot
# also fails: Spinel drops the seed of a signed parameter or return when an
# untyped value or a raising method with no return signature reaches it,
# settles the slot in that pass, and runs the passes of its fixpoint again
# from the start, once for each dropped seed, so the count is the same on
# every machine for the same sources and compiler and a root has none. A
# report that lacks the pass counts nothing.
#
# The ratio of the analysis milliseconds to the an_cls_facts milliseconds,
# the phase that does not depend on what the analysis's passes do with the
# types, is the second budget, the guard of a Spinel bump: a pass that costs
# ten times more at the same call counts leaves an_cls_facts alone and
# multiplies the ratio. It is checked when MAX_RATIO names a bound, and
# MAX_RATIO_FOR ("ROOT=BOUND ROOT=BOUND ...") names a bound of its own for
# the roots it lists; a root over its bound, or whose report lacks either
# figure, fails. The Makefile holds the bounds, set at one pin's figures.
#
# The ratio moves by about a fifth between runs of one tree with the load of
# the machine, so a root over its bound is compiled once more and the best
# of the two ratios counts: it fails only when both compiles are over, which
# a tree that has regressed is and a busy machine's one slow run is not.
# --check runs the command RATIO_REPEAT, with the path of the second report
# as its argument ($1) and the compiler's phase report to be written there;
# without it a report checked alone has no repeat. The compiles of the
# second usage repeat by themselves, to build/analysis/<name>.repeat.timing.
#
# Usage:
#   tools/analysis_budget.sh MAX_ROUNDS MAX_MS ROOT...
#       compiles each root to C only (-c, so no C compiler time is spent),
#       one after another, into build/analysis/<name>.c with its report in
#       build/analysis/<name>.timing, and checks every report; run through
#       make analysis-budget, which passes the compiler flags in SPIN_FLAGS,
#       --warn-widen and --strict-rbs among them, and compiles through the
#       guard of tools/spinel_warnings.sh
#   tools/analysis_budget.sh --check MAX_ROUNDS MAX_MS ROOT REPORT
#       checks the report a build of ROOT already wrote, as make test-build
#       does for the test runner, so the budget costs no second analysis
#   tools/analysis_budget.sh --fields REPORT
#       prints the analysis milliseconds and the re-narrowing rounds of a
#       report, "?" for one that is absent (tools/metrics.sh reads them)
#   tools/analysis_budget.sh --counts REPORT
#       prints the counts that depend on the sources and the compiler and not
#       on the machine, as "TOTAL SETTLE WRITES": the rounds of the fixpoint
#       and of the re-narrowing together, the slots the pass
#       an_settle_seed_boxes changed, and the calls of the pass
#       infer_write_types, "?" for one that is absent (tools/metrics.sh
#       compares them with main)
set -eu

here=$(cd "$(dirname "$0")" && pwd)

# The value of a key=value field on the line of a phase or of a pass, "?"
# when absent.
field() {
  [ -f "$1" ] || { echo "?"; return; }
  awk -v phase="$2" -v key="$3" '
    index($0, "phase=" phase " ") || index($0, "pass=" phase " ") { for (i = 1; i <= NF; i++) if (index($i, key "=") == 1) { print substr($i, length(key) + 2); found = 1; exit } }
    END { if (!found) print "?" }' "$1"
}

if [ "${1:-}" = "--fields" ] && [ "$#" -eq 2 ]; then
  echo "$(field "$2" analysis ms) $(field "$2" analysis_renarrow rounds)"
  exit 0
fi

if [ "${1:-}" = "--counts" ] && [ "$#" -eq 2 ]; then
  fixpoint=$(field "$2" analysis_fixpoint rounds)
  renarrow=$(field "$2" analysis_renarrow rounds)
  total="?"
  case "$fixpoint$renarrow" in
    '' | *[!0-9]* | *'?'*) ;;
    *) total=$((fixpoint + renarrow)) ;;
  esac
  echo "$total $(field "$2" an_settle_seed_boxes changed) $(field "$2" infer_write_types calls)"
  exit 0
fi

check_only=0
if [ "${1:-}" = "--check" ]; then
  check_only=1
  shift
fi
if [ "$#" -lt 3 ] || { [ "$check_only" -eq 1 ] && [ "$#" -ne 4 ]; }; then
  echo "usage: tools/analysis_budget.sh MAX_ROUNDS MAX_MS ROOT..." >&2
  echo "       tools/analysis_budget.sh --check MAX_ROUNDS MAX_MS ROOT REPORT" >&2
  echo "       tools/analysis_budget.sh --fields REPORT" >&2
  echo "       tools/analysis_budget.sh --counts REPORT" >&2
  exit 2
fi
max_rounds=$1
max_ms=$2
shift 2

# number VALUE: whether VALUE is digits with at most one decimal point and
# digits on both sides of it.
number() {
  case $1 in
    '' | *[!0-9.]* | .* | *. | *.*.*) return 1 ;;
  esac
  return 0
}

# The ratio bounds: MAX_RATIO for every root, MAX_RATIO_FOR for some.
if [ -n "${MAX_RATIO:-}" ] && ! number "$MAX_RATIO"; then
  echo "analysis budget: MAX_RATIO $MAX_RATIO is not a number" >&2
  exit 2
fi
for pair in ${MAX_RATIO_FOR:-}; do
  if ! number "${pair#*=}" || [ "${pair#*=}" = "$pair" ]; then
    echo "analysis budget: MAX_RATIO_FOR entry $pair is not ROOT=NUMBER" >&2
    exit 2
  fi
done

# bound_of ROOT: the ratio bound of ROOT, empty when it has none.
bound_of() {
  for pair in ${MAX_RATIO_FOR:-}; do
    if [ "${pair%%=*}" = "$1" ]; then
      echo "${pair#*=}"
      return
    fi
  done
  echo "${MAX_RATIO:-}"
}

# ratio_of REPORT: the analysis milliseconds over the an_cls_facts
# milliseconds of a report, "?" when either is absent.
ratio_of() {
  awk -v a="$(field "$1" analysis ms)" -v c="$(field "$1" an_cls_facts ms)" 'BEGIN { if (a ~ /^[0-9.]+$/ && c ~ /^[0-9.]+$/ && c > 0) printf "%.2f", a / c; else print "?" }'
}

# repeat_report ROOT REPORT: compiles ROOT once more and leaves its report in
# REPORT.repeat; returns 1 when there is no way to or it did not compile.
repeat_report() {
  rm -f "$2.repeat"
  if [ "$check_only" -eq 1 ]; then
    [ -n "${RATIO_REPEAT:-}" ] || return 1
    sh -c "$RATIO_REPEAT" repeat "$2.repeat" > /dev/null 2>&1 || return 1
  else
    SP_TIMING=1 sh "$here/spinel_warnings.sh" run "analysis budget: $1" "$2.repeat" "$1 did not compile" -- \
      spinel ${SPIN_FLAGS:-} "$1" -c -o "${2%.timing}.repeat.c" > /dev/null 2>&1 || return 1
  fi
  [ "$(ratio_of "$2.repeat")" != "?" ]
}

# Checks the report of one root; returns 1 when it is over the budget.
check() {
  root=$1
  report=$2
  ms=$(field "$report" analysis ms)
  fixpoint=$(field "$report" analysis_fixpoint rounds)
  rounds=$(field "$report" analysis_renarrow rounds)
  facts=$(field "$report" an_cls_facts ms)
  bound=$(bound_of "$root")
  ratio=$(ratio_of "$report")
  echo "analysis budget: $root: analysis $ms ms, fixpoint $fixpoint rounds, re-narrowing $rounds rounds, ratio $ratio over an_cls_facts $facts ms"
  if [ "$ms" != "?" ] && awk -v a="$ms" -v m="$max_ms" 'BEGIN { exit !(a > m) }'; then
    beside=""
    [ -z "${ANALYSIS_BESIDE:-}" ] || beside="; measured beside the compile of $ANALYSIS_BESIDE"
    echo "analysis budget: warning: $root took $ms ms of analysis, more than $max_ms (machine dependent, not a failure$beside)" >&2
  fi
  if [ "$rounds" = "?" ]; then
    echo "analysis budget: $root: the report has no re-narrowing rounds; see $report" >&2
    return 1
  fi
  # A value that is not digits would make test error, which an if reads as
  # false, so it is refused before the comparison.
  case "$rounds" in
    '' | *[!0-9]*)
      echo "analysis budget: $root: the report's re-narrowing rounds value $rounds is not a number; see $report" >&2
      return 1
      ;;
  esac
  if [ "$rounds" -gt "$max_rounds" ]; then
    echo "analysis budget: $root needs $rounds re-narrowing rounds, more than $max_rounds: a value widened to untyped; compare spinel --emit-rbs of this root against main" >&2
    return 1
  fi
  settled=$(field "$report" an_settle_seed_boxes changed)
  case "$settled" in
    '?' | 0) ;;
    '' | *[!0-9]*)
      echo "analysis budget: $root: the report's an_settle_seed_boxes changed value $settled is not a number; see $report" >&2
      return 1
      ;;
    *)
      echo "analysis budget: $root: an_settle_seed_boxes changed $settled slot(s): Spinel ran its fixpoint again for a dropped seed; a raising method with no return signature or an untyped value handed to a signed parameter drops one, so sign the raiser to answer a failure or type the value; see $report" >&2
      return 1
      ;;
  esac
  if [ -n "$bound" ]; then
    if [ "$ratio" = "?" ]; then
      echo "analysis budget: $root: the report has no analysis or an_cls_facts figure to take a ratio of; see $report" >&2
      return 1
    fi
    if awk -v r="$ratio" -v b="$bound" 'BEGIN { exit !(r > b) }' && repeat_report "$root" "$report"; then
      again=$(ratio_of "$report.repeat")
      echo "analysis budget: $root: ratio $ratio over its bound $bound, repeated once: ratio $again"
      ratio=$(awk -v r="$ratio" -v s="$again" 'BEGIN { printf "%.2f", (s < r) ? s : r }')
    fi
    if awk -v r="$ratio" -v b="$bound" 'BEGIN { exit !(r > b) }'; then
      echo "analysis budget: $root has an analysis to an_cls_facts ratio $ratio, more than $bound: a pass of the analysis got slower at the same sources; compare the passes of SP_TIMING=1 against main's" >&2
      return 1
    fi
  fi
  return 0
}

if [ "$check_only" -eq 1 ]; then
  check "$1" "$2" || exit 1
  echo "analysis budget: $1 within $max_rounds re-narrowing rounds"
  exit 0
fi

out=build/analysis
mkdir -p "$out"
failed=0
for root in "$@"; do
  name=$(echo "$root" | tr / _ | sed 's/\.rb$//')
  report="$out/$name.timing"
  # through the guard: a --strict-rbs error or a widened slot fails the root
  if ! SP_TIMING=1 sh "$here/spinel_warnings.sh" run "analysis budget: $root" "$report" "$root did not compile" -- \
    spinel ${SPIN_FLAGS:-} "$root" -c -o "$out/$name.c" > /dev/null; then
    failed=1
    continue
  fi
  check "$root" "$report" || failed=1
done

if [ "$failed" -ne 0 ]; then
  exit 1
fi
echo "analysis budget: every root within $max_rounds re-narrowing rounds"

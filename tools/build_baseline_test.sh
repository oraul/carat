#!/bin/sh
# Tests the build-time baseline of tools/build_baseline.sh and make
# build-baseline: the row a phase report gives, the compiles of one test and
# the runner in a copy of the tree, the target and its documents, and the
# figures the design records.
# Usage: sh tools/build_baseline_test.sh [GROUP...]   with no group, every group runs;
# groups: rows
# Run from the repository root.
set -u
here=$(cd "$(dirname "$0")" && pwd)
script="$here/build_baseline.sh"
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-baseline-test.XXXXXX")
trap 'rm -rf "$work"' EXIT

# same NAME WANT GOT: report a difference between two texts.
same() {
  if [ "$2" != "$3" ]; then
    echo "fail: $1"
    printf 'wanted: %s\n' "$2"
    printf 'got:    %s\n' "$3"
    fail=1
  fi
}

# A phase report of the form SP_TIMING=1 prints: the an_ phases sum to
# 13032.4 ms (a pass line and the analysis total are not phases of the sum).
report_file() {
  cat > "$work/report" <<'REPORT'
spinel-timing: phase=frontend ms=333.4
spinel-timing: phase=an_elab_record ms=100.0
spinel-timing: phase=an_cls_facts ms=8382.0
spinel-timing: phase=analysis_fixpoint ms=15393.2 rounds=4
spinel-timing: phase=analysis_renarrow ms=2.0 rounds=2
spinel-timing: pass=an_latch_range_self_boxed ms=777.0 calls=3 changed=0
spinel-timing: phase=an_late_widen ms=4500.4
spinel-timing: phase=an_elab_points ms=50.0 builds=3 extends=0
spinel-timing: phase=analysis ms=19427.0
spinel-timing: phase=codegen_program ms=39120.4
spinel-timing: phase=cc_compile ms=16406.1 units=10 miss=10 jobs=4
REPORT
}

# group_rows: header prints the columns of the bump's table with the widened
# count, and row prints one compile's row from its report, wall seconds, C
# bytes, and widened count, each figure rounded to whole milliseconds, "?"
# for a phase the report lacks.
group_rows() {
  [ -f "$script" ] || { echo "fail: tools/build_baseline.sh does not exist"; fail=1; return; }
  report_file
  head=$(sh "$script" header 2>&1)
  same "header" "| pin | compile | cache | wall s | frontend | an_* | an_cls_facts | an_fixpoint | codegen_program | cc_compile | C bytes | widened |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |" "$head"
  got=$(sh "$script" row d6d4a5f0 "one test" cold 59 "$work/report" 18718017 1171 2>&1)
  same "a row holds each column of the report" "| d6d4a5f0 | one test | cold | 59 | 333 | 13032 | 8382 | 15393 | 39120 | 16406 | 18718017 | 1171 |" "$got"
  grep -v 'cc_compile' "$work/report" > "$work/report.nocc"
  got=$(sh "$script" row 5d4a2888 runner warm 611 "$work/report.nocc" 61296303 0 2>&1)
  same "a phase the report lacks reads ?" "| 5d4a2888 | runner | warm | 611 | 333 | 13032 | 8382 | 15393 | 39120 | ? | 61296303 | 0 |" "$got"
  sh "$script" nonsense > /dev/null 2>&1
  same "an unknown command is refused with status 2" 2 "$?"
}

groups=${*:-rows}
for g in $groups; do
  case $g in
    rows) group_rows ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   build baseline: $groups"; fi
exit "$fail"

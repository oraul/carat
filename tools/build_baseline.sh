#!/bin/sh
# The build-time baseline: the rows of the table the Spinel bump recorded in
# docs/spinel-notes.md, one per compile, taken the same way by every sprint.
# A row holds the pin of the toolchain that ran it, the compile (one test or
# the runner), the cache (cold, warm, or after a one-line edit), the wall
# seconds, and the milliseconds of the phases of SP_TIMING=1's report:
# frontend, the sum of every an_ phase, an_cls_facts, analysis_fixpoint,
# codegen_program, and cc_compile; then the bytes of the C the compile
# generated and the number of slots --warn-widen printed.
#
# Usage:
#   tools/build_baseline.sh header
#       print the head of the table
#   tools/build_baseline.sh row PIN COMPILE CACHE WALL REPORT CBYTES WIDENED
#       print one row from the phase report file REPORT, "?" for a phase the
#       report lacks, each figure rounded to whole milliseconds
set -u

usage() {
  echo "usage: tools/build_baseline.sh header" >&2
  echo "       tools/build_baseline.sh row PIN COMPILE CACHE WALL REPORT CBYTES WIDENED" >&2
  exit 2
}

header() {
  echo "| pin | compile | cache | wall s | frontend | an_* | an_cls_facts | an_fixpoint | codegen_program | cc_compile | C bytes | widened |"
  echo "| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |"
}

# row PIN COMPILE CACHE WALL REPORT CBYTES WIDENED
row() {
  awk -v pin="$1" -v compile="$2" -v cache="$3" -v wall="$4" -v cbytes="$6" -v widened="$7" '
    /^spinel-timing: phase=/ {
      name = $2
      sub(/^phase=/, "", name)
      v = ""
      for (i = 3; i <= NF; i++) if ($i ~ /^ms=/) { v = substr($i, 4); break }
      if (v == "") next
      if (name ~ /^an_/) { an += v; has_an = 1 }
      val[name] = v
      seen[name] = 1
    }
    function fmt(name) { return seen[name] ? sprintf("%.0f", val[name]) : "?" }
    END {
      printf "| %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s |\n", pin, compile, cache, wall, \
        fmt("frontend"), has_an ? sprintf("%.0f", an) : "?", fmt("an_cls_facts"), fmt("analysis_fixpoint"), \
        fmt("codegen_program"), fmt("cc_compile"), cbytes, widened
    }' "$5"
}

case "${1:-}" in
  header) [ $# -eq 1 ] || usage; header ;;
  row) [ $# -eq 8 ] || usage; shift; row "$@" ;;
  *) usage ;;
esac

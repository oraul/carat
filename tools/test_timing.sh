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

case "${1:-}" in
  report) shift; report "$@" ;;
  *) usage ;;
esac

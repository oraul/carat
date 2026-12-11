#!/bin/sh
# Fails a build on a Spinel warning, a standard error line of the form
# "spinel: FILE:LINE:COL: warning: MESSAGE", or "spinel: warning: MESSAGE"
# for the warnings without a location (an --rbs ivar pin dropped, type
# inference that did not converge), which Spinel prints and still exits 0
# on.
#
# One kind of warning is scoped: a slot --warn-widen reports ("parameter `x`
# of `f` widened to untyped", "the return of `f` widened to untyped"). It
# fails the build when its location is in the widening scope, the files and
# the directories (with a trailing slash) that RBS_WIDEN_SCOPE lists, and
# is counted, never failed, when it is anywhere else, so a layer is held
# clean while the rest is still being typed. The scope is a pair of Makefile
# variables; an empty one fails nothing. The notes that follow a slot, the
# chain back to the value that widened it, print with a slot that fails and
# nowhere else.
#
# check LABEL FILE...: print every failing line of the files once (a
# missing file has none), then "LABEL: Spinel printed N warning(s)", and exit 1
# when there was one; print how many slots are outside the scope when there
# are some; exit 0 otherwise. diagnose and diagnose-one run it on the log of
# warning lines they collected.
#
# run LABEL LOG WHAT -- COMMAND...: run the command, which is a compile
# (dev-build, test-build, bench-budget, build, test-one, bench, types,
# gen-config), streaming its standard error to ours, the timing lines and
# the slots of --warn-widen apart (a runner has thousands), while LOG keeps
# all of it, and passing its standard output on. Fail with "LABEL: WHAT"
# when the command fails, and with the failing lines and the summary line
# when its standard error holds a failing one; exit 0 otherwise.
#
# Any other arguments: the compiler spinel-doctor runs when SPINEL names
# this file. Runs spinel with the arguments, copies its standard error
# back, appends its warning lines and the notes after them to
# SPINEL_WARNINGS_LOG, and exits with spinel's status, so make diagnose sees
# the warnings spinel-doctor's --quiet output leaves out.
set -u

PATTERN='^spinel: (.*: )?warning: '
# a warning line or a note of its chain: what the wrapper logs
LOGGED='^spinel: (.*: )?(warning|note): '
# the slot --warn-widen reports, with its location
WIDEN_SLOT='^spinel: [^ :]+:[0-9]+:[0-9]+: warning: .*widened to untyped'

# classify FILE...: read the lines of the files and print the lines that
# fail a build, each warning once (a missing file has none) with the notes
# after a slot that fails, then a last line "@counts N" with the number of
# slots outside the widening scope.
classify() {
  cat_all "$@" | LC_ALL=C awk -v widen="${RBS_WIDEN_SCOPE:-}" '
    BEGIN { nw = split(widen, W, " ") }
    function inscope(p,    i, s) {
      sub(/^\.\//, "", p)
      for (i = 1; i <= nw; i++) {
        s = W[i]
        sub(/^\.\//, "", s)
        if (p == s) return 1
        if (s ~ /\/$/ && index(p, s) == 1) return 1
      }
      return 0
    }
    /^spinel: (.*: )?warning: / {
      if ($0 in seen) { notes = 0; next }
      seen[$0] = 1
      notes = 0
      if ($0 ~ /^spinel: [^ :]+:[0-9]+:[0-9]+: warning: .*widened to untyped/) {
        p = $2
        sub(/:[0-9]+:[0-9]+:$/, "", p)
        if (!inscope(p)) { wout++; next }
        notes = 1
      }
      print
      next
    }
    /^spinel: ([^ :]+:[0-9]+:[0-9]+: )?note: / { if (notes) print; next }
    { notes = 0 }
    END { printf "@counts %d\n", wout }'
}

# The files, or standard input for none.
cat_all() {
  for f in "$@"; do cat "$f" 2> /dev/null; done
}

# fails REPORT: the lines of a classify report without its counts line.
fails() {
  printf '%s\n' "$1" | grep -v '^@counts '
}

# outside REPORT: the number of slots a classify report found outside the scope.
outside() {
  printf '%s\n' "$1" | sed -n 's/^@counts \([0-9]*\)$/\1/p'
}

# The line that says how many warnings a build printed.
summary() {
  echo "$1: Spinel printed $2 warning(s) that fail a build (docs/spinel-notes.md)" >&2
}

# say LABEL REPORT: print what the report holds, the failing lines and their
# summary and the count of the slots outside the scope; returns 1 when
# something failed.
say() {
  lines=$(fails "$2" | grep -v '^$')
  n=$(outside "$2")
  if [ -n "$lines" ]; then
    printf '%s\n' "$lines" >&2
    count=$(printf '%s\n' "$lines" | grep -c -E "$PATTERN")
    summary "$1" "$count"
  fi
  if [ "${n:-0}" -gt 0 ]; then
    echo "$1: $n widened slot(s) and 0 --strict-rbs error(s) outside the scope: counted, not failed" >&2
  fi
  [ -z "$lines" ]
}

# What of a compile's standard error we show while it runs.
stream() {
  grep -v '^spinel-timing' | awk '
    /^spinel: [^ :]+:[0-9]+:[0-9]+: warning: .*widened to untyped/ { skip = 1; next }
    /^spinel: ([^ :]+:[0-9]+:[0-9]+: )?note: / { if (skip) next }
    { skip = 0; print }'
}

if [ "${1:-}" = check ]; then
  if [ $# -lt 3 ]; then
    echo "usage: sh tools/spinel_warnings.sh check LABEL FILE..." >&2
    exit 2
  fi
  label=$2
  shift 2
  # each once: spinel-doctor compiles a root more than once
  report=$(classify "$@")
  say "$label" "$report"
  exit $?
fi

if [ "${1:-}" = run ]; then
  if [ $# -lt 6 ] || [ "$5" != -- ]; then
    echo "usage: sh tools/spinel_warnings.sh run LABEL LOG WHAT -- COMMAND..." >&2
    exit 2
  fi
  label=$2
  log=$3
  what=$4
  shift 5
  mkdir -p "$(dirname "$log")"
  # The command's standard error goes down a pipe to tee, which keeps the
  # log, and to the filter, which drops what we do not show. Its status
  # comes out on descriptor 4, the one the substitution reads, and its
  # standard output goes on through descriptor 3.
  exec 3>&1
  status=$({ { "$@" 2>&1 1>&3 3>&- 4>&-; echo "$?" >&4; } | tee "$log" | stream >&2; } 4>&1)
  exec 3>&-
  if [ "$status" != 0 ]; then
    echo "$label: $what" >&2
    exit 1
  fi
  report=$(classify "$log")
  say "$label" "$report"
  exit $?
fi

if [ -z "${SPINEL_WARNINGS_LOG:-}" ]; then
  echo "spinel_warnings: SPINEL_WARNINGS_LOG names no log for the warnings of spinel $*" >&2
  exit 2
fi
err=$(mktemp "${TMPDIR:-/tmp}/carat-spinel.XXXXXX") || exit 2
# The file goes on every exit; INT and TERM exit, through the EXIT trap,
# since a signal trap that only removed it would let the script run on.
trap 'rm -f "$err"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
spinel "$@" 2> "$err"
status=$?
cat "$err" >&2
grep -E "$LOGGED" "$err" >> "$SPINEL_WARNINGS_LOG"
exit $status

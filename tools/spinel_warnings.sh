#!/bin/sh
# Fails a build on a Spinel warning, a standard error line of the form
# "spinel: FILE:LINE:COL: warning: MESSAGE", or "spinel: warning: MESSAGE"
# for the warnings without a location (an --rbs ivar pin dropped, type
# inference that did not converge), which Spinel prints and still exits 0
# on.
#
# check LABEL FILE...: print every warning line of the files once (a
# missing file has none), then "LABEL: Spinel printed N warning(s)", and exit 1
# when there was one; exit 0 otherwise. diagnose and diagnose-one run it on
# the log of warning lines they collected.
#
# run LABEL LOG WHAT -- COMMAND...: run the command, which is a compile
# (dev-build, test-build, bench-budget, build, test-one, bench, types,
# gen-config), streaming its standard error to ours, the timing lines apart,
# while LOG keeps all of it, and passing its standard output on. Fail with
# "LABEL: WHAT" when the command fails, and with the summary line alone when
# its standard error holds a warning, which was streamed, so printing it
# again would show it twice; exit 0 otherwise.
#
# Any other arguments: the compiler spinel-doctor runs when SPINEL names
# this file. Runs spinel with the arguments, copies its standard error
# back, appends its warning lines to SPINEL_WARNINGS_LOG, and exits with
# spinel's status, so make diagnose sees the warnings spinel-doctor's
# --quiet output leaves out.
set -u

PATTERN='^spinel: (.*: )?warning: '

# The warning lines of the files, each once (a missing file has none).
warning_lines() {
  grep -h -s -E "$PATTERN" "$@" | awk '!seen[$0]++'
}

# The line that says how many warnings a build printed.
summary() {
  count=$(printf '%s\n' "$2" | wc -l | tr -d ' ')
  echo "$1: Spinel printed $count warning(s); a build fails on any (docs/spinel-notes.md)" >&2
}

if [ "${1:-}" = check ]; then
  if [ $# -lt 3 ]; then
    echo "usage: sh tools/spinel_warnings.sh check LABEL FILE..." >&2
    exit 2
  fi
  label=$2
  shift 2
  # each once: spinel-doctor compiles a root more than once
  lines=$(warning_lines "$@")
  [ -z "$lines" ] && exit 0
  printf '%s\n' "$lines" >&2
  summary "$label" "$lines"
  exit 1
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
  # log, and to grep, which drops the timing lines from what we show. Its
  # status comes out on descriptor 4, the one the substitution reads, and
  # its standard output goes on through descriptor 3.
  exec 3>&1
  status=$({ { "$@" 2>&1 1>&3 3>&- 4>&-; echo "$?" >&4; } | tee "$log" | grep -v '^spinel-timing' >&2; } 4>&1)
  exec 3>&-
  if [ "$status" != 0 ]; then
    echo "$label: $what" >&2
    exit 1
  fi
  lines=$(warning_lines "$log")
  [ -z "$lines" ] && exit 0
  summary "$label" "$lines"
  exit 1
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
grep -E "$PATTERN" "$err" >> "$SPINEL_WARNINGS_LOG"
exit $status

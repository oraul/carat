#!/bin/sh
# Tests the root cause of the slow compile (the change compile-root-cause):
# each cause the root-cause note of docs/spinel-notes.md names is reproduced
# by a reduced probe, which runs through Spinel and the guard of
# tools/spinel_warnings.sh and fails when it does not show the cost the note
# claims. The probes are written into a temporary directory by this script,
# so none lives in the repository, and each is judged by a ratio of two
# measures of one run, never by a second, since the time depends on the
# machine. The note states each claim as "Probe NAME claims at least N
# times", and the group of NAME measures the ratio and fails when it is
# lower.
# Usage: sh tools/compile_root_cause_test.sh [GROUP...]   with no group, every group runs;
# groups: load
# Run from the repository root. The groups that compile use the toolchain of
# PATH, as the Makefile does (tmp/.toolchain/bin).
set -u
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-root-cause-test.XXXXXX")
trap 'rm -rf "$work"' EXIT
NOTES=docs/spinel-notes.md

# claim NAME: the number the note gives as the lowest ratio the probe NAME
# must show, empty when the note holds no such claim.
claim() {
  grep -F -- "Probe $1 claims at least " "$NOTES" 2> /dev/null | head -1 |
    sed -n "s/.*Probe $1 claims at least \\([0-9][0-9.]*\\) times.*/\\1/p"
}

# compile NAME FILE: compile the probe to C with the flags of every compile
# (spin flags, -O 0, --warn-widen, --strict-rbs) through the guard, with
# Spinel's phase report kept in $work/NAME.log; the status is the guard's.
compile() {
  SP_TIMING=1 sh tools/spinel_warnings.sh run "$1" "$work/$1.log" "$1 did not compile" -- \
    spinel $(spin flags) "$2" -c -O 0 --warn-widen --strict-rbs -o "$work/$1.c" > "$work/$1.out" 2>&1
}

# phase LOG PHASE KEY: the value of KEY (ms, methods, rounds, calls, changed)
# on the line of a phase or a pass of the report, empty when absent.
phase() {
  awk -v phase="$2" -v key="$3" '
    index($0, "phase=" phase " ") || index($0, "pass=" phase " ") {
      for (i = 1; i <= NF; i++) if (index($i, key "=") == 1) { print substr($i, length(key) + 2); exit }
    }' "$1"
}

# at_least NAME GOT WANT WHAT: fail unless GOT is a number of at least WANT.
at_least() {
  if ! awk -v g="$2" -v w="$3" 'BEGIN { exit !(g != "" && g + 0 >= w + 0) }'; then
    echo "fail: $1: $4 is $2, the note claims at least $3"
    fail=1
  fi
}

# ratio A B: A over B to two places, 0 when B is empty or zero.
ratio() {
  awk -v a="$1" -v b="$2" 'BEGIN { if (b + 0 > 0) printf "%.2f", a / b; else print 0 }'
}

# group_load: a program that requires the whole library and calls nothing
# analyzes several times longer than one that requires only the domain layer
# (the entities, which carat.rb requires first), whose methods it never calls
# either.
group_load() {
  want=$(claim load)
  if [ -z "$want" ]; then
    echo "fail: the root-cause note of $NOTES holds no line \"Probe load claims at least N times\""
    fail=1
    return
  fi
  grep -E '^require_relative "carat/(version|plugin_api|domain/)' carat.rb | sed 's/^require_relative/require/' > "$work/load_domain.rb"
  echo 'require "carat"' > "$work/load_library.rb"
  if ! compile load_domain "$work/load_domain.rb" || ! compile load_library "$work/load_library.rb"; then
    cat "$work/load_domain.out" "$work/load_library.out"
    echo "fail: a probe of the load did not compile"
    fail=1
    return
  fi
  domain=$(phase "$work/load_domain.log" analysis ms)
  library=$(phase "$work/load_library.log" analysis ms)
  at_least load "$(ratio "$library" "$domain")" "$want" "the analysis of the whole library over the domain layer's ($library ms over $domain ms)"
}

groups=${*:-load}
for g in $groups; do
  case $g in
    load) group_load ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   compile root cause: $g"
done

#!/bin/sh
# The probes of the strict RBS of every compile (make rbs-probes, run by make
# tools-test): tools/probes/widen.rb widens a slot to untyped,
# tools/probes/contradict.rb hands a call the wrong type for its signature,
# and tools/probes/clean.rb does neither. Each is compiled to C through the
# guard of tools/spinel_warnings.sh with the flags of every compile
# (RBS_FLAGS, default --warn-widen --strict-rbs), and the check fails unless
# the first two fail the guard and the third passes it, so a flag dropped
# from the Makefile, a scope that comes back, or a guard that counts and does
# not fail turns the check red and the strictness is never dropped silently.
# Usage: sh tools/rbs_probes.sh   (from the repository root, with spinel on
# the PATH; make rbs-probes sets both)
set -u

here=$(cd "$(dirname "$0")" && pwd)
flags=${RBS_FLAGS---warn-widen --strict-rbs}
dir=$(mktemp -d "${TMPDIR:-/tmp}/carat-probes.XXXXXX") || exit 2
trap 'rm -rf "$dir"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

failed=0
# --warn-widen and --strict-rbs are both on in every compile: Spinel's refusal
# for a call that hands a typed parameter an untyped value and its warning of
# the widened slot report the same condition, so the probes alone could not
# tell the flag that was dropped
for flag in --warn-widen --strict-rbs; do
  case " $flags " in
    *" $flag "*) ;;
    *)
      echo "rbs-probes: RBS_FLAGS lacks $flag (RBS_FLAGS: $flags): every compile carries both" >&2
      failed=1
      ;;
  esac
done
# probe NAME WANT: compile the probe through the guard; WANT is fail or pass.
probe() {
  # shellcheck disable=SC2086
  sh "$here/spinel_warnings.sh" run "rbs-probes $1" "$dir/$1.log" "$1 did not compile" -- \
    spinel "tools/probes/$1" $flags -c -o "$dir/$1.c" > /dev/null 2> "$dir/$1.err"
  status=$?
  if [ "$2" = fail ]; then
    if [ "$status" = 0 ]; then
      echo "rbs-probes: $1 compiled, and the guard let it through: a flag of every compile (RBS_FLAGS: $flags) is missing" >&2
      failed=1
    else
      echo "rbs-probes: $1 fails the guard: $(grep -c . "$dir/$1.err" | tr -d ' ') line(s) of its report"
    fi
  elif [ "$status" != 0 ]; then
    echo "rbs-probes: $1 fails the guard, and a clean probe passes it:" >&2
    cat "$dir/$1.err" >&2
    failed=1
  else
    echo "rbs-probes: $1 passes the guard"
  fi
}

probe widen.rb fail
probe contradict.rb fail
probe clean.rb pass
[ "$failed" = 0 ]

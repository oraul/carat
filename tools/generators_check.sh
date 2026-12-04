#!/bin/sh
# Compiles what the generators write, as the stage generators-check of make
# check and of CI: tools/new.sh's five generators (make new-use-case,
# new-action, new-ex-command, new-test, new-plugin) write files and wire them
# in, and nothing else would say that a later change to a base class, an
# anchor's neighbor, or a lint rule left them writing code that no longer
# compiles, lints, or passes.
#
# Usage: sh tools/generators_check.sh generators [ROOT]   (default: this repository)
#   generators  copy ROOT (without .git, tmp, and build) to a temporary
#               directory, run each generator there once, then run make
#               gen-config, lint, test-build, and test-run in the copy, the
#               toolchain, the compile cache, and the editor binary being
#               ROOT's; the copy is removed. Exits 1 on the first failure,
#               naming it.
# Environment: MAKE (default make), PREFIX (the toolchain, default
# ROOT/tmp/.toolchain), CARAT_BIN (the editor binary the smoke test runs,
# default build/dev/carat, a relative path read from ROOT).
set -u

here=$(cd "$(dirname "$0")" && pwd)

usage() {
  sed -n '/^# Usage:/,/^# Environment:/p' "$0" | sed 's/^# \{0,1\}//' >&2
  exit 2
}

[ $# -ge 1 ] || usage
step=$1
root=${2:-$(cd "$here/.." && pwd)}
root=$(cd "$root" && pwd) || exit 2

fail() {
  echo "generators-check: $*" >&2
  exit 1
}

generators() {
  copy=$(mktemp -d "${TMPDIR:-/tmp}/carat-generators.XXXXXX") || exit 2
  trap 'rm -rf "$copy"' EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM
  (cd "$root" && tar -cf - --exclude=./.git --exclude=./tmp --exclude=./build .) | (cd "$copy" && tar -xf -) ||
    fail "cannot copy $root"
  # new KIND ARGS...: one generator in the copy.
  new() {
    NEW_ROOT=$copy sh "$here/new.sh" "$@" > "$copy/new.out" 2>&1 || {
      cat "$copy/new.out" >&2
      fail "new.sh $1 failed"
    }
  }
  new use-case probe_use_case "Windows tabs and buffers"
  new action probe_action probe.action
  new ex-command probe_ex zqprobe
  new test probe_test "Window tests"
  new plugin probe_plugin
  rm -f "$copy/new.out"
  bin=${CARAT_BIN:-build/dev/carat}
  case $bin in /*) ;; *) bin=$root/$bin ;; esac
  for target in gen-config lint test-build test-run; do
    (cd "$copy" && ${MAKE:-make} "$target" PREFIX="${PREFIX:-$root/tmp/.toolchain}" \
      CARAT_BIN="$bin") ||
      fail "make $target failed on the output of the generators"
  done
  echo "generators-check: the output of the five generators compiles, lints, and passes its tests"
}

case $step in
  generators) generators ;;
  *) usage ;;
esac

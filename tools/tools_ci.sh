#!/bin/sh
# The tools tests the way CI runs them (make tools-test-ci): with SPINEL_SRC
# at an empty directory of its own, so a tools test that reads a Spinel source
# CI does not provide fails here before the push. The real tmp/.spinel is
# never the directory the tests read, and never written, moved, or deleted.
#
# Usage: sh tools/tools_ci.sh run
#   runs TOOLS_CI_CMD (default make tools-test, with no TOOLS_TEST_ONLY,
#   TOOLS_TEST_LIST, or TOOLS_TEST_TIMES, so every row runs) with SPINEL_SRC
#   at an empty scratch directory, and exits with its status; the scratch
#   directory goes away at the end.
# Usage: sh tools/tools_ci.sh plan
#   prints what run would do, one line each, and does nothing.
# Environment:
#   TOOLS_CI_CMD   the command run (default make tools-test)
#   PREFIX         the installed toolchain, which CI's cache holds (default
#                  tmp/.toolchain of this repository)
set -u
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)

cmd=${TOOLS_CI_CMD:-make tools-test}
prefix=${PREFIX:-$root/tmp/.toolchain}

case ${1:-} in
  plan)
    echo "SPINEL_SRC: an empty directory"
    echo "PREFIX: $prefix"
    echo "would run: $cmd"
    exit 0
    ;;
  run) ;;
  *)
    echo "usage: sh tools/tools_ci.sh run | plan" >&2
    exit 2
    ;;
esac

work=$(mktemp -d "${TMPDIR:-/tmp}/carat-tools-ci.XXXXXX") || exit 2
trap 'rm -rf "$work"' EXIT
mkdir "$work/spinel"

cd "$root" || exit 2
env -u TOOLS_TEST_ONLY -u TOOLS_TEST_LIST -u TOOLS_TEST_TIMES \
  PREFIX="$prefix" SPINEL_SRC="$work/spinel" sh -c "$cmd"
status=$?
echo "tools-test-ci: exit $status"
exit "$status"

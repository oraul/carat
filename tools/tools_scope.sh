#!/bin/sh
# The path-to-group map of the scoped tools tests: which groups of
# tools/tools_test.sh read a changed path, so make tools-test-changed runs
# those and make tools-test, which verify and CI run, runs every one.
#
# Usage: sh tools/tools_scope.sh groups
#   prints every group tools/tools_test.sh knows, one a line: the sections
#   (the section NAME lines of tools/tools_test.sh) and the tools test
#   scripts (NAME_test of tools/NAME_test.sh).
set -u
here=$(cd "$(dirname "$0")" && pwd)

# groups: the sections of tools/tools_test.sh, then the tools test scripts.
groups() {
  sed -n 's/^section \([a-z_0-9]*\)$/\1/p' "$here/tools_test.sh"
  for f in "$here"/*_test.sh; do
    b=${f##*/}
    printf '%s\n' "${b%.sh}"
  done
}

case "${1:-}" in
  groups) groups ;;
  *) echo "usage: sh tools/tools_scope.sh groups" >&2; exit 2 ;;
esac

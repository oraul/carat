#!/bin/sh
# The path-to-group map of the scoped tools tests: which groups of
# tools/tools_test.sh read a changed path, so make tools-test-changed runs
# those and make tools-test, which verify and CI run, runs every one.
#
# Usage: sh tools/tools_scope.sh groups
#   prints every group tools/tools_test.sh knows, one a line: the sections
#   (the section NAME lines of tools/tools_test.sh) and the tools test
#   scripts (NAME_test of tools/NAME_test.sh).
# Usage: sh tools/tools_scope.sh of PATH...
#   prints the groups that read the paths, one a line, sorted, none twice:
#   a tools test script is its own group; a tools script is the section of
#   its name, each section of tools/tools_test.sh whose rows name it, and each
#   tools test script that names it; a file of the change NAME under
#   openspec/changes is each tools test script that names changes/NAME. A
#   path no script reads prints none.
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

# readers NEEDLE: the groups whose text names NEEDLE: the tools test scripts
# that do, and the sections of tools/tools_test.sh whose rows do (a comment
# does not count).
readers() {
  for f in "$here"/*_test.sh; do
    b=${f##*/}
    [ "$b" = tools_test.sh ] && continue
    if grep -q -F -e "$1" "$f"; then printf '%s\n' "${b%.sh}"; fi
  done
  awk -v n="$1" '/^section / { s = $2; next } /^[[:space:]]*#/ { next } s != "" && index($0, n) > 0 { print s }' "$here/tools_test.sh"
}

# groups_of PATH: the groups of one path, or the word none.
groups_of() {
  case $1 in
    tools/*_test.sh)
      b=${1##*/}
      printf '%s\n' "${b%.sh}" ;;
    tools/*.sh)
      readers "${1##*/}" ;;
    openspec/changes/*/*)
      rest=${1#openspec/changes/}
      readers "changes/${rest%%/*}" ;;
  esac
}

# of PATH...: the sorted groups of every path, or none.
of() {
  got=$(for p in "$@"; do groups_of "$p"; done | sort -u)
  if [ -n "$got" ]; then printf '%s\n' "$got"; else echo none; fi
}

case "${1:-}" in
  groups) groups ;;
  of) shift; of "$@" ;;
  *) echo "usage: sh tools/tools_scope.sh groups | of PATH..." >&2; exit 2 ;;
esac

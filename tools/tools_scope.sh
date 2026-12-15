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
#   a tools test script is its own group, none once the branch deleted or
#   renamed it; a tools script is the section of
#   its name, each section of tools/tools_test.sh whose rows name it, and each
#   tools test script that names it; a file of the change NAME under
#   openspec/changes is each tools test script that names changes/NAME. A
#   path no script reads prints none. Every group, the word all, is what a
#   shared path holds (docs/, the Makefile, .claude/, .github/, CLAUDE.md,
#   tools/job_pool.sh, tools/rules.sh, tools/workflow.sh, and the runner
#   tools/tools_test.sh), a tools script no test names, and any path the map
#   does not know; one such path makes the whole answer all.
# Usage: sh tools/tools_scope.sh diff [BASE]
#   the groups of the paths the branch changed against BASE (default
#   origin/main), by commit, in the working tree, and untracked: all, none,
#   or the groups.
# Usage: sh tools/tools_scope.sh run [BASE]
#   runs tools/tools_test.sh scoped to those groups (make tools-test-changed),
#   with TOOLS_SCOPE_DRY=1 only says which.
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

# groups_of PATH: the groups of one path: the word all for a shared path, the
# tools tests' own runner, and a path the map does not know.
groups_of() {
  case $1 in
    Makefile | docs/* | .claude/* | .github/* | CLAUDE.md | tools/job_pool.sh | tools/rules.sh | tools/workflow.sh | tools/tools_test.sh)
      echo all ;;
    tools/*_test.sh)
      b=${1##*/}
      if [ -f "$here/$b" ]; then printf '%s\n' "${b%.sh}"; fi ;;
    tools/*.sh)
      got=$(readers "${1##*/}")
      if [ -n "$got" ]; then printf '%s\n' "$got"; else echo all; fi ;;
    openspec/changes/*/*)
      rest=${1#openspec/changes/}
      readers "changes/${rest%%/*}" ;;
    *) echo all ;;
  esac
}

# of PATH...: the sorted groups of every path, or none.
of() {
  got=$(for p in "$@"; do groups_of "$p"; done | sort -u)
  if printf '%s\n' "$got" | grep -q -x all; then
    echo all
    return
  fi
  if [ -n "$got" ]; then printf '%s\n' "$got"; else echo none; fi
}

# changed BASE: the paths the branch changes against BASE: what its commits
# changed since the merge base, what the working tree changed, and the files
# no commit holds yet; git failing is no path, so the answer is all.
changed() {
  base=$(git merge-base "$1" HEAD 2> /dev/null) || return 1
  { git diff --name-only --no-renames "$base" 2> /dev/null || return 1
    git ls-files --others --exclude-standard; } | sort -u
}

# diff BASE: the groups of the paths the branch changes (of), all when the
# paths cannot be read.
diff_groups() {
  paths=$(changed "$1") || { echo all; return; }
  [ -n "$paths" ] || { echo none; return; }
  old=$IFS
  IFS='
'
  set -f
  # shellcheck disable=SC2086
  set -- $paths
  set +f
  IFS=$old
  of "$@"
}

# run BASE: run the groups of the diff: tools/tools_test.sh scoped to them
# (TOOLS_TEST_ONLY), whole when the answer is all, not at all when it is none.
# TOOLS_SCOPE_DRY=1 prints what it would run and runs nothing.
run() {
  got=$(diff_groups "$1")
  case $got in
    none) echo "tools-test-changed: no tools test reads the diff from $1"; return 0 ;;
    all) echo "tools-test-changed: the diff from $1 reaches every group"; only= ;;
    *) only=$(echo $got)
       echo "tools-test-changed: the diff from $1 reaches the groups: $only" ;;
  esac
  [ -z "${TOOLS_SCOPE_DRY:-}" ] || return 0
  if [ -n "$only" ]; then TOOLS_TEST_ONLY=$only exec sh "$here/tools_test.sh"; fi
  exec sh "$here/tools_test.sh"
}

case "${1:-}" in
  groups) groups ;;
  of) shift; of "$@" ;;
  diff) diff_groups "${2:-origin/main}" ;;
  run) run "${2:-origin/main}" ;;
  *) echo "usage: sh tools/tools_scope.sh groups | of PATH... | diff [BASE] | run [BASE]" >&2; exit 2 ;;
esac

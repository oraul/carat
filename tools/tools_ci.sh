#!/bin/sh
# The tools tests the way CI runs them (make tools-test-ci): in a clone of
# the committed head at depth 2, CI's checkout, so a tools test that reads a
# history past a commit's first parent fails here; with SPINEL_SRC at an empty
# directory of its own, so a tools test that reads a Spinel source CI does not
# provide fails here before the push. With TOOLS_CI_SOURCE=pin the
# directory is filled the way CI's step make spinel-source fills it, with the
# pin's sources and nothing else. The real tmp/.spinel is only read, to fetch
# the pin; it is never the directory the tests read, and never written, moved,
# or deleted.
#
# Usage: sh tools/tools_ci.sh run
#   runs TOOLS_CI_CMD (default make tools-test, with no TOOLS_TEST_ONLY,
#   TOOLS_TEST_LIST, or TOOLS_TEST_TIMES, so every row runs, and no MAKELEVEL,
#   MAKEFLAGS, or MFLAGS of the make that started it) in the clone with
#   SPINEL_SRC at an empty scratch directory, and exits with its status; the
#   scratch files go away at the end. Commit first: the clone holds the
#   committed head, not the working tree.
# Usage: sh tools/tools_ci.sh plan
#   prints what run would do, one line each, and does nothing.
# Environment:
#   TOOLS_CI_CMD          the command run (default make tools-test)
#   TOOLS_CI_DEPTH        the depth of the clone (default 2, CI's fetch-depth);
#                         0 is a full clone
#   TOOLS_CI_TREE         the repository whose head is cloned (default this one)
#   TOOLS_CI_SOURCE       pin fetches the pin into SPINEL_SRC from the real
#                         checkout, read only; none (default) leaves it empty
#   TOOLS_CI_REAL_SPINEL  where the pin is read from (default tmp/.spinel)
#   TOOLS_CI_REF          the pin (default what make spinel-rev prints)
#   PREFIX                the installed toolchain, which CI's cache holds (default
#                         tmp/.toolchain of this repository)
set -u
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)

cmd=${TOOLS_CI_CMD:-make tools-test}
depth=${TOOLS_CI_DEPTH:-2}
tree=${TOOLS_CI_TREE:-$root}
source_mode=${TOOLS_CI_SOURCE:-none}
real=${TOOLS_CI_REAL_SPINEL:-$root/tmp/.spinel}
prefix=${PREFIX:-$root/tmp/.toolchain}

case $depth in
  0 | [1-9] | [1-9][0-9]*) ;;
  *) echo "tools-test-ci: TOOLS_CI_DEPTH is a number, 0 for a full clone, not $depth" >&2; exit 2 ;;
esac
case $source_mode in
  pin | none) ;;
  *) echo "tools-test-ci: TOOLS_CI_SOURCE is pin or none, not $source_mode" >&2; exit 2 ;;
esac

# ref: the pin, from TOOLS_CI_REF or the Makefile.
ref() {
  if [ -n "${TOOLS_CI_REF:-}" ]; then
    printf '%s\n' "$TOOLS_CI_REF"
  else
    make --no-print-directory -s -C "$root" spinel-rev 2> /dev/null
  fi
}

case ${1:-} in
  plan)
    echo "clone: the head of $tree at depth $depth (0 is a full clone)"
    if [ "$source_mode" = pin ]; then
      echo "SPINEL_SRC: an empty directory, then the pin read from $real"
    else
      echo "SPINEL_SRC: an empty directory, left empty"
    fi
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
# the command runs in the background, in a process group of its own where
# setsid exists, so a TERM, INT, or HUP sent to this script alone ends the wait
# at once (a shell holds its traps until a foreground child ends) and the trap
# ends the command's group before the scratch directories go
child=
child_group=no
stop_child() {
  [ -n "$child" ] || return 0
  if [ "$child_group" = yes ]; then
    kill -s TERM -- "-$child" 2> /dev/null
  else
    kill -s TERM "$child" 2> /dev/null
  fi
  n=0
  while kill -0 "$child" 2> /dev/null && [ "$n" -lt 10 ]; do
    sleep 1
    n=$((n + 1))
  done
  if [ "$child_group" = yes ]; then
    kill -s KILL -- "-$child" 2> /dev/null
  else
    kill -s KILL "$child" 2> /dev/null
  fi
  wait "$child" 2> /dev/null
  child=
}
trap 'stop_child; exit 1' HUP INT TERM
start=$(date +%s)

# the clone: the committed head, at the depth CI's checkout has
head=$(git -C "$tree" rev-parse HEAD) || { echo "tools-test-ci: $tree has no head" >&2; exit 2; }
mkdir "$work/tree"
git -C "$work/tree" init -q || exit 2
if [ "$depth" -eq 0 ]; then
  git -C "$work/tree" fetch -q --no-tags "$tree" "$head" || { echo "tools-test-ci: the head of $tree cannot be fetched" >&2; exit 2; }
else
  git -C "$work/tree" fetch -q --no-tags --depth "$depth" "$tree" "$head" || { echo "tools-test-ci: the head of $tree cannot be fetched" >&2; exit 2; }
fi
git -C "$work/tree" checkout -q --detach FETCH_HEAD || exit 2

mkdir "$work/spinel"
if [ "$source_mode" = pin ]; then
  pin=$(ref)
  if [ -z "$pin" ]; then
    echo "tools-test-ci: no pin: make spinel-rev prints nothing" >&2
    exit 2
  fi
  git -C "$work/spinel" init -q || exit 2
  if ! git -C "$work/spinel" fetch -q --no-tags --depth 1 "$real" "$pin"; then
    echo "tools-test-ci: the pin $pin cannot be read from $real; make toolchain fetches it" >&2
    exit 2
  fi
  git -C "$work/spinel" checkout -q --detach FETCH_HEAD || exit 2
fi

echo "tools-test-ci: clone of $head at depth $depth, SPINEL_SRC $source_mode, ready in $(($(date +%s) - start)) s"
cd "$work/tree" || exit 2
grp=
if command -v setsid > /dev/null 2>&1; then
  grp=setsid
  child_group=yes
fi
env -u TOOLS_TEST_ONLY -u TOOLS_TEST_LIST -u TOOLS_TEST_TIMES -u MAKELEVEL -u MAKEFLAGS -u MFLAGS \
  -u TOOLS_CI_CMD -u TOOLS_CI_SOURCE -u TOOLS_CI_DEPTH -u TOOLS_CI_TREE -u TOOLS_CI_REAL_SPINEL -u TOOLS_CI_REF \
  PREFIX="$prefix" SPINEL_SRC="$work/spinel" $grp sh -c "$cmd" &
child=$!
wait "$child"
status=$?
child=
echo "tools-test-ci: exit $status after $(($(date +%s) - start)) s"
exit "$status"

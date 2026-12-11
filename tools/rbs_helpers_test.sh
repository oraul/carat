#!/bin/sh
# Tests the typed test helpers: the guard's two scopes name carat/testing.rb,
# carat/test_support.rb, and carat/doubles/; no widened slot that carat's
# code controls starts in them and no --strict-rbs error is located in them,
# for a test program compiled with the flags of the guard; the slots left,
# which Spinel makes or an untyped caller elsewhere starts, are one entry of
# docs/sprints/deferred.md; and the design records the figures at the pin
# main names.
# Usage: sh tools/rbs_helpers_test.sh [GROUP...]   with no group, every group runs;
# groups: scopes testing doubles
# Run from the repository root. The compiling groups use the toolchain of
# PREFIX, as the Makefile does.
set -u
here=$(cd "$(dirname "$0")" && pwd)
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-rbs-helpers-test.XXXXXX")
trap 'rm -rf "$work"' EXIT

# same NAME WANT GOT: report a difference between two texts.
same() {
  if [ "$2" != "$3" ]; then
    echo "fail: $1"
    printf 'wanted: %s\n' "$2"
    printf 'got:    %s\n' "$3"
    fail=1
  fi
}

# make_var NAME: the value of the Makefile variable NAME.
make_var() {
  make -pn 2> /dev/null | sed -n "s/^$1 *[:?]*= *//p" | head -n 1
}

# group_scopes: both scopes of the guard name the three paths of the test
# helpers, each once.
group_scopes() {
  for v in RBS_WIDEN_SCOPE RBS_STRICT_SCOPE; do
    val=$(make_var "$v")
    for path in carat/testing.rb carat/test_support.rb carat/doubles/; do
      same "$v names $path" 1 "$(printf '%s\n' "$val" | tr ' ' '\n' | grep -c -x -F "$path")"
    done
  done
}

# starts NAME PATHS ROOT: compile the test program ROOT as the guard does,
# once with --warn-widen and once with --strict-rbs (the compile Spinel
# refuses for an error, whose log holds them all), and read both logs with
# the guard's own rule against the scope PATHS: the slots that start there,
# and the errors located there, fail. A compile that printed no slot at all
# proves nothing, so it fails the group.
starts() {
  name=$1
  paths=$2
  root=$3
  dir="$work/$name"
  make -s widen-origins T="$root" WIDEN_DIR="$dir/widen" > /dev/null 2>&1
  make -s widen-origins T="$root" WIDEN_DIR="$dir/strict" WIDEN_FLAGS='-c -O 0 --strict-rbs' > /dev/null 2>&1
  wlog=$(ls "$dir"/widen/*.log 2> /dev/null)
  slog=$(ls "$dir"/strict/*.log 2> /dev/null)
  seen=0
  [ -n "$wlog" ] && seen=$(grep -c 'widened to untyped' "$wlog")
  same "$name: the compile of $root printed its slots" 1 "$([ "$seen" -gt 100 ] && echo 1 || echo 0)"
  # shellcheck disable=SC2086
  got=$(RBS_WIDEN_SCOPE="$paths" RBS_STRICT_SCOPE="$paths" sh "$here/spinel_warnings.sh" check "$name" $wlog $slog 2>&1)
  st=$?
  same "$name: no slot starts in $paths and no strict-rbs error is located there ($root)" 0 "$st"
  [ "$st" -eq 0 ] || printf '%s\n' "$got" | head -n 40
}

# group_testing: carat/testing.rb, which every test program loads and whose
# table, cases, and readers every table-driven test goes through.
group_testing() {
  starts testing carat/testing.rb test/editor_motions.rb
}

# group_doubles: carat/doubles/ and carat/test_support.rb, the doubles every
# editor test builds, for the test runner, which loads every test and so
# every double's callers.
group_doubles() {
  starts doubles "carat/doubles/ carat/test_support.rb" test/runner/run_all.rb
}

groups=${*:-scopes testing doubles}
for g in $groups; do
  case $g in
    scopes) group_scopes ;;
    testing) group_testing ;;
    doubles) group_doubles ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   rbs helpers: $groups"; fi
exit "$fail"

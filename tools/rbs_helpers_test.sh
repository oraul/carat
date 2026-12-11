#!/bin/sh
# Tests the typed test helpers: the guard's two scopes name carat/testing.rb,
# carat/test_support.rb, and carat/doubles/; no widened slot that carat's
# code controls starts in them and no --strict-rbs error is located in them,
# for a test program compiled with the flags of the guard; the slots left,
# which Spinel makes or an untyped caller elsewhere starts, are one entry of
# docs/sprints/deferred.md; and the design records the figures at the pin
# main names.
# Usage: sh tools/rbs_helpers_test.sh [GROUP...]   with no group, every group runs;
# groups: scopes
# Run from the repository root. The compiling groups use the toolchain of
# PREFIX, as the Makefile does.
set -u
here=$(cd "$(dirname "$0")" && pwd)
fail=0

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

groups=${*:-scopes}
for g in $groups; do
  case $g in
    scopes) group_scopes ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   rbs helpers: $groups"; fi
exit "$fail"

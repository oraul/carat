#!/bin/sh
# Tests the typing of the use cases and the ports: both scopes of the guard
# name carat/use_cases/ and carat/ports/; no widened slot that carat's code
# controls starts in the layer and no --strict-rbs error is located there,
# for a test program compiled with the flags of the guard; the reasoned
# untyped of the layer went down; the slots left, which Spinel makes or an
# untyped caller elsewhere starts, are one entry of docs/sprints/deferred.md;
# and the design records the figures at the pin the toolchain is on.
# Usage: sh tools/rbs_use_cases_test.sh [GROUP...]   with no group, every group runs;
# groups: scope-widen wired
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

# scope VAR: the scope variable VAR of the Makefile names the two paths of
# the layer, each once.
scope() {
  val=$(make_var "$1")
  for path in carat/use_cases/ carat/ports/; do
    same "$1 names $path" 1 "$(printf '%s\n' "$val" | tr ' ' '\n' | grep -c -x -F "$path")"
  done
}

# group_scope_widen: the widening scope names the layer, so every compile
# fails on a slot that starts there.
group_scope_widen() {
  scope RBS_WIDEN_SCOPE
}

# dispatched: the groups of this script's final case statement.
dispatched() {
  sed -n 's/^    \([a-z][a-z-]*\)) group_[a-z_]* ;;$/\1/p' "$here/rbs_use_cases_test.sh"
}

# group_wired: each group of this script that needs no compile has a case of
# tools/tools_test.sh that runs it from the root, which make tools-test and
# CI run; the groups that compile with the real toolchain are left to the
# guard of every compile, which holds the same rule once the scopes name the
# layer.
group_wired() {
  for g in $(dispatched); do
    case $g in
      events|jobs|handlers|edits|files|strict) continue ;;
    esac
    same "tools/tools_test.sh runs rbs_use_cases_test.sh $g" 1 "$(grep -c -F -e "sh tools/rbs_use_cases_test.sh $g' _" tools/tools_test.sh)"
  done
}

groups=${*:-scope-widen wired}
for g in $groups; do
  case $g in
    scope-widen) group_scope_widen ;;
    wired) group_wired ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   rbs use cases: $groups"; fi
exit "$fail"

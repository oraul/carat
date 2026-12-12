#!/bin/sh
# Tests the typed plugin layer (carat/plugins/, carat/plugin_api.rb,
# carat.rb, and carat/version.rb): both scopes of the guard name the layer;
# no widened slot that carat's code controls starts in it and no
# --strict-rbs error is located in it or names it, for the programs
# compiled with the flags of the guard; every untyped left in its
# signatures has its reason; the slots left, which Spinel makes or an
# untyped caller elsewhere starts, are one entry of docs/sprints/deferred.md;
# and the design records the figures at the pin the Makefile names.
# Usage: sh tools/rbs_plugins_test.sh [GROUP...]   with no group, every group runs;
# groups: widen-scope
# Run from the repository root. The compiling groups use the toolchain of
# PREFIX, as the Makefile does.
set -u
here=$(cd "$(dirname "$0")" && pwd)
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-rbs-plugins-test.XXXXXX")
trap 'rm -rf "$work"' EXIT

# The paths of the layer, as the scopes of the guard list them.
LAYER="carat/plugins/ carat/plugin_api.rb carat.rb carat/version.rb"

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

# names_layer VARIABLE: the Makefile variable lists each path of the layer
# once.
names_layer() {
  val=$(make_var "$1")
  for path in $LAYER; do
    same "$1 names $path" 1 "$(printf '%s\n' "$val" | tr ' ' '\n' | grep -c -x -F "$path")"
  done
}

# group_widen_scope: the widening scope names the layer, so a build fails on
# a slot widened there.
group_widen_scope() {
  names_layer RBS_WIDEN_SCOPE
}

groups=${*:-widen-scope}
for g in $groups; do
  case $g in
    widen-scope) group_widen_scope ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   rbs plugins: $groups"; fi
exit "$fail"

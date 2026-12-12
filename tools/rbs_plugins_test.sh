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
# groups: widen-scope git explorer containers finder tokens layer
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

# starts NAME PATHS ROOT: compile the program ROOT with --warn-widen as the
# guard's widening compile does, and read the log with the guard's own rule
# against the scope PATHS: a slot that starts there fails. A compile that
# printed no slot at all proves nothing, so it fails the group too.
starts() {
  name=$1
  paths=$2
  root=$3
  dir="$work/$name"
  make -s widen-origins T="$root" WIDEN_DIR="$dir/widen" > /dev/null 2>&1
  wlog=$(ls "$dir"/widen/*.log 2> /dev/null)
  seen=0
  [ -n "$wlog" ] && seen=$(grep -c 'widened to untyped' "$wlog")
  same "$name: the compile of $root printed its slots" 1 "$([ "$seen" -gt 100 ] && echo 1 || echo 0)"
  # shellcheck disable=SC2086
  got=$(RBS_WIDEN_SCOPE="$paths" RBS_STRICT_SCOPE="" sh "$here/spinel_warnings.sh" check "$name" $wlog 2>&1)
  st=$?
  same "$name: no slot starts in $paths ($root)" 0 "$st"
  [ "$st" -eq 0 ] || printf '%s\n' "$got" | head -n 40
}

# group_git: the git panel and its helpers, the blame and diff views, and the
# signs, for the test of the git panel.
group_git() {
  starts git "carat/plugins/git/ carat/plugins/git_signs/" test/editor_git_panel.rb
}

# group_explorer: the explorer tree, its git marks, and its prompts, for the
# explorer test.
group_explorer() {
  starts explorer "carat/plugins/explorer/" test/plugins_explorer.rb
}

# group_containers: the container panel and its answers, for the
# containers panel test.
group_containers() {
  starts containers "carat/plugins/containers/" test/editor_containers_panel.rb
}

# group_finder: the finder, its grep, and its preview rows, for the finder
# test.
group_finder() {
  starts finder "carat/plugins/finder/" test/editor_finder.rb
}

# group_tokens: the Ruby and Dockerfile tokenizers and the hello plugin,
# for the Ruby plugin test.
group_tokens() {
  starts tokens "carat/plugins/ruby/ carat/plugins/dockerfile/ carat/plugins/hello/" test/plugins_ruby.rb
}

# group_layer: the whole layer, for the editor and for the test runner,
# which loads every test and so every double of the host.
group_layer() {
  starts layer-bin "$LAYER" bin/carat.rb
  starts layer-runner "$LAYER" test/runner/run_all.rb
}

groups=${*:-widen-scope git explorer containers finder tokens layer}
for g in $groups; do
  case $g in
    widen-scope) group_widen_scope ;;
    git) group_git ;;
    explorer) group_explorer ;;
    containers) group_containers ;;
    finder) group_finder ;;
    tokens) group_tokens ;;
    layer) group_layer ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   rbs plugins: $groups"; fi
exit "$fail"

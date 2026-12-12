#!/bin/sh
# Tests the RBS typing of the domain layer (the change rbs-domain): the
# design records the build-time rows and the layer's slot counts at the pin
# before and after the typing, the guard's scopes name carat/domain/, what
# the guard leaves out is one entry of docs/sprints/deferred.md, and the
# docs say it. The compile of each file group is the guard's own, through
# make test-one, and is not run here.
# Usage: sh tools/rbs_domain_test.sh [GROUP...]   with no group, every group runs;
# groups: before
# Run from the repository root.
set -u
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

# change_file NAME: the path of NAME in the change rbs-domain, open or
# archived.
change_file() {
  for dir in openspec/changes/rbs-domain openspec/changes/archive/*-rbs-domain; do
    [ -f "$dir/$1" ] && { echo "$dir/$1"; return 0; }
  done
  echo "openspec/changes/rbs-domain/$1"
}

# section DESIGN HEADING: the lines of the section of DESIGN that HEADING
# opens, its heading line first.
section() {
  awk -v h="## $2" '$0 == h { on = 1; print; next } /^## / { on = 0 } on { print }' "$1"
}

# rows SECTION PIN TYPING: the number of rows of the baseline table of
# SECTION for the pin, one test and the runner, each cold, warm, and edit.
baseline_rows() {
  num='[0-9][0-9]*'
  for compile in "one test" runner; do
    for cache in cold warm edit; do
      same "the baseline row of $2, $compile, $cache" 1 "$(printf '%s\n' "$1" | grep -c -E -e "^\| $2 \| $compile \| $cache \| $num \| $num \| $num \| $num \| $num \| $num \| $num \| $num \| $num \|\$")"
    done
  done
}

LAYER_HEAD='| pin | typing | root | widened | located in the layer | starting in the layer | strict-rbs errors in the layer |'
BASE_HEAD='| pin | compile | cache | wall s | frontend | an_* | an_cls_facts | an_fixpoint | codegen_program | cc_compile | C bytes | widened |'
ROOTS='bin/carat.rb test/runner/run_all.rb test/domain_buffer.rb test/editor_motions.rb'

# group_before: the design records, in the section "Figures before the
# typing", the rows of make build-baseline at d6d4a5f0 before the typing, and
# the slots of the layer for each root measured: the widened slots printed,
# the ones located in carat/domain/, the ones that start there, and the
# strict-rbs errors located there.
group_before() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  sec=$(section "$design" "Figures before the typing")
  same "the design has the section" 1 "$(printf '%s\n' "$sec" | grep -c -x -F '## Figures before the typing')"
  same "the baseline table's head" 1 "$(printf '%s\n' "$sec" | grep -c -x -F "$BASE_HEAD")"
  baseline_rows "$sec" d6d4a5f0
  same "the layer table's head" 1 "$(printf '%s\n' "$sec" | grep -c -x -F "$LAYER_HEAD")"
  num='[0-9][0-9]*'
  for root in $ROOTS; do
    same "the layer row of $root before the typing" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^\| d6d4a5f0 \| before \| $root \| $num \| $num \| $num \| $num \|\$")"
  done
  same "the section gives the analysis rounds of the runner" 1 "$([ "$(printf '%s\n' "$sec" | grep -c -E 'fixpoint [0-9]+ rounds? and its re-narrowing [0-9]+ rounds?')" -gt 0 ] && echo 1 || echo 0)"
}

groups=${*:-before}
for g in $groups; do
  case $g in
    before) group_before ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   rbs domain: $groups"; fi
exit "$fail"

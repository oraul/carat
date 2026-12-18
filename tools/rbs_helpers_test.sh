#!/bin/sh
# Tests the typed test helpers: the guard's two scopes name carat/testing.rb,
# carat/test_support.rb, and carat/doubles/; no widened slot that carat's
# code controls starts in them and no --strict-rbs error is located in them,
# for a test program compiled with the flags of the guard; the slots left,
# which Spinel makes or an untyped caller elsewhere starts, are one entry of
# docs/deferred.md; and the design records the figures at the pin
# main names.
# Usage: sh tools/rbs_helpers_test.sh [GROUP...]   with no group, every group runs;
# groups: scopes testing doubles deferred figures shallow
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

# scope_gone VARIABLE PATH...: the Makefile no longer defines the scope
# variable, which make refuses, and the guard (with no scope in its
# environment) fails on a slot that starts, or a --strict-rbs error located, in
# each path, so the layer is held by the whole program, not by a list.
scope_gone() {
  sg_var=$1
  shift
  same "$sg_var is gone from the Makefile" "" "$(make_var "$sg_var")"
  for sg_path in "$@"; do
    case $sg_path in */) sg_file="${sg_path}probe.rb" ;; *) sg_file=$sg_path ;; esac
    if [ "$sg_var" = RBS_WIDEN_SCOPE ]; then
      printf 'spinel: %s:3:9: warning: parameter `x` of `f` widened to untyped (boxed poly slow path)\n' "$sg_file" > "$work/scope_gone.log"
    else
      printf 'spinel: %s:7: --strict-rbs: inline RBS annotation contradicted: parameter h of send\n' "$sg_file" > "$work/scope_gone.log"
    fi
    env -u RBS_WIDEN_SCOPE -u RBS_STRICT_SCOPE sh "$here/spinel_warnings.sh" check scope "$work/scope_gone.log" > /dev/null 2>&1
    same "a $sg_var failure in $sg_path fails the guard" 1 "$?"
  done
}

# group_scopes: neither scope of the guard is in the Makefile any more, and a
# slot or an error in the three paths of the test helpers fails the guard.
group_scopes() {
  for v in RBS_WIDEN_SCOPE RBS_STRICT_SCOPE; do
    scope_gone "$v" carat/testing.rb carat/test_support.rb carat/doubles/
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
  got=$(RBS_WIDEN_SCOPE="$paths" sh "$here/spinel_warnings.sh" check --count-scope "$name" $wlog $slog 2>&1)
  st=$?
  same "$name: no slot starts in $paths and no --strict-rbs error anywhere in the root ($root)" 0 "$st"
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

# entry TITLE: the lines of the entry of docs/deferred.md headed TITLE.
entry() {
  awk -v h="## $1" '$0 == h { on = 1; print; next } /^## / { on = 0 } on { print }' docs/deferred.md
}

# group_deferred: what the typing leaves is one entry of docs/deferred.md,
# for compile-root-cause and for the sprints that own the callers: the slots
# Spinel makes (the splat parameters __condr and __condk and the other slots no
# signature can name), the slots of a signature that says untyped, and the
# ones an untyped caller elsewhere starts, with their counts per root at the
# pin and the callers, every file it names present.
group_deferred() {
  title="The slots Spinel makes and the callers that start the rest in the test helpers"
  body=$(entry "$title")
  same "deferred.md holds the entry" 1 "$(printf '%s\n' "$body" | grep -c -x -F "## $title")"
  for field in From Source Heading Where "Accepted when" Entry; do
    same "the entry has its $field line" 1 "$(printf '%s\n' "$body" | grep -c "^- $field: ")"
  done
  for word in __condr __condk compile-root-cause rbs-tests rbs-use-cases rbs-adapters; do
    same "the entry names $word" 1 "$([ "$(printf '%s\n' "$body" | grep -c -F -e "$word")" -gt 0 ] && echo 1 || echo 0)"
  done
  same "it holds the table's head" 1 "$(printf '%s\n' "$body" | grep -c '^| pin | root | made by Spinel (splat, other) | declared untyped | started by a caller elsewhere |$')"
  num='[0-9][0-9]*'
  for root in bin/carat.rb test/runner/run_all.rb test/domain_buffer.rb test/editor_motions.rb test/ports_async.rb test/use_cases_actions.rb test/adapters_hover.rb test/drivers_disk_files.rb test/plugins_explorer.rb; do
    same "the row of $root at d6d4a5f0" 1 "$(printf '%s\n' "$body" | grep -c -E -e "^\| d6d4a5f0 \| $root \| $num \($num, $num\) \| $num \| $num \|\$")"
  done
  for caller in carat/use_cases/plugins/program_read.rb carat/use_cases/plugins/program_job.rb carat/use_cases/plugins/git_requests.rb carat/adapters/editor_assembly.rb carat/adapters/input_controller.rb; do
    same "the entry names the caller $caller" 1 "$([ "$(printf '%s\n' "$body" | grep -c -F -e "$caller")" -gt 0 ] && echo 1 || echo 0)"
  done
  for f in $(printf '%s\n' "$body" | grep -o -E '`(carat|test|tools)/[A-Za-z0-9_./]*[.]rb`' | tr -d '`' | sort -u); do
    same "the file $f exists" 1 "$([ -f "$f" ] && echo 1 || echo 0)"
  done
}

# change_file NAME: the path of NAME in the change rbs-foundations, open or
# archived.
change_file() {
  for dir in openspec/changes/rbs-foundations openspec/changes/archive/*-rbs-foundations; do
    [ -f "$dir/$1" ] && { echo "$dir/$1"; return 0; }
  done
  echo "openspec/changes/rbs-foundations/$1"
}

# holds SHA: HEAD holds the commit SHA. A checkout marked shallow that lacks
# the commit (CI's, with two commits of history) cannot say, so it counts as
# holding it; a checkout that has the commit, or the whole history, is asked.
holds() {
  git merge-base --is-ancestor "$1" HEAD 2> /dev/null && return 0
  [ "$(git rev-parse --is-shallow-repository 2> /dev/null)" = true ] || return 1
  git cat-file -e "$1^{commit}" 2> /dev/null && return 1
  return 0
}

# group_figures: main is merged in (the design names the commit of main it
# merged, which HEAD holds), the pin is the one the Makefile names, and the
# design records, in the section "The typed test helpers", the rows of make
# build-baseline at that pin after the typing and the counts of the slots in
# the test helpers before (at both pins) and after (at the pin), every program
# measured, with 0 starting in the helpers after; docs/spinel-notes.md records
# the runner's count before and after.
group_figures() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  sec=$(awk '$0 == "## The typed test helpers" { on = 1; print; next } /^## / { on = 0 } on { print }' "$design")
  same "the design has the section" 1 "$(printf '%s\n' "$sec" | grep -c -x -F '## The typed test helpers')"
  live=$(sed -n 's/^SPINEL_REF *?*= *\(........\).*/\1/p' Makefile)
  # the pin the figures of the design were measured at: a bump moves the Makefile's pin, not them
  pin=d6d4a5f0
  same "the Makefile names a pin" 8 "$(printf '%s' "$live" | wc -c | tr -d ' ')"
  sha=$(printf '%s\n' "$sec" | sed -n 's/^- main merged in: \([0-9a-f]\{40\}\)$/\1/p' | head -n 1)
  same "the design names the commit of main it merged" 1 "$([ -n "$sha" ] && echo 1 || echo 0)"
  if [ -n "$sha" ]; then
    holds "$sha"
    same "HEAD holds that commit" 0 "$?"
  fi
  same "the design names the pin" 1 "$([ "$(printf '%s\n' "$sec" | grep -c -F "$pin")" -gt 0 ] && echo 1 || echo 0)"
  num='[0-9][0-9]*'
  same "the baseline table's head" 1 "$(printf '%s\n' "$sec" | grep -c -x -F '| pin | compile | cache | wall s | frontend | an_* | an_cls_facts | an_fixpoint | codegen_program | cc_compile | C bytes | widened |')"
  for compile in "one test" runner; do
    for cache in cold warm edit; do
      same "the baseline row of $pin, $compile, $cache" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^\| $pin \| $compile \| $cache \| $num \| $num \| $num \| $num \| $num \| $num \| $num \| $num \| $num \|\$")"
    done
  done
  same "the table of the helpers' slots has its head" 1 "$(printf '%s\n' "$sec" | grep -c -x -F '| pin | typing | root | made by Spinel (splat, other) | declared untyped | started by a caller elsewhere | starting in the helpers |')"
  for root in bin/carat.rb test/runner/run_all.rb test/domain_buffer.rb test/editor_motions.rb test/ports_async.rb test/use_cases_actions.rb test/adapters_hover.rb test/drivers_disk_files.rb test/plugins_explorer.rb; do
    same "$root after the typing at $pin starts nothing in the helpers" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^\| $pin \| after \| $root \| $num \($num, $num\) \| $num \| $num \| 0 \|\$")"
    for p in d6d4a5f0 5d4a2888; do
      same "$root before the typing at $p" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^\| $p \| before \| $root \| $num \($num, $num\) \| $num \| $num \| $num \|\$")"
    done
  done
  same "the notes record the runner's count before and after" 1 "$([ "$(grep -c -F -e '3,311' docs/spinel-notes.md)" -gt 0 ] && [ "$(grep -c -F -e '3,258' docs/spinel-notes.md)" -gt 0 ] && echo 1 || echo 0)"
}

# group_shallow: CI checks out two commits, so a commit of main that the design
# names can be absent from a checkout whose history is cut; its figures check
# then cannot say whether HEAD holds the commit and does not fail on it, while
# a checkout with the whole history still fails for a commit it does not hold.
# The group runs the figures group in two temporary repositories holding the
# design, the Makefile, and the notes: one marked shallow, one not.
group_shallow() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  repo="$work/shallow"
  mkdir -p "$repo/openspec/changes/rbs-foundations" "$repo/docs"
  cp "$design" "$repo/openspec/changes/rbs-foundations/design.md"
  cp Makefile "$repo/Makefile"
  cp docs/spinel-notes.md "$repo/docs/spinel-notes.md"
  git -c init.defaultBranch=main init -q "$repo"
  git -C "$repo" add -A
  git -C "$repo" -c user.name=Claude -c user.email=noreply@anthropic.com commit -q -m 'chore: seed'
  full=$(cd "$repo" && sh "$here/rbs_helpers_test.sh" figures 2>&1)
  same "a checkout with the whole history fails for a commit it does not hold" 1 "$(printf '%s\n' "$full" | grep -c -x -F 'fail: HEAD holds that commit')"
  git -C "$repo" rev-parse HEAD > "$repo/.git/shallow"
  cut=$(cd "$repo" && sh "$here/rbs_helpers_test.sh" figures 2>&1)
  same "a shallow checkout lacking the commit does not fail on it" 0 "$(printf '%s\n' "$cut" | grep -c -x -F 'fail: HEAD holds that commit')"
}

groups=${*:-scopes testing doubles deferred figures shallow}
for g in $groups; do
  case $g in
    scopes) group_scopes ;;
    testing) group_testing ;;
    doubles) group_doubles ;;
    deferred) group_deferred ;;
    figures) group_figures ;;
    shallow) group_shallow ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   rbs helpers: $groups"; fi
exit "$fail"

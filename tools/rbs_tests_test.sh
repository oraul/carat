#!/bin/sh
# Tests the typed test programs (test/, bench/, bin/): the inline RBS rule of
# test/lint.rb reads them, so every def and attr of a program carries its
# signature and every untyped its reason, and the signing debt of the rule
# (INLINE_RBS_DEBT) names only the programs not yet signed; and, for the
# programs compiled with the flags of the guard, no widened slot that
# carat's code controls starts in them and no --strict-rbs error is located
# in them or names them.
# Usage: sh tools/rbs_tests_test.sh [GROUP...]   with no group, every group runs;
# groups: bench, sign-domain, sign-adapters, sign-use, sign-editor-ae,
# sign-editor-f, sign-editor-gz, sign-lint, untyped, docs-rule, unwidened-bin,
# unwidened-domain, unwidened-adapters, unwidened-use, unwidened-editor,
# unwidened-all, widen-scope, strict, strict-scope, deferred, wired, figures,
# generated, lint-builds
# Run from the repository root. The compiling groups use the toolchain of
# PREFIX, as the Makefile does.
set -u
here=$(cd "$(dirname "$0")" && pwd)
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-rbs-tests-test.XXXXXX")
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

# unsigned FILE...: print each def with no signature above it, and each attr
# with no trailing type, as FILE:LINE: TEXT, by the rule of test/lint.rb: a
# def is signed when the comment block directly above it, at its indent, holds
# a line starting with "#:" or "# @rbs".
unsigned() {
  for f in "$@"; do
    LC_ALL=C awk -v file="$f" '
      { lines[NR] = $0 }
      END {
        for (i = 1; i <= NR; i++) {
          s = lines[i]
          t = s
          sub(/^[ \t]+/, "", t)
          if (t ~ /^(private |protected )?def /) {
            match(s, /^ */)
            ind = RLENGTH
            cov = 0
            j = i - 1
            while (j >= 1) {
              a = lines[j]
              match(a, /^ */)
              u = a
              sub(/^[ \t]+/, "", u)
              if (RLENGTH != ind || u !~ /^#/) break
              if (u ~ /^#:/ || u ~ /^# @rbs/) cov = 1
              j--
            }
            if (!cov) print file ":" i ": " t
          } else if (t ~ /^attr_(reader|writer|accessor) / && t !~ /#:/) {
            print file ":" i ": " t
          }
        }
      }' "$f"
  done
}

# debt_has PREFIX: how many entries of INLINE_RBS_DEBT in test/lint.rb are
# exactly PREFIX (0 or 1).
debt_has() {
  sed -n '/^  INLINE_RBS_DEBT = \[/p' test/lint.rb | tr ',' '\n' | sed -n 's/^[^"]*"\([^"]*\)".*$/\1/p' | grep -c -x -F -e "$1"
}

# signed NAME PATTERN...: every program of the patterns (shell globs, from the
# root) has no unsigned def or attr and no untyped with no reason, and the
# signing debt names none of them as a prefix of its own (an entry that is the
# directory or file prefix of a program is held back by the rule).
signed() {
  name=$1
  shift
  files=""
  for pat in "$@"; do
    # shellcheck disable=SC2086
    for f in $pat; do [ -f "$f" ] && files="$files $f"; done
  done
  same "$name: the patterns match programs" 1 "$([ -n "$files" ] && echo 1 || echo 0)"
  # shellcheck disable=SC2086
  left=$(unsigned $files)
  same "$name: no def or attr lacks its signature" "" "$left"
  # shellcheck disable=SC2086
  bare=$(for f in $files; do sh "$here/untyped_reasons.sh" bare "$f"; done)
  same "$name: no untyped lacks its reason" "" "$bare"
  debt=$(sed -n '/^  INLINE_RBS_DEBT = \[/p' test/lint.rb | tr ',' '\n' | sed -n 's/^[^"]*"\([^"]*\)".*$/\1/p')
  for f in $files; do
    for prefix in $debt; do
      case "$f" in
        "$prefix"*) same "$name: $f is still held back by the signing debt entry $prefix" "" "$prefix" ;;
      esac
    done
  done
}

# group_bench: the key benchmark signs every method and is out of the signing
# debt, so the lint rule reads it.
group_bench() {
  signed bench bench/keys.rb
  same "bench: the signing debt names no entry of bench/" 0 "$(debt_has bench/keys.rb)"
}

# group_sign_domain: the domain, ports, config, json, testing, and doubles
# tests are signed and out of the signing debt.
group_sign_domain() {
  signed sign-domain "test/domain_*.rb" "test/ports_*.rb" "test/config_*.rb" "test/json.rb" "test/testing_*.rb" "test/doubles_*.rb"
}

# group_sign_adapters: the adapters tests are signed and out of the signing debt.
group_sign_adapters() {
  signed sign-adapters "test/adapters_*.rb"
}

# group_sign_use: the use case, drivers, plugins, docs, and smoke tests are signed and out of the signing debt.
group_sign_use() {
  signed sign-use "test/use_*.rb" "test/drivers_*.rb" "test/plugins_*.rb" "test/docs_*.rb" "test/smoke_*.rb"
}

# group_sign_editor_ae: the editor tests whose name starts with a to e are signed and out of the signing debt.
group_sign_editor_ae() {
  signed sign-editor-ae "test/editor_[a-e]*.rb"
}

# group_sign_editor_f: the editor tests whose name starts with f are signed and out of the signing debt.
group_sign_editor_f() {
  signed sign-editor-f "test/editor_f*.rb"
}

# group_sign_editor_gz: the editor tests whose name starts with g to z are signed and out of the signing debt.
group_sign_editor_gz() {
  signed sign-editor-gz "test/editor_[g-z]*.rb"
}

# group_sign_lint: the lint tests are signed and the signing debt is gone from test/lint.rb.
group_sign_lint() {
  signed sign-lint "test/lint.rb" "test/lint_*.rb"
  same "sign-lint: test/lint.rb names no signing debt" 0 "$(grep -c 'INLINE_RBS_DEBT\|inline_rbs_debt' test/lint.rb)"
}

# group_untyped: every untyped of the programs carries its reason, and the
# reasoned ones are held by PROGRAM_UNTYPED_REASONS of test/lint.rb, a budget of
# their own beside the library's UNTYPED_REASONS, that lint reads and that only
# goes down.
group_untyped() {
  bare=$(sh "$here/untyped_reasons.sh" bare test bench bin 2>&1)
  same "no untyped of the programs lacks its reason" "" "$bare"
  same "PROGRAM_UNTYPED_REASONS is defined once in test/lint.rb" 1 "$(grep -c '^  PROGRAM_UNTYPED_REASONS = [0-9][0-9]*$' test/lint.rb)"
  held=$(sed -n 's/^  PROGRAM_UNTYPED_REASONS = \([0-9][0-9]*\)$/\1/p' test/lint.rb)
  now=$(sh "$here/untyped_reasons.sh" count test bench bin)
  same "the programs hold no more reasoned untyped than the budget" 1 "$([ -n "$held" ] && [ "$now" -le "$held" ] && echo 1 || echo 0)"
  same "lint reads the budget of the programs" 1 "$([ "$(grep -c 'PROGRAM_UNTYPED_REASONS' test/lint.rb)" -ge 3 ] && echo 1 || echo 0)"
  same "no other file holds the budget" 0 "$(grep -l '^ *PROGRAM_UNTYPED_REASONS = ' test/*.rb test/runner/*.rb tools/*.sh 2>/dev/null | grep -vc '^test/lint.rb$')"
}

# group_docs_rule: docs/conventions.md and docs/spinel-notes.md say the inline
# RBS rule reads every Ruby file Spinel compiles (carat/, test/, bench/, bin/)
# with no signing debt left, name the budget of the programs' reasoned untyped,
# and docs/spinel-notes.md says what signing the programs taught.
group_docs_rule() {
  lead='- Every method, attribute, and instance variable '
  conv=$(grep -F -e "$lead" docs/conventions.md)
  notes=$(grep -F -e "$lead" docs/spinel-notes.md)
  same "docs/conventions.md has the rule once" 1 "$(printf '%s\n' "$conv" | grep -c .)"
  same "docs/spinel-notes.md has the rule once" 1 "$(printf '%s\n' "$notes" | grep -c .)"
  for path in carat/ test/ bench/ bin/; do
    same "docs/conventions.md names $path in the rule" 1 "$(printf '%s\n' "$conv" | grep -c -F -e "\`$path\`")"
    same "docs/spinel-notes.md names $path in the rule" 1 "$(printf '%s\n' "$notes" | grep -c -F -e "\`$path\`")"
  done
  same "docs/conventions.md says every Ruby file Spinel compiles" 1 "$(printf '%s\n' "$conv" | grep -c -F -e 'every Ruby file Spinel compiles')"
  same "docs/spinel-notes.md says every Ruby file Spinel compiles" 1 "$(printf '%s\n' "$notes" | grep -c -F -e 'every Ruby file Spinel compiles')"
  same "docs/conventions.md names the budget of the programs" 1 "$(grep 'reason' docs/conventions.md | grep 'untyped' | grep -c -F -e 'PROGRAM_UNTYPED_REASONS')"
  same "docs/spinel-notes.md names the budget of the programs" 1 "$(grep 'reason' docs/spinel-notes.md | grep 'untyped' | grep -c -F -e 'PROGRAM_UNTYPED_REASONS')"
  same "no document names the signing debt" 0 "$(grep -c -F -e 'INLINE_RBS_DEBT' docs/conventions.md docs/spinel-notes.md docs/architecture.md docs/codebase-map.md | awk -F: '{s += $2} END {print s + 0}')"
  taught=$(grep -F -e '- What signing the test programs taught: ' docs/spinel-notes.md)
  same "docs/spinel-notes.md says what signing the programs taught" 1 "$(printf '%s\n' "$taught" | grep -c .)"
  same "the lesson names the void main" 1 "$(printf '%s\n' "$taught" | grep -c -F -e 'def self.main')"
  same "the lesson names the table value helper" 1 "$(printf '%s\n' "$taught" | grep -c -F -e 'table value')"
  same "the lesson names the signing debt that is gone" 1 "$(printf '%s\n' "$taught" | grep -c -F -e 'signing debt')"
}

# paths_of PATTERN...: the programs the shell globs match, from the root, one
# line of words, in the form the scopes of the guard list them.
paths_of() {
  out=""
  for pat in "$@"; do
    # shellcheck disable=SC2086
    for f in $pat; do [ -f "$f" ] && out="$out $f"; done
  done
  printf '%s\n' "${out# }"
}

# starts NAME PATHS ROOT...: compile each ROOT (the runner, a named test, the
# key benchmark, bin/carat.rb) with --warn-widen as the guard's widening
# compile does, side by side, and read each log with the guard's own rule
# (tools/spinel_warnings.sh check) against the scope PATHS: a slot that carat's
# code controls and whose chain starts there fails. The slots Spinel makes
# itself and the ones a signature declares untyped are left out by that rule,
# and a slot started by an untyped caller elsewhere is counted where it
# starts. A compile that printed no slot at all proves nothing, so it fails the
# group too.
starts() {
  name=$1
  paths=$2
  shift 2
  for root in "$@"; do
    tag=$(printf '%s' "$root" | tr '/.' '__')
    make -s widen-origins T="$root" WIDEN_DIR="$work/$name-$tag" > /dev/null 2>&1 &
  done
  wait
  for root in "$@"; do
    tag=$(printf '%s' "$root" | tr '/.' '__')
    wlog=$(ls "$work/$name-$tag"/*.log 2> /dev/null)
    seen=0
    [ -n "$wlog" ] && seen=$(grep -c 'widened to untyped' "$wlog")
    same "$name: the compile of $root printed its slots" 1 "$([ "$seen" -gt 20 ] && echo 1 || echo 0)"
    # shellcheck disable=SC2086
    got=$(RBS_WIDEN_SCOPE="$paths" sh "$here/spinel_warnings.sh" check --count-scope "$name $root" $wlog 2>&1)
    st=$?
    same "$name: no slot starts in the paths of the group ($root)" 0 "$st"
    [ "$st" -eq 0 ] || printf '%s\n' "$got" | head -n 40
  done
}

# The runner, which loads every test, and the named tests, one of each group.
RUNNER=test/runner/run_all.rb

# group_unwidened_bin: no widened slot starts in bench/ or bin/, for the key
# benchmark and the editor.
group_unwidened_bin() {
  starts unwidened-bin "bench/ bin/" bench/keys.rb bin/carat.rb
}

# group_unwidened_domain: no widened slot starts in the domain, ports, config,
# json, testing, and doubles tests, for the runner and a domain test.
group_unwidened_domain() {
  starts unwidened-domain "$(paths_of "test/domain_*.rb" "test/ports_*.rb" "test/config_*.rb" "test/json.rb" "test/testing_*.rb" "test/doubles_*.rb")" "$RUNNER" test/domain_buffer.rb
}

# group_unwidened_adapters: no widened slot starts in the adapters tests, for
# the runner and an adapters test.
group_unwidened_adapters() {
  starts unwidened-adapters "$(paths_of "test/adapters_*.rb")" "$RUNNER" test/adapters_container_listing_deadline.rb
}

# group_unwidened_use: no widened slot starts in the use case, drivers,
# plugins, docs, and smoke tests, for the runner and a plugin test.
group_unwidened_use() {
  starts unwidened-use "$(paths_of "test/use_*.rb" "test/drivers_*.rb" "test/plugins_*.rb" "test/docs_*.rb" "test/smoke_*.rb")" "$RUNNER" test/plugins_tasks.rb
}

# group_unwidened_editor: no widened slot starts in the editor tests, for the
# runner and an editor test.
group_unwidened_editor() {
  starts unwidened-editor "$(paths_of "test/editor_*.rb")" "$RUNNER" test/editor_plugins.rb
}

# group_unwidened_all: no widened slot starts anywhere in test/ (the runner
# and the lint tests included), for the runner and a named test of each group.
group_unwidened_all() {
  starts unwidened-all "test/" "$RUNNER" test/domain_buffer.rb test/adapters_container_listing_deadline.rb test/plugins_tasks.rb test/editor_finder_groups.rb test/lint.rb
}

# The programs, as the scopes of the guard list them.
PROGRAMS="test/ bench/ bin/"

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

# names_programs VARIABLE: the Makefile no longer defines the variable, and
# the guard fails on what starts or is located in each of the programs.
names_programs() {
  # shellcheck disable=SC2086
  scope_gone "$1" $PROGRAMS
}

# group_widen_scope: the widening scope names test/, bench/, and bin/, so a
# build fails on a slot widened there.
group_widen_scope() {
  names_programs RBS_WIDEN_SCOPE
}

# strict_roots NAME PATHS ROOT...: compile each ROOT with --strict-rbs as the
# guard's compile is (Spinel refuses the compile for an error and its log
# holds them all), side by side, and read each log with the guard's own rule
# against the guard's rule, which fails an error wherever it is located,
# with a place or without; Spinel locates a contradicted call at the root of
# the compile (line 0), so a line that names a path of the scope as the place
# a signature was declared fails the group too. A compile that never ran
# proves nothing, so it fails the group.
strict_roots() {
  name=$1
  paths=$2
  shift 2
  for root in "$@"; do
    tag=$(printf '%s' "$root" | tr '/.' '__')
    make -s widen-origins T="$root" WIDEN_DIR="$work/$name-$tag" WIDEN_FLAGS='-c -O 0 --strict-rbs' > /dev/null 2>&1 &
  done
  wait
  for root in "$@"; do
    tag=$(printf '%s' "$root" | tr '/.' '__')
    slog=$(ls "$work/$name-$tag"/*.log 2> /dev/null)
    ran=0
    [ -n "$slog" ] && ran=$(grep -c 'phase=frontend' "$slog")
    same "$name: the compile of $root ran" 1 "$([ "$ran" -gt 0 ] && echo 1 || echo 0)"
    # shellcheck disable=SC2086
    got=$(RBS_WIDEN_SCOPE="" sh "$here/spinel_warnings.sh" check --count-scope "$name $root" $slog 2>&1)
    st=$?
    same "$name: no --strict-rbs error anywhere in the root ($root)" 0 "$st"
    [ "$st" -eq 0 ] || printf '%s\n' "$got" | head -n 40
    for path in $paths; do
      pat=$(printf '%s' "$path" | sed 's/[.]/[.]/g')
      named=$([ -n "$slog" ] && grep -E -e '^spinel: .*--strict-rbs: ' $slog | grep -c -E -e "(^|[ :(])$pat")
      same "$name: no error names $path ($root)" 0 "${named:-0}"
    done
  done
}

# group_strict: no --strict-rbs error is located in test/, bench/, or bin/ or
# names them, for the editor, the key benchmark, the runner, and a named test
# of each group.
group_strict() {
  strict_roots strict "$PROGRAMS" bin/carat.rb bench/keys.rb "$RUNNER" test/domain_buffer.rb test/adapters_container_listing_deadline.rb test/plugins_tasks.rb test/editor_finder_groups.rb test/lint.rb
}

# group_strict_scope: the strict scope names test/, bench/, and bin/, so a
# build fails on a strict-rbs error located there.
group_strict_scope() {
  names_programs RBS_STRICT_SCOPE
}

# entry TITLE: the lines of the entry of docs/deferred.md headed TITLE.
entry() {
  awk -v h="## $1" '$0 == h { on = 1; print; next } /^## / { on = 0 } on { print }' docs/deferred.md
}

# The roots the deferred entry counts: the editor, the key benchmark, the
# runner, and a named test of each group.
DEFER_ROOTS="bin/carat.rb bench/keys.rb test/runner/run_all.rb test/domain_buffer.rb test/adapters_container_listing_deadline.rb test/plugins_tasks.rb test/editor_finder_groups.rb test/lint.rb"

# group_deferred: what the typing of the programs leaves is one entry of
# docs/deferred.md, for compile-root-cause and for the sprints that own
# the callers that start the rest: the slots Spinel makes (the splat
# parameters __condr and __condk and the other slots no signature can name),
# the slots of a signature that says untyped, and the ones an untyped caller
# in another layer starts, with their counts per root at the pin, every file
# it names present.
group_deferred() {
  title="The slots Spinel makes and the callers that start the rest in the test programs"
  body=$(entry "$title")
  same "deferred.md holds the entry" 1 "$(printf '%s\n' "$body" | grep -c -x -F "## $title")"
  for field in From Source Heading Where "Accepted when" Entry; do
    same "the entry has its $field line" 1 "$(printf '%s\n' "$body" | grep -c "^- $field: ")"
  done
  for word in __condr __condk compile-root-cause rbs-use-cases 5d4a2888 test/ bench/ bin/; do
    same "the entry names $word" 1 "$([ "$(printf '%s\n' "$body" | grep -c -F -e "$word")" -gt 0 ] && echo 1 || echo 0)"
  done
  same "it holds the table's head" 1 "$(printf '%s\n' "$body" | grep -c -x -F '| pin | root | made by Spinel (splat, other) | declared untyped | started by a caller elsewhere |')"
  # the pin the figures of the design were measured at: a bump moves the Makefile's pin, not them
  live=$(sed -n 's/^SPINEL_REF *?*= *\(........\).*/\1/p' Makefile)
  pin=d6d4a5f0
  same "the Makefile names a pin" 8 "$(printf '%s' "$live" | wc -c | tr -d ' ')"
  num='[0-9][0-9]*'
  for root in $DEFER_ROOTS; do
    same "the row of $root at $pin" 1 "$(printf '%s\n' "$body" | grep -c -E -e "^\| $pin \| $root \| $num \($num, $num\) \| $num \| $num \|\$")"
  done
  for f in $(printf '%s\n' "$body" | grep -o -E '`(carat|test|tools|bench|bin)/[A-Za-z0-9_./-]*[.]rb`' | tr -d '`' | sort -u); do
    same "the file $f exists" 1 "$([ -f "$f" ] && echo 1 || echo 0)"
  done
}

# group_wired: every group of this test that needs no compile (all but the
# unwidened-* groups, strict, and lint-builds, which compile with the real toolchain that
# tools/tools_test.sh does not have, and this one) has a case in
# tools/tools_test.sh that runs it and expects its ok line.
group_wired() {
  for g in $all_groups; do
    case $g in
      unwidened-*|strict|wired|lint-builds) continue ;;
    esac
    same "tools/tools_test.sh runs the $g group" 1 "$(grep -c -F -e "sh tools/rbs_tests_test.sh $g' _" "$here/tools_test.sh")"
    same "tools/tools_test.sh expects the ok line of the $g group" 1 "$(grep -c -F -e "\"^ok   rbs tests: $g\$\" sh -c" "$here/tools_test.sh")"
  done
}

# change_file NAME: the path of NAME in the change rbs-tests, open or archived.
change_file() {
  for dir in openspec/changes/rbs-tests openspec/changes/archive/*-rbs-tests; do
    [ -f "$dir/$1" ] && { echo "$dir/$1"; return 0; }
  done
  echo "openspec/changes/rbs-tests/$1"
}

# section DESIGN HEADING: the lines of the section of DESIGN that HEADING
# opens, its heading line first.
section() {
  awk -v h="## $2" '$0 == h { on = 1; print; next } /^## / { on = 0 } on { print }' "$1"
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

FIG_BASE_HEAD='| pin | typing | compile | cache | wall s | frontend | an_* | an_cls_facts | an_fixpoint | codegen_program | cc_compile | C bytes | widened |'
FIG_SLOT_HEAD='| pin | typing | root | widened | located in the programs | starting in the programs |'

# group_figures: the design records, in the section "Figures before and
# after the typing", the pin the Makefile names, the commit of main it merged
# (which HEAD holds), which figures were taken while the other sprints were
# open, the rows of make build-baseline before and after (one test and the
# runner, each cold, warm, and edit), the slots of each root measured, with
# none starting in the programs after, the reasoned untyped of the programs
# before and after (the count of the tree), and the runner's analysis seconds
# and re-narrowing rounds before and after.
group_figures() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  sec=$(section "$design" "Figures before and after the typing")
  same "the design has the section" 1 "$(printf '%s\n' "$sec" | grep -c -x -F '## Figures before and after the typing')"
  # the pin the figures of the design were measured at: a bump moves the Makefile's pin, not them
  live=$(sed -n 's/^SPINEL_REF *?*= *\(........\).*/\1/p' Makefile)
  pin=d6d4a5f0
  same "the Makefile names a pin" 8 "$(printf '%s' "$live" | wc -c | tr -d ' ')"
  same "the design names the pin" 1 "$([ "$(printf '%s\n' "$sec" | grep -c -F "$pin")" -gt 0 ] && echo 1 || echo 0)"
  sha=$(printf '%s\n' "$sec" | sed -n 's/^- main merged in: \([0-9a-f]\{40\}\)$/\1/p' | head -n 1)
  same "the design names the commit of main it merged" 1 "$([ -n "$sha" ] && echo 1 || echo 0)"
  if [ -n "$sha" ]; then
    holds "$sha"
    same "HEAD holds that commit" 0 "$?"
  fi
  same "the design says which figures were taken while the other sprints were open" 1 "$(printf '%s\n' "$sec" | grep -c '^- Figures taken while the other sprints were open: ')"
  same "the baseline table's head" 1 "$(printf '%s\n' "$sec" | grep -c -x -F "$FIG_BASE_HEAD")"
  num='[0-9][0-9]*'
  for typing in before after; do
    for compile in "one test" runner; do
      for cache in cold warm edit; do
        same "the baseline row of $typing, $compile, $cache" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^\| $pin \| $typing \| $compile \| $cache \| $num \| $num \| $num \| $num \| $num \| $num \| $num \| $num \| $num \|\$")"
      done
    done
  done
  same "the slots table's head" 1 "$(printf '%s\n' "$sec" | grep -c -x -F "$FIG_SLOT_HEAD")"
  for root in $DEFER_ROOTS; do
    same "$root before the typing has its row" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^\| $pin \| before \| $root \| $num \| $num \| $num \|\$")"
    same "$root after the typing starts nothing in the programs" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^\| $pin \| after \| $root \| $num \| $num \| 0 \|\$")"
  done
  untyped=$(printf '%s\n' "$sec" | sed -n 's/^- Reasoned untyped in test\/, bench\/, and bin\/: \([0-9][0-9]*\) before, \([0-9][0-9]*\) after$/\1 \2/p')
  same "the design counts the reasoned untyped before and after" 1 "$([ -n "$untyped" ] && echo 1 || echo 0)"
  if [ -n "$untyped" ]; then
    now=$(sh "$here/untyped_reasons.sh" count test bench bin)
    same "the reasoned untyped after is the programs' count" "${untyped#* }" "$now"
  fi
  rounds=$(printf '%s\n' "$sec" | sed -n 's/^- Analysis of the runner: before [0-9.][0-9.]* s, fixpoint [0-9][0-9]* rounds* and re-narrowing \([0-9][0-9]*\) rounds*; after [0-9.][0-9.]* s, fixpoint [0-9][0-9]* rounds* and re-narrowing \([0-9][0-9]*\) rounds*[.;:,].*$/\1 \2/p')
  same "the design gives the runner's analysis seconds and re-narrowing rounds before and after" 1 "$([ -n "$rounds" ] && echo 1 || echo 0)"
  if [ -n "$rounds" ]; then
    same "the runner's re-narrowing after is within the budget of 2 rounds" 1 "$([ "${rounds#* }" -le 2 ] && echo 1 || echo 0)"
  fi
}

# group_generated: the test program that tools/new.sh writes (make new-test)
# signs every def and attr and gives every untyped its reason, as the lint
# rule of test/lint.rb reads every program of test/, so the generator's
# output passes make lint, which generators-check runs on it.
group_generated() {
  root=$(pwd)
  kit="$work/generated"
  rm -rf "$kit"
  mkdir -p "$kit"
  tar -cf - carat.rb carat/adapters/editor_assembly.rb docs/codebase-map.md docs/actions.md docs/compatibility.md test/runner test/lint.rb config/plugins.caratrc config/default.caratrc carat/testing.rb tools/load_budget.txt | (cd "$kit" && tar -xf -)
  (cd "$kit" && NEW_ROOT=. sh "$root/tools/new.sh" test probe_test "Window tests" > /dev/null)
  same "the generator wrote the test" 1 "$([ -f "$kit/test/probe_test.rb" ] && echo 1 || echo 0)"
  left=$(cd "$kit" && unsigned test/probe_test.rb)
  same "the generated test has no def or attr without its signature" "" "$left"
  bare=$(cd "$kit" && sh "$root/tools/untyped_reasons.sh" bare test/probe_test.rb)
  same "the generated test has no untyped without its reason" "" "$bare"
}

# group_lint_builds: the lint test compiles with the flags of a build and no
# warning that fails a build: typed_readers and signature_keywords are
# signed with the record they return, so reader.name is a call on a known
# type and not on a mixed one ("unresolved call 'name' on poly receiver"),
# which make lint, and so generators-check, fails on.
group_lint_builds() {
  out="$work/lint-builds.out"
  make -s test-one T=test/lint.rb > "$out" 2>&1
  code=$?
  same "make test-one of test/lint.rb builds" 0 "$code"
  same "the lint test compiles with no unresolved call on a poly receiver" 0 "$(grep -c -F -e 'unresolved call' "$out")"
}

all_groups="bench sign-domain sign-adapters sign-use sign-editor-ae sign-editor-f sign-editor-gz sign-lint untyped docs-rule unwidened-bin unwidened-domain unwidened-adapters unwidened-use unwidened-editor unwidened-all widen-scope strict strict-scope deferred wired figures generated lint-builds"
groups=${*:-$all_groups}
for g in $groups; do
  case $g in
    unwidened-bin) group_unwidened_bin ;;
    unwidened-domain) group_unwidened_domain ;;
    unwidened-adapters) group_unwidened_adapters ;;
    unwidened-use) group_unwidened_use ;;
    unwidened-editor) group_unwidened_editor ;;
    unwidened-all) group_unwidened_all ;;
    widen-scope) group_widen_scope ;;
    strict) group_strict ;;
    strict-scope) group_strict_scope ;;
    deferred) group_deferred ;;
    wired) group_wired ;;
    figures) group_figures ;;
    generated) group_generated ;;
    lint-builds) group_lint_builds ;;
    bench) group_bench ;;
    sign-domain) group_sign_domain ;;
    sign-adapters) group_sign_adapters ;;
    sign-use) group_sign_use ;;
    sign-editor-ae) group_sign_editor_ae ;;
    sign-editor-f) group_sign_editor_f ;;
    sign-editor-gz) group_sign_editor_gz ;;
    sign-lint) group_sign_lint ;;
    untyped) group_untyped ;;
    docs-rule) group_docs_rule ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   rbs tests: $groups"; fi
exit "$fail"

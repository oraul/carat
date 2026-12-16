#!/bin/sh
# Tests the typed plugin layer (carat/plugins/, carat/plugin_api.rb,
# carat.rb, and carat/version.rb): both scopes of the guard name the layer;
# no widened slot that carat's code controls starts in it and no
# --strict-rbs error is located in it or names it, for the programs
# compiled with the flags of the guard; every untyped left in its
# signatures has its reason; the slots left, which Spinel makes or an
# untyped caller elsewhere starts, are one entry of docs/deferred.md;
# and the design records the figures at the pin the Makefile names.
# Usage: sh tools/rbs_plugins_test.sh [GROUP...]   with no group, every group runs;
# groups: widen-scope strict-scope git explorer containers finder tokens layer
#         strict strict-bench pitfall-cause untyped docs deferred wired figures
#         shallow pr-text generated-plugin pitfall-builtin pr-findings notes-strict
#         deferred-comma pr-groups archived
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

# names_layer VARIABLE: the Makefile no longer defines the variable, and the
# guard fails on what starts or is located in each path of the layer.
names_layer() {
  # shellcheck disable=SC2086
  scope_gone "$1" $LAYER
}

# group_widen_scope: the widening scope names the layer, so a build fails on
# a slot widened there.
group_widen_scope() {
  names_layer RBS_WIDEN_SCOPE
}

# group_strict_scope: the strict scope names the layer, so a build fails on a
# strict-rbs error located there.
group_strict_scope() {
  names_layer RBS_STRICT_SCOPE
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
  got=$(RBS_WIDEN_SCOPE="$paths" sh "$here/spinel_warnings.sh" check --count-scope "$name" $wlog 2>&1)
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

# group_strict: no --strict-rbs error is located in the layer or names it,
# for every program measured. Each root is compiled with --strict-rbs as the
# guard's compile is (Spinel refuses the compile for an error and its log
# holds them all), and the log is read with the guard's own rule against the
# guard's rule, which fails an error wherever it is located, with a place or
# without; Spinel locates a contradicted call at the root of the compile
# (line 0), so a line that names a path of the layer as the place a signature
# was declared fails the group too. A compile that never ran proves nothing,
# so it fails the group.
group_strict() {
  strict_roots "$ROOTS"
}

# group_strict_bench: the same for the key benchmark, whose compile is the
# one bench-budget runs and whose analysis of the tokenizer differs from the
# editor's and the tests' (the bare call of a method named encode came back
# untyped there, so the return of the tokenizer contradicted its signature).
group_strict_bench() {
  strict_roots "bench/keys.rb"
}

# strict_roots ROOTS: the check of group_strict on each root of the list.
strict_roots() {
  for root in $1; do
    name=$(printf '%s' "$root" | tr '/.' '__')
    dir="$work/strict-$name"
    make -s widen-origins T="$root" WIDEN_DIR="$dir" WIDEN_FLAGS='-c -O 0 --strict-rbs' > /dev/null 2>&1
    slog=$(ls "$dir"/*.log 2> /dev/null)
    ran=0
    [ -n "$slog" ] && ran=$(grep -c 'phase=frontend' "$slog")
    same "strict: the compile of $root ran" 1 "$([ "$ran" -gt 0 ] && echo 1 || echo 0)"
    # shellcheck disable=SC2086
    got=$(RBS_WIDEN_SCOPE="" sh "$here/spinel_warnings.sh" check --count-scope "strict $root" $slog 2>&1)
    st=$?
    same "strict: no --strict-rbs error anywhere in the root ($root)" 0 "$st"
    [ "$st" -eq 0 ] || printf '%s\n' "$got" | head -n 40
    for path in $LAYER; do
      pat=$(printf '%s' "$path" | sed 's/[.]/[.]/g')
      named=$([ -n "$slog" ] && grep -E -e '^spinel: .*--strict-rbs: ' $slog | grep -c -E -e "(^|[ :(])$pat")
      same "strict: no error names $path ($root)" 0 "${named:-0}"
    done
  done
}

# UNTYPED_BASE: the reasoned untyped the whole tree held (UNTYPED_REASONS of
# test/lint.rb) at the base of this change, main at 50b97154.
UNTYPED_BASE=143

# group_untyped: every untyped left in the layer's signatures carries its
# reason, the layer holds fewer than at the start (the design counts both),
# and the count of test/lint.rb went down by at least what the layer won.
group_untyped() {
  # shellcheck disable=SC2086
  bare=$(sh "$here/untyped_reasons.sh" bare carat/plugins carat/plugin_api.rb carat.rb carat/version.rb 2>&1)
  same "no untyped of the layer lacks its reason" "" "$bare"
  design=$(change_file design.md)
  untyped=$(sed -n 's/^- Reasoned untyped in the layer: \([0-9][0-9]*\) before, \([0-9][0-9]*\) after$/\1 \2/p' "$design")
  same "the design counts the reasoned untyped before and after" 1 "$([ -n "$untyped" ] && echo 1 || echo 0)"
  [ -n "$untyped" ] || return
  before=${untyped%% *}
  after=${untyped#* }
  now=$(sh "$here/untyped_reasons.sh" count carat/plugins carat/plugin_api.rb carat.rb carat/version.rb)
  # The later move of rbs-escapes (its design says why): the layer's count is
  # the figure the line of the design records after it, and it grows by no
  # more than the bound the design of rbs-escapes names, the four Manifest
  # members the user decided to pin untyped with a reason.
  later=$(sed -n 's/^- Reasoned untyped in the layer after rbs-escapes: \([0-9][0-9]*\) before, \([0-9][0-9]*\) after$/\1 \2/p' "$design")
  same "the design records the later move of the layer's reasoned untyped" 1 "$([ -n "$later" ] && echo 1 || echo 0)"
  [ -n "$later" ] || return
  same "the later move starts at the figure the first one ended at" "$after" "${later%% *}"
  later_before=${later%% *}
  after=${later#* }
  same "the layer's reasoned untyped is the design's after" "$after" "$now"
  bound=$(sed -n 's/^- Bound on the growth of the layer'"'"'s reasoned untyped: \([0-9][0-9]*\)\.$/\1/p' "$(escapes_file design.md)")
  same "the design of rbs-escapes names the bound on the layer's growth" 1 "$([ -n "$bound" ] && echo 1 || echo 0)"
  [ -n "$bound" ] || return
  same "the later move grows the layer by at most the bound" 1 "$([ "$after" -le $((later_before + bound)) ] && echo 1 || echo 0)"
  same "the layer holds at most the start plus the bound" 1 "$([ "$now" -le $((before + bound)) ] && echo 1 || echo 0)"
  decided=$(sed -n '/^## Decided by the user$/,$p' "$(escapes_file tasks.md)")
  same "tasks.md of rbs-escapes records the user's decision on the layer's figure" 1 "$(printf '%s\n' "$decided" | grep -c -F -e "The plugin layer's reasoned untyped goes from 8 to 10")"
  held=$(sh "$here/untyped_reasons.sh" held)
  limit=$((UNTYPED_BASE - before + now))
  same "UNTYPED_REASONS of test/lint.rb is at most $limit" 1 "$([ "$held" -le "$limit" ] && echo 1 || echo 0)"
}

# group_docs: docs/conventions.md and docs/spinel-notes.md say the compile
# rule holds the layer (no scope: the whole program), and docs/spinel-notes.md says what typing it taught and
# what the strict scope sees.
group_docs() {
  row=$(grep -F -e '| `RBS_FLAGS` |' docs/conventions.md)
  scope=$(grep -F -e '- Every Spinel compile carat runs (' docs/spinel-notes.md)
  for path in $LAYER; do
    same "docs/conventions.md names $path in the compile rule row" 1 "$(printf '%s\n' "$row" | grep -c -F -e "\`$path\`")"
    same "docs/spinel-notes.md names $path in the compile rule line" 1 "$(printf '%s\n' "$scope" | grep -c -F -e "\`$path\`")"
  done
  taught=$(grep -F -e '- What typing the plugin layer taught: ' docs/spinel-notes.md)
  same "docs/spinel-notes.md says what typing the plugin layer taught" 1 "$(printf '%s\n' "$taught" | grep -c .)"
  for word in nil NodeList "--strict-rbs"; do
    same "what typing the plugin layer taught names $word" 1 "$([ "$(printf '%s\n' "$taught" | grep -c -F -e "$word")" -gt 0 ] && echo 1 || echo 0)"
  done
  # the pin the figures of the design were measured at: a bump moves the Makefile's pin, not them
  pin=d6d4a5f0
  figures=$(grep -F -e '- Typing the plugin layer (' docs/spinel-notes.md)
  same "docs/spinel-notes.md gives the figures of the plugin layer at the pin" 1 "$([ "$(printf '%s\n' "$figures" | grep -c -F -e "$pin")" -gt 0 ] && echo 1 || echo 0)"
}

# entry TITLE: the lines of the entry of docs/deferred.md headed TITLE.
entry() {
  awk -v h="## $1" '$0 == h { on = 1; print; next } /^## / { on = 0 } on { print }' docs/deferred.md
}

# ROOTS: the programs measured, as the groups above compile them.
ROOTS="bin/carat.rb test/runner/run_all.rb test/plugins_explorer.rb test/editor_git_panel.rb test/editor_containers_panel.rb test/editor_finder.rb test/plugins_ruby.rb"

# group_deferred: what the typing leaves is one entry of docs/deferred.md,
# for compile-root-cause and for the sprints that own the hosts the plugins
# call: the slots Spinel makes (the splat parameters __condr and __condk and the
# other slots no signature can name), the slots of a signature that says
# untyped, and the ones an untyped caller elsewhere starts, with their counts per
# root at the pin, every file it names present.
group_deferred() {
  title="The slots Spinel makes and the callers that start the rest in the plugin layer"
  body=$(entry "$title")
  same "deferred.md holds the entry" 1 "$(printf '%s\n' "$body" | grep -c -x -F "## $title")"
  for field in From Source Heading Where "Accepted when" Entry; do
    same "the entry has its $field line" 1 "$(printf '%s\n' "$body" | grep -c "^- $field: ")"
  done
  for word in __condr __condk compile-root-cause rbs-use-cases rbs-adapters; do
    same "the entry names $word" 1 "$([ "$(printf '%s\n' "$body" | grep -c -F -e "$word")" -gt 0 ] && echo 1 || echo 0)"
  done
  same "it holds the table's head" 1 "$(printf '%s\n' "$body" | grep -c -x -F '| pin | root | made by Spinel (splat, other) | declared untyped | started by a caller elsewhere |')"
  num='[0-9][0-9]*'
  for root in $ROOTS; do
    same "the row of $root at d6d4a5f0" 1 "$(printf '%s\n' "$body" | grep -c -E -e "^\| d6d4a5f0 \| $root \| $num \($num, $num\) \| $num \| $num \|\$")"
  done
  for f in $(printf '%s\n' "$body" | grep -o -E '`(carat|test|tools)/[A-Za-z0-9_./]*[.]rb`' | tr -d '`' | sort -u); do
    same "the file $f exists" 1 "$([ -f "$f" ] && echo 1 || echo 0)"
  done
}

# change_file NAME: the path of NAME in the change rbs-plugins, open or
# archived.
change_file() {
  for dir in openspec/changes/rbs-plugins openspec/changes/archive/*-rbs-plugins; do
    [ -f "$dir/$1" ] && { echo "$dir/$1"; return 0; }
  done
  echo "openspec/changes/rbs-plugins/$1"
}

# escapes_file NAME: the path of NAME in the change rbs-escapes, open or
# archived.
escapes_file() {
  for dir in openspec/changes/rbs-escapes openspec/changes/archive/????-??-??-rbs-escapes; do
    [ -f "$dir/$1" ] && { echo "$dir/$1"; return 0; }
  done
  echo "openspec/changes/rbs-escapes/$1"
}

# part TEXT FROM TO: the lines of TEXT after the line FROM and before the line
# TO (the end when TO is empty).
part() {
  printf '%s\n' "$1" | awk -v from="$2" -v to="$3" '$0 == from { on = 1; next } to != "" && $0 == to { on = 0 } on { print }'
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
# design records, in the section "The typed plugin layer", the rows of make
# build-baseline at that pin before and after the typing, the counts of the
# slots in the layer before and after, every program measured, with 0 starting
# in the layer after, the reasoned untyped before and after, what the typing
# won back, and which figures were taken while the other sprints were open.
group_figures() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  sec=$(awk '$0 == "## The typed plugin layer" { on = 1; print; next } /^## / { on = 0 } on { print }' "$design")
  same "the design has the section" 1 "$(printf '%s\n' "$sec" | grep -c -x -F '## The typed plugin layer')"
  # the pin the figures of the design were measured at: a bump moves the Makefile's pin, not them
  live=$(sed -n 's/^SPINEL_REF *?*= *\(........\).*/\1/p' Makefile)
  pin=d6d4a5f0
  same "the Makefile names a pin" 8 "$(printf '%s' "$live" | wc -c | tr -d ' ')"
  sha=$(printf '%s\n' "$sec" | sed -n 's/^- main merged in: \([0-9a-f]\{40\}\)$/\1/p' | head -n 1)
  same "the design names the commit of main it merged" 1 "$([ -n "$sha" ] && echo 1 || echo 0)"
  if [ -n "$sha" ]; then
    holds "$sha"
    same "HEAD holds that commit" 0 "$?"
  fi
  same "the design names the pin" 1 "$([ "$(printf '%s\n' "$sec" | grep -c -F "$pin")" -gt 0 ] && echo 1 || echo 0)"
  same "the design says which figures were taken while the other sprints were open" 1 "$(printf '%s\n' "$sec" | grep -c '^- Figures taken while the other sprints were open: ')"
  num='[0-9][0-9]*'
  head='| pin | compile | cache | wall s | frontend | an_* | an_cls_facts | an_fixpoint | codegen_program | cc_compile | C bytes | widened |'
  before=$(part "$sec" 'Rows before the typing:' 'Rows after the typing:')
  after=$(part "$sec" 'Rows after the typing:' '')
  for when in before after; do
    if [ "$when" = before ]; then rows=$before; else rows=$after; fi
    same "the baseline table's head, $when the typing" 1 "$(printf '%s\n' "$rows" | grep -c -x -F "$head")"
    for compile in "one test" runner; do
      for cache in cold warm edit; do
        same "the baseline row of $pin, $compile, $cache, $when the typing" 1 "$(printf '%s\n' "$rows" | grep -c -E -e "^\| $pin \| $compile \| $cache \| $num \| $num \| $num \| $num \| $num \| $num \| $num \| $num \| $num \|\$")"
      done
    done
  done
  same "the table of the layer's slots has its head" 1 "$(printf '%s\n' "$sec" | grep -c -x -F '| pin | typing | root | widened | in the layer | made by Spinel (splat, other) | declared untyped | started by a caller elsewhere | starting in the layer |')"
  for root in $ROOTS; do
    same "$root before the typing at $pin" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^\| $pin \| before \| $root \| $num \| $num \| $num \($num, $num\) \| $num \| $num \| $num \|\$")"
    same "$root after the typing at $pin starts nothing in the layer" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^\| $pin \| after \| $root \| $num \| $num \| $num \($num, $num\) \| $num \| $num \| 0 \|\$")"
  done
  untyped=$(printf '%s\n' "$sec" | sed -n 's/^- Reasoned untyped in the layer: \([0-9][0-9]*\) before, \([0-9][0-9]*\) after$/\1 \2/p')
  same "the design counts the reasoned untyped before and after" 1 "$([ -n "$untyped" ] && echo 1 || echo 0)"
  later=$(printf '%s\n' "$sec" | sed -n 's/^- Reasoned untyped in the layer after rbs-escapes: \([0-9][0-9]*\) before, \([0-9][0-9]*\) after$/\1 \2/p')
  same "the design counts the later move after rbs-escapes" 1 "$([ -n "$later" ] && echo 1 || echo 0)"
  if [ -n "$untyped" ] && [ -n "$later" ]; then
    same "the layer held no more reasoned untyped than before, at its own change" 1 "$([ "${untyped#* }" -le "${untyped%% *}" ] && echo 1 || echo 0)"
    now=$(sh "$here/untyped_reasons.sh" count carat/plugins carat/plugin_api.rb carat.rb carat/version.rb)
    same "the reasoned untyped after the later move is the layer's count" "${later#* }" "$now"
  fi
  same "the design says what the typing won back" 1 "$(printf '%s\n' "$sec" | grep -c -E '^- Analysis won back: .*re-narrowing rounds')"
}

# group_pitfall_cause: the pitfall the key benchmark compile taught names its
# cause, a top-level method of a root (bench/keys.rb's encode) that the
# tokenizer's method shared a name with, and no builtin class (group
# pitfall-builtin holds the wording of the builtin side).
group_pitfall_cause() {
  taught=$(grep -F -e '- What typing the plugin layer taught: ' docs/spinel-notes.md)
  same "the pitfall names bench/keys.rb" 1 "$([ "$(printf '%s\n' "$taught" | grep -c -F -e 'bench/keys.rb')" -gt 0 ] && echo 1 || echo 0)"
  same "the pitfall names the top-level method" 1 "$([ "$(printf '%s\n' "$taught" | grep -c -F -e 'top-level')" -gt 0 ] && echo 1 || echo 0)"
  same "the pitfall does not blame a builtin class" 0 "$(printf '%s\n' "$taught" | grep -c -F -e 'named after a method of a builtin class')"
}

# no_compile_groups: the groups of this script that need no compile, one per
# word, which is every group but the ones that run the real toolchain.
no_compile_groups() {
  compiling=" git explorer containers finder tokens layer strict strict-bench generated-plugin "
  for g in $(sed -n 's/^    \([a-z][a-z-]*\)) group_[a-z_]* ;;$/\1/p' "$here/rbs_plugins_test.sh"); do
    case "$compiling" in *" $g "*) continue ;; esac
    printf '%s\n' "$g"
  done
}

# group_wired: each group of this script that needs no compile has a case of
# tools/tools_test.sh that runs it from the root, and so has an unknown group;
# the groups that compile with the real toolchain, which make tools-test does
# not have, are left out and run by hand.
group_wired() {
  for g in $(no_compile_groups); do
    same "tools/tools_test.sh runs rbs_plugins_test.sh $g" 1 "$(grep -c -F -e "sh tools/rbs_plugins_test.sh $g' _" tools/tools_test.sh)"
  done
  same "tools/tools_test.sh refuses an unknown group of rbs_plugins_test.sh" 1 "$(grep -c -F -e 'sh "$here/rbs_plugins_test.sh" nope' tools/tools_test.sh)"
}

# group_archived: once the plan of a change and the change are both archived,
# their directories end in the same name (2026-01-01-plan-rbs-escapes and
# 2026-01-02-rbs-escapes): escapes_file reads the one of the change, never the
# one of its plan.
group_archived() {
  tree="$work/archived"
  mkdir -p "$tree/openspec/changes/archive/2026-01-01-plan-rbs-escapes" "$tree/openspec/changes/archive/2026-01-02-rbs-escapes"
  : > "$tree/openspec/changes/archive/2026-01-01-plan-rbs-escapes/design.md"
  : > "$tree/openspec/changes/archive/2026-01-02-rbs-escapes/design.md"
  same "escapes_file picks the archive of the change, not of its plan" "openspec/changes/archive/2026-01-02-rbs-escapes/design.md" "$(cd "$tree" && escapes_file design.md)"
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
  mkdir -p "$repo/openspec/changes/rbs-plugins" "$repo/docs"
  cp "$design" "$repo/openspec/changes/rbs-plugins/design.md"
  cp Makefile "$repo/Makefile"
  cp docs/spinel-notes.md "$repo/docs/spinel-notes.md"
  git -c init.defaultBranch=main init -q "$repo"
  git -C "$repo" add -A
  git -C "$repo" -c user.name=Claude -c user.email=noreply@anthropic.com commit -q -m 'chore: seed'
  full=$(cd "$repo" && sh "$here/rbs_plugins_test.sh" figures 2>&1)
  same "a checkout with the whole history fails for a commit it does not hold" 1 "$(printf '%s\n' "$full" | grep -c -x -F 'fail: HEAD holds that commit')"
  git -C "$repo" rev-parse HEAD > "$repo/.git/shallow"
  cut=$(cd "$repo" && sh "$here/rbs_plugins_test.sh" figures 2>&1)
  same "a shallow checkout lacking the commit does not fail on it" 0 "$(printf '%s\n' "$cut" | grep -c -x -F 'fail: HEAD holds that commit')"
}

# group_pr_text: the pull request text of the change counts every task of its
# tasks.md, names the shallow group among the groups run on the final head,
# and has a Changes bullet for the fix of the shallow checkout.
group_pr_text() {
  pr=$(change_file pr.md)
  tasks=$(change_file tasks.md)
  if [ ! -f "$pr" ]; then echo "fail: $pr does not exist"; fail=1; return; fi
  count=$(grep -c -E '^- \[[ x]\] [0-9]+\.[0-9]+ ' "$tasks")
  same "the text counts every task" 1 "$(grep -c -F -e "all $count tasks confirmed" "$pr")"
  same "the text lists the shallow group among the groups run" 1 "$(grep -F -e 'Run the groups of tools/rbs_plugins_test.sh' "$pr" | grep -c -F -e 'shallow')"
  same "the text has a Changes bullet for the shallow checkout" 1 "$([ "$(part "$(cat "$pr")" '## Changes' '## Testing' | grep -c -i -e 'shallow')" -gt 0 ] && echo 1 || echo 0)"
  same "the text names the helpers script of the shallow fix" 1 "$([ "$(part "$(cat "$pr")" '## Changes' '## Testing' | grep -c -F -e 'tools/rbs_helpers_test.sh')" -gt 0 ] && echo 1 || echo 0)"
}

# group_generated_plugin: the plugin that make new-plugin writes, in a copy
# of the tree, widens no slot that starts in its own directory when a root
# that dispatches on_action to it is compiled with --warn-widen and read with
# the guard's own rule (its void on_action ends in nil, as the layer's
# plugins do, since a last expression that is a call on the host widens the
# return though it is declared void). A compile that printed no slot at all
# proves nothing, so it fails the group too.
group_generated_plugin() {
  copy="$work/generated"
  mkdir -p "$copy"
  tar -cf - --exclude=./.git --exclude=./tmp --exclude=./build . | (cd "$copy" && tar -xf -)
  git -C "$copy" init -q
  NEW_ROOT="$copy" sh "$here/new.sh" plugin probe_plugin > "$work/generated.out" 2>&1
  same "new.sh plugin wrote the plugin" 1 "$([ -f "$copy/carat/plugins/probe_plugin/plugin.rb" ] && echo 1 || echo 0)"
  cat > "$copy/probe_root.rb" <<'ROOT'
require_relative "carat/plugin_api"
require_relative "carat/plugins/probe_plugin/plugin"

plugin = Carat::Plugins::ProbePlugin::Plugin.new
context = Carat::PluginApi::Context.new(count: 0, register: "", buffer: 0, window: 0, path: "", row: 0, col: 0)
plugin.on_action("plugin.probe_plugin.run", context)
ROOT
  prefix=${PREFIX:-$(pwd)/tmp/.toolchain}
  make -s -C "$copy" widen-origins T=probe_root.rb WIDEN_DIR="$copy/widen" PREFIX="$prefix" > /dev/null 2>&1
  wlog=$(ls "$copy"/widen/*.log 2> /dev/null)
  seen=0
  [ -n "$wlog" ] && seen=$(grep -c 'widened to untyped' "$wlog")
  same "generated plugin: the compile of its root printed its slots" 1 "$([ "$seen" -gt 0 ] && echo 1 || echo 0)"
  # shellcheck disable=SC2086
  got=$(RBS_WIDEN_SCOPE="carat/plugins/probe_plugin/" sh "$here/spinel_warnings.sh" check --count-scope generated-plugin $wlog 2>&1)
  st=$?
  same "generated plugin: no slot starts in its directory" 0 "$st"
  [ "$st" -eq 0 ] || printf '%s\n' "$got" | head -n 20
}

# group_pitfall_builtin: Spinel's runtime lists an encode (String#encode), so the
# pitfall does not claim that no builtin class has one; it says the receiverless
# call has no builtin target in the class and that the clash with the top-level
# encode of bench/keys.rb is the likely cause.
group_pitfall_builtin() {
  taught=$(grep -F -e '- What typing the plugin layer taught: ' docs/spinel-notes.md)
  same "the pitfall makes no claim about every builtin class" 0 "$(printf '%s\n' "$taught" | grep -c -F -e 'no builtin class')"
  same "the pitfall says the call has no builtin target in the class" 1 "$([ "$(printf '%s\n' "$taught" | grep -c -F -e 'no builtin target in the class')" -gt 0 ] && echo 1 || echo 0)"
  same "the pitfall still names the top-level clash as the likely cause" 1 "$([ "$(printf '%s\n' "$taught" | grep -c -F -e 'so the likely cause is the clash')" -gt 0 ] && echo 1 || echo 0)"
}

# group_pr_findings: the Testing section of the pull request text reports the
# code review's findings as many as the change's [review] tasks, and names each
# task that closed one.
group_pr_findings() {
  pr=$(change_file pr.md)
  tasks=$(change_file tasks.md)
  if [ ! -f "$pr" ]; then echo "fail: $pr does not exist"; fail=1; return; fi
  count=$(grep -c -F -e '[review]' "$tasks")
  case $count in 1) word=one ;; 2) word=two ;; 3) word=three ;; 4) word=four ;; 5) word=five ;; 6) word=six ;; 7) word=seven ;; 8) word=eight ;; *) word=$count ;; esac
  testing=$(part "$(cat "$pr")" '## Testing' '## Notes')
  review=$(printf '%s\n' "$testing" | grep -F -e 'the code review')
  same "the text counts the code review's findings" 1 "$(printf '%s\n' "$review" | grep -c -F -e "$word findings")"
  for id in $(grep -F -e '[review]' "$tasks" | sed -n 's/^- \[[ x]\] \([0-9][0-9]*\.[0-9][0-9]*\) .*/\1/p'); do
    same "the text names task $id among those that closed a finding" 1 "$(printf '%s\n' "$review" | grep -c -F -e "task $id")"
  done
}

# group_notes_strict: the notes and the design say the same of the strict scope:
# no strict-rbs error is left in the layer after the widening fixes, the two
# errors of the git panel's marks and cuts having gone with their typed
# literals, so the notes do not say that nothing of the layer needed a fix.
group_notes_strict() {
  taught=$(grep -F -e '- What typing the plugin layer taught: ' docs/spinel-notes.md)
  design=$(change_file design.md)
  same "the notes do not say no signature or code needed a fix" 0 "$(printf '%s\n' "$taught" | grep -c -F -e 'needed a fix for it')"
  same "the notes say the zero holds after the widening fixes" 1 "$([ "$(printf '%s\n' "$taught" | grep -c -F -e 'after the widening fixes')" -gt 0 ] && echo 1 || echo 0)"
  same "the notes say the two errors went with the typed literals" 1 "$([ "$(printf '%s\n' "$taught" | grep -c -F -e 'went with their typed literals')" -gt 0 ] && echo 1 || echo 0)"
  strict=$(part "$(cat "$design")" '## The strict scope' '')
  same "the design's strict scope says the zero holds after the widening fixes" 1 "$([ "$(printf '%s\n' "$strict" | grep -c -F -e 'after the widening fixes')" -gt 0 ] && echo 1 || echo 0)"
  same "the design's strict scope says the two errors went with the typed literals" 1 "$([ "$(printf '%s\n' "$strict" | grep -c -F -e 'went with their typed literals')" -gt 0 ] && echo 1 || echo 0)"
}

# group_deferred_comma: the entry of the plugin layer in docs/deferred.md
# separates the list of program objects from the registry's plugin list.
group_deferred_comma() {
  entry=$(grep -F -e 'carat/plugins/explorer/node_list.rb' docs/deferred.md)
  same "the entry holds the list of program objects" 1 "$([ "$(printf '%s\n' "$entry" | grep -c -F -e 'carat/plugins/explorer/node_list.rb')" -gt 0 ] && echo 1 || echo 0)"
  same "a comma follows the list of program objects" 0 "$(printf '%s\n' "$entry" | grep -c -F -e 'node_list.rb`) the generated registry')"
  same "the registry's plugin list follows the comma" 1 "$([ "$(printf '%s\n' "$entry" | grep -c -F -e 'node_list.rb`), the generated registry')" -gt 0 ] && echo 1 || echo 0)"
}

# group_pr_groups: the Testing section of the pull request text lists, among
# the groups run on the final head, every group of this script that needs no
# compile, so the list cannot lag a group the change adds.
group_pr_groups() {
  pr=$(change_file pr.md)
  if [ ! -f "$pr" ]; then echo "fail: $pr does not exist"; fail=1; return; fi
  line=$(grep -F -e 'Run the groups of tools/rbs_plugins_test.sh' "$pr")
  list=$(printf '%s\n' "$line" | sed -n 's/^[^(]*(\([^)]*\)).*$/\1/p')
  same "the text lists the groups in parentheses" 1 "$([ -n "$list" ] && echo 1 || echo 0)"
  for g in $(no_compile_groups); do
    same "the text lists the group $g among those run" 1 "$([ "$(printf ', %s,' "$list" | grep -c -F -e ", $g,")" -gt 0 ] && echo 1 || echo 0)"
  done
}

groups=${*:-widen-scope strict-scope git explorer containers finder tokens layer strict strict-bench pitfall-cause untyped docs deferred wired figures shallow pr-text generated-plugin pitfall-builtin pr-findings notes-strict deferred-comma pr-groups archived}
for g in $groups; do
  case $g in
    widen-scope) group_widen_scope ;;
    strict-scope) group_strict_scope ;;
    git) group_git ;;
    explorer) group_explorer ;;
    containers) group_containers ;;
    finder) group_finder ;;
    tokens) group_tokens ;;
    layer) group_layer ;;
    strict) group_strict ;;
    strict-bench) group_strict_bench ;;
    pitfall-cause) group_pitfall_cause ;;
    pitfall-builtin) group_pitfall_builtin ;;
    untyped) group_untyped ;;
    docs) group_docs ;;
    deferred) group_deferred ;;
    wired) group_wired ;;
    archived) group_archived ;;
    figures) group_figures ;;
    shallow) group_shallow ;;
    pr-text) group_pr_text ;;
    pr-findings) group_pr_findings ;;
    notes-strict) group_notes_strict ;;
    deferred-comma) group_deferred_comma ;;
    pr-groups) group_pr_groups ;;
    generated-plugin) group_generated_plugin ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   rbs plugins: $groups"; fi
exit "$fail"

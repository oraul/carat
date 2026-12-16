#!/bin/sh
# Tests the typing of the use cases and the ports: both scopes of the guard
# name carat/use_cases/ and carat/ports/; no widened slot that carat's code
# controls starts in the layer and no --strict-rbs error is located there,
# for a test program compiled with the flags of the guard; the reasoned
# untyped of the layer went down; the slots left, which Spinel makes or an
# untyped caller elsewhere starts, are one entry of docs/deferred.md;
# and the design records the figures at the pin the toolchain is on.
# Usage: sh tools/rbs_use_cases_test.sh [GROUP...]   with no group, every group runs;
# groups: scope-widen wired events jobs edits handlers files scope-strict strict reasons deferred figures shallow pr-text docs
# Run from the repository root. The compiling groups use the toolchain of
# PREFIX, as the Makefile does.
set -u
here=$(cd "$(dirname "$0")" && pwd)
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-rbs-use-cases-test.XXXXXX")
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

# scope VAR: the scope variable VAR is gone from the Makefile and the guard
# fails on what starts or is located in the two paths of the layer.
scope() {
  scope_gone "$1" carat/use_cases/ carat/ports/
}

# group_scope_widen: the widening scope names the layer, so every compile
# fails on a slot that starts there.
group_scope_widen() {
  scope RBS_WIDEN_SCOPE
}

# group_scope_strict: the strict scope names the layer, so every compile
# fails on a --strict-rbs error located there.
group_scope_strict() {
  scope RBS_STRICT_SCOPE
}

# widened NAME PATHS ROOT: compile the test program ROOT as the guard does,
# with --warn-widen (once per run, whatever the groups), and read the log
# with the guard's own rule against the scope PATHS: a slot that starts
# there fails. A compile that printed no slot at all proves nothing, so it
# fails the group.
widened() {
  name=$1
  paths=$2
  root=$3
  dir="$work/widen"
  if [ ! -d "$dir" ]; then
    make -s widen-origins T="$root" WIDEN_DIR="$dir" > /dev/null 2>&1
  fi
  wlog=$(ls "$dir"/*.log 2> /dev/null)
  seen=0
  [ -n "$wlog" ] && seen=$(grep -c 'widened to untyped' "$wlog")
  same "$name: the compile of $root printed its slots" 1 "$([ "$seen" -gt 100 ] && echo 1 || echo 0)"
  # shellcheck disable=SC2086
  got=$(RBS_WIDEN_SCOPE="$paths" sh "$here/spinel_warnings.sh" check --count-scope "$name" $wlog 2>&1)
  st=$?
  same "$name: no slot starts in $paths ($root)" 0 "$st"
  [ "$st" -eq 0 ] || printf '%s\n' "$got" | head -n 40
}

# group_events: the plugin event queue and the methods that flush it, and the
# router's answers, which end in a bare return.
group_events() {
  widened events "carat/use_cases/plugins/plugin_events.rb carat/use_cases/plugins/plugin_router.rb" test/editor_motions.rb
}

# group_jobs: the program reads and jobs, which hand the process port's
# answers to the use cases, and the async port a job.
group_jobs() {
  widened jobs "carat/use_cases/plugins/program_read.rb carat/use_cases/plugins/program_job.rb carat/use_cases/plugins/git_requests.rb" test/editor_motions.rb
}

# group_edits: the buffer edits, which take a plugin's list, and the syntax
# tokens, which take the state a plugin returns.
group_edits() {
  widened edits "carat/use_cases/plugins/buffer_requests.rb carat/use_cases/plugins/plugin_syntax.rb" test/editor_motions.rb
}

# group_handlers: the key handler, the dispatcher, the ex runner, the bases
# of the handlers, the completion popup, and the match tally, whose
# methods end in a bare return or a modifier, and whose handlers answer a
# mix of an Outcome and the raising base's nil.
group_handlers() {
  widened handlers "carat/use_cases/handle_key.rb carat/use_cases/dispatcher.rb carat/use_cases/ex/execute_ex.rb carat/use_cases/ex/ex_handler.rb carat/use_cases/actions/action_handler.rb carat/use_cases/completion/open_completion_popup.rb carat/use_cases/completion/show_completion.rb carat/use_cases/concerns/reporting.rb carat/use_cases/search/jump_to_match.rb" test/editor_motions.rb
}

# group_files: where the file port's answers (a text, a path, a list of
# names) and the completion port's documentation text cross into the use
# cases: a family of a driver, a double, and a raising base answers
# untyped, so each answer is converted, or read through a typed method,
# where it is taken.
group_files() {
  widened files "carat/use_cases/plugins/file_requests.rb carat/use_cases/files/rename_path.rb carat/use_cases/files/open_file.rb carat/use_cases/files/delete_path.rb carat/use_cases/files/list_tree.rb carat/use_cases/complete_command_line.rb carat/use_cases/completion/show_completion_docs.rb" test/editor_motions.rb
}

# group_strict: no --strict-rbs error is located in the layer, for a test
# program compiled with the flags of the guard: the compile Spinel refuses for
# an error, whose log holds them all, is read with the guard's own rule
# against the two paths. A log with no error at all would prove nothing when
# the compile did not run, so the log must show the analysis ran to its
# fixpoint, a timing line every compile prints whether or not an error is
# left (an error line is not the proof: a clean tree prints none).
group_strict() {
  root=test/editor_motions.rb
  dir="$work/strict"
  make -s widen-origins T="$root" WIDEN_DIR="$dir" WIDEN_FLAGS='-c -O 0 --strict-rbs' > /dev/null 2>&1
  slog=$(ls "$dir"/*.log 2> /dev/null)
  seen=0
  [ -n "$slog" ] && seen=$(grep -c -e '^spinel-timing: phase=analysis_fixpoint' "$slog")
  same "strict: the compile of $root ran its checks" 1 "$([ "$seen" -gt 0 ] && echo 1 || echo 0)"
  paths="carat/use_cases/ carat/ports/"
  # shellcheck disable=SC2086
  got=$(RBS_WIDEN_SCOPE="" sh "$here/spinel_warnings.sh" check --count-scope strict $slog 2>&1)
  st=$?
  same "strict: no --strict-rbs error anywhere in the root ($root)" 0 "$st"
  [ "$st" -eq 0 ] || printf '%s\n' "$got" | head -n 40
}

# group_reasons: every untyped left in the layer's signatures carries its
# reason, the layer holds fewer than the 12 it held at 50b97154 (the merge of
# rbs-foundations), and the count test/lint.rb holds went down from the 143 of
# that commit, to what the tree has.
group_reasons() {
  bare=$(sh "$here/untyped_reasons.sh" bare carat/use_cases carat/ports 2>&1)
  same "no untyped of the layer lacks its reason" "" "$bare"
  layer=$(sh "$here/untyped_reasons.sh" count carat/use_cases carat/ports)
  same "the layer holds fewer reasoned untyped than the 12 it held" 1 "$([ "$layer" -lt 12 ] && echo 1 || echo 0)"
  held=$(sh "$here/untyped_reasons.sh" held)
  same "the held count went down from the 143 it held" 1 "$([ "$held" -lt 143 ] && echo 1 || echo 0)"
  tree=$(sh "$here/untyped_reasons.sh" count carat)
  same "the held count is the tree's ($tree)" "$tree" "$held"
}

# change_file NAME: the path of NAME in the change rbs-use-cases, open or
# archived.
change_file() {
  for dir in openspec/changes/rbs-use-cases openspec/changes/archive/*-rbs-use-cases; do
    [ -f "$dir/$1" ] && { echo "$dir/$1"; return 0; }
  done
  echo "openspec/changes/rbs-use-cases/$1"
}

# roots: the nine programs every RBS sprint measures.
roots="bin/carat.rb test/runner/run_all.rb test/domain_buffer.rb test/editor_motions.rb test/ports_async.rb test/use_cases_actions.rb test/adapters_hover.rb test/drivers_disk_files.rb test/plugins_explorer.rb"

# group_deferred: one entry of docs/deferred.md records the slots
# located in the layer that carat's code does not control or that an untyped
# caller in another sprint's paths starts, with their counts per root at the
# pin the toolchain is on, and names the callers.
group_deferred() {
  title="The slots Spinel makes and the callers that start the rest in the use cases and ports"
  body=$(awk -v t="## $title" '$0 == t { on = 1; print; next } /^## / { on = 0 } on { print }' docs/deferred.md)
  same "deferred.md holds the entry" 1 "$(printf '%s\n' "$body" | grep -c -x -F "## $title")"
  for field in From Source Heading Where "Accepted when" Entry; do
    same "the entry has its $field line" 1 "$(printf '%s\n' "$body" | grep -c "^- $field: ")"
  done
  for word in __condr __condk compile-root-cause rbs-adapters rbs-plugins rbs-domain; do
    same "the entry names $word" 1 "$([ "$(printf '%s\n' "$body" | grep -c -F -e "$word")" -gt 0 ] && echo 1 || echo 0)"
  done
  same "it holds the table's head" 1 "$(printf '%s\n' "$body" | grep -c -x -F '| pin | root | made by Spinel (splat, other) | declared untyped | started by a caller elsewhere |')"
  num='[0-9][0-9]*'
  for root in $roots; do
    same "the row of $root at d6d4a5f0" 1 "$(printf '%s\n' "$body" | grep -c -E -e "^\| d6d4a5f0 \| $root \| $num \($num, $num\) \| $num \| $num \|\$")"
  done
  same "the entry names a caller of another sprint's paths" 1 "$([ "$(printf '%s\n' "$body" | grep -c -E 'carat/(domain|adapters|drivers|plugins)/[A-Za-z0-9_/]*[.]rb')" -gt 0 ] && echo 1 || echo 0)"
  for f in $(printf '%s\n' "$body" | grep -o -E '`(carat|test|tools)/[A-Za-z0-9_./]*[.]rb`' | tr -d '`' | sort -u); do
    same "the file $f exists" 1 "$([ -f "$f" ] && echo 1 || echo 0)"
  done
}

# group_figures: main is merged in (the design names the commit of main it
# merged, which HEAD holds), the pin is the one the Makefile names, and the
# design records, in the section "The figures", the rows of make
# build-baseline at that pin before and after the typing, the counts of the
# slots located in the layer, per root, before and after (0 starting there
# and 0 strict-rbs errors located there after), the reasoned untyped before
# and after (the after counts are the tree's), the analysis seconds and the
# re-narrowing rounds the typing won back, and the figures taken while the
# other sprints were open.
group_figures() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  sec=$(awk '$0 == "## The figures" { on = 1; print; next } /^## / { on = 0 } on { print }' "$design")
  same "the design has the section" 1 "$(printf '%s\n' "$sec" | grep -c -x -F '## The figures')"
  # the pin the figures of the design were measured at: a bump moves the Makefile's pin, not them
  live=$(sed -n 's/^SPINEL_REF *?*= *\(........\).*/\1/p' Makefile)
  pin=d6d4a5f0
  same "the Makefile names a pin" 8 "$(printf '%s' "$live" | wc -c | tr -d ' ')"
  sha=$(printf '%s\n' "$sec" | sed -n 's/^- main merged in: \([0-9a-f]\{40\}\)$/\1/p' | head -n 1)
  same "the design names the commit of main it merged" 1 "$([ -n "$sha" ] && echo 1 || echo 0)"
  if [ -n "$sha" ]; then
    git merge-base --is-ancestor "$sha" HEAD 2> /dev/null
    held=$?
    # A shallow checkout (CI's) may not hold the commit's object at all: it
    # cannot be read, so it is not one HEAD lacks.
    if [ "$held" -eq 128 ] && [ "$(git rev-parse --is-shallow-repository)" = true ] && ! git cat-file -e "$sha^{commit}" 2> /dev/null; then held=0; fi
    same "HEAD holds that commit" 0 "$held"
  fi
  same "the design names the pin" 1 "$([ "$(printf '%s\n' "$sec" | grep -c -F "$pin")" -gt 0 ] && echo 1 || echo 0)"
  num='[0-9][0-9]*'
  same "the baseline table's head" 1 "$(printf '%s\n' "$sec" | grep -c -x -F '| pin | typing | compile | cache | wall s | frontend | an_* | an_cls_facts | an_fixpoint | codegen_program | cc_compile | C bytes | widened |')"
  for typing in before after; do
    for compile in "one test" runner; do
      for cache in cold warm edit; do
        same "the baseline row of $typing, $compile, $cache" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^\| $pin \| $typing \| $compile \| $cache \| $num \| $num \| $num \| $num \| $num \| $num \| $num \| $num \| $num \|\$")"
      done
    done
  done
  same "the layer table's head" 1 "$(printf '%s\n' "$sec" | grep -c -x -F '| pin | typing | root | located in the layer | starting in the layer | made by Spinel | declared untyped | started by a caller elsewhere | strict-rbs errors located | elab builds |')"
  for root in $roots; do
    same "$root after the typing starts nothing in the layer and has no strict-rbs error there" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^\| $pin \| after \| $root \| $num \| 0 \| $num \| $num \| $num \| 0 \| $num \|\$")"
    same "$root before the typing" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^\| $pin \| before \| $root \| $num \| $num \| $num \| $num \| $num \| $num \| $num \|\$")"
  done
  layer=$(sh "$here/untyped_reasons.sh" count carat/use_cases carat/ports)
  same "the design records the layer's reasoned untyped, the tree's" 1 "$(printf '%s\n' "$sec" | grep -c -x -F -e "- reasoned untyped in the layer: 12 before, $layer after")"
  tree=$(sh "$here/untyped_reasons.sh" count carat)
  # the typing of the layers merged after this one lowers the tree's count,
  # so the tree holds the count the design recorded or fewer
  same "the design records the reasoned untyped under carat" 1 "$(printf '%s\n' "$sec" | grep -c -x -F -e "- reasoned untyped under carat: 143 before, 140 after")"
  same "the tree's reasoned untyped is at most the count the design recorded" 1 "$([ "$tree" -le 140 ] && echo 1 || echo 0)"
  same "the design records the analysis seconds won back" 1 "$([ "$(printf '%s\n' "$sec" | grep -c -E "^- analysis seconds won back: ")" -gt 0 ] && echo 1 || echo 0)"
  same "the design records the re-narrowing rounds won back" 1 "$([ "$(printf '%s\n' "$sec" | grep -c -E "^- re-narrowing rounds won back: ")" -gt 0 ] && echo 1 || echo 0)"
  same "the design names the figures taken while the other sprints were open" 1 "$([ "$(printf '%s\n' "$sec" | grep -c -E "^- figures taken while the other sprints were open: ")" -gt 0 ] && echo 1 || echo 0)"
}

# group_docs: the notes say what typing the use cases and the ports taught
# and record the layer's counts before and after (the runner's, as the
# design's table has them), the map lists the test of the layer, and the
# conventions and the notes name the layer in the compile rule (no scope).
group_docs() {
  notes=docs/spinel-notes.md
  taught=$(grep -F -e '- What typing the use cases and ports taught: ' "$notes")
  same "the notes have the lesson line" 1 "$(printf '%s\n' "$taught" | grep -c .)"
  for word in 'bare `return`' 'ends in `nil`' 'pinned instance variable' 'Outcome'; do
    same "the lesson says $word" 1 "$([ "$(printf '%s\n' "$taught" | grep -c -F -e "$word")" -gt 0 ] && echo 1 || echo 0)"
  done
  figs=$(grep -F -e '- Typing the use cases and ports (carat/use_cases/, carat/ports/) at ' "$notes")
  same "the notes have the figures line" 1 "$(printf '%s\n' "$figs" | grep -c .)"
  design=$(change_file design.md)
  row=$(sed -n 's/^| [0-9a-f]* | before | test\/runner\/run_all.rb | [0-9]* | \([0-9]*\) |.*$/\1/p' "$design" | head -n 1)
  same "the design has the runner's count before" 1 "$([ -n "$row" ] && echo 1 || echo 0)"
  same "the figures line says the runner's slots starting in the layer went from $row to 0" 1 "$([ "$(printf '%s\n' "$figs" | grep -c -F -e "from $row to 0")" -gt 0 ] && echo 1 || echo 0)"
  same "the map lists the test of the layer" 1 "$(grep -c -x -F -e '- `tools/rbs_use_cases_test.sh`' docs/codebase-map.md)"
  for path in carat/use_cases/ carat/ports/; do
    row=$(grep -F -e '| `RBS_FLAGS` |' docs/conventions.md)
    same "the conventions name $path in the compile rule row" 1 "$([ "$(printf '%s\n' "$row" | grep -c -F -e "$path")" -gt 0 ] && echo 1 || echo 0)"
    guard=$(grep -F -e '- Every Spinel compile carat runs (' "$notes")
    same "the notes name $path in the compile rule bullet" 1 "$([ "$(printf '%s\n' "$guard" | grep -c -F -e "$path")" -gt 0 ] && echo 1 || echo 0)"
  done
}

# group_shallow: CI checks out a pull request with a shallow history, where a
# commit of main the design names may be absent from the object store, and the
# figures groups of this test and of the helpers test then say the same as a
# full clone does: a commit that cannot be read is not a commit HEAD lacks.
group_shallow() {
  clone="$work/shallow"
  mkdir "$clone" && git -C "$clone" init -q && git -C "$clone" fetch -q --depth=1 "$PWD" HEAD && git -C "$clone" checkout -q FETCH_HEAD
  same "the clone is shallow" true "$(git -C "$clone" rev-parse --is-shallow-repository)"
  for t in rbs_helpers_test rbs_use_cases_test; do
    out=$(cd "$clone" && sh "tools/$t.sh" figures 2>&1)
    same "the figures group of $t passes in a shallow clone" 0 "$?"
    same "the figures group of $t says ok in a shallow clone" 1 "$(printf '%s\n' "$out" | grep -c -E '^ok   ')"
  done
}

# group_pr_text: the pull request text of the change counts what tasks.md
# holds: the tasks the delivery's proof confirmed, and the issues the reviews
# and the CI run found (one task marked [review] each), read from the tasks,
# so a task added after the text was written fails here.
group_pr_text() {
  tasks=$(change_file tasks.md)
  text=$(change_file pr.md)
  total=$(grep -c -E '^- \[[ x]\] [0-9]+\.[0-9]+ ' "$tasks")
  found=$(grep -c -E '^- \[[ x]\] [0-9]+\.[0-9]+ .*\[review\] \(test: ' "$tasks")
  word=$(echo "one two three four five six seven eight nine ten" | cut -d ' ' -f "$found")
  same "the text says the proof confirmed all $total tasks" 1 "$(grep -c -F -e "confirmed all $total tasks" "$text")"
  same "the text says the reviews found $word issues" 1 "$(grep -c -F -e "found $word issues" "$text")"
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

groups=${*:-scope-widen scope-strict wired events jobs edits handlers files strict reasons deferred figures shallow pr-text docs}
for g in $groups; do
  case $g in
    scope-widen) group_scope_widen ;;
    wired) group_wired ;;
    events) group_events ;;
    jobs) group_jobs ;;
    edits) group_edits ;;
    handlers) group_handlers ;;
    files) group_files ;;
    scope-strict) group_scope_strict ;;
    strict) group_strict ;;
    reasons) group_reasons ;;
    deferred) group_deferred ;;
    figures) group_figures ;;
    shallow) group_shallow ;;
    pr-text) group_pr_text ;;
    docs) group_docs ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   rbs use cases: $groups"; fi
exit "$fail"

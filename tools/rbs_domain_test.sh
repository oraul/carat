#!/bin/sh
# Tests the RBS typing of the domain layer (the change rbs-domain): the
# design records the build-time rows and the layer's slot counts at the pin
# before and after the typing, the guard's scopes name carat/domain/, what
# the guard leaves out is one entry of docs/deferred.md, and the
# docs say it. The compile of each file group is the guard's own, through
# make test-one, and is not run here.
# Usage: sh tools/rbs_domain_test.sh [GROUP...]   with no group, every group runs;
# groups: before guard-rule scope after deferred docs strict strict-design
# queue-budget sweep-slots use-cases-figures
# Run from the repository root.
set -u
here=$(cd "$(dirname "$0")" && pwd)
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-rbs-domain-test.XXXXXX")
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

GUARD_HEAD='| pin | root | __cond0 slots of carat/domain/json.rb | counted as declared untyped |'

# group_guard_rule: the design records, in the section "The guard's rule for a
# reasoned untyped parameter", the rule (a located chain whose only note
# passes an untyped parameter on untraced, the parameter's signature saying
# untyped with a reason), the four __cond0 slots of carat/domain/json.rb it
# counts as declared untyped (write, write_array, write_object, write_string,
# the last one's note a transient of the same parameter), the two entry points
# whose reason it relies on, and for each root measured at d6d4a5f0 how many
# slots there were and how many the rule counted.
group_guard_rule() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  sec=$(section "$design" "The guard's rule for a reasoned untyped parameter")
  same "the design has the section" 1 "$(printf '%s\n' "$sec" | grep -c -x -F "## The guard's rule for a reasoned untyped parameter")"
  for word in "\`write\`" "\`write_array\`" "\`write_object\`" "\`write_string\`" Json.generate Json.pretty_generate "JSON values are genuinely mixed" transient "declared untyped" "a chain from a parameter with no reasoned untyped still fails"; do
    same "the section names $word" 1 "$([ "$(printf '%s\n' "$sec" | grep -c -F -e "$word")" -gt 0 ] && echo 1 || echo 0)"
  done
  same "the table's head" 1 "$(printf '%s\n' "$sec" | grep -c -x -F "$GUARD_HEAD")"
  num='[0-9][0-9]*'
  for root in $ROOTS; do
    same "the row of $root" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^\| d6d4a5f0 \| $root \| $num \| $num \|\$")"
  done
}

# make_var NAME: the value of the Makefile variable NAME.
make_var() {
  make -pn 2> /dev/null | sed -n "s/^$1 *[:?]*= *//p" | head -n 1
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

# group_scope: the widening scope of the guard names the layer whole, the
# directory carat/domain/, and no single file of it (each file of the groups
# before it was added by its own task and the directory replaces them), and
# no slot starts in the layer for bin/carat.rb, the test runner, and a test
# program. The compiles run only when the Makefile line is right.
group_scope() {
  scope_gone RBS_WIDEN_SCOPE carat/domain/
  [ "$fail" -eq 0 ] || return
  starts domain-bin carat/domain/ bin/carat.rb
  starts domain-runner carat/domain/ test/runner/run_all.rb
  starts domain-test carat/domain/ test/domain_buffer.rb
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

AFTER_HEAD='| pin | typing | root | widened | located in the layer | made by Spinel (splat, other) | declared untyped | started by a caller elsewhere | starting in the layer |'

# group_after: the design records, in the section "Figures after the typing",
# the commit of main it merged (which HEAD holds), the rows of make
# build-baseline at the pin after the typing, the slots of the layer for each
# root measured with 0 starting in it, the reasoned untyped of the layer
# before and after (the count of the tree), what the typing won back with the
# analysis seconds and the runner's re-narrowing rounds, and which figures
# were taken while the other sprints were open.
group_after() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  sec=$(section "$design" "Figures after the typing")
  same "the design has the section" 1 "$(printf '%s\n' "$sec" | grep -c -x -F '## Figures after the typing')"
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
  same "the baseline table's head" 1 "$(printf '%s\n' "$sec" | grep -c -x -F "$BASE_HEAD")"
  baseline_rows "$sec" "$pin"
  same "the slots table's head" 1 "$(printf '%s\n' "$sec" | grep -c -x -F "$AFTER_HEAD")"
  num='[0-9][0-9]*'
  for root in $ROOTS; do
    same "$root after the typing starts nothing in the layer" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^\| $pin \| after \| $root \| $num \| $num \| $num \($num, $num\) \| $num \| $num \| 0 \|\$")"
  done
  untyped=$(printf '%s\n' "$sec" | sed -n 's/^- Reasoned untyped in the layer: \([0-9][0-9]*\) before, \([0-9][0-9]*\) after$/\1 \2/p')
  same "the design counts the reasoned untyped before and after" 1 "$([ -n "$untyped" ] && echo 1 || echo 0)"
  if [ -n "$untyped" ]; then
    same "the layer holds no more reasoned untyped than before" 1 "$([ "${untyped#* }" -le "${untyped%% *}" ] && echo 1 || echo 0)"
    now=$(sh "$here/untyped_reasons.sh" count carat/domain)
    same "the reasoned untyped after is the layer's count" "${untyped#* }" "$now"
  fi
  same "the design says what the typing won back, with the rounds" 1 "$(printf '%s\n' "$sec" | grep -c -E '^- Analysis won back: .*re-narrowing rounds')"
  same "the design gives the analysis seconds of the runner before and after" 1 "$(printf '%s\n' "$sec" | grep -c -E '^- Analysis won back: .* s .*runner')"
}

# entry TITLE: the lines of the entry of docs/deferred.md headed TITLE.
entry() {
  awk -v h="## $1" '$0 == h { on = 1; print; next } /^## / { on = 0 } on { print }' docs/deferred.md
}

# group_deferred: what the typing leaves is one entry of docs/deferred.md,
# for compile-root-cause and for the sprints that own the callers that start
# the rest: the slots Spinel makes (the splat parameters __condr and __condk
# and the other slots no signature can name), the slots of a signature that
# says untyped (the JSON value, the parsed manifest), and the ones an untyped
# caller elsewhere starts, with their counts per root at the pin, every file
# it names present.
group_deferred() {
  title="The slots Spinel makes and the callers that start the rest in the domain layer"
  body=$(entry "$title")
  same "deferred.md holds the entry" 1 "$(printf '%s\n' "$body" | grep -c -x -F "## $title")"
  for field in From Source Heading Where "Accepted when" Entry; do
    same "the entry has its $field line" 1 "$(printf '%s\n' "$body" | grep -c "^- $field: ")"
  done
  for word in __condr __condk __cond0 compile-root-cause rbs-use-cases rbs-adapters carat/domain/json.rb "JSON values are genuinely mixed"; do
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

# group_docs: docs/conventions.md and docs/spinel-notes.md say the compile
# rule holds the layer (no scope: the whole program), docs/spinel-notes.md says what typing it taught (a
# void method ends in nil, the typed SearchMatch, the reasoned untyped
# parameter of the JSON writer) and gives the figures at the pin,
# docs/codebase-map.md names the notes in the Rules line of each group of the
# layer, and docs/queue-feature.md says the sprint typed the layer.
group_docs() {
  row=$(grep -F -e '| `RBS_FLAGS` |' docs/conventions.md)
  scope=$(grep -F -e '- Every Spinel compile carat runs (' docs/spinel-notes.md)
  same "docs/conventions.md names carat/domain/ in the compile rule row" 1 "$(printf '%s\n' "$row" | grep -c -F -e '`carat/domain/`')"
  same "docs/spinel-notes.md names carat/domain/ in the compile rule line" 1 "$(printf '%s\n' "$scope" | grep -c -F -e '`carat/domain/`')"
  taught=$(grep -F -e '- What typing the domain layer taught: ' docs/spinel-notes.md)
  same "docs/spinel-notes.md says what typing the domain layer taught" 1 "$(printf '%s\n' "$taught" | grep -c .)"
  for word in nil SearchMatch __cond0 "-> void"; do
    same "what typing the domain layer taught names $word" 1 "$([ "$(printf '%s\n' "$taught" | grep -c -F -e "$word")" -gt 0 ] && echo 1 || echo 0)"
  done
  # the pin the figures of the design were measured at: a bump moves the Makefile's pin, not them
  pin=d6d4a5f0
  figures=$(grep -F -e '- Typing the domain layer (' docs/spinel-notes.md)
  same "docs/spinel-notes.md gives the figures of the domain layer at the pin" 1 "$([ "$(printf '%s\n' "$figures" | grep -c -F -e "$pin")" -gt 0 ] && echo 1 || echo 0)"
  rules=$(awk '/^## Entities$/ { on = 1; next } on && /^## / { on = 0 } on && /^Rules: / { print }' docs/codebase-map.md)
  total=$(printf '%s\n' "$rules" | grep -c .)
  named=$(printf '%s\n' "$rules" | grep -c -F -e 'docs/spinel-notes.md, What typing the domain layer taught')
  same "every group of the Entities layer names the notes in its Rules line" "$total" "$named"
  same "the Entities layer has groups" 1 "$([ "$total" -gt 0 ] && echo 1 || echo 0)"
  queue=$(grep -F -e 'Build time (T2 user requests' docs/queue-feature.md)
  same "docs/queue-feature.md says the domain layer is typed" 1 "$([ "$(printf '%s\n' "$queue" | grep -c -F -e 'rbs-domain typed carat/domain/')" -gt 0 ] && echo 1 || echo 0)"
}

# group_strict: the strict scope of the guard names the layer whole, the
# directory carat/domain/ (so a compile fails on a strict-rbs error located
# there), and no --strict-rbs error is located there for bin/carat.rb, the
# runner, and two test programs. Each root is compiled with --strict-rbs as
# the guard's compile is (Spinel refuses the compile for an error and its log
# holds them all), and the log is read with the guard's own rule against the
# guard's rule, which fails an error wherever it is located. An error a call elsewhere raises against a
# signature of the layer is located at the call, so it belongs to that
# layer's sprint and is recorded by the group strict-design. A compile that
# never ran proves nothing, so it fails the group. The compiles run only when
# the Makefile line is right.
group_strict() {
  scope_gone RBS_STRICT_SCOPE carat/domain/
  [ "$fail" -eq 0 ] || return
  for root in $ROOTS; do
    name=$(printf '%s' "$root" | tr '/.' '__')
    make -s widen-origins T="$root" WIDEN_DIR="$work/strict-$name" WIDEN_FLAGS='-c -O 0 --strict-rbs' > /dev/null 2>&1 &
  done
  wait
  for root in $ROOTS; do
    name=$(printf '%s' "$root" | tr '/.' '__')
    slog=$(ls "$work/strict-$name"/*.log 2> /dev/null)
    ran=0
    [ -n "$slog" ] && ran=$(grep -c 'phase=frontend' "$slog")
    same "strict: the compile of $root ran" 1 "$([ "$ran" -gt 0 ] && echo 1 || echo 0)"
    # shellcheck disable=SC2086
    got=$(RBS_WIDEN_SCOPE="" sh "$here/spinel_warnings.sh" check --count-scope "strict $root" $slog 2>&1)
    st=$?
    same "strict: no --strict-rbs error anywhere in the root ($root)" 0 "$st"
    [ "$st" -eq 0 ] || printf '%s\n' "$got" | head -n 40
  done
}

STRICT_HEAD='| pin | typing | root | strict-rbs errors printed | located in the layer | naming a signature of the layer |'

# group_strict_design: the design records, in the section "The strict scope",
# the strict-rbs errors of the compiles with --strict-rbs for each root
# measured, before the typing and after it: how many distinct errors were
# printed, how many are located in the layer (none), and how many name a
# signature of the layer though a call elsewhere raises them (the call of
# LineDelta.change in the gateway, left to rbs-adapters), the scope that
# names the layer, and that no signature of the layer was wrong.
group_strict_design() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  sec=$(section "$design" "The strict scope")
  same "the design has the section" 1 "$(printf '%s\n' "$sec" | grep -c -x -F '## The strict scope')"
  for word in RBS_STRICT_SCOPE "carat/domain/" LineDelta.change carat/domain/line_delta.rb carat/adapters/json_rpc_language_gateway.rb rbs-adapters "located at the call" "no signature of the layer was wrong"; do
    same "the section names $word" 1 "$([ "$(printf '%s\n' "$sec" | grep -c -F -e "$word")" -gt 0 ] && echo 1 || echo 0)"
  done
  same "the table's head" 1 "$(printf '%s\n' "$sec" | grep -c -x -F "$STRICT_HEAD")"
  num='[0-9][0-9]*'
  for typing in before after; do
    for root in $ROOTS; do
      same "the $typing row of $root has no error located in the layer" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^\| d6d4a5f0 \| $typing \| $root \| $num \| 0 \| $num \|\$")"
    done
  done
}

# group_queue_budget: the line of docs/queue-feature.md that says the sprint
# typed the layer fits the feature lane's budget of 6976 bytes with the rest
# of the file, as the group queue of tools/widen_origins_test.sh holds it.
group_queue_budget() {
  size=$(wc -c < docs/queue-feature.md | tr -d ' ')
  same "docs/queue-feature.md is within the feature lane's budget" 1 "$([ "$size" -le 6976 ] && echo 1 || echo 0)"
  queue=$(grep -F -e 'Build time (T2 user requests' docs/queue-feature.md)
  same "the build time line still says the domain layer is typed" 1 "$([ "$(printf '%s\n' "$queue" | grep -c -F -e 'rbs-domain typed carat/domain/')" -gt 0 ] && echo 1 || echo 0)"
}

# group_sweep_slots: the backlog sweep's group buffer-list-slots reads the
# helper the typing of the layer renamed, keep_views(page, out), which fills
# the list it is handed, as close_tab and close_window call it.
group_sweep_slots() {
  same "BufferList defines keep_views(page, out)" 1 "$(grep -c -F -e 'def keep_views(page, out)' carat/domain/buffer_list.rb)"
  got=$(sh "$here/backlog_sweep_test.sh" buffer-list-slots 2>&1)
  st=$?
  same "the backlog sweep's buffer-list-slots group passes" 0 "$st"
  [ "$st" -eq 0 ] || printf '%s\n' "$got" | head -n 10
}

# group_use_cases_figures: the figures group of tools/rbs_use_cases_test.sh
# holds the tree's reasoned untyped to the count its design recorded or below
# (the typing of another layer, this one, lowers the tree's count after that
# design was written), so it passes with the domain layer typed.
group_use_cases_figures() {
  got=$(sh "$here/rbs_use_cases_test.sh" figures 2>&1)
  st=$?
  same "the figures group of rbs_use_cases_test passes" 0 "$st"
  [ "$st" -eq 0 ] || printf '%s\n' "$got" | head -n 10
}

groups=${*:-before guard-rule scope after deferred docs strict strict-design queue-budget sweep-slots use-cases-figures}
for g in $groups; do
  case $g in
    before) group_before ;;
    guard-rule) group_guard_rule ;;
    scope) group_scope ;;
    after) group_after ;;
    deferred) group_deferred ;;
    docs) group_docs ;;
    strict) group_strict ;;
    strict-design) group_strict_design ;;
    queue-budget) group_queue_budget ;;
    sweep-slots) group_sweep_slots ;;
    use-cases-figures) group_use_cases_figures ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   rbs domain: $groups"; fi
exit "$fail"

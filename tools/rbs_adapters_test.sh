#!/bin/sh
# Tests the typed adapters and drivers: the guard's widening scope names
# carat/adapters/ and carat/drivers/ whole, and no widened slot that carat's
# code controls starts in them, for a compile of bin/carat.rb, of the test
# runner, and of each test program measured, with the flags of the guard; the
# design records the figures at the pin main names; and what the typing leaves
# in the two directories, which Spinel makes or an untyped caller elsewhere
# starts, is one entry of docs/sprints/deferred.md. The strict group holds the
# same for the guard's strict scope: it names the two directories whole, and no
# --strict-rbs error is located in them for any root measured; the strict-figures
# group holds the design to the errors and the reasoned untyped it records.
# Usage: sh tools/rbs_adapters_test.sh [GROUP...]   with no group, every group runs;
# groups: scopes deferred figures strict strict-figures blank-ends
#         wired-blank-ends wired-recorded blank-ends-comment map-order
#         comment-block drain-queue publish-open wired-publish-open sprint-tags
#         wired-sprint-tags shallow-ancestry wired-shallow-ancestry pr-text
#         wired-pr-text use-cases-strict pr-rounds cases-comment pr-trailer
# Run from the repository root. The compiling group uses the toolchain of
# PREFIX, as the Makefile does.
set -u
here=$(cd "$(dirname "$0")" && pwd)
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-rbs-adapters-test.XXXXXX")
trap 'rm -rf "$work"' EXIT

roots='bin/carat.rb test/runner/run_all.rb test/domain_buffer.rb test/editor_motions.rb test/ports_async.rb test/use_cases_actions.rb test/adapters_hover.rb test/drivers_disk_files.rb test/plugins_explorer.rb'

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

# starts NAME ROOT: compile ROOT as the guard does, with --warn-widen, and
# read the log with the guard's own rule against the scope of the two
# directories: a slot that starts there fails. A compile that printed no slot
# at all proves nothing, so it fails the group.
starts() {
  name=$1
  root=$2
  dir="$work/$name"
  make -s widen-origins T="$root" WIDEN_DIR="$dir" > /dev/null 2>&1
  log=$(ls "$dir"/*.log 2> /dev/null)
  seen=0
  [ -n "$log" ] && seen=$(grep -c 'widened to untyped' "$log")
  same "$name: the compile of $root printed its slots" 1 "$([ "$seen" -gt 100 ] || [ "$root" = bin/carat.rb ] && echo 1 || echo 0)"
  # shellcheck disable=SC2086
  got=$(RBS_WIDEN_SCOPE="carat/adapters/ carat/drivers/" RBS_STRICT_SCOPE="" sh "$here/spinel_warnings.sh" check "$name" $log 2>&1)
  st=$?
  same "$name: no slot starts in carat/adapters/ or carat/drivers/ ($root)" 0 "$st"
  [ "$st" -eq 0 ] || printf '%s\n' "$got" | head -n 40
}

# group_scopes: the widening scope names the two directories, each once, and
# no file inside them, then every root measured starts nothing there.
group_scopes() {
  val=$(make_var RBS_WIDEN_SCOPE)
  for path in carat/adapters/ carat/drivers/; do
    same "RBS_WIDEN_SCOPE names $path" 1 "$(printf '%s\n' "$val" | tr ' ' '\n' | grep -c -x -F "$path")"
  done
  same "RBS_WIDEN_SCOPE names no file of the two directories" 0 "$(printf '%s\n' "$val" | tr ' ' '\n' | grep -c -E '^carat/(adapters|drivers)/.')"
  [ "$fail" -eq 0 ] || return 0
  for root in $roots; do
    starts "$(printf '%s' "$root" | tr '/.' '__')" "$root"
  done
}

# strict_errors NAME ROOT: compile ROOT as the guard does, with --strict-rbs
# (and -c, so no C is compiled), and read the log with the guard's own rule
# against the strict scope of the two directories: an error located there
# fails. Spinel refuses a compile that holds an error anywhere and prints
# only the errors, so the log is what is read; an empty log proves nothing and
# fails the group.
strict_errors() {
  name=$1
  root=$2
  dir="$work/$name"
  make -s widen-origins T="$root" WIDEN_DIR="$dir" WIDEN_FLAGS="-c -O 0 --warn-widen --strict-rbs" > /dev/null 2>&1
  log=$(ls "$dir"/*.log 2> /dev/null)
  seen=0
  [ -n "$log" ] && seen=$(wc -c < "$log" | tr -d ' ')
  same "$name: the compile of $root printed a log" 1 "$([ "$seen" -gt 0 ] && echo 1 || echo 0)"
  # shellcheck disable=SC2086
  got=$(RBS_WIDEN_SCOPE="" RBS_STRICT_SCOPE="carat/adapters/ carat/drivers/" sh "$here/spinel_warnings.sh" check "$name" $log 2>&1)
  st=$?
  same "$name: no --strict-rbs error is located in carat/adapters/ or carat/drivers/ ($root)" 0 "$st"
  [ "$st" -eq 0 ] || printf '%s\n' "$got" | head -n 40
}

# group_strict: the strict scope names the two directories, each once, and no
# file inside them, then every root measured has no --strict-rbs error
# located there.
group_strict() {
  val=$(make_var RBS_STRICT_SCOPE)
  for path in carat/adapters/ carat/drivers/; do
    same "RBS_STRICT_SCOPE names $path" 1 "$(printf '%s\n' "$val" | tr ' ' '\n' | grep -c -x -F "$path")"
  done
  same "RBS_STRICT_SCOPE names no file of the two directories" 0 "$(printf '%s\n' "$val" | tr ' ' '\n' | grep -c -E '^carat/(adapters|drivers)/.')"
  [ "$fail" -eq 0 ] || return 0
  for root in $roots; do
    strict_errors "strict_$(printf '%s' "$root" | tr '/.' '__')" "$root"
  done
}

# group_strict_figures: the design records, in the section "The strict adapters
# and drivers", the --strict-rbs errors of each root measured at the pin before
# and after the fixes (0 located in the two directories after, the others
# counted and not the layer's), and the reasoned untyped of the two
# directories, which did not go up, none bare; the notes record the fixes.
group_strict_figures() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  sec=$(awk '$0 == "## The strict adapters and drivers" { on = 1; print; next } /^## / { on = 0 } on { print }' "$design")
  same "the design has the section" 1 "$(printf '%s\n' "$sec" | grep -c -x -F '## The strict adapters and drivers')"
  pin=$(sed -n 's/^SPINEL_REF *?*= *\(........\).*/\1/p' Makefile)
  same "the design names the pin" 1 "$([ "$(printf '%s\n' "$sec" | grep -c -F "$pin")" -gt 0 ] && echo 1 || echo 0)"
  same "the table of the errors has its head" 1 "$(printf '%s\n' "$sec" | grep -c -x -F '| pin | typing | root | --strict-rbs errors | located in the layer | located elsewhere |')"
  num='[0-9][0-9]*'
  for root in $roots; do
    same "$root before the fixes at $pin" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^\| $pin \| before \| $root \| $num \| $num \| $num \|\$")"
    same "$root after the fixes at $pin has no error located in the layer" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^\| $pin \| after \| $root \| $num \| 0 \| $num \|\$")"
  done
  bad=$(printf '%s\n' "$sec" | awk -F' [|] ' '$1 == "| '"$pin"'" && ($2 == "before" || $2 == "after") { if ($4 + 0 != $5 + $6) print $2, $3 }')
  same "every row's errors are the ones in the layer and the ones elsewhere" "" "$bad"
  line=$(printf '%s\n' "$sec" | sed -n 's/^- reasoned untyped in carat\/adapters\/ and carat\/drivers\/ (strict): \([0-9][0-9]*\) before, \([0-9][0-9]*\) after$/\1 \2/p' | head -n 1)
  same "the design counts the reasoned untyped before and after the fixes" 1 "$([ -n "$line" ] && echo 1 || echo 0)"
  if [ -n "$line" ]; then
    before=${line% *}
    after=${line#* }
    same "the reasoned untyped did not go up" 1 "$([ "$after" -le "$before" ] && echo 1 || echo 0)"
    same "the reasoned untyped after is the count the tree has" "$after" "$(sh "$here/untyped_reasons.sh" count carat/adapters carat/drivers)"
  fi
  sh "$here/untyped_reasons.sh" bare carat/adapters carat/drivers > /dev/null 2>&1
  same "no untyped of the two directories is bare" 0 "$?"
  same "the notes record the fixes of the adapters and the drivers" 1 "$([ "$(grep -c -F -e 'Fixing the signatures of the adapters and the drivers' docs/spinel-notes.md)" -gt 0 ] && echo 1 || echo 0)"
}

# entry TITLE: the lines of the entry of docs/sprints/deferred.md headed TITLE.
entry() {
  awk -v h="## $1" '$0 == h { on = 1; print; next } /^## / { on = 0 } on { print }' docs/sprints/deferred.md
}

# group_deferred: what the typing leaves is one entry of docs/sprints/deferred.md,
# for compile-root-cause and for the sprints that own the callers: the slots
# Spinel makes (the splat parameters __condr and __condk and the other slots no
# signature can name), the slots of a signature that says untyped, and the
# ones an untyped caller elsewhere starts, with their counts per root at the
# pin, every file it names present.
group_deferred() {
  title="The slots Spinel makes and the callers that start the rest in the adapters and the drivers"
  body=$(entry "$title")
  same "deferred.md holds the entry" 1 "$(printf '%s\n' "$body" | grep -c -x -F "## $title")"
  for field in From Source Heading Where "Accepted when" Entry; do
    same "the entry has its $field line" 1 "$(printf '%s\n' "$body" | grep -c "^- $field: ")"
  done
  for word in __condr __condk compile-root-cause rbs-strict rbs-use-cases rbs-plugins; do
    same "the entry names $word" 1 "$([ "$(printf '%s\n' "$body" | grep -c -F -e "$word")" -gt 0 ] && echo 1 || echo 0)"
  done
  same "it holds the table's head" 1 "$(printf '%s\n' "$body" | grep -c '^| pin | root | made by Spinel | declared untyped | started by a caller elsewhere |$')"
  num='[0-9][0-9]*'
  for root in $roots; do
    same "the row of $root at d6d4a5f0" 1 "$(printf '%s\n' "$body" | grep -c -E -e "^\| d6d4a5f0 \| $root \| $num \| $num \| $num \|\$")"
  done
  # the counts are the design's rows after the typing, once (the section of
  # the typed adapters: the strict section has rows of its own)
  design=$(change_file design.md)
  typed=$(awk '$0 == "## The typed adapters and drivers" { on = 1; print; next } /^## / { on = 0 } on { print }' "$design")
  for root in $roots; do
    want=$(printf '%s\n' "$typed" | awk -F' [|] ' -v root="$root" '$1 == "| d6d4a5f0" && $2 == "after" && $3 == root { print $5 " | " $6 " | " $7 }')
    got=$(printf '%s\n' "$body" | sed -n "s/^| d6d4a5f0 | $(printf '%s' "$root" | sed 's/[./]/[&]/g') | \(.*\) |\$/\1/p")
    same "the row of $root is the design's row after the typing" "$want" "$got"
  done
  for f in $(printf '%s\n' "$body" | grep -o -E '`(carat|test|tools)/[A-Za-z0-9_./]*[.]rb`' | tr -d '`' | sort -u); do
    same "the file $f exists" 1 "$([ -f "$f" ] && echo 1 || echo 0)"
  done
}

# change_file NAME: the path of NAME in the change rbs-adapters, open or
# archived.
change_file() {
  for dir in openspec/changes/rbs-adapters openspec/changes/archive/*-rbs-adapters; do
    [ -f "$dir/$1" ] && { echo "$dir/$1"; return 0; }
  done
  echo "openspec/changes/rbs-adapters/$1"
}

# holds_commit SHA: 0 when HEAD holds the commit. A shallow clone that cut the
# history short of it (CI checks out two commits) cannot say, and passes; a
# whole clone fails for a commit it does not hold.
holds_commit() {
  git merge-base --is-ancestor "$1" HEAD 2> /dev/null && return 0
  [ "$(git rev-parse --is-shallow-repository 2> /dev/null)" = true ] || return 1
  git cat-file -e "$1^{commit}" 2> /dev/null && return 1
  return 0
}

# group_figures: main is merged in (the design names the commit of main it
# merged, which HEAD holds), the pin is the one the Makefile names, and the
# design records, in the section "The typed adapters and drivers", the rows of
# make build-baseline at that pin before and after the typing, the slots of
# the two directories per root before and after (0 starting there after,
# every root measured), and the reasoned untyped of the two directories,
# which did not go up.
group_figures() {
  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  sec=$(awk '$0 == "## The typed adapters and drivers" { on = 1; print; next } /^## / { on = 0 } on { print }' "$design")
  same "the design has the section" 1 "$(printf '%s\n' "$sec" | grep -c -x -F '## The typed adapters and drivers')"
  pin=$(sed -n 's/^SPINEL_REF *?*= *\(........\).*/\1/p' Makefile)
  same "the Makefile names a pin" 8 "$(printf '%s' "$pin" | wc -c | tr -d ' ')"
  sha=$(printf '%s\n' "$sec" | sed -n 's/^- main merged in: \([0-9a-f]\{40\}\)$/\1/p' | head -n 1)
  same "the design names the commit of main it merged" 1 "$([ -n "$sha" ] && echo 1 || echo 0)"
  if [ -n "$sha" ]; then
    holds_commit "$sha"
    same "HEAD holds that commit" 0 "$?"
  fi
  same "the design names the pin" 1 "$([ "$(printf '%s\n' "$sec" | grep -c -F "$pin")" -gt 0 ] && echo 1 || echo 0)"
  num='[0-9][0-9]*'
  same "the baseline table's head" 1 "$(printf '%s\n' "$sec" | grep -c -x -F '| pin | typing | compile | cache | wall s | frontend | an_* | an_cls_facts | an_fixpoint | codegen_program | cc_compile | C bytes | widened |')"
  for typing in before after; do
    for compile in "one test" runner; do
      for cache in cold warm edit; do
        same "the baseline row of $pin, $typing, $compile, $cache" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^\| $pin \| $typing \| $compile \| $cache \| $num \| $num \| $num \| $num \| $num \| $num \| $num \| $num \| $num \|\$")"
      done
    done
  done
  same "the table of the slots has its head" 1 "$(printf '%s\n' "$sec" | grep -c -x -F '| pin | typing | root | located in the layer | made by Spinel | declared untyped | started by a caller elsewhere | starting in the layer | analysis ms | re-narrowing rounds |')"
  for root in $roots; do
    same "$root before the typing at $pin" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^\| $pin \| before \| $root \| $num \| $num \| $num \| $num \| $num \| $num \| $num \|\$")"
    same "$root after the typing at $pin starts nothing in the layer" 1 "$(printf '%s\n' "$sec" | grep -c -E -e "^\| $pin \| after \| $root \| $num \| $num \| $num \| $num \| 0 \| $num \| $num \|\$")"
  done
  line=$(printf '%s\n' "$sec" | sed -n 's/^- reasoned untyped in carat\/adapters\/ and carat\/drivers\/: \([0-9][0-9]*\) before, \([0-9][0-9]*\) after$/\1 \2/p' | head -n 1)
  same "the design counts the reasoned untyped before and after" 1 "$([ -n "$line" ] && echo 1 || echo 0)"
  if [ -n "$line" ]; then
    before=${line% *}
    after=${line#* }
    same "the reasoned untyped did not go up" 1 "$([ "$after" -le "$before" ] && echo 1 || echo 0)"
    now=$(sh "$here/untyped_reasons.sh" count carat/adapters carat/drivers)
    same "the reasoned untyped after is the count the tree has" "$after" "$now"
    same "UNTYPED_REASONS of test/lint.rb holds the count the tree has" "$(sh "$here/untyped_reasons.sh" count carat)" "$(sh "$here/untyped_reasons.sh" held)"
  fi
  same "the notes record the typing of the adapters and the drivers" 1 "$([ "$(grep -c -F -e 'Typing the adapters and the drivers' docs/spinel-notes.md)" -gt 0 ] && echo 1 || echo 0)"
}

# group_blank_ends: no file of carat/adapters/ or carat/drivers/ leaves a
# blank line before an end line, as a method moved out of the end of a class
# leaves one.
group_blank_ends() {
  found=$(find carat/adapters carat/drivers -name '*.rb' | LC_ALL=C sort | while IFS= read -r file; do
    awk -v file="$file" '/^[ \t]*end[ \t]*$/ && blank { print file ":" NR ": a blank line before end" } { blank = ($0 ~ /^[ \t]*$/) }' "$file"
  done)
  same "no blank line is left before an end line in the two directories" "" "$found"
}

# group_wired_blank_ends: tools/tools_test.sh runs the group blank-ends of
# this test from the root.
group_wired_blank_ends() {
  same "tools/tools_test.sh runs rbs_adapters_test.sh blank-ends" 1 "$(grep -c -F -e "sh tools/rbs_adapters_test.sh blank-ends' _" tools/tools_test.sh)"
}

# group_wired_recorded: tools/tools_test.sh runs the group recorded of
# tools/untyped_reasons_test.sh from the root.
group_wired_recorded() {
  same "tools/tools_test.sh runs untyped_reasons_test.sh recorded" 1 "$(grep -c -F -e "sh tools/untyped_reasons_test.sh recorded' _" tools/tools_test.sh)"
}

# comment_above NAME FILE: the contiguous comment lines right above the
# function NAME of FILE, none of an earlier block.
comment_above() {
  awk -v name="$1" '/^#/ { buf = buf $0 "\n"; next } index($0, name "() {") == 1 { printf "%s", buf; exit } { buf = "" }' "$2"
}

# group_blank_ends_comment: the comment above group_blank_ends names no check
# of origin/main, which the group never reads.
group_blank_ends_comment() {
  block=$(comment_above group_blank_ends tools/rbs_adapters_test.sh)
  same "the comment of group_blank_ends names no origin/main" 0 "$(printf '%s\n' "$block" | grep -c -F 'origin/main')"
}

# group_map_order: the list of tool tests in docs/codebase-map.md names
# tools/rbs_adapters_test.sh before tools/rbs_guard_test.sh.
group_map_order() {
  adapters=$(grep -n -F -x -e '- `tools/rbs_adapters_test.sh`' docs/codebase-map.md | head -n 1 | cut -d: -f1)
  guard=$(grep -n -F -x -e '- `tools/rbs_guard_test.sh`' docs/codebase-map.md | head -n 1 | cut -d: -f1)
  same "the map names rbs_adapters_test.sh before rbs_guard_test.sh" 1 "$([ -n "$adapters" ] && [ -n "$guard" ] && [ "$adapters" -lt "$guard" ] && echo 1 || echo 0)"
}

# group_comment_block: comment_above names the contiguous comment above
# group_blank_ends, three lines, and no line of the comment before it.
group_comment_block() {
  at=$(grep -n -e '^group_blank_ends() {' tools/rbs_adapters_test.sh | head -n 1 | cut -d: -f1)
  top=$at
  while [ "$top" -gt 1 ] && sed -n "$((top - 1))p" tools/rbs_adapters_test.sh | grep -q -e '^#'; do
    top=$((top - 1))
  done
  want=$(sed -n "${top},$((at - 1))p" tools/rbs_adapters_test.sh)
  got=$(comment_above group_blank_ends tools/rbs_adapters_test.sh 2> /dev/null)
  same "comment_above answers the comment above group_blank_ends only" "$want" "$got"
}

# method_body NAME FILE: the lines of the method NAME of FILE, from its def
# line to the end line at the same indent.
method_body() {
  awk -v name="$1" '
    !on && $0 ~ ("^ *def " name "[( ]") { on = 1; match($0, /^ */); indent = RLENGTH }
    on { print }
    on && $0 ~ ("^ {" indent "}end$") { exit }
  ' "$2"
}

# group_drain_queue: the writer thread never reads the runner's shared list of
# outboxes: spawn hands its own local queue to write_input, which hands it to
# the thread through the block, so drain takes the queue and names no
# @outboxes while post, on the caller's thread, may. Spinel pins no Queue
# type, so both methods carry no signature and are inferred from that call.
group_drain_queue() {
  file=carat/drivers/process_runner.rb
  same "drain does not read @outboxes" 0 "$(method_body drain "$file" | grep -c -F '@outboxes')"
  same "drain takes the input and its queue" 1 "$(grep -c -F -e 'def drain(input, outbox)' "$file")"
  same "write_input takes the input and the queue" 1 "$(grep -c -F -e 'def write_input(input, outbox)' "$file")"
  same "spawn hands its queue to write_input" 1 "$(method_body spawn "$file" | grep -c -F 'write_input(input_write, outbox)')"
  same "the thread block of write_input names no @outboxes" 0 "$(method_body write_input "$file" | grep -c -F '@outboxes')"
}

# group_publish_open: receive checks that the server was told the document is
# open before it builds the DiagnosticList, so a server publishing for a URI the
# editor never opened costs no Diagnostic objects: the versions check comes on a
# line before the diagnostics_of call in receive.
group_publish_open() {
  file=carat/adapters/json_rpc_language_gateway.rb
  body=$(method_body receive "$file")
  checked=$(printf '%s\n' "$body" | grep -n -F 'versions.key?' | head -1 | cut -d: -f1)
  built=$(printf '%s\n' "$body" | grep -n -F 'diagnostics_of' | head -1 | cut -d: -f1)
  same "receive checks the open documents" 1 "$(printf '%s\n' "$body" | grep -c -F 'versions.key?')"
  same "receive builds the list once" 1 "$(printf '%s\n' "$body" | grep -c -F 'diagnostics_of')"
  same "the check comes before the list is built" yes "$([ -n "$checked" ] && [ -n "$built" ] && [ "$checked" -lt "$built" ] && echo yes || echo no)"
}

# group_wired_publish_open: tools/tools_test.sh runs the group publish-open of
# this test from the root.
group_wired_publish_open() {
  same "tools/tools_test.sh runs rbs_adapters_test.sh publish-open" 1 "$(grep -c -F -e "sh tools/rbs_adapters_test.sh publish-open' _" tools/tools_test.sh)"
}

# group_sprint_tags: the outcome step reads the sprint task a change's task
# serves from its [sprint N] tag, so each task of the sprint file has a task of
# the change tagged with its number, and docs/sprints/deferred.md holds no entry
# of this sprint's task that the delivery did.
group_sprint_tags() {
  sprint=docs/sprints/sprint.20261211T110414Z.md
  tasks=$(change_file tasks.md)
  for n in $(sed -n -E 's/^## Task ([0-9]+): .*/\1/p' "$sprint"); do
    same "a task of the change serves sprint task $n" yes "$(grep -E '^- \[x\] [0-9][0-9.]* .*\[sprint '"$n"'\]' "$tasks" > /dev/null && echo yes || echo no)"
    same "deferred.md holds no entry of sprint task $n" 0 "$(awk -v h="## Task $n: " -v f="- From: $sprint" 'index($0, h) == 1 { inside = 1; next } /^## / { inside = 0 } inside && $0 == f { c++ } END { print c + 0 }' docs/sprints/deferred.md)"
  done
}

# group_wired_sprint_tags: tools/tools_test.sh runs the group sprint-tags of
# this test from the root.
group_wired_sprint_tags() {
  same "tools/tools_test.sh runs rbs_adapters_test.sh sprint-tags" 1 "$(grep -c -F -e "sh tools/rbs_adapters_test.sh sprint-tags' _" tools/tools_test.sh)"
}

# group_shallow_ancestry: the figures groups of this test and of the helpers
# test check that HEAD holds the commit of main the design names through
# holds_commit (holds in the helpers test, the name main gave it); CI checks
# out two commits, so a commit of an older main is absent there and the check
# cannot say, which it passes, while a whole clone still fails for a commit it
# does not hold.
group_shallow_ancestry() {
  mkdir "$work/whole"
  git init -q "$work/whole"
  g="git -C $work/whole -c user.name=probe -c user.email=probe"
  $g commit -q --allow-empty -m first
  first=$($g rev-parse HEAD)
  $g commit -q --allow-empty -m second
  $g commit -q --allow-empty -m third
  $g checkout -q -b side "$first"
  $g commit -q --allow-empty -m side
  side=$($g rev-parse HEAD)
  $g checkout -q -
  mkdir "$work/cut"
  git init -q "$work/cut"
  git -C "$work/cut" fetch -q --depth=1 "$work/whole" HEAD
  git -C "$work/cut" update-ref HEAD FETCH_HEAD
  same "the probe clone is shallow" true "$(git -C "$work/cut" rev-parse --is-shallow-repository)"
  made=0123456789abcdef0123456789abcdef01234567
  for pair in rbs_helpers_test.sh:holds rbs_adapters_test.sh:holds_commit; do
    script=${pair%%:*}
    name=${pair#*:}
    fn=$(sed -n "/^$name() {/,/^}/p" "$here/$script")
    same "$script defines $name" 1 "$([ -n "$fn" ] && echo 1 || echo 0)"
    [ -n "$fn" ] || continue
    same "$script: a whole clone holds an ancestor" 0 "$(cd "$work/whole" && eval "$fn" && "$name" "$first"; echo $?)"
    same "$script: a whole clone does not hold a commit of a side branch" 1 "$(cd "$work/whole" && eval "$fn" && "$name" "$side"; echo $?)"
    same "$script: a whole clone does not hold an unknown commit" 1 "$(cd "$work/whole" && eval "$fn" && "$name" "$made"; echo $?)"
    same "$script: a shallow clone passes a commit it lacks" 0 "$(cd "$work/cut" && eval "$fn" && "$name" "$first"; echo $?)"
    same "$script: a shallow clone passes an unknown commit" 0 "$(cd "$work/cut" && eval "$fn" && "$name" "$made"; echo $?)"
  done
}

# group_wired_shallow_ancestry: tools/tools_test.sh runs the group
# shallow-ancestry of this test from the root.
group_wired_shallow_ancestry() {
  same "tools/tools_test.sh runs rbs_adapters_test.sh shallow-ancestry" 1 "$(grep -c -F -e "sh tools/rbs_adapters_test.sh shallow-ancestry' _" tools/tools_test.sh)"
}

# group_pr_text: pr.md, the pull request text, counts the tasks of tasks.md as
# they stand, the review tasks from the first to the last, and a bullet of its
# Changes section names the shallow-clone fix of holds_commit.
group_pr_text() {
  pr=$(change_file pr.md)
  tasks=$(change_file tasks.md)
  count=$(grep -c -E '^- \[[ x]\] [0-9]+[.][0-9]+ ' "$tasks")
  last=$(grep -E '^- \[[ x]\] [0-9]+[.][0-9]+ ' "$tasks" | tail -n 1 | sed -E 's/^- \[[ x]\] ([0-9]+[.][0-9]+) .*/\1/')
  first=$(grep -E '^- \[[ x]\] [0-9]+[.][0-9]+ .*\[review\]' "$tasks" | head -n 1 | sed -E 's/^- \[[ x]\] ([0-9]+[.][0-9]+) .*/\1/')
  same "pr.md counts every task of tasks.md" 1 "$(grep -c -F "every one of the $count tasks (1.1 to $last)" "$pr")"
  same "pr.md names the review tasks first to last" 1 "$(grep -c -F "review tasks $first to $last," "$pr")"
  same "a Changes bullet names the shallow-clone fix of holds_commit" 1 "$(awk '/^## Changes/ { inside = 1; next } /^## / { inside = 0 } inside && /^- / && /holds_commit/ && /shallow/ { c++ } END { print c + 0 }' "$pr")"
}

# group_wired_pr_text: tools/tools_test.sh runs the group pr-text of this test
# from the root.
group_wired_pr_text() {
  same "tools/tools_test.sh runs rbs_adapters_test.sh pr-text" 1 "$(grep -c -F -e "sh tools/rbs_adapters_test.sh pr-text' _" tools/tools_test.sh)"
}

# group_use_cases_strict: the strict group of tools/rbs_use_cases_test.sh
# passes on this tree, where no --strict-rbs error is left in the root it
# compiles: the group proves the compile ran from a line a clean compile
# always prints, not from an error line that a clean tree no longer has. It
# compiles with the real toolchain, so make tools-test leaves it out.
group_use_cases_strict() {
  got=$(sh "$here/rbs_use_cases_test.sh" strict 2>&1)
  st=$?
  same "the strict group of rbs_use_cases_test.sh passes on this tree" 0 "$st"
  [ "$st" -eq 0 ] || printf '%s\n' "$got" | head -n 20
}

# group_pr_rounds: the Testing bullet of pr.md that names the code review
# lists every round whose findings were applied, round 3.1 and the round 1.1
# after it among them; tools/tools_test.sh runs this group from the root.
group_pr_rounds() {
  pr=$(change_file pr.md)
  bullet=$(grep -F "Run the code review of the worktree diff" "$pr")
  same "the code review bullet names round 3.1" 1 "$(printf '%s\n' "$bullet" | grep -c -F "round 3.1")"
  same "the code review bullet names the round 1.1 after round 3.1" 1 "$(printf '%s\n' "$bullet" | grep -c -F "round 1.1 after round 3.1")"
  same "tools/tools_test.sh runs rbs_adapters_test.sh pr-rounds" 1 "$(grep -c -F -e "sh tools/rbs_adapters_test.sh pr-rounds' _" tools/tools_test.sh)"
}

# group_cases_comment: the comment above the adapters cases of
# tools/tools_test.sh names every group the cases leave out because it
# compiles with the real toolchain: scopes, strict, and use-cases-strict;
# tools/tools_test.sh runs this group from the root.
group_cases_comment() {
  head=$(awk '/^# The typed adapters and drivers/ { inside = 1 } /^expect "rbs adapters/ { inside = 0 } inside' tools/tools_test.sh)
  same "the comment above the adapters cases exists" 1 "$([ -n "$head" ] && echo 1 || echo 0)"
  for name in scopes strict use-cases-strict; do
    same "the comment names the compiling group $name" 1 "$(printf '%s\n' "$head" | tr '\n' ' ' | sed 's/# *//g' | grep -c -w -e "$name")"
  done
  same "tools/tools_test.sh runs rbs_adapters_test.sh cases-comment" 1 "$(grep -c -F -e "sh tools/rbs_adapters_test.sh cases-comment' _" tools/tools_test.sh)"
}

# group_pr_trailer: one commit of the branch (0f29c42d) was pushed without the
# Co-Authored-By trailer, and the pushed history is not rewritten, so the
# Notes section of pr.md names the commit and says the squash message, the one
# that counts, carries the trailer; tools/tools_test.sh runs this group from
# the root.
group_pr_trailer() {
  pr=$(change_file pr.md)
  notes=$(awk '/^## Notes/ { inside = 1; next } /^## / { inside = 0 } inside' "$pr")
  same "the Notes section of pr.md names commit 0f29c42d" 1 "$(printf '%s\n' "$notes" | grep -c -F "0f29c42d")"
  same "the Notes section says the squash message carries the trailer" 1 "$(printf '%s\n' "$notes" | grep -c -F "squash message carries the Co-Authored-By trailer")"
  same "tools/tools_test.sh runs rbs_adapters_test.sh pr-trailer" 1 "$(grep -c -F -e "sh tools/rbs_adapters_test.sh pr-trailer' _" tools/tools_test.sh)"
}

groups=${*:-scopes deferred figures strict strict-figures blank-ends wired-blank-ends wired-recorded blank-ends-comment map-order comment-block drain-queue publish-open wired-publish-open sprint-tags wired-sprint-tags shallow-ancestry wired-shallow-ancestry pr-text wired-pr-text use-cases-strict pr-rounds cases-comment pr-trailer}
for g in $groups; do
  case $g in
    scopes) group_scopes ;;
    deferred) group_deferred ;;
    figures) group_figures ;;
    strict) group_strict ;;
    strict-figures) group_strict_figures ;;
    blank-ends) group_blank_ends ;;
    wired-blank-ends) group_wired_blank_ends ;;
    wired-recorded) group_wired_recorded ;;
    blank-ends-comment) group_blank_ends_comment ;;
    map-order) group_map_order ;;
    comment-block) group_comment_block ;;
    drain-queue) group_drain_queue ;;
    publish-open) group_publish_open ;;
    wired-publish-open) group_wired_publish_open ;;
    sprint-tags) group_sprint_tags ;;
    wired-sprint-tags) group_wired_sprint_tags ;;
    shallow-ancestry) group_shallow_ancestry ;;
    wired-shallow-ancestry) group_wired_shallow_ancestry ;;
    pr-text) group_pr_text ;;
    wired-pr-text) group_wired_pr_text ;;
    use-cases-strict) group_use_cases_strict ;;
    pr-rounds) group_pr_rounds ;;
    cases-comment) group_cases_comment ;;
    pr-trailer) group_pr_trailer ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   rbs adapters: $groups"; fi
exit "$fail"

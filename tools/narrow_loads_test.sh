#!/bin/sh
# Tests the narrower loads (the change compile-root-cause): a program loads
# what it requires, and Spinel analyzes every method of every file it loads
# whether or not anything calls it, so the analysis of a test follows the
# files it pulls in. A library file requires what it names, so it loads
# alone, and a test requires what it names, each under a budget of loaded
# files that only ever tightens.
# Usage: sh tools/narrow_loads_test.sh [GROUP...]   with no group, every group runs;
# groups: library budget domain rest generator scenario
# The groups that compile use the toolchain of PREFIX (tmp/.toolchain when it
# is not set), which this script puts on its own PATH, so it passes run alone
# as well as under make.
# Run from the repository root or anywhere: it finds the repository from its own path.
set -u
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
PATH="${PREFIX:-$repo/tmp/.toolchain}/bin:$PATH"
export PATH
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-narrow-loads-test.XXXXXX")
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

# probe NAME PATH: compile a program that requires the file PATH of the
# library and nothing else, to C with the flags of every compile (spin flags,
# -O 0, --warn-widen, --strict-rbs) and SPINEL_WARN_UNRESOLVED, with
# Spinel's output kept in $work/NAME.out and the status in $work/NAME.status:
# 0 when it compiled and printed no line that says a name is defined
# nowhere or a type names no type. The guard is not run here: a program of
# one file leaves classes uninstantiated, and Spinel warns of the arrays of
# those, which no require of ours changes.
probe() {
  printf 'require "%s"\n' "${2%.rb}" > "$work/$1.rb"
  (
    cd "$repo" || exit 2
    SPINEL_WARN_UNRESOLVED=1 spinel $(spin flags) "$work/$1.rb" -c -O 0 --warn-widen --strict-rbs -o "$work/$1.c" > "$work/$1.out" 2>&1
    code=$?
    named=$(grep -c -E 'names no type Spinel can pin|uninitialized constant|--strict-rbs: ' "$work/$1.out")
    if [ "$code" -eq 0 ] && [ "$named" -eq 0 ]; then echo 0 > "$work/$1.status"; else echo 1 > "$work/$1.status"; fi
  )
}

# group_library: each library file that named a file it did not require, and
# relied on the order of carat.rb (test/lint.rb held them in
# RELIES_ON_CARAT_ORDER of test/lint.rb), compiles alone, as the only file of a program,
# without a warning that a type names nothing: Spinel pins no type whose file is not loaded, and warns
# of a constant that is defined nowhere in the program.
LIBRARY_FILES="
  carat/adapters/editor_assembly.rb
  carat/adapters/frame_presenter.rb
  carat/adapters/json_rpc_language_gateway.rb
  carat/adapters/language_session.rb
  carat/adapters/reading_rebuild.rb
  carat/adapters/server_completions.rb
  carat/adapters/status_bar.rb
  carat/domain/block.rb
  carat/domain/buffer.rb
  carat/domain/buffer_feed.rb
  carat/domain/cursor.rb
  carat/domain/docs_text.rb
  carat/domain/editor_state.rb
  carat/domain/ex_grammar.rb
  carat/domain/key_notation.rb
  carat/domain/layout.rb
  carat/domain/layout_node.rb
  carat/domain/messages.rb
  carat/domain/palette.rb
  carat/domain/range.rb
  carat/domain/sign_layer.rb
  carat/domain/slot.rb
  carat/domain/tab_list.rb
  carat/domain/tab_page.rb
  carat/domain/walker.rb
  carat/domain/window.rb
  carat/doubles/editor_harness.rb
  carat/doubles/fake_container_call.rb
  carat/doubles/fake_language_services.rb
  carat/doubles/fake_processes.rb
  carat/doubles/fixed_completions.rb
  carat/doubles/memory_files.rb
  carat/doubles/memory_queue.rb
  carat/drivers/runtime_queue.rb
  carat/ports/completion_port.rb
  carat/ports/language_service_port.rb
  carat/ports/message_queue_port.rb
  carat/use_cases/arrange_view.rb
  carat/use_cases/ex/lsp_restart_command_handler.rb
  carat/use_cases/ex/lsp_start_command_handler.rb
  carat/use_cases/plugins/plugin_task.rb
  carat/use_cases/plugins/window_requests.rb
"
group_library() {
  running=0
  for f in $LIBRARY_FILES; do
    name=$(printf '%s' "$f" | sed 's|/|_|g; s|[.]rb$||')
    probe "$name" "$f" &
    running=$((running + 1))
    if [ "$running" -ge 4 ]; then wait; running=0; fi
  done
  wait
  for f in $LIBRARY_FILES; do
    name=$(printf '%s' "$f" | sed 's|/|_|g; s|[.]rb$||')
    same "$f compiles alone, every name it uses defined" 0 "$(cat "$work/$name.status" 2> /dev/null)"
    if [ "$(cat "$work/$name.status" 2> /dev/null)" != 0 ]; then
      head -3 "$work/$name.out" 2> /dev/null
    fi
  done
}


# budget_tree: a small tree in $work/budget with a library of three files
# (a, b requiring a, and c), the whole-library file carat.rb requiring them
# all, and two programs: test/narrow.rb, which requires b alone (it loads
# itself, b, and a: 3 files), and test/wide.rb, which requires carat.rb (it
# loads itself, carat.rb, a, b, and c: 5 files).
budget_tree() {
  tree=$work/budget
  rm -rf "$tree"
  mkdir -p "$tree/carat/domain" "$tree/test"
  printf 'module A\nend\n' > "$tree/carat/domain/a.rb"
  printf 'require_relative "a"\n# require_relative "c" is a comment\nmodule B\nend\n' > "$tree/carat/domain/b.rb"
  printf 'module C\nend\n' > "$tree/carat/domain/c.rb"
  printf 'require_relative "carat/domain/a"\nrequire_relative "carat/domain/b"\nrequire_relative "carat/domain/c"\n' > "$tree/carat.rb"
  printf 'require_relative "../carat/domain/b"\n' > "$tree/test/narrow.rb"
  printf 'require_relative "../carat"\n' > "$tree/test/wide.rb"
}

# budget_run BUDGET...: run tools/load_budget.sh check in the small tree with
# a budget file of the rows given, one row each.
budget_run() {
  : > "$tree/budget.txt"
  for row in "$@"; do printf '%s\n' "$row" >> "$tree/budget.txt"; done
  LOAD_BUDGET_ROOT="$tree" sh "$here/load_budget.sh" check "$tree/budget.txt" 2>&1
}

# group_budget: a check run by make (a row of tools/tools_test.sh) holds a
# budget of loaded files for each sampled test program, the figure Spinel
# loads: the program, and every file it requires with require_relative,
# through others too, a comment requiring none. A program over its budget
# fails, so does one under it (the budget is tightened to the figure), and
# so does a row of a program that is gone. The sample is the editor test
# test/editor_motions.rb and a test of the domain, the use cases, and the
# plugins; the figures at the narrowing are in the design.
BUDGET_SAMPLE="test/domain_buffer.rb test/editor_motions.rb test/use_cases_toggle_reading.rb test/plugins_git_docs.rb"
group_budget() {
  budget_tree
  same "a program that requires one file loads it, what it requires, and itself" 3 "$(LOAD_BUDGET_ROOT="$tree" sh "$here/load_budget.sh" count test/narrow.rb 2>&1)"
  same "a program that requires carat.rb loads every file it requires" 5 "$(LOAD_BUDGET_ROOT="$tree" sh "$here/load_budget.sh" count test/wide.rb 2>&1)"
  same "list names the files, the program first" "test/narrow.rb carat/domain/b.rb carat/domain/a.rb" "$(LOAD_BUDGET_ROOT="$tree" sh "$here/load_budget.sh" list test/narrow.rb 2>&1 | tr '\n' ' ' | sed 's/ $//')"

  out=$(budget_run "test/narrow.rb 3")
  same "a program at its budget passes" 0 "$?"
  out=$(budget_run "test/wide.rb 3")
  same "a program with the old require fails its budget" 1 "$?"
  same "the failure names the program, its files, and its budget" 1 "$(printf '%s\n' "$out" | grep -c '^test/wide.rb loads 5 files, over its budget of 3')"
  out=$(budget_run "test/narrow.rb 4")
  same "a program under its budget fails until the budget is tightened" 1 "$?"
  same "the failure says to tighten" 1 "$(printf '%s\n' "$out" | grep -c '^test/narrow.rb loads 3 files, under its budget of 4: tighten the budget to 3')"
  out=$(budget_run "test/gone.rb 3")
  same "a row of a program that is gone fails" 1 "$?"
  out=$(budget_run "test/narrow.rb 3" "test/wide.rb 5")
  same "every row passes at its figure" 0 "$?"

  # the repository's own budget holds each sampled program, at its figure
  for p in $BUDGET_SAMPLE; do
    same "tools/load_budget.txt has a row for $p" 1 "$(grep -c "^$p [0-9][0-9]*\$" "$repo/tools/load_budget.txt" 2> /dev/null)"
  done
  out=$(sh "$here/load_budget.sh" check 2>&1)
  status=$?
  same "every program of tools/load_budget.txt loads its budget of files" 0 "$status"
  if [ "$status" -ne 0 ]; then printf '%s\n' "$out"; fi

  # a row is never raised: no program that has a row on the base (BASE, else
  # origin/main) has a higher one here; a program with no row there is new,
  # and its row is the figure it loads. A tree with no such base compares none.
  base=${BASE:-origin/main}
  if git -C "$repo" cat-file -e "$base:tools/load_budget.txt" 2> /dev/null; then
    raised=$(git -C "$repo" show "$base:tools/load_budget.txt" | awk 'NR == FNR { if ($1 !~ /^#/ && NF == 2) was[$1] = $2 + 0; next } ($1 in was) && $2 + 0 > was[$1] { print $1 " " was[$1] " raised to " $2 }' - "$repo/tools/load_budget.txt")
    same "no row of tools/load_budget.txt is above its row on $base: a budget is never raised" "" "$raised"
  fi
}


# group_domain: the domain tests (test/domain_*.rb) require only what they
# name, each under its row of tools/load_budget.txt. A test that names the
# editor harness loads the editor, so under the 480 files of the whole
# library by a margin only; every other domain test loads at most 100 files
# (at most 86 when they were measured), against the 466 of test_support.
group_domain() {
  for f in "$repo"/test/domain_*.rb; do
    t=test/$(basename "$f")
    same "$t has one row in tools/load_budget.txt" 1 "$(grep -c "^$t [0-9][0-9]*\$" "$repo/tools/load_budget.txt")"
    n=$(sh "$here/load_budget.sh" count "$t")
    if sh "$here/load_budget.sh" list "$t" | grep -q '^carat/doubles/editor_harness.rb$'; then
      same "$t, which names the editor harness, loads under the whole library (at most 450 files, it loads $n)" 1 "$([ "$n" -le 450 ] && echo 1 || echo 0)"
    else
      same "$t loads at most 100 files, it loads $n" 1 "$([ "$n" -le 100 ] && echo 1 || echo 0)"
    fi
  done
  out=$(sh "$here/load_budget.sh" check 2>&1)
  status=$?
  same "every program of tools/load_budget.txt loads its budget of files" 0 "$status"
  if [ "$status" -ne 0 ]; then printf '%s\n' "$out" | head -5; fi
}

# group_rest: the plugin and use case tests (test/plugins_*.rb and
# test/use_cases_*.rb) require only what they name, each under its row of
# tools/load_budget.txt. A test that names the editor harness loads the
# editor, so it stays under the 480 files of test_support by the doubles and
# plugins it does not name (at most 450, 419 for the harness alone); every
# other test loads at most 100 files.
group_rest() {
  for f in "$repo"/test/plugins_*.rb "$repo"/test/use_cases_*.rb; do
    t=test/$(basename "$f")
    same "$t has one row in tools/load_budget.txt" 1 "$(grep -c "^$t [0-9][0-9]*\$" "$repo/tools/load_budget.txt")"
    n=$(sh "$here/load_budget.sh" count "$t")
    if sh "$here/load_budget.sh" list "$t" | grep -q '^carat/doubles/editor_harness.rb$'; then
      same "$t, which names the editor harness, loads under the whole library (at most 450 files, it loads $n)" 1 "$([ "$n" -le 450 ] && echo 1 || echo 0)"
    else
      same "$t loads at most 100 files, it loads $n" 1 "$([ "$n" -le 100 ] && echo 1 || echo 0)"
    fi
  done
  out=$(sh "$here/load_budget.sh" check 2>&1)
  status=$?
  same "every program of tools/load_budget.txt loads its budget of files" 0 "$status"
  if [ "$status" -ne 0 ]; then printf '%s\n' "$out" | head -5; fi
}

# change_file NAME: the file NAME of the change compile-root-cause, in
# openspec/changes or, once archived, in its archive.
change_file() {
  for dir in "$repo/openspec/changes/compile-root-cause" "$repo"/openspec/changes/archive/*-compile-root-cause; do
    [ -f "$dir/$1" ] && { echo "$dir/$1"; return 0; }
  done
  echo "$repo/openspec/changes/compile-root-cause/$1"
}

# section FILE HEADING: the lines of the section of FILE that HEADING opens,
# its heading line first.
section() {
  awk -v h="## $2" '$0 == h { on = 1; print; next } /^## / { on = 0 } on { print }' "$1"
}

# count TEXT PATTERN: the lines of the text the extended pattern matches.
count() {
  printf '%s\n' "$1" | grep -c -E -e "$2"
}

# group_generator: tools/new.sh test writes the narrow form of a test, the
# file it requires of the library and no more, with its row of
# tools/load_budget.txt at the figure the program loads; docs/conventions.md
# says the form; and the design records, in the section "The narrower loads,
# before and after", the figures of each batch at d6d4a5f0: for one sampled
# test of each batch, the files, the analysis seconds, and the C bytes of the
# old require and of the narrow one, two repeats each.
GEN_HEAD='| program | variant | repeat | analysis s | an_cls_facts s | fixpoint s | sweeps | C bytes | files |'
group_generator() {
  gen=$work/generator
  rm -rf "$gen"
  mkdir -p "$gen/docs" "$gen/test/runner" "$gen/tools" "$gen/carat"
  cp "$repo/docs/codebase-map.md" "$gen/docs/"
  cp "$repo"/test/runner/*.rb "$gen/test/runner/"
  cp "$repo/tools/load_budget.txt" "$gen/tools/"
  cp "$repo/carat/testing.rb" "$gen/carat/"
  out=$(NEW_ROOT="$gen" sh "$here/new.sh" test domain_probe "Window tests" 2>&1)
  same "new test writes a test in a tree with a budget" 0 "$?"
  made=$gen/test/domain_probe.rb
  same "the generated test requires the testing harness" 1 "$(grep -c '^require_relative "../carat/testing"$' "$made" 2> /dev/null)"
  same "the generated test requires no test_support and no carat.rb" 0 "$(grep -c -E '^require_relative "\.\./carat(/test_support)?"$' "$made" 2> /dev/null)"
  same "the generated test requires the harness alone of the library" 1 "$(grep -c '^require_relative' "$made" 2> /dev/null)"
  same "the generated test has one row of tools/load_budget.txt" 1 "$(grep -c '^test/domain_probe.rb [0-9][0-9]*$' "$gen/tools/load_budget.txt")"
  want=$(LOAD_BUDGET_ROOT="$gen" sh "$here/load_budget.sh" count test/domain_probe.rb)
  same "the row of the generated test is the figure it loads" "test/domain_probe.rb $want" "$(grep '^test/domain_probe.rb ' "$gen/tools/load_budget.txt")"
  same "the generator keeps the rows in order" "$(grep -v '^#' "$gen/tools/load_budget.txt" | LC_ALL=C sort)" "$(grep -v '^#' "$gen/tools/load_budget.txt")"
  out=$(NEW_ROOT="$gen" sh "$here/new.sh" test domain_probe "Window tests" 2>&1)
  same "new test refuses a test that exists" 2 "$?"
  same "the repository's own generator template names no test_support" 0 "$(grep -c 'require_relative "../carat/test_support"' "$here/new.sh")"

  same "docs/conventions.md says a test requires only the files of the names it uses" 1 "$(grep -c 'A test program requires only the files of the names it uses' "$repo/docs/conventions.md")"
  same "docs/conventions.md says every such test has its row of tools/load_budget.txt" 1 "$(grep -c 'has its row of `tools/load_budget.txt` at the figure it loads' "$repo/docs/conventions.md")"

  design=$(change_file design.md)
  if [ ! -f "$design" ]; then echo "fail: $design does not exist"; fail=1; return; fi
  sec=$(section "$design" "The narrower loads, before and after")
  same "the design has the section" 1 "$(count "$sec" "^## The narrower loads, before and after$")"
  same "the table's head" 1 "$(count "$sec" "^$(printf '%s' "$GEN_HEAD" | sed 's/[|]/[|]/g')\$")"
  num='[0-9][0-9]*([.][0-9]+)?'
  int='[0-9]+'
  for program in domain_buffer plugins_git_docs use_cases_reading_kept; do
    for variant in before after; do
      for rep in 1 2; do
        same "the row of $program $variant, repeat $rep" 1 "$(count "$sec" "^[|] $program [|] $variant [|] $rep [|] $num [|] $num [|] $num [|] $int [|] $int [|] $int [|]\$")"
      done
    done
    same "$program loads fewer files after" 1 "$(printf '%s\n' "$sec" | awk -F'|' -v p="$program" '{ gsub(/ /, "", $2); gsub(/ /, "", $3); gsub(/ /, "", $10) } $2 == p && $3 == "before" { b = $10 + 0 } $2 == p && $3 == "after" { a = $10 + 0 } END { print (a > 0 && a < b) ? 1 : 0 }')"
  done
  same "the domain test analyzes faster after, in each repeat" 1 "$(printf '%s\n' "$sec" | awk -F'|' '{ gsub(/ /, "", $2); gsub(/ /, "", $3); gsub(/ /, "", $4); gsub(/ /, "", $5) } $2 == "domain_buffer" && $3 == "before" { b[$4] = $5 + 0 } $2 == "domain_buffer" && $3 == "after" { a[$4] = $5 + 0 } END { print (a[1] > 0 && a[1] < b[1] && a[2] > 0 && a[2] < b[2]) ? 1 : 0 }')"
  same "the row of the editor test, which the narrowing leaves as it was" 2 "$(count "$sec" "^[|] editor_motions [|] same [|] [12] [|] $num [|] $num [|] $num [|] $int [|] $int [|] $int [|]\$")"
  for label in 'Batches' 'Unchanged' 'Reading' 'Generator'; do
    same "the section has the bullet $label" 1 "$(count "$sec" "^- $label: .{30,}")"
  done
}

# group_scenario: the comment of SCENARIO_BUDGETS in the Makefile names the
# figure the logs scenario measures, 66.8 objects a key at Spinel 26bc71e3
# since the highlight of a screen reads its matches as spans (task 8.10), and
# says the maximum of 120 was set at the 75.0 it was before and kept; the
# fixture of the tools test holds the same figure, so a doubled one fails.
LOGS_FIGURE=66.8
group_scenario() {
  note=$(sed -n '/^# The most objects one key of the float/,/^SCENARIO_BUDGETS/p' "$repo/Makefile" | sed 's/^# *//' | tr '\n' ' ')
  named=$(printf '%s\n' "$note" | sed -n 's/.*logs \([0-9][0-9]*[.][0-9]\) at Spinel [0-9a-f]\{8\}.*/\1/p')
  same "the comment names the figure the logs scenario measures, with its pin" "$LOGS_FIGURE" "$named"
  same "the comment says the 120 was set before task 8.10 and kept" 1 "$(printf '%s\n' "$note" | grep -c 'logs:120 was set at 75[.]0 before task 8[.]10 and kept')"
  budgets=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -n -s --no-print-directory -C "$repo" bench-budget 2> /dev/null | sed -n 's/.*--budgets "\([^"]*\)".*/\1/p')
  same "the maximum of the logs scenario is still 120, none raised" 120 "$(printf '%s\n' "$budgets" | tr ' ' '\n' | awk -F: '$1 == "logs" { print $2 }')"
  same "the fixture of the tools test holds the figure the scenario measures" 1 "$(grep -c "^printf '.*logs $LOGS_FIGURE.n' > \"\$work/budget/picker_figures\"\$" "$here/tools_test.sh")"
  same "the doubled logs figure of the tools test is the doubled figure" 1 "$(grep -c -F 'a doubled logs figure fails" 1 "exceeded: logs allocates 133[.]6 objects"' "$here/tools_test.sh")"
}

groups=${*:-library budget domain rest generator scenario}
for g in $groups; do
  case $g in
    library) group_library ;;
    budget) group_budget ;;
    domain) group_domain ;;
    rest) group_rest ;;
    generator) group_generator ;;
    scenario) group_scenario ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   narrow loads: $g"
done

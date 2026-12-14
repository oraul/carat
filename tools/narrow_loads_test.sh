#!/bin/sh
# Tests the narrower loads (the change compile-root-cause): a program loads
# what it requires, and Spinel analyzes every method of every file it loads
# whether or not anything calls it, so the analysis of a test follows the
# files it pulls in. A library file requires what it names, so it loads
# alone, and a test requires what it names, each under a budget of loaded
# files that only ever tightens.
# Usage: sh tools/narrow_loads_test.sh [GROUP...]   with no group, every group runs;
# groups: library
# The groups that compile use the toolchain of PATH, as the Makefile does
# (tmp/.toolchain/bin).
# Run from the repository root or anywhere: it finds the repository from its own path.
set -u
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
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

groups=${*:-library}
for g in $groups; do
  case $g in
    library) group_library ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   narrow loads: $g"
done

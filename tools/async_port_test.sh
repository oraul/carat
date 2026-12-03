#!/bin/sh
# Tests the async port sprint's documents: what docs/architecture.md and the
# notes record of the async port and its fiber runner.
# Usage: sh tools/async_port_test.sh [GROUP...]   with no group, every group runs;
# groups: architecture, architecture-kept,
# plugin-version, socket-notes, idle-wording, idle-wrap,
# crash-doc, blank-lines, test-versions, requires
# Run from the repository root.
set -u
fail=0

# section_text HEADING: the lines of docs/architecture.md from the heading
# line that starts with HEADING up to the next heading of any level.
section_text() {
  awk -v h="$1" 'index($0, h) == 1 { on = 1; next } /^#/ { on = 0 } on' docs/architecture.md 2> /dev/null
}

# need_in HEADING KEY...: the section says each fixed string.
need_in() {
  heading=$1
  shift
  text=$(section_text "$heading")
  if [ -z "$text" ]; then
    echo "fail: docs/architecture.md holds no section $heading"
    fail=1
    return
  fi
  for key in "$@"; do
    case $text in
      *"$key"*) ;;
      *) echo "fail: docs/architecture.md, $heading, does not say: $key"; fail=1 ;;
    esac
  done
}

# group_architecture: docs/architecture.md records the user's decision of
# 2026-12-02: the async port (submit a task, cancel it, a result applied on
# the editor thread), its first adapter a cooperative fiber runner on
# IO.select with no fiber scheduler, a thread adapter or a Ractor adapter
# allowed later behind the same port, and no blocking call made directly by
# a task. Its Principles, Layers, Spinel rules, Concurrency, and Decisions
# sections say so, the Configuration and Concurrency sections hold tagged
# rules, the Roadmap lists the items, and no heading carries a number.
group_architecture() {
  need_in '## Principles' 'async port' 'Ractor adapter' 'Ractor' 'no runtime' 'threads and queues'
  need_in '## Layers' 'async port' 'blocking call'
  need_in '## Spinel rules' 'fiber runner' 'async port'
  need_in '## Concurrency' 'AsyncPort' 'FiberRunner' 'MainLoop' 'IO.select' 'Fiber.scheduler' 'always nil' 'submit' 'cancel' 'editor thread' 'blocking call' 'thread adapter' 'Ractor adapter' 'M:N' 'true parallelism' 'sleep and blocking IO' '- review: there is one editor thread'
  need_in '## Configuration' '- lint-checked: no key binding is written in Ruby' '`config_sync`' '`PROJECT_BINDABLE`' '- review: the project file is not trusted'
  need_in '## Decisions' 'async port' 'fiber runner' 'IO.select' 'thread adapter' 'Ractor adapter' 'Ractor' 'no runtime' 'Fiber.scheduler' 'always nil' 'M:N'
  need_in '## Roadmap' '`project-skeleton`' '`plugin-host`' '`release-build`'
  for name in Principles Concurrency Configuration; do
    untagged=$(section_text "## $name" | grep -E '^- ' | grep -v -E '^- (lint-checked|review): ' | head -1)
    if [ -n "$untagged" ]; then
      echo "fail: docs/architecture.md, $name, has a bullet with no lint-checked or review tag"
      fail=1
    fi
  done
  if grep -q -E '^#+ [0-9]' docs/architecture.md 2> /dev/null; then
    echo "fail: docs/architecture.md still has a numbered heading"
    fail=1
  fi
  if grep -q 'concurrency is threads and queues alone' docs/architecture.md 2> /dev/null; then
    echo "fail: docs/architecture.md still says carat's concurrency is threads and queues alone"
    fail=1
  fi
  row=$(grep '^| Concurrency |' docs/architecture.md 2> /dev/null)
  case $row in
    *'async with fibers'*) echo "fail: docs/architecture.md, Decisions, still lists async with fibers as an alternative"; fail=1 ;;
  esac
}

# group_architecture_kept: docs/architecture.md keeps, word for word, the text
# the async port does not touch, which its byte-budget trims once reworded
# (section 4.2, the scroll keys, arrange, and highlight lines of section 5.3,
# the process lines, the roadmap's delivered notes and
# spike paragraph), and tools/docs_lint.sh gives the file the budget of 90000
# bytes the user chose on 2026-12-03 to hold them beside the port's text.
group_architecture_kept() {
  while IFS= read -r phrase; do
    if ! grep -q -F -e "$phrase" docs/architecture.md 2> /dev/null; then
      echo "fail: docs/architecture.md does not keep: $phrase"
      fail=1
    fi
  done << 'PHRASES'
Where Neovim behavior is obscure, Carat picks the simple, documented behavior and records it in a spec.
Highlighting follows the edit path instead of rescanning.
takes one line and the state at its start, an integer, and gives the line's tokens and the state at its end.
Only the rows a window shows and the rows above them are ever tokenized
`ScrollWindow` (`<C-f>`, `<C-d>`, `<C-e>`, `zt`, and the rest)
(`Layout#split`, `neighbour`, the minimum width of a split, `H M L`) is always that of the next frame.
and makes sure every visible row has its tokens, so the frame presenter only reads them.
`PIPE` trapped (design `lsp-diagnostics`, Spike).
to be written with the first process plugin.
Each leaves the editor usable and `make check` green.
This change proves the whole toolchain before any editing exists.
`docs/compatibility.md` starts here.
Delivered after `visual-modes`: the undo tree with `U`, `g-`, `g+`, and the undo ex commands, the dot command over every change including the visual operators, and the numbered, small delete, black hole, and read-only registers with `:registers`.
Delivered ahead of item 4 at the user's request; the `'<` and `'>` marks arrive with the change that brings marks, set from the selection each window already keeps.
`windows-and-splits` brought the layout, the `Ctrl-W` commands, the tab pages, and the buffer list that windows share, ahead of the plugins that need a side window; `buffer-list` brought `:ls`, `:bn`, `:bp`, `:bd`, `:b N`, and the `E162` line of `:qa`, after the plugin items.
plugin: filetype detection, the highlight groups, the syntax cache that the edit path invalidates, the `ruby` plugin, the two themes, and truecolor, 256-color, and 16-color output, with `:syntax` and a `:set` limited to `filetype` and `syntax`.
arrived first, outside the order, with `caratrc-config` at the user's request: the `.caratrc` format of section 7, the user file and the project file over the defaults, later lines winning, `none` to unbind, problems by file and line.
`set-options` and its parts added `:set` and `:colorscheme`; left: local options.
Delivered (map).
Proven by a tiny built-in `hello` plugin that adds one action and one ex command.
Delivered: `plugin-explorer` (the tree, icons, file requests in a root, a prompt), `file-finder` (API 2.5), `buffer-picker` (API 2.14).
Before item 10 starts, a short spike verifies on Spinel that a subprocess with piped stdin and stdout can be read from a thread while the main thread sits in `IO.select`. The spike result is recorded in the change's design document.
PHRASES
  grep -q '^docs/architecture.md 90000"$' tools/docs_lint.sh 2> /dev/null || { echo "fail: tools/docs_lint.sh does not give docs/architecture.md a budget of 90000 bytes"; fail=1; }
}

# group_plugin_version: the plugin API is at 2.18, which adds the host
# requests to submit and cancel a task: carat/plugin_api.rb names the version
# and docs/plugins.md records it in its version list.
group_plugin_version() {
  api=carat/plugin_api.rb
  doc=docs/plugins.md
  grep -q '^    MINOR = 18$' "$api" 2> /dev/null || { echo "fail: $api does not say MINOR = 18"; fail=1; }
  grep -q '^    VERSION = "2[.]18"$' "$api" 2> /dev/null || { echo "fail: $api does not say VERSION = \"2.18\""; fail=1; }
  grep -q -F '`"2.18"` today' "$doc" 2> /dev/null || { echo "fail: $doc does not give 2.18 as today's api_version"; fail=1; }
  grep -q -F 'Version 2.18 adds `submit_task`' "$doc" 2> /dev/null || { echo "fail: $doc does not record that version 2.18 adds submit_task"; fail=1; }
}

# group_socket_notes: docs/spinel-notes.md records, in the one note that
# names UNIXSocket.pair, what Spinel at the pin compiles and refuses of the
# socket library and its nonblocking reads, with the reduced probe, the test
# that runs it, and what the debugger's channel may therefore use.
group_socket_notes() {
  notes=docs/spinel-notes.md
  line=$(grep -F 'UNIXSocket.pair' "$notes" 2> /dev/null | head -1)
  if [ -z "$line" ]; then
    echo "fail: $notes holds no note naming UNIXSocket.pair"
    fail=1
    return
  fi
  for need in 'require "socket"' 'TCPServer' 'TCPSocket' 'accept_nonblock' 'connect_nonblock' 'read_nonblock' 'write_nonblock' 'exception: false' ':wait_readable' 'IO.select' 'refuses' 'ECONNRESET' 'accept_loop' 'NoMethodError' 'test/drivers_socket_probe.rb' 'SocketChannel' 'pipes' 'debug-channel' 'echecked at'; do
    case $line in
      *"$need"*) ;;
      *) echo "fail: the socket note of $notes does not say: $need"; fail=1 ;;
    esac
  done
}

# group_idle_wording: the idle task's header says what the design has: a key
# that arrives while a slice is parked is handled at the task's next pass, a
# started task running the one slice it has left, and a task submitted while
# a key waits starting only after the key was read; it no longer claims that
# a slice never runs while a key waits.
group_idle_wording() {
  file=carat/adapters/idle_task.rb
  header=$(awk '/^ *class IdleTask/ { exit } { print }' "$file" 2> /dev/null | tr '\n' ' ' | sed 's/# */ /g; s/  */ /g')
  case $header in
    *'a slice never runs while a key'*) echo "fail: $file still says a slice never runs while a key waits"; fail=1 ;;
  esac
  for need in "next pass" "starts only after"; do
    case $header in
      *"$need"*) ;;
      *) echo "fail: the header of $file does not say: $need"; fail=1 ;;
    esac
  done
}

# group_idle_wrap: no line of the idle task's header is wider than 80 columns,
# the width of the rest of the file.
group_idle_wrap() {
  file=carat/adapters/idle_task.rb
  if [ ! -f "$file" ]; then
    echo "fail: $file does not exist"
    fail=1
    return
  fi
  wide=$(awk '/^ *class IdleTask/ { exit } length($0) > 80 { n++ } END { print n + 0 }' "$file")
  [ "$wide" -eq 0 ] || { echo "fail: the header of $file has $wide line(s) wider than 80 columns"; fail=1; }
}

# group_crash_doc: the header of Domain::AsyncTask says what a task that
# cancels itself gets: abandon once, at the cancel, and neither crashed nor an
# applied result, so no owner relies on them after cancelling its own task.
group_crash_doc() {
  file=carat/domain/async_task.rb
  header=$(awk '/^ *class AsyncTask/ { exit } { print }' "$file" 2> /dev/null | tr '\n' ' ' | sed 's/# */ /g; s/  */ /g')
  for need in "cancels itself is abandoned once" "neither told it crashed nor applied"; do
    case $header in
      *"$need"*) ;;
      *) echo "fail: the header of $file does not say: $need"; fail=1 ;;
    esac
  done
}

# group_blank_lines: the process runner holds no two blank lines in a row, the
# one blank line between methods the rest of the code keeps.
group_blank_lines() {
  file=carat/drivers/process_runner.rb
  if [ ! -f "$file" ]; then
    echo "fail: $file does not exist"
    fail=1
    return
  fi
  twice=$(awk '/^$/ { if (blank) n++; blank = 1; next } { blank = 0 } END { print n + 0 }' "$file")
  [ "$twice" -eq 0 ] || { echo "fail: $file has $twice blank line(s) that follow a blank line"; fail=1; }
}

# group_test_versions: a test plugin that submits a task, an API 2.18 request,
# declares an API version of 2.18 or later in its manifest, so the tests run
# against a manifest that matches the API they use.
group_test_versions() {
  for file in test/*.rb; do
    grep -q 'submit_task' "$file" 2> /dev/null || continue
    for old in 2.0 2.1 2.2 2.3 2.4 2.5 2.6 2.7 2.8 2.9 2.10 2.11 2.12 2.13 2.14 2.15 2.16 2.17; do
      if grep -q "api_version: \"$old\"" "$file" 2> /dev/null; then
        echo "fail: $file submits a task but declares api_version $old"
        fail=1
      fi
    done
  done
}

# group_requires: carat/use_cases/plugins/plugin_task.rb does not require
# task_requests, which requires plugin_task back: the files hold no circular
# require.
group_requires() {
  file=carat/use_cases/plugins/plugin_task.rb
  if [ ! -f "$file" ]; then
    echo "fail: $file does not exist"
    fail=1
    return
  fi
  if grep -q 'require_relative "task_requests"' "$file"; then
    echo "fail: $file requires task_requests, which requires it back"
    fail=1
  fi
}

groups=${*:-architecture architecture-kept plugin-version socket-notes idle-wording idle-wrap crash-doc blank-lines test-versions requires}
for g in $groups; do
  case $g in
    architecture) group_architecture ;;
    architecture-kept) group_architecture_kept ;;
    plugin-version) group_plugin_version ;;
    socket-notes) group_socket_notes ;;
    idle-wording) group_idle_wording ;;
    idle-wrap) group_idle_wrap ;;
    crash-doc) group_crash_doc ;;
    blank-lines) group_blank_lines ;;
    test-versions) group_test_versions ;;
    requires) group_requires ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   async port: $groups"; fi
exit "$fail"

#!/bin/sh
# Tests the backlog-sweep change: the ten backlog files the sprint of
# 2026-12-04 moved into its sprint file, each triaged against main and its
# live entries fixed. tools/tools_test.sh runs every group as a case.
# Usage: sh tools/backlog_sweep_test.sh [GROUP...]   with no group, every group runs;
# groups: delivered-list, editor-state-comment, bin-requires, buffer-blanks, readme-node,
# accounted-2, gateway-comments, gateway-tidy, gateway-split, accounted-3, slab-moved, diagnostics-moved, state-file-moved, image-viewer-deferred, copies-tab-width, copies-clamp, copies-digits, undo-redo-seq, accounted-4, types-rbs, spinel-moved, toolchain-clean, phony, build-bins, spinel-run, dev-compile, spinel-rev, snapshots-crash, doctor-tools, help-tools-test, makefile-comments, scenario-budgets, help-variables, checkout-config, bench-grep-once, cmdline-budget, openspec-deferred, makefile-backlog, accounted-5, architecture-floats, one-shot-capture, terminal-row, messages-moved, accounted-6, completion-lookup-once, hints-guard, named-bytes, step-clear-once, paste-replace-gap, accounted-7, gates-header, readerless-doc, constructor-exemption, stack-node, doctor-spinel-doctor, accounted-8, keymap-bind, keymap-private, keymap-one-parse, keymap-unbind-once, keymap-requires, tidy-moved, accounted-9, buffer-list-dead, buffer-list-flag, buffer-list-step, buffer-list-comments, buffer-list-first-last, buffer-list-reuse, buffer-list-jump, buffer-list-withdraw, buffer-list-slots, buffer-list-private, accounted-10, bench-report, bench-scenarios, bench-budgets-empty, bench-tools-re, bench-budget-moved, gateway-class-end, clean-refuse, clean-doc-row, bench-doc-cmdline, utf8-comment-wrap, utf8-comment-stale, readme-pins, scenario-names, scenario-names-no-base, design-inside-root, clean-slashes, tools-test-cases, archived-paths, clean-refuse-scratch, usage-groups, archived-decoy
# Run from anywhere; paths come from this file's place and the groups read
# this repository.
set -u
here=$(cd "$(dirname "$0")" && pwd)
cd "$here/.." || exit 2
fail=0

# has NAME FILE TEXT: FILE holds the fixed text TEXT.
has() {
  if ! grep -q -F -- "$3" "$2"; then
    echo "FAIL $1 ($2 lacks: $3)"
    fail=1
  fi
}

# lacks NAME FILE TEXT: FILE holds no line with the fixed text TEXT.
lacks() {
  if grep -q -F -- "$3" "$2"; then
    echo "FAIL $1 ($2 still holds: $3)"
    fail=1
  fi
}

group_delivered_list() {
  map=docs/codebase-map.md
  has "delivered-list: pipeline-speed is #48" "$map" '- #48, `pipeline-speed`, '
  has "delivered-list: pipeline-speed-b is #49" "$map" '- #49, `pipeline-speed-b`, '
  has "delivered-list: pipeline-speed-c is #51" "$map" '- #51, `pipeline-speed-c`: '
  lacks "delivered-list: the header no longer claims every merged change" "$map" 'lists every change merged so far'
  has "delivered-list: the header says where the list ends" "$map" 'lists the changes merged through `definitions` in order'
  has "delivered-list: the section says where the rest is" "$map" 'the later ones are the directories of `openspec/changes/archive/` and the log of main'
}

# wide NAME FILE LIMIT: no comment line of FILE is longer than LIMIT columns,
# a signature comment (#:) apart.
wide() {
  long=$(awk -v limit="$3" '/^ *#/ && !/^ *#:/ && length > limit { printf "%s ", FNR }' "$2")
  if [ -n "$long" ]; then
    echo "FAIL $1 (comment lines of $2 over $3 columns: $long)"
    fail=1
  fi
}

group_editor_state_comment() {
  wide "editor-state-comment: no comment line of EditorState runs past 80 columns" carat/domain/editor_state.rb 80
}

# A bin program that requires a file of carat/ other than carat.rb is named in
# the header comment of carat.rb, which says the programs require only carat.rb.
group_bin_requires() {
  for f in bin/*.rb; do
    if grep -q -E 'require_relative "[.][.]/carat/' "$f"; then
      has "bin-requires: carat.rb names $f" carat.rb "$f"
    fi
  done
}

# Buffer#blanks, which only first_nonblank and indent_of call, sits below the
# private of carat/domain/buffer.rb.
group_buffer_blanks() {
  rows=$(awk '/^      private$/ && !priv { priv = FNR } /^      def blanks[(]/ { def = FNR } END { print priv + 0, def + 0 }' carat/domain/buffer.rb)
  priv=${rows% *}
  def=${rows#* }
  if [ "$priv" = 0 ] || [ "$def" = 0 ] || [ "$def" -lt "$priv" ]; then
    echo "FAIL buffer-blanks: Buffer#blanks (line $def) is not below private (line $priv) in carat/domain/buffer.rb"
    fail=1
  fi
}

# The README's prerequisites name node, which make doctor checks for OpenSpec.
group_readme_node() {
  if ! grep -q -E 'for tool in .* node;' Makefile; then
    echo "FAIL readme-node (make doctor no longer checks for node)"
    fail=1
  fi
  prereq=$(grep -m 1 '^You need ' README.md)
  case $prereq in
    *'`node`'*) ;;
    *) echo "FAIL readme-node: the README's You need line names no node: $prereq"; fail=1 ;;
  esac
}

# change_file NAME: NAME of the backlog-sweep change, at its open path or, once
# the workflow has archived it, under its date (the review of round 1.6).
change_file() {
  for f in "openspec/changes/backlog-sweep/$1" openspec/changes/archive/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-backlog-sweep/"$1"; do
    if [ -f "$f" ]; then echo "$f"; return 0; fi
  done
  echo "openspec/changes/backlog-sweep/$1"
}

# accounted N: every entry heading of the sprint file's task N is named,
# in double quotes, in the change's tasks.md, so each entry has a task
# that closes it, points it at another, or fixes it.
accounted() {
  sprint=docs/sprints/sprint.20261204T002453Z.md
  tasks=$(change_file tasks.md)
  heads=$(awk -v t="## Task $1:" 'index($0, t) == 1 { on = 1; next } /^## Task / { on = 0 } on && /^  ##+ / { sub(/^  ##+ /, ""); print }' "$sprint")
  if [ -z "$heads" ]; then
    echo "FAIL accounted-$1 ($sprint holds no entry heading under task $1)"
    fail=1
    return
  fi
  printf '%s\n' "$heads" | while IFS= read -r h; do
    grep -q -F -- "\"$h\"" "$tasks" || echo "FAIL accounted-$1 (tasks.md names no task for: $h)"
  done > "${TMPDIR:-/tmp}/backlog_sweep_accounted.$$"
  if [ -s "${TMPDIR:-/tmp}/backlog_sweep_accounted.$$" ]; then
    cat "${TMPDIR:-/tmp}/backlog_sweep_accounted.$$"
    fail=1
  fi
  rm -f "${TMPDIR:-/tmp}/backlog_sweep_accounted.$$"
}

# moved NAME FILE HEADING: the backlog file FILE holds the entry HEADING as a
# level-two heading, with its Where line and a Rechecked line.
moved() {
  has "$1: $2 holds the entry" "$2" "## $3"
  has "$1: $2 holds its Where line" "$2" '- Where: '
  has "$1: $2 says it was rechecked" "$2" '- Rechecked: '
}

group_accounted_2() { accounted 2; }
group_accounted_3() { accounted 3; }
group_accounted_4() { accounted 4; }
group_accounted_5() { accounted 5; }
group_accounted_7() { accounted 7; }
group_accounted_8() { accounted 8; }

# The language gateway's comments: none past 80 columns, the waiting?, stop,
# and cancel_request comments say what their code does, and no two blank lines
# follow each other.
group_gateway_comments() {
  gw=carat/adapters/json_rpc_language_gateway.rb
  for f in "$gw" carat/adapters/language_session.rb carat/adapters/*_client.rb; do
    wide "gateway-comments: no comment line of $f runs past 80 columns" "$f" 80
  done
  has "gateway-comments: waiting? names every ask it owes a tick" "$gw" '# Answers whether a request kind is owed a tick: a wanted completion'
  has "gateway-comments: waiting? names the definition ask" "$gw" 'or documentation, a hover, definition, signature, or symbols ask'
  has "gateway-comments: cancel_request names the server of the language" carat/adapters/language_session.rb "# Sends \$/cancelRequest for the id to the language's server;"
  lacks "gateway-comments: cancel_request does not claim the server runs" carat/adapters/language_session.rb 'for the id to the running server of the'
  has "gateway-comments: stop says what it does" "$gw" '# Stops every server that runs: each forgets its asks, is sent'
  twice=$(awk 'prev == "" && $0 == "" && FNR > 1 { printf "%s ", FNR } { prev = $0 }' "$gw")
  if [ -n "$twice" ]; then
    echo "FAIL gateway-comments (two blank lines in a row at: $twice of $gw)"
    fail=1
  fi
}

# The language gateway's tidied bodies: receive reads the id once and routes
# an answer through one place, signed and markdown_of read each field once,
# the markdown limit is MarkdownText::RAW_LIMIT, cancel_request answers 0 and
# its callers assign it, the completion canceller is cancel_completion,
# position_params takes the prefix line, and the hover poll keeps no dead
# return.
group_gateway_tidy() {
  gw=carat/adapters/json_rpc_language_gateway.rb
  ids=$(grep -c -F 'Json.field(value, "id")' "$gw")
  if [ "$ids" != 1 ]; then
    echo "FAIL gateway-tidy: receive reads the id $ids times, not once"
    fail=1
  fi
  errs=$(grep -c -F 'value.key?("error") ? nil : Json.field(value, "result")' "$gw")
  if [ "$errs" != 1 ]; then
    echo "FAIL gateway-tidy: the result of an answer is read $errs times, not once"
    fail=1
  fi
  lacks "gateway-tidy: signed reads each bound once" carat/adapters/signature_client.rb 'Json.element(part, 1).is_a?(Integer)'
  lacks "gateway-tidy: markdown_of reads the value once" carat/adapters/hover_client.rb 'elsif part.is_a?(Hash) && Json.field(part, "value").is_a?(String)'
  lacks "gateway-tidy: the markdown limit is not a literal of the gateway" carat/adapters/completion_client.rb 'DOCUMENT_LIMIT'
  has "gateway-tidy: the documents are cut at MarkdownText::RAW_LIMIT" carat/adapters/completion_client.rb 'Domain::Utf8.cut(text, Domain::MarkdownText::RAW_LIMIT)'
  if grep -q -E '^ +(@session[.])?cancel_request[(]' "$gw" carat/adapters/*_client.rb carat/adapters/language_session.rb; then
    echo "FAIL gateway-tidy: a call of cancel_request drops its answer, which is 0"
    fail=1
  fi
  typed=$(awk '/^      def cancel_request[(]/ { print before } { before = $0 }' carat/adapters/language_session.rb)
  if [ "$typed" != '      #: (String, Integer) -> Integer' ]; then
    echo "FAIL gateway-tidy: cancel_request is typed '$typed', not to answer an Integer"
    fail=1
  fi
  has "gateway-tidy: the completion canceller is cancel_completion" carat/adapters/completion_client.rb 'def cancel_completion'
  if grep -q -E '^      def cancel$|^ +cancel$|^ +cancel if ' carat/adapters/*.rb; then
    echo "FAIL gateway-tidy: a bare cancel is left beside cancel_hover"
    fail=1
  fi
  has "gateway-tidy: position_params takes the prefix line" carat/adapters/language_session.rb 'def position_params(path, row, prefix)'
  dead=$(awk '/^      def send_hover/ { on = 1 } on && /^      end$/ { on = 0 } on && /^        return if ask.sent == ask.want$/ { print FNR }' carat/adapters/hover_client.rb)
  if [ -n "$dead" ]; then
    echo "FAIL gateway-tidy: send_hover keeps a return that never fires (line $dead)"
    fail=1
  fi
}

# The language gateway split by request kind: a shared LanguageSession (the
# servers, the transport, the one answer limit) and a collaborator for
# completion, hover, definition, signature, and symbols, each built in
# EditorAssembly and named in the codebase map, none of their requests left in
# the gateway.
group_gateway_split() {
  gw=carat/adapters/json_rpc_language_gateway.rb
  for pair in language_session:LanguageSession completion_client:CompletionClient hover_client:HoverClient definition_client:DefinitionClient signature_client:SignatureClient symbol_client:SymbolClient; do
    file=carat/adapters/${pair%%:*}.rb
    class=${pair#*:}
    has "gateway-split: $file holds $class" "$file" "class $class"
    has "gateway-split: the map names $file" docs/codebase-map.md "- \`$file\`: \`$class\`"
    has "gateway-split: EditorAssembly builds $class" carat/adapters/editor_assembly.rb "$class.new("
  done
  for def in 'def send_hover' 'def send_definition' 'def send_signature' 'def send_symbols' 'def complete(' 'def request(' 'def uri_of(' 'def opened_server('; do
    lacks "gateway-split: the gateway no more holds $def" "$gw" "$def"
  done
  lines=$(wc -l < "$gw")
  if [ "$lines" -gt 900 ]; then
    echo "FAIL gateway-split: the gateway holds $lines lines, over 900"
    fail=1
  fi
  limits=$(grep -h -c 'ANSWER_LIMIT = ' carat/adapters/*.rb | awk '{ n += $1 } END { print n }')
  if [ "$limits" != 1 ]; then
    echo "FAIL gateway-split: $limits answer limits are defined in carat/adapters, not one"
    fail=1
  fi
}

# Spinel's slab release entry moves to the backlog of docs/spinel-notes.md,
# whose open note cites it.
group_slab_moved() {
  moved "slab-moved" docs/backlog/docs/spinel-notes.md.md "Spinel's slab release stalls keys on transparent huge pages"
}

# The diagnostics display entry moves to the backlog of carat/domain/diagnostic.rb,
# which sweep eight's sprint file holds now (its task 3).
group_diagnostics_moved() {
  moved "diagnostics-moved" docs/sprints/sprint.20261209T055814Z.md "The diagnostics display leaves out navigation, the full text, and colors"
}

# The state file entry moves to the backlog of carat/adapters/editor_assembly.rb,
# whose save_recent_files writes it; sweep eight's sprint file holds it now (its
# task 4).
group_state_file_moved() {
  moved "state-file-moved" docs/sprints/sprint.20261209T055814Z.md "The state file is written through a link and without a lock"
}

# The image-viewer entry, a question and no defect, moves to docs/sprints/deferred.md
# with the question named.
group_image_viewer_deferred() {
  deferred=docs/sprints/deferred.md
  has "image-viewer-deferred: deferred.md holds the entry" "$deferred" '## An image-viewer plugin is under discussion'
  has "image-viewer-deferred: it names its heading" "$deferred" '- Heading: An image-viewer plugin is under discussion'
  has "image-viewer-deferred: it names its source" "$deferred" '- Source: the general backlog of docs/sprints/sprint.20261204T002453Z.md, task 3'
  has "image-viewer-deferred: it names the question" "$deferred" '- Question: whether the image-viewer plugin is built'
}

# The tabstop-or-8 fallback is Options#tab_width, spelled once, in the editing,
# insert, and view code and the frame presenter.
group_copies_tab_width() {
  for f in carat/use_cases/dispatcher.rb carat/use_cases/repeat_last.rb carat/use_cases/leave_insert.rb carat/use_cases/insert_tab.rb carat/use_cases/arrange_view.rb carat/adapters/frame_presenter.rb; do
    lacks "copies-tab-width: $f no more spells the fallback" "$f" 'tabstop > 0 ? '
    has "copies-tab-width: $f reads tab_width" "$f" '.tab_width'
  done
}

# Operate and RepeatLast call EditorState#clamp_col and keep no clamp of their own.
group_copies_clamp() {
  for f in carat/use_cases/operate.rb carat/use_cases/repeat_last.rb; do
    lacks "copies-clamp: $f keeps no private clamp" "$f" 'def clamp('
    has "copies-clamp: $f calls clamp_col" "$f" 'state.clamp_col('
  done
}

# The digit test of the ex handlers has one owner, ExHandler.digits?.
group_copies_digits() {
  has "copies-digits: ExHandler holds the digit test" carat/use_cases/ex/ex_handler.rb 'def self.digits?(text)'
  for f in tab_command_handler buffer_command_handler history_command_handler; do
    lacks "copies-digits: $f keeps no digit test of its own" carat/use_cases/ex/$f.rb 'def digits?('
    lacks "copies-digits: $f keeps no class digit test of its own" carat/use_cases/ex/$f.rb 'def self.digits?('
    lacks "copies-digits: $f asks no handler but ExHandler" carat/use_cases/ex/$f.rb 'HistoryCommandHandler.digits?'
  done
  has "copies-digits: the tab handler asks ExHandler" carat/use_cases/ex/tab_command_handler.rb 'ExHandler.digits?('
  has "copies-digits: the buffer handler asks ExHandler" carat/use_cases/ex/buffer_command_handler.rb 'ExHandler.digits?('
  has "copies-digits: the history handler asks ExHandler" carat/use_cases/ex/history_command_handler.rb 'ExHandler.digits?('
}

# UndoTree#redo_seq, which only its test read, is gone; the test reads the
# redo path of the current state, which answers its head through the public
# surface since head_of is private (buffer-list-private).
group_undo_redo_seq() {
  lacks "undo-redo-seq: UndoTree keeps no redo_seq" carat/domain/undo_tree.rb 'def redo_seq'
  lacks "undo-redo-seq: the undo tree test reads no redo_seq" test/domain_undo_tree.rb 'redo_seq'
  has "undo-redo-seq: the undo tree test reads the redo path of the current state" test/domain_undo_tree.rb 'tree.redo_path(1)'
}

# make types writes its signatures to tmp/.types/carat.rbs, a hidden
# directory spin does not scan, never to build/carat.rbs, which every later
# compile read; the note of docs/spinel-notes.md says it is fixed.
group_types_rbs() {
  recipe=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -n --no-print-directory types 2>&1)
  case $recipe in
    *build/carat.rbs*) echo "FAIL types-rbs (make types still names build/carat.rbs)"; fail=1 ;;
  esac
  case $recipe in
    *'--emit-rbs -o tmp/.types/carat.rbs'*) ;;
    *) echo "FAIL types-rbs (make types does not write tmp/.types/carat.rbs)"; fail=1 ;;
  esac
  lacks "types-rbs: the note no longer calls it open" docs/spinel-notes.md 'Open: `make types` leaves'
  has "types-rbs: the note says where the file is" docs/spinel-notes.md '`make types` writes `tmp/.types/carat.rbs`'
}

# The three Spinel entries of the Makefile backlog move to the backlog of
# docs/spinel-notes.md, whose open notes cite them.
group_spinel_moved() {
  f=docs/backlog/docs/spinel-notes.md.md
  moved "spinel-moved" "$f" "Spinel f34005bf miscompiles versioned entries and case constants"
  moved "spinel-moved" "$f" "Spinel loses the types of an array destructured inside a method"
  moved "spinel-moved" "$f" "Spinel answers a method's argument for some string returns"
}

# toolchain-clean removes SPINEL_SRC and PREFIX, whatever they are set to,
# and nothing else of tmp/, where the worktrees of the deliveries live.
group_toolchain_clean() {
  recipe=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -n --no-print-directory toolchain-clean SPINEL_SRC=/nope/src PREFIX=/nope/prefix 2>&1)
  case $recipe in
    *'rm -rf "/nope/src" "/nope/prefix"') ;;
    *) echo "FAIL toolchain-clean (the recipe is not rm -rf of SPINEL_SRC and PREFIX: $recipe)"; fail=1 ;;
  esac
  help=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make --no-print-directory help 2>&1 | grep '^  toolchain-clean')
  case $help in
    *'SPINEL_SRC and PREFIX'*'nothing else'*) ;;
    *) echo "FAIL toolchain-clean (the help line does not say SPINEL_SRC and PREFIX and nothing else: $help)"; fail=1 ;;
  esac
}

# Every target the help documents (a "## name:" line) is in .PHONY, so a file
# of the same name never makes it answer up to date.
group_phony() {
  phony=$(grep '^[.]PHONY:' Makefile)
  for t in $(sed -n 's/^## \([a-z-][a-z-]*\):.*/\1/p' Makefile); do
    case " $phony " in
      *" $t "*) ;;
      *) echo "FAIL phony ($t is documented in the help and missing from .PHONY)"; fail=1 ;;
    esac
  done
}

# BUILD_BINS is every bin/*.rb at build/bin, read from the directory: in a
# directory holding two programs, it names exactly those two binaries.
group_build_bins() {
  top=$(pwd)
  dir=$(mktemp -d "${TMPDIR:-/tmp}/carat-build-bins.XXXXXX")
  mkdir "$dir/bin"
  : > "$dir/bin/alpha.rb"
  : > "$dir/bin/beta-gamma.rb"
  got=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -s --no-print-directory -C "$dir" -f "$top/Makefile" --eval 'show-bins: ; @echo $(BUILD_BINS)' show-bins 2>&1)
  rm -rf "$dir"
  if [ "$got" != "build/bin/alpha build/bin/beta-gamma" ]; then
    echo "FAIL build-bins (BUILD_BINS over alpha.rb and beta-gamma.rb is: $got)"
    fail=1
  fi
}

# The run mode of tools/spinel_warnings.sh: run LABEL LOG WHAT -- COMMAND...
# streams the command's standard error (the timing lines apart) while it keeps
# all of it in LOG, passes its standard output on, fails with "LABEL: WHAT"
# when the command fails, and checks the warnings once, by their summary line,
# since the warning lines were streamed; build, test-one, bench, types, and
# gen-config run their compile through it.
group_spinel_run() {
  dir=$(mktemp -d "${TMPDIR:-/tmp}/carat-spinel-run.XXXXXX")
  cat > "$dir/stub" <<'STUB'
#!/bin/sh
echo "spinel-timing: phase=analysis ms=1.0" >&2
[ -n "${STUB_CLEAN:-}" ] || echo "spinel: x.rb:1:1: warning: a stub warning" >&2
echo "stub-output"
exit "${STUB_STATUS:-0}"
STUB
  chmod +x "$dir/stub"
  run() { sh tools/spinel_warnings.sh run lbl "$dir/log/lbl.log" "stub failed" -- "$dir/stub" > "$dir/out" 2> "$dir/err"; echo $? > "$dir/status"; }
  run
  [ "$(cat "$dir/status")" = 1 ] || { echo "FAIL spinel-run (a warning does not fail the run: status $(cat "$dir/status"))"; fail=1; }
  [ "$(grep -c 'warning: a stub warning' "$dir/err")" = 1 ] || { echo "FAIL spinel-run (the warning line is not printed exactly once)"; fail=1; }
  has "spinel-run: the summary line is printed" "$dir/err" 'lbl: Spinel printed 1 warning'
  lacks "spinel-run: no timing line is streamed" "$dir/err" 'spinel-timing'
  has "spinel-run: the log keeps the timing line" "$dir/log/lbl.log" 'spinel-timing: phase=analysis'
  has "spinel-run: the log keeps the warning" "$dir/log/lbl.log" 'a stub warning'
  has "spinel-run: standard output is passed on" "$dir/out" 'stub-output'
  STUB_CLEAN=1 run
  [ "$(cat "$dir/status")" = 0 ] || { echo "FAIL spinel-run (a clean run fails: status $(cat "$dir/status"))"; fail=1; }
  [ ! -s "$dir/err" ] || { echo "FAIL spinel-run (a clean run is not silent on standard error)"; fail=1; }
  STUB_CLEAN=1 STUB_STATUS=3 run
  [ "$(cat "$dir/status")" = 1 ] || { echo "FAIL spinel-run (a failed command does not fail the run)"; fail=1; }
  has "spinel-run: a failed command says what failed" "$dir/err" 'lbl: stub failed'
  for t in build bench types gen-config 'test-one T=test/lint.rb'; do
    recipe=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -n --no-print-directory $t 2>&1)
    case $recipe in
      *'spinel_warnings.sh run '*) ;;
      *) echo "FAIL spinel-run (make $t does not compile through the run mode)"; fail=1 ;;
    esac
  done
  rm -rf "$dir"
}

# The timed development compile of dev-build, test-build, and bench-budget is
# one define, dev_compile, run through the run mode of spinel_warnings.sh.
group_dev_compile() {
  has "dev-compile: the Makefile defines dev_compile" Makefile 'define dev_compile'
  n=$(grep -c -E '^[[:space:]]+@SP_TIMING=1' Makefile)
  if [ "$n" != 1 ]; then
    echo "FAIL dev-compile ($n recipe lines set SP_TIMING=1, not one)"
    fail=1
  fi
  for t in dev-build test-build bench-budget; do
    recipe=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -n --no-print-directory $t 2>&1)
    case $recipe in
      *"spinel_warnings.sh run $t "*) ;;
      *) echo "FAIL dev-compile (make $t does not compile through the run mode)"; fail=1 ;;
    esac
  done
}

# spinel-rev prints SPINEL_REF when it is a commit and fails on anything
# else, a branch name that a checkout's remote could resolve included, so it
# never answers CI an empty cache key.
group_spinel_rev() {
  dir=$(mktemp -d "${TMPDIR:-/tmp}/carat-spinel-rev.XXXXXX")
  git init -q "$dir/origin"
  git -C "$dir/origin" -c user.name=probe -c user.email=probe commit -q --allow-empty -m probe
  git -C "$dir/origin" branch -q -M main
  git init -q "$dir/src"
  git -C "$dir/src" remote add origin "$dir/origin"
  sha=0123456789abcdef0123456789abcdef01234567
  got=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -s --no-print-directory spinel-rev SPINEL_REF=$sha SPINEL_SRC="$dir/src" 2>&1)
  [ "$got" = "$sha" ] || { echo "FAIL spinel-rev (a commit is not printed as it is: $got)"; fail=1; }
  for ref in main nothing; do
    if got=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -s --no-print-directory spinel-rev SPINEL_REF=$ref SPINEL_SRC="$dir/src" 2>&1); then
      echo "FAIL spinel-rev (SPINEL_REF=$ref, not a commit, passes with: $got)"
      fail=1
    fi
  done
  rm -rf "$dir"
}

# make snapshots notes each test the runner exits nonzero on, writes the
# other snapshots, and fails after the loop, so a crash's output is not
# quietly taken for the test's snapshot.
group_snapshots_crash() {
  top=$(pwd)
  dir=$(mktemp -d "${TMPDIR:-/tmp}/carat-snapshots.XXXXXX")
  mkdir "$dir/test"
  : > "$dir/test/alpha.rb"
  : > "$dir/test/beta.rb"
  printf '#!/bin/sh\n[ "$1" = beta ] && { echo crash; exit 7; }\necho "ran $1"\n' > "$dir/runner"
  chmod +x "$dir/runner"
  out=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -s --no-print-directory -C "$dir" -f "$top/Makefile" -o build -o test-build snapshots TEST_BIN="$dir/runner" 2>&1)
  status=$?
  [ "$status" != 0 ] || { echo "FAIL snapshots-crash (make snapshots passes though the runner crashed on beta)"; fail=1; }
  case $out in
    *'snapshots: beta exited 7'*) ;;
    *) echo "FAIL snapshots-crash (no line says beta exited 7: $out)"; fail=1 ;;
  esac
  has "snapshots-crash: the other snapshots are written" "$dir/test/alpha.rb.expected" 'ran alpha'
  rm -rf "$dir"
}

# make doctor checks the tools CLAUDE.md's Stack says a clone needs beside the
# compiler: make, git, and curl, and node, which the README names for OpenSpec.
group_doctor_tools() {
  recipe=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -n --no-print-directory doctor 2>&1)
  tools=$(printf '%s\n' "$recipe" | sed -n 's/.*for tool in \([^;]*\);.*/\1/p')
  for tool in spinel spin cc make git curl node; do
    case " $tools " in
      *" $tool "*) ;;
      *) echo "FAIL doctor-tools (the doctor loop does not check $tool)"; fail=1 ;;
    esac
  done
}

# The help lines of tools-test and docs-lint name what they run: the four
# scripts tools_test.sh covers beyond the older list, and the secrets and the
# queues the docs lint checks.
group_help_tools_test() {
  help=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make --no-print-directory help 2>&1)
  line=$(printf '%s\n' "$help" | grep '^  tools-test ')
  for s in open_pr.sh scan_text.sh pr_scan.sh rules.sh; do
    case $line in
      *"tools/$s"*) ;;
      *) echo "FAIL help-tools-test (the tools-test help does not name tools/$s)"; fail=1 ;;
    esac
  done
  line=$(printf '%s\n' "$help" | grep '^  docs-lint ')
  for w in secret queue; do
    case $line in
      *"$w"*) ;;
      *) echo "FAIL help-tools-test (the docs-lint help does not name the $w check)"; fail=1 ;;
    esac
  done
}

# The Makefile's comments say where things are: the header names what the
# targets call, the SPINEL_REF comment sends the header regeneration to
# spinel-header, and the comment on the CI stages says build runs on a push
# to main.
group_makefile_comments() {
  has "makefile-comments: the header names what the targets call" Makefile '# Every target is a thin wrapper over spin, spinel, OpenSpec, or a script under'
  lacks "makefile-comments: the header no longer says spin or OpenSpec alone" Makefile 'thin wrapper over spin, Spinel'
  has "makefile-comments: the SPINEL_REF comment names spinel-header" Makefile '(see the spinel-header target)'
  lacks "makefile-comments: the SPINEL_REF comment no longer names toolchain" Makefile '(see the toolchain target)'
  has "makefile-comments: the CI comment says where build runs" Makefile 'except build, which runs on a push to main'
  lacks "makefile-comments: the CI comment no longer says but build on main" Makefile 'but build on main.'
}

# test-one spells the compiled test once, as ONE_BIN, and the maxima of
# bench-budget are SCENARIO_BUDGETS, since lh-float is no picker: in the
# Makefile, its help, and the CI comment.
group_scenario_budgets() {
  n=$(grep -c -F '$(ONE_DIR)/$(basename $(notdir $(T)))' Makefile)
  if [ "$n" != 1 ]; then
    echo "FAIL scenario-budgets (the Makefile spells the compiled test of test-one on $n lines, not one)"
    fail=1
  fi
  has "scenario-budgets: ONE_BIN is defined" Makefile 'ONE_BIN '
  lacks "scenario-budgets: the Makefile has no PICKER_BUDGETS" Makefile 'PICKER_BUDGETS'
  has "scenario-budgets: the Makefile has SCENARIO_BUDGETS" Makefile 'SCENARIO_BUDGETS ?= lh-float:'
  lacks "scenario-budgets: the CI comment has no PICKER_BUDGETS" .github/workflows/ci.yml 'PICKER_BUDGETS'
  has "scenario-budgets: the CI comment names SCENARIO_BUDGETS" .github/workflows/ci.yml 'SCENARIO_BUDGETS'
}

# The Variables line of make help names every variable a target reads, and
# the check help says every stage, the push's and CI's, not everything a
# push needs, which is FAST_STAGES.
group_help_variables() {
  help=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make --no-print-directory help 2>&1)
  vars=$(printf '%s\n' "$help" | grep '^Variables:')
  for v in ALLOC_BUDGET SCENARIO_BUDGETS SCENARIOS ANALYSIS_ROOTS ANALYSIS_ROUNDS ANALYSIS_MS BASE_METRICS TIME_TOLERANCE S NAME GROUP DIR ACTION SPEC; do
    case "$vars " in
      *" $v="*) ;;
      *) echo "FAIL help-variables (the Variables line does not name $v)"; fail=1 ;;
    esac
  done
  line=$(printf '%s\n' "$help" | grep '^  check ')
  case $line in
    *'every stage'*) ;;
    *) echo "FAIL help-variables (the check help does not say every stage: $line)"; fail=1 ;;
  esac
  case $line in
    *'everything a push needs'*) echo "FAIL help-variables (the check help still says everything a push needs)"; fail=1 ;;
  esac
}

# The checkout of the Spinel source runs in tools/spinel_checkout.sh SRC
# REF, which reads no global or system git configuration and refuses
# a risky key (tools/rules.sh's RISKY_CONFIG) or a hook in the checkout's own
# configuration, which a stage can write since the workflow shares the
# checkout with the worktree of a delivery. The Makefile makes the checkout
# and adds its remote, the one line that holds the clone address.
group_checkout_config() {
  script=tools/spinel_checkout.sh
  has "checkout-config: the Makefile runs the script" Makefile 'sh tools/spinel_checkout.sh "$(SPINEL_SRC)" "$(SPINEL_REF)"'
  lacks "checkout-config: the Makefile runs no git of its own on the checkout" Makefile 'git -C "$(SPINEL_SRC)" fetch'
  if [ ! -f "$script" ]; then
    echo "FAIL checkout-config ($script is not written)"
    fail=1
    return
  fi
  dir=$(mktemp -d "${TMPDIR:-/tmp}/carat-checkout.XXXXXX")
  git init -q "$dir/origin"
  git -C "$dir/origin" -c user.name=probe -c user.email=probe commit -q --allow-empty -m probe
  sha=$(git -C "$dir/origin" rev-parse HEAD)
  git init -q "$dir/src"
  git -C "$dir/src" remote add origin "$dir/origin"
  printf '[core]\n\tfsmonitor = touch %s/marker-global\n' "$dir" > "$dir/global"
  if ! GIT_CONFIG_GLOBAL="$dir/global" sh "$script" "$dir/src" "$sha" > "$dir/out" 2>&1; then
    echo "FAIL checkout-config (a clean checkout fails: $(cat "$dir/out"))"
    fail=1
  fi
  [ "$(git -C "$dir/src" rev-parse HEAD 2>/dev/null)" = "$sha" ] || { echo "FAIL checkout-config (the checkout is not at the commit)"; fail=1; }
  [ ! -e "$dir/marker-global" ] || { echo "FAIL checkout-config (a global git configuration ran a command)"; fail=1; }
  git -C "$dir/src" config core.fsmonitor "touch $dir/marker-local"
  if sh "$script" "$dir/src" "$sha" > "$dir/out" 2>&1; then
    echo "FAIL checkout-config (a risky key of the checkout's configuration passes)"
    fail=1
  fi
  has "checkout-config: the refusal names the key" "$dir/out" 'core.fsmonitor'
  [ ! -e "$dir/marker-local" ] || { echo "FAIL checkout-config (the risky key ran a command)"; fail=1; }
  git -C "$dir/src" config --unset core.fsmonitor
  mkdir -p "$dir/src/.git/hooks"
  printf '#!/bin/sh\ntouch "%s/marker-hook"\n' "$dir" > "$dir/src/.git/hooks/post-checkout"
  chmod +x "$dir/src/.git/hooks/post-checkout"
  if sh "$script" "$dir/src" "$sha" > "$dir/out" 2>&1; then
    echo "FAIL checkout-config (a hook of the checkout passes)"
    fail=1
  fi
  [ ! -e "$dir/marker-hook" ] || { echo "FAIL checkout-config (the hook ran)"; fail=1; }
  rm -rf "$dir"
}

# bench-budget gates the grep allocations in its budgets run and prints no
# second grep run: make metrics measures that scenario's time and its
# allocations, so the grep runs over 150,000 lines are spent once per check.
group_bench_grep_once() {
  recipe=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -n --no-print-directory bench-budget 2>&1)
  n=$(printf '%s\n' "$recipe" | grep -c 'sh bench/run.sh grep$' || true)
  if [ "$n" != 0 ]; then
    echo "FAIL bench-grep-once (bench-budget still runs the grep scenario on its own)"
    fail=1
  fi
  case $recipe in
    *'sh bench/run.sh --budgets'*) ;;
    *) echo "FAIL bench-budget (the budgets run is gone)"; fail=1 ;;
  esac
  help=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make --no-print-directory help 2>&1 | grep '^  bench-budget ')
  case $help in
    *'then print the time per key'*) echo "FAIL bench-grep-once (the help still promises the grep time per key)"; fail=1 ;;
  esac
}

# The command-line popup scenario (cmdline-tab) has a maximum in
# SCENARIO_BUDGETS, about 1.6 times its recorded 79.5 objects per key, so a
# later change cannot raise it unnoticed.
group_cmdline_budget() {
  budgets=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -n --no-print-directory bench-budget 2>&1 | sed -n 's/.*--budgets "\([^"]*\)".*/\1/p')
  max=$(printf '%s\n' "$budgets" | tr ' ' '\n' | awk -F: '$1 == "cmdline-tab" { print $2 }')
  case $max in
    '' | *[!0-9]*) echo "FAIL cmdline-budget (SCENARIO_BUDGETS has no cmdline-tab maximum: $budgets)"; fail=1 ;;
    *)
      if [ "$max" -le 80 ] || [ "$max" -gt 160 ]; then
        echo "FAIL cmdline-budget (the cmdline-tab maximum $max is not within 1 to 2 times 79.5)"
        fail=1
      fi
      ;;
  esac
  has "cmdline-budget: the help names the scenario" Makefile 'reading, or cmdline-tab scenario'
}

# The OpenSpec pin entry, which asks for a lockfile and an installed binary,
# moves to docs/sprints/deferred.md with the question named: the lockfile
# holds the registry addresses of its packages, which the no-URL rule forbids,
# and the change edits the contributor guard's allowlist.
group_openspec_deferred() {
  deferred=docs/sprints/deferred.md
  h='The OpenSpec pin leaves its transitive dependencies unpinned (`pr-trust-lows` security Low (5), three passes, and quality advisory)'
  has "openspec-deferred: deferred.md holds the entry" "$deferred" "## $h"
  has "openspec-deferred: it names its heading" "$deferred" "- Heading: $h"
  has "openspec-deferred: it names its source" "$deferred" '- Source: the Makefile backlog of docs/sprints/sprint.20261204T002453Z.md, task 4'
  has "openspec-deferred: it names the question" "$deferred" '- Question: how the OpenSpec dependencies are pinned'
}

# The analysis budget entry and the finder budget entry move to
# docs/backlog/Makefile.md: each stands on a measured run of the toolchain at
# the pin, which the delivery has not.
group_makefile_backlog() {
  f=docs/backlog/Makefile.md
  moved "makefile-backlog" "$f" "The analysis budget warns on every build and passes a non-numeric rounds value"
  moved "makefile-backlog" "$f" "The finder budget adds about 25 seconds to bench-budget"
}

# Floats have a place in the architecture: the Entities sentence lists them
# beside windows and layouts, and a rule says what a float is, that the frame
# presenter paints it last in the FLOAT_LAYER group layer, and that an overlay
# is a float; the file stays within its docs-lint budget.
group_architecture_floats() {
  f=docs/architecture.md
  has "architecture-floats: Entities lists floats" "$f" 'windows and layouts, floats'
  has "architecture-floats: a float is kept in its tab page, not the layout tree" "$f" 'never in the layout tree'
  has "architecture-floats: the frame presenter paints floats last" "$f" 'paints floats last'
  has "architecture-floats: the float group layer is named" "$f" '`FLOAT_LAYER`'
  has "architecture-floats: an overlay is a float" "$f" 'an overlay is a float, not a new painting path'
  size=$(wc -c < "$f")
  if [ "$size" -gt 30000 ]; then
    echo "FAIL architecture-floats ($f is $size bytes, over its budget of 30000)"
    fail=1
  fi
}

# The Child processes decision names the process port's capture as the
# one-shot path: no code uses Open3, and ProcessRunner#capture runs a short
# command with Process.spawn and no shell. The file stays within its budget.
group_one_shot_capture() {
  f=docs/architecture.md
  has "one-shot-capture: the decision names capture" "$f" "the process port's \`capture\` for one-shot tools"
  lacks "one-shot-capture: Open3 is not the one-shot path" "$f" '`Open3` for one-shot tools'
  size=$(wc -c < "$f")
  if [ "$size" -gt 30000 ]; then
    echo "FAIL one-shot-capture ($f is $size bytes, over its budget of 30000)"
    fail=1
  fi
}

# The TerminalPort row says how background is answered: AnsiTerminal asks
# OSC 11 at its first read, FakeTerminal answers unknown until a test answers;
# the cells the row had before keep their words. The file stays within its budget.
group_terminal_row() {
  f=docs/architecture.md
  row=$(grep -m 1 '^| `TerminalPort` ' "$f")
  case $row in
    *'`NO_COLOR` for `no_color?` once, and asks OSC 11 at its first read for `background` |'*) ;;
    *) echo "FAIL terminal-row (the Driver cell says nothing of OSC 11: $row)"; fail=1 ;;
  esac
  case $row in
    *'a `no_color` writer (default false), `background` unknown until a test answers |') ;;
    *) echo "FAIL terminal-row (the Test double cell says nothing of an unknown background: $row)"; fail=1 ;;
  esac
  case $row in
    *'`FakeTerminal` with scripted keys, captured output, 256 colors, a `no_color` writer (default false)'*) ;;
    *) echo "FAIL terminal-row (the Test double cell lost its earlier words: $row)"; fail=1 ;;
  esac
  size=$(wc -c < "$f")
  if [ "$size" -gt 30000 ]; then
    echo "FAIL terminal-row ($f is $size bytes, over its budget of 30000)"
    fail=1
  fi
}

# The Vim messages entry moves to docs/backlog/carat/domain/messages.rb.md,
# whole with its second record, and says what the recheck found: the one fix
# is a change of eighteen files and test/lint.rb that only a compiled run of
# the tests can show, and E477 already has its home in Domain::Messages.
group_messages_moved() {
  f=docs/backlog/carat/domain/messages.rb.md
  moved "messages-moved" "$f" "Vim messages are spelled in several files"
  has "messages-moved: the second record travels with the entry" "$f" 'Raised again as "Eight Vim messages are spelled in more than one file"'
  has "messages-moved: the recheck names the delivery's base" "$f" '- Rechecked: at 480a6a3d, the base of the backlog-sweep delivery: still open'
  has "messages-moved: the recheck says E477 has its home" "$f" 'E477 has its home in `Domain::Messages`'
  has "messages-moved: the recheck says why it moves" "$f" 'compiled run of test/lint.rb'
}

group_accounted_6() { accounted 6; }

# HandleKey looks the completion layer up once per key: step asks the layer
# for the key, and complete runs the match it was handed, with no second
# lookup and no completion_key? helper that asks again.
group_completion_lookup_once() {
  f=carat/use_cases/handle_key.rb
  n=$(grep -c -F 'Domain::Mode::COMPLETION' "$f")
  if [ "$n" -ne 1 ]; then
    echo "FAIL completion-lookup-once ($f names the completion layer in $n lookups, not one)"
    fail=1
  fi
  lacks "completion-lookup-once: no helper asks the layer a second time" "$f" 'def completion_key?'
}

# HandleKey closes the key hints through HideKeyHints with no guard of its
# own, so the check is made in HideKeyHints alone, as ShowKeyHints calls it,
# and HandleKey holds no key hints record only to ask it.
group_hints_guard() {
  f=carat/use_cases/handle_key.rb
  lacks "hints-guard: no guard before the call" "$f" '@key_hints.showing?'
  lacks "hints-guard: no key hints record held to guard it" "$f" 'attr_reader :key_hints'
  has "hints-guard: the call is made for every key" "$f" '@hide_key_hints.call(state)'
  has "hints-guard: HideKeyHints says the check is its own" carat/use_cases/discovery/hide_key_hints.rb 'HandleKey calls it for every key'
}

# The bytes of the signature triggers and the listchars scans have names:
# Domain::Key holds OPEN_PAREN, COMMA, and COLON beside CR and SPACE, and
# HandleKey and Options use them in place of the bare 40, 44, and 58.
group_named_bytes() {
  key=carat/domain/key.rb
  has "named-bytes: Key names the open parenthesis" "$key" 'OPEN_PAREN = 40'
  has "named-bytes: Key names the comma" "$key" 'COMMA = 44'
  has "named-bytes: Key names the colon" "$key" 'COLON = 58'
  lacks "named-bytes: HandleKey compares no bare 40" carat/use_cases/handle_key.rb 'code == 40'
  lacks "named-bytes: HandleKey compares no bare 44" carat/use_cases/handle_key.rb 'code == 44'
  has "named-bytes: HandleKey names the triggers" carat/use_cases/handle_key.rb 'Domain::Key::OPEN_PAREN'
  lacks "named-bytes: Options scans for no bare 44" carat/domain/options.rb 'getbyte(at) != 44'
  lacks "named-bytes: Options ends an item at no bare 44" carat/domain/options.rb 'getbyte(stop) != 44'
  lacks "named-bytes: Options finds a colon by no bare 58" carat/domain/options.rb 'getbyte(colon) != 58'
}

# step clears the message once, before the Enter and Space check that a
# message of several lines asks for, with no second clear in its branch.
group_step_clear_once() {
  f=carat/use_cases/handle_key.rb
  n=$(grep -c -F 'state.clear_message' "$f")
  if [ "$n" -ne 1 ]; then
    echo "FAIL step-clear-once ($f clears the message in $n places, not one)"
    fail=1
  fi
}

# The paste row of docs/compatibility.md says there is no replace mode to
# paste into: no key enters Mode::REPLACE (`R` is not implemented), which
# only the status bar, the cursor shape, and the typing check name, so
# Neovim's overwrite of the pasted text is a gap in that missing command.
group_paste_replace_gap() {
  c=docs/compatibility.md
  has "paste-replace-gap: the paste row names the replace mode" "$c" 'Replace mode has no key that enters it'
  has "paste-replace-gap: the row names the missing command" "$c" '`R` is not implemented'
  has "paste-replace-gap: the row says what Neovim does" "$c" 'where Neovim overwrites with the pasted text'
  if grep -r -q -F 'mode = Domain::Mode::REPLACE' carat; then
    echo "FAIL paste-replace-gap (a key enters replace mode: the row is out of date)"
    fail=1
  fi
}

# tools/gates.sh's header says which docs checks take a proposal's escape: a
# make target or an agent, command, or workflow file added or removed takes
# none, and only a changed process file takes the stays escape.
group_gates_header() {
  g=tools/gates.sh
  has "gates-header: additions and removals take no escape" "$g" 'files added or removed take no proposal escape; only a'
  has "gates-header: a changed process file takes the escape" "$g" 'changed process file takes the stays escape of its proposal'
}

# The constructor rule of docs/conventions.md says where a shared object is
# kept: in a reader, or, for a holder under READERLESS_DIRS, recorded in the
# wiring ledger, which docs/examples.md describes.
group_readerless_doc() {
  c=docs/conventions.md
  has "readerless-doc: the rule names the directories without a reader" "$c" 'a holder under `READERLESS_DIRS`'
  has "readerless-doc: the rule names the wiring ledger" "$c" 'recorded in the wiring ledger'
  has "readerless-doc: the rule sends the reader to the examples" "$c" '(`docs/examples.md`)'
}

# The constructor rule of docs/conventions.md states its exemption: lint
# checks the layer files and records, so Carat::Testing and the plugin classes
# take positional arguments (Testing.new(name), Tree.new(root, ...)).
group_constructor_exemption() {
  c=docs/conventions.md
  has "constructor-exemption: the rule names the exempt classes" "$c" '`Carat::Testing` and the classes under `carat/plugins/`'
  has "constructor-exemption: the rule says what they take" "$c" 'take positional arguments'
  has "constructor-exemption: the rule gives the two examples" "$c" '`Testing.new(name)` and `Tree.new(root, show_hidden, ignore)`'
}

# The Stack of docs/conventions.md names node among what a clone needs, as the
# README does, since make doctor checks it for OpenSpec.
group_stack_node() {
  has "stack-node: the Stack names node" docs/conventions.md 'a C compiler, `make`, `git`, `curl`, and `node`, which runs OpenSpec'
}

# make doctor checks spinel-doctor, which make toolchain installs and make
# diagnose runs, and its help line and the make table of docs/conventions.md
# name it.
group_doctor_spinel_doctor() {
  recipe=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make -n --no-print-directory doctor 2>&1)
  tools=$(printf '%s\n' "$recipe" | sed -n 's/.*for tool in \([^;]*\);.*/\1/p')
  case " $tools " in
    *" spinel-doctor "*) ;;
    *) echo "FAIL doctor-spinel-doctor (the doctor loop does not check spinel-doctor)"; fail=1 ;;
  esac
  has "doctor-spinel-doctor: the help line names it" Makefile '## doctor: check that spinel, spinel-doctor, spin,'
  has "doctor-spinel-doctor: the make table names it" docs/conventions.md '| `make doctor` | Check that `spinel`, `spinel-doctor`, `spin`,'
}

# Keymap#bind has no caller, so it goes: bind_owned and bind_text are the
# methods that bind, and the map names no method of Keymap.
group_keymap_bind() {
  f=carat/domain/keymap.rb
  lacks "keymap-bind: Keymap holds no bind method" "$f" 'def bind(mode, codes, value)'
  lacks "keymap-bind: nor the signature it had" "$f" '#: (Symbol, Array[Integer], String?) -> void'
  has "keymap-bind: bind_owned stays" "$f" 'def bind_owned(mode, codes, value, owner, builtin)'
}

# Keymap's apply, bind_text, and holder_of are called by the keymap's own
# methods alone (add_scoped binds the scoped lines through bind_text), so
# each is defined below private, and no test reads holder_of.
group_keymap_private() {
  f=carat/domain/keymap.rb
  below=$(grep -n '^      private$' "$f" | head -n 1 | cut -d: -f1)
  for m in apply bind_text holder_of; do
    at=$(grep -n "^      def $m(" "$f" | head -n 1 | cut -d: -f1)
    if [ -z "$at" ] || [ -z "$below" ] || [ "$at" -lt "$below" ]; then
      echo "FAIL keymap-private: $m is not defined below private in $f"
      fail=1
    fi
  done
  lacks "keymap-private: no test calls holder_of" test/domain_keymap.rb '.holder_of('
}

# The keys of a binding are parsed and checked in one private parse_keys
# (the notation error, an empty key, more than MAX_KEYS keys), which
# bind_text, name_group, and the check of a scoped line all use, so the
# messages are written once and the notation is parsed there and for a
# value that is a key sequence only.
group_keymap_one_parse() {
  f=carat/domain/keymap.rb
  has "keymap-one-parse: parse_keys is a private helper" "$f" 'def parse_keys(keys, leader)'
  texts=$(grep -c -F 'more than #{MAX_KEYS} keys' "$f")
  if [ "$texts" -ne 1 ]; then
    echo "FAIL keymap-one-parse: the MAX_KEYS message is written $texts times in $f, not once"
    fail=1
  fi
  texts=$(grep -c -F 'KeyNotation.parse(' "$f")
  if [ "$texts" -ne 2 ]; then
    echo "FAIL keymap-one-parse: $f parses notation in $texts places, not two (parse_keys and sequence_of)"
    fail=1
  fi
}

# unbind descends the trie once, keeping the nodes it visits in a trail, and
# prunes from the trail deepest first, with no walk from the root for each
# depth it prunes.
group_keymap_unbind_once() {
  body=$(awk '/^      def unbind\(/ { on = 1 } on { print } on && /^      end$/ { exit }' carat/domain/keymap.rb)
  if [ -z "$body" ]; then
    echo "FAIL keymap-unbind-once: carat/domain/keymap.rb has no unbind"
    fail=1
    return
  fi
  case $body in
    *'trail'*) ;;
    *) echo "FAIL keymap-unbind-once: unbind keeps no trail of the nodes it visits"; fail=1 ;;
  esac
  # The trail starts at root(mode) once; a second mention is a second walk.
  starts=$(printf '%s\n' "$body" | grep -c 'root(mode)')
  if [ "$starts" -gt 1 ]; then
    echo "FAIL keymap-unbind-once: unbind walks again from root(mode)"
    fail=1
  fi
  loops=$(printf '%s\n' "$body" | grep -c 'while ')
  if [ "$loops" -ne 2 ]; then
    echo "FAIL keymap-unbind-once: unbind has $loops loops, not two (one descent and one prune)"
    fail=1
  fi
}

# Keymap and ControlText name the files they use: keymap.rb requires
# key_notation and mode, control_text.rb requires utf8, so neither works
# only by the order of the requires in carat.rb.
group_keymap_requires() {
  has "keymap-requires: keymap.rb requires key_notation" carat/domain/keymap.rb 'require_relative "key_notation"'
  has "keymap-requires: keymap.rb requires mode" carat/domain/keymap.rb 'require_relative "mode"'
  has "keymap-requires: control_text.rb requires utf8" carat/domain/control_text.rb 'require_relative "utf8"'
}

# The parts of the sprint-14 tidy entry that name files outside the keymap
# move to the backlog of each file, each with a Rechecked line: display_col
# of the frame presenter, the class comments of the process runner, the
# window requests, and the file requests, and the file requests' second
# deadline spelled beside the process runner's. The format_docs.rb and
# markdown_text.rb part is gone: FormatDocs takes a DocsSurface now. Sweep
# eight's sprint file holds the frame presenter's and the window requests'
# parts now (its tasks 5 and 15).
group_tidy_moved() {
  h="Small surface and wording tidy of the sweep (sprint-14 sweep quality)"
  moved "tidy-moved" docs/sprints/sprint.20261209T055814Z.md "$h"
  has "tidy-moved: the frame presenter part names display_col" docs/sprints/sprint.20261209T055814Z.md '`display_col`'
  moved "tidy-moved" docs/backlog/carat/drivers/process_runner.rb.md "$h"
  has "tidy-moved: the process runner part names its class comment" docs/backlog/carat/drivers/process_runner.rb.md 'class comment'
  moved "tidy-moved" docs/sprints/sprint.20261209T055814Z.md "$h"
  has "tidy-moved: the window requests part names its class comment" docs/sprints/sprint.20261209T055814Z.md 'class comment'
  moved "tidy-moved" docs/backlog/carat/use_cases/plugins/file_requests.rb.md "$h"
  has "tidy-moved: the file requests part names the deadline" docs/backlog/carat/use_cases/plugins/file_requests.rb.md 'CAPTURE_SECONDS'
}

group_accounted_9() { accounted 9; }

# any_modified? and number_of have no production caller (Quit and QuitAll
# ask first_unsaved, and a list position is no buffer number), so both go
# with their signatures, and the tests ask modified_buffer.nil? instead.
group_buffer_list_dead() {
  f=carat/domain/buffer_list.rb
  lacks "buffer-list-dead: BufferList holds no any_modified?" "$f" 'def any_modified?'
  lacks "buffer-list-dead: BufferList holds no number_of" "$f" 'def number_of(target)'
  for t in test/domain_buffer_list.rb test/editor_tabs.rb test/editor_cmdline.rb; do
    lacks "buffer-list-dead: $t does not call any_modified?" "$t" 'any_modified?'
  done
  lacks "buffer-list-dead: test/domain_buffer_list.rb does not call number_of" test/domain_buffer_list.rb 'number_of('
}

# first_unsaved takes no flag: Quit asks hidden_modified, as every way it
# reaches there has the current buffer checked or lost already, and
# QuitAll asks first_unsaved for the whole walk.
group_buffer_list_flag() {
  f=carat/domain/buffer_list.rb
  lacks "buffer-list-flag: first_unsaved takes no flag" "$f" 'def first_unsaved(hidden_only)'
  has "buffer-list-flag: first_unsaved takes no argument" "$f" 'def first_unsaved'
  lacks "buffer-list-flag: its signature has no bool" "$f" '#: (bool) -> Buffer?'
  has "buffer-list-flag: Quit asks hidden_modified" carat/use_cases/files/quit.rb '@buffers.hidden_modified'
  lacks "buffer-list-flag: Quit passes no flag" carat/use_cases/files/quit.rb 'first_unsaved('
  lacks "buffer-list-flag: QuitAll passes no flag" carat/use_cases/files/quit_all.rb 'first_unsaved(false)'
  lacks "buffer-list-flag: the rows pass no flag" test/domain_buffer_list.rb 'first_unsaved(false)'
  lacks "buffer-list-flag: the rows ask hidden_modified" test/domain_buffer_list.rb 'first_unsaved(true)'
}

# step_from indexes the positions of the file buffers, gathered once by a
# private file_indices, modulo their count, with no sentinel walk; file_count
# stays public for the tab row and the tab bar.
group_buffer_list_step() {
  f=carat/domain/buffer_list.rb
  body=$(awk '/^      def step_from\(/ { on = 1 } on { print } on && /^      end$/ { exit }' "$f")
  if [ -z "$body" ]; then
    echo "FAIL buffer-list-step: $f has no step_from"
    fail=1
    return
  fi
  case $body in
    *'file_indices'*) ;;
    *) echo "FAIL buffer-list-step: step_from does not index the file buffers' positions"; fail=1 ;;
  esac
  case $body in
    *'start'*) echo "FAIL buffer-list-step: step_from keeps a sentinel start"; fail=1 ;;
  esac
  loops=$(printf '%s\n' "$body" | grep -c 'while ')
  if [ "$loops" -ne 0 ]; then
    echo "FAIL buffer-list-step: step_from has $loops loops, not none"
    fail=1
  fi
  below=$(grep -n '^      private$' "$f" | head -n 1 | cut -d: -f1)
  at=$(grep -n '^      def file_indices' "$f" | head -n 1 | cut -d: -f1)
  if [ -z "$at" ] || [ -z "$below" ] || [ "$at" -lt "$below" ]; then
    echo "FAIL buffer-list-step: file_indices is not defined below private in $f"
    fail=1
  fi
  has "buffer-list-step: file_count stays public" "$f" 'def file_count'
}

# The comments of BufferList and OpenFile say buffers listed or not, since a
# jump leaves a buffer unlisted in the list; hand_tab says its callers refuse
# a modified buffer left with E37, so it has no guard for it, and a domain row
# holds each of the guards that remain.
group_buffer_list_comments() {
  f=carat/domain/buffer_list.rb
  has "buffer-list-comments: the class comment says listed or not" "$f" '# The buffers in order, listed or not'
  lacks "buffer-list-comments: for_path does not say listed" "$f" '# The listed buffer with that path, or nil.'
  has "buffer-list-comments: for_path says listed or not" "$f" '# The buffer with that path, listed or not, or nil.'
  lacks "buffer-list-comments: with_id does not say listed" "$f" '# The listed buffer with the id, or nil.'
  has "buffer-list-comments: with_id says listed or not" "$f" '# The buffer with the id, listed or not, or nil.'
  lacks "buffer-list-comments: scratch_for does not say listed" "$f" '# The listed scratch buffer a plugin owns'
  lacks "buffer-list-comments: hand_tab has no modified guard" "$f" 'left.modified? || tabs.shown?(left)'
  has "buffer-list-comments: hand_tab names the callers' E37" "$f" 'refuse a modified left with E37'
  lacks "buffer-list-comments: OpenFile does not call the result listed" carat/use_cases/files/open_file.rb 'the buffer already listed for'
  has "buffer-list-comments: a row holds the guards of hand_tab" test/domain_buffer_list.rb 'hand_tab'
}

# first_file and last_file were one scan twice, so both go: SwitchBuffer takes
# the first file buffer as file_at(1) and the last as file_at(file_count) in
# a branch each, with no ternary in the branch that already chose.
group_buffer_list_first_last() {
  f=carat/domain/buffer_list.rb
  lacks "buffer-list-first-last: BufferList holds no first_file" "$f" 'def first_file'
  lacks "buffer-list-first-last: BufferList holds no last_file" "$f" 'def last_file'
  s=carat/use_cases/buffers/switch_buffer.rb
  lacks "buffer-list-first-last: SwitchBuffer calls no first_file" "$s" 'first_file'
  lacks "buffer-list-first-last: SwitchBuffer calls no last_file" "$s" 'last_file'
  lacks "buffer-list-first-last: SwitchBuffer re-tests the target in a ternary" "$s" 'request.target == :first ?'
  has "buffer-list-first-last: the first file buffer is file_at(1)" "$s" 'file_at(1)'
  has "buffer-list-first-last: the last is file_at(file_count)" "$s" 'file_at(@buffers.file_count)'
}

# load and enter decide whether a new buffer takes the number of the empty
# buffer a window shows in one private reuses?, so the two cannot drift.
group_buffer_list_reuse() {
  f=carat/domain/buffer_list.rb
  has "buffer-list-reuse: reuses? is a private helper" "$f" 'def reuses?(old, target)'
  texts=$(grep -c -F 'target.id == 0 && reusable?(old)' "$f")
  if [ "$texts" -ne 1 ]; then
    echo "FAIL buffer-list-reuse: the reuse test is written $texts times in $f, not once"
    fail=1
  fi
  calls=$(grep -c -F 'reuses?(old, target)' "$f")
  if [ "$calls" -ne 3 ]; then
    echo "FAIL buffer-list-reuse: reuses? is defined and called $calls times in $f, not three (its definition, load, and enter)"
    fail=1
  fi
}

# enter records the position it leaves through the window's record_jump,
# which holds the guard for a buffer with no number, behind the one reuse test.
group_buffer_list_jump() {
  body=$(awk '/^      def enter\(/ { on = 1 } on { print } on && /^      end$/ { exit }' carat/domain/buffer_list.rb)
  if [ -z "$body" ]; then
    echo "FAIL buffer-list-jump: carat/domain/buffer_list.rb has no enter"
    fail=1
    return
  fi
  case $body in
    *'current.record_jump unless reuses?(old, target)'*) ;;
    *) echo "FAIL buffer-list-jump: enter does not call record_jump unless the target reuses old"; fail=1 ;;
  esac
  case $body in
    *'jumps.push'*) echo "FAIL buffer-list-jump: enter still pushes the jump itself"; fail=1 ;;
  esac
}

# withdraw shows each window the buffer that stays and restores its cursor,
# but saves none in the buffer that leaves the list: nothing reads it.
group_buffer_list_withdraw() {
  body=$(awk '/^      def withdraw\(/ { on = 1 } on { print } on && /^      end$/ { exit }' carat/domain/buffer_list.rb)
  if [ -z "$body" ]; then
    echo "FAIL buffer-list-withdraw: carat/domain/buffer_list.rb has no withdraw"
    fail=1
    return
  fi
  case $body in
    *'remember('*) echo "FAIL buffer-list-withdraw: withdraw still saves a cursor in the buffer that leaves"; fail=1 ;;
  esac
  case $body in
    *'restore(window)'*) ;;
    *) echo "FAIL buffer-list-withdraw: withdraw no longer restores the cursor"; fail=1 ;;
  esac
}

# close_tab and close_window gather the views the hidden slots of a closed tab
# page keep in one private keep_views(page, out), which fills the list it is
# handed and drops their folds as it goes (it was kept_views(page) before the
# typing of the layer), so close_tab walks the windows once and the slots
# through that helper and drop_slot_folds, a second walk of the slots, is gone.
group_buffer_list_slots() {
  f=carat/domain/buffer_list.rb
  has "buffer-list-slots: keep_views gathers the kept views" "$f" 'def keep_views(page, out)'
  lacks "buffer-list-slots: no kept_buffers beside it" "$f" 'def kept_buffers'
  lacks "buffer-list-slots: no drop_slot_folds" "$f" 'drop_slot_folds'
  body=$(awk '/^      def close_tab\(/ { on = 1 } on { print } on && /^      end$/ { exit }' "$f")
  case $body in
    *'keep_views('*) ;;
    *) echo "FAIL buffer-list-slots: close_tab does not gather the kept views"; fail=1 ;;
  esac
  loops=$(printf '%s\n' "$body" | grep -c 'while ')
  if [ "$loops" -ne 1 ]; then
    echo "FAIL buffer-list-slots: close_tab has $loops loops, not one (its windows)"
    fail=1
  fi
}

# head_of of UndoTree, handler_at of ExTable, and scroll_folded of Window are
# called by their own class alone, so each is defined below private, and no
# test reads head_of (redo_path answers the same through the public surface).
group_buffer_list_private() {
  for pair in carat/domain/undo_tree.rb:head_of carat/use_cases/ex/ex_table.rb:handler_at carat/domain/window.rb:scroll_folded; do
    f=${pair%%:*}
    m=${pair#*:}
    below=$(grep -n '^      private$' "$f" | head -n 1 | cut -d: -f1)
    at=$(grep -n "^      def $m(" "$f" | head -n 1 | cut -d: -f1)
    if [ -z "$at" ] || [ -z "$below" ] || [ "$at" -lt "$below" ]; then
      echo "FAIL buffer-list-private: $m is not defined below private in $f"
      fail=1
    fi
  done
  lacks "buffer-list-private: no test calls head_of" test/domain_undo_tree.rb 'head_of('
}

group_accounted_10() { accounted 10; }

# bench_fake DIR: a fake benchmark program at DIR/fake-keys. With --list it
# prints the names in the file FAKE_LIST; a run that SPINEL_ALLOC_REPORT names
# records the directory of the report and its mode in the file FAKE_SEEN, and
# reports 1000 objects of setup and 10 per key; the scenario FAKE_FAIL fails.
bench_fake() {
  cat > "$1/fake-keys" <<'EOF'
#!/bin/sh
if [ "${1:-}" = "--list" ]; then
  cat "${FAKE_LIST:-/dev/null}"
  exit 0
fi
if [ "${FAKE_FAIL:-}" = "$1" ]; then
  exit 1
fi
if [ -n "${SPINEL_ALLOC_REPORT:-}" ]; then
  dirname "$SPINEL_ALLOC_REPORT" >> "${FAKE_SEEN:-/dev/null}"
  ls -ld "$(dirname "$SPINEL_ALLOC_REPORT")" >> "${FAKE_SEEN:-/dev/null}"
  awk -v k="${2:-0}" 'BEGIN { printf "alloc;Object %d\n", 1000 + k * 10 }' > "$SPINEL_ALLOC_REPORT"
fi
echo "$1 lines=1 keys=1 total=   1.0us"
EOF
  chmod +x "$1/fake-keys"
}

# bench_env DIR ARGS...: ARGS with the runner pointed at the fake of DIR, its
# temporary directory DIR/tmp, and the key counts of the runner's budgets.
bench_env() {
  d=$1
  shift
  env TMPDIR="$d/tmp" BENCH_BIN="$d/fake-keys" BENCH_SMALL=20 BENCH_LARGE=120 FAKE_SEEN="$d/seen" FAKE_LIST="$d/list" "$@"
}

# The runner makes its report in a private directory, after the binary
# check, and removes it on every exit: a run leaves nothing in the temporary
# directory, whether it runs scenarios, fails a budget, or only walks a list
# of budgets, and the report's directory is none but the temporary one and
# is readable by its owner alone.
group_bench_report() {
  d=$(mktemp -d "${TMPDIR:-/tmp}/bench-report.XXXXXX") || { echo "FAIL bench-report (no scratch directory)"; fail=1; return; }
  mkdir "$d/tmp"
  bench_fake "$d"
  bench_env "$d" sh bench/run.sh a b > /dev/null 2>&1 || { echo "FAIL bench-report: a run of two scenarios fails"; fail=1; }
  [ -s "$d/seen" ] || { echo "FAIL bench-report: the fake program saw no report"; fail=1; }
  if grep -q -x -F "$d/tmp" "$d/seen"; then
    echo "FAIL bench-report: a report is made in the temporary directory itself"
    fail=1
  fi
  if grep '^d' "$d/seen" | grep -q -v '^drwx------'; then
    echo "FAIL bench-report: the directory of a report is readable by others"
    fail=1
  fi
  if [ -n "$(ls -A "$d/tmp")" ]; then
    echo "FAIL bench-report: a run of two scenarios leaves a file in the temporary directory"
    fail=1
  fi
  bench_env "$d" sh bench/run.sh --budget a 5 > /dev/null 2>&1
  [ $? -eq 1 ] || { echo "FAIL bench-report: a budget over its maximum does not exit 1"; fail=1; }
  if [ -n "$(ls -A "$d/tmp")" ]; then
    echo "FAIL bench-report: a failed budget leaves a file in the temporary directory"
    fail=1
  fi
  bench_env "$d" sh bench/run.sh --budgets "a:15 b:15" > /dev/null 2>&1 || { echo "FAIL bench-report: budgets under their maxima fail"; fail=1; }
  if [ -n "$(ls -A "$d/tmp")" ]; then
    echo "FAIL bench-report: a run of budgets leaves a file in the temporary directory"
    fail=1
  fi
  bench_env "$d" env BENCH_BIN="$d/none" sh bench/run.sh a > /dev/null 2>&1
  [ $? -eq 2 ] || { echo "FAIL bench-report: a missing program does not exit 2"; fail=1; }
  if [ -n "$(ls -A "$d/tmp")" ]; then
    echo "FAIL bench-report: a missing program leaves a file in the temporary directory"
    fail=1
  fi
  rm -rf "$d"
}

# The runner keeps no list of scenarios: with none named it runs the names
# the program prints for --list, so a scenario added to bench/keys.rb runs
# at once, lh-winbar, n, cmdline-tab, and grep among them, and a program that
# lists none is refused with exit 2; bench/keys.rb answers --list with the
# names of SCENARIOS, one a line, and the usage of both files says so.
group_bench_scenarios() {
  d=$(mktemp -d "${TMPDIR:-/tmp}/bench-scenarios.XXXXXX") || { echo "FAIL bench-scenarios (no scratch directory)"; fail=1; return; }
  mkdir "$d/tmp"
  bench_fake "$d"
  printf 'lh\nlh-winbar\nn\ncmdline-tab\ngrep\nzz-new\n' > "$d/list"
  bench_env "$d" sh bench/run.sh > "$d/out" 2> "$d/err"
  [ $? -eq 0 ] || { echo "FAIL bench-scenarios: a run with no scenario named fails"; fail=1; }
  names=$(awk '{ print $1 }' "$d/out" | tr '\n' ' ')
  [ "$names" = "lh lh-winbar n cmdline-tab grep zz-new " ] || { echo "FAIL bench-scenarios: the scenarios run are not the program's list: $names"; fail=1; }
  : > "$d/list"
  bench_env "$d" sh bench/run.sh > /dev/null 2>&1
  [ $? -eq 2 ] || { echo "FAIL bench-scenarios: a program that lists no scenario does not exit 2"; fail=1; }
  printf 'lh\nzz-new\n' > "$d/list"
  names=$(bench_env "$d" sh bench/run.sh zz-new 2> /dev/null | awk '{ print $1 }' | tr '\n' ' ')
  [ "$names" = "zz-new " ] || { echo "FAIL bench-scenarios: a named scenario runs alone: $names"; fail=1; }
  rm -rf "$d"
  lacks "bench-scenarios: bench/run.sh keeps no list of scenarios" bench/run.sh 'lh-ruby'
  has "bench-scenarios: bench/run.sh asks the program for its names" bench/run.sh '"$BIN" --list'
  has "bench-scenarios: bench/keys.rb answers --list" bench/keys.rb 'which == "--list"'
  has "bench-scenarios: bench/keys.rb says what --list prints" bench/keys.rb 'keys --list prints the names'
}

# --budgets checks at least one scenario: a missing, empty, or blank list is
# refused with exit 2 and a line saying it needs NAME:MAX pairs, so an empty
# SCENARIO_BUDGETS of make bench-budget cannot turn the gate off in silence.
group_bench_budgets_empty() {
  d=$(mktemp -d "${TMPDIR:-/tmp}/bench-budgets-empty.XXXXXX") || { echo "FAIL bench-budgets-empty (no scratch directory)"; fail=1; return; }
  mkdir "$d/tmp"
  bench_fake "$d"
  for list in "" "   "; do
    bench_env "$d" sh bench/run.sh --budgets "$list" > "$d/out" 2>&1
    status=$?
    [ "$status" -eq 2 ] || { echo "FAIL bench-budgets-empty: a list of [$list] exits $status, not 2"; fail=1; }
    grep -q 'needs NAME:MAX pairs' "$d/out" || { echo "FAIL bench-budgets-empty: a list of [$list] says nothing of NAME:MAX pairs"; fail=1; }
  done
  bench_env "$d" sh bench/run.sh --budgets > "$d/out" 2>&1
  status=$?
  [ "$status" -eq 2 ] || { echo "FAIL bench-budgets-empty: no list exits $status, not 2"; fail=1; }
  grep -q 'needs NAME:MAX pairs' "$d/out" || { echo "FAIL bench-budgets-empty: no list says nothing of NAME:MAX pairs"; fail=1; }
  bench_env "$d" sh bench/run.sh --budgets "a:15" > /dev/null 2>&1 || { echo "FAIL bench-budgets-empty: a list of one pair fails"; fail=1; }
  rm -rf "$d"
}

# TOOLS_RE matches bench/run.sh, which tools-test runs over a fake program,
# so a change to the runner alone runs tools-test, and the test spells the
# path through the tools directory's parent, where the coverage row of
# tools-test reads it.
group_bench_tools_re() {
  tools_re=$(. "$here/rules.sh"; printf '%s' "$TOOLS_RE")
  if ! printf '%s\n' bench/run.sh | grep -q -E "$tools_re"; then
    echo "FAIL bench-tools-re (TOOLS_RE of tools/rules.sh does not match bench/run.sh)"
    fail=1
  fi
  if printf '%s\n' bench/keys.rb | grep -q -E "$tools_re"; then
    echo "FAIL bench-tools-re (TOOLS_RE of tools/rules.sh matches bench/keys.rb, which tools-test does not read)"
    fail=1
  fi
  has "bench-tools-re: tools_test.sh spells the runner through the tools directory's parent" tools/tools_test.sh 'bench_sh="$here/../bench/run.sh"'
}

# The budget half of the entry on the default scenario list (the picker-speed
# plan's note: lh-winbar and n get a maximum that bench-budget fails a doubled
# figure on) moves to the Makefile backlog, since it needs the allocations per
# key of a compiled run; the list half is fixed by bench-scenarios.
group_bench_budget_moved() {
  f=docs/backlog/Makefile.md
  moved "bench-budget-moved" "$f" "lh-winbar and n have no allocation budget in bench-budget"
  has "bench-budget-moved: the entry names the two scenarios" "$f" '`lh-winbar` and `n`'
  has "bench-budget-moved: the entry says a doubled figure fails" "$f" 'bench-budget fails on a doubled figure'
  has "bench-budget-moved: the entry names the plan it came from" "$f" 'picker-speed'
}

# The split of the gateway leaves no blank line between the end of its last
# method and the end of the class (the review of round 1.1).
group_gateway_class_end() {
  gw=carat/adapters/json_rpc_language_gateway.rb
  blank=$(awk '/^    end$/ { last = FNR } { line[FNR] = $0 } END { if (last > 1 && line[last - 1] == "") print last - 1 }' "$gw")
  if [ -n "$blank" ]; then
    echo "FAIL gateway-class-end: line $blank of $gw is blank before the end of the class"
    fail=1
  fi
}

# toolchain-clean removes SPINEL_SRC and PREFIX only under tmp/ of the
# repository: a directory elsewhere (PREFIX=$HOME/.local) is refused with a
# non-zero exit and stays, one under tmp/ is removed (the review of round 1.2).
group_clean_refuse() {
  top=$(pwd)
  outside=$(mktemp -d "${TMPDIR:-/tmp}/carat-clean-refuse.XXXXXX")
  mkdir "$outside/src" "$outside/prefix"
  : > "$outside/prefix/keep"
  out=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make --no-print-directory toolchain-clean SPINEL_SRC="$outside/src" PREFIX="$outside/prefix" 2>&1)
  status=$?
  if [ "$status" -eq 0 ] || [ ! -f "$outside/prefix/keep" ] || [ ! -d "$outside/src" ]; then
    echo "FAIL clean-refuse (a PREFIX outside tmp/ was not refused: status $status, $out)"
    fail=1
  fi
  case $out in
    *'not under'*) ;;
    *) echo "FAIL clean-refuse (the refusal does not say the directory is not under tmp/: $out)"; fail=1 ;;
  esac
  rm -rf "$outside"
  mkdir -p "$top/tmp/.clean-refuse-src" "$top/tmp/.clean-refuse-prefix"
  env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make --no-print-directory toolchain-clean SPINEL_SRC="$top/tmp/.clean-refuse-src" PREFIX="$top/tmp/.clean-refuse-prefix" > /dev/null 2>&1
  if [ -d "$top/tmp/.clean-refuse-src" ] || [ -d "$top/tmp/.clean-refuse-prefix" ]; then
    echo "FAIL clean-refuse (directories under tmp/ were not removed)"
    rm -rf "$top/tmp/.clean-refuse-src" "$top/tmp/.clean-refuse-prefix"
    fail=1
  fi
  mkdir -p "$top/tmp/.clean-refuse-prefix"
  if env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make --no-print-directory toolchain-clean SPINEL_SRC="$top/tmp/../x" PREFIX="$top/tmp/.clean-refuse-prefix" > /dev/null 2>&1; then
    echo "FAIL clean-refuse (a SPINEL_SRC with .. was not refused)"
    fail=1
  fi
  rm -rf "$top/tmp/.clean-refuse-prefix"
}

# The command table says toolchain-clean removes SPINEL_SRC and PREFIX and
# not all of tmp/.
group_clean_doc_row() {
  f=docs/conventions.md
  row=$(grep -F '| `make toolchain-clean` |' "$f")
  case $row in
    *'Remove `tmp/`'*) echo "FAIL clean-doc-row ($f still says toolchain-clean removes tmp/: $row)"; fail=1 ;;
  esac
  case $row in
    *'SPINEL_SRC and PREFIX'*'tmp/.spinel'*'tmp/.toolchain'*'nothing else of `tmp/`'*) ;;
    *) echo "FAIL clean-doc-row ($f row lacks SPINEL_SRC and PREFIX, their defaults, and nothing else of tmp/: $row)"; fail=1 ;;
  esac
}

# The benchmark paragraph lists every scenario whose budget CI enforces.
group_bench_doc_cmdline() {
  has "bench-doc-cmdline: the paragraph names the command-line tab" docs/conventions.md 'grep, reading, and command-line tab scenarios'
}

# The comments of carat/domain/utf8.rb keep to 80 columns.
group_utf8_comment_wrap() {
  long=$(awk '/^ *#/ && length($0) > 80 { print FNR }' carat/domain/utf8.rb)
  if [ -n "$long" ]; then
    echo "FAIL utf8-comment-wrap (comment lines over 80 columns in carat/domain/utf8.rb: $long)"
    fail=1
  fi
}

# The comment of the utf8-comment-wrap group names no call that task 3.2 of
# spinel-bump-two removed from carat/domain/utf8.rb (the review of round 1.1).
group_utf8_comment_stale() {
  stale=$(awk '/^#/ { block = block $0 "\n"; next } $0 == "group_utf8_comment_wrap() {" { printf "%s", block } { block = "" }' tools/backlog_sweep_test.sh | grep -c -F 'public_class_method')
  if [ "$stale" -gt 0 ]; then
    echo "FAIL utf8-comment-stale (the comment of the utf8-comment-wrap group names a call utf8.rb no longer holds)"
    fail=1
  fi
}

# The three phrases tools/readme_rewrite_test.sh pinned to the old words of
# docs/conventions.md and docs/compatibility.md hold the new words: its
# targets and key-docs groups pass (the review of round 1.3).
group_readme_pins() {
  if ! out=$(sh tools/readme_rewrite_test.sh targets key-docs 2>&1); then
    echo "FAIL readme-pins (readme_rewrite_test.sh targets key-docs fails: $out)"
    fail=1
  fi
}

# Every ADDED or MODIFIED scenario of this change's delta specs is named by a
# test: the scenarios gate of tools/gates.sh passes (the review of round 1.3).
group_scenario_names() {
  if ! git rev-parse --verify -q "${BASE:-origin/main}" > /dev/null; then
    return
  fi
  if ! out=$(BASE=${BASE:-origin/main} sh tools/gates.sh scenarios 2>&1); then
    echo "FAIL scenario-names (gates.sh scenarios fails: $out)"
    fail=1
  fi
}

# The scenario-names group passes when the base does not exist, as in the CI
# checkout, which fetches only the merge ref: it skips, since the scenarios
# gate has no diff to read (CI run of the pull request of this change).
group_scenario_names_no_base() {
  if ! out=$(BASE=origin/no-such-base sh tools/backlog_sweep_test.sh scenario-names 2>&1); then
    echo "FAIL scenario-names-no-base (scenario-names fails without its base: $(printf '%s' "$out" | head -2))"
    fail=1
  fi
}

# The design of the round 1.3 paragraph names the method the code has,
# inside_root?, and no still_inside? (the review of round 1.4).
group_design_inside_root() {
  d=$(change_file design.md)
  lacks design-inside-root $d 'still_inside?'
  has design-inside-root $d 'checked again by inside_root?, which keeps no inside verdict'
}

# toolchain-clean refuses a directory spelled as tmp/ itself with trailing
# slashes, which would remove every worktree of tmp/ (the review of round 1.5).
# It runs in a scratch directory holding its own tmp/, so a refusal that
# fails to hold removes nothing of this repository.
group_clean_slashes() {
  top=$(pwd)
  scratch=$(mktemp -d "${TMPDIR:-/tmp}/carat-clean-slashes.XXXXXX")
  for tail in '/' '//' '///'; do
    mkdir -p "$scratch/tmp/worktree"
    : > "$scratch/tmp/worktree/keep"
    (cd "$scratch" && env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make --no-print-directory -f "$top/Makefile" toolchain-clean SPINEL_SRC="$scratch/tmp$tail" PREFIX="$scratch/tmp/.toolchain" > /dev/null 2>&1)
    status=$?
    if [ "$status" -eq 0 ] || [ ! -f "$scratch/tmp/worktree/keep" ]; then
      echo "FAIL clean-slashes (SPINEL_SRC=tmp$tail was not refused: status $status, tmp/ kept: $([ -f "$scratch/tmp/worktree/keep" ] && echo yes || echo no))"
      fail=1
    fi
    rm -rf "$scratch/tmp"
  done
  rm -rf "$scratch"
}

# The accounted and design-inside-root groups still read the change once it
# is archived under its date, as the archive step of the workflow leaves it
# (the review of round 1.6). It runs in a scratch directory.
group_archived_paths() {
  top=$(pwd)
  scratch=$(mktemp -d "${TMPDIR:-/tmp}/carat-archived-paths.XXXXXX")
  sprint=docs/sprints/sprint.20261204T002453Z.md
  src=openspec/changes/backlog-sweep
  [ -d "$src" ] || src=$(ls -d "$top"/openspec/changes/archive/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-backlog-sweep | tail -1)
  mkdir -p "$scratch/docs/sprints" "$scratch/openspec/changes/archive/2026-12-09-backlog-sweep"
  cp "$top/$sprint" "$scratch/$sprint"
  mkdir "$scratch/tools"
  cp "$top/tools/backlog_sweep_test.sh" "$scratch/tools/"
  case $src in
    /*) cp -R "$src/." "$scratch/openspec/changes/archive/2026-12-09-backlog-sweep/" ;;
    *) cp -R "$top/$src/." "$scratch/openspec/changes/archive/2026-12-09-backlog-sweep/" ;;
  esac
  if ! out=$(sh "$scratch/tools/backlog_sweep_test.sh" accounted-2 accounted-10 design-inside-root 2>&1); then
    echo "FAIL archived-paths (a group fails once the change is archived: $(printf '%s' "$out" | head -3))"
    fail=1
  fi
  rm -rf "$scratch"
}

# The last check of clean-refuse leaves the toolchain of the checkout alone
# when the guard fails: run in a scratch directory whose Makefile has no
# guard for .., the toolchain of that directory stays (the review of round 1.6).
group_clean_refuse_scratch() {
  top=$(pwd)
  scratch=$(mktemp -d "${TMPDIR:-/tmp}/carat-clean-scratch.XXXXXX")
  mkdir -p "$scratch/tmp/.toolchain"
  : > "$scratch/tmp/.toolchain/keep"
  mkdir "$scratch/tools"
  cp "$top/tools/backlog_sweep_test.sh" "$scratch/tools/"
  grep -v 'has \.\., refusing' "$top/Makefile" > "$scratch/Makefile"
  sh "$scratch/tools/backlog_sweep_test.sh" clean-refuse > /dev/null 2>&1
  if [ ! -f "$scratch/tmp/.toolchain/keep" ]; then
    echo "FAIL clean-refuse-scratch (clean-refuse removed the tmp/.toolchain of the checkout it ran in)"
    fail=1
  fi
  rm -rf "$scratch"
}

# The accounted group finds the archived change by its own name, not by every
# archived change whose name ends in backlog-sweep: a scratch directory holding
# the change and an earlier archived change named plan-backlog-sweep still
# passes it (the verify step of the delivery, after main archived
# plan-final-backlog-sweep).
group_archived_decoy() {
  top=$(pwd)
  scratch=$(mktemp -d "${TMPDIR:-/tmp}/carat-archived-decoy.XXXXXX")
  sprint=docs/sprints/sprint.20261204T002453Z.md
  src=openspec/changes/backlog-sweep
  [ -d "$top/$src" ] || src=openspec/changes/archive/2026-12-09-backlog-sweep
  mkdir -p "$scratch/docs/sprints" "$scratch/tools" "$scratch/openspec/changes/archive/2026-12-09-backlog-sweep" "$scratch/openspec/changes/archive/2026-12-01-plan-backlog-sweep"
  cp "$top/$sprint" "$scratch/$sprint"
  cp "$top/tools/backlog_sweep_test.sh" "$scratch/tools/"
  cp -R "$top/$src/." "$scratch/openspec/changes/archive/2026-12-09-backlog-sweep/"
  : > "$scratch/openspec/changes/archive/2026-12-01-plan-backlog-sweep/tasks.md"
  if ! out=$(sh "$scratch/tools/backlog_sweep_test.sh" accounted-2 2>&1); then
    echo "FAIL archived-decoy (accounted-2 read another archived change: $(printf '%s' "$out" | head -2))"
    fail=1
  fi
  rm -rf "$scratch"
}

# The usage header names every group the default list runs, so a reader of
# the header learns each one (the review of round 1.1).
group_usage_groups() {
  listed=$(sed -n '/^# groups:/,/^# Run from/p' tools/backlog_sweep_test.sh | grep -v '^# Run from' | sed 's/^# groups: //; s/^# //' | tr ',' '\n' | sed 's/^ *//; s/ *$//')
  for name in $(sed -n 's/^groups=\${\*:-\([^}]*\)}$/\1/p' tools/backlog_sweep_test.sh); do
    if ! printf '%s\n' "$listed" | grep -qx -- "$name"; then
      echo "FAIL usage-groups (the groups line of the usage header omits $name)"
      fail=1
    fi
  done
}

# Every group of this test has its expect case in tools/tools_test.sh, so
# make tools-test and CI run it (the review of round 1.5).
group_tools_test_cases() {
  for name in $(sed -n 's/^groups=\${\*:-\([^}]*\)}$/\1/p' tools/backlog_sweep_test.sh); do
    if ! grep -qF "expect \"backlog sweep: the $name group passes\"" tools/tools_test.sh; then
      echo "FAIL tools-test-cases (tools/tools_test.sh has no expect case for the $name group)"
      fail=1
    fi
  done
}

groups=${*:-delivered-list editor-state-comment bin-requires buffer-blanks readme-node accounted-2 gateway-comments gateway-tidy gateway-split accounted-3 slab-moved diagnostics-moved state-file-moved image-viewer-deferred copies-tab-width copies-clamp copies-digits undo-redo-seq accounted-4 types-rbs spinel-moved toolchain-clean phony build-bins spinel-run dev-compile spinel-rev snapshots-crash doctor-tools help-tools-test makefile-comments scenario-budgets help-variables checkout-config bench-grep-once cmdline-budget openspec-deferred makefile-backlog accounted-5 architecture-floats one-shot-capture terminal-row messages-moved accounted-6 completion-lookup-once hints-guard named-bytes step-clear-once paste-replace-gap accounted-7 gates-header readerless-doc constructor-exemption stack-node doctor-spinel-doctor accounted-8 keymap-bind keymap-private keymap-one-parse keymap-unbind-once keymap-requires tidy-moved accounted-9 buffer-list-dead buffer-list-flag buffer-list-step buffer-list-comments buffer-list-first-last buffer-list-reuse buffer-list-jump buffer-list-withdraw buffer-list-slots buffer-list-private accounted-10 bench-report bench-scenarios bench-budgets-empty bench-tools-re bench-budget-moved gateway-class-end clean-refuse clean-doc-row bench-doc-cmdline utf8-comment-wrap utf8-comment-stale readme-pins scenario-names scenario-names-no-base design-inside-root clean-slashes tools-test-cases archived-paths clean-refuse-scratch usage-groups archived-decoy}
for g in $groups; do
  case $g in
    delivered-list) group_delivered_list ;;
    editor-state-comment) group_editor_state_comment ;;
    bin-requires) group_bin_requires ;;
    buffer-blanks) group_buffer_blanks ;;
    readme-node) group_readme_node ;;
    accounted-2) group_accounted_2 ;;
    gateway-comments) group_gateway_comments ;;
    gateway-tidy) group_gateway_tidy ;;
    gateway-split) group_gateway_split ;;
    accounted-3) group_accounted_3 ;;
    slab-moved) group_slab_moved ;;
    diagnostics-moved) group_diagnostics_moved ;;
    state-file-moved) group_state_file_moved ;;
    image-viewer-deferred) group_image_viewer_deferred ;;
    copies-tab-width) group_copies_tab_width ;;
    copies-clamp) group_copies_clamp ;;
    copies-digits) group_copies_digits ;;
    undo-redo-seq) group_undo_redo_seq ;;
    accounted-4) group_accounted_4 ;;
    types-rbs) group_types_rbs ;;
    spinel-moved) group_spinel_moved ;;
    toolchain-clean) group_toolchain_clean ;;
    phony) group_phony ;;
    build-bins) group_build_bins ;;
    spinel-run) group_spinel_run ;;
    dev-compile) group_dev_compile ;;
    spinel-rev) group_spinel_rev ;;
    snapshots-crash) group_snapshots_crash ;;
    doctor-tools) group_doctor_tools ;;
    help-tools-test) group_help_tools_test ;;
    makefile-comments) group_makefile_comments ;;
    scenario-budgets) group_scenario_budgets ;;
    help-variables) group_help_variables ;;
    checkout-config) group_checkout_config ;;
    bench-grep-once) group_bench_grep_once ;;
    cmdline-budget) group_cmdline_budget ;;
    openspec-deferred) group_openspec_deferred ;;
    makefile-backlog) group_makefile_backlog ;;
    accounted-5) group_accounted_5 ;;
    architecture-floats) group_architecture_floats ;;
    one-shot-capture) group_one_shot_capture ;;
    terminal-row) group_terminal_row ;;
    messages-moved) group_messages_moved ;;
    accounted-6) group_accounted_6 ;;
    completion-lookup-once) group_completion_lookup_once ;;
    hints-guard) group_hints_guard ;;
    named-bytes) group_named_bytes ;;
    step-clear-once) group_step_clear_once ;;
    paste-replace-gap) group_paste_replace_gap ;;
    accounted-7) group_accounted_7 ;;
    gates-header) group_gates_header ;;
    readerless-doc) group_readerless_doc ;;
    constructor-exemption) group_constructor_exemption ;;
    stack-node) group_stack_node ;;
    doctor-spinel-doctor) group_doctor_spinel_doctor ;;
    accounted-8) group_accounted_8 ;;
    keymap-bind) group_keymap_bind ;;
    keymap-private) group_keymap_private ;;
    keymap-one-parse) group_keymap_one_parse ;;
    keymap-unbind-once) group_keymap_unbind_once ;;
    keymap-requires) group_keymap_requires ;;
    tidy-moved) group_tidy_moved ;;
    accounted-9) group_accounted_9 ;;
    buffer-list-dead) group_buffer_list_dead ;;
    buffer-list-flag) group_buffer_list_flag ;;
    buffer-list-step) group_buffer_list_step ;;
    buffer-list-comments) group_buffer_list_comments ;;
    buffer-list-first-last) group_buffer_list_first_last ;;
    buffer-list-reuse) group_buffer_list_reuse ;;
    buffer-list-jump) group_buffer_list_jump ;;
    buffer-list-withdraw) group_buffer_list_withdraw ;;
    buffer-list-slots) group_buffer_list_slots ;;
    buffer-list-private) group_buffer_list_private ;;
    accounted-10) group_accounted_10 ;;
    bench-report) group_bench_report ;;
    bench-scenarios) group_bench_scenarios ;;
    bench-budgets-empty) group_bench_budgets_empty ;;
    bench-tools-re) group_bench_tools_re ;;
    bench-budget-moved) group_bench_budget_moved ;;
    gateway-class-end) group_gateway_class_end ;;
    clean-refuse) group_clean_refuse ;;
    clean-doc-row) group_clean_doc_row ;;
    bench-doc-cmdline) group_bench_doc_cmdline ;;
    utf8-comment-wrap) group_utf8_comment_wrap ;;
    utf8-comment-stale) group_utf8_comment_stale ;;
    readme-pins) group_readme_pins ;;
    scenario-names) group_scenario_names ;;
    scenario-names-no-base) group_scenario_names_no_base ;;
    design-inside-root) group_design_inside_root ;;
    clean-slashes) group_clean_slashes ;;
    tools-test-cases) group_tools_test_cases ;;
    archived-paths) group_archived_paths ;;
    clean-refuse-scratch) group_clean_refuse_scratch ;;
    usage-groups) group_usage_groups ;;
    archived-decoy) group_archived_decoy ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   backlog sweep: $groups"; fi
exit "$fail"

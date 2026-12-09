#!/bin/sh
# Tests the backlog-sweep change: the ten backlog files the sprint of
# 2026-12-04 moved into its sprint file, each triaged against main and its
# live entries fixed. tools/tools_test.sh runs every group as a case.
# Usage: sh tools/backlog_sweep_test.sh [GROUP...]   with no group, every group runs;
# groups: delivered-list, editor-state-comment, bin-requires, buffer-blanks, readme-node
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
  has "readme-node: make doctor still checks for node" Makefile 'for tool in spinel spin cc node'
  prereq=$(grep -m 1 '^You need ' README.md)
  case $prereq in
    *'`node`'*) ;;
    *) echo "FAIL readme-node: the README's You need line names no node: $prereq"; fail=1 ;;
  esac
}

groups=${*:-delivered-list editor-state-comment bin-requires buffer-blanks readme-node}
for g in $groups; do
  case $g in
    delivered-list) group_delivered_list ;;
    editor-state-comment) group_editor_state_comment ;;
    bin-requires) group_bin_requires ;;
    buffer-blanks) group_buffer_blanks ;;
    readme-node) group_readme_node ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   backlog sweep: $groups"; fi
exit "$fail"

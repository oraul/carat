#!/bin/sh
# Tests the change grep-speed: the figures its design records for the grep
# picker and for a paste into the command line, the budgets of the benchmark
# that follow them, and the paste scenario of bench/keys.rb. The carat code of
# the change is checked by make test-one rows.
# Usage: sh tools/grep_speed_test.sh [GROUP...]   with no group, every group runs;
# groups: grep-before
# Run from anywhere: it finds the repository from its own path.
set -u
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)
fail=0

# same NAME WANT GOT: report a difference between two texts.
same() {
  if [ "$2" != "$3" ]; then
    echo "fail: $1"
    printf 'wanted: %s\n' "$2"
    printf 'got:    %s\n' "$3"
    fail=1
  fi
}

# design_file: the design.md of the change grep-speed, open or archived.
design_file() {
  for d in "$root/openspec/changes/grep-speed" "$root"/openspec/changes/archive/????-??-??-grep-speed; do
    [ -f "$d/design.md" ] && { printf '%s' "$d/design.md"; return; }
  done
}

# section FILE HEADING: the lines of the section "## HEADING" of FILE.
section() {
  awk -v h="## $2" '$0 == h { on = 1; next } /^## / { on = 0 } on' "$1"
}

# figures NAME SECTION: the design must hold a section whose lines give, each
# with a number, the milliseconds and allocations per key of the grep scenario
# and where a key goes, typing apart from backspaces and each part of a key.
figures() {
  d=$(design_file)
  [ -n "$d" ] || { same "the design of the change is found" yes no; return; }
  sec=$(section "$d" "$2")
  same "the design has the section $2" yes "$([ -n "$sec" ] && echo yes || echo no)"
  lines() { printf '%s\n' "$sec" | grep -c -E "$1"; }
  same "$1: the figures name the pin" 1 "$(lines '^- pin: Spinel 22c7b3d3, four cores, [0-9]+ GB$')"
  same "$1: milliseconds per key, three runs" 1 "$(lines '^- ms per key: [0-9]+[.][0-9]+ [0-9]+[.][0-9]+ [0-9]+[.][0-9]+$')"
  same "$1: allocations per key" 1 "$(lines '^- allocations per key: [0-9]+[.][0-9]+$')"
  same "$1: the typed keys" 1 "$(lines '^- typed keys: handle [0-9]+[.][0-9]+ ms, render [0-9]+[.][0-9]+ ms, allocations [0-9]+$')"
  same "$1: the backspaces that search" 1 "$(lines '^- backspaces that search: handle [0-9]+[.][0-9]+ ms, render [0-9]+[.][0-9]+ ms, allocations [0-9]+$')"
  same "$1: the backspace to the empty query" 1 "$(lines '^- backspace to empty: handle [0-9]+[.][0-9]+ ms, render [0-9]+[.][0-9]+ ms$')"
  for part in scan rank rows render; do
    same "$1: the $part of a key" 1 "$(lines "^- $part: [0-9]+[.][0-9]+ to [0-9]+[.][0-9]+ ms\$")"
  done
}

# group_grep_before: the design names, at the pin, where a key of the grep
# scenario goes and its milliseconds and allocations before the change.
group_grep_before() {
  figures grep-before "Grep figures before"
}

groups=${*:-grep-before}
for g in $groups; do
  case $g in
    grep-before) group_grep_before ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   grep speed: $g"
done

#!/bin/sh
# Tests that the line numbers the Spinel bump sprint cites are the lines they describe.
# Usage: sh tools/sprint_refs_test.sh [GROUP...]   with no group, every group runs; groups: notes, reads
set -u
SPRINT=docs/sprints/sprint.20261202T094742Z.md
NOTES=docs/spinel-notes.md
fail=0
sprint_text=$(cat "$SPRINT")

# holds FILE N NEEDLE: line N of FILE holds NEEDLE.
holds() {
  case $(sed -n "${2}p" "$1") in
    *"$3"*) ;;
    *) echo "fail: $1:$2 does not hold $3"; fail=1 ;;
  esac
}

# cites TEXT: the sprint says TEXT.
cites() {
  case $sprint_text in
    *"$1"*) ;;
    *) echo "fail: the sprint does not say: $1"; fail=1 ;;
  esac
}

# refuses TEXT: the sprint does not say TEXT.
refuses() {
  case $sprint_text in
    *"$1"*) echo "fail: the sprint still says: $1"; fail=1 ;;
  esac
}

group_notes() {
  holds "$NOTES" 12 'Symbol#to_s'
  holds "$NOTES" 13 'String#inspect'
  holds "$NOTES" 14 'Process.wait'
  holds "$NOTES" 15 'private_constant'
  holds "$NOTES" 24 'byteindex'
  holds "$NOTES" 51 '2440954d1'
  cites ':12 (Symbol#to_s)'
  cites ':13 (String#inspect)'
  cites ':14 (Process.wait in a Fiber)'
  cites ':15 (private_constant,'
  cites ':24 (byteindex from a continuation byte)'
  cites 'docs/spinel-notes.md:51 (a bump past 2440954d1'
  cites 'the Utf8.boundary guards, for docs/spinel-notes.md:24)'
  refuses ':16 (private_constant'
  refuses ':25 (byteindex'
  refuses 'docs/spinel-notes.md:50 (a bump past'
  refuses 'for docs/spinel-notes.md:25)'
}

# count FILE: how many times a Json reader (field, element, or reach) is called in FILE.
count() {
  awk '{ n += gsub(/Json\.(field|element|reach)/, "&") } END { print n + 0 }' "$1"
}

group_reads() {
  gateway=$(count carat/adapters/json_rpc_language_gateway.rb)
  outline=$(count carat/adapters/symbol_outline.rb)
  lint=$(awk '/Carat::Json\.element/ { n++ } END { print n + 0 }' test/lint.rb)
  cites "read $gateway times in carat/adapters/json_rpc_language_gateway.rb and $outline in carat/adapters/symbol_outline.rb"
  cites "read back through Carat::Json.element in $lint lines of test/lint.rb, from :294 to :1470"
}

groups=${*:-notes reads}
for g in $groups; do
  case $g in
    notes) group_notes ;;
    reads) group_reads ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   sprint refs: $groups"; fi
exit "$fail"

#!/bin/sh
# Tests the note on Spinel's class-flow solve (the change cf-solve-notes):
# docs/spinel-notes.md holds, in its section "Analysis, tests, and the
# runner", one bullet that records four local ideas for cf_solve and cf_call
# at the pin, each with what it changes, its figures or "not measured", and
# what is unknown. It reads documents only, so it needs no toolchain.
# Usage: sh tools/cf_solve_notes_test.sh [GROUP...]   with no group, every group runs;
# groups: note ideas
# Run from the repository root.
set -u
fail=0
NOTES=docs/spinel-notes.md

# section FILE HEADING: the lines of the section of FILE that HEADING opens,
# its heading line first, up to the next "## " heading.
section() {
  awk -v h="## $2" '$0 == h { on = 1; print; next } /^## / { on = 0 } on { print }' "$1"
}

# note_lines: the bullets of the section that name cf_solve, the note.
note_lines() {
  section "$NOTES" "Analysis, tests, and the runner" | grep -E -e '^- .*cf_solve'
}

# count TEXT PATTERN: the lines of the text the extended pattern matches.
count() {
  printf '%s\n' "$1" | grep -c -E -e "$2"
}

# same NAME WANT GOT: fail unless the two texts are equal and not empty.
same() {
  if [ -z "$3" ] || [ "$2" != "$3" ]; then
    echo "fail: $1: wanted $2, got $3"
    fail=1
  fi
}

# group_note: the section holds one note that names cf_solve and cf_call, the
# pin it was read at, and the experiment its figures come from.
group_note() {
  sec=$(section "$NOTES" "Analysis, tests, and the runner")
  same "the section exists" 1 "$(count "$sec" '^## Analysis, tests, and the runner$')"
  note=$(note_lines)
  same "the section holds one note that names cf_solve" 1 "$(count "$note" '^- ')"
  same "the note names cf_call" 1 "$(count "$note" 'cf_call')"
  same "the note names the pin d6d4a5f0" 1 "$(count "$note" 'd6d4a5f0')"
  same "the note says local scratch experiment" 1 "$(count "$note" 'local scratch experiment')"
}

# idea N: the text of the note from "Idea N, " up to the next idea or to the
# sentences on local notes that close it.
idea() {
  next=$(($1 + 1))
  note_lines | sed -n "s/.*\\(Idea $1, .*\\)/\\1/p" |
    sed -e "s/ Idea $next, .*//" -e 's/ These are local notes.*//'
}

# group_ideas: each of the four ideas, in its own "Idea N, TITLE:" part of the
# note, says what it changes, gives its figures or "not measured", and says
# what is unknown.
group_ideas() {
  n=1
  for title in 'skip unreached scopes' 'a worklist' 'the fixed shape of a call computed once' 'work shared across the three modes'; do
    text=$(idea $n)
    same "idea $n is titled $title" 1 "$(count "$text" "^Idea $n, $title: ")"
    same "idea $n says what it changes" 1 "$(count "$text" ': it changes ')"
    same "idea $n gives its figures" 1 "$(count "$text" '; figures[^:]*: ')"
    figures=$(printf '%s\n' "$text" | sed -n 's/.*; figures[^:]*: \(.*\)/\1/p' | sed 's/; unknown: .*//')
    same "the figures of idea $n are numbers or not measured" 1 "$(count "$figures" 'not measured|[0-9]')"
    same "idea $n says what is unknown" 1 "$(count "$text" '; unknown: .')"
    n=$((n + 1))
  done
}

groups=${*:-note ideas}
for g in $groups; do
  case $g in
    note) group_note ;;
    ideas) group_ideas ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   cf solve notes: $g"
done

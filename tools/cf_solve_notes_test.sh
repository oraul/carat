#!/bin/sh
# Tests the note on Spinel's class-flow solve (the change cf-solve-notes):
# docs/spinel-notes.md holds, in its section "Analysis, tests, and the
# runner", one bullet that records four local ideas for cf_solve and cf_call
# at the pin, each with what it changes, its figures or "not measured", and
# what is unknown. It reads documents only, so it needs no toolchain.
# Usage: sh tools/cf_solve_notes_test.sh [GROUP...]   with no group, every group runs;
# groups: note ideas links wired pointer prtext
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

# group_links: the note says plainly that these are local notes, never sent to
# Spinel or its maintainers, and that carat never pins a patched or forked
# Spinel; names S5 of docs/deferred.md for idea 1 instead of repeating it;
# says the idea's win for carat holds only if Spinel made the change, and names
# the narrow loading of task 3 of compile-root-cause as carat's own lever; and
# the baseline table of the section is whole.
group_links() {
  note=$(note_lines)
  same "the note says these are local notes only, never sent" 1 "$(count "$note" 'These are local notes only, never sent to Spinel or its maintainers')"
  same "the note quotes the user's decision" 1 "$(count "$note" '"do not send anything to spinel"')"
  same "the note says carat never pins a patched or forked Spinel" 1 "$(count "$note" 'carat never pins a patched or forked Spinel')"
  same "the note names S5 of docs/deferred.md for idea 1" 1 "$(count "$note" 'Idea 1 is the same root fix as S5 of `docs/deferred[.]md`')"
  same "the note does not repeat the entry of S5" 0 "$(count "$note" 'reached or not')"
  same "the note says the wins hold only if Spinel made the change" 1 "$(count "$note" 'only if Spinel itself made the change')"
  same "the note names the narrow loading as carat's own lever" 1 "$(count "$note" "carat's own lever for the same cost is the narrow loading of task 3 of the change compile-root-cause [(]narrower loads[)]")"
  sec=$(section "$NOTES" "Analysis, tests, and the runner")
  same "the baseline table has its head" 1 "$(count "$sec" '^[|] pin [|] typing [|] compile [|] cache [|] wall s [|]')"
  same "the baseline table has its twelve rows" 12 "$(count "$sec" '^[|] d6d4a5f0 [|] (before|after) [|] (one test|runner) [|] (cold|warm|edit) [|]')"
}

# group_wired: the script is in the code map, and tools/tools_test.sh holds a
# row for each group named in this file's header, and one that refuses an
# unknown group, so make tools-test (which make check runs) runs every group.
group_wired() {
  same "the code map lists the script" 1 "$(grep -c -x -F -- '- `tools/cf_solve_notes_test.sh`' docs/codebase-map.md)"
  names=$(sed -n 's/^# groups: //p' tools/cf_solve_notes_test.sh | head -n 1)
  same "the header names the groups" 1 "$([ -n "$names" ] && echo 1 || echo 0)"
  for g in $names; do
    same "tools/tools_test.sh runs the group $g" 1 "$(grep -c -F -- "sh tools/cf_solve_notes_test.sh $g' _ " tools/tools_test.sh)"
  done
  same "tools/tools_test.sh refuses an unknown group" 1 "$(grep -c -F -- 'expect "cf solve notes: an unknown group is refused" 2' tools/tools_test.sh)"
}

# group_pointer: the note points at the narrow loads of the archived change
# compile-root-cause by their real task, task 3 (narrower loads), not task 2
# (the dropped seeds), in the note and in the design of this change.
group_pointer() {
  note=$(note_lines)
  same "the note names task 3 of compile-root-cause for the narrow loading" 1 "$(count "$note" 'narrow loading of task 3 of the change compile-root-cause [(]narrower loads[)]')"
  same "the note does not name task 2 of compile-root-cause" 0 "$(count "$note" 'compile-root-cause task 2')"
  design=$(cat openspec/changes/cf-solve-notes/design.md openspec/changes/archive/20??-??-??-cf-solve-notes/design.md 2>/dev/null)
  same "the design names task 3 of compile-root-cause" 1 "$(count "$design" 'task 3 of the change compile-root-cause [(]narrower loads[)]')"
  same "the design does not name task 2 of compile-root-cause" 0 "$(count "$design" 'compile-root-cause task 2')"
}

# group_prtext: pr.md of the change, which the pull request body is built from,
# says what the change did: the queue pin keeps main's 40 lines (never 41),
# the Testing section lists the six groups of workflow_test.sh with their row
# counts and the tdd proof with every task, and this script has six groups.
group_prtext() {
  pr=$(cat openspec/changes/archive/20??-??-??-cf-solve-notes/pr.md openspec/changes/cf-solve-notes/pr.md 2>/dev/null)
  same "pr.md exists" 1 "$([ -n "$pr" ] && echo 1 || echo 0)"
  same "pr.md does not state a pin of 41 lines" 0 "$(count "$pr" '41 lines')"
  same "pr.md does not say the queue pin moved" 0 "$(count "$pr" 'queue pin moved')"
  same "pr.md says the pin keeps main's 40 lines and the filtered read" 1 "$(count "$pr" "pin keeps main's 40 lines, and queue_untouched reads the file without the Tools test speed bullet")"
  same "pr.md lists the six groups with their row counts" 1 "$(count "$pr" 'plans-into-archived, plans-into-queue-feature, plans-into-queue-pin, plans-into-moved, plans-into-proposals, and plans-into-mapped, all pass with 4, 5, 2, 87, 51, and 34 rows')"
  same "pr.md names every task in the tdd proof" 1 "$(count "$pr" 'tasks 1[.]1 to 1[.]4, 2[.]1, 2[.]2, 3[.]1, 3[.]2, and 3[.]3, all confirmed')"
  names=$(sed -n 's/^# groups: //p' tools/cf_solve_notes_test.sh | head -n 1)
  same "this script has six groups" 6 "$(printf '%s\n' $names | grep -c .)"
  same "pr.md says this script has six groups" 1 "$(count "$pr" 'tools/cf_solve_notes_test.sh with six groups')"
  same "pr.md counts the two findings of the code review" 1 "$(count "$pr" 'the code review of the diff, two findings')"
}

groups=${*:-note ideas links wired pointer prtext}
for g in $groups; do
  case $g in
    note) group_note ;;
    ideas) group_ideas ;;
    links) group_links ;;
    wired) group_wired ;;
    pointer) group_pointer ;;
    prtext) group_prtext ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   cf solve notes: $g"
done

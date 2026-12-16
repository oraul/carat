#!/bin/sh
# Tests the proposals of the change make-test-workflow for the workflow's own
# steps: the design lists each change the measurement of tasks 1 to 5
# suggests with its seconds per delivery, the documented commands name what
# tasks 2 to 5 changed, and a change to deliver.js or tools/workflow.sh is
# applied only once the user approved it, or goes whole to docs/deferred.md.
# Usage: sh tools/workflow_steps_test.sh [GROUP...]   with no group, every group runs;
# groups: proposals docs-commands approved-or-deferred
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

# group_proposals: design.md lists each change to the workflow's own steps
# that tasks 1 to 5 suggest, one line each, "- proposal WN: WHAT; seconds per
# delivery: FIGURES (the pin); status: applied, deferred, or not proposed",
# with the seconds the measurement gave per delivery.
group_proposals() {
  design=$(ls "$root"/openspec/changes/archive/????-??-??-make-test-workflow/design.md "$root"/openspec/changes/make-test-workflow/design.md 2> /dev/null | sed -n 1p)
  sec=$(sed -n '/^## Proposals for the workflow.s own steps$/,/^## /p' "$design" | sed '1d;/^## /d')
  [ -n "$sec" ] || { echo "fail: design.md has no section Proposals for the workflow's own steps"; fail=1; return; }
  lines=$(printf '%s\n' "$sec" | grep -e '^- proposal W[0-9]*: ')
  same "the section lists at least 5 proposals" yes "$([ "$(printf '%s\n' "$lines" | grep -c .)" -ge 5 ] && echo yes || echo no)"
  printf '%s\n' "$lines" | while IFS= read -r line; do
    [ -n "$line" ] || continue
    id=${line#- proposal }
    id=${id%%:*}
    printf '%s\n' "$line" | grep -q -e '; seconds per delivery: [^;]*[0-9] s[^;]*; status: ' || echo "fail: $id has no seconds per delivery"
    printf '%s\n' "$line" | grep -q -F -e 'd6d4a5f0' || echo "fail: $id names no pin"
    printf '%s\n' "$line" | grep -q -E -e '; status: (applied|deferred|not proposed)( |$|\()' || echo "fail: $id has no valid status"
  done > "${TMPDIR:-/tmp}/workflow-steps-$$.out"
  if [ -s "${TMPDIR:-/tmp}/workflow-steps-$$.out" ]; then
    cat "${TMPDIR:-/tmp}/workflow-steps-$$.out"
    fail=1
  fi
  rm -f "${TMPDIR:-/tmp}/workflow-steps-$$.out"
  # the two changes the plan names: the tdd proof reusing a binary across a
  # task's red and fix, and a stage list that skips a compile nothing changed
  same "a proposal names the tdd proof's red and fix" 1 "$([ "$(printf '%s\n' "$lines" | grep -e 'tdd' | grep -c -e 'red' | tr -d ' ')" -ge 1 ] && echo 1 || echo 0)"
  same "a proposal names the stage list that skips a compile nothing changed" 1 "$([ "$(printf '%s\n' "$lines" | grep -e 'stage list' | grep -c -e 'nothing changed' | tr -d ' ')" -ge 1 ] && echo 1 || echo 0)"
}

# row_of DOC CMD: the table row of the command CMD (its first cell) in DOC.
row_of() {
  grep -F -e "| $2 |" "$1"
}

# has NAME TEXT WORD: report text that lacks the word.
has() {
  if ! printf '%s\n' "$2" | grep -q -F -e "$3"; then
    echo "fail: $1: says no '$3'"
    fail=1
  fi
}

# lacks NAME TEXT WORD: report text that still holds the word.
lacks() {
  if printf '%s\n' "$2" | grep -q -F -e "$3"; then
    echo "fail: $1: still says '$3'"
    fail=1
  fi
}

# group_docs_commands: docs/conventions.md and docs/workflow.md name every
# command tasks 2 to 5 changed, and fail while they name its old behavior.
group_docs_commands() {
  conv=$root/docs/conventions.md
  flow=$root/docs/workflow.md
  row=$(row_of "$conv" '`make test-build`, `make test-run`')
  has "the row of make test-run" "$row" 'slowest'
  has "the row of make test-run" "$row" 'times_history.tsv'
  lacks "the row of make test-run" "$row" 'in the order of the files'
  row=$(row_of "$conv" '`make generators-check`')
  has "the row of make generators-check" "$row" 'directory'
  has "the row of make generators-check" "$row" 'units of C'
  lacks "the row of make generators-check" "$row" 'in a copy of the tree, then `make gen-config`, `lint`, `test-build`, and `test-run` there; a stage of `make check`, not of `make stages`; the job `generators` of CI runs it |'
  row=$(row_of "$conv" '`make tools-test`')
  has "the row of make tools-test" "$row" 'tools/test_timing.sh counts row'
  has "the row of make tools-test" "$row" 'unsigned'
  lacks "the row of make tools-test" "$row" 'in temporary repositories |'
  # the commands of tasks 2 to 4 keep their rows, none back at its old text
  lacks "the row of make test-one" "$(row_of "$conv" '`make test-one T=test/NAME.rb`')" '| Compile one test program on its own and run it against its snapshot |'
  lacks "the row of make types" "$(row_of "$conv" '`make types`')" '| Print the signatures Spinel inferred |'
  lacks "the row of make gen-config" "$(row_of "$conv" '`make gen-config`')" '| Regenerate the default config mirror and the plugin registry |'
  lacks "the row of make dev-build" "$(row_of "$conv" '`make dev-build`')" 'and check its analysis budget |'
  # the workflow names the commands of the contributor's loop and of verify
  step2=$(grep -e '^2. Build, the OpenSpec loop' "$flow")
  has "step 2 of the workflow" "$step2" '`make test-one`'
  has "step 2 of the workflow" "$step2" 'up to date'
  has "step 2 of the workflow" "$step2" 'runner'
  step4=$(grep -e '^4. Verify: ' "$flow")
  has "step 4 of the workflow" "$step4" 'up to date, no compile'
  has "step 4 of the workflow" "$step4" 'slowest first'
  has "step 4 of the workflow" "$step4" 'tools/up_to_date.sh'
}

# proposal_problems DESIGN DEFERRED: the problems of the proposals of the
# design, one a line, none when they hold: a proposal applied that names
# deliver.js, tools/workflow.sh, or a file under .claude/ with no "approved by
# the user" in its line, and a proposal deferred with no "(deferred as: TITLE)"
# or whose TITLE has no whole section in DEFERRED (From, Source, Heading,
# Where, Accepted when, Entry, the Heading line the title, and the entry
# holding the pin, the word approval, and the file the change edits).
proposal_problems() {
  sed -n '/^## Proposals for the workflow.s own steps$/,/^## /p' "$1" | grep -e '^- proposal W[0-9]*: ' |
    while IFS= read -r line; do
      id=${line#- proposal }
      id=${id%%:*}
      case $line in
        *'; status: applied'*)
          if printf '%s\n' "$line" | grep -q -E -e 'deliver\.js|tools/workflow\.sh|[.]claude/'; then
            printf '%s\n' "$line" | grep -q -F -e 'approved by the user' || echo "$id: applied, edits the workflow's own files, and no approval of the user"
          fi
          ;;
        *'; status: deferred'*)
          title=$(printf '%s\n' "$line" | sed -n 's/.*(deferred as: \(.*\))$/\1/p')
          if [ -z "$title" ]; then echo "$id: deferred with no (deferred as: TITLE)"; continue; fi
          entry=$(awk -v t="## $title" '$0 == t { on = 1; next } /^## / { on = 0 } on' "$2")
          if [ -z "$entry" ]; then echo "$id: no section '$title' in docs/deferred.md"; continue; fi
          for field in From Source Heading Where 'Accepted when' Entry; do
            printf '%s\n' "$entry" | grep -q -e "^- $field: " || echo "$id: the entry has no $field line"
          done
          printf '%s\n' "$entry" | grep -q -x -e "- Heading: $title" || echo "$id: the Heading line is not the title"
          for word in 'd6d4a5f0' 'approval' 'tools/workflow.sh'; do
            printf '%s\n' "$entry" | grep -q -F -e "$word" || echo "$id: the entry holds no '$word'"
          done
          ;;
      esac
    done
}

# group_approved_or_deferred: a change to deliver.js or tools/workflow.sh is
# applied only once the user approves it, and one not approved goes whole to
# docs/deferred.md with its numbers; the checker is tried on fixtures first.
group_approved_or_deferred() {
  work=$(mktemp -d "${TMPDIR:-/tmp}/carat-workflow-steps.XXXXXX")
  trap 'rm -rf "$work"' EXIT
  printf '## Proposals for the workflow'"'"'s own steps\n\n- proposal W1: edit tools/workflow.sh; seconds per delivery: 5 s (d6d4a5f0); status: applied\n\n## Next\n' > "$work/applied-unapproved.md"
  printf '## Proposals for the workflow'"'"'s own steps\n\n- proposal W1: edit deliver.js; seconds per delivery: 5 s (d6d4a5f0); status: applied (approved by the user on 2026-12-16)\n- proposal W2: edit docs; seconds per delivery: 5 s (d6d4a5f0); status: applied\n\n## Next\n' > "$work/applied-approved.md"
  printf '## Proposals for the workflow'"'"'s own steps\n\n- proposal W1: edit tools/workflow.sh; seconds per delivery: 5 s (d6d4a5f0); status: deferred\n- proposal W2: edit deliver.js; seconds per delivery: 5 s (d6d4a5f0); status: deferred (deferred as: Gone entry)\n\n## Next\n' > "$work/deferred-bare.md"
  printf '## Gone entry\n\n- Heading: Gone entry\n' > "$work/empty-deferred.md"
  same "an applied change of tools/workflow.sh with no approval is a problem" "W1: applied, edits the workflow's own files, and no approval of the user" "$(proposal_problems "$work/applied-unapproved.md" "$work/empty-deferred.md")"
  same "an approved one and one of the docs alone are no problem" "" "$(proposal_problems "$work/applied-approved.md" "$work/empty-deferred.md")"
  got=$(proposal_problems "$work/deferred-bare.md" "$work/empty-deferred.md")
  same "a deferred change with no title is a problem" 1 "$(printf '%s\n' "$got" | grep -c -x -e 'W1: deferred with no (deferred as: TITLE)')"
  same "a deferred change whose entry lacks its fields is a problem" 1 "$(printf '%s\n' "$got" | grep -c -x -e 'W2: the entry has no From line')"
  same "a deferred change whose entry lacks its figures is a problem" 1 "$(printf '%s\n' "$got" | grep -c -x -e "W2: the entry holds no 'd6d4a5f0'")"
  # the real design and the real deferred file
  design=$(ls "$root"/openspec/changes/archive/????-??-??-make-test-workflow/design.md "$root"/openspec/changes/make-test-workflow/design.md 2> /dev/null | sed -n 1p)
  deferred=$root/docs/deferred.md
  same "the proposals of the design hold" "" "$(proposal_problems "$design" "$deferred")"
  deferred_n=$(sed -n '/^## Proposals for the workflow.s own steps$/,/^## /p' "$design" | grep -c -e '^- proposal W[0-9]*: .*; status: deferred')
  same "the design defers a change to tools/workflow.sh, the user not having approved it" yes "$([ "$deferred_n" -ge 1 ] && echo yes || echo no)"
  title='tdd proofs run in a directory of their own per task (workflow-tdd-stable-dir)'
  entry=$(awk -v t="## $title" '$0 == t { on = 1; next } /^## / { on = 0 } on' "$deferred")
  for fig in '1 of 13' '70 of 79' '34.2 s' '40.6 s' 'at most 80 s' 'glass-warm-floats' 'runs_at'; do
    same "the deferred entry holds the figure: $fig" 1 "$([ "$(printf '%s\n' "$entry" | grep -c -F -e "$fig")" -ge 1 ] && echo 1 || echo 0)"
  done
  same "the deferred section is whole once" 1 "$(grep -c -x -e "## $title" "$deferred" | tr -d ' ')"
  rm -rf "$work"
}

groups=${*:-proposals docs-commands approved-or-deferred}
for g in $groups; do
  case $g in
    proposals) group_proposals ;;
    docs-commands) group_docs_commands ;;
    approved-or-deferred) group_approved_or_deferred ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   workflow steps: $groups"; fi
exit "$fail"

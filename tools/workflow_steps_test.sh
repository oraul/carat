#!/bin/sh
# Tests the proposals of the change make-test-workflow for the workflow's own
# steps: the design lists each change the measurement of tasks 1 to 5
# suggests with its seconds per delivery, the documented commands name what
# tasks 2 to 5 changed, and a change to deliver.js or tools/workflow.sh is
# applied only once the user approved it, or goes whole to docs/deferred.md.
# Usage: sh tools/workflow_steps_test.sh [GROUP...]   with no group, every group runs;
# groups: proposals docs-commands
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
  design=$root/openspec/changes/make-test-workflow/design.md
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

groups=${*:-proposals docs-commands}
for g in $groups; do
  case $g in
    proposals) group_proposals ;;
    docs-commands) group_docs_commands ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   workflow steps: $groups"; fi
exit "$fail"

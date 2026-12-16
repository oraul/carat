#!/bin/sh
# The deterministic steps of the workflow (.claude/workflows/deliver.js,
# docs/workflow.md). The workflow runs each through the runner
# agent, which returns only the exit code and the output, and branches on
# the exit code: 0 done, 1 refused (the output says why), 2 usage.
#
# Usage:
#   sh tools/workflow.sh plan-check CHANGE   checks the format of the change's
#       plan.md (openspec/changes/CHANGE/plan.md, or the one archived
#       with the change): a "# Sprint TIMESTAMP" title, a "Decisions:"
#       line, and "## Task N: TITLE" sections each with Source, Heading,
#       Where, Accepted when, and Entry lines; prints "plan: ok, N tasks"
#   sh tools/workflow.sh open TASKS|CHANGE   prints the numbers of open and done
#       tasks of a tasks.md, or of the change's (open or archived),
#       "OPEN DONE": lines starting "- [ ] " and
#       "- [x] " (an indented line is no task)
#   sh tools/workflow.sh tdd CHANGE [ID]   confirms each task, or task ID, of the change's
#       tasks.md, "- [x] ID TITLE (test: COMMAND)": the commit whose
#       subject is "test(tID): ..." (ID with its dots as hyphens) comes
#       before the fix commit of the same scope, and COMMAND, run in a
#       throwaway worktree, fails at the red commit and passes at the
#       fix, with PREFIX, SPINEL_SRC, and SPINEL_CACHE_DIR at the current
#       worktree's toolchain and its PATH as make gives a recipe, so spinel,
#       spin, and a refused ruby run by bare name:
#       tools/noruby first, then PREFIX/bin, then the caller's PATH, and
#       a gone search too; "(dup-of: ID)" stands on that task,
#       "(gone: COMMAND)" on a search that exits 1 at HEAD. A command another task also names
#       (after dropping "./") is shared, as when rows live in one test
#       file: besides failing at the red and passing at the fix, it must
#       pass at the parent of its red commit, so the red fails by its
#       own rows and not by another task's pending ones; a command one
#       task names is checked as before. Refuses an open task, a grep
#       anywhere in a command, a duplicate of another sprint task, and
#       an ID with no task line it can read, and a red that fails only on a missing
#       file or a load error its command names, unless its output holds
#       a FAIL row (the red's output is written to
#       $WORKFLOW_STATE/red-output.ID while it is checked); the fix is the
#       last commit of the scope. Test commands run with stdin closed. Prints
#       "confirmed ID" or "refused ID: why" per task, writes the
#       confirmed ids to $WORKFLOW_STATE/confirmed (default build/workflow/CHANGE),
#       and exits 1 when any task is refused. BASE (default origin/main)
#       starts the commit range. Each run that came out as wanted (a
#       shared command passing at the parent of its red commit, a red
#       that fails, a fix that passes) is memoized under
#       build/workflow/memo/, keyed by the commit, the normalized
#       command, the sha256 of tmp/.toolchain/bin/spinel, and the pin
#       (SPINEL_REF, else the Makefile's), and a later run reads the
#       verdict instead of running the pair again; a refusal is never
#       stored. It runs at most 2 proofs at once, their lines printed in
#       the order of the tasks. A gone verdict (a search that exits 1 at HEAD)
#       is memoized the same way, under a kind of its own that no test
#       verdict reads, and only a search that exits 1 is stored; a worktree
#       with uncommitted changes neither reads nor writes it.
#   sh tools/workflow.sh outcome CHANGE   reports each task of the change's
#       plan.md (open, or archived with the change, which the Ship step
#       runs after) "done N: TITLE" when every tasks.md line marked
#       "[sprint N]" is in $WORKFLOW_STATE/confirmed, else "deferred N:
#       TITLE (why)", and appends each deferred task's whole section, with
#       a "- From: openspec/changes/CHANGE/plan.md" line, to
#       docs/deferred.md, so nothing planning moved out of the backlog is
#       lost
#   sh tools/workflow.sh pr CHANGE [TITLE]   gates TITLE (else $WORKFLOW_STATE/title) (a conventional commit
#       subject of at most 72 characters, scanned for forbidden text),
#       the subjects of the commits from BASE (none over 72 characters),
#       and $WORKFLOW_STATE/body.md (tools/gates.sh pr-body), then writes the
#       title, a blank line, and the body to pr.md in the change's one
#       archive directory, which the pull request Action opens from
#   sh tools/workflow.sh message CHANGE   prints the squash message: the body
#       of the archived pr.md (after its title and blank line), its
#       trailing blank lines dropped, a blank line, and exactly the
#       co-author trailer
#   sh tools/workflow.sh preflight STEP [CHANGE]   checks a step's
#       preconditions in the current worktree, repairing what it can
#       (a shallow clone fetches its full history, a missing BASE is
#       fetched), and prints "preflight STEP: ok": every step needs a
#       clean worktree and the history back to BASE; contributor also the
#       change's plan.md, which passes plan-check; push also a branch named
#       type/kebab-case that is not main; push also runs the pull request scan
#       (tools/pr_scan.sh, the script of the job scan) on
#       the title and body of the change's pr.md (the one the branch adds
#       under openspec/changes/archive) and on
#       the commits from BASE to HEAD and their added lines; it
#       refuses with the scanner's hit lines and prints the scan's ok line
#       when it passes; the text goes to the scanner through the
#       environment and is never run
#   sh tools/workflow.sh stages   prints the check steps the diff from BASE
#       needs, in order: when it touches carat code (carat/, bin/, test/,
#       bench/, config/, carat.rb, the Makefile, tools/spinel/,
#       tools/metrics.sh, and the docs the Ruby tests read: actions.md,
#       compatibility.md, codebase-map.md, architecture.md) "build" then every fast stage,
#       tools-test included; otherwise only
#       docs-lint and gates, with tools-test when a path the tools tests
#       read changed (TOOLS_RE of tools/rules.sh, or .claude/). It also
#       adds generators-check when the diff touches the generators or their
#       check:
#       tools/new.sh, tools/generators_check.sh, tools/spinel/gen_respond_to_tables.rb, docs/examples.md, or test/lint.rb,
#       after test-run, or after docs-lint when the list has no test-run,
#       and under no other path. "build" is
#       make build; each other is make check-stage
#   sh tools/workflow.sh wait SECONDS   sleeps 1 to 540 seconds in the
#       foreground, the merger's bounded wait for CI
set -u

refuse() { echo "refused: $*"; exit 1; }
usage() { sed -n '2,/^set -u/p' "$0" | sed '$d; s/^# \{0,1\}//'; exit 2; }

TASK_FIELDS="Source Heading Where Accepted_when Entry"

# plan_check CHANGE: the format check of the change's plan.md, open or
# archived (plan_file), the sprint format of the planner's plan: a
# "# Sprint TIMESTAMP" title, a "Decisions:" line, and "## Task N: TITLE"
# sections each with the TASK_FIELDS lines.
plan_check() {
  change=${1:-}
  [ -n "$change" ] && file=$(plan_file "$change") || refuse "no plan.md for change ${change:-given}"
  grep -q -E '^# Sprint [0-9]{8}T[0-9]{6}Z$' "$file" || refuse 'no "# Sprint TIMESTAMP" title'
  grep -q -E '^Decisions: .+' "$file" || refuse 'no "Decisions:" line'
  count=$(grep -c -E '^## Task [0-9]+: .+' "$file")
  [ "$count" -gt 0 ] || refuse 'no "## Task N: TITLE" section'
  repeated=$(sed -n -E 's/^## Task ([0-9]+): .*/\1/p' "$file" | sort | uniq -d | head -n 1)
  [ -z "$repeated" ] || refuse "task $repeated appears twice"
  for field in $TASK_FIELDS; do
    label=$(printf '%s' "$field" | tr '_' ' ')
    missing=$(awk -v label="- $label:" '
      /^## Task [0-9]+: / { if (task != "" && !seen) { print task; exit } task = $3; sub(/:$/, "", task); seen = 0; next }
      index($0, label) == 1 { seen = 1 }
      END { if (task != "" && !seen) print task }' "$file" | head -n 1)
    [ -z "$missing" ] || refuse "task $missing has no \"- $label:\" line"
  done
  echo "plan: ok, $count tasks"
}

open_count() {
  file=${1:-}
  case "$file" in */*|*.md) ;; ?*) file=$(tasks_file "$file") || refuse "no tasks.md for change $1" ;; esac
  [ -n "$file" ] && [ -f "$file" ] || refuse "no tasks file ${file:-given}"
  echo "$(grep -c -E '^- \[ \] ' "$file") $(grep -c -E '^- \[x\] ' "$file")"
}

# A dated archive directory of a change: YYYY-MM-DD-CHANGE, nothing between.
DATED='[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'

# tasks_file CHANGE: the change's tasks.md, open or archived.
tasks_file() {
  if [ -f "openspec/changes/$1/tasks.md" ]; then
    echo "openspec/changes/$1/tasks.md"
    return 0
  fi
  for f in openspec/changes/archive/$DATED-"$1"/tasks.md; do
    [ -f "$f" ] && { echo "$f"; return 0; }
  done
  return 1
}

# plan_file CHANGE: the change's plan.md, open or archived: the open
# openspec/changes/CHANGE/plan.md, else the one archived plan.md of the
# change (the archive moves it with the change before the Ship step runs
# outcome, and a resumed run replays the contributor preflight after it);
# none, or more than one archived, gives no file.
plan_file() {
  if [ -f "openspec/changes/$1/plan.md" ]; then
    echo "openspec/changes/$1/plan.md"
    return 0
  fi
  found=""
  for f in openspec/changes/archive/$DATED-"$1"/plan.md; do
    [ -f "$f" ] || continue
    [ -z "$found" ] || return 1
    found=$f
  done
  [ -n "$found" ] && echo "$found"
}

# runs_at SHA COMMAND [LOG]: COMMAND's exit status in a throwaway worktree
# at SHA, kept inside its own temporary directory, stdin closed, its output
# kept in LOG when given and dropped otherwise. The worktree add is tried
# again when it fails. A run that never started (no temporary directory, no
# worktree) gives 125 and writes no LOG, a status a command is not trusted to
# give, so a caller never reads it as a failure. The PATH is the one make gives
# a recipe: the worktree's own tools/noruby (a ruby that refuses), then
# PREFIX/bin, then the caller's PATH.
runs_at() {
  dir=$(mktemp -d "${TMPDIR:-/tmp}/workflow-tdd.XXXXXX") || return 125
  # The add is tried up to 5 times, a second apart: 2 proofs run at once, and
  # an add that meets a lock of the repository another one holds fails once.
  tries=0
  until git worktree add -q --detach "$dir/wt" "$1" > /dev/null 2>&1; do
    tries=$((tries + 1))
    [ "$tries" -lt 5 ] || { rm -rf "$dir"; echo "refused: no worktree at $1" >&2; return 125; }
    rm -rf "$dir/wt"
    sleep 1
  done
  top=$(pwd -P)
  (cd "$dir/wt" && PATH="$dir/wt/tools/noruby:$top/tmp/.toolchain/bin:$PATH" PREFIX="$top/tmp/.toolchain" SPINEL_SRC="$top/tmp/.spinel" SPINEL_CACHE_DIR="$top/build/spinel-cache" sh -c "$2") < /dev/null > "${3:-/dev/null}" 2>&1
  status=$?
  git worktree remove --force "$dir/wt" > /dev/null 2>&1
  rm -rf "$dir"
  return $status
}

# sha256 TEXT: the hex sha256 of TEXT.
sha256() { printf '%s' "$1" | { sha256sum 2> /dev/null || shasum -a 256; } | cut -d ' ' -f 1; }

# The memo of the proof: the verdict of a run that came out as the proof
# wants, one file under build/workflow/memo/ named by the sha256 of its key,
# the commit, the normalized command, the sha256 of the installed spinel
# (none when absent), and the pin (SPINEL_REF of the environment, else the
# Makefile's), holding "pass" or "fail". A run that came out otherwise
# refuses its task, and a refusal is never stored.
MEMO=build/workflow/memo

# toolchain_key: the compiler and the pin a verdict was measured with, read
# once by a run of tdd.
toolchain_key() {
  if [ -f tmp/.toolchain/bin/spinel ]; then tk=$({ sha256sum < tmp/.toolchain/bin/spinel 2> /dev/null || shasum -a 256 < tmp/.toolchain/bin/spinel; } | cut -d ' ' -f 1); else tk=none; fi
  pin=${SPINEL_REF:-$(sed -n -E 's/^SPINEL_REF[[:space:]]*\?=[[:space:]]*([^[:space:]#]+).*/\1/p' Makefile 2> /dev/null | head -n 1)}
  printf '%s %s\n' "$tk" "${pin:-none}"
}

# memo_path SHA COMMAND [KIND]: the memo file of the pair. A KIND (gone, for
# the verdict of a gone task's search) is part of the key, so verdicts of
# another kind of the same commit and command are other files; a test pair has
# no kind.
memo_path() { printf '%s/%s\n' "$MEMO" "$(sha256 "$1
$(normal "$2")
$MEMO_TOOLCHAIN${3:+
$3}")"; }

# recorded SHA COMMAND VERDICT [KIND]: whether the memo holds VERDICT for the pair.
recorded() {
  rfile=$(memo_path "$1" "$2" "${4:-}")
  [ -f "$rfile" ] && [ "$(cat "$rfile")" = "$3" ]
}

# record SHA COMMAND VERDICT [KIND]: keeps VERDICT for the pair. The verdict is
# written to a temp file of its own (mktemp, not the pid, which the 2 proofs
# at once share) and moved into place.
record() {
  rfile=$(memo_path "$1" "$2" "${4:-}")
  mkdir -p "$MEMO" && rtmp=$(mktemp "$rfile.XXXXXX") && echo "$3" > "$rtmp" && mv "$rtmp" "$rfile"
}

# missing_paths LOG: the missing path each missing-file line of the output LOG
# names, by message form: the word after "cannot load such file -- ", the
# quoted or bare word after "cannot open", the word before ": No such file";
# never the FILE:LINE: location a diagnostic starts with. A line of no known
# form stands whole.
missing_paths() {
  q="'"
  grep -i -E 'no such file|cannot load|cannot open|can.t open|could not open|unable to open|loaderror' "$1" |
    while IFS= read -r l; do
      p=$(printf '%s\n' "$l" | sed -n -E \
        -e "s/.*[Cc]annot load such file -- ([^ ]+).*/\\1/p" -e t \
        -e "s/.*(annot|an.t|ould not|nable to) open $q([^$q]*)$q.*/\\2/p" -e t \
        -e "s/.*(annot|an.t|ould not|nable to) open ([^ :]+).*/\\2/p" -e t \
        -e "s/^(.* )?([^ :]+) *: *[Nn]o such file.*/\\2/p")
      printf '%s\n' "${p:-$l}"
    done
}

# hollow LOG COMMAND: whether a failed run's output LOG names a missing path
# that is a path word of COMMAND, the test file itself, and holds no FAIL
# row, since a failed assertion prints its own; a red that fails to load a
# file only the fix adds is a real red.
hollow() {
  grep -q -E '(^|[^A-Za-z])FAIL' "$1" && return 1
  miss=$(missing_paths "$1")
  [ -n "$miss" ] || return 1
  printf '%s\n' "$2" | tr ' ' '\n' | sed -e 's/^[^=]*=//' -e "s/^[\"']//" -e "s/[\"']\$//" | grep -E '[./]' |
    while IFS= read -r w; do
      printf '%s\n' "$miss" | grep -q -F -e "$w" && echo hit
    done | grep -q hit
}

# field LINE N: the Nth group of a task line (1 mark, 2 id, 3 kind, 4 argument).
field() {
  printf '%s\n' "$1" | sed -E "s/^- \[([ x])\] ([0-9][0-9.]*) .* \((test|dup-of|gone): (.*)\)$/\\$2/"
}

# sprint_of LINE: the line's "[sprint N]" as N, or nothing.
sprint_of() { printf '%s\n' "$1" | sed -n -E 's/.*\[sprint ([0-9]+)\].*/\1/p'; }

# normal COMMAND: the command with "./" dropped and its spaces squeezed.
normal() { printf '%s\n' "$1" | sed -E 's#(^| )\./#\1#g; s/  +/ /g; s/^ //; s/ $//'; }

# greps COMMAND: whether a grep (or rg) runs anywhere in the command.
greps() { printf '%s\n' "$1" | grep -q -E '(^|[|;&!( ])(e|f)?grep( |$)|(^|[|;&!( ])rg( |$)'; }

tdd() {
  change=${1:-}
  only=${2:-}
  [ -n "$change" ] || usage
  file=$(tasks_file "$change") || refuse "no tasks.md for change $change"
  base=${BASE:-origin/main}
  state=${WORKFLOW_STATE:-build/workflow/$change}
  mkdir -p "$state"
  MEMO_TOOLCHAIN=$(toolchain_key)
  [ -n "$only" ] || : > "$state/confirmed"
  touch "$state/confirmed"
  log=$(git log --reverse --format='%H %s' "$base..HEAD")
  all=$(grep -E '^- \[[ x]\] [0-9]' "$file")
  failed=0
  tab=$(printf '\t')
  # The list of each test task and its normalized command, counted to find a shared command.
  owners=$(printf '%s\n' "$all" | while IFS= read -r l; do
    [ "$(field "$l" 3)" = test ] && printf '%s\t%s\n' "$(field "$l" 2)" "$(normal "$(field "$l" 4)")"
  done)
  confirm() { echo "confirmed $1${2:+ ($2)}"; grep -q -x -F "$1" "$state/confirmed" || echo "$1" >> "$state/confirmed"; }
  if [ -n "$only" ] && ! printf '%s\n' "$all" | while IFS= read -r l; do [ "$(field "$l" 2)" = "$only" ] && [ "$(field "$l" 1)" != "$l" ] && exit 0; done; then
    echo "refused $only: no task line with a proof"
    return 1
  fi
  # The search of a gone task runs in this worktree itself, so it reads more
  # than the commit when the worktree holds a change git sees (a modified or
  # an unknown file, the ignored ones left out), and its verdict is then
  # neither read from the memo nor written to it. Read once, before any proof.
  if [ -z "$(git status --porcelain 2> /dev/null)" ]; then gone_clean=1; else gone_clean=0; fi
  # prove_gone ID COMMAND: the proof of a gone task, its line on the output.
  prove_gone() {
    gone_head=$(git rev-parse HEAD)
    if [ "$gone_clean" = 1 ] && recorded "$gone_head" "$2" gone gone; then echo "confirmed $1 (gone)"; return 0; fi
    (PATH="$(pwd -P)/tools/noruby:$(pwd -P)/tmp/.toolchain/bin:$PATH" sh -c "$2") < /dev/null > /dev/null 2>&1
    gone_status=$?
    if [ "$gone_status" -eq 1 ] && [ "$gone_clean" = 1 ]; then record "$gone_head" "$2" gone gone; fi
    case $gone_status in
      1) echo "confirmed $1 (gone)"; return 0 ;;
      0) echo "refused $1: its search still finds the code" ;;
      *) echo "refused $1: its search did not run cleanly (exit $gone_status)" ;;
    esac
    return 1
  }
  # prove ID COMMAND: the proof of a test task, its line on the output, and
  # the exit status 0 when it is confirmed. Each run that came out as wanted
  # is kept in the memo, and one the memo holds does not run again.
  prove() {
    id=$1
    arg=$2
    if greps "$arg"; then echo "refused $id: a grep of the source is no test"; return 1; fi
    sharers=$(printf '%s\n' "$owners" | awk -F "$tab" -v c="$(normal "$arg")" '$2 == c { n++ } END { print n + 0 }')
    scope="t$(printf '%s' "$id" | tr '.' '-')"
    red=$(printf '%s\n' "$log" | awk -v s="$scope" 'index($2, "test(" s "):") == 1 { print $1; exit }')
    green=$(printf '%s\n' "$log" | awk -v s="$scope" -v r="$red" '
      r != "" && $1 == r { after = 1; next }
      after && (index($2, "(" s "):") || index($2, "(" s ")!:")) && index($2, "test(") != 1 { last = $1 }
      END { print last }')
    if [ -z "$red" ] || [ -z "$green" ]; then echo "refused $id: no test($scope) commit before its fix"; return 1; fi
    if [ "$sharers" -gt 1 ] && ! recorded "$red^" "$arg" pass; then
      if runs_at "$red^" "$arg"; then record "$red^" "$arg" pass; else echo "refused $id: its shared test fails at the parent of its red commit $(printf '%.12s' "$red")"; return 1; fi
    fi
    if ! recorded "$red" "$arg" fail; then
      redlog="$state/red-output.$id"
      rm -f "$redlog"
      runs_at "$red" "$arg" "$redlog"
      red_status=$?
      if [ "$red_status" -eq 0 ]; then rm -f "$redlog"; echo "refused $id: its test passes at its red commit $(printf '%.12s' "$red")"; return 1; fi
      if [ "$red_status" -eq 125 ] && [ ! -f "$redlog" ]; then echo "refused $id: its test could not start at its red commit $(printf '%.12s' "$red") (no temporary directory or worktree)"; return 1; fi
      if hollow "$redlog" "$arg"; then rm -f "$redlog"; echo "refused $id: its test fails at its red commit only on a missing file or a load error"; return 1; fi
      rm -f "$redlog"
      record "$red" "$arg" fail
    fi
    if ! recorded "$green" "$arg" pass; then
      if runs_at "$green" "$arg"; then record "$green" "$arg" pass; else echo "refused $id: its test fails at its fix commit $(printf '%.12s' "$green")"; return 1; fi
    fi
    echo "confirmed $id"
    return 0
  }
  # At most 2 proofs run at once, each a background job of this run's process
  # group with its lines kept in a file of the state directory; the oldest is
  # awaited first, so its lines come out in the order of the tasks.
  queue=""
  queued=0
  # reap: awaits the oldest proof, prints its lines, and keeps its id when it is confirmed.
  reap() {
    head_job=${queue%%
*}
    case $queue in *'
'*) queue=${queue#*
} ;; *) queue="" ;; esac
    queued=$((queued - 1))
    wait "${head_job%% *}"
    reap_status=$?
    cat "$state/proof.${head_job#* }.out"
    rm -f "$state/proof.${head_job#* }.out"
    if [ "$reap_status" -eq 0 ]; then grep -q -x -F "${head_job#* }" "$state/confirmed" || echo "${head_job#* }" >> "$state/confirmed"; else failed=1; fi
  }
  drain() { while [ "$queued" -gt 0 ]; do reap; done; }
  # start ID COMMAND...: runs the proof as a background job.
  start() {
    while [ "$queued" -ge 2 ]; do reap; done
    jobid=$1
    shift
    "$@" < /dev/null > "$state/proof.$jobid.out" 2>&1 3<&- &
    queue="${queue:+$queue
}$! $jobid"
    queued=$((queued + 1))
  }
  while IFS= read -r line <&3; do
    [ -n "$line" ] || continue
    mark=$(field "$line" 1)
    if [ "$mark" = "$line" ]; then
      [ -n "$only" ] && continue
      drain
      echo "refused ${line#- }: no (test: ...), (dup-of: ...), or (gone: ...)"; failed=1; continue
    fi
    id=$(field "$line" 2)
    [ -z "$only" ] || [ "$id" = "$only" ] || continue
    kind=$(field "$line" 3)
    arg=$(field "$line" 4)
    if [ "$mark" = " " ]; then drain; echo "refused $id: still open"; failed=1; continue; fi
    case "$kind" in
      dup-of)
        drain
        orig_line=$(printf '%s\n' "$all" | grep -E "^- \[x\] $(printf '%s' "$arg" | sed 's/\./\\./g') " | head -n 1)
        if [ -z "$orig_line" ]; then echo "refused $id: no done task $arg"; failed=1
        elif [ "$(sprint_of "$line")" != "$(sprint_of "$orig_line")" ]; then echo "refused $id: a duplicate must serve the same sprint task as $arg"; failed=1
        elif [ -n "$only" ]; then
          if sh "$0" tdd "$change" "$arg" > /dev/null; then confirm "$id" "dup-of $arg"; else echo "refused $id: its original $arg is not confirmed"; failed=1; fi
        else dups="${dups:-}$id $arg
"
        fi
        continue ;;
      gone) start "$id" prove_gone "$id" "$arg"; continue ;;
    esac
    start "$id" prove "$id" "$arg"
  done 3<<LINES
$all
LINES
  drain
  while IFS= read -r pair <&3; do
    [ -n "$pair" ] || continue
    did=${pair%% *}
    orig=${pair#* }
    if grep -q -x -F "$orig" "$state/confirmed"; then confirm "$did" "dup-of $orig"
    else echo "refused $did: its original $orig is not confirmed"; failed=1; fi
  done 3<<DUPS
${dups:-}
DUPS
  return $failed
}

outcome() {
  change=${1:-}
  [ -n "$change" ] || usage
  from=openspec/changes/$change/plan.md
  plan=$(plan_file "$change") || refuse "no plan.md for change $change"
  file=$(tasks_file "$change") || refuse "no tasks.md for change $change"
  state=${WORKFLOW_STATE:-build/workflow/$change}
  confirmed="$state/confirmed"
  [ -f "$confirmed" ] || : > "$confirmed" 2> /dev/null || confirmed=/dev/null
  deferred=docs/deferred.md
  for n in $(sed -n -E 's/^## Task ([0-9]+): .*/\1/p' "$plan"); do
    title=$(sed -n -E "s/^## Task $n: (.*)/\\1/p" "$plan" | head -n 1)
    ids=$(grep -E "^- \[[ x]\] [0-9][0-9.]* .*\[sprint $n\]" "$file" | sed -E 's/^- \[[ x]\] ([0-9][0-9.]*) .*/\1/')
    why=""
    if [ -z "$ids" ]; then
      why="no task serves it"
    else
      for id in $ids; do
        grep -q -x -F "$id" "$confirmed" || { why="$id not confirmed"; break; }
      done
    fi
    if [ -z "$why" ]; then
      echo "done $n: $title"
      continue
    fi
    echo "deferred $n: $title ($why)"
    if [ -f "$deferred" ] && awk -v h="## Task $n: $title" -v f="- From: $from" '
        $0 == h { inside = 1; next } /^## Task / { inside = 0 } inside && $0 == f { found = 1 } END { exit !found }' "$deferred"; then
      continue
    fi
    mkdir -p "$(dirname "$deferred")"
    [ -f "$deferred" ] || printf '# Deferred\n\nPlan tasks a delivery did not finish, each with its whole entry.\n' > "$deferred"
    {
      echo
      awk -v n="$n" '
        /^## Task [0-9]+: / { on = ($3 == n ":") }
        on { print }' "$plan" | sed -e :a -e '/^\n*$/{$d;N;ba' -e '}'
      echo "- From: $from"
    } >> "$deferred"
  done
}

here=$(cd "$(dirname "$0")" && pwd)

# archive_dir CHANGE: the change's one archive directory.
archive_dir() {
  found=""
  for d in openspec/changes/archive/$DATED-"$1"; do
    [ -d "$d" ] || continue
    [ -z "$found" ] || return 1
    found=$d
  done
  [ -n "$found" ] && echo "$found"
}

TITLE_RE='^(feat|fix|chore|docs|refactor|test|perf|style|build|ci|revert)(\([a-z0-9-]+\))?!?: [a-z].*[^. ]$'

pr() {
  change=${1:-}
  title=${2:-}
  [ -n "$change" ] || usage
  state=${WORKFLOW_STATE:-build/workflow/$change}
  if [ -z "$title" ]; then
    [ -f "$state/title" ] || refuse "no title given and none at $state/title"
    title=$(cat "$state/title")
  fi
  dir=$(archive_dir "$change") || refuse "no single archived change for $change"
  body="$state/body.md"
  [ -f "$body" ] || refuse "no pull request body at $body"
  cr=$(printf '\r')
  case "$title" in *'
'*|*"$cr"*) refuse "the title holds a line break" ;; esac
  case "$title" in *"'"*) refuse "the title holds a single quote, which the merger's merge call cannot carry" ;; esac
  if [ ${#title} -gt 72 ] || ! printf '%s\n' "$title" | grep -q -E "$TITLE_RE"; then
    refuse "the title is not a conventional commit subject of at most 72 characters: $title"
  fi
  base=${BASE:-origin/main}
  subjects=$(git log --format=%s "$base..HEAD") || refuse "no commits to read from $base"
  long=$(printf '%s\n' "$subjects" | awk 'length > 72' | head -n 5)
  [ -z "$long" ] || refuse "a commit subject over 72 characters on the branch: $(printf '%s' "$long" | head -n 1)"
  title_file=$(mktemp "${TMPDIR:-/tmp}/workflow-title.XXXXXX") || exit 2
  printf '%s\n' "$title" > "$title_file"
  scan=$(sh "$here/scan_text.sh" "$title_file" 2>&1)
  scan_status=$?
  rm -f "$title_file"
  [ $scan_status -eq 0 ] || refuse "the title holds forbidden text: $scan"
  gate=$(sh "$here/gates.sh" pr-body "$body" 2>&1)
  if [ $? -ne 0 ]; then
    printf '%s\n' "$gate"
    refuse "the body does not pass the pull request gate"
  fi
  { printf '%s\n\n' "$title"; cat "$body"; [ -z "$(tail -c 1 "$body")" ] || echo; } > "$dir/pr.md"
  echo "pr: wrote $dir/pr.md"
}

message() {
  . "$here/rules.sh"
  change=${1:-}
  [ -n "$change" ] || usage
  dir=$(archive_dir "$change") && [ -f "$dir/pr.md" ] || refuse "no pr.md for $change"
  tail -n +3 "$dir/pr.md" | sed -e :a -e '/^\n*$/{$d;N;ba' -e '}'
  printf '\n%s\n' "$TRAILER"
}

preflight() {
  . "$here/rules.sh"
  step=${1:-}
  case "$step" in contributor|check|push) ;; *) usage ;; esac
  if [ "$(git rev-parse --is-shallow-repository 2>/dev/null)" = true ]; then
    if git fetch -q --unshallow > /dev/null 2>&1; then
      echo "repaired: fetched the full history of a shallow clone"
    else
      refuse "a shallow clone whose history could not be fetched"
    fi
  fi
  base=${BASE:-origin/main}
  if ! git rev-parse -q --verify "$base^{commit}" > /dev/null; then
    git fetch -q origin main > /dev/null 2>&1 && echo "repaired: fetched $base"
    git rev-parse -q --verify "$base^{commit}" > /dev/null || refuse "the base $base does not exist"
  fi
  dirty=$(git status --porcelain | head -n 5 | tr '\n' ' ')
  [ -z "$dirty" ] || refuse "uncommitted changes: ${dirty% }"
  case "$step" in
    contributor)
      checked=$(plan_check "${2:-}") || { echo "$checked"; exit 1; }
      ;;
    push)
      branch=$(git rev-parse --abbrev-ref HEAD)
      printf '%s\n' "$branch" | grep -q -E "$BRANCH_RE" || refuse "the branch $branch is not type/kebab-case"
      # The scan CI runs after the push (tools/pr_scan.sh, here the copy
      # beside this script, which the workflow takes from main) on the title
      # and body of the change's pr.md, the one the branch adds under
      # openspec/changes/archive, and on the commits from the base to HEAD
      # and their added lines. The text goes to the scanner through the
      # environment only and is never run.
      prs=$(git diff --name-only "$base...HEAD" -- 'openspec/changes/archive/*/pr.md')
      [ "$(printf '%s\n' "$prs" | grep -c .)" -le 1 ] || refuse "more than one pr.md on the branch: $(printf '%s' "$prs" | tr '\n' ' ')"
      title=
      body=
      if [ -n "$prs" ] && [ -f "$prs" ]; then
        title=$(sed -n 1p "$prs")
        body=$(tail -n +3 "$prs")
      fi
      scan_out=$(PR_TITLE="$title" PR_BODY="$body" BASE_SHA=$(git rev-parse "$base^{commit}") HEAD_SHA=$(git rev-parse HEAD) sh "$here/pr_scan.sh" 2>&1)
      scan_status=$?
      [ "$scan_status" -eq 0 ] || refuse "the pull request scan found text CLAUDE.md forbids, or did not run (status $scan_status), so the push would fail the job scan:
$scan_out"
      printf '%s\n' "$scan_out"
      ;;
  esac
  echo "preflight $step: ok"
}

cmd=${1:-}
[ $# -gt 0 ] && shift
case "$cmd" in
  plan-check) plan_check "$@" ;;
  open) open_count "$@" ;;
  tdd) tdd "$@" ;;
  outcome) outcome "$@" ;;
  pr) pr "$@" ;;
  message) message "$@" ;;
  preflight) preflight "$@" ;;
  stages)
    paths=$(git diff --name-only "${BASE:-origin/main}...HEAD") || refuse "no diff from ${BASE:-origin/main}"
    . "$here/rules.sh"
    # The list the diff needs, without generators-check.
    stage_list() {
      if printf '%s\n' "$paths" | grep -q -E '^(carat/|bin/|test/|bench/|config/|tools/spinel/)|^(carat\.rb|Makefile|tools/metrics\.sh|docs/(actions|compatibility|codebase-map|architecture)\.md)$'; then
        echo "build docs-lint dev-build test-build test-run bench-budget metrics tools-test gates"
      elif printf '%s\n' "$paths" | grep -q -E "$TOOLS_RE|^\\.claude/"; then
        echo "docs-lint gates tools-test"
      else
        echo "docs-lint gates"
      fi
    }
    # generators-check, which CI runs in the job generators and the local
    # lists did not, joins when the diff touches what the generators or
    # their check read: the generators and their check, the header
    # generator, the page of the golden examples, and test/lint.rb, the lint
    # rule the copy of the generators runs (the cause of both CI reds of
    # rbs-tests). It follows test-run in the code list and docs-lint in the
    # others, and is never added otherwise.
    if printf '%s\n' "$paths" | grep -q -E '^(tools/(new|generators_check)\.sh|tools/spinel/gen_respond_to_tables\.rb|docs/examples\.md|test/lint\.rb)$'; then
      stage_list | awk '{ out = ""; for (i = 1; i <= NF; i++) { out = out (i > 1 ? " " : "") $i; if ($i == "test-run" || ($i == "docs-lint" && $0 !~ /test-run/)) out = out " generators-check" } print out }'
    else
      stage_list
    fi
    ;;
  wait)
    secs=${1:-}
    case "$secs" in ''|*[!0-9]*) refuse "wait takes 1 to 540 seconds, not ${secs:-nothing}" ;; esac
    [ "$secs" -ge 1 ] && [ "$secs" -le 540 ] || refuse "wait takes 1 to 540 seconds, not $secs"
    sleep "$secs"
    echo "waited ${secs}s"
    ;;
  *) usage ;;
esac

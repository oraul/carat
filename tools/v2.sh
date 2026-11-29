#!/bin/sh
# The deterministic steps of workflow v2 (.claude/workflows/deliver-v2.js,
# docs/workflow-v2.md). The workflow runs each through the v2-runner
# agent, which returns only the exit code and the output, and branches on
# the exit code: 0 done, 1 refused (the output says why), 2 usage.
#
# Usage:
#   sh tools/v2.sh sprint-check FILE   checks a sprint file's format:
#       a "# Sprint TIMESTAMP" title, a "Decisions:" line, and "## Task N:
#       TITLE" sections each with Source, Heading, Where, Accepted when,
#       and Entry lines; prints "sprint: ok, N tasks"
#   sh tools/v2.sh open TASKS   prints the number of open tasks of a
#       tasks.md: lines starting "- [ ] " (an indented line is no task)
#   sh tools/v2.sh tdd CHANGE   confirms each task of the change's
#       tasks.md, "- [x] ID TITLE (test: COMMAND)": the commit whose
#       subject is "test(tID): ..." (ID with its dots as hyphens) comes
#       before the fix commit of the same scope, and COMMAND, run in a
#       throwaway worktree, fails at the red commit and passes at the
#       fix; "(dup-of: ID)" stands on that task, "(gone: COMMAND)" on a
#       search that finds nothing at HEAD. Refuses an open task, a
#       command another task names, and a grep of the source. Prints
#       "confirmed ID" or "refused ID: why" per task, writes the
#       confirmed ids to $V2_STATE/confirmed (default build/v2/CHANGE),
#       and exits 1 when any task is refused. BASE (default origin/main)
#       starts the commit range.
#   sh tools/v2.sh outcome CHANGE SPRINT   reports each task of the
#       sprint file "done N: TITLE" when every tasks.md line marked
#       "[sprint N]" is in $V2_STATE/confirmed, else "deferred N: TITLE
#       (why)", and appends each deferred task's whole section, with a
#       "- From: SPRINT" line, to docs/sprints/deferred.md, so nothing
#       planning moved out of the backlog is lost
#   sh tools/v2.sh pr CHANGE TITLE   gates TITLE (a conventional commit
#       subject of at most 72 characters, scanned for forbidden text)
#       and $V2_STATE/body.md (tools/gates.sh pr-body), then writes the
#       title, a blank line, and the body to pr.md in the change's one
#       archive directory, which the pull request Action opens from
#   sh tools/v2.sh message CHANGE   prints the squash message: the body
#       of the archived pr.md (after its title and blank line), its
#       trailing blank lines dropped, a blank line, and exactly the
#       co-author trailer
#   sh tools/v2.sh preflight STEP [SPRINT]   checks a step's
#       preconditions in the current worktree, repairing what it can
#       (a shallow clone fetches its full history, a missing BASE is
#       fetched), and prints "preflight STEP: ok": every step needs a
#       clean worktree and the history back to BASE; contributor also a
#       sprint file that passes sprint-check; push also a branch named
#       type/kebab-case that is not main
#   sh tools/v2.sh wait SECONDS   sleeps 1 to 540 seconds in the
#       foreground, the merger's bounded wait for CI
set -u

refuse() { echo "refused: $*"; exit 1; }
usage() { sed -n '2,/^set -u/p' "$0" | sed '$d; s/^# \{0,1\}//'; exit 2; }

TASK_FIELDS="Source Heading Where Accepted_when Entry"

sprint_check() {
  file=${1:-}
  [ -n "$file" ] && [ -f "$file" ] || refuse "no sprint file ${file:-given}"
  grep -q -E '^# Sprint [0-9]{8}T[0-9]{6}Z$' "$file" || refuse 'no "# Sprint TIMESTAMP" title'
  grep -q -E '^Decisions: .+' "$file" || refuse 'no "Decisions:" line'
  count=$(grep -c -E '^## Task [0-9]+: .+' "$file")
  [ "$count" -gt 0 ] || refuse 'no "## Task N: TITLE" section'
  for field in $TASK_FIELDS; do
    label=$(printf '%s' "$field" | tr '_' ' ')
    missing=$(awk -v label="- $label:" '
      /^## Task [0-9]+: / { if (task != "" && !seen) { print task; exit } task = $3; sub(/:$/, "", task); seen = 0; next }
      index($0, label) == 1 { seen = 1 }
      END { if (task != "" && !seen) print task }' "$file" | head -n 1)
    [ -z "$missing" ] || refuse "task $missing has no \"- $label:\" line"
  done
  echo "sprint: ok, $count tasks"
}

open_count() {
  file=${1:-}
  [ -n "$file" ] && [ -f "$file" ] || refuse "no tasks file ${file:-given}"
  grep -c -E '^- \[ \] ' "$file"
  return 0
}

# tasks_file CHANGE: the change's tasks.md, open or archived.
tasks_file() {
  if [ -f "openspec/changes/$1/tasks.md" ]; then
    echo "openspec/changes/$1/tasks.md"
    return 0
  fi
  for f in openspec/changes/archive/*-"$1"/tasks.md; do
    [ -f "$f" ] && { echo "$f"; return 0; }
  done
  return 1
}

# runs_at SHA COMMAND: COMMAND's exit status in a throwaway worktree at SHA.
runs_at() {
  dir=$(mktemp -d "${TMPDIR:-/tmp}/v2tdd.XXXXXX") || return 2
  rmdir "$dir"
  git worktree add -q --detach "$dir" "$1" > /dev/null 2>&1 || { echo "refused: no worktree at $1" >&2; return 2; }
  (cd "$dir" && sh -c "$2") > /dev/null 2>&1
  status=$?
  git worktree remove --force "$dir" > /dev/null 2>&1
  return $status
}

# field LINE N: the Nth group of a task line.
field() {
  printf '%s\n' "$1" | sed -E "s/^- \[([ x])\] ([0-9][0-9.]*) .* \((test|dup-of|gone): (.*)\)$/\\$2/"
}

tdd() {
  change=${1:-}
  [ -n "$change" ] || usage
  file=$(tasks_file "$change") || refuse "no tasks.md for change $change"
  base=${BASE:-origin/main}
  state=${V2_STATE:-build/v2/$change}
  mkdir -p "$state" && : > "$state/confirmed"
  log=$(git log --reverse --format='%H %s' "$base..HEAD")
  failed=0
  seen_cmds=""
  dups=""
  tab=$(printf '\t')
  lines=$(grep -E '^- \[[ x]\] [0-9]' "$file")
  while IFS= read -r line; do
    [ -n "$line" ] || continue
    mark=$(field "$line" 1)
    if [ "$mark" = "$line" ]; then
      echo "refused ${line#- }: no (test: ...), (dup-of: ...), or (gone: ...)"; failed=1; continue
    fi
    id=$(field "$line" 2)
    kind=$(field "$line" 3)
    arg=$(field "$line" 4)
    if [ "$mark" = " " ]; then echo "refused $id: still open"; failed=1; continue; fi
    case "$kind" in
      dup-of) dups="$dups$id $arg
"; continue ;;
      gone)
        if sh -c "$arg" > /dev/null 2>&1; then echo "refused $id: its search still finds the code"; failed=1
        else echo "confirmed $id (gone)"; echo "$id" >> "$state/confirmed"; fi
        continue ;;
    esac
    case "$arg" in
      grep\ *|git\ grep\ *) echo "refused $id: a grep of the source is no test"; failed=1; continue ;;
    esac
    owner=$(printf '%s' "$seen_cmds" | awk -F "$tab" -v c="$arg" '$2 == c { print $1; exit }')
    if [ -n "$owner" ]; then echo "refused $id: repeats the test of $owner"; failed=1; continue; fi
    seen_cmds="$seen_cmds$id$tab$arg
"
    scope="t$(printf '%s' "$id" | tr '.' '-')"
    red=$(printf '%s\n' "$log" | awk -v s="$scope" 'index($2, "test(" s "):") == 1 { print $1; exit }')
    green=$(printf '%s\n' "$log" | awk -v s="$scope" -v r="$red" '
      r != "" && $1 == r { after = 1; next }
      after && index($2, "(" s "):") > 0 && index($2, "test(") != 1 { print $1; exit }')
    if [ -z "$red" ] || [ -z "$green" ]; then echo "refused $id: no test($scope) commit before its fix"; failed=1; continue; fi
    if runs_at "$red" "$arg"; then echo "refused $id: its test passes at its red commit $(printf '%.12s' "$red")"; failed=1; continue; fi
    if ! runs_at "$green" "$arg"; then echo "refused $id: its test fails at its fix commit $(printf '%.12s' "$green")"; failed=1; continue; fi
    echo "confirmed $id"
    echo "$id" >> "$state/confirmed"
  done <<LINES
$lines
LINES
  while read -r id orig; do
    [ -n "$id" ] || continue
    if grep -q -x -F "$orig" "$state/confirmed"; then echo "confirmed $id (dup-of $orig)"; echo "$id" >> "$state/confirmed"
    else echo "refused $id: its original $orig is not confirmed"; failed=1; fi
  done <<DUPS
$dups
DUPS
  return $failed
}

outcome() {
  change=${1:-}
  sprint=${2:-}
  [ -n "$change" ] || usage
  [ -n "$sprint" ] && [ -f "$sprint" ] || refuse "no sprint file ${sprint:-given}"
  file=$(tasks_file "$change") || refuse "no tasks.md for change $change"
  state=${V2_STATE:-build/v2/$change}
  confirmed="$state/confirmed"
  [ -f "$confirmed" ] || : > "$confirmed" 2> /dev/null || confirmed=/dev/null
  deferred=docs/sprints/deferred.md
  for n in $(sed -n -E 's/^## Task ([0-9]+): .*/\1/p' "$sprint"); do
    title=$(sed -n -E "s/^## Task $n: (.*)/\\1/p" "$sprint" | head -n 1)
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
    mkdir -p "$(dirname "$deferred")"
    [ -f "$deferred" ] || printf '# Deferred\n\nSprint tasks a delivery did not finish, each with its whole entry.\n' > "$deferred"
    {
      echo
      awk -v n="$n" '
        /^## Task [0-9]+: / { on = ($3 == n ":") }
        on { print }' "$sprint" | sed -e :a -e '/^\n*$/{$d;N;ba' -e '}'
      echo "- From: $sprint"
    } >> "$deferred"
  done
}

here=$(cd "$(dirname "$0")" && pwd)

# archive_dir CHANGE: the change's one archive directory.
archive_dir() {
  found=""
  for d in openspec/changes/archive/*-"$1"; do
    [ -d "$d" ] || continue
    [ -z "$found" ] || return 1
    found=$d
  done
  [ -n "$found" ] && echo "$found"
}

TITLE_RE='^(feat|fix|chore|docs|refactor|test|perf|style|build|ci|revert)(\([a-z0-9-]+\))?!?: [a-z][^.]*[^. ]$'

pr() {
  change=${1:-}
  title=${2:-}
  [ -n "$change" ] && [ -n "$title" ] || usage
  dir=$(archive_dir "$change") || refuse "no single archived change for $change"
  state=${V2_STATE:-build/v2/$change}
  body="$state/body.md"
  [ -f "$body" ] || refuse "no pull request body at $body"
  if [ ${#title} -gt 72 ] || ! printf '%s\n' "$title" | grep -q -E "$TITLE_RE"; then
    refuse "the title is not a conventional commit subject of at most 72 characters: $title"
  fi
  title_file=$(mktemp "${TMPDIR:-/tmp}/v2title.XXXXXX") || exit 2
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
  { printf '%s\n\n' "$title"; cat "$body"; } > "$dir/pr.md"
  echo "pr: wrote $dir/pr.md"
}

TRAILER='Co-Authored-By: Claude <noreply@anthropic.com>'

message() {
  change=${1:-}
  [ -n "$change" ] || usage
  dir=$(archive_dir "$change") && [ -f "$dir/pr.md" ] || refuse "no pr.md for $change"
  tail -n +3 "$dir/pr.md" | sed -e :a -e '/^\n*$/{$d;N;ba' -e '}'
  printf '\n%s\n' "$TRAILER"
}

BRANCH_RE='^(feature|bugfix|hotfix|release|chore)/[a-z0-9]+(-[a-z0-9]+)*$'

preflight() {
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
      sprint=${2:-}
      [ -n "$sprint" ] && [ -f "$sprint" ] || refuse "no sprint file ${sprint:-given}"
      checked=$(sprint_check "$sprint") || { echo "$checked"; exit 1; }
      ;;
    push)
      branch=$(git rev-parse --abbrev-ref HEAD)
      printf '%s\n' "$branch" | grep -q -E "$BRANCH_RE" || refuse "the branch $branch is not type/kebab-case"
      ;;
  esac
  echo "preflight $step: ok"
}

cmd=${1:-}
[ $# -gt 0 ] && shift
case "$cmd" in
  sprint-check) sprint_check "$@" ;;
  open) open_count "$@" ;;
  tdd) tdd "$@" ;;
  outcome) outcome "$@" ;;
  pr) pr "$@" ;;
  message) message "$@" ;;
  preflight) preflight "$@" ;;
  wait)
    secs=${1:-}
    case "$secs" in ''|*[!0-9]*) refuse "wait takes 1 to 540 seconds, not ${secs:-nothing}" ;; esac
    [ "$secs" -ge 1 ] && [ "$secs" -le 540 ] || refuse "wait takes 1 to 540 seconds, not $secs"
    sleep "$secs"
    echo "waited ${secs}s"
    ;;
  *) usage ;;
esac

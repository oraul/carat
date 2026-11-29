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

cmd=${1:-}
[ $# -gt 0 ] && shift
case "$cmd" in
  sprint-check) sprint_check "$@" ;;
  open) open_count "$@" ;;
  *) usage ;;
esac

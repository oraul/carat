#!/bin/sh
# The documents' size and quality gate (make docs-lint, a stage of make
# check): the documents an agent reads stay within their byte budgets and
# hold no forbidden content, no hard-wrapped pull request text, and no
# backticked repository path that does not exist. Prints "ok   CHECK" or
# "FAIL CHECK: why" lines and exits 1 when any check failed.
#
# Usage: sh tools/docs_lint.sh [ROOT]   (default: this repository)
#   budgets   each file of BUDGETS is at most its bytes
#   paragraphs  no paragraph of README.md is over 600 bytes: the lines of a run
#             of non-blank lines joined by a space, a bullet or a numbered item
#             being a paragraph of its own and a fenced line or a heading none
#   mermaid   README.md holds exactly one fenced mermaid block, which names the
#             planner, the contributor, the reviewer, and the merger and holds
#             no link (a markdown link, a click or href line, a scheme)
#   content   no URL, no email address but the trailer's, no session id, no
#             model name but an agent's frontmatter tier alias (tools/rules.sh)
#   wraps     the pull request template and docs/pull-requests.md's example body have no
#             line that continues the line above it, as GitHub would show it
#   paths     a backticked path under a tracked root names a file or directory
#             that exists, unless it holds a placeholder or is on the lane
#             queue item of the change being checked (DOCS_LINT_CHANGE, else
#             the branch name after its type), which names the paths the
#             change removes
#   refs      a reference to docs/architecture.md names a heading, never a
#             section number: "section 6" beside the file's name, or inside
#             the file itself, is refused, and the capitalized name after a
#             backticked docs/architecture.md and a comma must start with a
#             heading of the file as written; the backlog, which keeps its
#             entries as written, is not read
#   queue     every numbered item of the lane queues, docs/queue-feature.md
#             and docs/queue-backlog.md, names a tier T0 to T6 and
#             "estimated small", "estimated medium", or "estimated large";
#             the items under a "## Sprint" heading, up to the next "## "
#             heading, are 0 to 3 in each lane, at most one of them saying
#             "pipeline" in its parenthesis without T0, and that one a
#             defect, unless a line of that section begins "The
#             user-approved exception"; each file within its lane's budget,
#             QUEUE_BUDGET_FEATURE or QUEUE_BUDGET_BACKLOG; only the lane
#             being checked
#             (own_lane, DOCS_LINT_LANE feature, backlog, or all), both on
#             main, a detached head, and a branch adding a plan.md
#   placeholders  no line of docs/actions.md, docs/compatibility.md, or
#             docs/codebase-map.md, and no line of a file under carat/ or
#             config/, holds "TODO: ", and no comment line of a file under
#             test/ does: the text the generators of tools/new.sh write
#             for an author to replace, so none reaches a merge
#   freeze    only the plan.md a branch adds is edited or deleted by it:
#             a branch, a planner's too, that edits or deletes an
#             openspec/changes/NAME/plan.md, an archived one too, which
#             stood at the merge base of BASE, committed (a merge
#             commit's too), swapped for a symlink, or staged, fails,
#             but for the archive move of its own change's plan.md, byte
#             for byte, into openspec/changes/archive/DATE-NAME/plan.md
#   required  each file of REQUIRED exists (docs/design.md, the binding look)
set -u

here=$(cd "$(dirname "$0")" && pwd)
root=${1:-$(cd "$here/.." && pwd)}
cd "$root" || exit 2
failed=0
gate=""

# The forbidden-content patterns, bad, ok, and scan, shared with
# tools/gates.sh.
. "$here/rules.sh"

# "PATTERN BYTES" lines: every file the pattern matches is at most BYTES.
# Raising a budget is a reviewed line of this file. README.md's 6144 leaves
# room for its one flowchart (readme-rewrite).
BUDGETS="CLAUDE.md 4096
.claude/agents/*.md 8192
README.md 6144
docs/architecture.md 30000"
# Each lane queue's own budget bounds what the planner rewrites and
# every agent may read at a start, so one lane's growth never fails the
# other lane's check (lane-isolation): together the one queue's 17,369
# bytes before the lanes and 600 for the second file's title and opening
# line, split by the queues' sizes at fa889a3 (feature 6,884, backlog
# 10,901) with 92 bytes of headroom each.
QUEUE_BUDGET_FEATURE=6976
QUEUE_BUDGET_BACKLOG=10993

# The paths a change retired that the backlog files, the documents keeping
# older entries as they were written, may still name: the one queue and
# history the lanes replaced, the one backlog file docs/backlog/ replaced
# (backlog-per-file), the scout's agent file the user's decision deleted
# (scout-drop), and the files of workflow v1 (remove-workflow-v1): its
# workflows, agents, commands, tools, and records. Every other document
# names only files that exist.
RETIRED_V1='\.claude/workflows/(deliver-change|sprint-planning|periodic-review)\.js|\.claude/agents/(checker|security-reviewer|quality-reviewer|benchmark|retrospective)\.md|\.claude/commands/(deliver|plan|review|sprint|status)\.md|tools/(run_state|lane_facts|brief|ci_wait)\.sh|docs/(goals|brief-standard|contributor-notes)\.md|docs/findings(/|/[a-z0-9-]+\.md)?|docs/(sprints|metrics-feature|metrics-backlog)\.tsv'
RETIRED='docs/queue\.md|docs/metrics\.tsv|docs/backlog\.md|\.claude/agents/scout\.md'"|$RETIRED_V1"
# The retired path a lane queue may still name until the planner rewrites
# it: the one backlog file, which docs/queue-feature.md names while a
# backlog-lane change may not edit the feature lane's files.
RETIRED_QUEUE='docs/backlog\.md'

# The documents every checkout must hold: docs/design.md is the one binding
# description of the look, which CLAUDE.md and docs/architecture.md name.
REQUIRED="docs/design.md"

# The documents an agent reads; the generated OpenSpec commands are not ours.
documents() {
  for f in CLAUDE.md README.md docs/*.md .claude/agents/*.md .claude/commands/*.md \
    .github/pull_request_template.md; do
    [ -f "$f" ] && echo "$f"
  done
  [ ! -d docs/backlog ] || find docs/backlog -type f -name '*.md' | LC_ALL=C sort
}

check_budgets() {
  gate=budgets
  start=$failed
  report=""
  while read -r pattern limit; do
    for f in $pattern; do
      [ -f "$f" ] || continue
      size=$(wc -c < "$f" | tr -d ' ')
      if [ "$size" -gt "$limit" ]; then
        bad "$f is $size bytes, over its budget of $limit"
      else
        report="$report $f=$size"
      fi
    done
  done <<EOF
$BUDGETS
EOF
  [ $failed -ne $start ] || ok "$(echo "$report" | wc -w | tr -d ' ') file(s) within budget"
}

# The longest a paragraph of README.md may be, so it stays a page a person
# reads (readme-rewrite).
README_PARAGRAPH=600

check_paragraphs() {
  gate=paragraphs
  start=$failed
  [ -f README.md ] || return 0
  hits=$(awk -v limit="$README_PARAGRAPH" '
    function flush() {
      if (len > limit) print "README.md:" first " is " len " bytes, over the " limit " of a paragraph"
      len = 0; first = 0
    }
    /^```/ { flush(); fence = !fence; next }
    fence { next }
    $0 == "" || /^#/ { flush(); next }
    /^(- |[0-9]+[.] )/ { flush() }
    { if (first == 0) { first = NR; len = length($0) } else len += 1 + length($0) }
    END { flush() }' README.md)
  # split a long paragraph, or move its text to the document that owns it
  printf '%s\n' "$hits" | while IFS= read -r hit; do
    [ -z "$hit" ] || echo "FAIL $gate: $hit"
  done
  [ -z "$hits" ] || failed=$((failed + 1))
  [ $failed -ne $start ] || ok "README.md paragraphs within $README_PARAGRAPH bytes"
}

check_mermaid() {
  gate=mermaid
  start=$failed
  [ -f README.md ] || return 0
  blocks=$(grep -c '^```mermaid$' README.md)
  if [ "$blocks" -ne 1 ]; then
    bad "README.md holds $blocks mermaid blocks, not 1"
  else
    block=$(awk '/^```mermaid$/ { on = 1; next } on && /^```/ { exit } on' README.md)
    for role in planner contributor reviewer merger; do
      printf '%s\n' "$block" | grep -q -i -w "$role" || bad "the mermaid block of README.md does not name the $role"
    done
    ! printf '%s\n' "$block" | grep -q -i -E '\]\(|(^|[[:space:]])(click|href)([[:space:]]|$)|://' ||
      bad "the mermaid block of README.md holds a link; GitHub renders the flowchart, and a link in it would leave the page"
  fi
  [ $failed -ne $start ] || ok "README.md holds one mermaid block, naming the four roles, with no link"
}

check_content() {
  gate=content
  start=$failed
  # shellcheck disable=SC2046
  scanned "" $(documents)
  [ $failed -ne $start ] || ok "$(documents | wc -l | tr -d ' ') document(s)"
}

# wrapped LABEL: the lines of standard input that follow a non-blank line
# without being a bullet, heading, rule, or comment, each after LABEL and
# its line number.
wrapped() {
  awk -v label="$1" '
    $0 != "" && prev != "" && $0 !~ /^(- |#|---|<!--)/ { print label ":" NR ": " $0 }
    { prev = $0 }'
}

# The example body of docs/pull-requests.md: the fenced block after
# "### Example".
example() {
  awk '/^### Example$/ { seen = 1; next }
    seen && /^```$/ { if (on) exit; on = 1; next }
    on { print }' docs/pull-requests.md
}

check_wraps() {
  gate=wraps
  start=$failed
  hits=$(
    [ ! -f .github/pull_request_template.md ] ||
      wrapped .github/pull_request_template.md < .github/pull_request_template.md
    [ ! -f docs/pull-requests.md ] || example | wrapped "docs/pull-requests.md example"
  )
  [ -z "$hits" ] || bad "a hard-wrapped line, which GitHub shows broken; write each paragraph and bullet on one line:
$hits"
  [ $failed -ne $start ] || ok "pull request template and example"
}

# The change being checked: DOCS_LINT_CHANGE, else the current branch
# name after its type (the check clone checks out the branch's name). A
# detached head, as CI's merge ref, names no change, so it skips no queue
# item and the path check reads every item's paths.
own_change() {
  name=${DOCS_LINT_CHANGE:-$(git symbolic-ref -q --short HEAD 2>/dev/null)}
  name=${name#*/}
  printf '%s\n' "$name" | grep -x -E '[a-z0-9][a-z0-9-]*'
}

# The FILE:LINE of each lane queue item naming the change being checked,
# whose paths the change itself removes or moves (lint-own-queue-paths).
own_items() {
  name=$(own_change) || return 0
  for q in docs/queue-feature.md docs/queue-backlog.md; do
    [ -f "$q" ] && grep -n -E "^[0-9]+[.] \`$name\`" "$q" | sed "s|^\([0-9]*\):.*|$q:\1|"
  done
}

check_paths() {
  gate=paths
  start=$failed
  # shellcheck disable=SC2046
  spans=$(grep -n -o '`[^` ]*`' $(documents) | tr -d '`' |
    grep -E ':(carat|bin|test|bench|tools|docs|config|openspec|\.claude|\.github)/' |
    grep -v -E ':.*([<>*${}]|NAME|CHANGE|KIND|\.\.\.)' | grep -v -E "^docs/backlog/[^:]*\.md:[0-9]+:($RETIRED)(:[0-9][0-9,-]*)?\$" |
    grep -v -E "^docs/queue-(feature|backlog)\.md:[0-9]+:($RETIRED_QUEUE)\$")
  own=$(own_items)
  dead=$(printf '%s\n' "$spans" | while IFS= read -r line; do
    [ -n "$line" ] || continue
    [ -z "$own" ] || ! printf '%s\n' "$own" | grep -q -x -F "$(printf '%s\n' "$line" | cut -d: -f1-2)" || continue
    path=${line#*:*:}
    path=$(printf '%s' "$path" | sed -E 's/:[0-9][0-9,-]*$//')
    [ -e "$path" ] || echo "$line"
  done)
  [ -z "$dead" ] || bad "a backticked path that does not exist; fix the path or drop the backticks:
$dead"
  [ $failed -ne $start ] || ok "$(printf '%s\n' "$spans" | grep -c .) path(s) exist"
}

# The references to docs/architecture.md, outside the backlog: the lines
# that name a section by number, and the heading-name references (a
# backticked docs/architecture.md, a comma, and a capitalized name) whose
# name starts no heading of the file. Prints "FILE:LINE: TEXT" for each
# fault, then "refs N" with the count of heading references read.
reference_faults() {
  heads=$(mktemp "${TMPDIR:-/tmp}/carat-docs-lint.XXXXXX")
  [ ! -f docs/architecture.md ] || grep '^#' docs/architecture.md | sed -E 's/^#+ +//; s/^[0-9]+([.][0-9]+)*[.]? +//' > "$heads"
  # shellcheck disable=SC2046
  awk -v heads="$heads" '
    BEGIN { while ((getline h < heads) > 0) names[++n] = h; count = 0 }
    {
      line = $0
      if (FILENAME == "docs/architecture.md" && line ~ /[Ss]ections? [0-9]/) print FILENAME ":" FNR ": a numbered section reference: " line
      else if (line ~ /architecture([.]md)?`?,? +sections? +[0-9]/ || line ~ /sections? +[0-9][0-9.]*[^`]* (of|in) `?docs\/architecture/) print FILENAME ":" FNR ": a numbered section reference: " line
      while (match(line, /docs\/architecture[.]md`, [A-Z]/)) {
        rest = substr(line, RSTART + RLENGTH - 1)
        line = substr(line, RSTART + RLENGTH)
        count++
        found = 0
        for (i = 1; i <= n; i++) {
          if (index(rest, names[i]) == 1 && substr(rest, length(names[i]) + 1, 1) !~ /[A-Za-z0-9]/) found = 1
        }
        if (!found) print FILENAME ":" FNR ": a heading reference that starts no heading of docs/architecture.md: " substr(rest, 1, 40)
      }
    }
    END { print "refs " count }' $(documents | grep -v '^docs/backlog/')
  rm -f "$heads"
}

check_refs() {
  gate=refs
  start=$failed
  out=$(reference_faults)
  hits=$(printf '%s\n' "$out" | grep -v '^refs [0-9]*$')
  [ -z "$hits" ] || bad "a reference to docs/architecture.md that names no heading; cite the heading, as in \`docs/architecture.md\`, Ports:
$hits"
  [ $failed -ne $start ] || ok "$(printf '%s\n' "$out" | sed -n 's/^refs //p') heading reference(s) resolve, none numbered"
}

# The lane being checked: DOCS_LINT_LANE (feature, backlog, or all), else
# the lane whose queue holds the checked change's item (own_change), else
# the branch's type: feature/ the feature lane, another type the backlog
# lane. Main and a detached head (CI) check all lanes.
# planner_branch: whether the branch adds a plan.md
# (openspec/changes/NAME/plan.md, not one under openspec/changes/archive/,
# which an archive move adds) from BASE, committed or staged, which
# only the planner does, moving items out of both lane queues; it lifts no
# freeze, which check_freeze holds for every branch.
planner_branch() {
  [ -n "$({ git log --first-parent --no-merges --no-renames --diff-filter=A --name-only --format= "${BASE:-origin/main}..HEAD" -- 'openspec/changes/*/plan.md' 2>/dev/null |
      while IFS= read -r p; do [ -z "$p" ] || ! git cat-file -e "HEAD:$p" 2>/dev/null || echo "$p"; done
    git diff --cached --no-renames --name-only --diff-filter=A -- 'openspec/changes/*/plan.md' 2>/dev/null; } |
      grep -E '^openspec/changes/[^/]+/plan[.]md$' | grep -v '^openspec/changes/archive/')" ]
}

own_lane() {
  case "${DOCS_LINT_LANE:-}" in
    feature|backlog|all) echo "$DOCS_LINT_LANE"; return 0 ;;
  esac
  # the planner's branch moves items out of both queues: check both
  if planner_branch; then
    echo all
    return 0
  fi
  if name=$(own_change); then
    for l in feature backlog; do
      [ -f "docs/queue-$l.md" ] && grep -q -E "^[0-9]+[.] \`$name\` [(]" "docs/queue-$l.md" && { echo "$l"; return 0; }
    done
  fi
  case "$(git symbolic-ref -q --short HEAD 2>/dev/null)" in
    feature/*) echo feature ;;
    */*) echo backlog ;;
    *) echo all ;;
  esac
}

# The items of each lane queue checked, lines that start with a number and
# a period: each names its tier and its size. A lane's sprint holds at
# most its share of the sprint of 6 (3 + 3, the user's decision of
# 2026-11-17), the feature lane 3 and the backlog lane 3; the sprint, the
# sprint sections checked together, holds a pipeline item only for a
# defect, at most one (T0 exempt), unless a line beginning "The
# user-approved exception" in one of them lifts it; each file within its
# lane's budget. A lane's check reads only its own queue (own_lane), so
# the other lane's file never fails it; the full runs on main and in CI
# keep the limit across both.
check_queue() {
  gate=queue
  start=$failed
  total=0
  sprints=""
  marked=""
  lane=$(own_lane)
  for l in feature backlog; do
    [ "$lane" = all ] || [ "$lane" = "$l" ] || continue
    file=docs/queue-$l.md
    [ -f "$file" ] && check_lane "$file" 3 "$l"
  done
  where="across both lanes"
  [ "$lane" = all ] || where="in the $lane lane"
  pipeline=$(printf '%s\n' "$sprints" | sed -n 's/^[^(]*(\([^)]*\)).*/\1/p' | grep -w pipeline | grep -v -w T0)
  others=$(printf '%s\n' "$pipeline" | grep . | grep -c -v -w defect)
  pipeline=$(printf '%s\n' "$pipeline" | grep -c .)
  # A line beginning "The user-approved exception" lifts the pipeline
  # limits for its sprint; an item line begins with its number instead.
  [ -n "$marked" ] || { [ "$pipeline" -le 1 ] && [ "$others" -eq 0 ]; } ||
    bad "the sprint holds $pipeline pipeline items $where, $others of them no defect; at most 1, a defect (T0 exempt), without a line beginning \"The user-approved exception\""
  if [ $failed -eq $start ]; then
    if [ "$lane" = all ]; then ok "$total item(s) with a tier and a size"; else ok "$total item(s) with a tier and a size, the $lane lane"; fi
  fi
}

# The lines of a lane queue's sprint section, up to the next "## " heading,
# read once for the items and the exception lines. sprint_section FILE
sprint_section() {
  awk '/^## / { on = /^## Sprint/; next } on' "$1"
}

# One lane file: its bytes against its lane's budget, its tiers, sizes,
# and sprint share; its sprint items and exception lines are added to the
# sprint's for check_queue. check_lane FILE SHARE LANE
check_lane() {
  bytes=$(wc -c < "$1")
  case "$3" in feature) budget=$QUEUE_BUDGET_FEATURE ;; *) budget=$QUEUE_BUDGET_BACKLOG ;; esac
  [ "$bytes" -le "$budget" ] || bad "$1 is $bytes bytes, over the $3 lane's budget of $budget"
  items=$(grep -n -E '^[0-9]+[.] ' "$1")
  untiered=$(printf '%s\n' "$items" | grep . | grep -v -E '(^|[^A-Za-z0-9])T[0-6]([^0-9]|$)' | cut -c1-80)
  unsized=$(printf '%s\n' "$items" | grep . | grep -v -E 'estimated (small|medium|large)' | cut -c1-80)
  [ -z "$untiered" ] || bad "a queue item without a tier T0 to T6:
$untiered"
  [ -z "$unsized" ] || bad "a queue item without \"estimated small\", \"estimated medium\", or \"estimated large\":
$unsized"
  # A drained sprint, every item delivered, waits with 0 items.
  sprint=$(sprint_section "$1" | grep -E '^[0-9]+[.] ')
  if grep -q '^## Sprint' "$1"; then
    count=$(printf '%s\n' "$sprint" | grep -c .)
    [ "$count" -le "$2" ] || bad "$1: the sprint holds $count items, not 0 to $2"
    sprints="$sprints
$sprint"
    marked="$marked$(sprint_section "$1" | grep '^The user-approved exception')"
  fi
  total=$((total + $(printf '%s\n' "$items" | grep -c .)))
}

check_required() {
  gate=required
  start=$failed
  for f in $REQUIRED; do
    [ -f "$f" ] || bad "$f is missing"
  done
  [ $failed -ne $start ] || ok "$(printf '%s\n' $REQUIRED | grep -c .) file(s)"
}

# The "TODO: " placeholders the generators write (tools/new.sh) and the
# files they write them into; a test's string that holds one is no comment.
check_placeholders() {
  gate=placeholders
  start=$failed
  hits=$(
    for f in docs/actions.md docs/compatibility.md docs/codebase-map.md; do
      [ ! -f "$f" ] || grep -n -F 'TODO: ' "$f" | sed "s|^|$f:|"
    done
    [ ! -d carat ] || grep -r -I -n -F 'TODO: ' carat
    [ ! -d config ] || grep -r -I -n -F 'TODO: ' config
    [ ! -d test ] || grep -r -I -n -E '^[[:space:]]*#.*TODO: ' test
  )
  [ -z "$hits" ] || bad "a generator's placeholder is left; write the text it stands for:
$hits"
  [ $failed -ne $start ] || ok "no TODO: placeholder in the files the generators write"
}

# frozen_plans: the plan.md paths that the commits of the branch from BASE,
# and its staged changes, change (modify, delete, or swap for a symlink:
# every status but an add), one "STATUS<tab>PATH" per line, an archived
# plan.md (openspec/changes/archive/DATE-NAME/plan.md) as well as an open
# one: the archive move of a change is an add there. The net change
# of the merge base against HEAD is read too, for an edit that only a merge
# commit carries.
frozen_plans() {
  { git log --first-parent --no-merges --no-renames --name-status --format= "${BASE:-origin/main}..HEAD" -- 'openspec/changes/*/plan.md' 2>/dev/null
    git diff --no-renames --name-status "$(git merge-base "${BASE:-origin/main}" HEAD 2>/dev/null)" HEAD -- 'openspec/changes/*/plan.md' 2>/dev/null
    git diff --cached --no-renames --name-status -- 'openspec/changes/*/plan.md' 2>/dev/null; } |
    awk -F'\t' '$1 != "A" && $2 ~ /^openspec\/changes\/([^\/]+|archive\/[^\/]+)\/plan[.]md$/ { print }' | sort -u
}

# archived_plan NAME PATH: the index holds, under
# openspec/changes/archive/DATE-NAME/plan.md, the very bytes PATH had
# where the branch began (an archive move of the change's plan.md).
archived_plan() {
  old=$(git rev-parse "$(git merge-base "${BASE:-origin/main}" HEAD 2>/dev/null)":"$2" 2>/dev/null) || return 1
  git ls-files -s -- 'openspec/changes/archive/*/plan.md' |
    awk -v blob="$old" -v name="$1" '$2 == blob { n = $4; sub(/^openspec\/changes\/archive\/[0-9]+-[0-9]+-[0-9]+-/, "", n); sub(/\/plan[.]md$/, "", n); if (n == name) found = 1 } END { exit !found }'
}

check_freeze() {
  gate=freeze
  start=$failed
  own=$(own_change) || own=""
  tab=$(printf '\t')
  mb=$(git merge-base "${BASE:-origin/main}" HEAD 2>/dev/null) || mb=""
  hits=$(frozen_plans | while IFS="$tab" read -r st path; do
    # a plan.md the branch adds stood nowhere at its base: its own
    [ -z "$mb" ] || git cat-file -e "$mb:$path" 2>/dev/null || continue
    name=${path#openspec/changes/}
    name=${name%/plan.md}
    [ "$st" = D ] && [ "$name" = "$own" ] && archived_plan "$name" "$path" && continue
    printf '%s ' "$path"
  done)
  [ -z "$hits" ] || bad "a plan.md is the planner's, frozen once written, but this branch edits or deletes: $hits"
  [ $failed -ne $start ] || ok "no plan.md is edited or deleted but by its own archive move"
}

check_budgets
check_required
check_paragraphs
check_mermaid
check_content
check_wraps
check_paths
check_refs
check_queue
check_freeze
check_placeholders
[ "$failed" -eq 0 ]

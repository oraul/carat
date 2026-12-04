#!/bin/sh
# The pull request opened on the branch push. A pull request created or
# edited over GitHub's API from a cloud session reaches GitHub with a
# footer the session's network layer appends, and its git proxy refuses a
# tag push and a ref delete, while a branch push arrives unchanged; so no
# session creates or edits a pull request with a tool or GitHub's API.
# The package step, and a body fix, commits the title and the gated body
# as pr.md in the archived OpenSpec change and pushes the branch; the
# push runs .github/workflows/branch-push.yml, whose completion runs
# .github/workflows/open-pr.yml from main, which opens the pull request
# from that file, or sets an open one's title and body to it, with main's
# copy of this script, never the branch's.
#
# Usage:
#   sh tools/open_pr.sh read BRANCH DIR      the workflow: fetches the
#       branch's tip and reads the one pr.md of an archived change that
#       HEAD's tree (main's) lacks into DIR/title and DIR/body; leaves DIR
#       empty, with nothing to open, when the branch is of no allowed
#       type, is gone, or holds no new pr.md
#   sh tools/open_pr.sh gate DIR TOOLS       the workflow: TOOLS/gates.sh
#       pr-body on DIR/body and TOOLS/scan_text.sh on DIR/title, TOOLS
#       the tools directory of main's checkout
#   sh tools/open_pr.sh rule                 the workflow, with GH_TOKEN
#       and GH_REPO, before the token step: refuses unless the environment
#       AI admits exactly one deployment ref, the branch main, the setting
#       that keeps PR_TOKEN from any branch's own workflow
#   sh tools/open_pr.sh open BRANCH DIR      the workflow, with GH_TOKEN
#       and GH_REPO: opens the pull request from DIR/title and DIR/body
#       with gh, or, when the branch has one open in GH_REPO, sets its
#       title and body to them where either differs (more than one open is
#       refused); a fork's pull request on a branch of the same name is
#       neither counted nor edited; reads the text back by number and
#       fails unless both equal the files but for trailing newlines
#
# Exit status: 0 done or nothing to do, 1 refused or not equal, 2 a usage
# error.
set -u

# The branch types of CLAUDE.md, and the kebab-case name of tools/workflow.sh,
# which holds the same pattern.
BRANCH_RE='^(feature|bugfix|hotfix|release|chore)/[a-z0-9]+(-[a-z0-9]+)*$'
PR_MD_RE='^openspec/changes/archive/[0-9]{4}-[0-9]{2}-[0-9]{2}-[a-z0-9][a-z0-9-]*/pr[.]md$'

usage() {
  sed -n '/^# Usage:/,/^# Exit status:/p' "$0" | sed 's/^# \{0,1\}//' >&2
  exit 2
}

refuse() {
  echo "open_pr: refused: $*" >&2
  exit 1
}

# whole_match TEXT REGEX: TEXT, one line, is matched whole by the extended
# REGEX; tools/agent_guard.sh's matches finds it anywhere in the line.
whole_match() {
  printf '%s\n' "$1" | grep -q -x -E "$2"
}

# gate_text TITLE-FILE BODY-FILE TOOLS: the pr-body gate and the title scan
# of TOOLS, main's in the workflow.
gate_text() {
  [ "$(wc -l < "$1")" -eq 1 ] && [ -n "$(tr -d ' \t\r\n' < "$1")" ] || refuse "the title is not one line of text"
  out=$(sh "$3/gates.sh" pr-body "$2") || refuse "the body fails the pr-body gate:
$out"
  out=$(tr -d '\r' < "$1" | sh "$3/scan_text.sh" --where title)
  [ $? -ne 2 ] || refuse "tools/scan_text.sh failed, so the title was not read"
  [ -z "$out" ] || refuse "the title holds forbidden text:
$out"
}

# live_text NUMBER DIR: the pull request's title and body, as gh reads
# them back in one call, into DIR/title.live and DIR/body.live. The title is
# one line, which gate_text checked, so the first line is the title and the
# rest the body; a live title with a line break splits wrongly and then
# differs from pr.md's, which the read-back refuses.
live_text() {
  gh pr view "$1" --repo "$GH_REPO" --json title,body --jq '.title, .body' > "$2/view.live" || refuse "cannot read the title and body back"
  sed -n 1p "$2/view.live" > "$2/title.live"
  sed 1d "$2/view.live" > "$2/body.live"
}

# chomped FILE: the file's text without its trailing newlines.
chomped() {
  printf '%s' "$(cat "$1")"
}

# same_part DIR PART: DIR/PART, pr.md's title or body, equals DIR/PART.live,
# the pull request's, but for trailing newlines.
same_part() {
  [ "$(chomped "$1/$2")" = "$(chomped "$1/$2.live")" ]
}

cmd=${1:-}
[ -n "$cmd" ] || usage
shift
case "$cmd" in
  read)
    [ $# -eq 2 ] || usage
    branch=$1
    dir=$2
    # branch-push fires on every type/** push: a name this tool does not
    # take has no pull request to open, and is no failure of open-pr.
    if ! whole_match "$branch" "$BRANCH_RE"; then
      echo "open_pr: not a Conventional Branch of an allowed type: $branch: nothing to open"
      exit 0
    fi
    mkdir -p "$dir" || exit 1
    if ! git ls-remote --exit-code --heads origin "refs/heads/$branch" >/dev/null 2>&1; then
      echo "open_pr: no branch $branch on origin: nothing to open"
      exit 0
    fi
    ref=refs/remotes/origin/$branch
    git fetch -q --depth=1 --no-tags origin "+refs/heads/$branch:$ref" || refuse "cannot fetch $branch"
    # A pr.md main's tree also holds is an older change's record.
    found=$(git ls-tree -r --name-only "$ref" -- openspec/changes/archive |
      grep -E "$PR_MD_RE" | while IFS= read -r path; do
        git cat-file -e "HEAD:$path" 2>/dev/null || printf '%s\n' "$path"
      done)
    if [ -z "$found" ]; then
      echo "open_pr: $branch holds no new pr.md: nothing to open"
      exit 0
    fi
    [ "$(printf '%s\n' "$found" | wc -l)" -eq 1 ] || refuse "$branch holds more than one new pr.md:
$found"
    git show "$ref:$found" > "$dir/message" || refuse "cannot read $found"
    sed -n 1p "$dir/message" > "$dir/title.read"
    [ -n "$(tr -d ' \t\r\n' < "$dir/title.read")" ] || refuse "$found has no title line"
    [ -z "$(sed -n 2p "$dir/message")" ] || refuse "the second line of $found is not blank"
    sed '1,2d' "$dir/message" > "$dir/body"
    [ -s "$dir/body" ] || refuse "$found has no body"
    # The title last: its presence tells the workflow there is one to open.
    mv "$dir/title.read" "$dir/title"
    echo "open_pr: read $found from $branch" ;;
  gate)
    [ $# -eq 2 ] || usage
    gate_text "$1/title" "$1/body" "$2"
    echo "open_pr: the title and body pass" ;;
  rule)
    [ $# -eq 0 ] || usage
    [ -n "${GH_REPO:-}" ] || refuse "GH_REPO is not set"
    # The environment's secrets reach a job only on a deployment ref its
    # rule admits; with every branch admitted, a branch's own workflow
    # naming AI reads PR_TOKEN. null is the rule admitting every branch.
    policy=$(gh api "repos/$GH_REPO/environments/AI" --jq '.deployment_branch_policy | if . == null then "every branch" else "\(.protected_branches) \(.custom_branch_policies)" end') ||
      refuse "cannot read the environment AI of $GH_REPO"
    refs=""
    if [ "$policy" = "false true" ]; then
      refs=$(gh api "repos/$GH_REPO/environments/AI/deployment-branch-policies" --jq '.branch_policies[] | "\(.type // "branch") \(.name)"') ||
        refuse "cannot read the deployment refs of the environment AI"
    fi
    if [ "$policy" != "false true" ] || [ "$refs" != "branch main" ]; then
      case "$policy" in
        "every branch") admitted="every branch" ;;
        "false true") admitted=$(printf '%s' "${refs:-no ref}" | tr '\n' ';' | sed 's/;/; /g') ;;
        "true "*) admitted="the protected branches" ;;
        *) admitted="an unknown rule ($policy)" ;;
      esac
      refuse "the environment AI admits $admitted as deployment refs, not the branch main alone: set its deployment branches to the selected branch main, or any branch's own workflow can read PR_TOKEN"
    fi
    echo "open_pr: the environment AI admits the branch main alone" ;;
  open)
    [ $# -eq 2 ] || usage
    branch=$1
    dir=$2
    whole_match "$branch" "$BRANCH_RE" || refuse "not a Conventional Branch of an allowed type: $branch"
    [ -n "${GH_REPO:-}" ] || refuse "GH_REPO is not set"
    # --head matches a head branch's name in any repository, so a fork's
    # pull request on a branch of the same name is listed too: only those
    # of this repository count, and each is named by its number, never by
    # the branch, which gh resolves to any pull request of that head name.
    listed=$(gh pr list --repo "$GH_REPO" --head "$branch" --state open --json number,isCrossRepository --jq '.[] | "\(.number) \(.isCrossRepository)"') ||
      refuse "cannot list the pull requests of $branch"
    numbers=$(printf '%s\n' "$listed" | awk '
      $0 == "" { next }
      $0 !~ /^[0-9]+ (true|false)$/ { bad = 1; exit }
      $2 == "false" { print $1 }
      END { exit bad }') ||
      refuse "gh pr list printed no number and repository flag: $listed"
    count=$(printf '%s' "$numbers" | grep -c '^' || true)
    [ "$count" -le 1 ] || refuse "$branch has $count open pull requests in $GH_REPO: close all but one"
    if [ "$count" -eq 1 ]; then
      number=$numbers
      live_text "$number" "$dir"
      if same_part "$dir" title && same_part "$dir" body; then
        echo "open_pr: the open pull request $number of $branch already holds pr.md's title and body"
        exit 0
      fi
      gh pr edit "$number" --repo "$GH_REPO" --title "$(cat "$dir/title")" --body-file "$dir/body" ||
        refuse "gh pr edit failed"
      done_text="set the title and body of the open pull request $number of $branch"
    else
      created=$(gh pr create --repo "$GH_REPO" --base main --head "$branch" --title "$(cat "$dir/title")" --body-file "$dir/body") ||
        refuse "gh pr create failed"
      # gh prints the new pull request's address, its number last.
      number=$(printf '%s\n' "$created" | sed -n '$s|.*/pull/\([0-9][0-9]*\)$|\1|p')
      whole_match "$number" '[0-9]+' || refuse "gh pr create printed no pull request number: $created"
      done_text="opened the pull request $number of $branch"
    fi
    live_text "$number" "$dir"
    for part in title body; do
      same_part "$dir" "$part" ||
        refuse "the pull request's $part differs from pr.md's"
    done
    echo "open_pr: $done_text, its title and body equal to pr.md's" ;;
  *) usage ;;
esac

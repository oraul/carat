#!/bin/sh
# The guard of the workflow runner and merger (.claude/agents/runner.md,
# merger.md); the contributor and planner run the contributor
# profile of tools/agent_guard.sh. Each hook fetches this file from
# origin's main the way theirs fetch tools/agent_guard.sh, so a branch
# cannot change it, and runs it with the profile and the tool call's
# JSON on stdin. It exits 0 to allow and 2, with the reason on stderr, to
# refuse.
#
# Usage: sh tools/workflow_guard.sh PROFILE < HOOK-JSON
#
# A Bash call: both profiles refuse a command of several lines, a network
# tool (curl, wget, ssh, scp, nc, gh, by any path), and git push, remote,
# config, filter-branch, or update-ref behind any git option, --no-verify,
# and core.hooksPath, but for these forms:
#   runner   git push -q -u origin HEAD:refs/heads/TYPE/NAME followed by
#            ; or && or the end, the workflow's push; the runner runs what
#            the workflow built
#   merger   only sh .git/workflow/NAME/tools/workflow.sh wait SECONDS (main's copy
#            the workflow made); cd tmp/.deliver-NAME && sh
#            ../../.git/workflow/NAME/tools/workflow.sh message NAME; git remote get-url origin;
#            git -C tmp/.deliver-NAME rev-parse HEAD; and git log, status,
#            rev-parse, or show with plain words and no writing option
# The merger's merge tool call: a squash merge in origin's repository (the
# owner and the name, its address's last two path segments) whose
# expectedHeadSha is the
# head of a worktree tmp/.deliver-NAME that git lists for the project, with
# commit_message exactly the body of the archived pr.md in that commit,
# never the working tree's copy (after its title and
# blank line, trailing blank lines dropped), a blank line, and the
# co-author trailer, and commit_title exactly pr.md's title and " (#N)",
# N the call's pullNumber, both compared in their JSON-escaped form.
set -u

TRAILER='Co-Authored-By: Claude <noreply@anthropic.com>'
profile=${1:-}
refuse() { echo "workflow_guard: refused for the ${profile:-unnamed} profile: $1" >&2; exit 2; }

case "$profile" in runner|merger) ;; *) refuse "no such profile" ;; esac

input=$(cat)
# raw KEY: the JSON-escaped string value of KEY, as sent.
raw() { printf '%s' "$input" | sed -n -E "s/.*\"$1\":[[:space:]]*\"(([^\"\\\\]|\\\\.)*)\".*/\\1/p"; }
NAME='[a-z0-9][a-z0-9-]*'

case "$input" in
  *'"tool_name":"mcp__github__merge_pull_request"'*|*'"tool_name": "mcp__github__merge_pull_request"'*)
    [ "$profile" = merger ] || refuse "the merge tool"
    [ "$(raw merge_method)" = squash ] || refuse "a merge other than a squash"
    origin=$(git -C "${CLAUDE_PROJECT_DIR:-.}" remote get-url origin 2>/dev/null)
    origin=${origin%.git}
    [ -n "$origin" ] && [ "$(raw owner)/$(raw repo)" = "$(printf '%s' "$origin" | awk -F/ '{ print $(NF - 1) "/" $NF }')" ] ||
      refuse "a merge in a repository other than origin's"
    sha=$(raw expectedHeadSha)
    printf '%s\n' "$sha" | grep -q -x -E '[0-9a-f]{40}' || refuse "a merge without the head it checked (expectedHeadSha, 40 digits)"
    project=${CLAUDE_PROJECT_DIR:-.}
    listed=$(git -C "$project" worktree list --porcelain 2>/dev/null | sed -n 's/^worktree //p')
    wt=""
    for d in "$project"/tmp/.deliver-*; do
      [ -d "$d" ] && [ ! -L "$d" ] || continue
      printf '%s\n' "$listed" | grep -q -x -F "$(cd "$d" && pwd -P)" || continue
      [ "$(git -C "$d" rev-parse HEAD 2>/dev/null)" = "$sha" ] && wt=$d && break
    done
    [ -n "$wt" ] || refuse "a merge of $sha, the head of no listed workflow worktree"
    name=${wt##*/.deliver-}
    path=$(git -C "$wt" ls-tree -r --name-only "$sha" -- openspec/changes/archive | grep -x -E "openspec/changes/archive/[0-9]{4}-[0-9]{2}-[0-9]{2}-$name/pr\.md")
    [ -n "$path" ] && [ "$(printf '%s\n' "$path" | wc -l)" -eq 1 ] || refuse "a merge with no one archived pr.md for $name at $sha"
    committed() { git -C "$wt" show "$sha:$path"; }
    want=$({ committed | tail -n +3 | awk '{ l[NR] = $0 } END { n = NR; while (n > 0 && l[n] == "") n--; for (i = 1; i <= n; i++) print l[i] }'; printf '\n%s\n' "$TRAILER"; } |
      awk '{ gsub(/\\/, "\\\\"); gsub(/"/, "\\\""); gsub(/\t/, "\\t"); printf "%s%s", (NR > 1 ? "\\n" : ""), $0 }')
    [ "$(raw commit_message)" = "$want" ] || refuse "a squash message other than the archived pr.md's body and the trailer"
    number=$(printf '%s' "$input" | sed -n -E 's/.*"pullNumber":[[:space:]]*([0-9]+).*/\1/p')
    title=$(committed | head -n 1 | awk '{ gsub(/\\/, "\\\\"); gsub(/"/, "\\\""); print }')
    [ -n "$number" ] && [ "$(raw commit_title)" = "$title (#$number)" ] || refuse "a squash title other than the archived pr.md's title and the pull request number"
    exit 0 ;;
esac

cmd_raw=$(raw command)
[ -n "$cmd_raw" ] || refuse "no command in the tool call"
case "$cmd_raw" in *'\n'*|*'\r'*|*'\u'*|*'\t'*) refuse "a command is one line" ;; esac
cmd=$(printf '%s' "$cmd_raw" | sed -e 's/\\"/"/g' -e 's/\\\\/\\/g')

if [ "$profile" = merger ]; then
  printf '%s\n' "$cmd" | grep -q -x -E "sh \.git/workflow/$NAME/tools/workflow\.sh wait [0-9]+|cd tmp/\.deliver-$NAME && sh \.\./\.\./\.git/workflow/$NAME/tools/workflow\.sh message $NAME|git remote get-url origin|git -C tmp/\.deliver-$NAME rev-parse HEAD" && exit 0
  # a plain read: log, status, rev-parse, or show, words of safe characters
  # only, no option that writes or runs a program
  if printf '%s\n' "$cmd" | grep -q -x -E "git( -C tmp/\.deliver-$NAME)? (log|status|rev-parse|show)( [A-Za-z0-9.:/=_^~-]+)*"; then
    case " $cmd" in *" --output"*|*" -O"*|*" --ext-diff"*|*" --textconv"*|*" --open-files-in-pager"*|*" -o"*) ;; *) exit 0 ;; esac
  fi
  refuse "$cmd is not a command of this profile"
fi

# the runner: the workflow's push, then the denylist
rest=$(printf '%s\n' "$cmd" | sed -E "s#git push -q -u origin HEAD:refs/heads/(feature|bugfix|hotfix|release|chore)/$NAME *(;|&&|\$)#\\2#g")
word='(^|[^A-Za-z0-9_.-])'
end='([^A-Za-z0-9_-]|$)'
for t in curl wget ssh scp nc gh; do
  printf '%s\n' "$rest" | grep -q -E "$word$t$end" && refuse "$t reaches the network"
done
opts='( +(-[cC] +[^ ]+|-[A-Za-z]|--[A-Za-z-]+(=[^ ]+)?))*'
for t in push remote config filter-branch update-ref; do
  printf '%s\n' "$rest" | grep -q -E "${word}git$opts +[\"']?$t$end" && refuse "git $t is not a command of this profile"
done
case "$rest" in *--no-verify*|*hooksPath*|*hookspath*) refuse "git hooks are not changed" ;; esac
exit 0

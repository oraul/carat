#!/bin/sh
# The guard of the workflow runner and merger (.claude/agents/runner.md,
# merger.md); the contributor, planner, and reviewer run the contributor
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
#            ../../.git/workflow/NAME/tools/workflow.sh message NAME, alone or
#            redirected to build/workflow/NAME/message, the one file the
#            merge reads; git remote get-url origin;
#            git -C tmp/.deliver-NAME rev-parse HEAD; git log, status,
#            rev-parse, or show with plain words and no writing option; and
#            the merge call below
# The merger's merge call is a Bash call holding only gh api -X PUT
# repos/OWNER/NAME/pulls/NUMBER/merge -f merge_method=squash -f sha=SHA
# -f commit_title='TITLE (#NUMBER)' -F commit_message=@FILE, so one allow rule
# of the settings matches it: a squash merge in origin's repository (the
# owner and the name, its address's last two path segments) whose SHA is the
# head of a worktree tmp/.deliver-NAME that git lists for the project, with
# FILE exactly tmp/.deliver-NAME/build/workflow/NAME/message holding exactly
# what workflow.sh message prints for the archived pr.md in that commit,
# never the working tree's copy (its body after its title and blank line,
# trailing blank lines dropped, a blank line, and the co-author trailer), and
# TITLE exactly pr.md's title, which holds no single quote, and " (#N)", N
# the call's pull request number.
# The merger's reads are gh api -X GET repos/OWNER/NAME/PATH with no other
# word, in origin's repository, PATH one of pulls -f state=open -f
# head=OWNER:TYPE/BRANCH (a branch of origin's owner, the full branch name: a head
# with no type/ is refused, the refusal saying so), pulls/N,
# commits/SHA/check-runs (SHA 40 digits), or actions/jobs/ID/logs.
set -u

TRAILER='Co-Authored-By: Claude <noreply@anthropic.com>'
profile=${1:-}
refuse() { echo "workflow_guard: refused for the ${profile:-unnamed} profile: $1" >&2; exit 2; }

case "$profile" in runner|merger) ;; *) refuse "no such profile" ;; esac

input=$(cat)
# raw KEY: the JSON-escaped string value of KEY, as sent.
raw() { printf '%s' "$input" | sed -n -E "s/.*\"$1\":[[:space:]]*\"(([^\"\\\\]|\\\\.)*)\".*/\\1/p"; }
NAME='[a-z0-9][a-z0-9-]*'

# merge_call: the merger's one gh api merge call; exits 0 or refuses.
MERGE_RE="^gh api -X PUT repos/([^/ ]+)/([^/ ]+)/pulls/([0-9]+)/merge -f merge_method=([^ ]+) -f sha=([^ ]*) -f commit_title='([^']*)' -F commit_message=@([^ ]+)\$"
mpart() { printf '%s\n' "$cmd" | sed -n -E "s|$MERGE_RE|\\$1|p"; }
merge_call() {
  printf '%s\n' "$cmd" | grep -q -E "$MERGE_RE" || refuse "$cmd is not the merge call alone: gh api -X PUT repos/OWNER/NAME/pulls/NUMBER/merge -f merge_method=squash -f sha=SHA -f commit_title='TITLE' -F commit_message=@FILE"
  [ "$(mpart 4)" = squash ] || refuse "a merge other than a squash"
  origin=$(git -C "${CLAUDE_PROJECT_DIR:-.}" remote get-url origin 2>/dev/null)
  origin=${origin%.git}
  [ -n "$origin" ] && [ "$(mpart 1)/$(mpart 2)" = "$(printf '%s' "$origin" | awk -F/ '{ print $(NF - 1) "/" $NF }')" ] ||
    refuse "a merge in a repository other than origin's"
  sha=$(mpart 5)
  printf '%s\n' "$sha" | grep -q -x -E '[0-9a-f]{40}' || refuse "a merge without the head it checked (sha, 40 digits)"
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
  file=tmp/.deliver-$name/build/workflow/$name/message
  [ "$(mpart 7)" = "$file" ] && [ -f "$project/$file" ] && [ ! -L "$project/$file" ] || refuse "a merge reading a message from a file other than $file"
  { committed | tail -n +3 | awk '{ l[NR] = $0 } END { n = NR; while (n > 0 && l[n] == "") n--; for (i = 1; i <= n; i++) print l[i] }'; printf '\n%s\n' "$TRAILER"; } |
    cmp -s - "$project/$file" || refuse "a squash message other than the archived pr.md's body and the trailer"
  number=$(mpart 3)
  title=$(committed | head -n 1)
  [ "$(mpart 6)" = "$title (#$number)" ] || refuse "a squash title other than the archived pr.md's title, without a single quote, and the pull request number"
  exit 0
}

# merger_read: the merger's reads of GitHub, gh api -X GET in origin's
# repository and one of four paths; exits 0 or refuses.
merger_read() {
  origin=$(git -C "${CLAUDE_PROJECT_DIR:-.}" remote get-url origin 2>/dev/null)
  origin=${origin%.git}
  repo=$(printf '%s' "$origin" | awk -F/ '{ print $(NF - 1) "/" $NF }')
  [ -n "$origin" ] || refuse "$cmd with no origin to read"
  rest=${cmd#"gh api -X GET repos/$repo/"}
  [ "$rest" != "$cmd" ] || refuse "$cmd is not a command of this profile: a gh api read of a repository other than origin's"
  owner=${repo%/*}
  printf '%s\n' "$rest" | grep -q -x -E "pulls/[0-9]+|commits/[0-9a-f]{40}/check-runs|actions/jobs/[0-9]+/logs" && exit 0
  case "$rest" in
    "pulls -f state=open -f head=$owner:"*)
      branch_head=${rest#"pulls -f state=open -f head=$owner:"}
      printf '%s\n' "$branch_head" | grep -q -x -E "(feature|bugfix|hotfix|release|chore)/$NAME" && exit 0
      # a head with no type/ prefix finds no pull request: say what it must be
      printf '%s\n' "$branch_head" | grep -q -x -E "$NAME" && refuse "$cmd: the head is the full branch name, type/NAME, its type/ prefix included, not head=$owner:$branch_head" ;;
  esac
  refuse "$cmd is not a command of this profile"
}

cmd_raw=$(raw command)
[ -n "$cmd_raw" ] || refuse "no command in the tool call"
case "$cmd_raw" in *'\n'*|*'\r'*|*'\u'*|*'\t'*) refuse "a command is one line" ;; esac
cmd=$(printf '%s' "$cmd_raw" | sed -e 's/\\"/"/g' -e 's/\\\\/\\/g')

if [ "$profile" = merger ]; then
  printf '%s\n' "$cmd" | grep -q -x -E "sh \.git/workflow/$NAME/tools/workflow\.sh wait [0-9]+|cd tmp/\.deliver-$NAME && sh \.\./\.\./\.git/workflow/$NAME/tools/workflow\.sh message $NAME|git remote get-url origin|git -C tmp/\.deliver-$NAME rev-parse HEAD" && exit 0
  # the message written to the one file the merge reads: all four names agree
  names=$(printf '%s\n' "$cmd" | sed -n -E "s#^cd tmp/\.deliver-($NAME) && sh \.\./\.\./\.git/workflow/($NAME)/tools/workflow\.sh message ($NAME) > build/workflow/($NAME)/message\$#\1 \2 \3 \4#p")
  case "$names" in ?*) [ "$(printf '%s\n' $names | sort -u | wc -l)" -eq 1 ] && exit 0 ;; esac
  case "$cmd" in "gh api -X PUT "*) merge_call ;; "gh api -X GET "*) merger_read ;; esac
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
# the gh api merge call is the merger's alone, whatever surrounds it
printf '%s\n' "$rest" | grep -q -E "(^|[^A-Za-z0-9_.-])gh +api .*pulls/[0-9]+/merge" && refuse "the gh api merge call is the merger's alone"
for t in curl wget ssh scp nc gh; do
  printf '%s\n' "$rest" | grep -q -E "$word$t$end" && refuse "$t reaches the network"
done
opts='( +(-[cC] +[^ ]+|-[A-Za-z]|--[A-Za-z-]+(=[^ ]+)?))*'
for t in push remote config filter-branch update-ref; do
  printf '%s\n' "$rest" | grep -q -E "${word}git$opts +[\"']?$t$end" && refuse "git $t is not a command of this profile"
done
case "$rest" in *--no-verify*|*hooksPath*|*hookspath*) refuse "git hooks are not changed" ;; esac
exit 0

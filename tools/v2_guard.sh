#!/bin/sh
# The guard of the workflow v2 agents (.claude/agents/v2-*.md). Each
# agent's PreToolUse hook fetches this file from origin's main the way the
# v1 agents' hook fetches tools/agent_guard.sh, so a branch cannot change
# it, and runs it with the agent's profile and the tool call's JSON on
# stdin. It exits 0 to allow and 2, with the reason on stderr, to refuse.
#
# Usage: sh tools/v2_guard.sh PROFILE < HOOK-JSON
#
# Every profile refuses a command of several lines, a network tool (curl,
# wget, ssh, scp, nc, gh), and git push, remote, config, filter-branch,
# update-ref, --no-verify, and core.hooksPath, but for these forms:
#   runner       git push -q -u origin HEAD:refs/heads/TYPE/NAME, the
#                workflow's push; the runner runs what the workflow built
#   merger       sh tools/v2.sh wait SECONDS; cd tmp/.v2-NAME && sh
#                ../../tools/v2.sh message NAME; git remote get-url origin;
#                and the reviewer's reads
#   reviewer     reads only: each command of a list or pipeline is git
#                (log diff show status rev-parse ls-files ls-tree blame
#                merge-base cat-file grep shortlog describe, after -C DIR),
#                cat head tail wc ls grep diff sort uniq cut tr nl find sed
#                awk echo printf pwd test true cd basename dirname; no
#                redirect but to /dev/null, no substitution, no sed -i, no
#                find -exec, -ok, or -delete
#   contributor  everything else (the contributor and the planner edit and
#                commit in their worktree; the workflow pushes)
set -u

profile=${1:-}
refuse() { echo "v2_guard: refused for the ${profile:-unnamed} profile: $1" >&2; exit 2; }

case "$profile" in reviewer|runner|merger|contributor) ;; *) refuse "no such profile" ;; esac

input=$(cat)
raw=$(printf '%s' "$input" | sed -n -E 's/.*"command":[[:space:]]*"(([^"\\]|\\.)*)".*/\1/p')
[ -n "$raw" ] || refuse "no command in the tool call"
case "$raw" in *'\n'*|*'\r'*|*'\u'*|*'\t'*) refuse "a command is one line" ;; esac
cmd=$(printf '%s' "$raw" | sed -e 's/\\"/"/g' -e 's/\\\\/\\/g')

NAME='[a-z0-9][a-z0-9-]*'
PUSH="git push -q -u origin HEAD:refs/heads/(feature|bugfix|hotfix|release|chore)/$NAME"

# exact forms of the merger, allowed before the denylist
if [ "$profile" = merger ]; then
  printf '%s\n' "$cmd" | grep -q -x -E "sh tools/v2\.sh wait [0-9]+|cd tmp/\.v2-$NAME && sh \.\./\.\./tools/v2\.sh message $NAME|git remote get-url origin" && exit 0
fi

rest=$cmd
if [ "$profile" = runner ]; then
  rest=$(printf '%s\n' "$cmd" | sed -E "s#$PUSH([;& ]|\$)#\\1#g")
fi
word='(^|[^A-Za-z0-9_./-])'
end='([^A-Za-z0-9_-]|$)'
for t in curl wget ssh scp nc gh; do
  printf '%s\n' "$rest" | grep -q -E "$word$t$end" && refuse "$t reaches the network"
done
for t in push remote config filter-branch update-ref; do
  printf '%s\n' "$rest" | grep -q -E "${word}git( -C [^ ]+)? $t$end" && refuse "git $t is not a command of this profile"
done
case "$rest" in *--no-verify*|*hooksPath*|*hookspath*) refuse "git hooks are not changed" ;; esac

[ "$profile" = reviewer ] || [ "$profile" = merger ] || exit 0

# reads only
case "$cmd" in *'$('*|*'`'*|*'<('*) refuse "a substitution is not a read" ;; esac
plain=$(printf '%s\n' "$cmd" | sed -E 's#2>&1##g; s#[0-9]?>[ ]*/dev/null##g')
case "$plain" in *'>'*) refuse "a redirect writes a file" ;; esac
printf '%s\n' "$cmd" | sed -E 's/&&|\|\||;|\|/\n/g' | while IFS= read -r part; do
  set -f
  # shellcheck disable=SC2086
  set -- $part
  set +f
  [ $# -gt 0 ] || continue
  case "$1" in
    git)
      shift
      [ "${1:-}" = -C ] && shift 2
      case "${1:-}" in
        log|diff|show|status|rev-parse|ls-files|ls-tree|blame|merge-base|cat-file|grep|shortlog|describe) ;;
        *) refuse "git ${1:-} is not a read" ;;
      esac ;;
    sed) case " $* " in *" -i"*|*" --in-place"*) refuse "sed -i edits a file" ;; esac ;;
    find) case " $* " in *" -exec"*|*" -execdir"*|*" -ok"*|*" -delete"*) refuse "find -exec runs or deletes" ;; esac ;;
    cat|head|tail|wc|ls|grep|diff|sort|uniq|cut|tr|nl|awk|echo|printf|pwd|test|true|cd|basename|dirname) ;;
    *) refuse "$1 is not a read" ;;
  esac
done || exit 2
exit 0

#!/bin/sh
# Tests the commit subject guard of the commit-subject-guard change: the
# contributor profile of tools/agent_guard.sh refuses a git commit whose
# subject is over 72 characters, and the lines of the agent file and the
# documents that say so. tools/tools_test.sh runs every group as a case.
# Usage: sh tools/commit_subject_guard_test.sh [GROUP...]   with no group, every group runs;
# groups: subject-m
# Run from anywhere; paths come from this file's place.
set -u
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)
fail=0
proj=$(mktemp -d "${TMPDIR:-/tmp}/carat-commit-subject.XXXXXX")
trap 'rm -rf "$proj"' EXIT
git init -q "$proj" > /dev/null 2>&1

# check NAME WANT PATTERN COMMAND...: COMMAND exits with WANT and its
# output matches the extended regular expression PATTERN.
check() {
  name=$1 want=$2 pattern=$3
  shift 3
  out=$("$@" 2>&1)
  got=$?
  if [ "$got" = "$want" ] && printf '%s\n' "$out" | grep -q -E -- "$pattern"; then
    [ "${TOOLS_TEST_VERBOSE:-}" = 1 ] && echo "ok   $name"
  else
    echo "FAIL $name (exit $got, wanted $want and /$pattern/)"
    printf '%s\n' "$out" | sed 's/^/  | /'
    fail=1
  fi
}

# subj N: a commit subject of exactly N characters.
subj() {
  awk -v n="$1" 'BEGIN { s = "feat(guard): "; while (length(s) < n) s = s "y"; print s }'
}

# bash_call COMMAND: the contributor profile's answer to a Bash call of
# COMMAND, given already escaped for JSON, in the project $proj.
bash_call() {
  printf '{"session_id":"s","hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"%s","description":"d"}}' "$1" |
    CLAUDE_PROJECT_DIR=$proj sh "$here/agent_guard.sh" contributor
}

group_subject_m() {
  s72=$(subj 72)
  s73=$(subj 73)
  s80=$(subj 80)
  tail_73="a commit subject of 73 characters, over the limit of 72: shorten it and commit again"
  check "guard: contributor commits a 72-character subject" 0 '^$' bash_call "git commit -q -m \\\"$s72\\\""
  check "guard: contributor refuses a 73-character subject" 2 "$tail_73" bash_call "git commit -q -m \\\"$s73\\\""
  check "guard: contributor names the length and the limit of an 80-character subject" 2 'a commit subject of 80 characters, over the limit of 72' bash_call "git commit -q -m \\\"$s80\\\""
  check "guard: contributor judges a single-quoted subject too" 2 'a commit subject of 73 characters' bash_call "git commit -q -m '$s73'"
  check "guard: contributor judges the first -m only, a long second -m passing" 0 '^$' \
    bash_call "git commit -q -m \\\"$s72\\\" -m \\\"$s80\\\""
  check "guard: contributor passes a short first -m with a long trailer" 0 '^$' \
    bash_call "git commit -q -m \\\"feat: x\\\" -m \\\"Co-Authored-By: Claude <noreply@anthropic.com> $s80\\\""
  check "guard: contributor refuses a long first -m before a short second" 2 "$tail_73" \
    bash_call "git commit -q -m \\\"$s73\\\" -m \\\"feat: x\\\""
  check "guard: contributor judges the subject of a -m with a body, not the body" 0 '^$' \
    bash_call "git commit -q -m \\\"$s72\\n\\n$s80\\\""
  check "guard: contributor refuses a long subject above a body" 2 "$tail_73" \
    bash_call "git commit -q -m \\\"$s73\\n\\nbody\\\""
  check "guard: contributor judges -m with its value attached" 2 "$tail_73" bash_call "git commit -q -m\\\"$s73\\\""
  check "guard: contributor passes -m with its value attached at 72" 0 '^$' bash_call "git commit -q -m\\\"$s72\\\""
  check "guard: contributor judges --message=VALUE" 2 "$tail_73" bash_call "git commit -q --message=\\\"$s73\\\""
  check "guard: contributor passes --message=VALUE at 72" 0 '^$' bash_call "git commit -q --message=\\\"$s72\\\""
  check "guard: contributor judges --message VALUE" 2 "$tail_73" bash_call "git commit -q --message \\\"$s73\\\""
  check "guard: contributor passes --message VALUE at 72" 0 '^$' bash_call "git commit -q --message \\\"$s72\\\""
  check "guard: contributor judges -m in a cluster of short options" 2 "$tail_73" bash_call "git commit -qm \\\"$s73\\\""
  check "guard: contributor judges -am" 2 "$tail_73" bash_call "git commit -am \\\"$s73\\\""
  check "guard: contributor passes -am at 72" 0 '^$' bash_call "git commit -am \\\"$s72\\\""
  check "guard: contributor refuses an amend with a 73-character subject" 2 "$tail_73" bash_call "git commit --amend -m \\\"$s73\\\""
  check "guard: contributor passes an amend with a 72-character subject" 0 '^$' bash_call "git commit --amend -m \\\"$s72\\\""
  check "guard: contributor passes an amend that keeps its message" 0 '^$' bash_call "git commit -q --amend --no-edit"
  check "guard: contributor judges a commit after the global options" 2 "$tail_73" \
    bash_call "git -c user.name=Claude -c user.email=noreply@anthropic.com commit -q -m \\\"$s73\\\""
  check "guard: contributor judges a commit later in a chain" 2 "$tail_73" bash_call "git add -A && git commit -q -m \\\"$s73\\\""
  check "guard: contributor takes a value that looks like an option as a message" 0 '^$' bash_call 'git commit -q -m \"-m\"'
  check "guard: contributor judges only the words before --" 0 '^$' bash_call "git commit -q -m \\\"feat: x\\\" -- \\\"$s80\\\""
  check "guard: contributor still refuses a here-document message" 2 'a here-document' \
    bash_call "git commit -q -F - <<EOF\\n$s80\\nEOF"
  check "guard: contributor still refuses a here-string message" 2 'a here-document or a here-string' \
    bash_call "git commit -q -F - <<< \\\"$s80\\\""
  check "guard: contributor does not judge a merge message" 0 '^$' bash_call "git merge --no-edit -m \\\"$s80\\\" origin/main"
}

groups=${*:-subject-m}
for g in $groups; do
  case $g in
    subject-m) group_subject_m ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   commit subject guard: $groups"; fi
exit "$fail"

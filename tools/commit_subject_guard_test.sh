#!/bin/sh
# Tests the commit subject guard of the commit-subject-guard change: the
# contributor profile of tools/agent_guard.sh refuses a git commit whose
# subject is over 72 characters, and the lines of the agent file and the
# documents that say so. tools/tools_test.sh runs every group as a case.
# Usage: sh tools/commit_subject_guard_test.sh [GROUP...]   with no group, every group runs;
# groups: subject-m, subject-file, subject-docs, review-cd, review-semicolon, review-leading-break, review-paragraph, review-header-width, review-design-subject, review-stale-file, review-git-write, review-script-write, review-tools-case, review-comment-width, review-blank-m, review-worktree-write, review-design-missing-file, review-ci-config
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

group_subject_file() {
  s72=$(subj 72)
  s73=$(subj 73)
  s80=$(subj 80)
  tail_73="a commit subject of 73 characters, over the limit of 72: shorten it and commit again"
  git -C "$proj" -c user.name=Claude -c user.email=noreply@anthropic.com commit -q --allow-empty -m base > /dev/null 2>&1
  git -C "$proj" worktree add -q --detach tmp/.wt > /dev/null 2>&1
  mkdir -p "$proj/tmp"
  printf '%s\n\n%s\n' "$s72" "$s80" > "$proj/tmp/ok72.txt"
  printf '%s\n\nbody\n' "$s73" > "$proj/tmp/long73.txt"
  printf '\n\n%s\n\nbody\n' "$s73" > "$proj/tmp/blank-first.txt"
  printf '%s\n' "$s73" > "$proj/tmp/.wt/wt73.txt"
  printf '%s\n' "$s72" > "$proj/tmp/.wt/wt72.txt"
  printf '%s\n' "$s73" > "$proj/same.txt"
  printf '%s\n' "$s72" > "$proj/tmp/.wt/same.txt"
  check "guard: contributor passes -F of a file whose first line is 72 characters" 0 '^$' bash_call "git commit -q -F tmp/ok72.txt"
  check "guard: contributor refuses -F of a file whose first line is 73 characters" 2 "$tail_73" bash_call "git commit -q -F tmp/long73.txt"
  check "guard: contributor judges -FFILE" 2 "$tail_73" bash_call "git commit -q -Ftmp/long73.txt"
  check "guard: contributor passes -FFILE at 72" 0 '^$' bash_call "git commit -q -Ftmp/ok72.txt"
  check "guard: contributor judges --file=FILE" 2 "$tail_73" bash_call "git commit -q --file=tmp/long73.txt"
  check "guard: contributor passes --file=FILE at 72" 0 '^$' bash_call "git commit -q --file=tmp/ok72.txt"
  check "guard: contributor judges --file FILE" 2 "$tail_73" bash_call "git commit -q --file tmp/long73.txt"
  check "guard: contributor passes --file FILE at 72" 0 '^$' bash_call "git commit -q --file tmp/ok72.txt"
  check "guard: contributor judges -F in a cluster of short options" 2 "$tail_73" bash_call "git commit -qF tmp/long73.txt"
  check "guard: contributor judges an amend from a file" 2 "$tail_73" bash_call "git commit --amend -F tmp/long73.txt"
  check "guard: contributor skips the blank lines before the subject" 2 "$tail_73" bash_call "git commit -q -F tmp/blank-first.txt"
  check "guard: contributor judges the file given by an absolute path" 2 "$tail_73" bash_call "git commit -q -F $proj/tmp/long73.txt"
  check "guard: contributor judges the first message option, a short -m before a long file" 0 '^$' \
    bash_call "git commit -q -m \\\"feat: x\\\" -F tmp/long73.txt"
  check "guard: contributor judges the first message option, a long file before a short -m" 2 "$tail_73" \
    bash_call "git commit -q -F tmp/long73.txt -m \\\"feat: x\\\""
  check "guard: contributor reads the file against the -C worktree" 2 "$tail_73" bash_call "git -C tmp/.wt commit -q -F wt73.txt"
  check "guard: contributor passes a 72-character file of the -C worktree" 0 '^$' bash_call "git -C tmp/.wt commit -q -F wt72.txt"
  check "guard: contributor reads a file in the worktree, not the project's of the same name" 0 '^$' bash_call "git -C tmp/.wt commit -q -F same.txt"
  check "guard: contributor reads a file in the project, not the worktree's of the same name" 2 "$tail_73" bash_call "git commit -q -F same.txt"
  check "guard: contributor passes a file that does not exist yet" 0 '^$' bash_call "git commit -q -F tmp/missing.txt"
  check "guard: contributor passes a message from standard input" 0 '^$' bash_call "git commit -q -F -"
}

group_review_cd() {
  s72=$(subj 72)
  s73=$(subj 73)
  cd_tail="git commit -F with a relative path after a cd"
  tail_73="a commit subject of 73 characters, over the limit of 72: shorten it and commit again"
  git -C "$proj" -c user.name=Claude -c user.email=noreply@anthropic.com commit -q --allow-empty -m base > /dev/null 2>&1
  git -C "$proj" worktree add -q --detach tmp/.wt > /dev/null 2>&1
  printf '%s\n' "$s73" > "$proj/tmp/.wt/wt73.txt"
  printf '%s\n' "$s72" > "$proj/tmp/.wt/wt72.txt"
  check "review-cd: contributor refuses a relative -F file after a cd of the line" 2 "$cd_tail" \
    bash_call "cd tmp/.wt && git commit -q -F wt73.txt"
  check "review-cd: contributor refuses a relative -F file after a cd, short or long" 2 "$cd_tail" \
    bash_call "cd tmp/.wt && git commit -q -F wt72.txt"
  check "review-cd: contributor refuses it after a cd ended by a semicolon" 2 "$cd_tail" \
    bash_call "cd tmp/.wt; git commit -q -F wt73.txt"
  check "review-cd: contributor refuses --file=FILE after a cd" 2 "$cd_tail" \
    bash_call "cd tmp/.wt && git commit -q --file=wt73.txt"
  check "review-cd: contributor refuses a relative -F file after a cd, with -C too" 2 "$cd_tail" \
    bash_call "cd tmp/.wt && git -C . commit -q -F wt73.txt"
  check "review-cd: contributor judges an absolute -F file after a cd" 2 "$tail_73" \
    bash_call "cd tmp/.wt && git commit -q -F $proj/tmp/.wt/wt73.txt"
  check "review-cd: contributor passes a short absolute -F file after a cd" 0 '^$' \
    bash_call "cd tmp/.wt && git commit -q -F $proj/tmp/.wt/wt72.txt"
  check "review-cd: contributor passes a -m message after a cd" 0 '^$' \
    bash_call "cd tmp/.wt && git commit -q -m \\\"$s72\\\""
  check "review-cd: contributor still judges a -m message after a cd" 2 "$tail_73" \
    bash_call "cd tmp/.wt && git commit -q -m \\\"$s73\\\""
  check "review-cd: contributor passes a relative -F file with no cd" 0 '^$' \
    bash_call "git -C tmp/.wt commit -q -F wt72.txt"
}

# semi N: a commit subject of exactly N characters holding a ";".
semi() {
  awk -v n="$1" 'BEGIN { s = "feat(guard): x; "; while (length(s) < n) s = s "y"; print s }'
}

group_review_semicolon() {
  s72=$(subj 72)
  s73=$(subj 73)
  m72=$(semi 72)
  m73=$(semi 73)
  m80=$(semi 80)
  check "review-semicolon: contributor refuses a subject of 80 characters holding a semicolon" 2 \
    'a commit subject of 80 characters, over the limit of 72' bash_call "git commit -q -m \\\"$m80\\\""
  check "review-semicolon: contributor refuses a subject of 73 characters holding a semicolon" 2 \
    'a commit subject of 73 characters' bash_call "git commit -q -m \\\"$m73\\\""
  check "review-semicolon: contributor passes a subject of 72 characters holding a semicolon" 0 '^$' \
    bash_call "git commit -q -m \\\"$m72\\\""
  check "review-semicolon: contributor refuses a long part before the semicolon" 2 'a commit subject of 7[0-9] characters' \
    bash_call "git commit -q -m \\\"$s73; more\\\""
  check "review-semicolon: contributor judges a single-quoted subject holding a semicolon whole" 2 'a commit subject of 80 characters' \
    bash_call "git commit -q -m '$m80'"
  check "review-semicolon: contributor still ends the subject at a blank line, after a body line" 0 '^$' \
    bash_call "git commit -q -m \\\"$s72\\n\\nbody; $m80\\\""
  check "review-semicolon: contributor still ends the subject at a blank line" 0 '^$' \
    bash_call "git commit -q -m \\\"$s72\\n\\n$m80\\\""
  check "review-semicolon: contributor refuses a long subject before a line break" 2 'a commit subject of 73 characters' \
    bash_call "git commit -q -m \\\"$s73\\n\\nbody; x\\\""
}

group_review_leading_break() {
  s72=$(subj 72)
  s73=$(subj 73)
  tail_73="a commit subject of 73 characters, over the limit of 72: shorten it and commit again"
  check "review-leading-break: contributor refuses a long subject after a line break" 2 "$tail_73" \
    bash_call "git commit -q -m \\\"\\n$s73\\\""
  check "review-leading-break: contributor refuses a long subject after several line breaks" 2 "$tail_73" \
    bash_call "git commit -q -m \\\"\\n\\n\\n$s73\\\""
  check "review-leading-break: contributor refuses a long subject after blank lines of spaces and tabs" 2 "$tail_73" \
    bash_call "git commit -q -m \\\"  \\n\\t\\n$s73\\\""
  check "review-leading-break: contributor refuses a long subject after a line break, with a body" 2 "$tail_73" \
    bash_call "git commit -q -m \\\"\\n$s73\\n\\nbody\\\""
  check "review-leading-break: contributor refuses it in a single-quoted message" 2 "$tail_73" \
    bash_call "git commit -q -m '\\n$s73'"
  check "review-leading-break: contributor passes a subject of 72 after a line break" 0 '^$' \
    bash_call "git commit -q -m \\\"\\n$s72\\\""
  check "review-leading-break: contributor still ends the subject at its line break" 0 '^$' \
    bash_call "git commit -q -m \\\"\\n$s72\\n\\nbody $s73\\\""
  check "review-leading-break: contributor passes an empty message" 0 '^$' \
    bash_call "git commit -q -m \\\"\\n\\\""
}

# line N: a line of exactly N characters.
line() {
  awk -v n="$1" 'BEGIN { s = ""; while (length(s) < n) s = s "y"; print s }'
}

group_review_paragraph() {
  l40=$(line 40)
  l36=$(line 36)
  l35=$(line 35)
  tail_81="a commit subject of 81 characters, over the limit of 72: shorten it and commit again"
  tail_73="a commit subject of 73 characters, over the limit of 72: shorten it and commit again"
  printf '%s\n%s\n' "$l40" "$l40" > "$proj/two81.txt"
  printf '%s\n%s\n' "$l36" "$l35" > "$proj/two72.txt"
  printf '%s\n%s\n' "$l36" "$(line 36)" > "$proj/two73.txt"
  printf '%s\n\n%s\n' "$l40" "$l40" > "$proj/blank81.txt"
  printf '%s\n   \t\n%s\n%s\n' "$l36" "$l40" "$l40" > "$proj/spaceblank.txt"
  printf '\n\n%s\n%s\n' "$l40" "$l40" > "$proj/lead81.txt"
  printf '%s  \n%s\n' "$l36" "$l35" > "$proj/trail72.txt"
  check "review-paragraph: contributor refuses two lines of 40 with no blank line between them" 2 "$tail_81" \
    bash_call "git commit -q -m \\\"$l40\\n$l40\\\""
  check "review-paragraph: contributor refuses them in a single-quoted message" 2 "$tail_81" \
    bash_call "git commit -q -m '$l40\\n$l40'"
  check "review-paragraph: contributor passes lines of 36 and 35, joined 72" 0 '^$' \
    bash_call "git commit -q -m \\\"$l36\\n$l35\\\""
  check "review-paragraph: contributor refuses lines of 36 and 36, joined 73" 2 "$tail_73" \
    bash_call "git commit -q -m \\\"$l36\\n$(line 36)\\\""
  check "review-paragraph: contributor joins three lines" 2 'a commit subject of 110 characters' \
    bash_call "git commit -q -m \\\"$l36\\n$l36\\n$l36\\\""
  check "review-paragraph: contributor ends the subject at a blank line" 0 '^$' \
    bash_call "git commit -q -m \\\"$l40\\n\\n$l40\\n$l40\\\""
  check "review-paragraph: contributor ends the subject at a blank line of spaces and tabs" 0 '^$' \
    bash_call "git commit -q -m \\\"$l36\\n  \\t\\n$l40\\n$l40\\\""
  check "review-paragraph: contributor drops the trailing spaces of a line, as git does" 0 '^$' \
    bash_call "git commit -q -m \\\"$l36  \\n$l35\\\""
  check "review-paragraph: contributor counts the leading spaces of a line" 2 "$tail_73" \
    bash_call "git commit -q -m \\\"$l36\\n $l35\\\""
  check "review-paragraph: contributor joins the lines after the leading line breaks" 2 "$tail_81" \
    bash_call "git commit -q -m \\\"\\n\\n$l40\\n$l40\\\""
  check "review-paragraph: contributor refuses two long lines above a body" 2 "$tail_81" \
    bash_call "git commit -q -m \\\"$l40\\n$l40\\n\\nbody\\\""
  check "review-paragraph: contributor refuses two lines of 40 in a -F file" 2 "$tail_81" \
    bash_call "git commit -q -F two81.txt"
  check "review-paragraph: contributor passes lines of 36 and 35 in a -F file" 0 '^$' \
    bash_call "git commit -q -F two72.txt"
  check "review-paragraph: contributor refuses lines of 36 and 36 in a -F file" 2 "$tail_73" \
    bash_call "git commit -q -F two73.txt"
  check "review-paragraph: contributor ends the file subject at a blank line" 0 '^$' \
    bash_call "git commit -q -F blank81.txt"
  check "review-paragraph: contributor ends the file subject at a line of spaces and tabs" 0 '^$' \
    bash_call "git commit -q -F spaceblank.txt"
  check "review-paragraph: contributor joins the lines of a file after its leading blank lines" 2 "$tail_81" \
    bash_call "git commit -q -F lead81.txt"
  check "review-paragraph: contributor drops the trailing spaces of a file line" 0 '^$' \
    bash_call "git commit -q -F trail72.txt"
}

# has FILE TEXT: FILE holds TEXT, as a fixed string.
has() {
  grep -q -F -e "$2" "$1" && echo yes
}

group_subject_docs() {
  head -n 80 "$here/agent_guard.sh" > "$proj/header.txt"
  check "subject-docs: the header of the guard names the limit of a commit subject" 0 '^yes$' \
    has "$proj/header.txt" "a commit whose subject is over 72 characters"
  check "subject-docs: the header names the first paragraph of the first -m message or -F file" 0 '^yes$' \
    has "$proj/header.txt" "the first paragraph of the first -m message or of the first -F file"
  check "subject-docs: contributor.md keeps its limit of 72 characters" 0 '^yes$' \
    has "$root/.claude/agents/contributor.md" "Keep each commit subject at most 72 characters"
  check "subject-docs: contributor.md says to count the subject before committing" 0 '^yes$' \
    has "$root/.claude/agents/contributor.md" "count the subject before you commit"
  check "subject-docs: contributor.md says the guard refuses a longer one" 0 '^yes$' \
    has "$root/.claude/agents/contributor.md" "the guard refuses a longer one"
  check "subject-docs: workflow.md names the guard's check of a commit subject" 0 '^yes$' \
    has "$root/docs/workflow.md" "the guard refuses a git commit whose subject is over 72 characters when it runs"
}

# wide_header_lines: the lines of the header comment of the guard over 76
# characters, counted from the top of the file to its first line that is
# not a comment.
wide_header_lines() {
  awk '!/^#/ { exit } length > 76 { n++ } END { print n + 0 }' "$here/agent_guard.sh"
}

group_review_header_width() {
  check "review-header-width: no header line of the guard is over 76 characters" 0 '^0$' \
    wide_header_lines
}

# design_subject_section: the section of design.md on the subject check,
# from its heading to the next one, in the change or in its archive.
design_subject_section() {
  design="$root/openspec/changes/commit-subject-guard/design.md"
  [ -f "$design" ] || design=$(ls "$root"/openspec/changes/archive/????-??-??-commit-subject-guard/design.md 2> /dev/null | tail -1)
  awk '/^## /{ on = ($0 ~ /^## The subject check/) } on' "$design"
}

# design_subject_has TEXT: the section holds TEXT, as a fixed string.
design_subject_has() {
  design_subject_section | grep -q -F -e "$1" && echo yes
}

# design_subject_lacks TEXT: the section does not hold TEXT.
design_subject_lacks() {
  if design_subject_section | grep -q -F -e "$1"; then echo no; else echo yes; fi
}

group_review_design_subject() {
  check "review-design-subject: the section gives the first-paragraph rule for -m" 0 '^yes$' \
    design_subject_has "first paragraph"
  check "review-design-subject: the section no longer cuts a -m value at its first line break" 0 '^yes$' \
    design_subject_lacks "text up to the first line break"
  check "review-design-subject: the section no longer takes a file's first non-blank line" 0 '^yes$' \
    design_subject_lacks "first line that is not blank"
}

group_review_stale_file() {
  s40=$(subj 40)
  s72=$(subj 72)
  s73=$(subj 73)
  s80=$(subj 80)
  tail_80="a commit subject of 80 characters, over the limit of 72: shorten it and commit again"
  stale_tail="git commit -F with a file written earlier on the line"
  tail_73="a commit subject of 73 characters, over the limit of 72: shorten it and commit again"
  mkdir -p "$proj/tmp"
  printf '%s\n' "$s40" > "$proj/tmp/message.txt"
  printf '%s\n' "$s80" > "$proj/tmp/old-long.txt"
  printf '%s\n' "$s72" > "$proj/tmp/src72.txt"
  check "review-stale-file: contributor refuses a -F file a redirect rewrites, stale short" 2 "$stale_tail" \
    bash_call "printf '%s\\n' \\\"$s80\\\" > tmp/message.txt && git commit -q -F tmp/message.txt"
  check "review-stale-file: contributor refuses a -F file a redirect rewrites, stale long" 2 "$stale_tail" \
    bash_call "printf '%s\\n' \\\"$s40\\\" > tmp/old-long.txt && git commit -q -F tmp/old-long.txt"
  check "review-stale-file: contributor refuses a -F file a redirect writes after a semicolon" 2 "$stale_tail" \
    bash_call "echo x > tmp/message.txt; git commit -q -F tmp/message.txt"
  check "review-stale-file: contributor refuses a -F file an append writes" 2 "$stale_tail" \
    bash_call "echo x >> tmp/message.txt && git commit -q -F tmp/message.txt"
  check "review-stale-file: contributor refuses a -F file cp writes" 2 "$stale_tail" \
    bash_call "cp tmp/src72.txt tmp/message.txt && git commit -q -F tmp/message.txt"
  check "review-stale-file: contributor refuses a -F file mv writes" 2 "$stale_tail" \
    bash_call "mv tmp/src72.txt tmp/message.txt && git commit -q -F tmp/message.txt"
  check "review-stale-file: contributor refuses a -F file touch writes" 2 "$stale_tail" \
    bash_call "touch tmp/message.txt && git commit -q -F tmp/message.txt"
  check "review-stale-file: contributor refuses a -F file rm removes" 2 "$stale_tail" \
    bash_call "rm tmp/message.txt && git commit -q -F tmp/message.txt"
  check "review-stale-file: contributor refuses -FFILE after a write" 2 "$stale_tail" \
    bash_call "echo x > tmp/message.txt && git commit -q -Ftmp/message.txt"
  check "review-stale-file: contributor refuses --file=FILE after a write" 2 "$stale_tail" \
    bash_call "echo x > tmp/message.txt && git commit -q --file=tmp/message.txt"
  check "review-stale-file: contributor refuses an absolute -F file after a write" 2 "$stale_tail" \
    bash_call "echo x > tmp/message.txt && git commit -q -F $proj/tmp/message.txt"
  check "review-stale-file: contributor passes a redirect of the commit itself" 0 '^$' \
    bash_call "git commit -q -F tmp/message.txt > tmp/out.txt"
  check "review-stale-file: contributor passes a redirect to /dev/null before -F" 0 '^$' \
    bash_call "echo x > /dev/null && git commit -q -F tmp/message.txt"
  check "review-stale-file: contributor still judges the subject after a redirect to /dev/null" 2 "$tail_80" \
    bash_call "echo x > /dev/null && git commit -q -F tmp/old-long.txt"
  check "review-stale-file: contributor passes -F - after a write" 0 '^$' \
    bash_call "echo x > tmp/message.txt && git commit -q -F -"
  check "review-stale-file: contributor judges a -m message after a write, 72" 0 '^$' \
    bash_call "echo x > tmp/message.txt && git commit -q -m \\\"$s72\\\""
  check "review-stale-file: contributor judges a -m message after a write, 73" 2 "$tail_73" \
    bash_call "echo x > tmp/message.txt && git commit -q -m \\\"$s73\\\""
  check "review-stale-file: contributor passes a write after the commit" 0 '^$' \
    bash_call "git commit -q -F tmp/message.txt && echo x > tmp/out.txt"
  check "review-stale-file: contributor passes a mkdir before -F" 0 '^$' \
    bash_call "mkdir tmp/sub && git commit -q -F tmp/message.txt"
}

group_review_git_write() {
  s72=$(subj 72)
  stale_tail="git commit -F with a file written earlier on the line"
  mkdir -p "$proj/tmp"
  printf '%s\n' "$s72" > "$proj/tmp/src72.txt"
  printf '%s\n' "$s72" > "$proj/tmp/message.txt"
  check "review-git-write: contributor refuses a -F file git mv creates" 2 "$stale_tail" \
    bash_call "git mv tmp/src72.txt tmp/renamed.txt && git commit -q -F tmp/renamed.txt"
  check "review-git-write: contributor refuses a -F file git rm removes" 2 "$stale_tail" \
    bash_call "git rm -q tmp/message.txt && git commit -q -F tmp/message.txt"
  check "review-git-write: contributor refuses a -F file git restore rewrites" 2 "$stale_tail" \
    bash_call "git restore tmp/message.txt && git commit -q -F tmp/message.txt"
  check "review-git-write: contributor refuses a -F file git -C mv creates" 2 "$stale_tail" \
    bash_call "git -C $proj mv tmp/src72.txt tmp/renamed.txt && git commit -q -F tmp/renamed.txt"
  check "review-git-write: contributor refuses --file=FILE after git mv" 2 "$stale_tail" \
    bash_call "git mv tmp/src72.txt tmp/renamed.txt && git commit -q --file=tmp/renamed.txt"
  check "review-git-write: contributor passes git add before -F FILE" 0 '^$' \
    bash_call "git add tmp/message.txt && git commit -q -F tmp/message.txt"
  check "review-git-write: contributor passes git mv before a -m message" 0 '^$' \
    bash_call "git mv tmp/src72.txt tmp/renamed.txt && git commit -q -m \\\"feat: x\\\""
  check "review-git-write: contributor passes git mv after the commit" 0 '^$' \
    bash_call "git commit -q -F tmp/message.txt && git mv tmp/src72.txt tmp/renamed.txt"
}

group_review_script_write() {
  s72=$(subj 72)
  stale_tail="git commit -F with a file written earlier on the line"
  pkg=@fission-ai/openspec@2.1.1
  mkdir -p "$proj/tmp"
  printf '%s\n' "$s72" > "$proj/tmp/message.txt"
  check "review-script-write: contributor refuses a -F file make writes" 2 "$stale_tail" \
    bash_call "make -s test && git commit -q -F tmp/message.txt"
  check "review-script-write: contributor refuses a -F file make writes after a semicolon" 2 "$stale_tail" \
    bash_call "make -s -k build; git commit -q -F tmp/message.txt"
  check "review-script-write: contributor refuses a -F file sh tools/gates.sh writes" 2 "$stale_tail" \
    bash_call "sh tools/gates.sh static && git commit -q -F tmp/message.txt"
  check "review-script-write: contributor refuses a -F file openspec writes" 2 "$stale_tail" \
    bash_call "openspec validate x && git commit -q -F tmp/message.txt"
  check "review-script-write: contributor refuses a -F file npx openspec writes" 2 "$stale_tail" \
    bash_call "npx $pkg archive x && git commit -q -F tmp/message.txt"
  check "review-script-write: contributor refuses a -F file git merge writes" 2 "$stale_tail" \
    bash_call "git merge -q origin/main && git commit -q -F tmp/message.txt"
  check "review-script-write: contributor refuses a -F file git checkout writes" 2 "$stale_tail" \
    bash_call "git -C tmp/.nowt checkout -q --detach origin/main && git commit -q -F tmp/message.txt"
  check "review-script-write: contributor refuses --file=FILE after make" 2 "$stale_tail" \
    bash_call "make -s test && git commit -q --file=tmp/message.txt"
  check "review-script-write: contributor passes make before a -m message" 0 '^$' \
    bash_call "make -s test && git commit -q -m \\\"feat: x\\\""
  check "review-script-write: contributor passes make before -F -" 0 '^$' \
    bash_call "make -s test && git commit -q -F -"
  check "review-script-write: contributor passes make after the commit" 0 '^$' \
    bash_call "git commit -q -F tmp/message.txt && make -s test"
  check "review-script-write: contributor passes git merge after the commit" 0 '^$' \
    bash_call "git commit -q -F tmp/message.txt && git merge -q origin/main"
}

# missing_tools_cases: the groups this test names in its own list that
# tools/tools_test.sh has no case for, one per line.
missing_tools_cases() {
  for g in $(sed -n 's/^groups=\${\*:-//; s/}$//; /^subject-m /p' "$here/commit_subject_guard_test.sh"); do
    grep -q -E "commit_subject_guard_test[.]sh\" $g\$" "$here/tools_test.sh" || echo "$g"
  done
}

group_review_tools_case() {
  check "review-tools-case: tools_test.sh runs every group of this test" 0 '^$' \
    missing_tools_cases
}

# wide_comment_lines: the lines of the comment above subject_of_file over 76
# characters.
wide_comment_lines() {
  awk '/^# subject_of_file FILE/ { on = 1 } /^subject_of_file\(\)/ { exit } on && length > 76 { n++ } END { print n + 0 }' "$here/agent_guard.sh"
}

group_review_comment_width() {
  check "review-comment-width: no line of the subject_of_file comment is over 76 characters" 0 '^0$' \
    wide_comment_lines
}

group_review_blank_m() {
  s72=$(subj 72)
  s80=$(subj 80)
  tail_80="a commit subject of 80 characters, over the limit of 72: shorten it and commit again"
  mkdir -p "$proj/tmp"
  printf '%s\n' "$s80" > "$proj/tmp/old-long.txt"
  check "review-blank-m: contributor judges the second -m after an empty first one" 2 "$tail_80" \
    bash_call "git commit -q -m '' -m \\\"$s80\\\""
  check "review-blank-m: contributor judges the second -m after a blank first one" 2 "$tail_80" \
    bash_call "git commit -q -m ' ' -m \\\"$s80\\\""
  check "review-blank-m: contributor judges the second -m after a blank -mVALUE" 2 "$tail_80" \
    bash_call "git commit -q -m' ' -m \\\"$s80\\\""
  check "review-blank-m: contributor judges the second -m after an empty --message=" 2 "$tail_80" \
    bash_call "git commit -q --message= -m \\\"$s80\\\""
  check "review-blank-m: contributor judges the second -m after an empty --message VALUE" 2 "$tail_80" \
    bash_call "git commit -q --message '' --message \\\"$s80\\\""
  check "review-blank-m: contributor judges the second -m after an empty -qm" 2 "$tail_80" \
    bash_call "git commit -q -qm '' -m \\\"$s80\\\""
  check "review-blank-m: contributor judges the third -m after two blank ones" 2 "$tail_80" \
    bash_call "git commit -q -m '' -m ' ' -m \\\"$s80\\\""
  check "review-blank-m: contributor judges a -F file after a blank -m" 2 "$tail_80" \
    bash_call "git commit -q -m '' -F tmp/old-long.txt"
  check "review-blank-m: contributor passes a 72-character second -m after an empty first" 0 '^$' \
    bash_call "git commit -q -m '' -m \\\"$s72\\\""
  check "review-blank-m: contributor passes a lone empty -m" 0 '^$' \
    bash_call "git commit -q -m ''"
  check "review-blank-m: contributor still judges a non-blank first -m only" 0 '^$' \
    bash_call "git commit -q -m \\\"feat: x\\\" -m \\\"$s80\\\""
}

group_review_worktree_write() {
  s72=$(subj 72)
  stale_tail="git commit -F with a file written earlier on the line"
  mkdir -p "$proj/tmp"
  printf '%s\n' "$s72" > "$proj/tmp/message.txt"
  check "review-worktree-write: contributor refuses a -F file git worktree add checks out" 2 "$stale_tail" \
    bash_call "git worktree add tmp/.zz && git -C tmp/.zz commit -q -F m.txt"
  check "review-worktree-write: contributor refuses --file=FILE after git worktree add" 2 "$stale_tail" \
    bash_call "git worktree add --detach tmp/.zz origin/main && git commit -q --file=tmp/message.txt"
  check "review-worktree-write: contributor passes git worktree add before a -m message" 0 '^$' \
    bash_call "git worktree add tmp/.zz && git -C tmp/.zz commit -q -m \\\"feat: x\\\""
  check "review-worktree-write: contributor passes git worktree add before -F -" 0 '^$' \
    bash_call "git worktree add tmp/.zz && git commit -q -F -"
  check "review-worktree-write: contributor passes git worktree add after the commit" 0 '^$' \
    bash_call "git commit -q -F tmp/message.txt && git worktree add tmp/.zz"
  check "review-worktree-write: contributor passes git worktree list before -F FILE" 0 '^$' \
    bash_call "git worktree list && git commit -q -F tmp/message.txt"
}

group_review_design_missing_file() {
  check "review-design-missing-file: the section says a missing file passes only when no write precedes" 0 '^yes$' \
    design_subject_has "passes only when no write precedes the commit on the line"
  check "review-design-missing-file: the section no longer says a write earlier on the line lets it pass" 0 '^yes$' \
    design_subject_lacks "which a command earlier in the same line may write"
}

# ci_config_guard_group: the guard-group group of tools/architecture_map_test.sh
# run in a copy of tools/ inside a repository whose configuration sets
# http.extraheader, as the CI checkout does; prints its output and exit status.
ci_config_guard_group() {
  copy="$proj/ci-copy"
  rm -rf "$copy"
  mkdir -p "$copy"
  git init -q "$copy" > /dev/null 2>&1
  git -C "$copy" config --local http.extraheader "AUTHORIZATION: basic x"
  cp -R "$here" "$copy/tools"
  (cd "$copy" && sh tools/architecture_map_test.sh guard-group 2>&1)
}

group_review_ci_config() {
  check "review-ci-config: guard-group passes in a repository whose configuration sets http.extraheader" 0 '^ok   architecture map: guard-group$' \
    ci_config_guard_group
}

groups=${*:-subject-m subject-file subject-docs review-cd review-semicolon review-leading-break review-paragraph review-header-width review-design-subject review-stale-file review-git-write review-script-write review-tools-case review-comment-width review-blank-m review-worktree-write review-design-missing-file review-ci-config}
for g in $groups; do
  case $g in
    subject-m) group_subject_m ;;
    subject-file) group_subject_file ;;
    subject-docs) group_subject_docs ;;
    review-cd) group_review_cd ;;
    review-semicolon) group_review_semicolon ;;
    review-leading-break) group_review_leading_break ;;
    review-paragraph) group_review_paragraph ;;
    review-header-width) group_review_header_width ;;
    review-design-subject) group_review_design_subject ;;
    review-stale-file) group_review_stale_file ;;
    review-git-write) group_review_git_write ;;
    review-script-write) group_review_script_write ;;
    review-tools-case) group_review_tools_case ;;
    review-comment-width) group_review_comment_width ;;
    review-blank-m) group_review_blank_m ;;
    review-worktree-write) group_review_worktree_write ;;
    review-design-missing-file) group_review_design_missing_file ;;
    review-ci-config) group_review_ci_config ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   commit subject guard: $groups"; fi
exit "$fail"

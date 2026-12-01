#!/bin/sh
# The rule gates of CLAUDE.md as checks: each gate compares the branch with
# BASE (origin/main) and prints "ok GATE" or "FAIL GATE: why" lines; the
# script exits 1 when any gate failed.
#
# Usage: sh tools/gates.sh GATE|GROUP [PR-BODY-FILE]
#   trailer    every branch commit ends with the co-author trailer, once, after
#              a blank line, and has no other trailer line
#   content    the added lines of every branch commit, against each parent,
#              and the commit messages hold no URL, no email address but the
#              trailer's, no session id, no model name, and no secret (a
#              private key, a platform token, a literal password or token);
#              (tools/scan_text.sh); no commit adds a .env or .env.* file
#   snapshots  a changed test/*.rb.expected has its test and equals the
#              runner's output (build/test/run_all, from make test-build)
#   docs       files added, moved, or removed under the source roots need the
#              code map; make targets added or removed need CLAUDE.md or
#              docs/conventions.md (the command list), and agent, command,
#              or workflow files added or removed CLAUDE.md or
#              docs/workflow-v2.md; the default configuration, the
#              compatibility table, make targets, or process files need
#              README.md; a spec change needs README.md and
#              docs/architecture.md, and a change to agents, workflows,
#              commands, the Makefile, or the gates or guard script
#              needs CLAUDE.md, docs/conventions.md, or
#              docs/workflow-v2.md, unless a proposal in the diff holds
#              "- DOC: unchanged, REASON"
#   scenarios  every ADDED or MODIFIED scenario of a delta spec in the diff is
#              named, in any case, by a file under test/ or tools/tools_test.sh
#   cases      a branch changing a code line (not blank, not a comment) of a
#              shell script under tools/ other than tools_test.sh adds or
#              changes an expect case in tools/tools_test.sh
#   attribution  .claude/settings.json sets Claude Code's attribution to
#              exactly the trailer on commits, no pull request text, and no
#              session link
#   pr-body F  the pull request body F, a file and not a link, has the
#              template's shape, no comment, angle bracket, empty bullet,
#              footer, URL, email, session id, or model name, and a Testing
#              line naming the security review
#   static     trailer, content, snapshots, docs, scenarios, cases,
#              attribution, backlog (make gates; workflow v2 runs it before
#              its push)
#   backlog    no backlog entry removed, but on a branch adding a sprint
#              file (the planner's) or with its file's subject path gone
#   origin     no risky configuration key (core.hooksPath among them), no
#              hook but a sample in .git/hooks; an origin/ base equal to origin's
# Environment: BASE (origin/main), TEST_BIN (build/test/run_all).
set -u

# The gates' git reads no global or system configuration, which branch
# code run by the checks can write as well as .git/config: a global
# insteadOf would let a fake origin answer for the real one.
GIT_CONFIG_GLOBAL=/dev/null
GIT_CONFIG_NOSYSTEM=1
export GIT_CONFIG_GLOBAL GIT_CONFIG_NOSYSTEM

here=$(cd "$(dirname "$0")" && pwd)
base=${BASE:-origin/main}
TRAILER='Co-Authored-By: Claude <noreply@anthropic.com>'
failed=0
gate=""

# The patterns of the content and pr-body gates, and report.
. "$here/rules.sh"

bad() {
  echo "FAIL $gate: $*"
  failed=1
}

ok() {
  echo "ok   $gate${1:+: $1}"
}

require_base() {
  git rev-parse --verify -q "$base" >/dev/null || {
    echo "FAIL gates: the base $base does not exist; fetch it or set BASE"
    exit 1
  }
}

# The backlog: review findings live as entries of docs/backlog/, and only
# the planner moves them (docs/conventions.md). A branch removes no "## "
# entry, but a planner branch, one adding a sprint file, moves entries out,
# and the entries of a backlog file whose subject path is gone at HEAD go
# with that file.
gate_backlog() {
  gate=backlog
  start=$failed
  fork=$(git merge-base "$base" HEAD 2>/dev/null) || fork=$base
  if [ -n "$(git diff --name-only --diff-filter=A "$fork" HEAD -- 'docs/sprints/sprint.*.md' 2>/dev/null)" ]; then
    ok "a planner branch, which adds a sprint file, moves entries"
    return 0
  fi
  # every entry heading at HEAD, so an entry moved to another backlog file
  # (a rename among them, seen as a deletion with --no-renames) is kept
  after=$(git grep -h '^## ' HEAD -- docs/backlog 2>/dev/null)
  removed=$(git diff --name-only --no-renames "$fork" HEAD -- docs/backlog 2>/dev/null | while IFS= read -r f; do
    subject=$(git show "$fork:$f" 2>/dev/null | sed -n '1s/^# Backlog: //p')
    [ -z "$subject" ] || git cat-file -e "HEAD:$subject" 2>/dev/null || continue
    git show "$fork:$f" 2>/dev/null | grep '^## ' | while IFS= read -r h; do
      printf '%s\n' "$after" | grep -q -x -F -- "$h" || printf '%s: %s\n' "$f" "$h"
    done
  done)
  [ -z "$removed" ] || bad "a branch removed backlog entries, which only the planner moves (a branch adding a sprint file), unless their file's path is gone: $(printf '%s\n' "$removed" | paste -s -d ';' -)"
  [ $failed -ne $start ] || ok "no backlog entry removed but with its file's path"
}

# The repository the gates read: branch code run by the checks can write
# .git/config and the ref origin/main, so no key of RISKY_CONFIG is set
# (core.hooksPath among them, so git runs no hook the branch tracks), no
# hook other than a sample is in the common git directory's hooks folder,
# and an origin/NAME base is origin's NAME: the default fetch refspec (a
# fetch restores the ref), an origin that is not a local repository (whose
# fake branch ls-remote would report), and the ref equal to the branch
# git ls-remote reports. A local base checks the configuration only.
gate_origin() {
  gate=origin
  remote=""
  start=$failed
  git_common=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)
  keys=$(git config --local --name-only --list 2>/dev/null | grep -i -E "$RISKY_CONFIG" | sort -u | tr '\n' ' ')
  [ -z "$keys" ] || bad "the repository configuration sets ${keys% }, which runs a command or redirects origin; remove it from .git/config"
  hooks=${git_common:+$git_common/hooks}
  planted=$([ -z "$hooks" ] || ! [ -d "$hooks" ] || ls -A "$hooks" | grep -v -E "[.]sample\$" | tr "\n" " "; true)
  [ -z "$planted" ] || bad "the hooks directory holds ${planted% }, which git runs on a checkout or a fetch; remove it"
  case "$base" in
    origin/*)
      name=${base#origin/}
      fetch=$(git config --local --get-all remote.origin.fetch 2>/dev/null)
      [ "$fetch" = '+refs/heads/*:refs/remotes/origin/*' ] ||
        bad "remote.origin.fetch is \"$(printf '%s' "$fetch" | tr '\n' ' ')\", not the default refspec, so a fetch cannot restore $base"
      url=$(git config --local --get remote.origin.url 2>/dev/null)
      case "$url" in
        ""|/*|.*|file:*|ext::*|[A-Za-z]:*) bad "origin is \"$url\", a local repository or none, not the hosted one" ;;
        *) [ ! -d "$url" ] || bad "origin is \"$url\", a local repository, not the hosted one" ;;
      esac
      # a flagged key or hook would act on ls-remote too: stop before it
      [ -z "$keys$planted" ] || return 0
      remote=$(git ls-remote origin "refs/heads/$name" 2>/dev/null | cut -f1)
      local_ref=$(git rev-parse --verify -q "$base^{commit}")
      if [ -z "$remote" ]; then
        bad "origin has no branch $name, or ls-remote failed"
      elif [ "$remote" != "$local_ref" ]; then
        bad "$base is $local_ref, but origin's $name is $remote: fetch, or the ref was rewritten"
      fi ;;
  esac
  [ $failed -ne $start ] || ok "the configuration sets no risky key and no hook${remote:+, and $base is origin's $name}"
}

gate_trailer() {
  gate=trailer
  start=$failed
  commits=$(git rev-list "$base..HEAD")
  for c in $commits; do
    short=$(git rev-parse --short "$c")
    msg=$(git log -1 --format=%B "$c" | sed -e :a -e '/^[[:space:]]*$/{$d;N;ba' -e '}')
    last=$(printf '%s\n' "$msg" | tail -1)
    before=$(printf '%s\n' "$msg" | tail -2 | head -1)
    [ "$last" = "$TRAILER" ] || bad "$short: the last line is not the co-author trailer"
    [ -z "$before" ] || bad "$short: no blank line before the trailer"
    n=$(printf '%s\n' "$msg" | grep -c -i '^co-authored-by:')
    [ "$n" -eq 1 ] || bad "$short: $n co-author lines; exactly one is allowed"
    others=$(printf '%s\n' "$msg" | grep -i -E '^[a-z][a-z-]*-(by|session):|generated with' |
      grep -v -i '^co-authored-by:')
    [ -z "$others" ] || bad "$short: another trailer: $others"
  done
  [ $failed -ne $start ] || ok "$(printf '%s\n' "$commits" | grep -c .) commit(s)"
}

# A push publishes every commit, not the net diff: the added lines of each
# commit against each of its parents (-m, so a merge's resolution too), and
# every added .env or .env.* file.
gate_content() {
  gate=content
  start=$failed
  report "$(git log -p -m -U0 --no-color --no-renames --no-ext-diff --no-textconv --format= "$base..HEAD" |
    sh "$here/scan_text.sh" --diff | sort -u)"
  # The names unquoted (-z), so a path git would quote matches too.
  added=$(git log -z -m --no-renames --diff-filter=A --name-only --format= "$base..HEAD" | tr '\000' '\n')
  envs=$(printf '%s\n' "$added" | grep -E '(^|/)\.env(\.[^/]*)?$' | sort -u)
  [ -z "$envs" ] || bad "an added .env file (secrets stay out of the repository):
$envs"
  for c in $(git rev-list "$base..HEAD"); do
    report "$(git log -1 --format=%B "$c" | sh "$here/scan_text.sh" --where "commit $(git rev-parse --short "$c")")"
  done
  [ $failed -ne $start ] || ok "every commit's added lines and files, and commit messages"
}

gate_snapshots() {
  gate=snapshots
  start=$failed
  changed=$(git diff --name-only --diff-filter=AMR "$base...HEAD" -- 'test/*.expected')
  [ -n "$changed" ] || { ok "no snapshot changed"; return; }
  tests=""
  for f in $changed; do
    rb=${f%.expected}
    if [ -f "$rb" ]; then tests="$tests $rb"; else bad "$f has no test $rb"; fi
  done
  runner=${TEST_BIN:-build/test/run_all}
  if [ ! -x "$runner" ]; then
    bad "$runner is missing; make test-build compiles the runner the snapshots must equal"
  elif [ -n "$tests" ]; then
    # shellcheck disable=SC2086
    sh "$here/run_tests.sh" "$runner" $tests > /dev/null 2>&1 ||
      bad "a changed snapshot differs from the runner's output; only make snapshots writes them:$tests"
  fi
  [ $failed -ne $start ] || ok "changed snapshots equal the runner's output"
}

targets() {
  grep -o -E '^## [a-z-]+:' | sort
}

gate_docs() {
  gate=docs
  start=$failed
  names=$(git diff --name-only "$base...HEAD")
  moved=$(git diff --name-status -M "$base...HEAD" |
    awk -F'\t' '$1 ~ /^[ADR]/ { print $2; if ($1 ~ /^R/) print $3 }')
  has() { printf '%s\n' "$names" | grep -q -x "$1"; }
  if printf '%s\n' "$moved" | grep -q -E '^(carat/|bin/|test/|bench/|tools/|carat\.rb$)' && ! has docs/codebase-map.md; then
    bad "files were added, moved, or removed under the source roots, but docs/codebase-map.md did not change"
  fi
  target_change=0
  if [ "$(git show "$base:Makefile" 2>/dev/null | targets)" != "$(targets < Makefile)" ]; then
    target_change=1
  fi
  process=$(printf '%s\n' "$moved" | grep -E '^\.claude/(agents/|commands/[^/]*$|workflows/)')
  if [ $target_change -eq 1 ] && ! has CLAUDE.md && ! has docs/conventions.md; then
    bad "make targets were added or removed, but neither CLAUDE.md nor docs/conventions.md, the command list, changed"
  fi
  if [ -n "$process" ] && ! has CLAUDE.md && ! has docs/workflow-v2.md; then
    bad "agent, command, or workflow files were added or removed, but neither CLAUDE.md nor docs/workflow-v2.md changed"
  fi
  visible=$(printf '%s\n' "$names" |
    grep -E '^(config/default\.caratrc|docs/compatibility\.md|\.claude/agents/.*|\.claude/commands/[^/]*|\.claude/workflows/.*)$')
  if { [ $target_change -eq 1 ] || [ -n "$visible" ]; } && ! has README.md; then
    bad "a command, binding, option, make target, or the process changed, but README.md did not"
  fi
  # Doc prose a change leaves behind: a spec change touches README.md and
  # docs/architecture.md, a process change CLAUDE.md, docs/conventions.md,
  # or docs/workflow-v2.md, or a proposal in the
  # diff says why one stays ("- README.md: unchanged, REASON").
  proposals=$(printf '%s\n' "$names" | grep -E '^openspec/changes/(archive/)?[^/]+/proposal\.md$')
  stays() {
    for p in $proposals; do
      git show "HEAD:$p" 2>/dev/null | grep -q -E "^- \`?$(printf '%s' "$1" | sed 's/\./\\./g')\`?: unchanged, [^ ]" && return 0
    done
    return 1
  }
  specs=$(printf '%s\n' "$names" | grep -E '^openspec/(specs/[^/]+/spec\.md|changes/.+/specs/.+\.md)$')
  if [ -n "$specs" ]; then
    for doc in README.md docs/architecture.md; do
      has "$doc" || stays "$doc" ||
        bad "a spec changed, but $doc did not; update it or say why in the proposal: - $doc: unchanged, REASON"
    done
  fi
  process_change=$(printf '%s\n' "$names" |
    grep -E '^(\.claude/(agents/|workflows/|commands/[^/]*$)|Makefile$|tools/(gates|agent_guard|v2|v2_guard|open_pr|scan_text|rules)\.sh$)')
  if [ -n "$process_change" ] && ! has CLAUDE.md && ! has docs/conventions.md && ! has docs/workflow-v2.md && ! stays CLAUDE.md; then
    bad "a process file changed, but CLAUDE.md did not, nor docs/conventions.md or docs/workflow-v2.md; update one or say why in the proposal: - CLAUDE.md: unchanged, REASON"
  fi
  [ $failed -ne $start ] || ok "map, CLAUDE.md or its moved docs, and README.md"
}

# Every ADDED or MODIFIED scenario of a delta spec in the diff, archived or
# not, is named (in any case) by a file under test/ or by tools/tools_test.sh
# at HEAD, in a label or a comment.
gate_scenarios() {
  gate=scenarios
  start=$failed
  count=0
  deltas=$(git diff --name-only "$base...HEAD" | grep -E '^openspec/changes/.+/specs/.+\.md$')
  for spec in $deltas; do
    found=$(git show "HEAD:$spec" 2>/dev/null | awk '
      /^## / { keep = ($0 ~ /^## (ADDED|MODIFIED) /) }
      keep && /^#### Scenario:/ { sub(/^#### Scenario:[ \t]*/, ""); sub(/[ \t]+$/, ""); print }')
    [ -n "$found" ] || continue
    while IFS= read -r scenario; do
      [ -n "$scenario" ] || continue
      count=$((count + 1))
      git grep -q -i -F -e "$scenario" HEAD -- test tools/tools_test.sh 2>/dev/null ||
        bad "$spec: scenario \"$scenario\" is named by no test under test/ or in tools/tools_test.sh"
    done <<EOF
$found
EOF
  done
  [ $failed -ne $start ] || ok "$count scenarios named by tests"
}

# The shell scripts under tools/ whose diff from the base changes a line that is
# not blank and not a comment, beside tools/tools_test.sh, need a case: the
# diff of tools/tools_test.sh adds an expect line. Per script, since the
# cases call the scripts by subcommand, not by function.
gate_cases() {
  gate=cases
  scripts=$(git diff --name-only "$base...HEAD" -- tools/ | grep -E "\.sh\$" | grep -v -x "tools/tools_test.sh" |
    while read -r path; do
      git diff -U0 "$base...HEAD" -- "$path" | grep -E "^[-+]" | grep -v -E "^(\+\+\+ (b/|/dev/null)|--- (a/|/dev/null))" |
        grep -q -v -E "^[-+][[:space:]]*(#.*)?$" && printf "%s " "$path"
    done)
  if [ -n "$scripts" ] && ! git diff -U0 "$base...HEAD" -- tools/tools_test.sh | grep -q -E "^\+[[:space:]]*expect "; then
    bad "${scripts% } changed code but tools/tools_test.sh adds or changes no expect case"
    return
  fi
  [ -n "$scripts" ] || scripts="no tool changed "
  ok "${scripts% }"
}

# Claude Code's attribution, set in .claude/settings.json at the top of the
# work tree: exactly the trailer on commits, no text added to a pull
# request, and no session link in either. Fixed-string matches: the file is
# small and hand-written, and the shell has no JSON tool.
gate_attribution() {
  gate=attribution
  start=$failed
  file="$(git rev-parse --show-toplevel)/.claude/settings.json"
  [ -f "$file" ] || { bad "no .claude/settings.json"; return; }
  for want in '"attribution": {' "\"commit\": \"$TRAILER\"" '"pr": ""' '"sessionUrl": false'; do
    grep -q -F -e "$want" "$file" || bad ".claude/settings.json lacks the line $want"
  done
  [ $failed -ne $start ] || ok "the trailer only, no pull request text, no session link"
}

gate_pr_body() {
  gate=pr-body
  start=$failed
  file=$1
  [ ! -L "$file" ] || { bad "the body file $file is a link"; return; }
  [ -f "$file" ] || { bad "no body file $file"; return; }
  [ "$(sed -n 1p "$file")" = "## Summary" ] || bad "the body does not start with ## Summary"
  headings=$(grep '^## ' "$file" | tr '\n' '|')
  [ "$headings" = "## Summary|## Changes|## Testing|## Notes|" ] ||
    bad "the sections are not exactly Summary, Changes, Testing, Notes: $headings"
  [ "$(grep -c -x -e '---' "$file")" -eq 3 ] || bad "not exactly three --- separators"
  hits=$(grep -n -e '<' -e '>' "$file")
  [ -z "$hits" ] || bad "a comment or angle bracket:
$hits"
  hits=$(grep -n -E '^- *$' "$file")
  [ -z "$hits" ] || bad "an empty bullet: $hits"
  hits=$(grep -n -i -E 'generated with|co-authored-by' "$file")
  [ -z "$hits" ] || bad "a footer or attribution line: $hits"
  # The pull request is created with this file's text byte for byte, so a
  # session line here would reach GitHub's activity.
  hits=$(grep -n -i -E '(^|[^a-z])(claude-)?session([ _-]?(id|link|url))?:' "$file")
  [ -z "$hits" ] || bad "a session line: $hits"
  sed -n '/^## Testing/,/^## Notes/p' "$file" | grep -q -i 'security review' ||
    bad "the Testing section does not report the security review"
  address=${TRAILER#*<}
  hits=$(grep -n -F "${address%>}" "$file")
  [ -z "$hits" ] || bad "an email address: $hits"
  report "$(sh "$here/scan_text.sh" --where pr-body "$file")"
  [ $failed -ne $start ] || ok "$file"
}

[ $# -ge 1 ] || { sed -n '/^# Usage:/,/^# Environment:/p' "$0" | sed 's/^# \{0,1\}//' >&2; exit 2; }
target=$1
body=${2:-}
require_base
case "$target" in
  trailer) gate_trailer ;;
  content) gate_content ;;
  snapshots) gate_snapshots ;;
  docs) gate_docs ;;
  scenarios) gate_scenarios ;;
  cases) gate_cases ;;
  attribution) gate_attribution ;;
  origin) gate_origin ;;
  backlog) gate_backlog ;;
  pr-body) gate_pr_body "$body" ;;
  static) gate_trailer; gate_content; gate_snapshots; gate_docs; gate_scenarios; gate_cases; gate_attribution; gate_backlog ;;
  *) echo "gates: unknown gate $target" >&2; exit 2 ;;
esac
exit $failed

#!/bin/sh
# The rule gates of CLAUDE.md as checks: each gate compares the branch with
# BASE (origin/main) and prints "ok GATE" or "FAIL GATE: why" lines; the
# script exits 1 when any gate failed. Each failure counts, so a gate that
# fails after another prints its FAIL line and no ok line.
#
# Usage: sh tools/gates.sh GATE|GROUP [PR-BODY-FILE]
#   trailer    every branch commit ends with the co-author trailer, once,
#              after a blank line, and has no other trailer line
#   content    the added lines of every branch commit, against each parent,
#              and the commit messages hold no URL, no email address but the
#              trailer's, no session id, no model name, and no secret (a
#              private key, a platform token, a literal password or token),
#              through tools/scan_text.sh, which reads a binary file too; no
#              commit adds a .env or .env.* file
#   snapshots  a changed test/*.rb.expected has its test and equals the
#              runner's output (build/test/run_all, from make test-build)
#   docs       files added, moved, or removed under the source roots need
#              the code map; make targets added or removed need CLAUDE.md or
#              docs/conventions.md (the command list), and agent, command,
#              or workflow files added or removed CLAUDE.md or
#              docs/workflow.md; targets and agent, command, or workflow
#              files added or removed take no proposal escape; only a
#              changed process file takes the stays escape of its proposal
#              (below); the default configuration needs
#              docs/compatibility.md or docs/examples.md, the documents
#              that hold the configuration lines; a spec change needs
#              docs/compatibility.md and docs/architecture.md, and a change
#              to agents, workflows, commands, the Makefile, or the scripts
#              gates.sh, agent_guard.sh, workflow.sh, workflow_guard.sh,
#              open_pr.sh, scan_text.sh, and rules.sh needs CLAUDE.md,
#              docs/conventions.md, or docs/workflow.md, unless a proposal
#              in the diff holds "- CLAUDE.md: unchanged, REASON" or that
#              line for one of the other two
#   scenarios  every ADDED or MODIFIED scenario of a delta spec in the diff
#              is named, in any case and as whole words, by a .rb file under
#              test/ or by tools/tools_test.sh
#   cases      a branch changing a code line (not blank, not a comment) of a
#              shell script under tools/ other than tools_test.sh adds or
#              changes an expect case in tools/tools_test.sh; one case
#              serves every changed script, since the cases call a script by
#              subcommand or through a helper, not by its file name
#   attribution  .claude/settings.json sets Claude Code's attribution to
#              exactly the trailer on commits, no pull request text, and no
#              session link
#   pr-body F  the pull request body F, a file and not a link, has the
#              template's shape, no comment, angle bracket, empty bullet,
#              footer, URL, email, session id, or model name, and a Testing
#              line naming the security review
#   static     trailer, content, snapshots, docs, scenarios, cases,
#              attribution (make gates; the workflow runs it before its
#              push)
#   origin     no risky configuration key (core.hooksPath among them), no
#              hook but a sample in .git/hooks, no refs/replace ref, nor
#              in a submodule's own configuration and hooks under
#              .git/modules; the default fetch refspec for every base (none
#              only for a local base); an origin/ base equal to origin's
# Environment: BASE (origin/main), TEST_BIN (build/test/run_all).
set -u

# The gates' git reads no global or system configuration, which branch
# code run by the checks can write as well as .git/config: a global
# insteadOf would let a fake origin answer for the real one.
GIT_CONFIG_GLOBAL=/dev/null
GIT_CONFIG_NOSYSTEM=1
# Nor does it follow a refs/replace ref, which would show it other objects
# for origin/main or a branch commit than the ones that exist.
GIT_NO_REPLACE_OBJECTS=1
export GIT_CONFIG_GLOBAL GIT_CONFIG_NOSYSTEM GIT_NO_REPLACE_OBJECTS

here=$(cd "$(dirname "$0")" && pwd)
base=${BASE:-origin/main}
failed=0
gate=""

# The patterns of the content and pr-body gates, bad, ok, report, and
# scanned.
. "$here/rules.sh"

require_base() {
  git rev-parse --verify -q "$base" >/dev/null || {
    echo "FAIL gates: the base $base does not exist; fetch it or set BASE"
    exit 1
  }
}

# The repository the gates read: branch code run by the checks can write
# .git/config and the ref origin/main, so no key of RISKY_CONFIG is set
# (core.hooksPath among them, so git runs no hook the branch tracks), no
# hook other than a sample is in the common git directory's hooks folder,
# the fetch refspec is the default for every base
# (another could have a fetch write a local branch; none is allowed only
# for a local base), and
# an origin/NAME base is origin's NAME: an origin whose address, its lines
# joined as the guard joins them, is a hosted one (HOSTED_ORIGIN_RE of
# tools/rules.sh, the guard's allowlist too), not a local repository whose
# fake branch ls-remote would report, and the ref equal to the branch git
# ls-remote reports.
gate_origin() {
  gate=origin
  remote=""
  start=$failed
  git_common=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)
  keys=$(git config --local --name-only --list 2>/dev/null | grep -i -E "$RISKY_CONFIG" | sort -u | tr '\n' ' ')
  [ -z "$keys" ] || bad "the repository configuration sets ${keys% }, which runs a command or redirects origin; remove it from .git/config"
  replaced=$(git for-each-ref --format='%(refname)' refs/replace 2>/dev/null | tr '\n' ' ')
  [ -z "$replaced" ] || bad "the repository holds ${replaced% }, which shows git other objects than exist; delete it with git replace -d"
  hooks=${git_common:+$git_common/hooks}
  planted=$([ -z "$hooks" ] || ! [ -d "$hooks" ] || ls -A "$hooks" | grep -v -E "[.]sample\$" | tr "\n" " "; true)
  [ -z "$planted" ] || bad "the hooks directory holds ${planted% }, which git runs on a checkout or a fetch; remove it"
  # a populated submodule keeps its own configuration and hooks under the
  # common directory's modules folder, which git reads as it reads these
  # git submodule add writes core.worktree into a module's configuration,
  # pointing at its checkout inside the project: that key alone is admitted
  # when it resolves there (outside .git), and refused otherwise
  top_real=$(cd "$(git rev-parse --show-toplevel)" 2>/dev/null && pwd -P)
  modules=${git_common:+$git_common/modules}
  if [ -n "$modules" ] && [ -d "$modules" ]; then
    mod_keys=$(find "$modules" -type f -name config -not -path '*/refs/*' -not -path '*/objects/*' | while IFS= read -r f; do
      w=$(git config --file "$f" --get core.worktree 2>/dev/null)
      [ -z "$w" ] || w=$(cd "$(dirname "$f")" && cd "$w" 2>/dev/null && pwd -P)
      drop='^$'
      case "$w" in "$top_real"/.git|"$top_real"/.git/*) ;; "$top_real"/*) drop='^core[.]worktree$' ;; esac
      k=$(git config --file "$f" --name-only --list 2>/dev/null | grep -i -E "$RISKY_CONFIG" | grep -v -i -E "$drop" | sort -u | tr '\n' ' ')
      [ -z "$k" ] || printf '%s in %s; ' "${k% }" "${f#"$git_common"/}"
    done)
    [ -z "$mod_keys" ] || bad "a submodule's configuration sets ${mod_keys%; }, which runs a command or redirects origin; remove it"
    mod_hooks=$(find "$modules" -type d -name hooks -not -path '*/refs/*' -not -path '*/objects/*' | while IFS= read -r d; do
      h=$(ls -A "$d" | grep -v -E "[.]sample\$" | tr '\n' ' ')
      [ -z "$h" ] || printf '%s in %s; ' "${h% }" "${d#"$git_common"/}"
    done)
    [ -z "$mod_hooks" ] || bad "a submodule's hooks directory holds ${mod_hooks%; }, which git runs; remove it"
    planted="$planted$mod_keys$mod_hooks"
    keys="$keys$mod_keys"
  fi
  # the default refspec, the one the agent guard takes: another could have
  # a fetch write a local branch or fake origin's; checked for every base,
  # none refused only for an origin base
  fetch=$(git config --local --get-all remote.origin.fetch 2>/dev/null)
  if [ -n "$fetch" ]; then
    [ "$fetch" = "$DEFAULT_FETCH" ] ||
      bad "remote.origin.fetch is \"$(printf '%s' "$fetch" | tr '\n' ' ')\", not the default refspec, the one the agent guard takes"
  elif [ "${base#origin/}" != "$base" ]; then
    bad "remote.origin.fetch is unset, so a fetch cannot restore $base"
  fi
  case "$base" in
    origin/*)
      name=${base#origin/}
      url=$(git remote get-url origin 2>/dev/null | tr -d '\n')
      printf '%s\n' "$url" | grep -q -E "$HOSTED_ORIGIN_RE" ||
        bad "origin is \"$url\", not an address of a hosted repository (a path, a file, a remote helper, a bare name, or none)"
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
  scanned "" --log "$base..HEAD"
  # The names unquoted (-z), so a path git would quote matches too.
  added=$(git log -z -m --no-renames --diff-filter=A --name-only --format= "$base..HEAD" | tr '\000' '\n')
  envs=$(printf '%s\n' "$added" | grep -E '(^|/)\.env(\.[^/]*)?$' | sort -u)
  [ -z "$envs" ] || bad "an added .env file (secrets stay out of the repository):
$envs"
  for c in $(git rev-list "$base..HEAD"); do
    scanned "$(git log -1 --format=%B "$c")" --where "commit $(git rev-parse --short "$c")"
  done
  [ $failed -ne $start ] || ok "every commit's added lines and files, and commit messages"
}

gate_snapshots() {
  gate=snapshots
  start=$failed
  # The names unquoted (-z), read one per line, each quoted, so a path
  # with a space or a glob character is read as itself.
  changed=$(git diff -z --name-only --diff-filter=AMR "$base...HEAD" -- 'test/*.expected' | tr '\000' '\n')
  [ -n "$changed" ] || { ok "no snapshot changed"; return; }
  set --
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    rb=${f%.expected}
    if [ -f "$rb" ]; then set -- "$@" "$rb"; else bad "$f has no test $rb"; fi
  done <<EOF
$changed
EOF
  runner=${TEST_BIN:-build/test/run_all}
  if [ ! -x "$runner" ]; then
    bad "$runner is missing; make test-build compiles the runner the snapshots must equal"
  elif [ $# -gt 0 ]; then
    sh "$here/run_tests.sh" "$runner" "$@" > /dev/null 2>&1 ||
      bad "a changed snapshot differs from the runner's output; only make snapshots writes them: $*"
  fi
  [ $failed -ne $start ] || ok "changed snapshots equal the runner's output"
}

targets() {
  grep -o -E '^## [a-z-]+:' | sort
}

# has FILE: FILE is one of the changed paths in $names, which gate_docs
# sets.
has() {
  printf '%s\n' "$names" | grep -q -x -F -e "$1"
}

# stays DOC: a proposal among the changed paths in $proposals, which
# gate_docs sets, says in its unchanged line why DOC stays.
stays() {
  while IFS= read -r p; do
    [ -n "$p" ] || continue
    git show "HEAD:$p" 2>/dev/null | grep -q -E "^- \`?$(printf '%s' "$1" | sed 's/\./\\./g')\`?: unchanged, [^ ]" && return 0
  done <<EOF
$proposals
EOF
  return 1
}

gate_docs() {
  gate=docs
  start=$failed
  names=$(git diff -z --name-only "$base...HEAD" | tr '\000' '\n')
  moved=$(git diff --name-status -M "$base...HEAD" |
    awk -F'\t' '$1 ~ /^[ADR]/ { print $2; if ($1 ~ /^R/) print $3 }')
  if printf '%s\n' "$moved" | grep -q -E '^(carat/|bin/|test/|bench/|tools/|carat\.rb$)' && ! has docs/codebase-map.md; then
    bad "files were added, moved, or removed under the source roots, but docs/codebase-map.md did not change"
  fi
  target_change=0
  # committed targets at the merge base and HEAD, as the diffs above: main's
  # own new targets and an uncommitted edit are not the branch's
  if [ "$(git show "$(git merge-base "$base" HEAD 2>/dev/null || echo "$base"):Makefile" 2>/dev/null | targets)" != "$(git show HEAD:Makefile 2>/dev/null | targets)" ]; then
    target_change=1
  fi
  process=$(printf '%s\n' "$moved" | grep -E '^\.claude/(agents/|commands/[^/]*$|workflows/)')
  if [ $target_change -eq 1 ] && ! has CLAUDE.md && ! has docs/conventions.md; then
    bad "make targets were added or removed, but neither CLAUDE.md nor docs/conventions.md, the command list, changed"
  fi
  # The stricter rule, no proposal excuse; what it refuses the process check
  # below leaves alone, so one cause prints one line.
  refused=0
  if [ -n "$process" ] && ! has CLAUDE.md && ! has docs/workflow.md; then
    bad "agent, command, or workflow files were added or removed, but neither CLAUDE.md nor docs/workflow.md changed"
    refused=1
  fi
  # The default configuration lines live in docs/compatibility.md and
  # docs/examples.md; the README no longer holds them (readme-rewrite).
  if has config/default.caratrc && ! has docs/compatibility.md && ! has docs/examples.md; then
    bad "the default configuration changed, but neither docs/compatibility.md nor docs/examples.md did"
  fi
  # Doc prose a change leaves behind: a spec change touches
  # docs/compatibility.md and docs/architecture.md, a process change CLAUDE.md,
  # docs/conventions.md, or docs/workflow.md, or a proposal in the
  # diff says why one stays ("- docs/compatibility.md: unchanged, REASON").
  # A planned change, one whose plan.md the diff adds, is not the
  # delivery's: its proposal says nothing of why a doc stays.
  planned=$(git diff --no-renames --name-status "$base...HEAD" |
    awk -F'\t' '$1 == "A" && $2 ~ /^openspec\/changes\/[^\/]+\/plan[.]md$/ && $2 !~ /^openspec\/changes\/archive\// { sub(/plan[.]md$/, "proposal.md", $2); print $2 }')
  proposals=$(printf '%s\n' "$names" | grep -E '^openspec/changes/(archive/)?[^/]+/proposal\.md$' |
    grep -v -x -F -e "$planned")
  specs=$(printf '%s\n' "$names" | grep -E '^openspec/(specs/[^/]+/spec\.md|changes/.+/specs/.+\.md)$')
  if [ -n "$specs" ]; then
    for doc in docs/compatibility.md docs/architecture.md; do
      has "$doc" || stays "$doc" ||
        bad "a spec changed, but $doc did not; update it or say why in the proposal: - $doc: unchanged, REASON"
    done
  fi
  process_change=$(printf '%s\n' "$names" |
    grep -E '^(\.claude/(agents/|workflows/|commands/[^/]*$)|Makefile$|tools/(gates|agent_guard|workflow|workflow_guard|open_pr|scan_text|rules)\.sh$)')
  if [ $refused -eq 0 ] && [ -n "$process_change" ] && ! has CLAUDE.md && ! has docs/conventions.md && ! has docs/workflow.md && ! stays CLAUDE.md && ! stays docs/conventions.md && ! stays docs/workflow.md; then
    bad "a process file changed, but CLAUDE.md did not, nor docs/conventions.md or docs/workflow.md; update one or say why in the proposal: - CLAUDE.md: unchanged, REASON (or docs/conventions.md or docs/workflow.md)"
  fi
  [ $failed -ne $start ] || ok "map, CLAUDE.md or its moved docs, and the documents of the configuration and the specs"
}

# Every ADDED or MODIFIED scenario of a delta spec in the diff, archived
# or not, is named (in any case, as whole words) by a .rb file under
# test/ or by tools/tools_test.sh at HEAD, in a label or a comment.
gate_scenarios() {
  gate=scenarios
  start=$failed
  count=0
  # The names unquoted (-z), read one per line, each quoted.
  deltas=$(git diff -z --name-only "$base...HEAD" | tr '\000' '\n' | grep -E '^openspec/changes/.+/specs/.+\.md$')
  while IFS= read -r spec; do
    [ -n "$spec" ] || continue
    found=$(git show "HEAD:$spec" 2>/dev/null | awk '
      /^## / { keep = ($0 ~ /^## (ADDED|MODIFIED) /) }
      keep && /^#### Scenario:/ { sub(/^#### Scenario:[ \t]*/, ""); sub(/[ \t]+$/, ""); print }')
    [ -n "$found" ] || continue
    while IFS= read -r scenario; do
      [ -n "$scenario" ] || continue
      count=$((count + 1))
      git grep -q -i -F -w -e "$scenario" HEAD -- "test/*.rb" tools/tools_test.sh 2>/dev/null ||
        bad "$spec: scenario \"$scenario\" is named by no test under test/ or in tools/tools_test.sh"
    done <<EOF
$found
EOF
  done <<DELTAS
$deltas
DELTAS
  [ $failed -ne $start ] || ok "$count scenarios named by tests"
}

# The shell scripts under tools/ whose diff from the base changes a line that is
# not blank and not a comment, beside tools/tools_test.sh, need a case: the
# diff of tools/tools_test.sh adds an expect line. The cases call a script
# by subcommand or through a helper, so one added line serves every changed
# script.
gate_cases() {
  gate=cases
  scripts=$(git diff --name-only --diff-filter=d "$base...HEAD" -- tools/ | grep -E "\.sh\$" | grep -v -x "tools/tools_test.sh" |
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
  grep -q -F -e '"attribution": {' "$file" || bad ".claude/settings.json lacks the line \"attribution\": {"
  # The three values count only inside the attribution object, from its
  # opening line to the first closing brace after it. A sed range does
  # not test its end on the line that starts it, so an object written on
  # one line would run on to the next closing brace: that form is
  # refused.
  opening=$(grep -F -e '"attribution": {' "$file" | sed -n 1p)
  case "$opening" in
    *}*) bad ".claude/settings.json: the attribution object must span lines"; return ;;
  esac
  block=$(sed -n '/"attribution": {/,/}/p' "$file")
  for want in "\"commit\": \"$TRAILER\"" '"pr": ""' '"sessionUrl": false'; do
    printf '%s\n' "$block" | grep -q -F -e "$want" || bad ".claude/settings.json lacks the line $want"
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
  # session line here would reach GitHub's activity: a line that starts,
  # after bullet marks and spaces, with the word, not a sentence that
  # holds it.
  hits=$(grep -n -i -E '^[[:space:]>*-]*(claude-)?session([ _-]?(id|link|url))?:' "$file")
  [ -z "$hits" ] || bad "a session line: $hits"
  sed -n '/^## Testing/,/^## Notes/p' "$file" | grep -q -i 'security review' ||
    bad "the Testing section does not report the security review"
  address=${TRAILER#*<}
  hits=$(grep -n -F "${address%>}" "$file")
  [ -z "$hits" ] || bad "an email address: $hits"
  scanned "" --where pr-body "$file"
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
  pr-body) gate_pr_body "$body" ;;
  static) gate_trailer; gate_content; gate_snapshots; gate_docs; gate_scenarios; gate_cases; gate_attribution ;;
  *) echo "gates: unknown gate $target" >&2; exit 2 ;;
esac
[ "$failed" -eq 0 ] || exit 1

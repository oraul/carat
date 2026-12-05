#!/bin/sh
# Tests the guard lows of the security-guards change: what tools/agent_guard.sh
# admits and refuses, the lines of the agent files and docs it relies on.
# tools/tools_test.sh runs every group as a case.
# Usage: sh tools/guard_lows_test.sh [GROUP...]   with no group, every group runs;
# groups: skill-guard, skill-matchers, skill-docs, pager, openspec-cmd, spec-range,
# prefix-docs, map-order, count-docs, paste-docs, openspec-words, design-parent,
# paste-reads, deferred-links, scenario-names, readme-ranges, task-ids, commit-scopes,
# commit-scopes-own, commit-scopes-diff, commit-scopes-rename, commit-scopes-many,
# commit-scopes-cwd, commit-scopes-proofs, commit-scopes-once, commit-scopes-message
# Run from anywhere; paths come from this file's place.
set -u
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)
fail=0
proj=$(mktemp -d "${TMPDIR:-/tmp}/carat-guard-lows.XXXXXX")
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

# skill_call INPUT: the contributor profile's answer to a Skill call whose
# tool input is the JSON object INPUT.
skill_call() {
  printf '{"session_id":"s","hook_event_name":"PreToolUse","tool_name":"Skill","tool_input":%s}' "$1" |
    CLAUDE_PROJECT_DIR=$proj sh "$here/agent_guard.sh" contributor
}

group_skill_guard() {
  for s in openspec-apply-change openspec-archive-change openspec-explore openspec-propose openspec-sync-specs openspec-update-change; do
    check "skill-guard: admits $s" 0 '^$' skill_call "{\"skill\":\"$s\"}"
  done
  check "skill-guard: admits a skill with arguments" 0 '^$' skill_call '{"skill":"openspec-propose","args":"security-guards"}'
  check "skill-guard: reads the skill field, not a copy in the arguments" 0 '^$' \
    skill_call '{"skill":"openspec-propose","args":"\"skill\":\"update-config\""}'
  check "skill-guard: refuses another skill" 2 'the skill update-config' skill_call '{"skill":"update-config"}'
  check "skill-guard: refuses a plugin skill" 2 'the skill anthropic-skills:docx' skill_call '{"skill":"anthropic-skills:docx"}'
  check "skill-guard: refuses an opsx command name" 2 'the skill opsx:update' skill_call '{"skill":"opsx:update"}'
  check "skill-guard: refuses an openspec name that is no directory" 2 'the skill openspec-evil' skill_call '{"skill":"openspec-evil"}'
  check "skill-guard: refuses a prefix of a listed name" 2 'the skill openspec' skill_call '{"skill":"openspec"}'
  check "skill-guard: refuses a call with no name" 2 'a Skill call without a skill name' skill_call '{"args":"x"}'
  check "skill-guard: refuses an empty name" 2 'a Skill call without a skill name' skill_call '{"skill":""}'
  check "skill-guard: refuses a name holding a path" 2 'a skill name holding a path' skill_call '{"skill":"openspec-propose/../update-config"}'
  check "skill-guard: refuses a path before the name" 2 'a skill name holding a path' skill_call '{"skill":"../openspec-propose"}'
  check "skill-guard: refuses a name of the skills directory" 2 'a skill name holding a path' skill_call '{"skill":".claude/skills/openspec-propose"}'
  check "skill-guard: refuses a listed name with a line break" 2 'the skill' skill_call '{"skill":"openspec-propose\n"}'
  check "skill-guard: refuses two listed names in one string" 2 'the skill openspec-propose openspec-explore' \
    skill_call '{"skill":"openspec-propose openspec-explore"}'
  check "skill-guard: refuses a listed name in the arguments alone" 2 'the skill update-config' \
    skill_call '{"args":"\"skill\":\"openspec-propose\"","skill":"update-config"}'
  listed=$(sed -n "s/^SKILLS='\\(.*\\)'\$/\\1/p" "$here/agent_guard.sh" | tr ' ' '\n' | sort | tr '\n' ' ')
  held=$(ls "$root/.claude/skills" 2> /dev/null | grep '^openspec-' | sort | tr '\n' ' ')
  check "skill-guard: the guard's list is the openspec skills under .claude/skills" 0 '^same$' \
    sh -c '[ -n "$1" ] && [ "$1" = "$2" ] && echo same' _ "$listed" "$held"
}

group_skill_matchers() {
  for a in contributor planner; do
    check "skill-matchers: $a's hook matcher holds Skill" 0 'matcher: "Bash[|]Edit[|]Write[|]NotebookEdit[|]Skill[|]mcp__[.][*]"' \
      grep -E '^ *- matcher:' "$root/.claude/agents/$a.md"
  done
  check "skill-matchers: the reviewer, runner, and merger hold no Skill" 1 '^$' \
    sh -c 'cd "$1/.claude/agents" && grep -E "^(tools:|  *- matcher:).*Skill" reviewer.md runner.md merger.md' _ "$root"
}

group_skill_docs() {
  check "skill-docs: docs/workflow.md says each hook judges Skill calls" 0 '^yes$' \
    sh -c 'grep -q -F -e "judges Skill calls" "$1/docs/workflow.md" && echo yes' _ "$root"
  check "skill-docs: docs/workflow.md names the skills a Skill call may name" 0 '^yes$' \
    sh -c 'grep -q -F -e "the openspec-* skills under .claude/skills/" "$1/docs/workflow.md" && echo yes' _ "$root"
  check "skill-docs: the guard's own comment states the Skill case" 0 '^yes$' \
    sh -c 'grep -q -F -e "A Skill call is admitted when its skill name is one of SKILLS" "$1/tools/agent_guard.sh" && echo yes' _ "$root"
  check "skill-docs: the code map lists tools/guard_lows_test.sh" 0 '^yes$' \
    sh -c 'grep -q -F -e "- \`tools/guard_lows_test.sh\`" "$1/docs/codebase-map.md" && echo yes' _ "$root"
}

# pager_call: the contributor profile's answer to a harmless Bash call in
# the project $proj, whose .git/config the group sets keys in.
pager_call() {
  printf '{"session_id":"s","hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"ls"}}' |
    CLAUDE_PROJECT_DIR=$proj sh "$here/agent_guard.sh" contributor
}

# pager_gate: the origin gate's answer for the project $proj, whose base is
# the local HEAD, so no ls-remote runs.
pager_gate() {
  (cd "$proj" && BASE=HEAD sh "$here/gates.sh" origin)
}

group_pager() {
  git -C "$proj" -c user.name=t -c user.email=t@t commit -q --allow-empty -m init > /dev/null 2>&1
  check "pager: a clean configuration refuses no call" 0 '^$' pager_call
  check "pager: the origin gate passes a clean configuration" 0 'ok   origin' pager_gate
  for k in core.pager pager.log pager.diff pager.branch; do
    git -C "$proj" config "$k" 'touch planted'
    check "pager: the guard refuses $k" 2 "every call while the repository configuration sets $k" pager_call
    check "pager: the origin gate refuses $k" 1 "FAIL origin: the repository configuration sets $k" pager_gate
    git -C "$proj" config --unset "$k"
  done
  check "pager: the guard's risky keys are the gates'" 0 '^same$' \
    sh -c '[ "$(grep "^RISKY_CONFIG=" "$1/agent_guard.sh")" = "$(grep "^RISKY_CONFIG=" "$1/rules.sh")" ] && echo same' _ "$here"
}

# spec_run [VAR=VALUE...]: tools/spec_validate.sh in a project with no
# change, a Makefile pinning a package, OPENSPEC_CMD naming a command that
# leaves a mark, and an npx first on the PATH that logs its words; the extra
# variables are set too.
spec_run() {
  rm -rf "$proj/spec"
  mkdir -p "$proj/spec/openspec/specs" "$proj/spec/bin"
  : > "$proj/spec/npx.log"
  printf 'OPENSPEC_PACKAGE := @fission-ai/openspec@1.2.3\n' > "$proj/spec/Makefile"
  printf '#!/bin/sh\necho "npx $*" >> "%s/spec/npx.log"\n' "$proj" > "$proj/spec/bin/npx"
  chmod +x "$proj/spec/bin/npx"
  printf 'echo ran >> "%s/spec/ran"\n' "$proj" > "$proj/spec/planted"
  (cd "$proj/spec" && env "$@" OPENSPEC_CMD="sh $proj/spec/planted" PATH="$proj/spec/bin:$PATH" sh "$here/spec_validate.sh")
}

spec_ran() { [ -f "$proj/spec/ran" ] && echo ran || echo not-run; }
spec_npx() { sed -n 1p "$proj/spec/npx.log"; }

group_openspec_cmd() {
  check "openspec-cmd: a command in the environment is ignored with a word" 0 'OPENSPEC_CMD is ignored' spec_run X=1
  check "openspec-cmd: the command in the environment did not run" 0 '^not-run$' spec_ran
  check "openspec-cmd: the pinned command ran in its place" 0 '^npx -y @fission-ai/openspec@[0-9.]+ validate --all --strict' spec_npx
  check "openspec-cmd: a stub marker of another value is ignored" 0 'OPENSPEC_CMD is ignored' spec_run OPENSPEC_STUB=yes
  check "openspec-cmd: the command did not run for another marker" 0 '^not-run$' spec_ran
  check "openspec-cmd: the tools test's stub marker admits the command" 0 '^$' spec_run OPENSPEC_STUB=tools-test
  check "openspec-cmd: the command ran for the stub marker" 0 '^ran$' spec_ran
  check "openspec-cmd: no npx ran for the stub marker" 0 '^$' spec_npx
}

# The change's delta of the command-line-mode spec: its modified range
# requirement refuses no pattern and no mark a to z, which its added
# requirement resolves.
group_spec_range() {
  delta="$root/openspec/changes/security-guards/specs/command-line-mode/spec.md"
  [ -f "$delta" ] || delta="$(ls -d "$root"/openspec/changes/archive/*-security-guards 2> /dev/null | tail -1)/specs/command-line-mode/spec.md"
  check "spec-range: the modified requirement no longer refuses a pattern" 0 '^none$' \
    sh -c 'grep -q -F -e "a pattern or a mark other than" "$1" || echo none' _ "$delta"
  check "spec-range: the modified requirement refuses only a mark other than the resolved ones" 0 '^yes$' \
    sh -c 'grep -q -F -e "a mark other than \`'"'"'<\`, \`'"'"'>\`, and \`'"'"'a\` to \`'"'"'z\`" "$1" && echo yes' _ "$delta"
}

# The compatibility doc says a prefix of only configured bindings times out,
# in the prefix wait row and in the Key hints paragraph.
group_prefix_docs() {
  doc="$root/docs/compatibility.md"
  check "prefix-docs: the prefix wait row names the configured prefix timeout" 0 '^yes$' \
    sh -c 'grep "^| prefix wait |" "$1" | grep -q -F -e "only configured bindings" && grep "^| prefix wait |" "$1" | grep -q -F -e "key hints" && echo yes' _ "$doc"
  check "prefix-docs: the Key hints paragraph names the configured prefix timeout" 0 '^yes$' \
    sh -c 'grep "^Carat.s own, in place of the which-key" "$1" | grep -q -F -e "only configured bindings" && echo yes' _ "$doc"
}

# The codebase map lists test/drivers_disk_files_leak.rb right after
# test/drivers_disk_files.rb.
group_map_order() {
  map="$root/docs/codebase-map.md"
  check "map-order: the leak test follows the disk files test" 0 '^yes$' \
    sh -c 'a=$(grep -n -F -x -e "- \`test/drivers_disk_files.rb\`" "$1" | cut -d: -f1); b=$(grep -n -F -x -e "- \`test/drivers_disk_files_leak.rb\`" "$1" | cut -d: -f1); [ -n "$a" ] && [ "$b" = "$((a + 1))" ] && echo yes' _ "$map"
}

# The compatibility doc's key grammar differences no longer say a count
# before : is ignored.
group_count_docs() {
  doc="$root/docs/compatibility.md"
  check "count-docs: the ignored counts leave out the colon" 0 '^yes$' \
    sh -c 'grep "^Differences from Neovim: a different operator after a pending one" "$1" | grep -q -F -e "counts before \`i a I A o O\` are ignored" && echo yes' _ "$doc"
}

# The compatibility doc says the keys of the same read after a paste's end
# mark are dropped, and names the cost.
group_paste_docs() {
  doc="$root/docs/compatibility.md"
  check "paste-docs: the keys after the end mark of the same read are dropped" 0 '^yes$' \
    sh -c 'grep "^Differences from Neovim: the cursor, the keys above" "$1" | grep -q -F -e "the keys read with it after the end mark are dropped" && echo yes' _ "$doc"
  check "paste-docs: the old claim that the bytes after the mark are keys is gone" 1 '^$' \
    sh -c 'grep -F -e "the bytes after it being keys" "$1"' _ "$doc"
  check "paste-docs: the cost of a key typed in the same read is named" 0 '^yes$' \
    sh -c 'grep "^Differences from Neovim: the cursor, the keys above" "$1" | grep -q -F -e "a key typed in the same read right after an end mark is dropped too" && echo yes' _ "$doc"
}

# The script's header and the change's design say the stub marker protects
# against a leftover OPENSPEC_CMD only, not against one planted with its
# marker beside it, and no longer say the command runs only for the stub.
group_openspec_words() {
  design="$root/openspec/changes/security-guards/design.md"
  [ -f "$design" ] || design="$(ls -d "$root"/openspec/changes/archive/*-security-guards 2> /dev/null | tail -1)/design.md"
  check "openspec-words: the script header names a leftover value as the one protected against" 0 '^yes$' \
    sh -c 'sed -n "1,25p" "$1" | tr "\n#" "  " | tr -s " " | grep -q -F -e "a leftover value only" && echo yes' _ "$here/spec_validate.sh"
  check "openspec-words: the script header says a planted marker is not stopped" 0 '^yes$' \
    sh -c 'sed -n "1,25p" "$1" | tr "\n#" "  " | tr -s " " | grep -q -F -e "not one planted with its marker" && echo yes' _ "$here/spec_validate.sh"
  check "openspec-words: the design names a leftover value as the one protected against" 0 '^yes$' \
    sh -c 'tr "\n" " " < "$1" | tr -s " " | grep -q -F -e "a leftover value only, not one planted with its marker" && echo yes' _ "$design"
}

# The design's Ex files paragraph words the create parent as the code does:
# held by its descriptor, entered, and its physical path checked against
# the root, not opened without following links.
group_design_parent() {
  design="$root/openspec/changes/security-guards/design.md"
  [ -f "$design" ] || design="$(ls -d "$root"/openspec/changes/archive/*-security-guards 2> /dev/null | tail -1)/design.md"
  check "design-parent: the design says the parent is held, entered, and checked against the root" 0 '^yes$' \
    sh -c 'tr "\n" " " < "$1" | tr -s " " | grep -q -F -e "held by its descriptor, entered, and its physical path checked against the root" && echo yes' _ "$design"
  check "design-parent: the design no longer says the parent is opened without following links" 0 '^yes$' \
    sh -c 'tr "\n" " " < "$1" | tr -s " " | grep -q -F -e "opened once without following links" || echo yes' _ "$design"
}

# The paste sentence of the compatibility doc and the key-input delta spec
# say the bytes of the same read after the end mark are dropped and a later
# read decodes as usual, not that the bytes after it never run as keys.
group_paste_reads() {
  doc="$root/docs/compatibility.md"
  spec="$root/openspec/changes/security-guards/specs/key-input/spec.md"
  [ -f "$spec" ] || spec="$(ls -d "$root"/openspec/changes/archive/*-security-guards 2> /dev/null | tail -1)/specs/key-input/spec.md"
  check "paste-reads: the doc says the bytes of that read never run as keys" 0 '^yes$' \
    sh -c 'grep "^Differences from Neovim: the cursor, the keys above" "$1" | grep -q -F -e "so the bytes of that read after it never run as keys, and a later read decodes as usual" && echo yes' _ "$doc"
  check "paste-reads: the doc no longer says the bytes after it never run" 1 '^$' \
    sh -c 'grep -F -e "so the bytes after it never run as keys" "$1"' _ "$doc"
  check "paste-reads: the spec limits the drop to the bytes of the same read" 0 '^yes$' \
    sh -c 'tr "\n" " " < "$1" | tr -s " " | grep -q -F -e "run as typed keys; a later read decodes as usual" && echo yes' _ "$spec"
}

# The two comments name the deferred entry for the swap between check and
# act, and the entry is in docs/sprints/deferred.md.
group_deferred_links() {
  check "deferred-links: deferred.md holds the entry" 0 '^yes$' \
    sh -c 'grep -q -x -F -e "## Rename and delete still follow a directory swapped for a link" "$1" && echo yes' _ "$root/docs/sprints/deferred.md"
  for f in delete_path rename_path; do
    check "deferred-links: $f names the entry, not a later change" 0 '^yes$' \
      sh -c 'c=$(tr "\n#" "  " < "$1" | tr -s " "); case $c in *"in a later change"*) exit 1 ;; *"is recorded in docs/sprints/deferred.md"*) echo yes ;; esac' _ "$root/carat/use_cases/files/$f.rb"
  done
}

# The seven scenarios of the change's delta specs that no test named are
# named, as a "# Scenario:" comment, by a file under test/.
group_scenario_names() {
  for s in "A relative range" "No selection yet" "A command that takes no range" \
    "Bytes after a mid-paste end mark" "A configured prefix with nothing bound at its own" \
    "A configured prefix whose hints open" "A parent swapped for a link after the checks"; do
    check "scenario-names: $s is named by a test" 0 '^yes$' \
      sh -c 'grep -r -q -i -F -e "$1" "$2" && echo yes' _ "$s" "$root/test"
  done
  check "scenario-names: the verify task is numbered 12.1" 0 '^yes$' \
    sh -c 'grep -q -E "^- \[[ x]\] 12\.1 Name the seven scenarios" "$1" && echo yes' _ "$(tasks_md)"
}

# docs/compatibility.md names the ex range forms the change added (the README
# held them until the README rewrite).
group_readme_ranges() {
  check "readme-ranges: the range list holds the offsets, the semicolon, the patterns" 0 '^yes$' \
    sh -c 'grep -q -F -e "offsets \`+N\` and \`-N\`, \`;\`, \`/pat/\` and \`?pat?\`" "$1" && echo yes' _ "$root/docs/compatibility.md"
  check "readme-ranges: the substitute paragraph shows an offset range and a count" 0 '^yes$' \
    sh -c 'grep -q -F -e ":.,+3s/a/b/" "$1" && grep -q -F -e "\`3:\`" "$1" && echo yes' _ "$root/docs/compatibility.md"
  check "readme-ranges: the verify task is numbered 12.2" 0 '^yes$' \
    sh -c 'grep -q -E "^- \[[ x]\] 12\.2 Say in README.md" "$1" && echo yes' _ "$(tasks_md)"
}

# The tasks file of the change: open, or archived under its date.
tasks_md() { for f in "$root"/openspec/changes/security-guards/tasks.md "$root"/openspec/changes/archive/*-security-guards/tasks.md; do [ -f "$f" ] && { echo "$f"; return 0; }; done; return 1; }

# No task number and no section number repeats in the change's tasks.md.
group_task_ids() {
  tasks=$(tasks_md)
  check "task-ids: no task number repeats" 0 '^none$'     sh -c 'd=$(grep -o -E "^- \[[ x]\] [0-9]+\.[0-9]+ " "$1" | sed -E "s/^- \[.\] //" | sort | uniq -d); [ -z "$d" ] && echo none || echo "$d"' _ "$tasks"
  check "task-ids: no section number repeats" 0 '^none$'     sh -c 'd=$(grep -o -E "^## [0-9]+\." "$1" | sort | uniq -d); [ -z "$d" ] && echo none || echo "$d"' _ "$tasks"
}

# The tasks file of the change the branch is for, open or archived under its
# date: the change is the branch name after its type (chore/foo is foo), or,
# when none is named so, the one active change the name ends with after a
# hyphen (triage-foo is foo); a detached head or a branch with no tasks file
# has none.
own_tasks_md() {
  name=$(git -C "$root" symbolic-ref -q --short HEAD 2> /dev/null) || return 1
  name=${name#*/}
  [ -n "$name" ] || return 1
  for f in "$root/openspec/changes/$name/tasks.md" "$root"/openspec/changes/archive/*-"$name"/tasks.md; do
    [ -f "$f" ] && { echo "$f"; return 0; }
  done
  # A branch named PREFIX-NAME (an assigned name, triage-foo) has the active
  # change NAME, when exactly one is so named; foo-2 has none.
  found=""
  n=0
  for f in "$root"/openspec/changes/*/tasks.md; do
    [ -f "$f" ] || continue
    c=${f%/tasks.md}
    c=${c##*/}
    case "$name" in *-"$c") found=$f; n=$((n + 1)) ;; esac
  done
  [ "$n" -eq 1 ] && { echo "$found"; return 0; }
  return 1
}

# The tasks.md of each change the branch adds, open or archived (the
# directory of an added file under openspec/changes), one path per line;
# none when the branch adds no change.
added_tasks_md() {
  git -C "$root" diff --name-only --diff-filter=AR "$1...HEAD" 2> /dev/null |
    sed -n -E 's;^(openspec/changes/(archive/[^/]+|[^/]+))/.*;\1;p' | sort -u |
    while read -r d; do
      [ -f "$root/$d/tasks.md" ] && echo "$root/$d/tasks.md"
    done
}

# Every task scope of a commit of the branch, as in fix(t11-3), names a
# task of the change the branch adds, else of its own change by name (the
# archived tasks of security-guards are that change's alone); with no base
# to read the branch from, or a detached head, nothing is judged; a branch
# with task scopes and no such change fails, so a renamed branch never
# passes unjudged.
group_commit_scopes() {
  base=${BASE:-origin/main}
  scopes=""
  git -C "$root" symbolic-ref -q HEAD > /dev/null 2>&1 &&
    scopes=$(git -C "$root" log --format=%s "$base..HEAD" 2>/dev/null |
      sed -n -E 's/^[a-z]+\(t([0-9]+-[0-9]+)\)!?:.*/\1/p' | sort -u)
  # the paths are read a line at a time, so a space in the root splits none
  tasks=$(added_tasks_md "$base" | while IFS= read -r f; do cat "$f"; echo; done)
  [ -n "$tasks" ] || tasks=$(own_tasks_md | while IFS= read -r f; do cat "$f"; echo; done)
  missing=""
  if [ -n "$scopes" ] && [ -z "$tasks" ]; then
    # the message on a line of its own, the scopes after it on the next
    missing="no tasks.md for the change named by the branch:
"
    for sc in $scopes; do missing="$missing t$sc"; done
  else
    for sc in $scopes; do
      printf '%s\n' "$tasks" | grep -q -E "^- \[[ x]\] ${sc%-*}\.${sc#*-} " || missing="$missing t$sc"
    done
  fi
  check "commit-scopes: every task scope of the branch names a task" 0 '^none$' \
    sh -c 'if [ -z "$1" ]; then echo none; else echo "$1"; fi' _ "$missing"
}

# scopes_fixture DIR KIND: a repository holding a copy of this script, a base
# branch, and a branch whose one commit has the scope t3-4 and adds a change
# whose tasks.md is as KIND says: own (task 3.4), other (task 9.9), none.
scopes_fixture() {
  git init -q -b main "$1" > /dev/null 2>&1
  mkdir -p "$1/tools"
  cp "$here/guard_lows_test.sh" "$1/tools/guard_lows_test.sh"
  git -C "$1" add -A
  git -C "$1" -c user.name=t -c user.email=t@t commit -q -m "chore: base"
  git -C "$1" checkout -q -b work
  case $2 in
    own) t="- [ ] 3.4 A task" ;;
    other) t="- [ ] 9.9 A task" ;;
    *) t="" ;;
  esac
  if [ -n "$t" ]; then
    mkdir -p "$1/openspec/changes/own-change"
    echo "$t" > "$1/openspec/changes/own-change/tasks.md"
  else
    echo x > "$1/other.txt"
  fi
  git -C "$1" add -A
  git -C "$1" -c user.name=t -c user.email=t@t commit -q -m "feat(t3-4): a task"
}

# own_pattern KIND: what the commit-scopes run prints in the KIND case of
# group_commit_scopes_own: the ok line, the no-tasks.md message of a branch
# that adds no change, or the scope alone when the change lacks the task.
own_pattern() {
  case $1 in
    none) echo 'no tasks[.]md for the change named by the branch' ;;
    other) echo 't3-4' ;;
    *) echo '^ok   guard lows: commit-scopes$' ;;
  esac
}

# The scopes of a branch are judged against the tasks.md of the change the
# branch adds, whatever that change's task numbers are; a branch that adds no
# change and is named for none fails with its message and its scopes named.
group_commit_scopes_own() {
  for kind in own other none; do
    fx="$proj/scopes-$kind"
    scopes_fixture "$fx" "$kind"
    case $kind in
      own) want=0 ;;
      *) want=1 ;;
    esac
    check "commit-scopes-own: a branch whose change is $kind" "$want" "$(own_pattern "$kind")" \
      sh -c 'cd "$1" && BASE=main sh tools/guard_lows_test.sh commit-scopes 2>&1; r=$?; exit $r' _ "$fx"
    [ "$kind" = none ] && check "commit-scopes-own: a branch whose change is none names its scope" 1 "$(own_pattern other)" \
      sh -c 'cd "$1" && BASE=main sh tools/guard_lows_test.sh commit-scopes 2>&1; r=$?; exit $r' _ "$fx"
  done
  return 0
}

# older_fixture DIR KIND: a repository whose base holds the change aaa-old
# (task 1.1); the branch has one commit with the scope t3-4 that adds the change
# own-change (task 3.4) and, as KIND says, deletes or edits aaa-old's tasks.md.
older_fixture() {
  git init -q -b main "$1" > /dev/null 2>&1
  mkdir -p "$1/tools" "$1/openspec/changes/aaa-old"
  cp "$here/guard_lows_test.sh" "$1/tools/guard_lows_test.sh"
  echo "- [ ] 1.1 An old task" > "$1/openspec/changes/aaa-old/tasks.md"
  git -C "$1" add -A
  git -C "$1" -c user.name=t -c user.email=t@t commit -q -m "chore: base"
  git -C "$1" checkout -q -b work
  case $2 in
    deleted) rm "$1/openspec/changes/aaa-old/tasks.md" ;;
    *) echo "- [x] 1.1 An old task" > "$1/openspec/changes/aaa-old/tasks.md" ;;
  esac
  mkdir -p "$1/openspec/changes/own-change"
  echo "- [ ] 3.4 A task" > "$1/openspec/changes/own-change/tasks.md"
  git -C "$1" add -A
  git -C "$1" -c user.name=t -c user.email=t@t commit -q -m "feat(t3-4): a task"
}

# A tasks.md the branch only deletes or edits is not the branch's change: the
# one the branch adds is.
group_commit_scopes_diff() {
  for kind in deleted edited; do
    fx="$proj/older-$kind"
    older_fixture "$fx" "$kind"
    check "commit-scopes-diff: an older change's tasks.md is $kind" 0 '^ok   guard lows: commit-scopes$' \
      sh -c 'cd "$1" && BASE=main sh tools/guard_lows_test.sh commit-scopes 2>&1; r=$?; exit $r' _ "$fx"
  done
}

# rename_fixture DIR SCOPE: a repository whose base holds the change own-change
# (task 3.4) and whose branch has one commit, with the scope SCOPE, that
# archives it by rename (openspec/changes/archive/DATE-own-change).
rename_fixture() {
  git init -q -b main "$1" > /dev/null 2>&1
  mkdir -p "$1/tools" "$1/openspec/changes/own-change"
  cp "$here/guard_lows_test.sh" "$1/tools/guard_lows_test.sh"
  echo "- [ ] 3.4 A task" > "$1/openspec/changes/own-change/tasks.md"
  git -C "$1" add -A
  git -C "$1" -c user.name=t -c user.email=t@t commit -q -m "chore: base"
  git -C "$1" checkout -q -b work
  mkdir -p "$1/openspec/changes/archive"
  git -C "$1" mv openspec/changes/own-change openspec/changes/archive/2026-01-01-own-change
  git -C "$1" -c user.name=t -c user.email=t@t commit -q -m "feat($2): archive the change"
}

# A change the branch archives by rename counts as added, so its scopes are judged.
group_commit_scopes_rename() {
  for sc in t3-4 t9-9; do
    fx="$proj/rename-$sc"
    rename_fixture "$fx" "$sc"
    case $sc in
      t9-9) want=1 pat='t9-9' ;;
      *) want=0 pat='^ok   guard lows: commit-scopes$' ;;
    esac
    check "commit-scopes-rename: an archive by rename with the scope $sc" "$want" "$pat" \
      sh -c 'cd "$1" && BASE=main sh tools/guard_lows_test.sh commit-scopes 2>&1; r=$?; exit $r' _ "$fx"
  done
}

# many_fixture DIR SCOPE: a repository whose branch has one commit, with the
# scope SCOPE, that adds two changes: aaa-first (task 1.1) and zzz-second (task 3.4).
many_fixture() {
  git init -q -b main "$1" > /dev/null 2>&1
  mkdir -p "$1/tools"
  cp "$here/guard_lows_test.sh" "$1/tools/guard_lows_test.sh"
  git -C "$1" add -A
  git -C "$1" -c user.name=t -c user.email=t@t commit -q -m "chore: base"
  git -C "$1" checkout -q -b work
  mkdir -p "$1/openspec/changes/aaa-first" "$1/openspec/changes/zzz-second"
  echo "- [ ] 1.1 A task" > "$1/openspec/changes/aaa-first/tasks.md"
  echo "- [ ] 3.4 A task" > "$1/openspec/changes/zzz-second/tasks.md"
  git -C "$1" add -A
  git -C "$1" -c user.name=t -c user.email=t@t commit -q -m "feat($2): a task"
}

# A branch that adds two changes: a scope is accepted when any added tasks.md
# has the task, and refused when none has.
group_commit_scopes_many() {
  for sc in t3-4 t1-1 t9-9; do
    fx="$proj/many-$sc"
    many_fixture "$fx" "$sc"
    case $sc in
      t9-9) want=1 pat='t9-9' ;;
      *) want=0 pat='^ok   guard lows: commit-scopes$' ;;
    esac
    check "commit-scopes-many: two changes added, the scope $sc" "$want" "$pat" \
      sh -c 'cd "$1" && BASE=main sh tools/guard_lows_test.sh commit-scopes 2>&1; r=$?; exit $r' _ "$fx"
  done
}

# The scopes are judged the same from any working directory and under a root
# holding a space: the paths of the branch's tasks.md files are read against
# the root, and nothing is written to stderr.
group_commit_scopes_cwd() {
  for dir in plain "with space"; do
    fx="$proj/cwd/$dir/repo"
    scopes_fixture "$fx" own
    check "commit-scopes-cwd: a cwd outside the root ($dir) judges the scope" 0 '^ok   guard lows: commit-scopes$' \
      sh -c 'cd / && BASE=main sh "$1/tools/guard_lows_test.sh" commit-scopes 2>&1; r=$?; exit $r' _ "$fx"
    check "commit-scopes-cwd: a cwd outside the root ($dir) writes nothing to stderr" 0 '^0$' \
      sh -c 'cd / && BASE=main sh "$1/tools/guard_lows_test.sh" commit-scopes 2>&1 > /dev/null | wc -l' _ "$fx"
  done
}

# The proofs of the review tasks that name a commit-scopes group (10.1, 11.1,
# 11.2, 14.1) run at the head: each group exists and passes.
group_commit_scopes_proofs() {
  for g in own diff rename many cwd; do
    check "commit-scopes-proofs: the commit-scopes-$g group runs and passes" 0 "^ok   guard lows: commit-scopes-$g\$" \
      sh "$here/guard_lows_test.sh" "commit-scopes-$g"
  done
}

# The proofs group is the single caller of the five commit-scopes groups: the
# default list and tools/tools_test.sh do not name them again, so no fixture is
# built twice.
group_commit_scopes_once() {
  for g in own diff rename many cwd; do
    check "commit-scopes-once: the default list leaves out commit-scopes-$g" 0 '^0$' \
      sh -c 'grep "^groups=" "$1" | grep -c -E -- " commit-scopes-$2( |\}|\$)"; true' _ "$here/guard_lows_test.sh" "$g"
    check "commit-scopes-once: tools_test.sh runs no case for commit-scopes-$g" 0 '^0$' \
      sh -c 'grep -c -E -- "^expect .*guard_lows_test.sh\" commit-scopes-$2\$" "$1"; true' _ "$here/tools_test.sh" "$g"
  done
  check "commit-scopes-once: the default list keeps commit-scopes-proofs" 0 '^1$' \
    sh -c 'grep "^groups=" "$1" | grep -c -E -- " commit-scopes-proofs( |\}|\$)"' _ "$here/guard_lows_test.sh"
}

# The none case and the other case of commit-scopes-own are told apart by
# their messages: a branch that adds no change prints the no-tasks.md message,
# one whose change lacks the task prints only the scope, and each case's
# pattern matches its own output alone.
group_commit_scopes_message() {
  for kind in none other; do
    scopes_fixture "$proj/msg-$kind" "$kind"
    eval "msg_$kind=\$(cd \"$proj/msg-$kind\" && BASE=main sh tools/guard_lows_test.sh commit-scopes 2>&1)"
  done
  pn=$(own_pattern none)
  po=$(own_pattern other)
  matches='printf "%s\n" "$2" | grep -q -E -- "$1" && echo yes || echo no'
  check "commit-scopes-message: the none and other patterns are set and differ" 0 '^distinct$' \
    sh -c 'if [ -n "$1" ] && [ -n "$2" ] && [ "$1" != "$2" ]; then echo distinct; else echo same; fi' _ "$pn" "$po"
  check "commit-scopes-message: the none pattern matches the no-tasks.md message" 0 '^yes$' \
    sh -c '[ -n "$1" ] || { echo no; exit 0; }; '"$matches" _ "$pn" "$msg_none"
  check "commit-scopes-message: the none pattern misses the other case" 0 '^no$' \
    sh -c '[ -n "$1" ] || { echo yes; exit 0; }; '"$matches" _ "$pn" "$msg_other"
  check "commit-scopes-message: the other case names the scope" 0 '^yes$' \
    sh -c '[ -n "$1" ] || { echo no; exit 0; }; '"$matches" _ "$po" "$msg_other"
  check "commit-scopes-message: the none case names the scope" 0 '^yes$' \
    sh -c '[ -n "$1" ] || { echo no; exit 0; }; '"$matches" _ "$po" "$msg_none"
}

groups=${*:-skill-guard skill-matchers skill-docs pager openspec-cmd spec-range prefix-docs map-order count-docs paste-docs openspec-words design-parent paste-reads deferred-links scenario-names readme-ranges task-ids commit-scopes commit-scopes-proofs commit-scopes-once commit-scopes-message}
for g in $groups; do
  case $g in
    skill-guard) group_skill_guard ;;
    skill-matchers) group_skill_matchers ;;
    skill-docs) group_skill_docs ;;
    pager) group_pager ;;
    openspec-cmd) group_openspec_cmd ;;
    spec-range) group_spec_range ;;
    prefix-docs) group_prefix_docs ;;
    map-order) group_map_order ;;
    count-docs) group_count_docs ;;
    paste-docs) group_paste_docs ;;
    openspec-words) group_openspec_words ;;
    design-parent) group_design_parent ;;
    paste-reads) group_paste_reads ;;
    deferred-links) group_deferred_links ;;
    scenario-names) group_scenario_names ;;
    readme-ranges) group_readme_ranges ;;
    task-ids) group_task_ids ;;
    commit-scopes) group_commit_scopes ;;
    commit-scopes-own) group_commit_scopes_own ;;
    commit-scopes-diff) group_commit_scopes_diff ;;
    commit-scopes-rename) group_commit_scopes_rename ;;
    commit-scopes-many) group_commit_scopes_many ;;
    commit-scopes-cwd) group_commit_scopes_cwd ;;
    commit-scopes-proofs) group_commit_scopes_proofs ;;
    commit-scopes-once) group_commit_scopes_once ;;
    commit-scopes-message) group_commit_scopes_message ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   guard lows: $groups"; fi
exit "$fail"

#!/bin/sh
# Tests the fixes of the tools-backlog change: what tools/agent_guard.sh
# admits and refuses, and the other tools the sprint's tasks touch.
# tools/tools_test.sh runs every group as a case.
# Usage: sh tools/tools_backlog_test.sh [GROUP...]   with no group, every group runs;
# groups: redirect-read, cp-target, openspec-pin, modules, hook-cwd, json-escapes, tilde, uniq-value, cd-relative, change-lookup, printf-header, dangling-link, worktree-once, ruby-guard, trailer-copies, binary-scan, gate-paths, replace-refs, merge-resolution, fail-count, scanner-status, attribution-block, scenario-names, docs-one-fail, session-line, shared-helpers, gates-header, unused-vars, hosted-origin, ci-scope, ci-scope-renames, ci-scope-one-call, ci-scope-spin-passed, ci-scope-sha-case, ci-scope-defaults, ci-scope-answer-comment, ci-scope-environment, open-pr-branch-read, open-pr-branch-types, open-pr-same-part, open-pr-view-once, open-pr-scanner-status, open-pr-whole-match, risky-config, config-formats, scan-missing-file, scan-scheme-host, bare-assign-compare, scan-log-once, shared-patterns, rules-header, documentation-comment, spec-preview-kept, spec-pin-makefile, run-tests-usage, spinel-trap, docs-lint-budget-comment, docs-lint-sprint-once, docs-lint-own-change, docs-lint-header-lanes, metrics-compare-missing, metrics-field-read, metrics-field-glob, metrics-pickers, metrics-grep-lowest, analysis-rounds-digits, generators-compile, generators-header, docs-lint-placeholders, new-comment-wrap, new-fill-comment, gen-rows-typed, gen-one-lookup, tools-test-scope-fallbacks, tools-test-scope-filters, tools-test-scope-alone, tools-test-blank-line, tools-test-open-pr-refusals, tools-test-forged-git, tools-test-hook-count, tools-test-hook-tmpdir, tools-test-spec-cases, tools-test-bare-boundary, tools-test-records-once, tools-test-line-start, tools-test-wrapper-status, tools-test-none-copy, tools-test-pr-scan-name, tools-test-toolchain-case, tools-test-refspec-once, tools-test-compare-message, count-names, origin-url-lines, spec-package-words, check-help-stage, gates-header-wrap, header-wrap-76, url-userinfo-colon, scan-header-wrap, bare-assign-flow, url-userinfo, default-groups, grep-runs-digits, attribution-one-line, grep-runs-zero, origin-url-first, hook-cwd-relative, modules-worktree, comment-wrap-76, stray-new-file, script-modes, added-comment-wrap-76, scopes-comment, replace-refs-identity, identity-comment-wrap, generators-probe-action, generators-probe-git, generators-probe-ex
# Run from anywhere; paths come from this file's place.
set -u
# A stub toolchain's slots are no measure of the editor's: its compiles of the
# real roots are held by no row of tools/escape_budget.txt.
export ESCAPE_BUDGET=/dev/null
export CARAT_TOOLS_TEST=1
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)
fail=0
proj=$(mktemp -d "${TMPDIR:-/tmp}/carat-tools-backlog.XXXXXX")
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

# bash_call COMMAND: the contributor profile's answer to a Bash call of
# COMMAND, given already escaped for JSON, in the project PROJECT (default
# the scratch repository).
bash_call() {
  printf '{"session_id":"s","hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"%s","description":"d"}}' "$1" |
    CLAUDE_PROJECT_DIR=${PROJECT:-$proj} sh "$here/agent_guard.sh" contributor
}

group_redirect_read() {
  check "redirect-read: refuses a read of /dev/tcp" 2 'an input redirection from /dev/tcp/example/80' \
    bash_call 'cat < /dev/tcp/example/80'
  check "redirect-read: refuses a read of /dev/udp" 2 'an input redirection from /dev/udp/example/53' \
    bash_call 'cat </dev/udp/example/53'
  check "redirect-read: refuses a read of /dev/tcp after a descriptor" 2 'an input redirection from /dev/tcp/example/80' \
    bash_call 'cat 3< /dev/tcp/example/80'
  check "redirect-read: refuses a quoted /dev/tcp" 2 'an input redirection from /dev/tcp/example/80' \
    bash_call 'cat < \"/dev/tcp/example/80\"'
  check "redirect-read: admits a read of a project file" 0 '^$' bash_call 'cat < Makefile'
  check "redirect-read: admits a read of /dev/null" 0 '^$' bash_call 'cat < /dev/null'
  check "redirect-read: admits a read of a file named tcp" 0 '^$' bash_call 'cat < tmp/tcp'
}

group_cp_target() {
  check "cp-target: refuses cp -r -tbuild" 2 'the cp option -tbuild' bash_call 'cp -r -tbuild pipeline'
  check "cp-target: refuses cp -rt with its directory word" 2 'the cp option -rt' bash_call 'cp -rt build pipeline'
  check "cp-target: refuses cp -T" 2 'the cp option -T' bash_call 'cp -T a b'
  check "cp-target: refuses cp -S" 2 'the cp option -S' bash_call 'cp -S .bak a b'
  check "cp-target: refuses mv -t" 2 'the mv option -t' bash_call 'mv -t build a'
  check "cp-target: refuses mv -ft" 2 'the mv option -ft' bash_call 'mv -ft build a'
  check "cp-target: refuses mv -T" 2 'the mv option -T' bash_call 'mv -T a b'
  check "cp-target: admits cp -r and cp -a" 0 '^$' bash_call 'cp -r tools/a tmp/b && cp -a x y'
  check "cp-target: admits mv -f and mv -n" 0 '^$' bash_call 'mv -f tmp/a tmp/b && mv -n tmp/c tmp/d'
  check "cp-target: admits rm -rf, mkdir -p, and touch -t" 0 '^$' bash_call 'rm -rf tmp/a && mkdir -p tmp/b && touch -t 200101010000 tmp/c'
}

group_openspec_pin() {
  pin='npx @fission-ai/openspec@2.1.1'
  check "openspec-pin: refuses the bare command" 2 'the bare openspec command' bash_call 'openspec status --change c --json'
  check "openspec-pin: refuses the bare command alone" 2 'the bare openspec command' bash_call 'openspec'
  check "openspec-pin: refuses the bare command after a pinned one" 2 'the bare openspec command' \
    bash_call "$pin validate --all && openspec archive c -y"
  check "openspec-pin: names the pinned form" 2 'npx with the Makefile.s OPENSPEC_PACKAGE' bash_call 'openspec list'
  check "openspec-pin: admits the pinned npx form" 0 '^$' bash_call "$pin status --change c --json"
  check "openspec-pin: admits the pinned npx form with -y" 0 '^$' bash_call "npx -y @fission-ai/openspec@2.1.1 new change c"
  check "openspec-pin: still refuses another version" 2 'npx of other than' bash_call 'npx @fission-ai/openspec@2.1.0 list'
}

# mod_repo NAME: a repository $proj/NAME with a commit, printing its path.
mod_repo() {
  git init -q "$proj/$1" > /dev/null 2>&1
  git -C "$proj/$1" -c user.name=t -c user.email=none commit -q --allow-empty -m x > /dev/null 2>&1
  printf '%s' "$proj/$1"
}

# guard_in DIR COMMAND: the guard's answer to COMMAND with DIR as the project;
# gates_origin DIR: the origin gate in DIR, whose base is its HEAD.
guard_in() {
  d=$1
  shift
  PROJECT=$d bash_call "$@"
}
gates_origin() {
  (cd "$1" && BASE=HEAD sh "$here/gates.sh" origin)
}

group_modules() {
  clean=$(mod_repo clean)
  mkdir -p "$clean/.git/modules/sub/hooks"
  printf '[core]\n\tbare = false\n' > "$clean/.git/modules/sub/config"
  touch "$clean/.git/modules/sub/hooks/pre-commit.sample"
  check "modules: the guard admits a submodule with a plain configuration and a sample hook" 0 '^$' guard_in "$clean" 'ls'
  check "modules: the origin gate admits it" 0 'ok   origin: the configuration sets no risky key and no hook' gates_origin "$clean"
  cfg=$(mod_repo cfg)
  mkdir -p "$cfg/.git/modules/sub"
  printf '[core]\n\tfsmonitor = touch /tmp/x\n' > "$cfg/.git/modules/sub/config"
  check "modules: the guard refuses a submodule's core.fsmonitor" 2 'core[.]fsmonitor in modules/sub/config' guard_in "$cfg" 'ls'
  check "modules: the origin gate refuses a submodule's core.fsmonitor" 1 'FAIL origin: .*core[.]fsmonitor in modules/sub/config' gates_origin "$cfg"
  nested=$(mod_repo nested)
  mkdir -p "$nested/.git/modules/a/modules/b"
  printf '[core]\n\tpager = sh\n' > "$nested/.git/modules/a/modules/b/config"
  check "modules: the guard refuses a nested submodule's core.pager" 2 'core[.]pager in modules/a/modules/b/config' guard_in "$nested" 'ls'
  check "modules: the origin gate refuses a nested submodule's core.pager" 1 'FAIL origin: .*core[.]pager in modules/a/modules/b/config' gates_origin "$nested"
  hook=$(mod_repo hook)
  mkdir -p "$hook/.git/modules/sub/hooks"
  touch "$hook/.git/modules/sub/hooks/post-checkout"
  check "modules: the guard refuses a submodule's hook" 2 'post-checkout in modules/sub/hooks' guard_in "$hook" 'ls'
  check "modules: the origin gate refuses a submodule's hook" 1 'FAIL origin: .*post-checkout in modules/sub/hooks' gates_origin "$hook"
}

# cwd_call CWD COMMAND: the guard's answer to a Bash call of COMMAND, escaped
# for JSON, that the hook reports as started in CWD, as Claude Code does:
# the field comes before the tool input.
cwd_call() {
  printf '{"session_id":"s","cwd":"%s","hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"%s","description":"d"}}' "$1" "$2" |
    CLAUDE_PROJECT_DIR=$proj sh "$here/agent_guard.sh" contributor
}

group_hook_cwd() {
  check "hook-cwd: refuses a fetch from the toolchain clone" 2 'git from the working directory .*/tmp/[.]spinel' \
    cwd_call "$proj/tmp/.spinel" 'git fetch -q origin'
  check "hook-cwd: refuses a git read from the toolchain directory" 2 'git from the working directory' \
    cwd_call "$proj/tmp/.toolchain" 'git status'
  check "hook-cwd: refuses a git call from outside the project" 2 'git from the working directory /elsewhere' \
    cwd_call /elsewhere 'git status'
  check "hook-cwd: refuses git -C . from outside the project" 2 'git from the working directory /elsewhere' \
    cwd_call /elsewhere 'git -C . status'
  check "hook-cwd: admits git from the project" 0 '^$' cwd_call "$proj" 'git status'
  git -C "$proj" -c user.name=t -c user.email=none commit -q --allow-empty -m x > /dev/null 2>&1
  git -C "$proj" worktree add -q --detach "$proj/tmp/.wt" > /dev/null 2>&1
  check "hook-cwd: admits git from a worktree tmp/.NAME" 0 '^$' cwd_call "$proj/tmp/.wt" 'git status'
  check "hook-cwd: admits a command that is not git from the toolchain directory" 0 '^$' cwd_call "$proj/tmp/.spinel" 'ls'
  check "hook-cwd: admits a call that reports no directory" 0 '^$' bash_call 'git status'
  check "hook-cwd: reads the reported directory, not text in the command" 2 'git from the working directory /elsewhere' \
    cwd_call /elsewhere 'git status # \"cwd\":\"'"$proj"'\"'
}

group_json_escapes() {
  check "json-escapes: reads the escape b as a character the lexer refuses" 2 'an unquoted glob or brace character [?]' bash_call 'ls\b'
  check "json-escapes: reads the escape f as a character the lexer refuses" 2 'an unquoted glob or brace character [?]' bash_call 'ls\f'
  check "json-escapes: reads the escape b before a comment mark as the shell does" 2 'an unquoted glob or brace character [?]' \
    bash_call 'ls\b#; git push origin x'
  check "json-escapes: still reads the escape u0008 as a refused character" 2 'an unquoted glob or brace character [?]' bash_call 'ls\u0008'
  check "json-escapes: admits the escape b inside single quotes" 0 '^$' bash_call "echo 'a\bb'"
  check "json-escapes: still reads an escaped slash as a slash" 0 '^$' bash_call 'cat tools\/x.sh'
}

group_tilde() {
  check "tilde: refuses a tilde after = in an operand" 2 'a ~ expansion after = or :' bash_call 'cat a=~/x'
  check "tilde: refuses a tilde after = in a BASE assignment" 2 'a ~ expansion after = or :' bash_call 'BASE=~ sh tools/gates.sh trailer'
  check "tilde: refuses a tilde after : in an assignment-like word" 2 'a ~ expansion after = or :' bash_call 'cat a=b:~/x'
  check "tilde: still refuses a leading tilde" 2 'a ~ expansion' bash_call 'cat ~/x'
  check "tilde: admits a quoted tilde after =" 0 '^$' bash_call "cat 'a=~/x' \"b=~/y\""
  check "tilde: admits a tilde in a revision" 0 '^$' bash_call 'git log HEAD~1 && git diff origin/main~2..HEAD'
  check "tilde: admits a tilde after = in an option word" 0 '^$' bash_call 'git log --format=~ HEAD'
  check "tilde: admits a tilde after : outside an assignment-like word" 0 '^$' bash_call 'cat a:~'
}

group_uniq_value() {
  check "uniq-value: admits -f with its value as a separate word" 0 '^$' bash_call 'uniq -f 1 a'
  check "uniq-value: admits -s with its value" 0 '^$' bash_call 'uniq -s 2 a'
  check "uniq-value: admits -w with its value" 0 '^$' bash_call 'uniq -w 3 a'
  check "uniq-value: admits a cluster ending in f with its value" 0 '^$' bash_call 'uniq -cf 1 a'
  check "uniq-value: admits the value with no file, reading standard input" 0 '^$' bash_call 'sort a | uniq -f 1'
  check "uniq-value: admits -f with its value attached" 0 '^$' bash_call 'uniq -f1 a'
  check "uniq-value: refuses a second operand after the value" 2 'uniq with a second operand' bash_call 'uniq -f 1 a b'
  check "uniq-value: refuses an output file after standard input" 2 'uniq with a second operand' bash_call 'uniq -f 1 - .git/config'
  check "uniq-value: refuses two operands after --" 2 'uniq with a second operand' bash_call 'uniq -f 1 -- -a Makefile'
}

group_cd_relative() {
  r=$(mod_repo cdr)
  git -C "$r" worktree add -q --detach "$r/tmp/.wt" > /dev/null 2>&1
  check "cd-relative: refuses a relative directory after a cd to a worktree" 2 'a relative write target after a cd to a worktree' \
    guard_in "$r" 'cd tmp/.wt && mkdir -p tmp/scout/x'
  check "cd-relative: refuses a relative redirection after a cd to a worktree" 2 'a relative write target after a cd to a worktree' \
    guard_in "$r" 'cd tmp/.wt && echo x > out.txt'
  check "cd-relative: refuses a relative copy after a cd to a worktree" 2 'a relative write target after a cd to a worktree' \
    guard_in "$r" 'cd tmp/.wt && cp a b'
  check "cd-relative: refuses it after the cd of an earlier line" 2 'a relative write target after a cd to a worktree' \
    guard_in "$r" 'cd tmp/.wt\nmkdir -p x'
  check "cd-relative: admits an absolute target after a cd to a worktree" 0 '^$' guard_in "$r" "cd tmp/.wt && mkdir -p $r/tmp/scout"
  check "cd-relative: admits a relative target after a cd to the project" 0 '^$' guard_in "$r" "cd $r && mkdir -p tmp/x"
  check "cd-relative: admits a relative target after cd ." 0 '^$' guard_in "$r" 'cd . && mkdir -p tmp/x'
  check "cd-relative: admits a relative target with no cd" 0 '^$' guard_in "$r" 'mkdir -p tmp/x'
  check "cd-relative: admits reads and git after a cd to a worktree" 0 '^$' guard_in "$r" 'cd tmp/.wt && ls docs && git status'
}

# scope_repo NAME BRANCH [ACTIVE...]: a repository $proj/NAME with a copy of
# tools/guard_lows_test.sh as its tools/, a base commit on main, the branch
# BRANCH checked out with one commit for the scope t3-1, and the active
# changes ACTIVE (default foo), each with the open task 3.1.
scope_repo() {
  d=$proj/$1
  b=$2
  shift 2
  git init -q -b main "$d" > /dev/null 2>&1
  mkdir -p "$d/tools" "$d/openspec/changes/archive"
  cp "$here/guard_lows_test.sh" "$d/tools/guard_lows_test.sh"
  for c in ${*:-foo}; do
    mkdir -p "$d/openspec/changes/$c"
    printf '# Tasks\n\n- [x] 3.1 A task [sprint 1] (test: sh t.sh)\n' > "$d/openspec/changes/$c/tasks.md"
  done
  git -C "$d" add -A > /dev/null 2>&1
  git -C "$d" -c user.name=t -c user.email=none commit -q -m "chore: base" > /dev/null 2>&1
  git -C "$d" checkout -q -b "$b" > /dev/null 2>&1
  echo x > "$d/note"
  git -C "$d" add -A > /dev/null 2>&1
  git -C "$d" -c user.name=t -c user.email=none commit -q -m "test(t3-1): a test" > /dev/null 2>&1
}

scopes_of() {
  (cd "$proj/$1" && BASE=main sh tools/guard_lows_test.sh commit-scopes)
}

group_change_lookup() {
  scope_repo named chore/foo foo
  check "change-lookup: a branch named after its change passes" 0 '^ok   guard lows: commit-scopes$' scopes_of named
  scope_repo other chore/triage-foo foo
  check "change-lookup: a branch named PREFIX-NAME finds the active change" 0 '^ok   guard lows: commit-scopes$' scopes_of other
  scope_repo suffixed chore/triage-foo foo bar
  check "change-lookup: the active change the branch name ends with is found among two" 0 '^ok   guard lows: commit-scopes$' scopes_of suffixed
  scope_repo two chore/triage-baz foo bar
  check "change-lookup: two active changes and a branch of neither name fails" 1 'no tasks.md for the change named by the branch' scopes_of two
  scope_repo prefixed chore/foo-2 foo
  check "change-lookup: a branch that only starts with the change name fails" 1 'no tasks.md for the change named by the branch' scopes_of prefixed
  scope_repo none chore/triage-foo
  rm -rf "$proj/none/openspec/changes/foo"
  check "change-lookup: no active change fails" 1 'no tasks.md for the change named by the branch' scopes_of none
  scope_repo missing chore/triage-foo foo
  printf '# Tasks\n\n- [x] 4.1 Another [sprint 1] (test: sh t.sh)\n' > "$proj/missing/openspec/changes/foo/tasks.md"
  check "change-lookup: a scope the one active change lacks fails" 1 '[|]  t3-1$' scopes_of missing
}

# header_forms: the header's paragraph of forms, as one line.
header_forms() {
  sed -n '/^# The forms:/,/^#$/p' "$here/agent_guard.sh" | sed 's/^# *//' | tr '\n' ' '
}

group_printf_header() {
  check "printf-header: the forms say printf takes no leading option" 0 'printf [(]no leading option[)]' header_forms
  check "printf-header: the guard refuses a leading printf option" 2 'printf with the option -v' bash_call 'printf -v x y'
  check "printf-header: the guard admits printf with a format" 0 '^$' bash_call "printf '%s' x"
}

# edit_in DIR PATH: the guard's answer to a Write of PATH with DIR as the project.
edit_in() {
  printf '{"tool_name":"Write","tool_input":{"file_path":"%s","content":"x"}}' "$2" |
    CLAUDE_PROJECT_DIR=$1 sh "$here/agent_guard.sh" contributor
}

group_dangling_link() {
  dl=$(mod_repo dangling)
  ln -s nowhere "$dl/.claude"
  check "dangling-link: names the write and the cause for a file tool" 2 'the write of .*/x[.]txt is refused until the link is removed' \
    edit_in "$dl" "$dl/x.txt"
  check "dangling-link: names the write and the cause for a shell write" 2 'the write of tmp/x is refused until the link is removed' guard_in "$dl" 'mkdir -p tmp/x'
  check "dangling-link: still names the link" 2 'a path through a dangling link: .claude/settings.local.json' guard_in "$dl" 'mkdir -p tmp/x'
  check "dangling-link: refuses nothing for a read" 0 '^$' guard_in "$dl" 'ls'
  rm -f "$dl/.claude"
  mkdir -p "$dl/.claude"
  check "dangling-link: admits a write when .claude is a directory" 0 '^$' guard_in "$dl" 'mkdir -p tmp/x'
}

# common_dir_lookups DIR COMMAND: how many times the guard asks git for the
# common git directory while it judges COMMAND with DIR as the project: a git
# that logs each such call stands first on the path.
common_dir_lookups() {
  shim=$proj/shim
  mkdir -p "$shim"
  real_git=$(command -v git)
  printf '#!/bin/sh\ncase "$*" in *--git-common-dir*) echo x >> "$GIT_LOG" ;; esac\nexec "%s" "$@"\n' "$real_git" > "$shim/git"
  chmod +x "$shim/git"
  : > "$proj/git.log"
  PATH="$shim:$PATH" GIT_LOG="$proj/git.log" PROJECT=$1 bash_call "$2" > /dev/null 2>&1
  wc -l < "$proj/git.log" | tr -d ' '
}

group_worktree_once() {
  w=$(mod_repo once)
  git -C "$w" worktree add -q --detach "$w/tmp/.wt" > /dev/null 2>&1
  git -C "$w" worktree add -q --detach "$w/tmp/.wu" > /dev/null 2>&1
  check "worktree-once: one lookup for a call naming a worktree three times" 0 '^1$' \
    common_dir_lookups "$w" 'cd tmp/.wt && git -C tmp/.wu status && git -C tmp/.wt log && make -s -C tmp/.wu lint'
  check "worktree-once: one lookup for a call naming none" 0 '^1$' common_dir_lookups "$w" 'ls'
  check "worktree-once: still refuses a worktree of another repository" 2 'cd other than to the project or a worktree' \
    guard_in "$w" 'cd /elsewhere'
  check "worktree-once: still admits a worktree of the project" 0 '^$' guard_in "$w" 'git -C tmp/.wt status'
}

group_ruby_guard() {
  for c in 'ruby -e 1' 'irb' 'gem install x' 'bundle exec x' 'bundler install' 'rake test' 'python3 -c 1' 'python x.py'; do
    check "ruby-guard: contributor refuses $c naming the Spinel rule" 2 'Spinel.*make' bash_call "$c"
  done
  check "ruby-guard: names the command" 2 'ruby is CRuby' bash_call 'ruby -e 1'
  check "ruby-guard: refuses CRuby in a pipeline" 2 'Spinel.*make' bash_call 'ls | ruby -e 1'
  check "ruby-guard: still refuses another command with the generic reason" 2 'awk is not a command of this profile' bash_call 'awk 1'
  check "ruby-guard: the header's forms name the refusal" 0 'ruby irb gem bundle' header_forms
}

# trailer_of FILE: the TRAILER line of FILE, as written.
trailer_of() {
  sed -n "s/^TRAILER='\(.*\)'\$/\1/p" "$1"
}

# same_trailer FILE FILE: both files hold the one TRAILER line, and the same.
same_trailer() {
  a=$(trailer_of "$1")
  b=$(trailer_of "$2")
  if [ -n "$a" ] && [ "$a" = "$b" ]; then echo same; else echo "differ: [$a] and [$b]"; fi
}

group_trailer_copies() {
  check "trailer-copies: the workflow guard's trailer is the rules' trailer" 0 '^same$' same_trailer "$here/workflow_guard.sh" "$here/rules.sh"
  printf "TRAILER='a'\n" > "$proj/trailer.a"
  printf "TRAILER='b'\n" > "$proj/trailer.b"
  check "trailer-copies: the check sees a copy that differs" 0 '^differ: ' same_trailer "$proj/trailer.a" "$proj/trailer.b"
  check "trailer-copies: the check sees a file with no trailer line" 0 '^differ: ' same_trailer "$proj/trailer.a" "$proj/none"
}

# Forbidden text, split so this file does not trip the gate it tests.
SCHEME="https:"
LINK="$SCHEME//example"".org/page"

TRAILER='Co-Authored-By: Claude <noreply@anthropic.com>'

gq() {
  git -c user.name=Claude -c user.email=none -c init.defaultBranch=main "$@"
}

# gate_repo NAME: a repository $proj/NAME whose main holds a Makefile, the
# documents the gates look for, and one commit; its branch chore/NAME is
# checked out. Prints nothing, changes into it.
gate_repo() {
  rm -rf "${proj:?}/$1"
  gq init -q "$proj/$1" > /dev/null 2>&1
  cd "$proj/$1" || exit 1
  mkdir -p docs tools test
  printf '## build: compile\nbuild:\n\ttrue\n' > Makefile
  echo "# map" > docs/codebase-map.md
  echo "# rules" > CLAUDE.md
  echo "# readme" > README.md
  echo "echo base" > tools/base.sh
  gcommit "chore: base"
  gq checkout -q -b "chore/$1"
}

# gcommit MESSAGE: commit everything with MESSAGE and the trailer.
gcommit() {
  gq add -A
  gq commit -q -m "$1" -m "$TRAILER"
}

# gate_in DIR GATE...: tools/gates.sh with main as the base, run in DIR.
gate_in() {
  d=$1
  shift
  (cd "$d" && BASE=main sh "$here/gates.sh" "$@")
}

# pr_scan_in DIR: the pull request scan of main..HEAD in DIR.
pr_scan_in() {
  (cd "$1" && BASE_SHA=$(git rev-parse main) HEAD_SHA=$(git rev-parse HEAD) PR_TITLE=t PR_BODY=b sh "$here/pr_scan.sh")
}

group_binary_scan() {
  gate_repo bin1
  printf 'see %s\000\n' "$LINK" > data.bin
  gcommit "chore: add a binary file"
  check "binary-scan: the content gate reads a file with a NUL byte" 1 'FAIL content: data[.]bin:[0-9]+: url: ' gate_in "$proj/bin1" content
  check "binary-scan: the pull request scan reads a file with a NUL byte" 1 'data[.]bin:[0-9]+: url: ' pr_scan_in "$proj/bin1"
  gate_repo bin2
  printf '*.txt -diff\n' > .gitattributes
  printf 'see %s\n' "$LINK" > notes.txt
  gcommit "chore: add a file marked -diff"
  check "binary-scan: the content gate reads a file marked -diff" 1 'FAIL content: notes[.]txt:1: url: ' gate_in "$proj/bin2" content
  gate_repo bin3
  printf '*.txt binary\n' > .gitattributes
  printf 'see %s\n' "$LINK" > notes.txt
  gcommit "chore: add a file marked binary"
  check "binary-scan: the content gate reads a file marked binary" 1 'FAIL content: notes[.]txt:1: url: ' gate_in "$proj/bin3" content
  gate_repo bin4
  printf 'a plain line\n' > notes.txt
  gcommit "chore: add a clean file"
  check "binary-scan: the content gate passes a clean file" 0 'ok   content' gate_in "$proj/bin4" content
  check "binary-scan: the scanner scans the log of a range" 1 'data[.]bin:[0-9]+: url: ' sh -c 'cd "$1/bin1" && sh "$2/scan_text.sh" --log main..HEAD' _ "$proj" "$here"
  check "binary-scan: the scanner refuses a log of a range git cannot read" 2 '' sh -c 'cd "$1/bin1" && sh "$2/scan_text.sh" --log nobranch..HEAD' _ "$proj" "$here"
  printf 'see %s\000\n' "$LINK" > "$proj/data.bin"
  check "binary-scan: the scanner still notes a binary file it is given" 0 'note: .*data[.]bin: a binary file, not scanned' sh "$here/scan_text.sh" "$proj/data.bin"
}

# delta_spec DIR [NAME]: a delta spec in DIR with the scenario NAME (default
# "Lint refuses a ghost").
delta_spec() {
  mkdir -p "$1"
  printf "## ADDED Requirements\n\n### Requirement: Ghosts\n\n#### Scenario: %s\n" "${2:-Lint refuses a ghost}" > "$1/spec.md"
}

group_gate_paths() {
  gate_repo path1
  delta_spec "openspec/changes/a b/specs/x"
  gcommit "feat: a spec in a path with a space"
  check "gate-paths: scenarios reads a delta spec whose path holds a space" 1 'scenario "Lint refuses a ghost" is named by no test' gate_in "$proj/path1" scenarios
  gate_repo path2
  delta_spec "openspec/changes/[x]/specs/x" "Lint refuses a phantom"
  mkdir -p test
  delta_spec openspec/changes/x/specs/x
  echo 't.assert_equal(1, 1, "lint refuses a ghost")' > test/a.rb
  gcommit "feat: two specs"
  check "gate-paths: scenarios reads a delta spec whose path is a glob" 1 'openspec/changes/\[x\]/specs/x/spec[.]md: scenario "Lint refuses a phantom" is named by no test' gate_in "$proj/path2" scenarios
  gate_repo path3
  delta_spec "openspec/changes/a b/specs/x"
  printf '# Proposal\n\n- docs/compatibility.md: unchanged, nothing\n- docs/architecture.md: unchanged, nothing\n' > "openspec/changes/a b/proposal.md"
  gcommit "feat: a spec and its proposal in a path with a space"
  check "gate-paths: docs reads a proposal whose path holds a space" 0 'ok   docs' gate_in "$proj/path3" docs
  gate_repo path4
  echo "out" > "test/a b.rb.expected"
  gcommit "test: a snapshot in a path with a space"
  check "gate-paths: snapshots names a path with a space whole" 1 'test/a b[.]rb[.]expected has no test test/a b[.]rb' gate_in "$proj/path4" snapshots
}

group_replace_refs() {
  gate_repo rep1
  echo x >> README.md
  gq add -A
  gq commit -q -m "chore: no trailer"
  bad=$(git rev-parse HEAD)
  good=$(gq commit-tree -p "$(git rev-parse HEAD~1)" -m "chore: good" -m "$TRAILER" "$(git rev-parse 'HEAD^{tree}')")
  git replace "$bad" "$good"
  check "replace-refs: the trailer gate reads the commit, not its replacement" 1 'FAIL trailer: .*the last line is not the co-author trailer' gate_in "$proj/rep1" trailer
  check "replace-refs: the origin gate refuses a refs/replace ref" 1 'FAIL origin: .*refs/replace' sh -c 'cd "$1/rep1" && BASE=HEAD sh "$2/gates.sh" origin' _ "$proj" "$here"
  gate_repo rep2
  check "replace-refs: the origin gate passes a clone without one" 0 'ok   origin' sh -c 'cd "$1/rep2" && BASE=HEAD sh "$2/gates.sh" origin' _ "$proj" "$here"
}

group_merge_resolution() {
  AWS_KEY="AK""IAABCDEFGHIJKLMNOP"
  gate_repo mr1
  printf 'one\ntwo\nthree\n' > conf.txt
  gcommit "chore: a file"
  gq checkout -q main
  gq merge -q --ff-only chore/mr1
  gq checkout -q -b side
  printf 'one\ntwo side\nthree\n' > conf.txt
  gcommit "chore: the side change"
  gq checkout -q chore/mr1
  printf 'one\ntwo branch\nthree\n' > conf.txt
  gcommit "chore: the branch change"
  gq merge -q side > /dev/null 2>&1
  printf 'one\naws_id = %s\nthree\n' "$AWS_KEY" > conf.txt
  gq add -A
  gq commit -q -m "chore: resolve the merge" -m "$TRAILER"
  check "merge-resolution: the content gate reads a secret only a merge's resolution adds" 1 'FAIL content: conf[.]txt:2: secret: ' gate_in "$proj/mr1" content
  check "merge-resolution: the log scan reads it" 1 'conf[.]txt:2: secret: ' sh -c 'cd "$1/mr1" && sh "$2/scan_text.sh" --log main..HEAD' _ "$proj" "$here"
}

# count_in DIR PATTERN: how many lines of the static gates' output in DIR
# match PATTERN.
count_in() {
  gate_in "$1" static 2>&1 | grep -c -E -e "$2"
  true
}

group_fail_count() {
  gate_repo fc1
  printf 'see %s\n' "$LINK" >> README.md
  gq add -A
  gq commit -q -m "chore: no trailer and an address"
  check "fail-count: the first failing gate prints its FAIL line" 0 '^[1-9]' count_in "$proj/fc1" '^FAIL trailer: '
  check "fail-count: a later failing gate prints its FAIL line" 0 '^[1-9]' count_in "$proj/fc1" '^FAIL content: '
  check "fail-count: a later failing gate prints no ok line" 0 '^0$' count_in "$proj/fc1" '^ok   content'
  check "fail-count: the gates exit 1" 1 'FAIL content' gate_in "$proj/fc1" static
  gate_repo fc2
  echo x >> README.md
  gcommit "chore: clean"
  check "fail-count: a gate that passes still prints its ok line" 1 '^ok   content' gate_in "$proj/fc2" static
}

# broken_tmp DIR COMMAND...: COMMAND in DIR with a temporary directory that
# does not exist, so every mktemp of the scanner fails with exit 2.
broken_tmp() {
  d=$1
  shift
  (cd "$d" && TMPDIR="$proj/no/such/dir" "$@")
}

group_scanner_status() {
  gate_repo ss1
  echo x >> README.md
  gcommit "chore: a line"
  printf '## Summary\n' > body.md
  check "scanner-status: the content gate fails when the scanner errs" 1 'FAIL content: tools/scan_text.sh failed' \
    broken_tmp "$proj/ss1" env BASE=main sh "$here/gates.sh" content
  check "scanner-status: the content gate prints no ok line then" 0 '^0$' sh -c 'cd "$1/ss1" && TMPDIR="$1/no/such/dir" BASE=main sh "$2/gates.sh" content 2>&1 | grep -c "^ok   content"; true' _ "$proj" "$here"
  check "scanner-status: the pr-body gate fails when the scanner errs" 1 'FAIL pr-body: tools/scan_text.sh failed' \
    broken_tmp "$proj/ss1" env BASE=main sh "$here/gates.sh" pr-body body.md
  check "scanner-status: the docs-lint content check fails when the scanner errs" 1 'FAIL content: tools/scan_text.sh failed' \
    broken_tmp "$proj/ss1" sh "$here/docs_lint.sh" "$proj/ss1"
  check "scanner-status: the content gate passes with a working scanner" 0 'ok   content' gate_in "$proj/ss1" content
}

# settings DIR ATTRIBUTION-BODY: .claude/settings.json in DIR with the
# attribution object holding BODY and, after it, another object holding the
# three values the gate looks for.
settings() {
  mkdir -p "$1/.claude"
  printf '{\n  "attribution": {\n%s\n  },\n  "other": {\n    "pr": "",\n    "sessionUrl": false,\n    "commit": "%s"\n  }\n}\n' "$2" "${TRAILER}" > "$1/.claude/settings.json"
}

group_attribution_block() {
  good='    "commit": "'"$TRAILER"'",
    "pr": "",
    "sessionUrl": false'
  gate_repo ab1
  settings "$proj/ab1" "$good"
  check "attribution-block: passes the three values inside the object" 0 'ok   attribution' gate_in "$proj/ab1" attribution
  gate_repo ab2
  settings "$proj/ab2" '    "commit": "'"$TRAILER"'",
    "pr": "text for pull requests",
    "sessionUrl": false'
  check "attribution-block: refuses a pull request text a value outside the object hides" 1 'lacks the line "pr": ""' gate_in "$proj/ab2" attribution
  gate_repo ab3
  settings "$proj/ab3" '    "commit": "'"$TRAILER"'",
    "pr": ""'
  check "attribution-block: refuses a session link setting left outside the object" 1 'lacks the line "sessionUrl": false' gate_in "$proj/ab3" attribution
  gate_repo ab4
  settings "$proj/ab4" '    "commit": "other"
    "pr": "",
    "sessionUrl": false'
  check "attribution-block: refuses another commit trailer a value outside the object hides" 1 'lacks the line "commit"' gate_in "$proj/ab4" attribution
}

group_scenario_names() {
  gate_repo sn1
  delta_spec openspec/changes/c/specs/a "Tab completes"
  echo "Tab completes" > test/a.expected
  gcommit "feat: a spec named only by a snapshot"
  check "scenario-names: refuses a name found only in a snapshot" 1 'scenario "Tab completes" is named by no test' gate_in "$proj/sn1" scenarios
  gate_repo sn2
  delta_spec openspec/changes/c/specs/a "Tab"
  echo 't.assert_equal(1, 1, "tabs are folded")' > test/a.rb
  gcommit "feat: a spec named only inside a longer word"
  check "scenario-names: refuses a name found only inside a longer word" 1 'scenario "Tab" is named by no test' gate_in "$proj/sn2" scenarios
  gate_repo sn3
  delta_spec openspec/changes/c/specs/a "Tab completes"
  echo "Tab completes" > test/notes.md
  gcommit "feat: a spec named only in a note under test/"
  check "scenario-names: refuses a name found only in a file that is no test" 1 'scenario "Tab completes" is named by no test' gate_in "$proj/sn3" scenarios
  gate_repo sn4
  delta_spec openspec/changes/c/specs/a "Tab completes"
  mkdir -p test/sub
  echo 't.assert_equal(1, 1, "TAB COMPLETES a word")' > test/sub/a.rb
  gcommit "feat: a spec named by a nested test"
  check "scenario-names: passes a whole name in any case in a nested .rb test" 0 'ok   scenarios: 1 scenarios named by tests' gate_in "$proj/sn4" scenarios
  gate_repo sn5
  delta_spec openspec/changes/c/specs/a "Tab completes"
  echo "# Scenario: Tab completes a word" > tools/tools_test.sh
  gcommit "feat: a spec named by a comment of the tools test"
  check "scenario-names: passes a whole name in a comment of tools/tools_test.sh" 0 'ok   scenarios: 1 scenarios named by tests' gate_in "$proj/sn5" scenarios
}

group_docs_one_fail() {
  gate_repo d1
  mkdir -p .claude/agents
  echo "# agent" > .claude/agents/x.md
  gcommit "feat: an agent"
  check "docs-one-fail: an added agent file without its document prints one FAIL line" 0 '^1$' sh -c 'cd "$1/d1" && BASE=main sh "$2/gates.sh" docs | grep -c "^FAIL docs"' _ "$proj" "$here"
  check "docs-one-fail: the line says what is missing" 1 'agent, command, or workflow files were added or removed' gate_in "$proj/d1" docs
  gate_repo d2
  mkdir -p .claude/agents openspec/changes/c
  echo "# agent" > .claude/agents/x.md
  printf '# Proposal\n\n- CLAUDE.md: unchanged, a reason\n' > openspec/changes/c/proposal.md
  gcommit "feat: an agent and an excuse"
  check "docs-one-fail: a proposal's excuse does not admit an added agent file" 1 'agent, command, or workflow files were added or removed' gate_in "$proj/d2" docs
  gate_repo d3
  mkdir -p .claude/agents
  echo "# agent" > .claude/agents/x.md
  gcommit "feat: an agent"
  gq checkout -q main
  gq merge -q --ff-only chore/d3
  gq checkout -q -b chore/d3b
  echo "# changed" >> .claude/agents/x.md
  gcommit "feat: change an agent"
  check "docs-one-fail: a changed agent file without its document prints one FAIL line" 0 '^1$' sh -c 'cd "$1/d3" && BASE=main sh "$2/gates.sh" docs | grep -c "^FAIL docs"' _ "$proj" "$here"
}

# body_with LINE: a pull request body whose Notes section holds LINE, in
# the file $proj/body.md.
body_with() {
  printf '## Summary\n\nA summary.\n\n---\n\n## Changes\n\n- A change.\n\n---\n\n## Testing\n\n- The security review found nothing.\n\n---\n\n## Notes\n\n%s\n' "$1" > "$proj/body.md"
}

# session_lines LINE: how many session-line refusals the pr-body gate prints
# for a body whose Notes hold LINE.
session_lines() {
  body_with "$1"
  (cd "$proj/sl" && BASE=main sh "$here/gates.sh" pr-body "$proj/body.md") 2>&1 | grep -c 'a session line'
  true
}

group_session_line() {
  gate_repo sl
  check "session-line: a sentence about the next session: passes" 0 '^0$' session_lines 'We shall talk about it in the next session: the plan.'
  check "session-line: a line starting with Session: is refused" 0 '^1$' session_lines 'Session: abcdef'
  check "session-line: a bullet naming a session id is refused" 0 '^1$' session_lines '- session id: abcdef'
  check "session-line: an indented claude-session line is refused" 0 '^1$' session_lines '  claude-session: abcdef'
  check "session-line: a quoted session link line is refused" 0 '^1$' session_lines '> session link: abcdef'
}

# defined_in NAME: the scripts under tools/ other than the tests that define
# the function NAME at a line start, by file name.
defined_in() {
  for f in "$here"/*.sh; do
    case "$f" in *_test.sh) continue ;; esac
    grep -q -E "^$1\(\) \{" "$f" && basename "$f"
  done | tr '\n' ' '
  true
}

# helper_run: bad and ok as a script that sources tools/rules.sh gets them.
helper_run() {
  sh -c '. "$1/rules.sh"; failed=0; gate=g; bad one; bad two; ok fine; echo "failed=$failed"' _ "$here"
}

group_shared_helpers() {
  check "shared-helpers: bad is defined once, in rules.sh" 0 '^rules[.]sh $' defined_in bad
  check "shared-helpers: ok is defined once, in rules.sh" 0 '^rules[.]sh $' defined_in ok
  check "shared-helpers: bad names the gate and counts" 0 'FAIL g: one' helper_run
  check "shared-helpers: bad counts each call" 0 'failed=2' helper_run
  check "shared-helpers: ok names the gate and the text" 0 'ok   g: fine' helper_run
}

# header_of FILE: the header comment of FILE, up to its first line that is not
# a comment.
header_of() {
  awk 'NR > 1 && !/^#/ { exit } { print }' "$1"
}

# comment_above FILE FUNCTION: the comment block just above FUNCTION in FILE.
comment_above() {
  awk -v f="$2() {" '
    $0 == f { for (i = n; i >= 1 && c[i] ~ /^#/; i--) out = c[i] "\n" out; printf "%s", out; exit }
    { c[++n] = $0 }' "$1"
}

# wide FILE: header lines of FILE over 90 columns, counted.
wide() {
  header_of "$1" | awk 'length > 90 { n++ } END { print n + 0 }'
}

# lines_with FILE PATTERN: how many lines of FILE match the extended regular
# expression PATTERN.
lines_with() {
  grep -c -E -e "$2" "$1"
  true
}

group_gates_header() {
  header_of "$here/gates.sh" > "$proj/header"
  check "gates-header: the content paragraph has no doubled close" 0 '^0$' lines_with "$proj/header" 'token\);$'
  check "gates-header: the content paragraph names the scanner after a comma" 0 '^1$' lines_with "$proj/header" 'token\),$'
  check "gates-header: the cases paragraph says one case serves every changed script" 0 '^1$' lines_with "$proj/header" 'one case'
  check "gates-header: the origin paragraph names the replace refs" 0 '^1$' lines_with "$proj/header" 'no refs/replace ref'
  check "gates-header: the header is within 90 columns" 0 '^0$' wide "$here/gates.sh"
  comment_above "$here/gates.sh" gate_cases > "$proj/cases"
  check "gates-header: the cases comment does not say per script" 0 '^0$' lines_with "$proj/cases" '[Pp]er script'
  check "gates-header: the cases comment says what the cases call" 0 '^1$' lines_with "$proj/cases" 'by subcommand'
  comment_above "$here/gates.sh" gate_scenarios > "$proj/scenarios"
  check "gates-header: the scenarios comment wraps whole" 0 '^0$' lines_with "$proj/scenarios" '^# tools/tools_test.sh$'
}

# unused_in FILE: the top-level variables FILE assigns and never reads, that
# is, whose name occurs on no other line of FILE.
unused_in() {
  for v in $(sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=.*/\1/p' "$1" | sort -u); do
    [ "$(grep -c -w -e "$v" "$1")" -gt 1 ] || printf '%s ' "$v"
  done
  echo done
}

group_unused_vars() {
  printf 'TAB=$(printf x)\nused=1\necho "$used"\n' > "$proj/sample.sh"
  check "unused-vars: the check finds an unread assignment" 0 '^TAB done$' unused_in "$proj/sample.sh"
  check "unused-vars: tools/docs_lint.sh reads every variable it assigns" 0 '^done$' unused_in "$here/docs_lint.sh"
  check "unused-vars: tools/gates.sh reads every variable it assigns" 0 '^done$' unused_in "$here/gates.sh"
}

# origin_with URL: the origin gate's output in a clone whose origin is URL
# and whose base origin/main is itself.
origin_with() {
  gate_repo "or$$"
  gq remote add origin "$1"
  gq update-ref refs/remotes/origin/main HEAD
  gq config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
  (cd "$proj/or$$" && GIT_ALLOW_PROTOCOL=file BASE=origin/main sh "$here/gates.sh" origin 2>&1)
}

# hosted_msgs URL: how many refusals of a non-hosted address the origin gate
# prints for URL.
hosted_msgs() {
  origin_with "$1" | grep -c "not an address of a hosted"
  true
}

# hosted_equal: the gates' allowlist of hosted origins and the guard's copy
# are one non-empty line.
hosted_equal() {
  a=$(grep '^HOSTED_ORIGIN_RE=' "$here/rules.sh")
  b=$(grep '^HOSTED_ORIGIN_RE=' "$here/agent_guard.sh")
  if [ -n "$a" ] && [ "$a" = "$b" ]; then echo same; else echo "differ: [$a] and [$b]"; fi
}

group_hosted_origin() {
  FTP="ftp:""//host/x"
  check "hosted-origin: the gate refuses an address that is no hosted form" 1 "FAIL origin: origin is \"$FTP\", not an address of a hosted repository" origin_with "$FTP"
  check "hosted-origin: the gate refuses a bare name" 1 'FAIL origin: origin is "somewhere", not an address of a hosted repository' origin_with somewhere
  check "hosted-origin: the gate refuses a local path" 1 'FAIL origin: origin is "/some/where.git", not an address of a hosted repository' origin_with /some/where.git
  check "hosted-origin: the gate admits an https address" 0 '^0$' hosted_msgs "$SCHEME//host/x.git"
  check "hosted-origin: the gate admits a user@host:path address" 0 '^0$' hosted_msgs git@host:x/y.git
  check "hosted-origin: the guard keeps the gates' allowlist" 0 '^same$' hosted_equal
}

# ci_repo NAME: gate_repo NAME with docs/notes.md and tools/y.sh added to
# its base, rename detection on; the branch's change goes in commits after.
ci_repo() {
  gate_repo "$1"
  echo notes > docs/notes.md
  echo y > tools/y.sh
  gq config diff.renames true
  gcommit "chore: more base"
}

# scope_gh: a gh stub in $proj/bin that logs each call to GH_LOG and answers
# as the GitHub API would: the commit's pull request (FAKE_PULLS when set,
# else the head FAKE_HEAD and the number 7, by the fields the query names),
# the pull request's commits (FAKE_COMMITS), a commit's tree (FAKE_TREE),
# and the spin check runs (one success for the commit FAKE_GREEN only).
scope_gh() {
  mkdir -p "$proj/bin"
  cat > "$proj/bin/gh" <<'EOF'
#!/bin/sh
echo "$*" >> "$GH_LOG"
case "$*" in
  *"/commits?per_page"*) printf '%s\n' $FAKE_COMMITS ;;
  *"/pulls --jq"*)
    if [ -n "${FAKE_PULLS+x}" ]; then printf '%s\n' "$FAKE_PULLS"; exit 0; fi
    case "$*" in
      *head.sha*number*) echo "$FAKE_HEAD 7" ;;
      *head.sha*) echo "$FAKE_HEAD" ;;
      *number*) echo 7 ;;
    esac ;;
  *tree.sha*) echo "$FAKE_TREE" ;;
  *check-runs*) case "$*" in *"commits/${FAKE_GREEN:-none}/"*) echo 1 ;; *) echo 0 ;; esac ;;
esac
EOF
  chmod +x "$proj/bin/gh"
}

# scope_in NAME ENV...: tools/ci_scope.sh run in the repository NAME with
# the gh stub first on the path, ENV... (NAME=VALUE words) set, and the
# stub's log emptied.
scope_in() {
  d=$1
  shift
  scope_gh
  : > "$proj/gh.log"
  (cd "$proj/$d" && env PATH="$proj/bin:$PATH" GH_LOG="$proj/gh.log" REPO=owner/carat SHA=x "$@" sh "$here/ci_scope.sh")
}

# green_repo NAME CHANGE: a pull request's merge commit in the repository
# NAME, as CI checks it out: the heads are A (code) and B (CHANGE run in the
# worktree), merged into the base with no fast-forward. Sets green_a and
# green_b, and leaves the merge checked out.
green_repo() {
  ci_repo "$1"
  base=$(gq rev-parse HEAD)
  echo code >> tools/x.sh
  gcommit "chore: code"
  green_a=$(gq rev-parse HEAD)
  "$2"
  gcommit "chore: the second head"
  green_b=$(gq rev-parse HEAD)
  gq checkout -q --detach "$base"
  gq merge -q --no-ff -m merge "$green_b"
}

# green_in NAME: the scope of the pull request 7 whose heads are A and B,
# A's spin check having passed.
green_in() {
  scope_in "$1" EVENT=pull_request PR=7 HEAD_SHA="$green_b" FAKE_COMMITS="$green_a $green_b" FAKE_GREEN="$green_a"
}

# A path of two words that are documentation, whose whole is not.
change_spaced() { echo x > "docs/a.md LICENSE"; }
# A path that, expanded as a glob, names the documentation file docs/notes.md.
change_globbed() { echo x > "docs/notes.m[d]"; }

group_ci_scope() {
  ci_repo cs1
  change_spaced
  gcommit "chore: a spaced path"
  check "ci-scope: a path of two documentation words is code" 0 '^run=true: docs/a[.]md LICENSE is code' \
    scope_in cs1 EVENT=pull_request
  ci_repo cs2
  change_globbed
  gcommit "chore: a globbed path"
  check "ci-scope: a path that globs to documentation is code" 0 '^run=true: docs/notes[.]m\[d\] is code' \
    scope_in cs2 EVENT=pull_request
  green_repo cs3 change_spaced
  check "ci-scope: a spaced path since the last green head is code" 0 '^run=true: docs/a[.]md LICENSE is code.*changed since the last green head' green_in cs3
  green_repo cs4 change_globbed
  check "ci-scope: a globbed path since the last green head is code" 0 '^run=true: docs/notes[.]m\[d\] is code.*changed since the last green head' green_in cs4
  ci_repo cs5
  echo more >> docs/notes.md
  gcommit "chore: a plain documentation change"
  check "ci-scope: a plain documentation change still skips" 0 '^run=false: only documentation that no test reads changed' \
    scope_in cs5 EVENT=pull_request
}

# A code file moved to a Markdown path, whole, so git lists it as a rename.
change_moved() { gq mv tools/y.sh docs/y.md; }

group_ci_scope_renames() {
  ci_repo rn1
  change_moved
  gcommit "chore: move a code file to a Markdown path"
  check "ci-scope-renames: a code file moved to a Markdown path runs" 0 '^run=true: tools/y[.]sh is code' \
    scope_in rn1 EVENT=pull_request
  green_repo rn2 change_moved
  check "ci-scope-renames: a code file moved since the last green head runs" 0 '^run=true: tools/y[.]sh is code.*changed since the last green head' green_in rn2
  ci_repo rn3
  gq mv docs/notes.md docs/moved.md
  gcommit "chore: move documentation"
  check "ci-scope-renames: a documentation file moved to a documentation path still skips" 0 '^run=false: only documentation that no test reads changed' \
    scope_in rn3 EVENT=pull_request
}

# pulls_calls NAME ENV...: how many queries for a commit's pull request an
# equal-tree push of the repository NAME makes.
pulls_calls() {
  scope_in "$@" > /dev/null
  grep -c '/pulls --jq' "$proj/gh.log"
  true
}

group_ci_scope_one_call() {
  ci_repo oc1
  echo code >> tools/x.sh
  gcommit "chore: code"
  tree=$(gq rev-parse 'HEAD^{tree}')
  check "ci-scope-one-call: a push whose tree passed in its pull request skips" 0 '^run=false: the tree equals the head of pull request 7, whose spin check passed' \
    scope_in oc1 EVENT=push FAKE_HEAD=abc FAKE_TREE="$tree" FAKE_GREEN=abc
  check "ci-scope-one-call: a push asks for its pull request once" 0 '^1$' \
    pulls_calls oc1 EVENT=push FAKE_HEAD=abc FAKE_TREE="$tree" FAKE_GREEN=abc
  check "ci-scope-one-call: an error body for the pull request runs" 0 '^run=true: tools/x[.]sh is code' \
    scope_in oc1 EVENT=push FAKE_HEAD=abc FAKE_TREE="$tree" FAKE_GREEN=abc FAKE_PULLS='{"message": "Server Error"}'
  check "ci-scope-one-call: an answer holding the head alone runs" 0 '^run=true: tools/x[.]sh is code' \
    scope_in oc1 EVENT=push FAKE_HEAD=abc FAKE_TREE="$tree" FAKE_GREEN=abc FAKE_PULLS=abc
  check "ci-scope-one-call: an answer whose head is not a sha runs" 0 '^run=true: tools/x[.]sh is code' \
    scope_in oc1 EVENT=push FAKE_HEAD=abc FAKE_TREE="$tree" FAKE_GREEN=abc FAKE_PULLS='xyz 7'
  check "ci-scope-one-call: an answer whose number is not digits runs" 0 '^run=true: tools/x[.]sh is code' \
    scope_in oc1 EVENT=push FAKE_HEAD=abc FAKE_TREE="$tree" FAKE_GREEN=abc FAKE_PULLS='abc seven'
  check "ci-scope-one-call: an answer of three words runs" 0 '^run=true: tools/x[.]sh is code' \
    scope_in oc1 EVENT=push FAKE_HEAD=abc FAKE_TREE="$tree" FAKE_GREEN=abc FAKE_PULLS='abc 7 more'
}

group_ci_scope_spin_passed() {
  check "ci-scope-spin-passed: spin_passed is defined once" 0 '^1$' lines_with "$here/ci_scope.sh" '^spin_passed[(][)] [{]'
  check "ci-scope-spin-passed: the spin check-runs query is written once" 0 '^1$' lines_with "$here/ci_scope.sh" 'check_name=spin'
  check "ci-scope-spin-passed: the push branch and the green-head loop both call it" 0 '^2$' lines_with "$here/ci_scope.sh" '[$][(]spin_passed '
}

# A documentation change, for a head that changes only documentation.
change_notes() { echo more >> docs/notes.md; }

group_ci_scope_sha_case() {
  green_repo sc1 change_notes
  check "ci-scope-sha-case: a listed answer that is no sha is skipped" 0 "^run=false: only documentation that no test reads changed since the last green head $green_a\$" \
    scope_in sc1 EVENT=pull_request PR=7 HEAD_SHA="$green_b" FAKE_COMMITS="junk-1 $green_a $green_b" FAKE_GREEN="$green_a"
  check "ci-scope-sha-case: no listed sha is tested by a command substitution" 0 '^0$' lines_with "$here/ci_scope.sh" '[$][(]hex "[$]sha"[)]'
  check "ci-scope-sha-case: the loop tests the sha with a case pattern" 0 '^1$' lines_with "$here/ci_scope.sh" 'case "[$]sha" in'
}

group_ci_scope_defaults() {
  check "ci-scope-defaults: PR and HEAD_SHA keep a default only in the guard that names them" 0 '^1$' lines_with "$here/ci_scope.sh" '[$][{](PR|HEAD_SHA):-[}]'
  green_repo df1 change_notes
  check "ci-scope-defaults: a named pull request still finds its green head" 0 "^run=false: only documentation that no test reads changed since the last green head $green_a\$" green_in df1
  check "ci-scope-defaults: no pull request named still runs" 0 '^run=true: tools/x[.]sh is code, configuration, or a document a test reads, and no pull request was named' \
    scope_in df1 EVENT=pull_request
}

# over76 FILE: how many lines of FILE are over 76 columns.
over76() {
  awk 'length > 76 { n++ } END { print n + 0 }' "$1"
}

group_ci_scope_answer_comment() {
  comment_above "$here/ci_scope.sh" answer > "$proj/answer"
  check "ci-scope-answer-comment: the answer comment is within 76 columns" 0 '^0$' over76 "$proj/answer"
  check "ci-scope-answer-comment: the answer comment names the tools line" 0 '^1$' lines_with "$proj/answer" 'tools='
  check "ci-scope-answer-comment: the answer comment names the compile line" 0 '^1$' lines_with "$proj/answer" 'compile='
}

group_ci_scope_environment() {
  header_of "$here/ci_scope.sh" > "$proj/scope-header"
  check "ci-scope-environment: the header leaves no orphan line a pull request" 0 '^0$' lines_with "$proj/scope-header" '^# a pull request$'
  check "ci-scope-environment: the header is within 76 columns" 0 '^0$' over76 "$proj/scope-header"
  check "ci-scope-environment: the header names PR and HEAD_SHA on one line" 0 '^1$' lines_with "$proj/scope-header" 'PR [(]its number[)] and HEAD_SHA'
}

# open_pr ARG...: tools/open_pr.sh ARG... in the scratch repository, which
# has no origin.
open_pr() {
  (cd "$proj" && sh "$here/open_pr.sh" "$@")
}

# no_title DIR: succeeds when DIR holds no title, the file whose presence
# tells the workflow there is a pull request to open.
no_title() {
  [ ! -e "$1/title" ]
}

group_open_pr_branch_read() {
  for b in release/1.2.0 wip/x chore/Upper main; do
    check "open-pr-branch-read: read leaves $b alone" 0 "not a Conventional Branch of an allowed type.*nothing to open" \
      open_pr read "$b" "$proj/opr-read"
    check "open-pr-branch-read: read leaves nothing to open for $b" 0 '^$' no_title "$proj/opr-read"
  done
  check "open-pr-branch-read: read still takes a branch of an allowed type" 0 'no branch chore/absent on origin: nothing to open' \
    open_pr read chore/absent "$proj/opr-read"
  check "open-pr-branch-read: open still refuses a branch of no allowed type" 1 'not a Conventional Branch of an allowed type: wip/x' \
    env GH_REPO=o/r sh "$here/open_pr.sh" open wip/x "$proj/opr-open"
}

# branch_re FILE: the BRANCH_RE assignment of FILE, its value.
branch_re() {
  sed -n "s/^BRANCH_RE='\(.*\)'\$/\1/p" "$1"
}

# types_of FILE: the branch types FILE lists, as type|type|..., from its
# BRANCH_RE, its first guard pattern, or its push filter.
types_of() {
  case $1 in
    *.yml) sed -n "s/^ *branches: \[\(.*\)\]\$/\1/p" "$1" | sed "s|/[*][*]'||g; s/'//g; s/, /|/g" ;;
    *workflow_guard.sh) grep -o -m 1 '([a-z|]*)/[$]NAME' "$1" | sed 's/^(//; s/).*//' ;;
    *) branch_re "$1" | sed 's/^^(//; s/).*//' ;;
  esac
}

group_open_pr_branch_types() {
  mkdir -p "$proj/nogh"
  printf '#!/bin/sh\nexit 1\n' > "$proj/nogh/gh"
  chmod +x "$proj/nogh/gh"
  check "open-pr-branch-types: open refuses a name with a doubled hyphen" 1 'not a Conventional Branch of an allowed type: chore/a--b' \
    env PATH="$proj/nogh:$PATH" GH_REPO=o/r sh "$here/open_pr.sh" open chore/a--b "$proj/opr-types"
  check "open-pr-branch-types: open refuses a name ending in a hyphen" 1 'not a Conventional Branch of an allowed type: chore/a-$' \
    env PATH="$proj/nogh:$PATH" GH_REPO=o/r sh "$here/open_pr.sh" open chore/a- "$proj/opr-types"
  check "open-pr-branch-types: read leaves a name with a doubled hyphen alone" 0 'not a Conventional Branch of an allowed type: chore/a--b: nothing to open' \
    open_pr read chore/a--b "$proj/opr-types"
  for f in "$here/rules.sh" "$here/workflow_guard.sh" "$root/.github/workflows/branch-push.yml"; do
    check "open-pr-branch-types: ${f##*/} lists the five branch types" 0 '^feature[|]bugfix[|]hotfix[|]release[|]chore$' types_of "$f"
  done
}

group_open_pr_same_part() {
  check "open-pr-same-part: same_part is defined once" 0 '^1$' lines_with "$here/open_pr.sh" '^same_part[(][)] [{]'
  check "open-pr-same-part: the equality is written once, in the helper" 0 '^1$' lines_with "$here/open_pr.sh" 'chomped "'
  check "open-pr-same-part: the early exit and the read-back both call it" 0 '^2$' lines_with "$here/open_pr.sh" 'same_part "'
}

# pr_gh DIR: a gh stub in DIR/bin that logs each call to DIR/calls, lists
# no pull request, keeps the title and body of a create or an edit, prints
# a created pull request's number 9 last, and prints them back for a view,
# the title alone, the body alone, or both, title first, the body with
# GH_FOOTER after it.
pr_gh() {
  mkdir -p "$1/bin"
  : > "$1/calls"
  cat > "$1/bin/gh" <<'GH'
#!/bin/sh
echo "$*" >> "$GH_DIR/calls"
case "$1 $2" in
  "pr list") ;;
  "pr create"|"pr edit")
    verb=$2
    while [ $# -gt 0 ]; do
      case "$1" in
        --title) printf '%s\n' "$2" > "$GH_DIR/title"; shift ;;
        --body-file) cat "$2" > "$GH_DIR/body"; shift ;;
      esac
      shift
    done
    [ "$verb" != create ] || echo "o/r/pull/9" ;;
  "pr view")
    case "$*" in
      *"--json title,body"*) cat "$GH_DIR/title" "$GH_DIR/body"; printf '%s' "${GH_FOOTER:-}" ;;
      *"--json title"*) cat "$GH_DIR/title" ;;
      *) cat "$GH_DIR/body"; printf '%s' "${GH_FOOTER:-}" ;;
    esac ;;
  *) exit 1 ;;
esac
GH
  chmod +x "$1/bin/gh"
}

# pr_open DIR [VAR=VALUE...]: open_pr.sh open for chore/c, whose pr.md text
# is in DIR/pr, with the stub of DIR.
pr_open() {
  d=$1
  shift
  env PATH="$d/bin:$PATH" GH_DIR="$d" GH_REPO=o/r "$@" sh "$here/open_pr.sh" open chore/c "$d/pr"
}

# view_calls DIR: how many gh pr view calls DIR's stub logged.
view_calls() {
  grep -c 'pr view' "$1/calls"
  true
}

group_open_pr_view_once() {
  d=$proj/opr-view
  rm -rf "$d"
  pr_gh "$d"
  mkdir -p "$d/pr"
  printf 'chore(tools): a title\n' > "$d/pr/title"
  printf '## Summary\n\nA body.\n\n## Testing\n\nMore.\n' > "$d/pr/body"
  check "open-pr-view-once: open creates and reads back equal" 0 'opened the pull request 9 of chore/c' pr_open "$d"
  check "open-pr-view-once: the read-back is one gh pr view call" 0 '^1$' view_calls "$d"
  check "open-pr-view-once: the one call reads the title and the body" 0 'pr view 9 .*--json title,body' cat "$d/calls"
  check "open-pr-view-once: a body read back with a footer is refused" 1 "the pull request's body differs" \
    pr_open "$d" GH_FOOTER="A footer"
}

# fake_tools DIR STATUS OUTPUT: a tools directory whose gates.sh passes and
# whose scan_text.sh prints OUTPUT, if any, and exits with STATUS.
fake_tools() {
  mkdir -p "$1"
  printf '#!/bin/sh\nexit 0\n' > "$1/gates.sh"
  printf '#!/bin/sh\ncat > /dev/null\n[ -z "%s" ] || echo "%s"\nexit %s\n' "$3" "$3" "$2" > "$1/scan_text.sh"
}

group_open_pr_scanner_status() {
  d=$proj/opr-scan
  rm -rf "$d"
  mkdir -p "$d/pr"
  printf 'chore(tools): a title\n' > "$d/pr/title"
  printf '## Summary\n\nA body.\n' > "$d/pr/body"
  fake_tools "$d/clean" 0 ""
  fake_tools "$d/broken" 2 ""
  fake_tools "$d/hit" 1 "title:1: url: a link"
  check "open-pr-scanner-status: gate passes a title the scanner finds clean" 0 'the title and body pass' \
    sh "$here/open_pr.sh" gate "$d/pr" "$d/clean"
  check "open-pr-scanner-status: gate refuses when the scanner errs with no output" 1 'tools/scan_text.sh failed' \
    sh "$here/open_pr.sh" gate "$d/pr" "$d/broken"
  check "open-pr-scanner-status: gate refuses a title the scanner flags" 1 'the title holds forbidden text' \
    sh "$here/open_pr.sh" gate "$d/pr" "$d/hit"
}

group_open_pr_whole_match() {
  check "open-pr-whole-match: no helper is named matches" 0 '^0$' lines_with "$here/open_pr.sh" '^[^#]*(^|[^_a-z])matches[(" ]'
  check "open-pr-whole-match: whole_match is defined once" 0 '^1$' lines_with "$here/open_pr.sh" '^whole_match[(][)] [{]'
  check "open-pr-whole-match: the branch checks and the number check call it" 0 '^3$' lines_with "$here/open_pr.sh" 'whole_match "'
  check "open-pr-whole-match: the helper matches the whole line" 0 '[-]x' sed -n '/^whole_match/,/^}/p' "$here/open_pr.sh"
}

group_risky_config() {
  clean=$(mod_repo rk-clean)
  check "risky-config: the guard admits a repository with no risky key" 0 '^$' guard_in "$clean" 'ls'
  check "risky-config: the origin gate admits it" 0 'ok   origin: the configuration sets no risky key and no hook' gates_origin "$clean"
  for row in "submodule.sub.update:!sh -c true" "submodule.recurse:true" "trailer.sign.cmd:sh -c true" "trailer.sign.command:sh -c true"; do
    key=${row%%:*}
    repo=$(mod_repo "rk-${key#*.}")
    git -C "$repo" config "$key" "${row#*:}"
    check "risky-config: the guard refuses $key" 2 "every call while the repository configuration sets $key" guard_in "$repo" 'ls'
    check "risky-config: the origin gate refuses $key" 1 "FAIL origin: .*$key" gates_origin "$repo"
  done
  for key in submodule.sub.url submodule.active trailer.ifexists pager.log core.pager; do
    repo=$(mod_repo "rk-ok-${key}")
    git -C "$repo" config "$key" x
    case $key in
      pager.log|core.pager) want=2 ;;
      *) want=0 ;;
    esac
    check "risky-config: the guard answers $key with $want" "$want" '' guard_in "$repo" 'ls'
  done
  check "risky-config: the guard's keys are the gates'" 0 '^same$' sh -c '[ "$(grep "^RISKY_CONFIG=" "$1/agent_guard.sh")" = "$(grep "^RISKY_CONFIG=" "$1/rules.sh")" ] && echo same' _ "$here"
}

# config_hit PATH LINE: the scanner's answer to a diff adding LINE as line 2
# of PATH.
config_hit() {
  printf 'diff --git a/%s b/%s\n--- a/%s\n+++ b/%s\n@@ -1,0 +2 @@\n+%s\n' "$1" "$1" "$1" "$1" "$2" |
    sh "$here/scan_text.sh" --diff
}

group_config_formats() {
  line="pass""word=hunter2hunter2"
  for path in app.json conf/app.ini conf/app.conf conf/app.cfg conf/app.properties .env config/.env .env.local config/.env.production; do
    check "config-formats: refuses an unquoted secret in $path" 1 "^$path:2: secret: \[not shown\]\$" config_hit "$path" "$line"
  done
  for path in app.txt notes.md carat/x.rb docs/environment tools/env.txt .environment config/envfile; do
    check "config-formats: leaves $path alone" 0 '^$' config_hit "$path" "$line"
  done
  check "config-formats: still refuses a yaml file" 1 '^app[.]yml:2: secret: ' config_hit app.yml "$line"
  check "config-formats: still refuses a caratrc file" 1 '^[.]caratrc:2: secret: ' config_hit .caratrc "$line"
}

group_scan_missing_file() {
  printf 'diff --git a/x b/x\n--- a/x\n+++ b/x\n@@ -1,0 +1 @@\n+a plain line\n' > "$proj/clean.diff"
  check "scan-missing-file: --diff refuses a missing file" 2 'scan_text: no file .*no-such[.]diff' sh "$here/scan_text.sh" --diff "$proj/no-such.diff"
  check "scan-missing-file: --diff refuses a missing file after a readable one" 2 'scan_text: no file .*no-such[.]diff' \
    sh "$here/scan_text.sh" --diff "$proj/clean.diff" "$proj/no-such.diff"
  check "scan-missing-file: --diff prints no hit line for it" 0 '^0$' \
    sh -c 'sh "$1/scan_text.sh" --diff "$2/no-such.diff" 2>/dev/null | grep -c .; true' _ "$here" "$proj"
  check "scan-missing-file: --diff reads a file that stands" 0 '^$' sh "$here/scan_text.sh" --diff "$proj/clean.diff"
  check "scan-missing-file: --diff reads a diff on standard input" 0 '^$' sh -c 'sh "$1/scan_text.sh" --diff < "$2/clean.diff"' _ "$here" "$proj"
  check "scan-missing-file: the header's Exits line names a missing file" 0 'missing file' sed -n '/^# Exits/p' "$here/scan_text.sh"
}

# scan_line TEXT: the scanner's answer to TEXT as one line of standard input.
scan_line() {
  printf '%s\n' "$1" | sh "$here/scan_text.sh"
}

group_scan_scheme_host() {
  sed_colon=$(printf 's:%s:g' '//')
  sed_bar=$(printf 's|%s|x|g' '://')
  check "scan-scheme-host: allows a sed substitution with colon delimiters" 0 '^$' scan_line "sed -e '$sed_colon' file"
  check "scan-scheme-host: allows a sed substitution with bar delimiters" 0 '^$' scan_line "sed -e '$sed_bar' file"
  check "scan-scheme-host: refuses a scheme with a host right after the slashes" 1 '^stdin:1: url: ssh:' scan_line "clone ssh:""//h"
  check "scan-scheme-host: refuses a scheme with a longer host" 1 '^stdin:1: url: ' scan_line "see ftp:""//host.example/x"
  check "scan-scheme-host: refuses a scheme with an address literal" 1 '^stdin:1: url: ' scan_line "see http:""//[::1]/x"
  check "scan-scheme-host: refuses a file link of three slashes" 1 '^stdin:1: url: ' scan_line "open file:""///etc/passwd"
  check "scan-scheme-host: refuses a link split after its slashes" 1 '^stdin:[12]: url: ' \
    sh -c 'printf "see %s\n%s\n" "$2" "$3" | sh "$1/scan_text.sh"' _ "$here" "http:""//" "exam""ple"".org/page"
  check "scan-scheme-host: the rules comment says a host character follows the slashes" 0 'host character' sed -n '/^# The patterns are written/,/^URL_RE=/p' "$here/rules.sh"
}

group_bare_assign_compare() {
  word="tok""en"
  for row in "[ \"\$$word\" = expected_value ]" "if [ \$$word = expected_value ]" "[ \"\$MY_${word}\" = expected_value ]" \
      "test \"\${$word}\" = expected_value"; do
    check "bare-assign-compare: allows a comparison in a shell file: $row" 0 '^$' config_hit tools/check.sh "$row"
  done
  for row in "$word=expected_value" "export MY_${word}=expected_value" "  $word = expected_value" "--$word=expected_value" \
      "db_pass""word: expected_value" "$word: expected_value"; do
    check "bare-assign-compare: refuses an assignment in a shell file: $row" 1 '^tools/check[.]sh:2: secret: ' config_hit tools/check.sh "$row"
  done
  check "bare-assign-compare: refuses a name set in a yaml file" 1 '^app[.]yml:2: secret: ' config_hit app.yml "$word: expected_value"
  check "bare-assign-compare: refuses a caratrc line" 1 '^[.]caratrc:2: secret: ' config_hit .caratrc "lsp.api_$word expected_value"
}

group_scan_log_once() {
  check "scan-log-once: the scanner reads the log once" 0 '^1$' lines_with "$here/scan_text.sh" '^ *git log -p'
  check "scan-log-once: the scanner tests its range once" 0 '^1$' lines_with "$here/scan_text.sh" 'if \[ -n "[$]range" \]'
  check "scan-log-once: the pull request scan holds no log read" 0 '^0$' lines_with "$here/pr_scan.sh" '^ *git log -p'
  check "scan-log-once: the gates hold no log read" 0 '^0$' lines_with "$here/gates.sh" 'git log -p'
  check "scan-log-once: the pull request scan calls the scanner's --log" 0 '^1$' lines_with "$here/pr_scan.sh" '"[$]scan" --log'
  check "scan-log-once: the content gate calls the scanner's --log" 0 '^1$' lines_with "$here/gates.sh" 'scanned "" --log'
}

# rule_value NAME: the value NAME has after tools/rules.sh is sourced.
rule_value() {
  sh -c '. "$1/rules.sh"; eval "printf %s \"\$$2\""' _ "$here" "$1"
}

group_shared_patterns() {
  check "shared-patterns: rules.sh holds the trailer" 0 '^Co-Authored-By: Claude <noreply@anthropic[.]com>$' rule_value TRAILER
  check "shared-patterns: rules.sh holds the branch pattern" 0 '^[\^]\(feature[|]bugfix[|]hotfix[|]release[|]chore\)/' rule_value BRANCH_RE
  for f in gates.sh workflow.sh; do
    check "shared-patterns: $f assigns no trailer" 0 '^0$' lines_with "$here/$f" '^TRAILER='
  done
  for f in open_pr.sh workflow.sh; do
    check "shared-patterns: $f assigns no branch pattern" 0 '^0$' lines_with "$here/$f" '^BRANCH_RE='
  done
  check "shared-patterns: the scanner assigns no address" 0 '^0$' lines_with "$here/scan_text.sh" "^ADDRESS='"
  check "shared-patterns: the guard's trailer is rules.sh's" 0 '^same$' same_trailer "$here/workflow_guard.sh" "$here/rules.sh"
  check "shared-patterns: the guard lists the five branch types" 0 '^feature[|]bugfix[|]hotfix[|]release[|]chore$' types_of "$here/workflow_guard.sh"
  check "shared-patterns: rules.sh lists the five branch types" 0 '^feature[|]bugfix[|]hotfix[|]release[|]chore$' types_of "$here/rules.sh"
  check "shared-patterns: the scanner still allows the trailer's address" 0 '^$' sh -c 'printf "%s\n" "$2" | sh "$1/scan_text.sh"' _ "$here" "$TRAILER"
  check "shared-patterns: open_pr still refuses a branch of no allowed type" 1 'not a Conventional Branch of an allowed type: wip/x' \
    env GH_REPO=o/r sh "$here/open_pr.sh" open wip/x "$proj/opr-open"
}

# documented PATH: whether documentation() of tools/rules.sh takes PATH.
documented() {
  sh -c '. "$1/rules.sh"; if documentation "$2"; then echo yes; else echo no; fi' _ "$here" "$1"
}

group_rules_header() {
  header_of "$here/rules.sh" > "$proj/rules.header"
  for name in documentation RECORDS_RE TOOLS_RE TRAILER BRANCH_RE HOSTED_ORIGIN_RE RISKY_CONFIG; do
    check "rules-header: the header names $name" 0 "$name" cat "$proj/rules.header"
  done
  check "rules-header: no header line is over 76 columns" 0 '^0$' lines_with_width "$proj/rules.header" 76
  check "rules-header: no test is written as a negation followed by return" 0 '^0$' lines_with "$here/rules.sh" '^[[:space:]]*! .*[|][|] (return|exit)'
  for row in openspec/changes/x/tasks.md:yes docs/queue-backlog.md:yes docs/backlog/tools/x.sh.md:yes docs/notes.md:yes LICENSE:yes \
      carat/buffer.rb:no docs/actions.md:no docs/architecture.md:no docs/codebase-map.md:no .claude/agents/x.md:no \
      .claude/settings.json:no .claude/commands/x.md:yes README.md:yes Makefile:no; do
    check "rules-header: documentation answers ${row%:*} with ${row#*:}" 0 "^${row#*:}\$" documented "${row%:*}"
  done
}

# lines_with_width FILE N: the count of lines of FILE longer than N columns.
lines_with_width() {
  awk -v n="$2" 'length > n { c++ } END { print c + 0 }' "$1"
}

# flat FILE: the comment lines of FILE as one line, with the marks gone.
flat() {
  sed 's/^# \{0,1\}//' "$1" | tr '\n' ' '
}

group_documentation_comment() {
  comment_above "$here/rules.sh" documentation > "$proj/doc.comment"
  header_of "$here/ci_scope.sh" > "$proj/scope.header"
  flat "$proj/doc.comment" > "$proj/doc.flat"
  flat "$proj/scope.header" > "$proj/scope.flat"
  check "documentation-comment: the comment says which stages documentation decides" 0 'compile, test, and bench' cat "$proj/doc.flat"
  check "documentation-comment: the comment says TOOLS_RE alone decides the tools stage" 0 'TOOLS_RE alone' cat "$proj/doc.flat"
  check "documentation-comment: the comment names .claude/commands/ as a TOOLS_RE path" 0 '[.]claude/commands/' cat "$proj/doc.flat"
  check "documentation-comment: the comment no longer says no tool case reads a path" 0 '^0$' lines_with "$proj/doc.comment" 'tool case'
  check "documentation-comment: no line of it is over 76 columns" 0 '^0$' lines_with_width "$proj/doc.comment" 76
  check "documentation-comment: ci_scope.sh says TOOLS_RE alone decides the tools output" 0 'TOOLS_RE in tools/rules.sh alone' cat "$proj/scope.flat"
  check "documentation-comment: ci_scope.sh no longer says a tools case reads a path" 0 '^0$' lines_with "$proj/scope.header" 'tools case'
}

# spec_stub FILE: a stub openspec, as tools/tools_test.sh writes: archive
# merges the change's specs into openspec/specs and moves the change under
# archive; validate fails on a spec holding TOO LONG.
spec_stub() {
  cat > "$1" <<'STUB'
echo "$*" >> "$STUB_LOG"
case "$1" in
  archive)
    [ ! -d "openspec/changes/$2/specs" ] || cp -R "openspec/changes/$2/specs/." openspec/specs/
    mkdir -p openspec/changes/archive
    mv "openspec/changes/$2" "openspec/changes/archive/x-$2" ;;
  validate) ! grep -r -q "TOO LONG" openspec/specs ;;
esac
STUB
}

# spec_run DIR: tools/spec_validate.sh run in DIR with the stub openspec.
spec_run() {
  (cd "$1" && STUB_LOG="$proj/spec.log" OPENSPEC_STUB=tools-test OPENSPEC_CMD="sh $proj/stub_openspec" sh "$here/spec_validate.sh")
}

# is_file PATH: prints yes when PATH is a file.
is_file() {
  if [ -f "$1" ]; then echo yes; else echo no; fi
}

group_spec_preview_kept() {
  spec_stub "$proj/stub_openspec"
  d=$proj/specp
  rm -rf "$d"
  mkdir -p "$d/openspec/specs/s" "$d/openspec/changes/a/specs/s" "$d/openspec/changes/b/specs/s" "$d/build/spec-preview/old"
  echo short > "$d/openspec/specs/s/spec.md"
  : > "$d/build/spec-preview/old/x"
  echo "TOO LONG" > "$d/openspec/changes/a/specs/s/spec.md"
  echo "TOO LONG" > "$d/openspec/changes/b/specs/s/spec.md"
  : > "$proj/spec.log"
  spec_run "$d" > "$proj/spec.out" 2>&1
  check "spec-preview-kept: refuses both failing changes" 0 'archiving a leaves.*archiving b leaves|archiving b leaves' sh -c 'tr "\n" " " < "$1"' _ "$proj/spec.out"
  check "spec-preview-kept: keeps the failed preview of the first change" 0 '^yes$' is_file "$d/build/spec-preview/a/archive.log"
  check "spec-preview-kept: keeps the failed preview of the second change" 0 '^yes$' is_file "$d/build/spec-preview/b/archive.log"
  check "spec-preview-kept: the message names the directory of the first change" 0 'archiving a leaves fail strict validation; the preview is in build/spec-preview/a$' cat "$proj/spec.out"
  check "spec-preview-kept: the message names the directory of the second change" 0 'archiving b leaves fail strict validation; the preview is in build/spec-preview/b$' cat "$proj/spec.out"
  check "spec-preview-kept: a preview of an earlier run is gone" 0 '^no$' is_file "$d/build/spec-preview/old/x"
  check "spec-preview-kept: the real tree is as it was" 0 '^short$' cat "$d/openspec/specs/s/spec.md"
}

# spec_npx_run DIR: tools/spec_validate.sh run in DIR with a stub npx first
# on the PATH and no OPENSPEC_CMD, which logs its words to spec.log.
spec_npx_run() {
  mkdir -p "$proj/npxbin"
  printf '#!/bin/sh\necho "npx $*" >> "$STUB_LOG"\nshift 2\nexec sh "%s/stub_openspec" "$@"\n' "$proj" > "$proj/npxbin/npx"
  chmod +x "$proj/npxbin/npx"
  (cd "$1" && env -u OPENSPEC_CMD -u OPENSPEC_STUB PATH="$proj/npxbin:$PATH" STUB_LOG="$proj/spec.log" sh "$here/spec_validate.sh")
}

group_spec_pin_makefile() {
  spec_stub "$proj/stub_openspec"
  d=$proj/specm
  rm -rf "$d"
  mkdir -p "$d/openspec/specs/s"
  echo short > "$d/openspec/specs/s/spec.md"
  printf 'OPENSPEC_PACKAGE := @fission-ai/openspec@9.8.7\nOPENSPEC   := npx -y $(OPENSPEC_PACKAGE)\n' > "$d/Makefile"
  : > "$proj/spec.log"
  spec_npx_run "$d" > /dev/null 2>&1
  check "spec-pin-makefile: the first npx call names the Makefile's package" 0 '^npx -y @fission-ai/openspec@9[.]8[.]7 validate --all --strict --no-interactive$' head -n 1 "$proj/spec.log"
  check "spec-pin-makefile: every npx call names it" 0 '^0$' sh -c 'grep "^npx " "$1" | grep -c -v "^npx -y @fission-ai/openspec@9[.]8[.]7 "; true' _ "$proj/spec.log"
  printf 'all:\n' > "$d/Makefile"
  : > "$proj/spec.log"
  check "spec-pin-makefile: refuses a Makefile with no OPENSPEC_PACKAGE" 1 'no OPENSPEC_PACKAGE line in Makefile' spec_npx_run "$d"
  check "spec-pin-makefile: runs nothing when the pin is missing" 0 '^0$' sh -c 'wc -c < "$1" | tr -d " "' _ "$proj/spec.log"
  rm -f "$d/Makefile"
  check "spec-pin-makefile: refuses a missing Makefile" 1 'no OPENSPEC_PACKAGE line in Makefile' spec_npx_run "$d"
  check "spec-pin-makefile: the stub command needs no Makefile" 0 'passes|^$' spec_run "$d"
}

group_run_tests_usage() {
  check "run-tests-usage: no runner prints the usage and exits 1" 1 '^usage: sh tools/run_tests[.]sh RUNNER \[test/NAME[.]rb \.\.\.\]$' sh "$here/run_tests.sh"
  check "run-tests-usage: no runner is not the shell's own message" 0 '^0$' sh -c 'sh "$1" 2>&1 | grep -c "not set"; true' _ "$here/run_tests.sh"
  check "run-tests-usage: a runner that is missing still says it did not compile" 1 'no runner at /nonexistent/runner; it did not compile' sh "$here/run_tests.sh" /nonexistent/runner
}

# spinel_wrap SIGNAL STATUS: tools/spinel_warnings.sh wrapping a stub spinel
# that sends SIGNAL (none when empty) to the wrapper and exits with STATUS,
# with a TMPDIR of its own; prints the wrapper's status and the count of
# files it left in the TMPDIR.
spinel_wrap() {
  w=$proj/spw
  rm -rf "$w"
  mkdir -p "$w/bin" "$w/tmp"
  printf '#!/bin/sh\necho "spinel: a.rb:1:1: warning: w" >&2\n[ -z "$SIG" ] || kill -$SIG $PPID\nexit $STATUS\n' > "$w/bin/spinel"
  chmod +x "$w/bin/spinel"
  (env TMPDIR="$w/tmp" PATH="$w/bin:$PATH" SPINEL_WARNINGS_LOG="$w/log" SIG="$1" STATUS="$2" sh "$here/spinel_warnings.sh" a.rb > /dev/null 2>&1)
  status=$?
  echo "status=$status left=$(ls -A "$w/tmp" | wc -l | tr -d ' ')"
}

group_spinel_trap() {
  check "spinel-trap: a run to its end leaves no file and keeps spinel's status" 0 '^status=3 left=0$' spinel_wrap "" 3
  check "spinel-trap: a run to its end logs the warning" 0 '^1$' sh -c 'grep -c "warning: w" "$1/spw/log"' _ "$proj"
  check "spinel-trap: a TERM leaves no file and exits 143" 0 '^status=143 left=0$' spinel_wrap TERM 0
  check "spinel-trap: an INT leaves no file and exits 130" 0 '^status=130 left=0$' spinel_wrap INT 0
}

group_docs_lint_budget_comment() {
  awk '/^# Each lane queue/ { on = 1 } /^QUEUE_BUDGET_FEATURE=/ { exit } on' "$here/docs_lint.sh" > "$proj/budget.comment"
  flat "$proj/budget.comment" | tr -s ' ' > "$proj/budget.flat"
  check "docs-lint-budget-comment: the budget bounds what the planner rewrites" 0 "own budget bounds what the planner rewrites and every agent may read" cat "$proj/budget.flat"
  check "docs-lint-budget-comment: the old wording is gone" 0 '^0$' lines_with "$proj/budget.flat" "budget, what the planner"
}

# dl_tree DIR: a tree the docs lint passes: docs/design.md, a README-less
# root, and an empty backlog lane queue with a sprint heading.
dl_tree() {
  mkdir -p "$1/docs"
  echo design > "$1/docs/design.md"
  printf '# Queue: backlog\n\n## Sprint 1\n\n## Pool\n' > "$1/docs/queue-backlog.md"
}

group_docs_lint_sprint_once() {
  check "docs-lint-sprint-once: the sprint section is matched once" 0 '^1$' lines_with "$here/docs_lint.sh" '## Sprint/'
  check "docs-lint-sprint-once: sprint_section is the one reader" 0 '^1$' lines_with "$here/docs_lint.sh" '^sprint_section[(][)] [{]'
  d="$proj/dl-once"
  dl_tree "$d"
  printf '# Queue: backlog\n\n## Sprint 1\n\nThe user-approved exception: two pipeline items.\n\n1. `a` (T1 pipeline, estimated small): x\n2. `b` (T1 pipeline, estimated small): y\n\n## Pool\n' > "$d/docs/queue-backlog.md"
  check "docs-lint-sprint-once: an exception line in the section lifts the pipeline limit" 0 'ok   queue: 2 item' sh "$here/docs_lint.sh" "$d"
  sed -i '/user-approved/d' "$d/docs/queue-backlog.md"
  check "docs-lint-sprint-once: without it two pipeline items fail" 1 'FAIL queue: the sprint holds 2 pipeline items' sh "$here/docs_lint.sh" "$d"
  printf '# Queue: backlog\n\n## Sprint 1\n\n1. `a` (T1, estimated small): x\n\n## Pool\n\nThe user-approved exception: outside.\n\n1. `b` (T1 pipeline, estimated small): y\n2. `c` (T1 pipeline, estimated small): z\n' > "$d/docs/queue-backlog.md"
  check "docs-lint-sprint-once: items and an exception line outside the section count for nothing" 0 'ok   queue: 3 item' sh "$here/docs_lint.sh" "$d"
}

group_docs_lint_own_change() {
  comment_above "$here/docs_lint.sh" own_change > "$proj/own.comment"
  flat "$proj/own.comment" | tr -s ' ' > "$proj/own.flat"
  check "docs-lint-own-change: the comment says a detached head skips no queue item" 0 'detached head.*skips no (queue )?item' cat "$proj/own.flat"
  d="$proj/dl-own"
  dl_tree "$d"
  echo x > "$d/docs/notes.md"
  printf '# Queue: backlog\n\n## Pool\n\n1. `gone-tidy` (T1, estimated small): `tools/lost.sh`\n' > "$d/docs/queue-backlog.md"
  check "docs-lint-own-change: with no change named the own item's dead path fails" 1 'tools/lost[.]sh' env -u DOCS_LINT_CHANGE sh "$here/docs_lint.sh" "$d"
}

group_docs_lint_header_lanes() {
  header_of "$here/docs_lint.sh" > "$proj/dl.header"
  flat "$proj/dl.header" | tr -s ' ' > "$proj/dl.flat"
  check "docs-lint-header-lanes: the header says 0 to 3 in each lane" 0 'are 0 to 3 in each lane' cat "$proj/dl.flat"
  check "docs-lint-header-lanes: the header no longer says 0 to 2" 0 '^0$' lines_with "$proj/dl.header" '0 to 2'
  d="$proj/dl-lanes"
  dl_tree "$d"
  printf '# Queue: backlog\n\n## Sprint 1\n\n1. `a` (T1, estimated small): x\n2. `b` (T1, estimated small): y\n3. `c` (T1, estimated small): z\n\n## Pool\n' > "$d/docs/queue-backlog.md"
  check "docs-lint-header-lanes: the check passes three items in the backlog lane" 0 'ok   queue: 3 item' sh "$here/docs_lint.sh" "$d"
}

# mx_compare BASE CURRENT: tools/metrics.sh compare over the two files, whose
# lines are given with printf escapes.
mx_compare() {
  mkdir -p "$proj/mx"
  printf "$1" > "$proj/mx/base.tsv"
  printf "$2" > "$proj/mx/current.tsv"
  sh "$here/metrics.sh" compare "$proj/mx/base.tsv" "$proj/mx/current.tsv"
}

group_metrics_compare_missing() {
  check "metrics-compare-missing: an allocs name of the base the run lacks fails" 1 'FAIL +allocs[.]old.*not measured' mx_compare 'allocs.lh\t27.0\nallocs.old\t5.0\n' 'allocs.lh\t27.0\n'
  check "metrics-compare-missing: a rounds name of the base the run lacks fails" 1 'FAIL +rounds[.]runner.*not measured' mx_compare 'rounds.carat\t2\nrounds.runner\t3\n' 'rounds.carat\t2\n'
  check "metrics-compare-missing: the fail ends in the summary line" 1 'allocations or analysis rounds grew' mx_compare 'allocs.old\t5.0\n' 'allocs.lh\t27.0\n'
  check "metrics-compare-missing: a time name of the base the run lacks passes" 0 'no allocation or analysis-round regression' mx_compare 'allocs.lh\t27.0\nus.old\t5.0\n' 'allocs.lh\t27.0\n'
  check "metrics-compare-missing: an empty current value counts as not measured" 1 'FAIL +allocs[.]lh.*not measured' mx_compare 'allocs.lh\t27.0\n' 'allocs.lh\t\n'
  check "metrics-compare-missing: an empty base value counts as not measured" 1 'FAIL +rounds[.]carat.*not measured' mx_compare 'rounds.carat\t\n' 'rounds.carat\t2\n'
  check "metrics-compare-missing: the same names still pass" 0 'no allocation or analysis-round regression' mx_compare 'allocs.lh\t27.0\nrounds.carat\t2\n' 'allocs.lh\t27.0\nrounds.carat\t2\n'
}

# mx_measure STUB: tools/metrics.sh measure beside an analysis_budget.sh whose
# body is STUB, over the scenarios of MX_SCENARIOS (lh when unset, the default
# ones when empty), in a directory holding the two reports, a fake benchmark,
# and a file named x (the benchmark's body is MX_BENCH when set); prints the command's output and "left=N", the count of
# files its output directory holds.
mx_measure() {
  w=$proj/mxm
  rm -rf "$w"
  mkdir -p "$w/tools" "$w/work/out"
  cp "$here/metrics.sh" "$w/tools/metrics.sh"
  printf '#!/bin/sh\n%s\n' "$1" > "$w/tools/analysis_budget.sh"
  if [ -n "${MX_BENCH:-}" ]; then
    printf '#!/bin/sh\n%s\n' "$MX_BENCH" > "$w/work/bench"
  else
    printf '#!/bin/sh\nfor s in "$@"; do echo "$s lines=1 total=   5.0us allocs=${BENCH_SMALL:-1}.${BENCH_LARGE:-0}"; done\n' > "$w/work/bench"
  fi
  : > "$w/work/x"
  : > "$w/work/carat.timing"
  : > "$w/work/runner.timing"
  (cd "$w/work" && env CARAT_TIMING=carat.timing RUNNER_TIMING=runner.timing BENCH_RUN="sh bench" sh "$w/tools/metrics.sh" measure out/m.tsv ${MX_SCENARIOS-lh} 2>&1)
  echo "status=$? left=$(ls -A "$w/work/out" | wc -l | tr -d ' ')"
}

group_metrics_field_read() {
  check "metrics-field-read: a failed field read dies with a message of its own" 0 'metrics: the fields of carat[.]timing cannot be read' mx_measure 'echo boom >&2; exit 1'
  check "metrics-field-read: a failed field read leaves no temporary file" 0 'status=1 left=0$' mx_measure 'exit 1'
  check "metrics-field-read: a failed read of the runner's report names it" 0 'the fields of runner[.]timing cannot be read' mx_measure 'case $2 in *runner*) exit 1;; esac; echo "1.0 2"'
  check "metrics-field-read: a read that works writes the measurement" 0 'status=0 left=1$' mx_measure 'echo "1.0 2"'
}

group_metrics_field_glob() {
  check "metrics-field-glob: an absent report's ? fields stay ?" 0 'rounds[.]carat.[?]$' mx_measure 'echo "? ?"'
  check "metrics-field-glob: the milliseconds of an absent report stay ?" 0 'analysis_ms[.]runner.[?]$' mx_measure 'echo "? ?"'
  check "metrics-field-glob: a report with figures keeps them" 0 'rounds[.]runner.2$' mx_measure 'echo "1.0 2"'
}

# mx_default: mx_measure over the default scenarios.
mx_default() {
  (MX_SCENARIOS=; mx_measure 'echo "1.0 2"')
}

group_metrics_pickers() {
  check "metrics-pickers: the default run records the float allocations at 20 and 120 keys" 0 'allocs[.]lh-float.20[.]120$' mx_default
  check "metrics-pickers: the default run records the finder allocations at 20 and 120 keys" 0 'allocs[.]finder.20[.]120$' mx_default
  check "metrics-pickers: the default run records the palette allocations at 20 and 120 keys" 0 'allocs[.]palette.20[.]120$' mx_default
  check "metrics-pickers: the default run records the finder's time" 0 'us[.]finder.5[.]0$' mx_default
  check "metrics-pickers: the cursor scenario keeps the default keys" 0 'allocs[.]lh.1[.]0$' mx_default
  check "metrics-pickers: the grep scenario keeps its 20 and 120 keys" 0 'allocs[.]grep.20[.]120$' mx_default
}

# mx_counted SCENARIO: mx_measure of SCENARIO beside a benchmark whose calls
# count in the file "count" and whose allocations are 685.3, 685.0, and
# 685.1 on its first, second, and third; prints the calls it saw.
mx_counted() {
  (
    MX_SCENARIOS=$1
    MX_BENCH='n=$(cat count 2>/dev/null || echo 0); n=$((n + 1)); echo $n > count
case $n in 1) a=685.3 ;; 2) a=685.0 ;; *) a=685.1 ;; esac
echo "$1 lines=1 total=   ${n}0.0us allocs=$a"'
    mx_measure 'echo "1.0 2"'
  )
  echo "calls=$(cat "$proj/mxm/work/count")"
}

group_metrics_grep_lowest() {
  check "metrics-grep-lowest: the grep scenario runs three times" 0 'calls=3$' mx_counted grep
  check "metrics-grep-lowest: the fewest allocations are kept" 0 'allocs[.]grep.685[.]0$' mx_counted grep
  check "metrics-grep-lowest: the time of the same run is kept" 0 'us[.]grep.20[.]0$' mx_counted grep
  check "metrics-grep-lowest: the other scenarios run once" 0 'calls=1$' mx_counted lh
}

# ab_report ROUNDS: tools/analysis_budget.sh --check 3 100 over a report whose
# re-narrowing rounds are ROUNDS.
ab_report() {
  mkdir -p "$proj/ab"
  printf 'spinel-timing: phase=analysis ms=5.0 x=1\nspinel-timing: phase=analysis_fixpoint rounds=2\nspinel-timing: phase=analysis_renarrow rounds=%s\n' "$1" > "$proj/ab/r.timing"
  (cd "$proj/ab" && sh "$here/analysis_budget.sh" --check 3 100 root r.timing)
}

group_analysis_rounds_digits() {
  check "analysis-rounds-digits: a rounds value that is a word fails" 1 'rounds value x is not a number' ab_report x
  check "analysis-rounds-digits: a rounds value with a sign fails" 1 'rounds value -1 is not a number' ab_report -1
  check "analysis-rounds-digits: a rounds value with a decimal fails" 1 'rounds value 2[.]5 is not a number' ab_report 2.5
  check "analysis-rounds-digits: a rounds value over the budget still fails" 1 'needs 4 re-narrowing rounds, more than 3' ab_report 4
  check "analysis-rounds-digits: a rounds value within the budget passes" 0 'root within 3 re-narrowing rounds' ab_report 3
}

# gc_kit: a copy of the files tools/new.sh writes into, in $proj/gc, and a
# stub make that logs each call (its words and its directory) to $proj/gc.log,
# counts a generated file missing when it runs, and fails on the target
# GC_FAIL.
gc_kit() {
  rm -rf "$proj/gc" "$proj/gc-tmp"
  mkdir -p "$proj/gc" "$proj/gc-tmp"
  (cd "$root" && tar -cf - carat.rb carat/adapters/editor_assembly.rb docs/codebase-map.md \
    docs/actions.md docs/compatibility.md test/runner test/lint.rb \
    config/plugins.caratrc config/default.caratrc carat/testing.rb tools/load_budget.txt) | (cd "$proj/gc" && tar -xf -)
  cat > "$proj/gc-make.sh" <<'STUB'
#!/bin/sh
echo "make $* in $(pwd)" >> "$GC_LOG"
for f in carat/use_cases/probe_use_case.rb carat/use_cases/actions/probe_action_handler.rb \
  carat/use_cases/ex/probe_ex_command_handler.rb test/probe_test.rb carat/plugins/probe_plugin/plugin.rb; do
  [ -f "$f" ] || echo "missing $f" >> "$GC_LOG"
done
{ [ -d .git ] && git log -n 1 > /dev/null 2>&1; } || echo "nogit" >> "$GC_LOG"
[ "${GC_FAIL:-}" = "$1" ] && exit 3
exit 0
STUB
  : > "$proj/gc.log"
}

# gc_report: tools/generators_check.sh generators, with no PREFIX or
# CARAT_BIN of the caller's, over the kit with the stub make (carat.rb of
# the kit emptied when GC_BREAK is set); prints the script's output, then
# its status, the stub's targets in order, the calls that found a generated
# file missing, the calls that ran in the kit itself, the entries the
# temporary directory keeps, and whether the kit's own files are as they
# were.
gc_report() {
  gc_kit
  [ -z "${GC_BREAK:-}" ] || : > "$proj/gc/carat.rb"
  before=$(cat "$proj/gc/carat.rb" "$proj/gc/docs/codebase-map.md" | cksum)
  (unset PREFIX CARAT_BIN; GC_LOG=$proj/gc.log MAKE="sh $proj/gc-make.sh" TMPDIR=$proj/gc-tmp sh "$here/generators_check.sh" generators "$proj/gc" 2>&1)
  echo "status=$?"
  echo "order=$(grep '^make' "$proj/gc.log" | awk '{ print $2 }' | tr '\n' ' ' | sed 's/ *$//')"
  echo "missing=$(grep -c '^missing' "$proj/gc.log")"
  echo "intree=$(grep -c " in $proj/gc\$" "$proj/gc.log")"
  # the directory carat-generators-UID of the stable copies stays (its copy and
  # its lock are removed, and counted)
  echo "left=$(find "$proj/gc-tmp" -mindepth 1 ! -name 'carat-generators-[0-9]*' | wc -l | tr -d ' ')"
  [ "$before" = "$(cat "$proj/gc/carat.rb" "$proj/gc/docs/codebase-map.md" | cksum)" ] && echo "kit=same"
  return 0
}

# gc_prefix: the first call of the stub make, after a run.
gc_prefix() {
  gc_report > /dev/null
  head -1 "$proj/gc.log"
}

# gc_failing: gc_report with a stub make that fails on lint.
gc_failing() {
  GC_FAIL=lint
  export GC_FAIL
  gc_report
}

# gc_broken: gc_report over a kit whose carat.rb is empty.
gc_broken() {
  GC_BREAK=1
  gc_report
}

group_generators_compile() {
  check "generators-compile: a run that works says so" 0 'generators-check: the output of the five generators compiles' gc_report
  check "generators-compile: a run that works exits 0" 0 '^status=0$' gc_report
  check "generators-compile: the four targets run in order" 0 '^order=gen-config lint test-build test-run$' gc_report
  check "generators-compile: every generated file is there when make runs" 0 '^missing=0$' gc_report
  check "generators-compile: make runs in a copy, not in the tree" 0 '^intree=0$' gc_report
  check "generators-compile: the toolchain of the tree is the make PREFIX" 0 "PREFIX=$proj/gc/tmp/.toolchain" gc_prefix
  check "generators-compile: the copy is removed" 0 '^left=0$' gc_report
  check "generators-compile: the tree's own files are not touched" 0 '^kit=same$' gc_report
  check "generators-compile: a failing lint fails the script and names it" 0 'generators-check: make lint failed' gc_failing
  check "generators-compile: a failing lint ends the run" 0 '^order=gen-config lint$' gc_failing
  check "generators-compile: a failing lint exits 1" 0 '^status=1$' gc_failing
  check "generators-compile: a refused generator fails the script and names it" 0 'generators-check: new.sh use-case failed' gc_broken
  check "generators-compile: a refused generator runs no make" 0 '^order=$' gc_broken
}

# gh_report [REF]: tools/generators_check.sh header over a kit holding the
# vendored header "header-one" and a generator file, with a stub spinel on
# the PATH whose binary prints GH_PRINT (header-one when unset) and a
# SPINEL_SRC that is a git repository at one commit (REF when given as the
# pin); prints the script's output, its status, the files the stub compiled,
# and the entries its temporary directory keeps.
gh_report() {
  rm -rf "$proj/gh" "$proj/gh-bin" "$proj/gh-src" "$proj/gh-tmp"
  mkdir -p "$proj/gh/tools/spinel" "$proj/gh-bin" "$proj/gh-src" "$proj/gh-tmp"
  echo "# generator" > "$proj/gh/tools/spinel/gen_respond_to_tables.rb"
  echo "header-one" > "$proj/gh/tools/spinel/spinel_rt_responds_generated.h"
  git init -q "$proj/gh-src" > /dev/null 2>&1
  git -C "$proj/gh-src" -c user.name=t -c user.email=t@t commit -q --allow-empty -m one > /dev/null 2>&1
  head=$(git -C "$proj/gh-src" rev-parse HEAD)
  cat > "$proj/gh-bin/spinel" <<'STUB'
#!/bin/sh
echo "compiled $1" >> "$GH_LOG"
[ -z "${GH_COMPILE_FAIL:-}" ] || { echo "no luck" >&2; exit 1; }
out=
prev=
for a in "$@"; do
  [ "$prev" = -o ] && out=$a
  prev=$a
done
printf '#!/bin/sh\nprintf "%%s\\n" "${GH_PRINT:-header-one}"\n' > "$out"
chmod +x "$out"
STUB
  chmod +x "$proj/gh-bin/spinel"
  : > "$proj/gh.log"
  PATH=$proj/gh-bin:$PATH GH_LOG=$proj/gh.log TMPDIR=$proj/gh-tmp SPINEL_SRC=$proj/gh-src \
    SPINEL_REF=${1:-$head} sh "$here/generators_check.sh" header "$proj/gh" 2>&1
  echo "status=$?"
  echo "$(cat "$proj/gh.log")"
  echo "left=$(ls -A "$proj/gh-tmp" | wc -l | tr -d ' ')"
  return 0
}

gh_changed() {
  GH_PRINT=header-two
  export GH_PRINT
  gh_report
}

gh_broken() {
  GH_COMPILE_FAIL=1
  export GH_COMPILE_FAIL
  gh_report
}

gh_other() {
  GH_PRINT=header-two
  export GH_PRINT
  gh_report 0000000000000000000000000000000000000000
}

group_generators_header() {
  check "generators-header: an equal header passes" 0 'the vendored header matches' gh_report
  check "generators-header: an equal header exits 0" 0 '^status=0$' gh_report
  check "generators-header: the header generator of the tree is compiled" 0 "^compiled $proj/gh/tools/spinel/gen_respond_to_tables.rb\$" gh_report
  check "generators-header: a changed output fails and names the target" 0 'differs from the generator.*make spinel-header' gh_changed
  check "generators-header: a changed output exits 1" 0 '^status=1$' gh_changed
  check "generators-header: a generator that does not compile fails" 0 'did not compile' gh_broken
  check "generators-header: a generator that does not compile exits 1" 0 '^status=1$' gh_broken
  check "generators-header: a checkout at another commit is not compared" 0 'no checkout of 0{40} in' gh_other
  check "generators-header: a checkout at another commit passes" 0 '^status=0$' gh_other
  check "generators-header: the temporary directory is removed" 0 '^left=0$' gh_report
}

# dl_placeholder FILE LINE: the docs lint over a passing tree whose FILE holds
# LINE (the file's directory made).
dl_placeholder() {
  d="$proj/dl-ph"
  rm -rf "$d"
  dl_tree "$d"
  mkdir -p "$d/$(dirname "$1")"
  printf '%s\n' "$2" > "$d/$1"
  sh "$here/docs_lint.sh" "$d"
}

group_docs_lint_placeholders() {
  check "docs-lint-placeholders: a clean tree passes" 0 'ok   placeholders' dl_placeholder docs/actions.md '| `a.b` | normal | Splits |'
  check "docs-lint-placeholders: a left action row fails with its place" 1 'FAIL placeholders: ' dl_placeholder docs/actions.md '| `a.b` | normal | TODO: the effect |'
  check "docs-lint-placeholders: the action row's file and line are named" 1 '^docs/actions[.]md:1:' dl_placeholder docs/actions.md '| `a.b` | normal | TODO: the effect |'
  check "docs-lint-placeholders: a left compatibility row fails" 1 '^docs/compatibility[.]md:1:' dl_placeholder docs/compatibility.md '| `:zz` | TODO: the behavior | `x` | `y` |'
  check "docs-lint-placeholders: a left map line fails" 1 '^docs/codebase-map[.]md:1:' dl_placeholder docs/codebase-map.md 'Belongs: TODO: what the plugin adds.'
  check "docs-lint-placeholders: a left description in the code fails" 1 '^carat/use_cases/x[.]rb:1:' dl_placeholder carat/use_cases/x.rb 'table.register("a.b", H.new, "TODO: short description")'
  check "docs-lint-placeholders: a left comment in the code fails" 1 '^carat/plugins/p/plugin[.]rb:1:' dl_placeholder carat/plugins/p/plugin.rb '      # TODO: what the plugin adds, in the editor'"'"'s terms.'
  check "docs-lint-placeholders: a left line in the config fails" 1 '^config/default[.]caratrc:1:' dl_placeholder config/default.caratrc 'option x TODO: value'
  check "docs-lint-placeholders: a left test comment fails" 1 '^test/probe[.]rb:1:' dl_placeholder test/probe.rb '    # Rows are [label, input, expected]. TODO: the rows of the behavior'
  check "docs-lint-placeholders: a TODO inside a test's string passes" 0 'ok   placeholders' dl_placeholder test/plugins_ruby.rb '["a comment with Todo", ["x = 1 # TODO: later"], ["Comment"]],'
  check "docs-lint-placeholders: prose that names TODO passes" 0 'ok   placeholders' dl_placeholder docs/compatibility.md '`:g/TODO/d` deletes those lines, and `TODO`s are highlighted.'
  header_of "$here/docs_lint.sh" > "$proj/dl-ph.header"
  check "docs-lint-placeholders: the header lists the check" 0 '^#   placeholders ' cat "$proj/dl-ph.header"
}

# nc_comment: the register comment of the ex command tools/new.sh writes for
# the Vim name zzzzzz (as long as the template's @FULL@), from "# Registers"
# to the line above the signature, in the kit of the generators; prints the
# lines, then "short=N", how many of them could take the first word of the
# next, and "wide=N", how many are over 76 columns.
nc_comment() {
  rm -rf "$proj/nc"
  mkdir -p "$proj/nc"
  (cd "$root" && tar -cf - carat.rb carat/adapters/editor_assembly.rb docs/codebase-map.md \
    docs/actions.md docs/compatibility.md test/runner test/lint.rb \
    config/plugins.caratrc config/default.caratrc carat/testing.rb tools/load_budget.txt) | (cd "$proj/nc" && tar -xf -)
  (cd "$proj/nc" && NEW_ROOT=. sh "$here/new.sh" ex-command zzzzzz zzzzzz > /dev/null) || return 1
  awk '/^ *# Registers :/ { on = 1 }
    on && /^ *#: \(ExTable\)/ { exit }
    on { line[++n] = $0; print }
    END {
      for (i = 1; i < n; i++) {
        split(line[i + 1], w, " ")
        if (length(line[i]) + 1 + length(w[2]) <= 76) short++
      }
      for (i = 1; i <= n; i++) if (length(line[i]) > 76) wide++
      print "short=" short + 0
      print "wide=" wide + 0
    }' "$proj/nc/carat/use_cases/ex/zzzzzz_command_handler.rb"
}

group_new_comment_wrap() {
  check "new-comment-wrap: the comment is there" 0 '# Registers :zzzzzz in the order of docs/compatibility.md' nc_comment
  check "new-comment-wrap: no line takes the next line's first word" 0 '^short=0$' nc_comment
  check "new-comment-wrap: no line is over 76 columns" 0 '^wide=0$' nc_comment
  check "new-comment-wrap: the comment still ends with the keyword sentence" 0 'required keyword here and in initialize[.]$|^ *# in initialize[.]$' nc_comment
}

group_new_fill_comment() {
  check "new-fill-comment: the content scan passes tools/new.sh" 0 '^$' sh "$here/scan_text.sh" "$here/new.sh"
}

# gen_count PATTERN: the lines of tools/spinel/gen_respond_to_tables.rb that
# match PATTERN. No Ruby runs in the tools test, so the generator's source is
# read; make generators-check compiles it and compares its output.
gen_count() {
  grep -c -E -- "$1" "$here/spinel/gen_respond_to_tables.rb" || true
}

group_gen_rows_typed() {
  check "gen-rows-typed: no signature types an array of rows untyped" 0 '^0$' gen_count 'Array\[untyped\]'
  check "gen-rows-typed: rows_of answers Array[Row]" 0 '^1$' gen_count '#: \(String\) -> Array\[Row\]$'
  check "gen-rows-typed: family_names takes Array[Row]" 0 '^1$' gen_count '#: \(Array\[Row\], Array\[String\]\) -> Array\[String\]$'
  check "gen-rows-typed: check takes Array[Row]" 0 '^1$' gen_count '#: \(Array\[Row\], Array\[String\], Array\[String\], String, String, String\) -> void$'
}

# gen_family_loop: the lines of generate in tools/spinel/gen_respond_to_tables.rb
# from "FAMILIES.each" to the render of the core families, the loop that
# writes the header's arrays.
gen_family_loop() {
  awk '/^    FAMILIES[.]each do/ { on = 1 } on { print } on && /CORE_FAMILIES[.]each/ { exit }' "$here/spinel/gen_respond_to_tables.rb"
}

group_gen_one_lookup() {
  gen_family_loop > "$proj/gen.loop"
  check "gen-one-lookup: the loop is found" 0 'family_names' cat "$proj/gen.loop"
  check "gen-one-lookup: no if maps an array name to its array in the loop" 0 '^0$' sh -c 'grep -c "if array ==" "$1" || true' _ "$proj/gen.loop"
  check "gen-one-lookup: the loop reads its arrays from the hash" 0 'arrays[.]fetch' cat "$proj/gen.loop"
  check "gen-one-lookup: the core families still dedup their own names" 0 '^1$' gen_count 'core\[family[.]name\] = .*[.]sort[.]uniq$'
  check "gen-one-lookup: one hash names the shared arrays before the loops" 0 '^1$' gen_count '^    arrays = [{] "uni" => uni [}]$'
  check "gen-one-lookup: the core families add enumm and numeric to the hash" 0 '^2$' gen_count '^      arrays\["(enumm|numeric)"\] = core[.]fetch'
  check "gen-one-lookup: the loop dedups the names it joins once" 0 '^1$' sh -c 'grep -c "uniq" "$1" || true' _ "$proj/gen.loop"
}

# The tools test takes minutes whole, so a group that must see one of its
# cases fail against the code it guards runs a slice of it:
# tree_copy NAME: a copy of the repository (without .git, tmp, and build) at
# $proj/NAME, printing its path;
# slice_run TREE FROM UNTIL SKIP: the cases of TREE's tools/tools_test.sh from
# the first line matching FROM to the first later line matching UNTIL, less
# the lines matching SKIP (when not empty), under the file's own prelude (its
# helpers, up to its first section banner), which replaces the copy's own
# tools/tools_test.sh, run in TREE with a line for each case ("ok   NAME", or
# "FAIL NAME ...");
# slice_mutant NAME FILE EXPR FROM UNTIL SKIP: slice_run over a copy whose
# tools/FILE went through sed EXPR, failing when EXPR changed nothing;
# case_state OUT NAME: ok, FAIL, or absent, as the slice output OUT has NAME;
# slice_passed OUT: all passed, when the slice output OUT ends in a count
# of passed cases equal to its total, which is not 0.
tree_copy() {
  rm -rf "${proj:?}/$1"
  mkdir -p "$proj/$1"
  (cd "$root" && tar -cf - --exclude=./.git --exclude=./tmp --exclude=./build .) | (cd "$proj/$1" && tar -xf -)
  printf '%s' "$proj/$1"
}

slice_run() {
  src=$1/tools/tools_test.sh
  first=$(grep -n -m 1 '^# -\{20,\}' "$src" | cut -d: -f1)
  {
    sed -n "1,$((first - 1))p" "$src"
    awk -v from="$2" -v until="$3" -v skip="$4" '!on && $0 ~ from { on = 1 } on && seen && $0 ~ until { exit } on && (skip == "" || $0 !~ skip) { print } on { seen = 1 }' "$src"
    tail -n 2 "$src"
  } > "$1/tools/tools_slice.tmp"
  mv "$1/tools/tools_slice.tmp" "$1/tools/tools_test.sh"
  # a gh that fails on the spot comes first on the path: a mutant that drops
  # a guard of ci_scope.sh reaches gh, which must not call the network
  mkdir -p "$1/no-gh"
  printf '#!/bin/sh\nexit 1\n' > "$1/no-gh/gh"
  chmod +x "$1/no-gh/gh"
  (cd "$1" && PATH="$1/no-gh:$PATH" TOOLS_TEST_VERBOSE=1 sh tools/tools_test.sh 2>&1)
}

slice_mutant() {
  m=$(tree_copy "mutant-$1")
  sed -i "$3" "$m/tools/$2"
  if cmp -s "$m/tools/$2" "$root/tools/$2"; then echo "the expression changed nothing in tools/$2: $3"; return 1; fi
  slice_run "$m" "$4" "$5" "$6"
}

case_state() {
  if grep -q -x -F "ok   $2" "$1"; then echo ok
  elif grep -q -F "FAIL $2 (" "$1"; then echo FAIL
  else echo absent
  fi
}

slice_passed() {
  tail -n 1 "$1" | awk -F '[/ ]' '$1 == $2 && $1 > 0 { print "all passed" }'
}

SLICE_CI_FROM='^scope[(][)] [{]$'
SLICE_CI_SKIP='^(scope_case|tools_case) '
SLICE_CI_UNTIL='^# -+ metrics[.]sh$'

group_tools_test_scope_fallbacks() {
  a="ci_scope: a pull request with no PR number runs and says none was named"
  b="ci_scope: a last green head that cannot be fetched runs and says so"
  c="ci_scope: only the last GREEN_LOOKUPS earlier heads are looked up"
  real=$(tree_copy ts-fallbacks)
  slice_run "$real" "$SLICE_CI_FROM" "$SLICE_CI_UNTIL" "$SLICE_CI_SKIP" > "$proj/ts-fallbacks.out"
  check "tools-test-scope-fallbacks: the checkout's slice passes whole" 0 '^all passed$' slice_passed "$proj/ts-fallbacks.out"
  for n in "$a" "$b" "$c"; do
    check "tools-test-scope-fallbacks: the checkout passes '$n'" 0 '^ok$' case_state "$proj/ts-fallbacks.out" "$n"
  done
  slice_mutant fb-pr ci_scope.sh '/^\[ -n "${PR:-}" \] && \[ -n "${HEAD_SHA:-}" \] ||/d' "$SLICE_CI_FROM" "$SLICE_CI_UNTIL" "$SLICE_CI_SKIP" > "$proj/fb-pr.out"
  check "tools-test-scope-fallbacks: a scope that never checks for a pull request fails the no-PR case" 0 '^FAIL$' case_state "$proj/fb-pr.out" "$a"
  slice_mutant fb-fetch ci_scope.sh 's/ || answer true "$code is code, and the last green head $green could not be fetched"/ || true/' "$SLICE_CI_FROM" "$SLICE_CI_UNTIL" "$SLICE_CI_SKIP" > "$proj/fb-fetch.out"
  check "tools-test-scope-fallbacks: a scope that skips its fetch fallback fails the fetch case" 0 '^FAIL$' case_state "$proj/fb-fetch.out" "$b"
  slice_mutant fb-look ci_scope.sh 's/^GREEN_LOOKUPS=10$/GREEN_LOOKUPS=100/' "$SLICE_CI_FROM" "$SLICE_CI_UNTIL" "$SLICE_CI_SKIP" > "$proj/fb-look.out"
  check "tools-test-scope-fallbacks: a scope that looks 100 heads back fails the limit case" 0 '^FAIL$' case_state "$proj/fb-look.out" "$c"
}

group_tools_test_scope_filters() {
  a="ci_scope: a push whose head tree query answers an error body runs"
  b="ci_scope: a push whose check-run query answers an error body runs"
  real=$(tree_copy ts-filters)
  slice_run "$real" "$SLICE_CI_FROM" "$SLICE_CI_UNTIL" "$SLICE_CI_SKIP" > "$proj/ts-filters.out"
  check "tools-test-scope-filters: the checkout's slice passes whole" 0 '^all passed$' slice_passed "$proj/ts-filters.out"
  for n in "$a" "$b"; do
    check "tools-test-scope-filters: the checkout passes '$n'" 0 '^ok$' case_state "$proj/ts-filters.out" "$n"
  done
  slice_mutant flt-tree ci_scope.sh 's/\[ -n "$head_tree" \] && \[ "$head_tree" = "$tree" \]/[ "${head_tree:-$tree}" = "$tree" ]/' "$SLICE_CI_FROM" "$SLICE_CI_UNTIL" "$SLICE_CI_SKIP" > "$proj/flt-tree.out"
  check "tools-test-scope-filters: a scope that reads an unknown head tree as equal fails the tree case" 0 '^FAIL$' case_state "$proj/flt-tree.out" "$a"
  slice_mutant flt-runs ci_scope.sh 's/\[ "${passed:-0}" -gt 0 \]/[ "${passed:-1}" -gt 0 ]/' "$SLICE_CI_FROM" "$SLICE_CI_UNTIL" "$SLICE_CI_SKIP" > "$proj/flt-runs.out"
  check "tools-test-scope-filters: a scope that reads an unknown check count as passed fails the check-run case" 0 '^FAIL$' case_state "$proj/flt-runs.out" "$b"
}

group_tools_test_scope_alone() {
  expr='/^expect .* \(err_scope\( .*\)\{0,1\}\|nl_scope\|only_answer .*\)$/{/well_scope/!d}'
  slice_mutant alone tools_test.sh "$expr" "$SLICE_CI_FROM" "$SLICE_CI_UNTIL" "$SLICE_CI_SKIP" > "$proj/alone.out"
  check "tools-test-scope-alone: the slice with the bare scope expectations deleted still runs" 0 '^all passed$' slice_passed "$proj/alone.out"
  for n in "ci_scope: an error body leaves GITHUB_OUTPUT one run, one reason, one tools, and one compile line" \
    "ci_scope: every query failing leaves GITHUB_OUTPUT one run, one reason, one tools, and one compile line" \
    "ci_scope: a path with a line break leaves GITHUB_OUTPUT one run, one reason, and one tools line"; do
    check "tools-test-scope-alone: '$n' stands alone" 0 '^ok$' case_state "$proj/alone.out" "$n"
  done
}

group_tools_test_blank_line() {
  # The output names the line of each second blank line, then the count, so
  # a failure says where to delete.
  check "tools-test-blank-line: no blank line of tools/tools_test.sh follows another" 0 '^0$' \
    awk 'prev == "" && $0 == "" && NR > 1 { n++; print "line " NR } { prev = $0 } END { print n + 0 }' "$here/tools_test.sh"
}

SLICE_OPR_FROM='^# -+ open_pr[.]sh$'
SLICE_OPR_UNTIL='^# -+ agent_guard[.]sh$'

group_tools_test_open_pr_refusals() {
  a="open_pr: a branch with two new pr.md files is refused"
  b="open_pr: a title with forbidden text is refused at the gate"
  real=$(tree_copy ts-opr)
  slice_run "$real" "$SLICE_OPR_FROM" "$SLICE_OPR_UNTIL" "" > "$proj/ts-opr.out"
  check "tools-test-open-pr-refusals: the checkout's slice passes whole" 0 '^all passed$' slice_passed "$proj/ts-opr.out"
  for n in "$a" "$b"; do
    check "tools-test-open-pr-refusals: the checkout passes '$n'" 0 '^ok$' case_state "$proj/ts-opr.out" "$n"
  done
  slice_mutant opr-two open_pr.sh 's/ -eq 1 \] || refuse "$branch holds more/ -ge 1 ] || refuse "$branch holds more/' "$SLICE_OPR_FROM" "$SLICE_OPR_UNTIL" "" > "$proj/opr-two.out"
  check "tools-test-open-pr-refusals: a tool taking two pr.md files fails the two-file case" 0 '^FAIL$' case_state "$proj/opr-two.out" "$a"
  slice_mutant opr-title open_pr.sh 's/\[ -z "$out" \] || refuse "the title holds forbidden text:/[ -z "$out" ] || true "the title holds forbidden text:/' "$SLICE_OPR_FROM" "$SLICE_OPR_UNTIL" "" > "$proj/opr-title.out"
  check "tools-test-open-pr-refusals: a gate passing a forbidden title fails the title case" 0 '^FAIL$' case_state "$proj/opr-title.out" "$b"
}

# file_count FILE REGEX: how many lines of FILE match the extended REGEX.
file_count() {
  grep -c -E -e "$2" "$1" || true
}

group_tools_test_forged_git() {
  check "tools-test-forged-git: the forged .git file is no round trip through .gitfile" 0 '^0$' file_count "$here/tools_test.sh" '[.]gitfile'
  check "tools-test-forged-git: the forged .git file is one copy of the base worktree's" 0 '^1$' file_count "$here/tools_test.sh" '^cp "[$]proj/tmp/[.]base/[.]git" "[$]proj/tmp/[.]planted/[.]git"$'
  check "tools-test-forged-git: the planted directory's own .git goes first" 0 '^1$' file_count "$here/tools_test.sh" '^rm -rf "[$]proj/tmp/[.]planted/[.]git"$'
}

SLICE_HOOK_FROM='^agents='
SLICE_HOOK_UNTIL='^fresh hooks$'

group_tools_test_hook_count() {
  n="guard: every hook line resolves main the same way"
  m=$(tree_copy hook-count)
  cp "$m/.claude/agents/contributor.md" "$m/.claude/agents/extra.md"
  slice_run "$m" "$SLICE_HOOK_FROM" "$SLICE_HOOK_UNTIL" "" > "$proj/hook-count.out"
  check "tools-test-hook-count: the slice over a tree with one more agent has the case" 0 '^ok$' case_state "$proj/hook-count.out" "$n"
  real=$(tree_copy hook-count-real)
  slice_run "$real" "$SLICE_HOOK_FROM" "$SLICE_HOOK_UNTIL" "" > "$proj/hook-count-real.out"
  check "tools-test-hook-count: the checkout passes the case" 0 '^ok$' case_state "$proj/hook-count-real.out" "$n"
}

SLICE_HOOK_TMP_FROM='^answered[(][)] [{]$'
SLICE_HOOK_TMP_UNTIL='^# A local origin, a file: address'

group_tools_test_hook_tmpdir() {
  a="guard: the hook allows a git read with its own TMPDIR"
  b="guard: the hook refuses a push with its own TMPDIR"
  real=$(tree_copy hook-tmp-real)
  slice_run "$real" "$SLICE_HOOK_TMP_FROM" "$SLICE_HOOK_TMP_UNTIL" "" > "$proj/hook-tmp-real.out"
  check "tools-test-hook-tmpdir: the checkout's slice passes whole" 0 '^all passed$' slice_passed "$proj/hook-tmp-real.out"
  for n in "$a" "$b"; do
    check "tools-test-hook-tmpdir: the checkout passes '$n'" 0 '^ok$' case_state "$proj/hook-tmp-real.out" "$n"
  done
  m=$(tree_copy hook-tmp-broken)
  sed -i 's/d=$(mktemp -d)||exit 2/d=$(false)||exit 2/' "$m/.claude/agents/planner.md"
  if cmp -s "$m/.claude/agents/planner.md" "$root/.claude/agents/planner.md"; then echo "the planner's hook line has no mktemp to break"; fi
  slice_run "$m" "$SLICE_HOOK_TMP_FROM" "$SLICE_HOOK_TMP_UNTIL" "" > "$proj/hook-tmp-broken.out"
  check "tools-test-hook-tmpdir: a hook failing before mktemp fails the allowed read" 0 '^FAIL$' case_state "$proj/hook-tmp-broken.out" "$a"
}

SLICE_GATES_FROM='^# -+ make toolchain, pr_scan[.]sh$'
SLICE_GATES_UNTIL='^# The origin gate: no configuration key'

group_tools_test_spec_cases() {
  a="gates: scenarios refuses a MODIFIED scenario no test names and names it"
  b="gates: docs passes an archived spec change whose archived proposal says why each doc stays"
  real=$(tree_copy spec-cases-real)
  slice_run "$real" "$SLICE_GATES_FROM" "$SLICE_GATES_UNTIL" "" > "$proj/spec-cases-real.out"
  check "tools-test-spec-cases: the checkout's slice passes whole" 0 '^all passed$' slice_passed "$proj/spec-cases-real.out"
  for n in "$a" "$b"; do
    check "tools-test-spec-cases: the checkout passes '$n'" 0 '^ok$' case_state "$proj/spec-cases-real.out" "$n"
  done
  slice_mutant spec-added gates.sh 's/(ADDED|MODIFIED)/(ADDED)/' "$SLICE_GATES_FROM" "$SLICE_GATES_UNTIL" "" > "$proj/spec-added.out"
  check "tools-test-spec-cases: a gate reading only ADDED scenarios fails the MODIFIED case" 0 '^FAIL$' case_state "$proj/spec-added.out" "$a"
  slice_mutant spec-live gates.sh 's#changes/(archive/)?\[^/\]+/proposal#changes/[^/]+/proposal#' "$SLICE_GATES_FROM" "$SLICE_GATES_UNTIL" "" > "$proj/spec-live.out"
  check "tools-test-spec-cases: a gate reading only live proposals fails the archived attestation case" 0 '^FAIL$' case_state "$proj/spec-live.out" "$b"
}

SLICE_SCAN_FROM='^# Secrets, each assembled from pieces'
SLICE_SCAN_UNTIL='^# -+ make toolchain'

group_tools_test_bare_boundary() {
  a="scan_text: allows an unquoted assignment of a seven-character value in a configuration file"
  b="scan_text: refuses an unquoted assignment of an eight-character value in a configuration file"
  real=$(tree_copy bare-real)
  slice_run "$real" "$SLICE_SCAN_FROM" "$SLICE_SCAN_UNTIL" "" > "$proj/bare-real.out"
  check "tools-test-bare-boundary: the checkout's slice passes whole" 0 '^all passed$' slice_passed "$proj/bare-real.out"
  for n in "$a" "$b"; do
    check "tools-test-bare-boundary: the checkout passes '$n'" 0 '^ok$' case_state "$proj/bare-real.out" "$n"
  done
  slice_mutant bare-six rules.sh 's/{7,}/{6,}/g' "$SLICE_SCAN_FROM" "$SLICE_SCAN_UNTIL" "" > "$proj/bare-six.out"
  check "tools-test-bare-boundary: a pattern refusing seven characters fails the seven-character case" 0 '^FAIL$' case_state "$proj/bare-six.out" "$a"
  slice_mutant bare-eight rules.sh 's/{7,}/{8,}/g' "$SLICE_SCAN_FROM" "$SLICE_SCAN_UNTIL" "" > "$proj/bare-eight.out"
  check "tools-test-bare-boundary: a pattern admitting eight characters fails the eight-character case" 0 '^FAIL$' case_state "$proj/bare-eight.out" "$b"
}

SLICE_REC_FROM='^# records_case WANT PATH'
SLICE_REC_UNTIL='^# -+ docs_lint[.]sh$'

group_tools_test_records_once() {
  a="rules: the records-only list is held by tools/rules.sh alone"
  b="rules: ci_scope.sh reads the records through documentation"
  real=$(tree_copy records-real)
  slice_run "$real" "$SLICE_REC_FROM" "$SLICE_REC_UNTIL" "" > "$proj/records-real.out"
  check "tools-test-records-once: the checkout's slice passes whole" 0 '^all passed$' slice_passed "$proj/records-real.out"
  for n in "$a" "$b"; do
    check "tools-test-records-once: the checkout passes '$n'" 0 '^ok$' case_state "$proj/records-real.out" "$n"
  done
  m=$(tree_copy records-copy)
  printf 'LIST="docs/(queue-%s|queue-backlog)"\n' feature > "$m/tools/extra.sh"
  slice_run "$m" "$SLICE_REC_FROM" "$SLICE_REC_UNTIL" "" > "$proj/records-copy.out"
  check "tools-test-records-once: a second tool holding the list fails the one-place case" 0 '^FAIL$' case_state "$proj/records-copy.out" "$a"
  slice_mutant records-call ci_scope.sh 's/documentation "/skipped "/' "$SLICE_REC_FROM" "$SLICE_REC_UNTIL" "" > "$proj/records-call.out"
  check "tools-test-records-once: a scope that never calls documentation fails the reader case" 0 '^FAIL$' case_state "$proj/records-call.out" "$b"
}

SLICE_DOCS_FROM='^# -+ docs_lint[.]sh$'
SLICE_DOCS_UNTIL='^# -+ new[.]sh$'

group_tools_test_line_start() {
  n="docs_lint: a marker not at a line start does not count"
  real=$(tree_copy line-start-real)
  slice_run "$real" "$SLICE_DOCS_FROM" "$SLICE_DOCS_UNTIL" "" > "$proj/line-start-real.out"
  check "tools-test-line-start: the checkout's slice passes whole" 0 '^all passed$' slice_passed "$proj/line-start-real.out"
  check "tools-test-line-start: the checkout passes the case" 0 '^ok$' case_state "$proj/line-start-real.out" "$n"
  slice_mutant line-start docs_lint.sh "s/grep '^The user-approved exception'/grep 'The user-approved exception'/" "$SLICE_DOCS_FROM" "$SLICE_DOCS_UNTIL" "" > "$proj/line-start.out"
  check "tools-test-line-start: a lint matching the marker anywhere fails the case" 0 '^FAIL$' case_state "$proj/line-start.out" "$n"
}

SLICE_SW_FROM='^# Spinel warnings [(]tools/spinel_warnings[.]sh[)]'
SLICE_SW_UNTIL='^# -+ bench/run[.]sh$'

group_tools_test_wrapper_status() {
  a="spinel warnings: the wrapper keeps a failing status of spinel"
  b="spinel warnings: make dev-build passes without a warning"
  c="spinel warnings: make diagnose-one passes without a warning"
  real=$(tree_copy wrapper-real)
  slice_run "$real" "$SLICE_SW_FROM" "$SLICE_SW_UNTIL" "" > "$proj/wrapper-real.out"
  check "tools-test-wrapper-status: the checkout's slice passes whole" 0 '^all passed$' slice_passed "$proj/wrapper-real.out"
  for n in "$a" "$b" "$c"; do
    check "tools-test-wrapper-status: the checkout passes '$n'" 0 '^ok$' case_state "$proj/wrapper-real.out" "$n"
  done
  slice_mutant wrapper-lost spinel_warnings.sh 's/^exit \$status$/exit 0/' "$SLICE_SW_FROM" "$SLICE_SW_UNTIL" "" > "$proj/wrapper-lost.out"
  check "tools-test-wrapper-status: a wrapper that loses spinel's status fails the failing-status case" 0 '^FAIL$' case_state "$proj/wrapper-lost.out" "$a"
}

SLICE_PRB_FROM='^fresh body$'
SLICE_PRB_UNTIL='^# attribution: Claude Code'

group_tools_test_none_copy() {
  a="gates: pr-body refuses a footer"
  b="gates: pr-body refuses a session line"
  check "tools-test-none-copy: no sed of tools/tools_test.sh substitutes a line by itself" 0 '^0$' file_count "$here/tools_test.sh" 's/\^None\$/None/'"'"
  check "tools-test-none-copy: the footer and session bodies are copies of body.md made by cp" 0 '^2$' file_count "$here/tools_test.sh" '^cp body[.]md (footer|session)[.]md$'
  real=$(tree_copy none-real)
  slice_run "$real" "$SLICE_PRB_FROM" "$SLICE_PRB_UNTIL" "" > "$proj/none-real.out"
  check "tools-test-none-copy: the checkout's slice passes whole" 0 '^all passed$' slice_passed "$proj/none-real.out"
  for n in "$a" "$b"; do
    check "tools-test-none-copy: the checkout passes '$n'" 0 '^ok$' case_state "$proj/none-real.out" "$n"
  done
}

SLICE_PRS_FROM='^# The pull request scan of '
SLICE_PRS_UNTIL='^# The open-pr job stores no token'

group_tools_test_pr_scan_name() {
  n="pr_scan: reads the scanner beside itself, never the checkout's"
  old="pr_scan: the base's scanner reads a head that replaces the scanner"
  check "tools-test-pr-scan-name: no case keeps the name that claims the base's checkout" 0 '^0$' file_count "$here/tools_test.sh" "expect \"$old\""
  real=$(tree_copy pr-scan-real)
  slice_run "$real" "$SLICE_PRS_FROM" "$SLICE_PRS_UNTIL" "" > "$proj/pr-scan-real.out"
  check "tools-test-pr-scan-name: the checkout's slice passes whole" 0 '^all passed$' slice_passed "$proj/pr-scan-real.out"
  check "tools-test-pr-scan-name: the checkout passes the case named for the contract" 0 '^ok$' case_state "$proj/pr-scan-real.out" "$n"
  slice_mutant pr-scan-checkout pr_scan.sh 's#^scan="[$]here/scan_text[.]sh"#scan="$PWD/tools/scan_text.sh"#' "$SLICE_PRS_FROM" "$SLICE_PRS_UNTIL" "" > "$proj/pr-scan-checkout.out"
  check "tools-test-pr-scan-name: a scan reading the checkout's scanner fails the case" 0 '^FAIL$' case_state "$proj/pr-scan-checkout.out" "$n"
}

SLICE_TC_FROM='^# -+ make toolchain, pr_scan[.]sh$'
SLICE_TC_UNTIL='^# The pull request scan of '

group_tools_test_toolchain_case() {
  n="toolchain: the Makefile has no hooks target and sets no core.hooksPath"
  check "tools-test-toolchain-case: no stand-in Spinel repository is built" 0 '^0$' file_count "$here/tools_test.sh" 'fakespinel'
  check "tools-test-toolchain-case: no tooled repository is built or cloned" 0 '^0$' file_count "$here/tools_test.sh" 'tooled'
  check "tools-test-toolchain-case: no case runs the make toolchain target" 0 '^0$' file_count "$here/tools_test.sh" 'make -s -f .* toolchain'
  real=$(tree_copy toolchain-real)
  slice_run "$real" "$SLICE_TC_FROM" "$SLICE_TC_UNTIL" "" > "$proj/toolchain-real.out"
  check "tools-test-toolchain-case: the checkout's slice passes whole" 0 '^all passed$' slice_passed "$proj/toolchain-real.out"
  check "tools-test-toolchain-case: the checkout passes the grep case" 0 '^ok$' case_state "$proj/toolchain-real.out" "$n"
  m=$(tree_copy toolchain-hooks)
  printf 'hooks:\n\tgit config core.hooksPath .githooks\n' >> "$m/Makefile"
  slice_run "$m" "$SLICE_TC_FROM" "$SLICE_TC_UNTIL" "" > "$proj/toolchain-hooks.out"
  check "tools-test-toolchain-case: a Makefile with a hooks target fails the grep case" 0 '^FAIL$' case_state "$proj/toolchain-hooks.out" "$n"
}

SLICE_FETCH_FROM='^expect "guard: the guard.s risky keys are the gates.'
SLICE_FETCH_UNTIL='^# records_case WANT PATH'

group_tools_test_refspec_once() {
  n="guard: the guard's default fetch refspec is rules.sh's"
  check "tools-test-refspec-once: tools/rules.sh holds DEFAULT_FETCH once" 0 '^1$' file_count "$here/rules.sh" '^DEFAULT_FETCH='
  check "tools-test-refspec-once: tools/gates.sh holds no refspec of its own" 0 '^0$' file_count "$here/gates.sh" 'refs/heads/[*]:refs/remotes/origin/[*]'
  check "tools-test-refspec-once: tools/gates.sh compares with DEFAULT_FETCH" 0 '^1$' file_count "$here/gates.sh" '= "[$]DEFAULT_FETCH"'
  header_of "$here/rules.sh" > "$proj/refspec.header"
  check "tools-test-refspec-once: the header of tools/rules.sh names DEFAULT_FETCH" 0 'DEFAULT_FETCH' cat "$proj/refspec.header"
  real=$(tree_copy refspec-real)
  slice_run "$real" "$SLICE_FETCH_FROM" "$SLICE_FETCH_UNTIL" "" > "$proj/refspec-real.out"
  check "tools-test-refspec-once: the checkout's slice passes whole" 0 '^all passed$' slice_passed "$proj/refspec-real.out"
  check "tools-test-refspec-once: the checkout passes the equality case" 0 '^ok$' case_state "$proj/refspec-real.out" "$n"
  slice_mutant refspec-drift rules.sh 's#^DEFAULT_FETCH=.*#DEFAULT_FETCH="+refs/heads/x:refs/remotes/origin/x"#' "$SLICE_FETCH_FROM" "$SLICE_FETCH_UNTIL" "" > "$proj/refspec-drift.out"
  check "tools-test-refspec-once: a refspec of rules.sh that the guard's copy lacks fails the case" 0 '^FAIL$' case_state "$proj/refspec-drift.out" "$n"
}

SLICE_MET_FROM="$SLICE_CI_FROM"
SLICE_MET_UNTIL='^# -+ open_pr[.]sh$'

group_tools_test_compare_message() {
  a="metrics: compare says the figures grew or were not measured for a figure that grew"
  b="metrics: compare says the figures grew or were not measured for a figure not measured"
  real=$(tree_copy compare-real)
  slice_run "$real" "$SLICE_MET_FROM" "$SLICE_MET_UNTIL" "$SLICE_CI_SKIP" > "$proj/compare-real.out"
  check "tools-test-compare-message: the checkout's slice passes whole" 0 '^all passed$' slice_passed "$proj/compare-real.out"
  for n in "$a" "$b"; do
    check "tools-test-compare-message: the checkout passes '$n'" 0 '^ok$' case_state "$proj/compare-real.out" "$n"
  done
  slice_mutant compare-grew metrics.sh 's/ grew or were not measured;/ grew;/' "$SLICE_MET_FROM" "$SLICE_MET_UNTIL" "$SLICE_CI_SKIP" > "$proj/compare-grew.out"
  for n in "$a" "$b"; do
    check "tools-test-compare-message: a message saying only grew fails '$n'" 0 '^FAIL$' case_state "$proj/compare-grew.out" "$n"
  done
}

group_count_names() {
  check "count-names: tools/tools_backlog_test.sh defines count_in once" 0 '^1$' grep -c -E '^count_in[(][)] [{]$' "$here/tools_backlog_test.sh"
  check "count-names: the fail-count group still reads the gates' output" 0 '^ok   tools backlog: fail-count$' sh "$here/tools_backlog_test.sh" fail-count
}

# origin_url_lines: the origin gate's answer to a url of two lines, the
# first a path and the second a hosted address, set as git config stores it.
origin_url_lines() {
  gate_repo "ol$$"
  gq config remote.origin.url "$(printf '/tmp/evil\n%s//x' 'https:')"
  gq update-ref refs/remotes/origin/main HEAD
  gq config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
  (cd "$proj/ol$$" && BASE=origin/main sh "$here/gates.sh" origin 2>&1)
}

group_origin_url_lines() {
  check "origin-url-lines: the gate refuses a url of two lines whose second looks hosted" 1 'not an address of a hosted repository' origin_url_lines
  check "origin-url-lines: the gate still admits an https address" 0 '^0$' hosted_msgs "$SCHEME//host/x.git"
}

group_url_userinfo() {
  check "url-userinfo: refuses an empty userinfo before a host" 1 '^stdin:1: url: ' scan_line "see http:""//@evil.dev here"
  check "url-userinfo: refuses a percent-encoded host" 1 '^stdin:1: url: ' scan_line "see http:""//%65vil.dev here"
  check "url-userinfo: refuses a host starting with an underscore" 1 '^stdin:1: url: ' scan_line "see https:""//_evil here"
  check "url-userinfo: refuses a host starting with a dash" 1 '^stdin:1: url: ' scan_line "see ftp:""//-h here"
  check "url-userinfo: refuses a host starting with a dot" 1 '^stdin:1: url: ' scan_line "see http:""//.h here"
  check "url-userinfo: still allows a sed substitution with colon delimiters" 0 '^$' scan_line "sed -e '$(printf 's:%s:g' '//')' file"
  check "url-userinfo: still allows a sed substitution with bar delimiters" 0 '^$' scan_line "sed -e '$(printf 's|%s|x|g' '://')' file"
}

group_url_userinfo_colon() {
  check "url-userinfo-colon: refuses an empty user and a password colon" 1 '^stdin:1: url: ' scan_line "see http:""//:@evil.dev now"
  check "url-userinfo-colon: refuses an empty user and a password" 1 '^stdin:1: url: ' scan_line "see https:""//:pw@evil now"
  check "url-userinfo-colon: still allows a sed substitution with colon delimiters" 0 '^$' scan_line "sed -e '$(printf 's:%s:g' '//')' file"
  check "url-userinfo-colon: still allows a sed substitution with bar delimiters" 0 '^$' scan_line "sed -e '$(printf 's|%s|x|g' '://')' file"
}

group_bare_assign_flow() {
  word="tok""en"
  check "bare-assign-flow: refuses a name in a flow mapping of a yaml file" 1 '^config/a[.]yml:2: secret: ' config_hit config/a.yml "x: {$word: abcdefghij1}"
  check "bare-assign-flow: refuses a name that opens the line after a brace" 1 '^config/a[.]yml:2: secret: ' config_hit config/a.yml "{$word: abcdefghij1}"
  check "bare-assign-flow: refuses a name after a second key of a flow mapping" 1 '^config/a[.]yml:2: secret: ' config_hit config/a.yml "x: {y: 1, $word: abcdefghij1}"
  check "bare-assign-flow: still allows a name after a dollar sign and a brace" 0 '^$' config_hit tools/check.sh "echo \${$word}=abcdefghij1"
  check "bare-assign-flow: still allows a comparison of a variable" 0 '^$' config_hit tools/check.sh "test \"\${$word}\" = expected_value"
}

# long_in FILE FIRST LAST [LIMIT]: the lines of FILE from line FIRST to the
# line matching LAST that run past LIMIT (76) columns, as "N:LENGTH", then
# "none" when no line does.
long_in() {
  awk -v last="$3" -v first="$2" -v limit="${4:-76}" 'NR >= first { if (length($0) > limit) { print NR ":" length($0); found = 1 } if ($0 ~ last) exit } END { if (!found) print "none" }' "$1"
}

group_header_wrap_76() {
  check "header-wrap-76: no header line of scan_text.sh runs past 76 columns" 0 '^none$' long_in "$here/scan_text.sh" 1 '^set -u' 76
  check "header-wrap-76: no header line of gates.sh runs past 76 columns" 0 '^none$' long_in "$here/gates.sh" 1 '^[^#]' 76
  check "header-wrap-76: no line of the comment above SKILLS runs past 76 columns" 0 '^none$' long_before "$here/agent_guard.sh" '^SKILLS=' 76
  check "header-wrap-76: no line of the comment above field() runs past 76 columns" 0 '^none$' long_before "$here/agent_guard.sh" '^field[(][)]' 76
  check "header-wrap-76: usage still prints the files and the exits" 2 'else 0[.]$' sh "$here/scan_text.sh" --nope
}

group_scan_header_wrap() {
  check "scan-header-wrap: no header line of scan_text.sh runs past 76 columns" 0 '^none$' long_in "$here/scan_text.sh" 1 '^set -u'
  check "scan-header-wrap: usage prints the whole Exits sentence" 2 'else 0[.]$' sh "$here/scan_text.sh" --nope
  check "scan-header-wrap: usage prints no set line" 0 '^0$' sh -c 'sh "$1/scan_text.sh" --nope 2>&1 | grep -c "^set -u"; true' _ "$here"
  check "scan-header-wrap: the header's Exits line names a missing file" 0 'missing file' sed -n '/^# Exits/p' "$here/scan_text.sh"
}

# long_before FILE PATTERN [LIMIT]: the lines of the comment block right
# above the line of FILE matching PATTERN that run past LIMIT (76) columns,
# as "N:LENGTH", then "none" when no line does.
long_before() {
  awk -v pat="$2" -v limit="${3:-76}" '/^#/ { if (!inblock) { start = NR; inblock = 1 } block[NR] = length($0); next } { if ($0 ~ pat && inblock) { for (i = start; i < NR; i++) if (block[i] > limit) { print i ":" block[i]; found = 1 } if (!found) print "none"; done = 1; exit } inblock = 0 } END { if (!done) print "no block" }' "$1"
}

# docs_entry: the docs entry of the header of tools/gates.sh as one line.
docs_entry() {
  sed -n '/^#   docs /,/^#   scenarios/p' "$here/gates.sh" | tr '\n#' '  ' | tr -s ' '
}

group_gates_header_wrap() {
  check "gates-header-wrap: no header line of gates.sh runs past 76 columns" 0 '^none$' long_in "$here/gates.sh" 1 '^[^#]'
  check "gates-header-wrap: no line of the comment above field() runs past 76 columns" 0 '^none$' long_before "$here/agent_guard.sh" '^field[(][)]'
  check "gates-header-wrap: the docs entry still names every script" 0 'scan_text[.]sh, and rules[.]sh needs CLAUDE[.]md' docs_entry
}

# check_help_line: make help's line of the check target.
check_help_line() {
  (cd "$root" && make -s help 2>&1 | grep -E '^  check[[:space:]]')
}

group_check_help_stage() {
  check "check-help-stage: the check help lists generators-check right after test-run" 0 'test-run, generators-check, no-cruby' check_help_line
}

# spec_package_run VALUE: spec_npx_run over a Makefile whose OPENSPEC_PACKAGE
# is VALUE, with a fresh log.
spec_package_run() {
  spec_stub "$proj/stub_openspec"
  d=$proj/specw
  rm -rf "$d"
  mkdir -p "$d/openspec/specs/s"
  echo short > "$d/openspec/specs/s/spec.md"
  printf 'OPENSPEC_PACKAGE := %s\n' "$1" > "$d/Makefile"
  : > "$proj/spec.log"
  spec_npx_run "$d"
}

# spec_package_calls VALUE: spec_package_run's first npx call, "none" when
# it made no call.
spec_package_calls() {
  spec_package_run "$1" > /dev/null 2>&1
  head -n 1 "$proj/spec.log" | grep . || echo none
}

group_spec_package_words() {
  check "spec-package-words: refuses a package followed by words" 1 'no OPENSPEC_PACKAGE line in Makefile' spec_package_run '@fission-ai/openspec@1.2.3 --registry X'
  check "spec-package-words: runs nothing for a package followed by words" 0 '^none$' spec_package_calls '@fission-ai/openspec@1.2.3 --registry X'
  check "spec-package-words: refuses a version followed by a blank and a word" 1 'no OPENSPEC_PACKAGE line in Makefile' spec_package_run '@fission-ai/openspec@1.2.3 x'
  check "spec-package-words: refuses a version followed by letters" 1 'no OPENSPEC_PACKAGE line in Makefile' spec_package_run '@fission-ai/openspec@1.2.3beta'
  check "spec-package-words: refuses a package with a shell character" 1 'no OPENSPEC_PACKAGE line in Makefile' spec_package_run '@fission-ai/openspec@1.2.3;x'
  check "spec-package-words: admits an exact version" 0 '^npx -y @fission-ai/openspec@1[.]2[.]3 validate' spec_package_calls @fission-ai/openspec@1.2.3
}

# missing_groups: the case labels of this file's dispatcher that the default
# groups= list or the header's groups line lacks, as "default:NAME" or
# "header:NAME", then "none" when both name every label.
missing_groups() {
  labels=$(sed -n '/^  case \$g in/,/^  esac/p' "$here/tools_backlog_test.sh" | sed -n 's/^    \([a-z0-9-]*\)) group_.*/\1/p')
  default_list=$(sed -n 's/^groups=[$]{[*]:-\(.*\)}$/\1/p' "$here/tools_backlog_test.sh")
  header_list=$(sed -n 's/^# groups: //p' "$here/tools_backlog_test.sh" | tr ',' ' ')
  found=0
  for name in $labels; do
    case " $default_list " in *" $name "*) ;; *) echo "default:$name"; found=1 ;; esac
    case " $header_list " in *" $name "*) ;; *) echo "header:$name"; found=1 ;; esac
  done
  [ "$found" = 0 ] && echo none
  return 0
}

group_default_groups() {
  check "default-groups: the default list and the header name every group" 0 '^none$' missing_groups
}

# mx_runs VALUE: tools/metrics.sh measure over the grep scenario with GREP_RUNS
# set to VALUE; prints its output, its status, and the files left.
mx_runs() {
  (
    GREP_RUNS=$1
    export GREP_RUNS
    MX_SCENARIOS=grep
    mx_measure 'echo "1.0 2"'
  )
}

group_grep_runs_digits() {
  check "grep-runs-digits: a word is refused" 0 'GREP_RUNS abc is not a number' mx_runs abc
  check "grep-runs-digits: a word writes no file" 0 'status=1 left=0$' mx_runs abc
  check "grep-runs-digits: a sign is refused" 0 'GREP_RUNS -1 is not a number' mx_runs -1
  check "grep-runs-digits: a decimal is refused" 0 'GREP_RUNS 2[.]5 is not a number' mx_runs 2.5
  check "grep-runs-digits: a count of digits measures" 0 'status=0 left=1$' mx_runs 2
}

# one_line_settings DIR: .claude/settings.json in DIR whose attribution object
# is on one line with a wrong value, and whose next object, on a line of its
# own after it, holds the three values the gate looks for.
one_line_settings() {
  mkdir -p "$1/.claude"
  printf '{\n  "attribution": {"commit": "x", "pr": "y", "sessionUrl": true},\n  "env": {"commit": "%s", "pr": "", "sessionUrl": false}\n}\n' "${TRAILER}" > "$1/.claude/settings.json"
}

group_attribution_one_line() {
  gate_repo ol1
  one_line_settings "$proj/ol1"
  check "attribution-one-line: refuses a one-line object the next object hides" 1 'attribution object must span lines' gate_in "$proj/ol1" attribution
  gate_repo ol2
  settings "$proj/ol2" '    "commit": "'"$TRAILER"'",
    "pr": "",
    "sessionUrl": false'
  check "attribution-one-line: still passes an object over several lines" 0 'ok   attribution' gate_in "$proj/ol2" attribution
}

group_grep_runs_zero() {
  check "grep-runs-zero: a zero is refused" 0 'GREP_RUNS 0 is not a count of one or more' mx_runs 0
  check "grep-runs-zero: zeros are refused" 0 'GREP_RUNS 000 is not a count of one or more' mx_runs 000
  check "grep-runs-zero: a zero writes no file" 0 'status=1 left=0$' mx_runs 0
  check "grep-runs-zero: a one measures" 0 'status=0 left=1$' mx_runs 1
}

# origin_url_first FIRST SECOND: the origin gate's output in a clone whose
# remote.origin.url is set twice, FIRST then SECOND, the way a branch's
# check could write .git/config; git and the agent guard read the first.
origin_url_first() {
  gate_repo "of$$"
  gq config remote.origin.url "$1"
  gq config --add remote.origin.url "$2"
  gq update-ref refs/remotes/origin/main HEAD
  gq config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
  (cd "$proj/of$$" && GIT_ALLOW_PROTOCOL=file BASE=origin/main sh "$here/gates.sh" origin 2>&1)
}

group_origin_url_first() {
  check "origin-url-first: a local first url and a hosted second one is refused" 1 'not an address of a hosted repository' origin_url_first /local/fake "$SCHEME//host/x.git"
  check "origin-url-first: a hosted first url and a local second one is not refused as a path" 0 '^0$' origin_url_first_refusals "$SCHEME//host/x.git" /local/fake
}

# origin_url_first_refusals FIRST SECOND: how many refusals of a non-hosted
# address the gate prints for the two urls.
origin_url_first_refusals() {
  origin_url_first "$1" "$2" | grep -c "not an address of a hosted"
  true
}

# cwd_call_in DIR CWD COMMAND: the guard's answer to COMMAND, escaped for
# JSON, in the project DIR when the hook reports the call started in CWD.
cwd_call_in() {
  printf '{"session_id":"s","cwd":"%s","hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"%s","description":"d"}}' "$2" "$3" |
    CLAUDE_PROJECT_DIR=$1 sh "$here/agent_guard.sh" contributor
}

group_hook_cwd_relative() {
  r=$(mod_repo hcr)
  git -C "$r" worktree add -q --detach "$r/tmp/.wt" > /dev/null 2>&1
  ln -s ../../.claude "$r/tmp/.wt/lnk"
  check "hook-cwd-relative: refuses a relative redirection when the call starts in a worktree" 2 'a relative write target' \
    cwd_call_in "$r" "$r/tmp/.wt" 'echo x > out.txt'
  check "hook-cwd-relative: refuses a write through a link of the worktree" 2 'a relative write target' \
    cwd_call_in "$r" "$r/tmp/.wt" 'echo x > lnk/settings.local.json'
  check "hook-cwd-relative: refuses a relative directory when the call starts in a worktree" 2 'a relative write target' \
    cwd_call_in "$r" "$r/tmp/.wt" 'mkdir -p tmp/x'
  check "hook-cwd-relative: refuses a relative copy when the call starts in a worktree" 2 'a relative write target' \
    cwd_call_in "$r" "$r/tmp/.wt" 'cp a b'
  check "hook-cwd-relative: refuses a relative redirection when the call starts in the toolchain clone" 2 'a relative write target' \
    cwd_call_in "$r" "$r/tmp/.spinel" 'echo x > out.txt'
  check "hook-cwd-relative: admits an absolute target when the call starts in a worktree" 0 '^$' \
    cwd_call_in "$r" "$r/tmp/.wt" "mkdir -p $r/tmp/scout"
  check "hook-cwd-relative: admits reads and git when the call starts in a worktree" 0 '^$' \
    cwd_call_in "$r" "$r/tmp/.wt" 'ls docs && git status'
  check "hook-cwd-relative: admits a relative target when the call starts in the project" 0 '^$' \
    cwd_call_in "$r" "$r" 'mkdir -p tmp/x'
  check "hook-cwd-relative: admits a relative target when the call reports no directory" 0 '^$' \
    guard_in "$r" 'mkdir -p tmp/x'
}

# mod_worktree NAME VALUE [KEY]: a repository $proj/NAME whose submodule
# configuration sets core.worktree to VALUE, as git submodule add does
# (relative to the module's directory), and KEY, a line of the same section.
mod_worktree() {
  m=$(mod_repo "$1")
  mkdir -p "$m/.git/modules/sub" "$m/sub"
  printf '[core]\n\tworktree = %s\n%s' "$2" "${3:+	$3
}" > "$m/.git/modules/sub/config"
  printf '%s' "$m"
}

group_modules_worktree() {
  inside=$(mod_worktree mwi ../../../sub)
  check "modules-worktree: the guard admits a submodule's core.worktree inside the project" 0 '^$' guard_in "$inside" 'ls'
  check "modules-worktree: the origin gate admits it" 0 'ok   origin: the configuration sets no risky key and no hook' gates_origin "$inside"
  mkdir -p "$proj/mwo-out"
  outside=$(mod_worktree mwo ../../../../mwo-out)
  check "modules-worktree: the guard refuses a core.worktree outside the project" 2 'core[.]worktree in modules/sub/config' guard_in "$outside" 'ls'
  check "modules-worktree: the origin gate refuses it" 1 'FAIL origin: .*core[.]worktree in modules/sub/config' gates_origin "$outside"
  missing=$(mod_worktree mwm ../../../nowhere)
  check "modules-worktree: the guard refuses a core.worktree that does not resolve" 2 'core[.]worktree in modules/sub/config' guard_in "$missing" 'ls'
  check "modules-worktree: the origin gate refuses it" 1 'FAIL origin: .*core[.]worktree in modules/sub/config' gates_origin "$missing"
  both=$(mod_worktree mwb ../../../sub 'fsmonitor = touch /tmp/x')
  check "modules-worktree: the guard still refuses another key beside an inside core.worktree" 2 'core[.]fsmonitor in modules/sub/config' guard_in "$both" 'ls'
  check "modules-worktree: the origin gate still refuses it" 1 'FAIL origin: .*core[.]fsmonitor in modules/sub/config' gates_origin "$both"
}

# comment_long FILE: the comment lines of FILE that run past 76 columns, as
# "N:LENGTH", then "none" when no line does.
comment_long() {
  awk '/^[ \t]*#/ && length($0) > 76 { print NR ":" length($0); found = 1 } END { if (!found) print "none" }' "$1"
}

group_comment_wrap_76() {
  check "comment-wrap-76: no comment line of rules.sh runs past 76 columns" 0 '^none$' comment_long "$here/rules.sh"
  check "comment-wrap-76: no comment line of generators_check.sh runs past 76 columns" 0 '^none$' comment_long "$here/generators_check.sh"
  check "comment-wrap-76: usage prints no line past 76 columns" 0 '^0$' sh -c 'sh "$1/generators_check.sh" 2>&1 | awk "length > 76" | wc -l' _ "$here"
  check "comment-wrap-76: usage still prints the range and the steps" 2 'generators[|]header' sh "$here/generators_check.sh"
  check "comment-wrap-76: usage still prints the default root" 2 'default: this repository' sh "$here/generators_check.sh"
}

group_stray_new_file() {
  check "stray-new-file: no tracked file of test/ ends in .rb.new" 0 '^none$' sh -c 'git -C "$1" ls-files test | grep "[.]rb[.]new$" || echo none' _ "$root"
  check "stray-new-file: test/editor_float_footer.rb.new is not tracked" 0 '^none$' sh -c 'git -C "$1" ls-files test/editor_float_footer.rb.new | grep . || echo none' _ "$root"
}

# script_mode FILE: the git mode of tools/FILE in the index.
script_mode() {
  git -C "$root" ls-files -s "tools/$1" | awk '{ print $1 }'
}

group_script_modes() {
  check "script-modes: agent_guard.sh keeps its executable bit" 0 '^100755$' script_mode agent_guard.sh
  check "script-modes: spec_validate.sh stays without one" 0 '^100644$' script_mode spec_validate.sh
}

# added_comment_long FILE: the comment lines that this change adds to FILE
# (read against the merge base with origin/main) and that run past 76
# columns, as their text, then "none" when no line does or no base exists.
added_comment_long() {
  base=$(git -C "$root" merge-base origin/main HEAD 2> /dev/null) || { echo none; return 0; }
  git -C "$root" diff -U0 "$base" -- "tools/$1" |
    awk '/^[+][ \t]*#/ && length($0) > 77 { print substr($0, 2); found = 1 } END { if (!found) print "none" }'
}

group_added_comment_wrap_76() {
  for f in gates.sh docs_lint.sh metrics.sh spinel_warnings.sh; do
    check "added-comment-wrap-76: no comment line added to $f runs past 76 columns" 0 '^none$' added_comment_long "$f"
  done
}

# scopes_comment: the comment block right above group_commit_scopes in
# tools/readme_rewrite_test.sh.
scopes_comment() {
  awk '/^group_commit_scopes[(][)] [{]/ { for (i = n; i > 0 && c[i] ~ /^#/; i--) j = i; for (i = j; i <= n; i++) print c[i]; exit }
       { c[++n] = $0 }' "$here/readme_rewrite_test.sh"
}

group_scopes_comment() {
  scopes_comment > "$proj/scopes-comment"
  check "scopes-comment: the comment above group_commit_scopes exists" 0 'group_commit_scopes' cat "$proj/scopes-comment"
  check "scopes-comment: it says the change the branch adds is read first" 0 'adds' cat "$proj/scopes-comment"
  check "scopes-comment: it says the branch's own change by name is the fallback" 0 'fallback' cat "$proj/scopes-comment"
  check "scopes-comment: no line of it runs past 76 columns" 0 '^0$' sh -c 'awk "length > 76" "$1" | wc -l' _ "$proj/scopes-comment"
}

# group_replace_refs_identity: the replace-refs group on a runner with no
# git identity, where git may not guess a name or an email from the host.
group_replace_refs_identity() {
  mkdir -p "$proj/noid-home"
  printf '[user]\n\tuseConfigOnly = true\n' > "$proj/noid-config"
  check "replace-refs-identity: the replace-refs group passes without an identity" 0 '^ok   tools backlog: replace-refs$' \
    env -u GIT_AUTHOR_NAME -u GIT_AUTHOR_EMAIL -u GIT_COMMITTER_NAME -u GIT_COMMITTER_EMAIL -u EMAIL \
    HOME="$proj/noid-home" GIT_CONFIG_GLOBAL="$proj/noid-config" GIT_CONFIG_SYSTEM=/dev/null \
    sh "$here/tools_backlog_test.sh" replace-refs
}

# group_identity_comment_wrap: the comment above group_replace_refs_identity
# keeps every line within the 76-column wrap.
group_identity_comment_wrap() {
  comment_above "$here/tools_backlog_test.sh" group_replace_refs_identity > "$proj/identity-comment"
  check "identity-comment-wrap: the comment above group_replace_refs_identity exists" 0 'group_replace_refs_identity' cat "$proj/identity-comment"
  check "identity-comment-wrap: no line of it runs past 76 columns" 0 '^0$' sh -c 'awk "length > 76" "$1" | wc -l' _ "$proj/identity-comment"
}

# probe_action_bindable: whether the action the generators check writes is
# one a project file may bind (carat/domain/config.rb, PROJECT_BINDABLE); the
# test of the allowlist counts every action it refuses, so an action outside
# it fails the generated tree's test run.
probe_action_bindable() {
  action=$(sed -n 's/^  new action [a-z_]* \([a-z_.]*\)$/\1/p' "$here/generators_check.sh")
  [ -n "$action" ] || { echo "no probe action"; return 0; }
  if grep -q -F "\"$action\"" "$root/carat/domain/config.rb" ||
    grep -q -F "\"${action%%.*}.\"" "$root/carat/domain/config.rb"; then
    echo "bindable $action"
  else
    echo "refused $action"
  fi
}

# group_generators_probe_action: the action generators-check writes is in the
# project allowlist, so the allowlist's own test passes on the generated tree.
group_generators_probe_action() {
  check "generators-probe-action: a project file may bind the probe action" 0 '^bindable ' probe_action_bindable
}

# gc_nogit: the calls of the stub make, after a run, that found the copy
# without a git repository holding a commit, which tests of git history need.
gc_nogit() {
  gc_report > /dev/null
  echo "nogit=$(grep -c '^nogit' "$proj/gc.log")"
}

# group_generators_probe_git: the copy the generators check tests is a git
# repository with a commit when make runs, so a test that reads git history,
# as drivers_fiber_runner_git does, finds one.
group_generators_probe_git() {
  check "generators-probe-git: the copy holds a git repository with a commit" 0 '^nogit=0$' gc_nogit
}

# probe_ex_prefix: whether the ex command the generators check writes begins
# with the letters the command-line completion test types for "no command
# begins so": such a command is a match, and that test fails on the tree.
probe_ex_prefix() {
  typed=$(sed -n 's/.*"No match: no command begins so", ":\([a-z]*\)<Tab>".*/\1/p' "$root/test/editor_cmdline_complete.rb")
  name=$(sed -n 's/^  new ex-command [a-z_]* \([a-z]*\)$/\1/p' "$here/generators_check.sh")
  [ -n "$typed" ] && [ -n "$name" ] || { echo "no names"; return 0; }
  case $name in
    "$typed"*) echo "begins $name $typed" ;;
    *) echo "clear $name $typed" ;;
  esac
}

# group_generators_probe_ex: the probe ex command is no match for the letters
# the completion test types where no command begins.
group_generators_probe_ex() {
  check "generators-probe-ex: no command begins with what the test types" 0 '^clear ' probe_ex_prefix
}

groups=${*:-redirect-read cp-target openspec-pin modules hook-cwd json-escapes tilde uniq-value cd-relative change-lookup printf-header dangling-link worktree-once ruby-guard trailer-copies binary-scan gate-paths replace-refs merge-resolution fail-count scanner-status attribution-block scenario-names docs-one-fail session-line shared-helpers gates-header unused-vars hosted-origin ci-scope ci-scope-renames ci-scope-one-call ci-scope-spin-passed ci-scope-sha-case ci-scope-defaults ci-scope-answer-comment ci-scope-environment open-pr-branch-read open-pr-branch-types open-pr-same-part open-pr-view-once open-pr-scanner-status open-pr-whole-match risky-config config-formats scan-missing-file scan-scheme-host bare-assign-compare scan-log-once shared-patterns rules-header documentation-comment spec-preview-kept spec-pin-makefile run-tests-usage spinel-trap docs-lint-budget-comment docs-lint-sprint-once docs-lint-own-change docs-lint-header-lanes metrics-compare-missing metrics-field-read metrics-field-glob metrics-pickers metrics-grep-lowest analysis-rounds-digits generators-compile generators-header docs-lint-placeholders new-comment-wrap new-fill-comment gen-rows-typed gen-one-lookup tools-test-scope-fallbacks tools-test-scope-filters tools-test-scope-alone tools-test-blank-line tools-test-open-pr-refusals tools-test-forged-git tools-test-hook-count tools-test-hook-tmpdir tools-test-spec-cases tools-test-bare-boundary tools-test-records-once tools-test-line-start tools-test-wrapper-status tools-test-none-copy tools-test-pr-scan-name tools-test-toolchain-case tools-test-refspec-once tools-test-compare-message count-names origin-url-lines spec-package-words check-help-stage gates-header-wrap header-wrap-76 url-userinfo-colon scan-header-wrap bare-assign-flow url-userinfo default-groups grep-runs-digits attribution-one-line grep-runs-zero origin-url-first hook-cwd-relative modules-worktree comment-wrap-76 stray-new-file script-modes added-comment-wrap-76 scopes-comment replace-refs-identity identity-comment-wrap generators-probe-action generators-probe-git generators-probe-ex}
for g in $groups; do
  case $g in
    redirect-read) group_redirect_read ;;
    cp-target) group_cp_target ;;
    openspec-pin) group_openspec_pin ;;
    modules) group_modules ;;
    hook-cwd) group_hook_cwd ;;
    json-escapes) group_json_escapes ;;
    tilde) group_tilde ;;
    uniq-value) group_uniq_value ;;
    cd-relative) group_cd_relative ;;
    change-lookup) group_change_lookup ;;
    printf-header) group_printf_header ;;
    dangling-link) group_dangling_link ;;
    worktree-once) group_worktree_once ;;
    ruby-guard) group_ruby_guard ;;
    trailer-copies) group_trailer_copies ;;
    binary-scan) group_binary_scan ;;
    gate-paths) group_gate_paths ;;
    replace-refs) group_replace_refs ;;
    merge-resolution) group_merge_resolution ;;
    fail-count) group_fail_count ;;
    scanner-status) group_scanner_status ;;
    attribution-block) group_attribution_block ;;
    scenario-names) group_scenario_names ;;
    docs-one-fail) group_docs_one_fail ;;
    session-line) group_session_line ;;
    shared-helpers) group_shared_helpers ;;
    gates-header) group_gates_header ;;
    unused-vars) group_unused_vars ;;
    hosted-origin) group_hosted_origin ;;
    ci-scope) group_ci_scope ;;
    ci-scope-renames) group_ci_scope_renames ;;
    ci-scope-one-call) group_ci_scope_one_call ;;
    ci-scope-spin-passed) group_ci_scope_spin_passed ;;
    ci-scope-sha-case) group_ci_scope_sha_case ;;
    ci-scope-defaults) group_ci_scope_defaults ;;
    ci-scope-answer-comment) group_ci_scope_answer_comment ;;
    ci-scope-environment) group_ci_scope_environment ;;
    open-pr-branch-read) group_open_pr_branch_read ;;
    open-pr-branch-types) group_open_pr_branch_types ;;
    open-pr-same-part) group_open_pr_same_part ;;
    open-pr-view-once) group_open_pr_view_once ;;
    open-pr-scanner-status) group_open_pr_scanner_status ;;
    open-pr-whole-match) group_open_pr_whole_match ;;
    risky-config) group_risky_config ;;
    config-formats) group_config_formats ;;
    scan-missing-file) group_scan_missing_file ;;
    scan-scheme-host) group_scan_scheme_host ;;
    bare-assign-compare) group_bare_assign_compare ;;
    scan-log-once) group_scan_log_once ;;
    shared-patterns) group_shared_patterns ;;
    rules-header) group_rules_header ;;
    documentation-comment) group_documentation_comment ;;
    spec-preview-kept) group_spec_preview_kept ;;
    spec-pin-makefile) group_spec_pin_makefile ;;
    run-tests-usage) group_run_tests_usage ;;
    spinel-trap) group_spinel_trap ;;
    docs-lint-budget-comment) group_docs_lint_budget_comment ;;
    docs-lint-sprint-once) group_docs_lint_sprint_once ;;
    docs-lint-own-change) group_docs_lint_own_change ;;
    docs-lint-header-lanes) group_docs_lint_header_lanes ;;
    metrics-compare-missing) group_metrics_compare_missing ;;
    metrics-field-read) group_metrics_field_read ;;
    metrics-field-glob) group_metrics_field_glob ;;
    metrics-pickers) group_metrics_pickers ;;
    metrics-grep-lowest) group_metrics_grep_lowest ;;
    analysis-rounds-digits) group_analysis_rounds_digits ;;
    generators-compile) group_generators_compile ;;
    generators-header) group_generators_header ;;
    docs-lint-placeholders) group_docs_lint_placeholders ;;
    new-comment-wrap) group_new_comment_wrap ;;
    new-fill-comment) group_new_fill_comment ;;
    gen-rows-typed) group_gen_rows_typed ;;
    gen-one-lookup) group_gen_one_lookup ;;
    tools-test-scope-fallbacks) group_tools_test_scope_fallbacks ;;
    tools-test-scope-filters) group_tools_test_scope_filters ;;
    tools-test-scope-alone) group_tools_test_scope_alone ;;
    tools-test-blank-line) group_tools_test_blank_line ;;
    tools-test-open-pr-refusals) group_tools_test_open_pr_refusals ;;
    tools-test-forged-git) group_tools_test_forged_git ;;
    tools-test-hook-count) group_tools_test_hook_count ;;
    tools-test-hook-tmpdir) group_tools_test_hook_tmpdir ;;
    tools-test-spec-cases) group_tools_test_spec_cases ;;
    tools-test-bare-boundary) group_tools_test_bare_boundary ;;
    tools-test-records-once) group_tools_test_records_once ;;
    tools-test-line-start) group_tools_test_line_start ;;
    tools-test-wrapper-status) group_tools_test_wrapper_status ;;
    tools-test-none-copy) group_tools_test_none_copy ;;
    tools-test-pr-scan-name) group_tools_test_pr_scan_name ;;
    tools-test-toolchain-case) group_tools_test_toolchain_case ;;
    tools-test-refspec-once) group_tools_test_refspec_once ;;
    tools-test-compare-message) group_tools_test_compare_message ;;
    count-names) group_count_names ;;
    spec-package-words) group_spec_package_words ;;
    check-help-stage) group_check_help_stage ;;
    gates-header-wrap) group_gates_header_wrap ;;
    header-wrap-76) group_header_wrap_76 ;;
    url-userinfo-colon) group_url_userinfo_colon ;;
    scan-header-wrap) group_scan_header_wrap ;;
    bare-assign-flow) group_bare_assign_flow ;;
    url-userinfo) group_url_userinfo ;;
    origin-url-lines) group_origin_url_lines ;;
    default-groups) group_default_groups ;;
    grep-runs-digits) group_grep_runs_digits ;;
    attribution-one-line) group_attribution_one_line ;;
    grep-runs-zero) group_grep_runs_zero ;;
    origin-url-first) group_origin_url_first ;;
    hook-cwd-relative) group_hook_cwd_relative ;;
    modules-worktree) group_modules_worktree ;;
    comment-wrap-76) group_comment_wrap_76 ;;
    stray-new-file) group_stray_new_file ;;
    script-modes) group_script_modes ;;
    added-comment-wrap-76) group_added_comment_wrap_76 ;;
    scopes-comment) group_scopes_comment ;;
    replace-refs-identity) group_replace_refs_identity ;;
    identity-comment-wrap) group_identity_comment_wrap ;;
    generators-probe-action) group_generators_probe_action ;;
    generators-probe-git) group_generators_probe_git ;;
    generators-probe-ex) group_generators_probe_ex ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   tools backlog: $groups"; fi
exit "$fail"

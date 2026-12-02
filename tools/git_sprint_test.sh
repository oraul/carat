#!/bin/sh
# Tests that the git sprint says what its code review found missing.
# tools/tools_test.sh runs only its refusals, in an empty directory, so a sprint edit needs no tools-test run;
# drop this test once the sprint is delivered; its two tools_test cases and its docs/codebase-map.md line go with it.
# It reads the headings and the Where and Accepted when lines of the sprint only.
# It pins the sprint's wording by design, red before each fix; a reworded sprint updates its anchors.
# Usage: sh tools/git_sprint_test.sh [GROUP...]   with no group, every group runs; groups: archive, diff, blame, hooks, sync, paths, specs, status, safety, transports, unstage, untracked, tracked, request, scope, root, commit, literal, environment, locks, reload, notice, design, queue, pins, batch, filters, helpers, added, truncated, generic, float, anchors, force, origin, signing, commitreq, relative, sections
set -u
SPRINT=docs/sprints/sprint.20261202T134859Z.md
fail=0
sprint_text=$(awk '/^## Task|^- (Where|Accepted when):/' "$SPRINT" 2>/dev/null)

# cites TEXT: the sprint says TEXT.
cites() {
  case $sprint_text in
    *"$1"*) ;;
    *) echo "fail: the sprint does not say: $1"; fail=1 ;;
  esac
}

# refuses TEXT: the sprint does not say TEXT.
refuses() {
  case $sprint_text in
    *"$1"*) echo "fail: the sprint still says: $1"; fail=1 ;;
  esac
}

group_diff() {
  cites '`git diff HEAD --no-color --no-ext-diff --no-textconv -- PATH` with the safety words'
  cites 'a change staged and not yet committed shown in the diff'
  cites 'a modified unsaved buffer answered with a note that the diff and the blame are of the saved file'
  refuses '(`git diff --no-color --no-ext-diff --no-textconv` with the safety words)'
}

group_blame() {
  cites '`git blame --porcelain --no-textconv` with the safety words'
  cites 'a stub textconv driver set for the file that must not run'
  refuses '(`git blame --porcelain` with the safety words)'
}

group_hooks() {
  cites 'run with `-c core.hooksPath=/dev/null`, `-c commit.gpgsign=false`, and `GIT_EDITOR=true`, a stub pre-commit hook in the repository that must not run'
  cites 'run with `-c core.hooksPath=/dev/null`, `-c '"'"'core.sshCommand=ssh -o BatchMode=yes'"'"'`, and `-c credential.helper=`, a stub pre-push hook and a stub core.sshCommand in the repository that must not run'
}

group_sync() {
  cites 'a dedicated host request that takes the word push or pull and no argv, whose argv the host builds'
  cites '`git pull --ff-only --no-edit`'
  cites 'a plugin that sends a remote, a URL, or a refspec refused'
}

group_paths() {
  cites '`git --literal-pathspecs add -- PATH` and `git --literal-pathspecs restore --staged -- PATH`'
  cites 'a stub git row with files named `--help` and `:(glob)*` staging only the one chosen'
}

group_specs() {
  cites 'openspec/specs/plugin-host/spec.md:720 and :721 (the requirement that every program the run_program request starts has an empty GIT_ALLOW_PROTOCOL)'
  cites 'docs/plugins.md:94 (the run_program row)'
  cites 'openspec/specs/git-status/spec.md:71 to :76 (git runs with no command from the repository'"'"'s configuration)'
  cites 'a delta spec that modifies those requirements for the push and the pull alone'
}

group_status() {
  cites 'a rename and a copy entry whose second NUL-separated path is read as part of the entry, not as a file of its own'
  cites 'a conflicted entry (`UU`, `AA`, `DD`) and the staged and the unstaged column shown apart'
  cites 'Enter on a path in a subdirectory opening the file joined to the repository root, checked against language.trusted_roots'
}

group_safety() {
  cites 'every git argv of this sprint carries the safety words (`-c protocol.ext.allow=never -c core.fsmonitor=false`), the commit, the push, and the pull included'
  cites 'with `-c core.askPass=` beside them'
  cites 'a stub core.fsmonitor program and a stub core.askPass program in the repository that must not run'
}

group_transports() {
  cites 'GIT_ALLOW_PROTOCOL set to `https:ssh` for these two commands alone'
  cites 'file, git, and ext still refused'
  cites 'a stub local-path remote whose remote.origin.uploadpack names a program that must not run'
  refuses 'every transport but the ones a push or a pull needs'
}

group_unstage() {
  cites 'unstaging with `git --literal-pathspecs rm --cached --force -- PATH` while HEAD does not resolve'
  cites 'a staged rename unstaged through both its paths'
}

group_untracked() {
  cites 'changed files of `git status --porcelain -z --untracked-files=all`'
  cites 'an untracked directory listed as its files one by one, none as a directory row'
  refuses 'changed files of `git status --porcelain -z` with'
}

group_tracked() {
  cites 'a file git does not track (decided by `git ls-files --error-unmatch -- PATH`, the one git run before the diff and the blame)'
  cites 'the blame run for the cursor'"'"'s line only as `-L LINE,LINE -- PATH`'
  cites 'a repository with no commit answered with a message and no diff run'
  cites 'a line not yet committed shown as not committed yet, with no commit, author, or date'
}

group_request() {
  cites 'carat/plugin_api.rb:726 (run_program), beside which the push and pull request is added'
  cites 'a row for the new request in the docs/plugins.md Requests table and a requirement for it in openspec/specs/plugin-host/spec.md'
  cites 'the host owns each job'"'"'s fixed environment (GIT_EDITOR=true for the commit, GIT_TERMINAL_PROMPT=0 for the push and the pull), never taken from the plugin'
}

group_scope() {
  head=$(sed -n '1,12p' tools/git_sprint_test.sh)
  for text in 'tools/tools_test.sh runs only its refusals, in an empty directory' 'a sprint edit needs no tools-test run' 'drop this test once the sprint is delivered'; do
    case $head in
      *"$text"*) ;;
      *) echo "fail: the header does not say: $text"; fail=1 ;;
    esac
  done
}

group_root() {
  cites 'the repository root found by `git rev-parse --show-toplevel`, every git argv of this sprint run with `-C ROOT`, its PATH root-relative, ROOT checked against language.trusted_roots'
  cites 'a row that opens the panel from a subdirectory and stages a file in a sibling directory'
}

group_commit() {
  cites 'the commit a host-built request with a fixed argv (`git commit -m MESSAGE`), the message its only plugin input, so no plugin can run it without the policy words'
}

group_literal() {
  cites 'the diff and the tracked check run with `--literal-pathspecs`'
  cites 'a tracked file named `*.rb` beside modified a.rb and b.rb showing only its own diff'
}

group_environment() {
  cites 'the jobs run without GIT_SSH_COMMAND, GIT_SSH, GIT_ASKPASS, and SSH_ASKPASS, a stub program for each set in the editor'"'"'s environment that must not run'
  cites 'a push or a pull that needs an https credential failing with its status shown, the ssh agent the one way in'
}

group_locks() {
  cites '`--no-optional-locks` on the status and on every read-only git argv of this sprint (rev-parse, ls-files, cat-file, config, diff, blame)'
  cites 'a stub git row that fails a run without it'
}

group_reload() {
  cites 'a pull that moved HEAD marking the open buffers of the files it changed as changed on disk and refreshing the git_signs marks'
}

group_notice() {
  cites 'the docs row of the commit and its job'"'"'s first output line saying that hooks and signing are off'
}

group_design() {
  text=
  for file in openspec/changes/plan-git-sprint/design.md openspec/changes/archive/*-plan-git-sprint/design.md; do
    if [ -f "$file" ]; then text=$(cat "$file"); break; fi
  done
  for want in '`git status --porcelain -z --untracked-files=all`' '`git diff HEAD`' 'a dedicated host request' '`https:ssh`' 'a host-built commit request' '`git rev-parse --show-toplevel`'; do
    case $text in
      *"$want"*) ;;
      *) echo "fail: design.md does not say: $want"; fail=1 ;;
    esac
  done
}

# The design group reads the design of the change, archived or not.
group_archive() {
  group_design
}

group_queue() {
  case $(cat docs/queue-feature.md 2>/dev/null) in
    *'in delivery now'*) echo "fail: docs/queue-feature.md still says: in delivery now"; fail=1 ;;
  esac
}

group_pins() {
  head=$(sed -n '1,12p' tools/git_sprint_test.sh)
  for text in "pins the sprint's wording by design" 'a reworded sprint updates its anchors'; do
    case $head in
      *"$text"*) ;;
      *) echo "fail: the header does not say: $text"; fail=1 ;;
    esac
  done
}

group_batch() {
  cites "-c 'core.sshCommand=ssh -o BatchMode=yes'"
  cites 'a stub ssh that fails if it opens the controlling terminal'
}

group_filters() {
  cites 'the commands that can run a filter driver (status, add, diff, blame, pull, commit) refused with a message while the repository'"'"'s configuration sets a filter driver (`git config --includes --show-origin --get-regexp ^filter[.].*[.](clean|smudge|process)$`'
  cites 'a stub clean filter and a stub smudge filter that must not run'
}

group_helpers() {
  cites 'a remote whose remote.origin.vcs names a stub git-remote helper and a NAME:: URL for it, refused by the allow list, the helper never run'
}

group_added() {
  cites 'a file added and not yet committed (`git cat-file -e HEAD:PATH` failing) answered with a message and no blame run'
}

group_truncated() {
  cites 'a status output past the read cap shown as a list cut at a whole record and ending with a truncated marker row, a row with more untracked files than the cap'
}

group_generic() {
  cites 'the generic program and task requests refusing a git argv whose subcommand is commit, push, or pull, a row sending each'
}

group_float() {
  cites 'must not run) in a float (open_float) with its commit, author, and date'
}

group_anchors() {
  short=$(awk '/^  (cites|refuses) / { if (length($0) - 9 < 30) print }' tools/git_sprint_test.sh)
  if [ -n "$short" ]; then
    echo "fail: an anchor of 30 characters or fewer names no fact: $short"; fail=1
  fi
}

group_force() {
  cites 'unstaging with `git --literal-pathspecs rm --cached --force -- PATH` while HEAD does not resolve'
  cites 'a row that stages a file in a repository with no commit, edits it, and unstages it'
}

group_origin() {
  cites 'while the repository'"'"'s configuration sets a filter driver (`git config --includes --show-origin --get-regexp ^filter[.].*[.](clean|smudge|process)$`'
  cites 'a stub filter set through an included file and through config.worktree that must not run, a partial clone'"'"'s remote.origin.partialclonefilter not refused'
}

group_signing() {
  cites '`-c push.gpgSign=false`, `-c merge.verifySignatures=false`, `-c gpg.program=`, and `-c gpg.ssh.program=`, a stub gpg program in the repository'"'"'s configuration that must not run'
}

group_commitreq() {
  cites 'carat/plugin_api.rb:726 (run_program), beside which the commit request is added'
  cites 'a docs row and a plugin-host requirement for the commit request'
  first=${sprint_text%%"## Task 2:"*}
  case $first in
    *'the generic program and task requests refusing a git argv whose subcommand is commit, push, or pull'*) ;;
    *) echo "fail: task 1 does not hold the generic refusal of commit, push, and pull"; fail=1 ;;
  esac
}

group_relative() {
  cites 'the repository root found by `git rev-parse --show-toplevel`, every git argv of this sprint run with `-C ROOT`, its PATH root-relative, ROOT checked against language.trusted_roots'
  cites '`--no-optional-locks` on the status and on every read-only git argv of this sprint (rev-parse, ls-files, cat-file, config, diff, blame)'
  cites 'a row that runs the blame from a subdirectory'
}

group_sections() {
  head=$(sed -n '1,12p' tools/git_sprint_test.sh)
  case $head in
    *'its two tools_test cases and its docs/codebase-map.md line go with it'*) ;;
    *) echo "fail: the header does not say what goes with the test"; fail=1 ;;
  esac
  case $sprint_text in
    *'Decisions:'*|*'- Entry:'*) echo "fail: the anchors read the Decisions or Entry lines"; fail=1 ;;
  esac
}

groups=${*:-diff blame hooks sync paths specs status safety transports unstage untracked tracked request scope root commit literal environment locks reload notice design queue pins batch filters helpers added truncated generic float anchors force origin signing commitreq relative sections}
for g in $groups; do
  case $g in
    diff) group_diff ;;
    sections) group_sections ;;
    relative) group_relative ;;
    commitreq) group_commitreq ;;
    signing) group_signing ;;
    origin) group_origin ;;
    force) group_force ;;
    anchors) group_anchors ;;
    float) group_float ;;
    generic) group_generic ;;
    truncated) group_truncated ;;
    added) group_added ;;
    helpers) group_helpers ;;
    filters) group_filters ;;
    batch) group_batch ;;
    pins) group_pins ;;
    queue) group_queue ;;
    design) group_design ;;
    archive) group_archive ;;
    notice) group_notice ;;
    reload) group_reload ;;
    locks) group_locks ;;
    environment) group_environment ;;
    literal) group_literal ;;
    commit) group_commit ;;
    root) group_root ;;
    scope) group_scope ;;
    request) group_request ;;
    tracked) group_tracked ;;
    untracked) group_untracked ;;
    unstage) group_unstage ;;
    transports) group_transports ;;
    safety) group_safety ;;
    status) group_status ;;
    specs) group_specs ;;
    paths) group_paths ;;
    sync) group_sync ;;
    hooks) group_hooks ;;
    blame) group_blame ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   git sprint: $groups"; fi
exit "$fail"

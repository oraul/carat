#!/bin/sh
# Tests that the git sprint says what its code review found missing.
# Usage: sh tools/git_sprint_test.sh [GROUP...]   with no group, every group runs; groups: diff, blame, hooks, sync, paths
set -u
SPRINT=docs/sprints/sprint.20261202T134859Z.md
fail=0
sprint_text=$(cat "$SPRINT" 2>/dev/null)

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
  cites 'run with `-c core.hooksPath=/dev/null`, `-c core.sshCommand=ssh`, and `-c credential.helper=`, a stub pre-push hook and a stub core.sshCommand in the repository that must not run'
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

groups=${*:-diff blame hooks sync paths}
for g in $groups; do
  case $g in
    diff) group_diff ;;
    paths) group_paths ;;
    sync) group_sync ;;
    hooks) group_hooks ;;
    blame) group_blame ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   git sprint: $groups"; fi
exit "$fail"

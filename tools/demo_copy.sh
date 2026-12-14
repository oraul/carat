#!/bin/sh
# Makes the copy of a repository that the README demo records on: the
# files of HEAD of SRC, without any directory whose name starts with a dot
# (.claude and .github hold files the demo does not need and a text the
# rules forbid in a frame; a dot file is kept), committed on a branch named
# main as the one commit, so the copy shows nothing changed.
#
# Usage: sh tools/demo_copy.sh SRC DEST   DEST must not exist yet; it is made.
# Called by tools/record_demo.sh, and run by tools/readme_demo_test.sh on a
# small repository of its own. It reads SRC and writes DEST only, and
# refuses, with "refused:" and a reason on the standard error, exit status 1,
# when SRC is no repository with a commit or DEST exists, writing nothing.
set -u

refuse() {
  echo "refused: $1" >&2
  exit 1
}

[ "$#" -eq 2 ] || refuse "usage: sh tools/demo_copy.sh SRC DEST"
src=$1
dest=$2
[ ! -e "$dest" ] || refuse "the destination exists"
for tool in git tar mkdir rm ls; do
  command -v "$tool" > /dev/null 2>&1 || refuse "$tool is not on the PATH"
done
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
git -C "$src" rev-parse --verify -q 'HEAD^{commit}' > /dev/null 2>&1 ||
  refuse "the source is no repository with a commit"

mkdir -p "$dest" || refuse "cannot make the destination"
if ! git -C "$src" archive HEAD | tar -x -C "$dest"; then
  rm -rf "$dest"
  refuse "cannot copy the repository"
fi
[ -n "$(ls -A "$dest")" ] || {
  rm -rf "$dest"
  refuse "the repository holds no file"
}
# Every directory whose name starts with a dot, at any depth (git is not
# there yet; the repository is made below).
find "$dest" -mindepth 1 -type d -name '.*' -prune -exec rm -rf {} + ||
  {
    rm -rf "$dest"
    refuse "cannot leave out the dot directories"
  }
(
  cd "$dest" &&
    export GIT_AUTHOR_NAME=carat GIT_AUTHOR_EMAIL= GIT_COMMITTER_NAME=carat GIT_COMMITTER_EMAIL= &&
    git init -q -b main &&
    git add -A &&
    git -c commit.gpgsign=false -c core.hooksPath=/dev/null commit -q -m demo
) > /dev/null 2>&1 || {
  rm -rf "$dest"
  refuse "cannot make the demo repository"
}

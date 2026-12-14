#!/bin/sh
# Tests the readme-demo change: the recording script tools/record_demo.sh
# refuses to record without ruby-lsp, the renderer, or a built carat, and
# never runs the language server in those cases (the stubs of these rows
# write a marker when run, and no row may find it).
# Usage: sh tools/readme_demo_test.sh [GROUP...]   with no group, every
# group runs; groups: refusals, readme, docs, copy, gif, gif-clean, and
# the review round's privacy, docs-branch, gif-clean-own, copy-nested,
# the CI fix's gif-clean-utf8, the review's pr-groups, and the second
# review's pr-claims and design-gif, and the third review's pr-tdd
# Run from the repository root; the groups read this repository and make
# their own temporary directory.
set -u
here=$(cd "$(dirname "$0")" && pwd)
cd "$here/.." || exit 2
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-readme-demo.XXXXXX")
trap 'rm -rf "$work"' EXIT

# refused NAME ROOT PATH WANT: runs ROOT's copy of the recording script with
# PATH as its whole search path; it exits 1, its output says WANT (an
# extended regular expression) after "refused: ", it wrote no file under
# ROOT, and no stub ran.
refused() {
  find "$2" | sort > "$work/before"
  PATH=$3 "$shell" "$2/tools/record_demo.sh" > "$work/output" 2>&1
  status=$?
  if [ "$status" -ne 1 ]; then
    echo "fail: $1 exits $status, not 1"
    fail=1
  fi
  if ! grep -q -E "^refused: .*$4" "$work/output"; then
    echo "fail: $1 does not say \"refused: ...$4\""
    sed 's/^/  | /' "$work/output"
    fail=1
  fi
  find "$2" | sort > "$work/after"
  if ! cmp -s "$work/before" "$work/after"; then
    echo "fail: $1 wrote files under its root"
    fail=1
  fi
  if [ -e "$work/ran" ]; then
    echo "fail: $1 ran a stub of ruby-lsp or agg"
    fail=1
  fi
}

# group_refusals: no ruby-lsp, no agg, and no build/bin/carat each stop the
# script before anything is recorded, with a clear message.
group_refusals() {
  shell=$(command -v sh)
  if [ ! -f tools/record_demo.sh ]; then
    echo "fail: tools/record_demo.sh does not exist"
    fail=1
    return
  fi
  if ! "$shell" -n tools/record_demo.sh; then
    echo "fail: tools/record_demo.sh does not parse"
    fail=1
  fi
  root=$work/root
  mkdir -p "$root/tools" "$work/empty" "$work/stubs"
  cp tools/record_demo.sh "$root/tools/record_demo.sh"
  refused "a PATH with no ruby-lsp" "$root" "$work/empty" "ruby-lsp is not on the PATH"
  printf '#!/bin/sh\n: > "%s"\n' "$work/ran" > "$work/stubs/ruby-lsp"
  chmod +x "$work/stubs/ruby-lsp"
  refused "a PATH with no renderer" "$root" "$work/stubs" "agg is not on the PATH"
  printf '#!/bin/sh\n: > "%s"\n' "$work/ran" > "$work/stubs/agg"
  chmod +x "$work/stubs/agg"
  refused "a root with no build/bin/carat" "$root" "$work/stubs" "build/bin/carat is not built"
}

# group_readme: README.md shows the demo under its intro, an image line with a
# relative path that holds no URL, still says carat needs no Ruby interpreter
# to build or to run, and says whose language server the demo shows.
group_readme() {
  image=$(grep -n -E '^!\[[^]]+\]\(docs/media/demo\.gif\)$' README.md | sed -n 1p)
  if [ -z "$image" ]; then
    echo "fail: README.md has no image line for docs/media/demo.gif by a relative path"
    fail=1
  else
    start=$(grep -n '^## Quick start$' README.md | sed -n 1p)
    if [ "${image%%:*}" -ge "${start%%:*}" ]; then
      echo "fail: the demo image is not under the intro, before the Quick start heading"
      fail=1
    fi
  fi
  if grep -q -E '://|www\.' README.md; then
    echo "fail: README.md holds a URL"
    fail=1
  fi
  if ! grep -q -F "needs no Ruby interpreter to build or to run" README.md; then
    echo "fail: README.md no longer says carat needs no Ruby interpreter to build or to run"
    fail=1
  fi
  if ! grep -q -F "the language server in the demo is the user's own ruby-lsp" README.md; then
    echo "fail: README.md does not say the language server in the demo is the user's own ruby-lsp"
    fail=1
  fi
}

# group_docs: docs/codebase-map.md lists the recording script and its test,
# docs/conventions.md names the command as run by hand only, and nothing
# that runs by itself names the script: no workflow, make target, or test
# row mentions it.
group_docs() {
  for f in tools/record_demo.sh tools/readme_demo_test.sh; do
    if ! grep -q -x -F -e "- \`$f\`" docs/codebase-map.md; then
      echo "fail: docs/codebase-map.md does not list $f"
      fail=1
    fi
  done
  if ! grep -q -F 'sh tools/record_demo.sh' docs/conventions.md; then
    echo "fail: docs/conventions.md does not name sh tools/record_demo.sh"
    fail=1
  fi
  if ! grep -F 'sh tools/record_demo.sh' docs/conventions.md | grep -q -F 'by hand only'; then
    echo "fail: docs/conventions.md does not say the recording is by hand only"
    fail=1
  fi
  if grep -r -l -F 'record_demo' Makefile .github tools/tools_test.sh tools/ci_scope.sh 2> /dev/null | grep -q .; then
    echo "fail: the Makefile, a workflow, or a test row names record_demo, which runs by hand only"
    fail=1
  fi
}

# group_docs_branch: the docs group does not look at the Makefile's history,
# so a later branch that edits the Makefile still passes it: it runs, in a
# throwaway repository holding this repository's two documents, with a
# branch whose commit changes the Makefile against origin/main.
group_docs_branch() {
  repo=$work/dbrepo
  mkdir -p "$repo/tools" "$repo/docs"
  cp tools/readme_demo_test.sh "$repo/tools/readme_demo_test.sh"
  cp docs/codebase-map.md docs/conventions.md "$repo/docs/"
  printf 'one:\n' > "$repo/Makefile"
  (
    cd "$repo" &&
      export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL= GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL= &&
      git init -q -b trunk &&
      git add -A &&
      git -c commit.gpgsign=false commit -q -m base &&
      git update-ref refs/remotes/origin/main HEAD &&
      printf 'two:\n' > Makefile &&
      git -c commit.gpgsign=false commit -q -a -m branch
  ) > /dev/null 2>&1
  if ! (cd "$repo" && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 sh tools/readme_demo_test.sh docs) > "$work/docsb.out" 2>&1; then
    echo "fail: the docs group fails on a branch that changes the Makefile"
    sed 's/^/  | /' "$work/docsb.out"
    fail=1
  fi
}

# group_copy: tools/demo_copy.sh SRC DEST makes the copy the demo records on:
# HEAD of SRC only, on a branch named main with one commit and nothing
# changed, with no directory whose name starts with a dot (.claude and
# .github hold files the demo needs not and a text the rules forbid in a
# frame), a dot file kept; it refuses a source that is no repository and
# writes nothing then; docs/codebase-map.md lists it.
group_copy() {
  if ! grep -q -x -F -e '- `tools/demo_copy.sh`' docs/codebase-map.md; then
    echo "fail: docs/codebase-map.md does not list tools/demo_copy.sh"
    fail=1
  fi
  if [ ! -f tools/demo_copy.sh ]; then
    echo "fail: tools/demo_copy.sh does not exist"
    fail=1
    return
  fi
  src=$work/src
  dest=$work/dest
  mkdir -p "$src/.claude/agents" "$src/.github/workflows" "$src/.hidden" "$src/carat/domain"
  printf 'a\n' > "$src/.claude/agents/one.md"
  printf 'b\n' > "$src/.github/workflows/two.yml"
  printf 'c\n' > "$src/.hidden/three.txt"
  printf 'd\n' > "$src/.gitignore"
  printf 'e\n' > "$src/carat/domain/root_word.rb"
  printf 'f\n' > "$src/Makefile"
  (
    cd "$src" &&
      export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL= GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL= &&
      git init -q -b trunk &&
      git add -A &&
      git -c commit.gpgsign=false commit -q -m one &&
      printf 'g\n' > untracked.txt
  ) > /dev/null 2>&1
  if ! sh tools/demo_copy.sh "$src" "$dest" > "$work/copy.out" 2>&1; then
    echo "fail: sh tools/demo_copy.sh SRC DEST does not pass on a repository"
    sed 's/^/  | /' "$work/copy.out"
    fail=1
    return
  fi
  for f in carat/domain/root_word.rb Makefile .gitignore; do
    if [ ! -f "$dest/$f" ]; then
      echo "fail: the copy lacks $f"
      fail=1
    fi
  done
  for f in .claude .github .hidden untracked.txt; do
    if [ -e "$dest/$f" ]; then
      echo "fail: the copy holds $f"
      fail=1
    fi
  done
  dots=$(find "$dest" -mindepth 1 -maxdepth 1 -type d -name '.*' ! -name .git | wc -l)
  if [ "$((dots))" -ne 0 ]; then
    echo "fail: the copy holds a directory whose name starts with a dot"
    fail=1
  fi
  gitenv="GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1"
  branch=$(env $gitenv git -C "$dest" symbolic-ref --short HEAD 2> /dev/null)
  if [ "$branch" != main ]; then
    echo "fail: the copy is on branch \"$branch\", not main"
    fail=1
  fi
  commits=$(env $gitenv git -C "$dest" rev-list --count HEAD 2> /dev/null)
  if [ "$((commits))" -ne 1 ]; then
    echo "fail: the copy has $commits commits, not 1"
    fail=1
  fi
  changed=$(env $gitenv git -C "$dest" status --porcelain 2> /dev/null | wc -l)
  if [ "$((changed))" -ne 0 ]; then
    echo "fail: the copy has changes against its commit"
    fail=1
  fi
  none=$work/none
  mkdir -p "$none"
  if sh tools/demo_copy.sh "$none" "$work/dest2" > "$work/copy2.out" 2>&1; then
    echo "fail: demo_copy.sh does not refuse a source that is no repository"
    fail=1
  fi
  if ! grep -q -E '^refused: ' "$work/copy2.out"; then
    echo "fail: demo_copy.sh does not say \"refused: ...\" for a source that is no repository"
    fail=1
  fi
  if [ -e "$work/dest2" ]; then
    echo "fail: demo_copy.sh wrote its destination for a source that is no repository"
    fail=1
  fi
}

# group_copy_nested: a directory whose name starts with a dot is left out at
# any depth, not only at the top: one under tools and one under
# test/fixtures are gone from the copy, their siblings kept.
group_copy_nested() {
  if [ ! -f tools/demo_copy.sh ]; then
    echo "fail: tools/demo_copy.sh does not exist"
    fail=1
    return
  fi
  src=$work/nsrc
  dest=$work/ndest
  mkdir -p "$src/tools/.claude" "$src/test/fixtures/.github/deep" "$src/test/fixtures/keep"
  printf 'a\n' > "$src/tools/.claude/one.md"
  printf 'b\n' > "$src/test/fixtures/.github/deep/two.yml"
  printf 'c\n' > "$src/tools/sibling.sh"
  printf 'd\n' > "$src/test/fixtures/keep/three.txt"
  printf 'e\n' > "$src/test/fixtures/.dotfile"
  (
    cd "$src" &&
      export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL= GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL= &&
      git init -q -b trunk &&
      git add -A &&
      git -c commit.gpgsign=false commit -q -m one
  ) > /dev/null 2>&1
  if ! sh tools/demo_copy.sh "$src" "$dest" > "$work/ncopy.out" 2>&1; then
    echo "fail: sh tools/demo_copy.sh SRC DEST does not pass on a repository"
    sed 's/^/  | /' "$work/ncopy.out"
    fail=1
    return
  fi
  nested=$(find "$dest" -name .git -prune -o -type d -name '.*' -print)
  if [ -n "$nested" ]; then
    echo "fail: the copy holds a nested directory whose name starts with a dot:"
    printf '%s\n' "$nested" | sed 's/^/  | /'
    fail=1
  fi
  for f in tools/sibling.sh test/fixtures/keep/three.txt test/fixtures/.dotfile; do
    if [ ! -f "$dest/$f" ]; then
      echo "fail: the copy lacks $f"
      fail=1
    fi
  done
}

# group_gif: the demo is a GIF89a of more than one frame (more than one
# graphic control extension, each starting 21 f9 04) and at most 4,194,304
# bytes.
group_gif() {
  gif=docs/media/demo.gif
  if [ ! -f "$gif" ]; then
    echo "fail: $gif does not exist"
    fail=1
    return
  fi
  if [ "$(head -c 6 "$gif")" != GIF89a ]; then
    echo "fail: $gif does not start with GIF89a"
    fail=1
  fi
  size=$(wc -c < "$gif")
  size=$((size))
  if [ "$size" -gt 4194304 ]; then
    echo "fail: $gif is $size bytes, over 4194304"
    fail=1
  fi
  frames=$(od -An -v -tx1 "$gif" | tr -d ' \n' | grep -o '21f904' | wc -l)
  if [ "$frames" -le 1 ]; then
    echo "fail: $gif has $frames graphic control extension(s), not more than one frame"
    fail=1
  fi
}

# group_gif_clean: the demo exists and its bytes, read as the content gate
# reads an added file (every byte, as text, under the C locale so no
# multibyte rule reads them), hold nothing the scanner of
# forbidden text finds; no other file or commit of the branch is read.
group_gif_clean() {
  if [ ! -f docs/media/demo.gif ]; then
    echo "fail: docs/media/demo.gif does not exist"
    fail=1
    return
  fi
  if ! git diff --no-index --text /dev/null docs/media/demo.gif | LC_ALL=C sh tools/scan_text.sh --diff > "$work/gate" 2>&1; then
    echo "fail: sh tools/scan_text.sh finds forbidden text in docs/media/demo.gif"
    sed 's/^/  | /' "$work/gate"
    fail=1
  elif grep -q -E '^awk: ' "$work/gate"; then
    echo "fail: the scanner's awk warns while it reads docs/media/demo.gif"
    sed 's/^/  | /' "$work/gate"
    fail=1
  fi
}

# gif_clean_repo NAME BADGIF: makes a throwaway repository NAME under the
# work directory: this repository's tools, a tiny GIF (with a forbidden text
# inside when BADGIF is 1), origin/main at that commit, and one commit after
# it that adds a file holding a forbidden text (an email address, put
# together here so this file holds none).
gif_clean_repo() {
  repo=$work/$1
  mkdir -p "$repo/docs/media"
  cp -R tools "$repo/tools"
  printf 'GIF89a\001\000\001\000\000\000\000;' > "$repo/docs/media/demo.gif"
  if [ "$2" -eq 1 ]; then
    printf '\041\376\020user%sexample.org\n' '@' >> "$repo/docs/media/demo.gif"
  fi
  (
    cd "$repo" &&
      export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL= GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL= &&
      git init -q -b trunk &&
      git add -A &&
      git -c commit.gpgsign=false commit -q -m base &&
      git update-ref refs/remotes/origin/main HEAD &&
      printf 'write to user%sexample.org\n' '@' > notes.txt &&
      git add notes.txt &&
      git -c commit.gpgsign=false commit -q -m other
  ) > /dev/null 2>&1
}

# group_gif_clean_own: the gif-clean group reads the demo's own bytes and
# nothing else of the branch: a forbidden text in another commit does not
# fail it, and one inside the GIF does, whatever commit holds the GIF.
group_gif_clean_own() {
  gif_clean_repo ownok 0
  if ! (cd "$work/ownok" && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 sh tools/readme_demo_test.sh gif-clean) > "$work/ownok.out" 2>&1; then
    echo "fail: the gif-clean group fails because of a commit that is not the GIF"
    sed 's/^/  | /' "$work/ownok.out"
    fail=1
  fi
  gif_clean_repo ownbad 1
  if (cd "$work/ownbad" && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 sh tools/readme_demo_test.sh gif-clean) > "$work/ownbad.out" 2>&1; then
    echo "fail: the gif-clean group passes a GIF that holds a forbidden text"
    fail=1
  fi
}

# group_gif_clean_utf8: the gif-clean group reads the GIF the same under a
# UTF-8 locale, as CI runs it: the awk of the scanner, handed bytes that are
# no UTF-8, warned and then crashed there (an "awk:" line, a core dump), and
# the group failed on a runner while it passed here under the C locale.
group_gif_clean_utf8() {
  if ! LC_ALL=C.UTF-8 sh tools/readme_demo_test.sh gif-clean > "$work/utf8.out" 2>&1; then
    echo "fail: the gif-clean group fails under a UTF-8 locale"
    sed 's/^/  | /' "$work/utf8.out"
    fail=1
  elif grep -q -E '^awk: |multibyte' "$work/utf8.out"; then
    echo "fail: the gif-clean group makes awk warn under a UTF-8 locale"
    sed 's/^/  | /' "$work/utf8.out"
    fail=1
  fi
}

# privacy_run NAME WANT CAST [WORD...]: runs tools/demo_privacy.sh on CAST
# with the stubs of id and uname first on the PATH (the user name "ann" and
# the host name "box", both under 6 characters); WANT is 0 (it passes) or 1
# (it exits 1 and says "refused: ").
privacy_run() {
  name=$1
  want=$2
  shift 2
  PATH="$work/pstubs:$PATH" sh tools/demo_privacy.sh "$@" > "$work/priv.out" 2>&1
  status=$?
  if [ "$status" -ne "$want" ]; then
    echo "fail: $name exits $status, not $want"
    fail=1
  fi
  if [ "$want" -eq 1 ] && ! grep -q -E '^refused: ' "$work/priv.out"; then
    echo "fail: $name does not say \"refused: ...\""
    fail=1
  fi
}

# group_privacy: tools/demo_privacy.sh CAST [PATHWORD...] refuses a cast that
# shows the user name or the host name as a whole word, whatever its length
# (a user ann, a host box), or a path word of 6 characters or more (the
# home, the root, the work directory); a longer word that only holds a short
# name (annual, boxes) and a path word under 6 characters pass; the recording
# script calls it and docs/codebase-map.md lists it.
group_privacy() {
  if ! grep -q -x -F -e '- `tools/demo_privacy.sh`' docs/codebase-map.md; then
    echo "fail: docs/codebase-map.md does not list tools/demo_privacy.sh"
    fail=1
  fi
  if ! grep -q -F 'demo_privacy.sh' tools/record_demo.sh; then
    echo "fail: tools/record_demo.sh does not call tools/demo_privacy.sh"
    fail=1
  fi
  mkdir -p "$work/pstubs"
  printf '#!/bin/sh\necho ann\n' > "$work/pstubs/id"
  printf '#!/bin/sh\necho box\n' > "$work/pstubs/uname"
  chmod +x "$work/pstubs/id" "$work/pstubs/uname"
  printf '[1.0, "o", "error in /home/ann/src/x.rb"]\n' > "$work/c-user"
  printf '[1.0, "o", "connected to box now"]\n' > "$work/c-host"
  printf '[1.0, "o", "an annual banner of boxes"]\n' > "$work/c-whole"
  printf '[1.0, "o", "see /srv/longpathword/x and /abcd/y"]\n' > "$work/c-path"
  privacy_run "a cast that shows a 3-character user name" 1 "$work/c-user"
  privacy_run "a cast that shows a 3-character host name" 1 "$work/c-host"
  privacy_run "a cast with only words that hold a short name" 0 "$work/c-whole"
  privacy_run "a cast that shows a path word of 6 characters or more" 1 "$work/c-path" /srv/longpathword
  privacy_run "a cast that shows a path word under 6 characters" 0 "$work/c-path" /abcd
  privacy_run "a cast with no name or path of this machine" 0 "$work/c-path" /elsewhere
  privacy_run "no cast" 1
}

# group_pr_groups: the Testing section of the change's pr.md names every
# group of the default list, each as a whole token (gif does not stand for
# gif-clean), so the pull request body never understates what is tested.
group_pr_groups() {
  pr=$(ls openspec/changes/archive/????-??-??-readme-demo/pr.md openspec/changes/readme-demo/pr.md 2> /dev/null | sed -n 1p)
  if [ -z "$pr" ]; then
    echo "fail: the readme-demo change has no pr.md"
    fail=1
    return
  fi
  grep -E 'sh tools/readme_demo_test\.sh on every group' "$pr" | tr ' (),.' '\n\n\n\n\n' > "$work/pr.tokens"
  for want in $default_groups; do
    if ! grep -q -x -F -e "$want" "$work/pr.tokens"; then
      echo "fail: $pr does not name the group $want in its Testing section"
      fail=1
    fi
  done
}

# group_pr_claims: the Changes bullet of pr.md for tools/demo_privacy.sh
# claims no more than the script checks. The script reads the user name, the
# host name, and the path words; an email address or a URL is the scanner's
# check, so the bullet may name either only beside the scanner.
group_pr_claims() {
  pr=$(ls openspec/changes/archive/????-??-??-readme-demo/pr.md openspec/changes/readme-demo/pr.md 2> /dev/null | sed -n 1p)
  if [ -z "$pr" ]; then
    echo "fail: the readme-demo change has no pr.md"
    fail=1
    return
  fi
  grep -E '^- Add tools/demo_privacy\.sh' "$pr" > "$work/pr.bullet"
  if [ ! -s "$work/pr.bullet" ]; then
    echo "fail: $pr has no bullet for tools/demo_privacy.sh"
    fail=1
  elif grep -q -i -E 'email|url' "$work/pr.bullet" && ! grep -q -i -E 'scan_text|scanner' "$work/pr.bullet"; then
    echo "fail: the $pr bullet for tools/demo_privacy.sh names an email address or a URL, which it does not check, and does not name the scanner"
    fail=1
  fi
}

# group_pr_tdd: the Testing bullet of pr.md for the tdd run does not say
# task 5.1 was confirmed with a red test before its fix: the task stands on
# a search (gone) for the unpinned scanner, so the bullet names 5.1 only
# beside the word search or gone.
group_pr_tdd() {
  pr=$(ls openspec/changes/archive/????-??-??-readme-demo/pr.md openspec/changes/readme-demo/pr.md 2> /dev/null | sed -n 1p)
  if [ -z "$pr" ]; then
    echo "fail: the readme-demo change has no pr.md"
    fail=1
    return
  fi
  grep -E '^- Run sh tools/workflow\.sh tdd' "$pr" > "$work/pr.tdd"
  if [ ! -s "$work/pr.tdd" ]; then
    echo "fail: $pr has no bullet for the tdd run"
    fail=1
  elif grep -q -F '5.1' "$work/pr.tdd" && ! grep -q -i -E 'search|gone' "$work/pr.tdd"; then
    echo "fail: the $pr bullet for the tdd run counts task 5.1 among the pairs confirmed with a red test, and does not say it stands on a search"
    fail=1
  fi
}

# group_design_gif: the design.md of the change describes the gif-clean
# group as it is: the GIF's bytes read as a text diff (git diff --no-index
# --text) under the C locale and fed to the scanner, not the printable runs
# split to lines, which the group no longer does.
group_design_gif() {
  design=$(ls openspec/changes/archive/????-??-??-readme-demo/design.md openspec/changes/readme-demo/design.md 2> /dev/null | sed -n 1p)
  if [ -z "$design" ]; then
    echo "fail: the readme-demo change has no design.md"
    fail=1
    return
  fi
  grep -E '^- The `gif-clean` group reads' "$design" > "$work/design.bullet"
  if [ ! -s "$work/design.bullet" ]; then
    echo "fail: $design has no bullet for the gif-clean group"
    fail=1
    return
  fi
  if grep -q -F 'split to lines' "$work/design.bullet"; then
    echo "fail: the $design bullet for the gif-clean group still says the printable runs are split to lines"
    fail=1
  fi
  for want in '--no-index --text' 'LC_ALL=C' 'gif-clean-utf8'; do
    if ! grep -q -F -e "$want" "$work/design.bullet"; then
      echo "fail: the $design bullet for the gif-clean group does not say $want"
      fail=1
    fi
  done
}

default_groups='refusals readme docs docs-branch copy copy-nested gif gif-clean gif-clean-own gif-clean-utf8 privacy pr-groups pr-claims design-gif pr-tdd'
groups=${*:-$default_groups}
for g in $groups; do
  case $g in
    refusals) group_refusals ;;
    readme) group_readme ;;
    docs) group_docs ;;
    docs-branch) group_docs_branch ;;
    copy) group_copy ;;
    copy-nested) group_copy_nested ;;
    gif) group_gif ;;
    gif-clean) group_gif_clean ;;
    gif-clean-own) group_gif_clean_own ;;
    gif-clean-utf8) group_gif_clean_utf8 ;;
    privacy) group_privacy ;;
    pr-groups) group_pr_groups ;;
    pr-claims) group_pr_claims ;;
    design-gif) group_design_gif ;;
    pr-tdd) group_pr_tdd ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   readme demo: $groups"; fi
exit "$fail"

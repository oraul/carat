#!/bin/sh
# The pull request scan .github/workflows/scan.yml runs on every opened,
# edited, reopened, and synchronized pull request, and runnable locally:
# the title, the body, every commit message, and every commit's added
# lines against each parent, through the tools/scan_text.sh beside this
# script, each hit named. The workflow runs the base commit's copy, checked
# out to its own path, in the head's repository, so a pull request that
# edits the scanner is still read by the base's.
# Because an edit of the title or body reruns it, a footer added after the
# pull request opened turns the check red until the body is clean. The
# text arrives in the environment and is only ever piped to the scanner,
# never placed in a command.
#
# Usage: sh PATH/tools/pr_scan.sh, in the repository holding both commits
# Environment: PR_TITLE and PR_BODY, the pull request's text; BASE_SHA and
#   HEAD_SHA, its base and head commits (7 to 40 hexadecimal digits), both
#   in the local repository.
# Exits 1 when anything matched, 2 on a missing or unknown commit or when
#   the scanner itself failed, so a crash of it is never read as a hit. Its
#   own tr, sort, and grep read bytes in the C locale, as the scanner does.
set -u
LC_ALL=C
export LC_ALL

here=$(cd "$(dirname "$0")" && pwd)
scan="$here/scan_text.sh"
failed=0
broken=

for sha in "${BASE_SHA:-}" "${HEAD_SHA:-}"; do
  printf '%s' "$sha" | grep -q -x -E '[0-9a-f]{7,40}' &&
    git rev-parse --verify -q "$sha^{commit}" >/dev/null || {
    echo "FAIL scan: BASE_SHA and HEAD_SHA must name commits of this repository" >&2
    exit 2
  }
done

# shown OUTPUT STATUS: prints the scanner's OUTPUT; a STATUS of 1 is a hit,
# any other status but 0 a failure of the scanner (the first one is kept).
shown() {
  [ -z "$1" ] || printf '%s\n' "$1"
  case $2 in
    0) ;;
    1) failed=1 ;;
    *) [ -n "$broken" ] || broken=$2 ;;
  esac
}

out=$(printf '%s\n' "${PR_TITLE:-}" | tr -d '\r' | sh "$scan" --where title)
shown "$out" $?
out=$(printf '%s\n' "${PR_BODY:-}" | tr -d '\r' | sh "$scan" --where body)
shown "$out" $?
commits=$(git rev-list "$BASE_SHA..$HEAD_SHA") || exit 2
for c in $commits; do
  out=$(git log -1 --format=%B "$c" | sh "$scan" --where "commit $(git rev-parse --short "$c")")
  shown "$out" $?
done
out=$(sh "$scan" --log "$BASE_SHA..$HEAD_SHA")
status=$?
shown "$(printf '%s\n' "$out" | sort -u | grep .)" "$status"

if [ -n "$broken" ]; then
  echo "FAIL scan: tools/scan_text.sh failed (status $broken), so the title, the body, a commit message, or the added lines were not all read"
  exit 2
fi
if [ "$failed" -ne 0 ]; then
  echo "FAIL scan: the pull request holds text CLAUDE.md forbids; remove each hit above (an edited title or body reruns this check)"
  exit 1
fi
echo "ok   scan: the title, the body, $(printf '%s\n' "$commits" | grep -c .) commit message(s), and their added lines"

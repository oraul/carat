#!/bin/sh
# Tests the faster suite of the change make-test-workflow: the row of
# tools-test that fails when the assertions of a test dropped against the
# record, and each gain the design names for the tools tests, the generators
# check, and the test run, with the seconds the design records before and
# after.
# Usage: sh tools/suite_faster_test.sh [GROUP...]   with no group, every group runs;
# groups: counts-row
# Run from anywhere: it finds the repository from its own path.
set -u

here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-suite-faster-test.XXXXXX")
trap 'rm -rf "$work"' EXIT
trap 'exit 1' HUP INT TERM

# same NAME WANT GOT: report a difference between two texts.
same() {
  if [ "$2" != "$3" ]; then
    echo "fail: $1"
    printf 'wanted: %s\n' "$2"
    printf 'got:    %s\n' "$3"
    fail=1
  fi
}

# git_q ARGS...: git with an identity, no hooks, no signing.
git_q() {
  git -c user.name=probe -c user.email=probe -c commit.gpgsign=false -c core.hooksPath=/dev/null "$@"
}

# group_counts_row: tools/test_timing.sh counts row compares the snapshots of
# the tree with those of the base, the merge base of HEAD and origin/main
# (COUNTS_BASE names another), and fails a test whose count dropped or whose
# snapshot vanished; tools/tools_test.sh holds the row that runs it.
group_counts_row() {
  script=$here/test_timing.sh
  same "tools/tools_test.sh holds a row that runs counts row" 1 "$(grep -c -E '^expect .*test_timing[.]sh counts row' "$here/tools_test.sh" | tr -d ' ')"
  d=$work/counts-row
  rm -rf "$d"
  mkdir -p "$d/test"
  git_q -C "$d" init -q
  printf 'ok   one\na: 5 passed, 0 failed\n' > "$d/test/a.rb.expected"
  printf 'ok   one\nb: 3 passed, 0 failed\n' > "$d/test/b.rb.expected"
  git_q -C "$d" add -A
  git_q -C "$d" commit -q -m base
  base=$(git -C "$d" rev-parse HEAD)
  git -C "$d" update-ref refs/remotes/origin/main "$base"
  (cd "$d" && sh "$script" counts row) > "$work/counts-row.out" 2>&1
  same "a tree equal to the base loses nothing" 0 "$?"
  same "the clean line names the base" "counts: 2 tests, 8 assertions, none lost against $base" "$(cat "$work/counts-row.out")"
  # a dropped count and a vanished snapshot fail the row, a new test does not
  printf 'ok   one\na: 4 passed, 0 failed\n' > "$d/test/a.rb.expected"
  rm "$d/test/b.rb.expected"
  printf 'c: 2 passed, 0 failed\n' > "$d/test/c.rb.expected"
  git_q -C "$d" add -A
  git_q -C "$d" commit -q -m drop
  (cd "$d" && sh "$script" counts row) > "$work/counts-row.out" 2>&1
  same "a dropped count and a vanished snapshot fail the row" 1 "$?"
  same "the dropped test is named" 1 "$(grep -c '^FAIL a: 5 assertions at '"$base"', 4 now$' "$work/counts-row.out")"
  same "the vanished test is named" 1 "$(grep -c '^FAIL b: no snapshot now, 3 assertions at '"$base"'$' "$work/counts-row.out")"
  same "a new test is no failure" 0 "$(grep -c 'FAIL c' "$work/counts-row.out")"
  # main moves ahead with a higher count: the base is the merge base, so a
  # branch behind main is not told it lost what main gained
  git_q -C "$d" checkout -q -b ahead "$base"
  printf 'ok   one\na: 9 passed, 0 failed\n' > "$d/test/a.rb.expected"
  git_q -C "$d" add -A
  git_q -C "$d" commit -q -m ahead
  git -C "$d" update-ref refs/remotes/origin/main "$(git -C "$d" rev-parse HEAD)"
  git_q -C "$d" checkout -q master 2> /dev/null || git_q -C "$d" checkout -q main
  git_q -C "$d" reset -q --hard "$base"
  printf 'ok   one\na: 6 passed, 0 failed\n' > "$d/test/a.rb.expected"
  git_q -C "$d" add -A
  git_q -C "$d" commit -q -m branch
  (cd "$d" && sh "$script" counts row) > "$work/counts-row.out" 2>&1
  same "a branch behind main is compared with the merge base, not with main" 0 "$?"
  # COUNTS_BASE names the base
  (cd "$d" && COUNTS_BASE=origin/main sh "$script" counts row) > "$work/counts-row.out" 2>&1
  same "COUNTS_BASE names the base" 1 "$?"
  same "a count lower than the named base is named" 1 "$(grep -c '^FAIL a: 9 assertions at origin/main, 6 now$' "$work/counts-row.out")"
  # no origin/main: nothing to compare, said, and the row passes
  git -C "$d" update-ref -d refs/remotes/origin/main
  (cd "$d" && sh "$script" counts row) > "$work/counts-row.out" 2>&1
  same "a tree with no origin/main passes" 0 "$?"
  same "and says so" 1 "$(grep -c '^counts: origin/main is no commit, nothing compared$' "$work/counts-row.out")"
}

groups=${*:-counts-row}
for g in $groups; do
  case $g in
    counts-row) group_counts_row ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   suite faster: $groups"; fi
exit "$fail"

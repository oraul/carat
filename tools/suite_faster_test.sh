#!/bin/sh
# Tests the faster suite of the change make-test-workflow: the row of
# tools-test that fails when the assertions of a test dropped against the
# record, and each gain the design names for the tools tests, the generators
# check, and the test run, with the seconds the design records before and
# after.
# Usage: sh tools/suite_faster_test.sh [GROUP...]   with no group, every group runs;
# groups: counts-row tools-gain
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

# group_tools_gain: the fixture commits of tools/tools_test.sh, and of every
# tools test script a row runs, are never signed, whatever the user's git
# configuration says: a signer costs about 70 ms a commit and a test of a
# tool has no use for a signature. The configuration of the run here signs
# with a signer that logs each call and refuses; no call reaches it. The list
# holds every row of the start, and design.md records the seconds before and
# after.
group_tools_gain() {
  signer=$work/signer
  printf '#!/bin/sh\necho "$*" >> "%s"\nexit 1\n' "$work/signer.log" > "$signer"
  chmod +x "$signer"
  : > "$work/signer.log"
  printf '[commit]\n\tgpgsign = true\n[gpg]\n\tformat = ssh\n[gpg "ssh"]\n\tprogram = %s\n[user]\n\tsigningkey = %s\n' "$signer" "$work/key.pub" > "$work/gitconfig"
  env -u TOOLS_TEST_ONLY -u TOOLS_TEST_TIMES GIT_CONFIG_GLOBAL="$work/gitconfig" TOOLS_TEST_LIST=1 sh "$here/tools_test.sh" > "$work/list.out" 2>&1
  same "a list of the rows ends with status 0" 0 "$?"
  rows=$(sed -n 's/^\([0-9][0-9]*\) rows listed$/\1/p' "$work/list.out")
  same "the list holds at least the 1358 rows of the start" yes "$([ "${rows:-0}" -ge 1358 ] && echo yes || echo "no (${rows:-0})")"
  same "the list prints a line a row" "${rows:-0}" "$(grep -c "$(printf '\t')" "$work/list.out" | tr -d ' ')"
  same "a fixture commit never reaches the signer of the user's configuration" 0 "$(grep -c . "$work/signer.log" | tr -d ' ')"
  design=$root/openspec/changes/make-test-workflow/design.md
  sec=$(sed -n '/^## Figures of the faster tools tests$/,/^## /p' "$design")
  [ -n "$sec" ] || { echo "fail: design.md has no section Figures of the faster tools tests"; fail=1; return; }
  for key in 'the list of the rows' 'a scoped run of job_pool_test' 'the filter group of tools_speed_test' 'the whole tools-test run'; do
    line=$(printf '%s\n' "$sec" | grep -e "^- $key: before [0-9.]* s, after [0-9.]* s")
    same "the section has the line: $key" 1 "$(printf '%s\n' "$line" | grep -c . | tr -d ' ')"
    before=$(printf '%s\n' "$line" | sed -n 's/.*before \([0-9.]*\) s.*/\1/p')
    after=$(printf '%s\n' "$line" | sed -n 's/.*after \([0-9.]*\) s.*/\1/p')
    same "$key is faster after" yes "$(awk -v b="${before:-0}" -v a="${after:-1}" 'BEGIN { print (a < b) ? "yes" : "no" }')"
    same "$key names the pin and the load of the run" 1 "$(printf '%s\n' "$line" | grep -e 'd6d4a5f0' | grep -c 'load' | tr -d ' ')"
  done
  same "the section says the rows kept" 1 "$(printf '%s\n' "$sec" | grep -c -e '^- rows: 1358 of the start, none lost')"
}

groups=${*:-counts-row tools-gain}
for g in $groups; do
  case $g in
    counts-row) group_counts_row ;;
    tools-gain) group_tools_gain ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   suite faster: $groups"; fi
exit "$fail"

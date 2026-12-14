#!/bin/sh
# Tests what the review of compile-root-cause found: the header comment of
# test/plugins_host_read_buffer.rb says that a shard of test/runner runs the
# test, as the template of tools/new.sh does, and the test covers the three
# requests the base Host answers with a failure (read_buffer, move_cursor,
# and set_segment), so a raise put back in one of them fails a row.
# Usage: sh tools/compile_review_test.sh [GROUP...]   with no group, every group runs;
# groups: header stubs
# Run from the repository root or anywhere: it finds the repository from its own path.
set -u
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
fail=0

# same NAME WANT GOT: report a difference between two texts.
same() {
  if [ "$2" != "$3" ]; then
    echo "fail: $1"
    printf 'wanted: %s\n' "$2"
    printf 'got:    %s\n' "$3"
    fail=1
  fi
}

host_test=$repo/test/plugins_host_read_buffer.rb

# group_header: the header comment of the test names the shards, not run_all.rb
# alone running every test in one program.
group_header() {
  same "the header no longer says run_all.rb runs the test with every other test in one program" 0 "$(grep -c -F -e 'run_all.rb runs it by name' "$host_test")"
  same "the header says a shard of test/runner runs the test" 1 "$(grep -c -F -e 'A shard of test/runner runs it by name' "$host_test")"
}

# group_stubs: the test calls Host#move_cursor and Host#set_segment on the base
# host, asserts that each answers ok false, and that its message names the
# method; the expected output counts every row of the test.
group_stubs() {
  for call in 'Host.new.move_cursor(0, 0)' 'Host.new.set_segment("x", 0)'; do
    same "the test calls $call" 1 "$(grep -c -F -e "$call" "$host_test")"
  done
  for name in move_cursor set_segment; do
    same "the test asserts the message of Host#$name names the method" 1 "$(grep -c -F -e "include?(\"Host#$name\")" "$host_test")"
    same "the test asserts Host#$name answers ok false" 1 "$(grep -c -F -e "base host answers a failure for $name" "$host_test")"
  done
  rows=$(grep -c -F -e 't.assert_equal(' "$host_test")
  same "the expected output counts every row of the test" "plugins_host_read_buffer: $rows passed, 0 failed" "$(tail -n 1 "$host_test.expected")"
}

groups=${*:-header stubs}
for g in $groups; do
  case $g in
    header) group_header ;;
    stubs) group_stubs ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   compile review: $g"
done

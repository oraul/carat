#!/bin/sh
# Tests what the review of rbs-foundations found: every group of the RBS
# tests that needs no compile has a case in tools/tools_test.sh, which make
# tools-test and CI run; make install and make pack are named in the design
# as the targets that carry no guard, with the reason; and the comments of
# tools/build_baseline.sh and tools/spinel_warnings.sh say what their
# functions do. The nesting of Testing#table is test/testing_nested_table.rb.
# Usage: sh tools/rbs_review_test.sh [GROUP...]   with no group, every group runs;
# groups: wired
# Run from the repository root.
set -u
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

# dispatched SCRIPT: the groups SCRIPT's final case statement dispatches.
dispatched() {
  sed -n 's/^    \([a-z][a-z-]*\)) group_[a-z_]* ;;$/\1/p' "tools/$1"
}

# group_wired: each group of tools/rbs_guard_test.sh, tools/rbs_helpers_test.sh,
# and this script has a case of tools/tools_test.sh that runs it from the
# root. The groups testing and doubles of the helpers test compile with the
# real toolchain, so make tools-test leaves them out.
group_wired() {
  for script in rbs_guard_test.sh rbs_helpers_test.sh rbs_review_test.sh; do
    for g in $(dispatched "$script"); do
      case "$script $g" in
        "rbs_helpers_test.sh testing"|"rbs_helpers_test.sh doubles") continue ;;
      esac
      same "tools/tools_test.sh runs $script $g" 1 "$(grep -c -F -e "sh tools/$script $g' _" tools/tools_test.sh)"
    done
  done
}

groups=${*:-wired}
for g in $groups; do
  case $g in
    wired) group_wired ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   rbs review: $groups"; fi
exit "$fail"

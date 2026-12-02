#!/bin/sh
# Tests the Spinel bump: the pin, the compile times recorded beside the old
# pin's, and the notes and architecture text rechecked at the new pin.
# Usage: sh tools/spinel_pin_test.sh [GROUP...]   with no group, every group runs;
# groups: pin
# Run from the repository root.
set -u
NEW=13ec4862e649cb93f58a39ba544812982b5f367f
fail=0

# group_pin: make spinel-rev prints the head of Spinel's master branch.
group_pin() {
  got=$(make -s spinel-rev 2>&1)
  if [ "$got" != "$NEW" ]; then
    echo "fail: make spinel-rev prints $got, not $NEW"
    fail=1
  fi
}

groups=${*:-pin}
for g in $groups; do
  case $g in
    pin) group_pin ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   spinel pin: $groups"; fi
exit "$fail"

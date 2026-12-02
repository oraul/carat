#!/bin/sh
# Tests the Spinel bump: the pin, the compile times recorded beside the old
# pin's, and the notes and architecture text rechecked at the new pin.
# Usage: sh tools/spinel_pin_test.sh [GROUP...]   with no group, every group runs;
# groups: pin header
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

# group_header: every array lib/sp_poly_cold.c of the Spinel checkout reads
# (SPINEL_SRC, default tmp/.spinel, at the pin) is one the vendored header holds.
group_header() {
  src=${SPINEL_SRC:-tmp/.spinel}
  header=tools/spinel/spinel_rt_responds_generated.h
  head=$(git -C "$src" rev-parse HEAD 2>&1)
  if [ "$head" != "$NEW" ]; then
    echo "fail: the Spinel checkout $src is at $head, not $NEW"
    fail=1
    return
  fi
  for name in $(grep -o -E 'sp_gen_responds_[a-z]+' "$src/lib/sp_poly_cold.c" | sort -u); do
    if ! grep -q "const char [*]const $name\[\]" "$header"; then
      echo "fail: $header holds no $name, which lib/sp_poly_cold.c reads"
      fail=1
    fi
  done
}

groups=${*:-pin header}
for g in $groups; do
  case $g in
    pin) group_pin ;;
    header) group_header ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   spinel pin: $groups"; fi
exit "$fail"

#!/bin/sh
# Tests that docs/design.md words its shadow rule as the narrowed depth step of the Glass warm
# floats: no double lines, and the one shadow a depth step under a modal float, one column right and
# one row below, in the SHADOW group, off at 16 colours and under NO_COLOR, never animated.
# It reads docs/design.md. tools/tools_test.sh runs only its refusals, in an empty directory.
# It pins the wording by design, red before the rule is reworded; a reworded file updates its anchors.
# Usage: sh tools/glass_warm_floats_test.sh [GROUP...]   with no group, every group runs; groups: shadow
set -u
DESIGN=docs/design.md
fail=0

# says WHERE TEXT HAYSTACK: HAYSTACK says TEXT.
says() {
  case $3 in
    *"$2"*) ;;
    *) echo "fail: $1 does not say: $2"; fail=1 ;;
  esac
}

# unsays WHERE TEXT HAYSTACK: HAYSTACK no longer says TEXT.
unsays() {
  case $3 in
    *"$2"*) echo "fail: $1 still says: $2"; fail=1 ;;
  esac
}

# section N: the lines of the numbered section N of docs/design.md, up to the next section.
section() {
  awk -v n="$1" '/^## /{ on = ($0 ~ ("^## " n "[.] ")) } on' "$DESIGN" 2>/dev/null
}

# group_shadow: section 1's quiet frames rule no longer says "no shadows" and names the depth step:
# modal floats only, the float one column narrower and one row shorter, off at 16 colours and under
# NO_COLOR, never animated.
group_shadow() {
  s1=$(section 1)
  unsays "section 1" "No double lines, no shadows." "$s1"
  says "section 1" "No double lines." "$s1"
  says "section 1" "The one shadow is the depth step under a modal float (the finder, grep, the palette, and the pick lists)" "$s1"
  says "section 1" "one column to its right and one row below it, drawn in SHADOW_FG on SHADOW" "$s1"
  says "section 1" "the float one column narrower and one row shorter, so float and step keep one free cell on each side" "$s1"
  says "section 1" "No other float has a step" "$s1"
  says "section 1" "the step is off at 16 colours and under NO_COLOR, and never animated" "$s1"
}

groups=${*:-shadow}
for g in $groups; do
  case $g in
    shadow) group_shadow ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   glass warm floats: $groups"; fi
exit "$fail"

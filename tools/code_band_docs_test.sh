#!/bin/sh
# Tests that docs/design.md states the padded code band: the reading view line and the formula line of the grid.
# It reads docs/design.md only. tools/tools_test.sh runs only its refusals, in an empty directory.
# It pins the wording by design, red before the rewrite; a reworded file updates its anchors.
# Usage: sh tools/code_band_docs_test.sh [GROUP...]   with no group, every group runs; groups: design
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

# line PREFIX: the line of docs/design.md that starts with PREFIX.
line() {
  grep -F -- "$1" "$DESIGN" 2>/dev/null | head -n 1
}

group_design() {
  whole=$(cat "$DESIGN" 2>/dev/null)
  reading=$(line "- Reading view. ")
  formula=$(line "- The reading view: ")
  says "the reading view line" "a code band from two cells left of the margin to two cells past the measure, padded by one band row above and below and two cells on each side, the code at the margin and wrapped at the measure end with a faint mark; a band with one blank row before and after" "$reading"
  says "the formula line" "the measure first, W-4 only when the measure fails, records at the measure; the code band from max(2, margin-2) to min(W-3, margin + measure + 1), one fill row above and below the code, the code from band+2 to band end-2; every reading block ends at margin + measure - 1." "$formula"
  unsays "docs/design.md" "or its widest row" "$whole"
  unsays "docs/design.md" "max(measure, widest code row)" "$whole"
}

groups=${*:-design}
for g in $groups; do
  case $g in
    design) group_design ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   code band docs: $groups"; fi
exit "$fail"

#!/bin/sh
# Tests that docs/design.md states the padded code band: the reading view line and the formula line of the grid,
# that the comments of the band's reading state and fence note are laid out as their neighbours are, and that the comments of band and
# band_line are wrapped greedily at 76 columns, that docs/codebase-map.md lists the item end test with the reading tests, and that the row comment of the item end test explains its expected 6.
# It reads docs/design.md, carat/domain/reading_state.rb, carat/domain/markdown_text.rb, docs/codebase-map.md and test/domain_reading_item_end.rb. tools/tools_test.sh runs only its refusals, in an empty directory.
# It pins the wording by design, red before the rewrite; a reworded file updates its anchors.
# Usage: sh tools/code_band_docs_test.sh [GROUP...]   with no group, every group runs; groups: design comments layout map rowcomment
set -u
DESIGN=docs/design.md
STATE=carat/domain/reading_state.rb
TEXT=carat/domain/markdown_text.rb
MAP=docs/codebase-map.md
END_TEST=test/domain_reading_item_end.rb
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

# group_comments: no line of the class comment in reading_state.rb starts at column 0, and no line of the
# comment above note_fence in markdown_text.rb is longer than 80 characters.
group_comments() {
  if [ ! -f "$STATE" ] || [ ! -f "$TEXT" ]; then
    echo "fail: reading_state.rb or markdown_text.rb is missing"
    fail=1
    return
  fi
  flush=$(grep -c '^#' "$STATE")
  if [ "$flush" -ne 0 ]; then
    echo "fail: $flush comment line(s) of reading_state.rb start at column 0"
    fail=1
  fi
  wide=$(awk '/^ *#/ { if (length($0) > 80) n++; next } /def self\.note_fence\(/ { print n + 0; exit } { n = 0 }' "$TEXT")
  if [ "${wide:-1}" -ne 0 ]; then
    echo "fail: the comment above note_fence has ${wide:-no def} line(s) over 80 characters"
    fail=1
  fi
}

# group_layout: the comments above band and band_line in markdown_text.rb have no line over 80 characters and are
# wrapped greedily: no line would still fit within 76 characters with the first word of the line after it.
group_layout() {
  if [ ! -f "$TEXT" ]; then
    echo "fail: markdown_text.rb is missing"
    fail=1
    return
  fi
  bad=$(awk '
    function check(name,   i, w, first) {
      for (i = 1; i <= n; i++) {
        if (length(c[i]) > 80) print name ": line over 80: " c[i]
        if (i < n && c[i + 1] !~ /^ *# *$/) {
          first = c[i + 1]; sub(/^ *# */, "", first); sub(/ .*/, "", first)
          if (length(c[i]) + 1 + length(first) <= 76) print name ": ragged line: " c[i]
        }
      }
    }
    /^ *#:/ { next }
    /^ *#/ { n++; c[n] = $0; next }
    /def self\.band\(/ { check("band"); n = 0; next }
    /def self\.band_line\(/ { check("band_line"); n = 0; next }
    { n = 0 }
  ' "$TEXT")
  if [ -n "$bad" ]; then
    echo "fail: the comments of band and band_line are laid out raggedly:"
    echo "$bad"
    fail=1
  fi
}

# group_map: docs/codebase-map.md lists test/domain_reading_item_end.rb in the Rendering and syntax tests, not the Window tests.
group_map() {
  if [ ! -f "$MAP" ]; then
    echo "fail: codebase-map.md is missing"
    fail=1
    return
  fi
  section=$(awk '/^### /{ s = $0 } /`test\/domain_reading_item_end\.rb`/ { print s }' "$MAP")
  if [ "$section" = "### Window tests" ]; then
    echo "fail: test/domain_reading_item_end.rb is listed under Window tests"
    fail=1
  elif [ -z "$section" ]; then
    echo "fail: test/domain_reading_item_end.rb is not listed in codebase-map.md"
    fail=1
  fi
}

# group_rowcomment: the row comment of the item end test says the 2 spaces a page's code line keeps, so that its
# expected 6 (cell 4 plus those 2) does not read as a mistake.
group_rowcomment() {
  if [ ! -f "$END_TEST" ]; then
    echo "fail: domain_reading_item_end.rb is missing"
    fail=1
    return
  fi
  says "the row comment of domain_reading_item_end.rb" "plus the 2 spaces" "$(cat "$END_TEST")"
}

groups=${*:-design comments layout map rowcomment}
for g in $groups; do
  case $g in
    design) group_design ;;
    comments) group_comments ;;
    layout) group_layout ;;
    map) group_map ;;
    rowcomment) group_rowcomment ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   code band docs: $groups"; fi
exit "$fail"

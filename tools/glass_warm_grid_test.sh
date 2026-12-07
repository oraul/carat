#!/bin/sh
# Tests that docs/design.md holds the grid, the binding layout rules of the Glass warm look, as a
# section of its own (section 9), and that sections 1 and 8 agree with it: the explorer's clamp, the
# gutter's code at x+6, the status bar's drop order, and the key hints' columns.
# It reads docs/design.md. tools/tools_test.sh runs only its refusals, in an empty directory.
# It pins the wording by design, red before the section is written; a reworded file updates its anchors.
# Usage: sh tools/glass_warm_grid_test.sh [GROUP...]   with no group, every group runs; groups: grid agree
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

# group_grid: section 9 is titled The grid and holds each rule of the grid: columns, rows, side
# panels, the float inset, placement, the spacing scale, list columns, centring and truncation, and
# the reading view's amendment.
group_grid() {
  s9=$(section 9)
  says "section 9" "## 9. The grid" "$s9"
  says "section 9" "Columns. col 0: marks and fills only, never text" "$s9"
  says "section 9" "Chrome edge, col 1 at every size" "$s9"
  says "section 9" "Number field: x+1 to x+d, d = max(3, digits), right-aligned" "$s9"
  says "section 9" "Code: x+d+3, two empty cells after the numbers, the sign column always there (6 at 80, 120, and 160)" "$s9"
  says "section 9" "sidebar w = clamp(cols - 87, 24, 36) plus one edge cell, so code at 31 (49 cols) at 80, 40 (80 cols) at 120, 43 (117 cols) at 160" "$s9"
  says "section 9" "Status file: pill fill cols 0-8 (9 cells), two empty cells, file at 11" "$s9"
  says "section 9" "Last text column, cols - 2 (78, 118, 158)" "$s9"
  says "section 9" "Free column, cols - 1 (79, 119, 159): fills only" "$s9"
  says "section 9" "Reading text: measure min(72, W - 4) from margin max(2, floor((W - 72)/2))" "$s9"
  says "section 9" "Rows. Row 0 is the tab bar. The code area is rows 1 to rows - 3 (1-21, 1-33, 1-45)." "$s9"
  says "section 9" "The status bar is at rows - 2 and the command line at rows - 1." "$s9"
  says "section 9" "Modal floats have their top border on row 2." "$s9"
  says "section 9" "have their bottom border on rows - 4" "$s9"
  says "section 9" "Notifications have their top border on row 1." "$s9"
  says "section 9" "Side panels. Left panel (explorer): bar at x+0 (col 0)" "$s9"
  says "section 9" "width clamp(cols - 87, 24, 36) + 1: 25, 34, 37" "$s9"
  says "section 9" "Right panel (git): the edge cell x+0 (col 79 at 120) holds the bar" "$s9"
  says "section 9" "Float inset, one rule for every float and pane." "$s9"
  says "section 9" "b+2, the mark column" "$s9"
  says "section 9" "b+4, the text column" "$s9"
  says "section 9" "j+2, j+4: a pane after a T joint at column j repeats the rule" "$s9"
  says "section 9" "r-2: last text cell" "$s9"
  says "section 9" "Placement. Finder, grep: w = min(cols - 2, 140), left = floor((cols - w)/2), rows 2 to rows - 4" "$s9"
  says "section 9" "Palette, pick lists: w = min(cols - 2, 94)" "$s9"
  says "section 9" "Hover, blame: b = anchor - 2, so the text starts on the cursor column" "$s9"
  says "section 9" "Completion: b = word - 6, bar b+2, kind b+4, label b+6 on the word" "$s9"
  says "section 9" "Notifications: one frame, right border cols - 2, w = min(widest + 4, 60, floor(cols/2))" "$s9"
  says "section 9" "Key hints: columns of floor((cols - 4)/n) cells from col 3, n = 4 (3 under 100 columns)" "$s9"
  says "section 9" "Spacing scale, in cells. 1 inside one unit" "$s9"
  says "section 9" "2 between related items" "$s9"
  says "section 9" "3 between independent groups" "$s9"
  says "section 9" "List columns. One row shape for every list" "$s9"
  says "section 9" "A detail column starts 2 cells after the widest label of the whole result set, not the visible slice" "$s9"
  says "section 9" "Centring and truncation. Centring: left = floor((W - w)/2) and top = floor((H - h)/2) over the code rows" "$s9"
  says "section 9" "Status bar drop order, first to go: a plugin's segment, filetype, server name (its glyph stays), branch (cut), progress label (the spinner cell stays), percent, counts, position; the file is cut at the right edge; the pill never goes." "$s9"
  says "section 9" "the measure first, W-4 only when the measure fails, records at the measure" "$s9"
}

# group_grid_agree: section 1's Alignment and Spacing and section 8's element notes agree with the
# grid: the explorer at most 36 wide by the clamp, the gutter's code at x+6, the status bar's drop
# order, and the key hints in columns of floor((cols - 4)/n); each points at section 9.
group_agree() {
  s1=$(section 1)
  s8=$(section 8)
  says "section 1" "Alignment. Numbers are right-aligned; the sign column is always present, so text never shifts; two cells separate the gutter and the code, which starts at x+6 in every window" "$s1"
  says "section 1" "the grid of section 9" "$s1"
  says "section 1" "Spacing. One cell of padding inside every surface. Two cells between a pill and the next group, between a label and its detail, and between the gutter and the code; three cells between independent groups" "$s1"
  says "section 1" "the spacing scale of section 9" "$s1"
  unsays "section 8" "The explorer is 36 columns by default" "$s8"
  says "section 8" "The explorer is 36 columns at most, clamp(cols - 87, 24, 36), and sits on a darker panel" "$s8"
  says "section 8" "Gutter. A sign column that is always there, the line number right-aligned and faint (the cursor's bold; relative mode brightens every fifth), then two cells before the code, which starts at x+6" "$s8"
  says "section 8" "drops its segments in one order: a plugin's segment, filetype, server name, branch, progress label, percent, counts, position" "$s8"
  unsays "section 8" "Docked at the bottom above the status bar, four columns," "$s8"
  says "section 8" "Docked at the bottom above the status bar, in columns of floor((cols - 4)/n) cells (four, three under 100 columns)," "$s8"
  says "section 8" "the grid of section 9" "$s8"
}

groups=${*:-grid agree}
for g in $groups; do
  case $g in
    grid) group_grid ;;
    agree) group_agree ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   glass warm grid: $groups"; fi
exit "$fail"

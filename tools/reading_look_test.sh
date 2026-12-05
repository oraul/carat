#!/bin/sh
# Tests the docs tasks of the reading-look change: what docs/design.md
# and docs/compatibility.md record for the reading view. It reads those
# documents only; the queue and backlog move of the sprint was made by the
# planning change, and task 7.1 closes on a search that finds nothing.
# tools/tools_test.sh runs an unknown group and an empty directory as cases;
# drop this test once the change is delivered, with those cases and its
# docs/codebase-map.md line.
# It pins the change's wording by design, red before each fix.
# Usage: sh tools/reading_look_test.sh [GROUP...]   with no group, every
# group runs; groups: design-rows, compat-rows
set -u
DESIGN=docs/design.md
COMPAT=docs/compatibility.md
fail=0

# says TEXT BLOCK LABEL: the block holds TEXT.
says() {
  case $2 in
    *"$1"*) ;;
    *) echo "fail: $3 does not say: $1"; fail=1 ;;
  esac
}

# section PATTERN: the lines of the design from the heading matching
# PATTERN to the next heading of the same level, as one string.
section() {
  awk -v pat="$1" '/^## / { on = ($0 ~ pat) } on' "$DESIGN" 2>/dev/null
}

# row PREFIX: the line of section 4's table that starts with PREFIX.
row() {
  section '^## 4[.]' | grep -F -- "$1" | sed -n 1p
}

# glyph GLYPH TEXT...: the row of GLYPH exists and says each TEXT.
glyph() {
  g=$1
  shift
  line=$(row "| $g |")
  if [ -z "$line" ]; then
    echo "fail: section 4 holds no row for $g"
    fail=1
    return
  fi
  for t in "$@"; do
    says "$t" "$line" "the row of $g"
  done
}

group_design_rows() {
  glyph '`•`' 'bullet' 'faint'
  glyph '`◦`' 'level-2 bullet' 'faint'
  glyph '`○`' 'open task' 'faint'
  glyph '`✓`' 'done task' 'dim'
  glyph '`¹`' 'superscript digits' 'footnote reference' 'dim'
  glyph '`──────`' '6-cell rule' 'thematic break on a reading surface' 'faint' 'centred'
  glyph '`↪`' 'wrapped row' 'wrapped code rows on reading surfaces'
  glyph '`╭╮╰╯`' 'rounded nodes and block frames' 'only inside a drawing'
  glyph '`─` `│`' 'solid lines' 'only inside a drawing'
  glyph '`┄` `┆`' 'dotted lines and replies' 'only inside a drawing'
  glyph '`▶◀▲▼`' 'arrowheads' 'dim' 'only inside a drawing' 'beside the warning'
  glyph '`▲`' 'Warning' 'in a sign, a count, or a callout'
  glyph '`│` solid' 'the lifeline of a drawing' 'Never a row mark'
  glyph '`⋯`' "front-matter row's count" "a count as the closed fold's"
  glyph '`·`' 'separator of a reading label' 'diagram · not drawn' 'whitespace mark, which is off by default'
  rules=$(section '^## 1[.]')
  says 'strong text is bold on reading surfaces' "$rules" "section 1"
  says 'content emphasis, not chrome' "$rules" "section 1"
  says 'the one-bold rule still holds for chrome' "$rules" "section 1"
  decisions=$(section '^## 2[.]')
  says 'links are underlined on reading surfaces only' "$decisions" "R6"
  says 'the plain underline meaning a diagnostic everywhere else' "$decisions" "R6"
  elements=$(section '^## 8[.]')
  says '- Reading view.' "$elements" "section 8"
  says 'centred measure' "$elements" "the Reading view element"
  says 'tone ladder' "$elements" "the Reading view element"
  says 'no boxes' "$elements" "the Reading view element"
  says 'reading winbar and status bar' "$elements" "the Reading view element"
}

# lacks TEXT BLOCK LABEL: the block does not hold TEXT.
lacks() {
  case $2 in
    *"$1"*) echo "fail: $3 still says: $1"; fail=1 ;;
  esac
}

# paragraph TEXT: the first line of docs/compatibility.md holding TEXT.
paragraph() {
  grep -F -- "$1" "$COMPAT" 2>/dev/null | sed -n 1p
}

group_compat_rows() {
  reading=$(paragraph '`<leader>dr` shows it as reading text')
  if [ -z "$reading" ]; then
    echo "fail: $COMPAT holds no reading-view sentence"
    fail=1
  fi
  says 'quotes indented and dim with no bar' "$reading" "the reading-view sentence"
  says "with a list item's indent on every wrapped row" "$reading" "the reading-view sentence"
  lacks 'quotes as bars' "$reading" "the reading-view sentence"
  lacks "a quote's bars" "$reading" "the reading-view sentence"
  icons=$(paragraph '`ascii` uses plain characters')
  if [ -z "$icons" ]; then
    echo "fail: $COMPAT holds no option.icons paragraph"
    fail=1
  fi
  says 'quote bars, rules, and table borders of the documentation floats' "$icons" "the option.icons paragraph"
  says 'the bullets, task marks, and rules of the reading view' "$icons" "the option.icons paragraph"
  lacks 'table borders of documentation and the reading view' "$icons" "the option.icons paragraph"
}

groups=${*:-design-rows compat-rows}
for g in $groups; do
  case $g in
    design-rows) group_design_rows ;;
    compat-rows) group_compat_rows ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   reading look: $groups"; fi
exit "$fail"

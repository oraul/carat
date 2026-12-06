#!/bin/sh
# Tests that docs/design.md is the Glass warm look: renamed from Facet, opened by who carat is for,
# with the roles of the carat-dark and carat-light palettes, carat-blue named, the clay accent,
# the quiet NORMAL pill, and the tree and the missing REPLACE pill said where they belong.
# It reads docs/design.md, docs/compatibility.md, and the header comments the look touched. tools/tools_test.sh runs only its refusals, in an empty directory.
# It pins the wording by design, red before the rewrite; a reworded file updates its anchors.
# Usage: sh tools/glass_warm_docs_test.sh [GROUP...]   with no group, every group runs; groups: design compat status-comment api-comment tasks accent-comments bench-terminal
set -u
DESIGN=docs/design.md
STATUS_BAR=carat/adapters/status_bar.rb
PLUGIN_API=carat/plugin_api.rb
COMPAT=docs/compatibility.md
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

group_design() {
  whole=$(cat "$DESIGN" 2>/dev/null)
  title=$(sed -n 1p "$DESIGN" 2>/dev/null)
  opening=$(sed -n 3p "$DESIGN" 2>/dev/null)
  says "the title" "# carat's look: Glass warm" "$title"
  unsays "the title" "Facet" "$title"
  unsays "docs/design.md" "Facet" "$whole"
  says "the opening" "carat is for a backend developer who spends long hours in a terminal reading documentation, markdown, logs, diffs, and long code; every look decision is judged by that day." "$opening"
  case $opening in
    "carat is for "*) ;;
    *) echo "fail: the first paragraph does not open with who carat is for"; fail=1 ;;
  esac

  s1=$(section 1)
  s3=$(section 3)
  s5=$(section 5)
  s7=$(section 7)
  s8=$(section 8)
  pill="NORMAL is the quiet pill; a filled pill means another mode"
  says "section 1" "$pill" "$s1"
  says "section 3" "$pill" "$s3"
  says "section 5" "$pill" "$s5"

  for role in RAISE RAISE_FLOAT SHADOW SHADOW_FG RAW_FG BAND PILL MARK; do
    says "section 3" "| $role |" "$s3"
  done
  for value in '`#1f1c19`' '`#f8f4ee`' '`#ded6ca`' '`#2e2925`' '`#d97757`' '`#a94f2c`' '`#3d322b`' '`#dec5b1`'; do
    says "section 3" "$value" "$s3"
  done
  says "section 3" "11.77:1" "$s3"
  says "section 3" "13.13:1" "$s3"
  unsays "section 3" "10.5:1" "$s3"
  unsays "section 3" "12.2:1" "$s3"
  says "section 3" "carat-blue" "$s3"
  says "section 3" "carat-blue's light variant" "$s3"
  says "section 3" "light-theme-contrast" "$s3"
  unsays "section 3" "sapphire" "$s3"
  unsays "section 3" "NORMAL sapphire" "$s3"
  says "section 3" "clay" "$s3"

  says "section 5" "Clay marks" "$s5"
  unsays "section 5" "sapphire" "$s5"
  says "section 5" "the start screen is the one place it may be generous" "$s5"

  says "section 7" "REPLACE" "$s7"
  says "section 7" "-- REPLACE --" "$s7"
  unsays "section 7" "No gap is open" "$s7"
  says "section 8" "The tree shows what is on disk" "$s8"
  says "section 8" "the git panel lists deletions" "$s8"
  unsays "section 8" "sapphire" "$s8"
  unsays "section 8" "the server state is one dot" "$s8"
}

# group_compat: docs/compatibility.md gives the Glass warm values where it names the status bar's
# pill, the indent guides, the whitespace marks, the float border, the search tint, the selection,
# and the floats, and names the clay accent where the finder and the hints panel drew sapphire.
group_compat() {
  whole=$(cat "$COMPAT" 2>/dev/null)
  for old in '#30364b' '#46506e' '#d8dce8' '#a9b4d6' '#3b4157' '#c9cdd9' '#4a4129' '#f7e3a1' '#c2ccef' '#eceef3' 'sapphire' 'the one sapphire fill' 'is one dot after its name'; do
    unsays "docs/compatibility.md" "$old" "$whole"
  done
  says "the status bar row" "the pill being the quiet fill of normal mode" "$whole"
  says "the indent guides row" "carat-dark #3b352f and #5a5148, carat-light #e4ddd2 and #c9bdad" "$whole"
  says "the whitespace row" "carat-dark #3b352f, carat-light #e4ddd2" "$whole"
  says "the groups row" "(#55493f, #d2c6b6)" "$whole"
  says "the groups row" "(#5e4829, #f4dfa4)" "$whole"
  says "the groups row" "carat-light's selection is #dec5b1 and its floats #fffdf9" "$whole"
  says "the finder row" "a clay \`▎\` on the selection color" "$whole"
  says "the finder row" "marked with a clay bar" "$whole"
  says "the hints row" "a group (\`+files\`) in clay" "$whole"
}

# group_status_comment: the class header of the status bar no longer says the server's state is a dot.
group_status_comment() {
  whole=$(cat "$STATUS_BAR" 2>/dev/null | tr '\n' ' ' | sed -e 's/ *# */ /g' -e 's/  */ /g')
  unsays "the status bar's header" "one dot after its name" "$whole"
  says "the status bar's header" "The server's state is shown by its name, an ellipsis while it starts, and the error glyph before the name of a crash, with no dot" "$whole"
}

# group_api_comment: the syntax_group comment of the plugin API is wrapped, and says which groups a
# token drops and which it keeps.
group_api_comment() {
  raw=$(sed -n '/Returns a Response whose number is the id of the syntax highlight/,/def syntax_group/p' "$PLUGIN_API" 2>/dev/null)
  long=$(printf '%s\n' "$raw" | awk 'length($0) > 80 { print "long" }' | head -1)
  doc=$(printf '%s\n' "$raw" | tr '\n' ' ' | sed -e 's/ *# */ /g' -e 's/  */ /g')
  [ -z "$long" ] || { echo "fail: the syntax_group comment holds a line over 80 characters"; fail=1; }
  unsays "the syntax_group comment" "a token in one of those five is dropped" "$doc"
  says "the syntax_group comment" "a token in PmenuSel, PmenuMatch, PmenuMarkSel, PmenuLabelSel, or PmenuExtra is dropped" "$doc"
  says "the syntax_group comment" "a token in Added, Removed, or Folded (2.22) is kept" "$doc"
}

# group_tasks: task 7.1 of the change is a ticked checkbox task naming a test file that exists,
# test/adapters_status_bar.rb, which task 4.2 names too (tdd confirms a shared command by its red
# commit's parent), with a note that its rows share 4.2's file; the "Deferred by the delivery" section
# no longer holds it and still holds sprint task 11.
group_tasks() {
  file=openspec/changes/glass-warm-palette/tasks.md
  [ -f "$file" ] || file=$(ls openspec/changes/archive/*-glass-warm-palette/tasks.md 2>/dev/null | tail -1)
  line=$(grep '^- \[.\] 7[.]1 ' "$file" 2>/dev/null | head -1)
  note=$(awk '/^- \[.\] 7[.]1 /{ on = 1; next } on && /^  - /{ print; next } { on = 0 }' "$file" 2>/dev/null)
  deferred=$(awk '/^## /{ on = ($0 ~ /^## Deferred by the delivery/) } on' "$file" 2>/dev/null)
  says "task 7.1" "- [x] 7.1 " "$line"
  says "task 7.1" "[sprint 7] (test: make test-one T=test/adapters_status_bar.rb)" "$line"
  test_file=$(printf '%s\n' "$line" | sed -n 's/.*(test: make test-one T=\([^ )]*\))$/\1/p')
  [ -n "$test_file" ] && [ -f "$test_file" ] || { echo "fail: task 7.1 names a test file that does not exist: ${test_file:-none}"; fail=1; }
  says "the note of task 7.1" "test/adapters_status_bar.rb" "$note"
  says "the note of task 7.1" "4.2" "$note"
  unsays "the Deferred section" "7.1 " "$deferred"
  says "the Deferred section" "Sprint task 11 " "$deferred"
}

# group_accent_comments: the comments that called the PmenuMatch accent a sapphire bar name it by role,
# the accent, clay under carat-dark and carat-light.
group_accent_comments() {
  for file in carat/plugins/finder/plugin.rb carat/use_cases/discovery/show_key_hints.rb; do
    whole=$(cat "$file" 2>/dev/null | tr '\n' ' ' | sed -e 's/ *# */ /g' -e 's/  */ /g')
    unsays "$file" "sapphire" "$whole"
    says "$file" "clay under carat-dark and carat-light" "$whole"
  done
}

# group_bench_terminal: the benchmark's NullTerminal defines every method TerminalPort leaves to its
# subclasses, background among them, so make bench-budget does not stop on a NotImplementedError.
group_bench_terminal() {
  port=carat/ports/terminal_port.rb
  bench=bench/keys.rb
  methods=$(sed -n 's/.*NotImplementedError, "TerminalPort#\([a-z_?]*\)".*/\1/p' "$port" 2>/dev/null)
  body=$(awk '/^class NullTerminal /{ on = 1 } on { print } on && /^end/{ exit }' "$bench" 2>/dev/null)
  if [ -z "$methods" ]; then
    echo "fail: $port names no method of TerminalPort"
    fail=1
  fi
  if [ -z "$body" ]; then
    echo "fail: $bench holds no class NullTerminal"
    fail=1
  fi
  for name in $methods; do
    case $body in
      *"def $name"*) ;;
      *) echo "fail: NullTerminal in $bench does not define: $name"; fail=1 ;;
    esac
  done
}

groups=${*:-design}
for g in $groups; do
  case $g in
    design) group_design ;;
    compat) group_compat ;;
    status-comment) group_status_comment ;;
    api-comment) group_api_comment ;;
    tasks) group_tasks ;;
    accent-comments) group_accent_comments ;;
    bench-terminal) group_bench_terminal ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   glass warm docs: $groups"; fi
exit "$fail"

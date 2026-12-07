#!/bin/sh
# Tests the wording of the review findings of the glass-warm-chrome change: docs/compatibility.md no
# longer says the message row shows a visual-mode indicator or that the status bar shows an encoding,
# docs/design.md gives the status bar's one drop order, docs/compatibility.md tells the always-on
# sign column and the cursor shapes of the hit-enter question and the start screen, and docs/plugins.md
# lists the editor's own segment priorities. It reads docs/compatibility.md, docs/design.md, and
# docs/plugins.md. tools/tools_test.sh runs only its refusals, in an empty directory.
# It pins the wording by design, red before the text is fixed; a reworded file updates its anchors.
# Usage: sh tools/glass_warm_review_test.sh [GROUP...]   with no group, every group runs; groups: visual drop encoding signcolumn cursorshape plugins cursorend
set -u
COMPAT=docs/compatibility.md
DESIGN=docs/design.md
PLUGINS=docs/plugins.md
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

# group_visual: the visual modes show no -- VISUAL -- echo on the message row (the status bar's pill
# names the mode), and the pending keys end at cols - 2, in the visual-mode paragraph, the message
# row paragraph, and the palette paragraph.
group_visual() {
  whole=$(cat "$COMPAT" 2>/dev/null)
  unsays "docs/compatibility.md" "-- VISUAL" "$whole"
  says "the visual-mode paragraph" "the status bar's pill names the mode, the message row shows no visual indicator, and the pending keys end at \`cols - 2\`" "$whole"
  says "the message row paragraph" "insert and visual modes draw no mode message, since the status bar's pill shows the mode" "$whole"
  says "the palette paragraph" "insert and visual modes leave the row blank, since the status bar's pill shows the mode" "$whole"
}

# group_drop: sections 8 and 9 of docs/design.md give the status bar's one drop order as the status
# bar spec has it, with no encoding and with the percent, and cut the file at the right edge.
group_drop() {
  whole=$(cat "$DESIGN" 2>/dev/null)
  unsays "docs/design.md" "encoding" "$whole"
  unsays "docs/design.md" "the file is cut from the left" "$whole"
  says "section 8" "drops its segments in one order: a plugin's segment, filetype, server name, branch, progress label, percent, counts, position, and the file is cut at the right edge (section 9)" "$whole"
  says "section 8" "folder, branch, server, type, and the percent step back in PANEL_DIM" "$whole"
  says "section 9" "Status bar drop order, first to go: a plugin's segment, filetype, server name (its glyph stays), branch (cut), progress label (the spinner cell stays), percent, counts, position; the file is cut at the right edge; the pill never goes." "$whole"
  says "section 9" "paths are cut from the left (winbar, grep, git panel)" "$whole"
}

# group_encoding: the status bar paragraphs of docs/compatibility.md list no encoding among the dim
# segments, the encoding being never shown.
group_encoding() {
  whole=$(cat "$COMPAT" 2>/dev/null)
  unsays "the status bar paragraph" "the file type, the encoding, and the percent" "$whole"
  unsays "the palette paragraph" "the server's name, the file type, the encoding, and the percent" "$whole"
  says "the status bar paragraph" "the server's name, the file type, and the percent step back in \`StatusLineDim\`" "$whole"
  says "the palette paragraph" "the file's folder, the branch, the server's name, the file type, and the percent step back" "$whole"
}

# group_signcolumn: the sign column paragraph of docs/compatibility.md says an editing window always
# has the one-cell column and a scratch buffer only while it has signs, and the diagnostic message
# is cut at the window's edge or at cols - 2 when the window reaches the last column.
group_signcolumn() {
  whole=$(cat "$COMPAT" 2>/dev/null)
  unsays "the sign column paragraph" "a buffer with no signs has none" "$whole"
  says "the sign column paragraph" "The sign column of an editing window is always there and one cell wide, as Neovim draws \`signcolumn=yes:1\`, where its default \`auto\` takes two, so the code starts at x + 6 and the first sign shifts nothing; a plugin's scratch buffer has it only while it has signs" "$whole"
  says "the sign column paragraph" "cut with \`…\` at the window's edge, or at \`cols - 2\` when the window reaches the last column" "$whole"
}

# group_cursorshape: the cursor shape paragraph of docs/compatibility.md gives the bar to the hit-enter
# question too and no cursor to the start screen.
group_cursorshape() {
  whole=$(cat "$COMPAT" 2>/dev/null)
  unsays "the cursor shape paragraph" "a bar in insert mode and on the command line, which" "$whole"
  says "the cursor shape paragraph" "a bar in insert mode, on the command line, and at the hit-enter question, which every query prompt shares, an underline in replace mode, and no cursor on the start screen" "$whole"
}

# group_plugins: the set_segment row of docs/plugins.md lists the editor's own priorities as the
# status bar has them, with no encoding, and names the narrow bar's order; the narrow bar row of
# docs/compatibility.md drops the percent before the counts, as the priorities have it.
group_plugins() {
  whole=$(cat "$PLUGINS" 2>/dev/null)
  unsays "the set_segment row" "the encoding 20" "$whole"
  says "the set_segment row" "the editor's own are the file type 20, the link 25, \`lsp\` 30, the branch 40 (45 once cut), the progress 50, the percent 55, the counts 70, the position 80, the progress's spinner cell 85, the file 90, and the mode 100, so a narrow bar drops them in the order the Narrow bar row of \`docs/compatibility.md\` gives" "$whole"
  whole=$(cat "$COMPAT" 2>/dev/null)
  says "the narrow bar row" "the progress label (its spinner cell staying), the percent, the counts, the position" "$whole"
}

# group_cursorend: the sentence ending the cursor section of docs/compatibility.md gives the bar to the
# hit-enter question too and no cursor to the start screen.
group_cursorend() {
  whole=$(cat "$COMPAT" 2>/dev/null)
  unsays "the cursor and the terminal paragraph" "a bar in insert mode and on the command line, and an underline in replace mode" "$whole"
  says "the cursor and the terminal paragraph" "The cursor is a block in normal mode, a bar in insert mode, on the command line, and at the hit-enter question, an underline in replace mode, and no cursor on the start screen, and the current window highlights" "$whole"
}

groups=${*:-visual drop encoding signcolumn cursorshape plugins cursorend}
for g in $groups; do
  case $g in
    visual) group_visual ;;
    drop) group_drop ;;
    encoding) group_encoding ;;
    signcolumn) group_signcolumn ;;
    cursorshape) group_cursorshape ;;
    plugins) group_plugins ;;
    cursorend) group_cursorend ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   glass warm review: $groups"; fi
exit "$fail"

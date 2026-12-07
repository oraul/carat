#!/bin/sh
# Tests the wording of the review findings of the glass-warm-chrome change: docs/compatibility.md no
# longer says the message row shows a visual-mode indicator or that the status bar shows an encoding.
# It reads docs/compatibility.md. tools/tools_test.sh runs only its refusals, in an empty directory.
# It pins the wording by design, red before the text is fixed; a reworded file updates its anchors.
# Usage: sh tools/glass_warm_review_test.sh [GROUP...]   with no group, every group runs; groups: visual
set -u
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

groups=${*:-visual}
for g in $groups; do
  case $g in
    visual) group_visual ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   glass warm review: $groups"; fi
exit "$fail"

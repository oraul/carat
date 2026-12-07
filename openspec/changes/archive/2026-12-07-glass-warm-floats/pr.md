feat(floats): move every float onto the Glass warm grid

## Summary

Moves every float of the editor onto the Glass warm grid: the finder, grep, palette, hover, completion, notices, and key hints now share one inset, one placement rule, and a quiet backdrop. The council measured floats at 80x24, 120x36, and 160x48 and found cells on the wrong column, modal floats glued under the tab bar, a hover covering the status bar, and a completion with no frame. The change is painter constants and placement rules only, with no new hex value.

---

## Changes

- Place every modal float with its top border on row 2, the finder and grep to rows minus 4 at width min(cols - 2, 140), and the palette and pick lists at min(cols - 2, 94), all centred by floor.
- Draw a quiet backdrop behind modal floats, with no cursor line, no bold number, every cell in GUIDE on BG, and a one cell depth step in SHADOW under modal floats only.
- Frame the completion menu on the shared inset, join its docs pane on the right when 24 cells fit, and draw its detail column dim.
- Stack the notices in one frame of one width joined by tee rows, paint titles on FLOAT with a level glyph, and wrap a long notice to three rows ending in a dim ellipsis.
- Lay the key hints in four columns of short labels, three columns under 100 columns, with two cells between the hints of every border and group labels in regular weight.
- Anchor a hover or blame float on the cursor column under every border style, flip a hover above when it does not fit above the status bar, keep it off the right edge, and start blame values in one column.
- Start the finder preview text, the palette rows, the empty sentences, and a hover fenced code on the list or prose column, marked by fill and not by an indent.
- Keep the finder frame and its join while no file matches, and reword the no shadows rule of docs/design.md to the narrowed depth step.
- Update docs/compatibility.md, docs/codebase-map.md, and the delta specs of file-finder, command-palette, completion, hover-docs, git-panel, messages, and key-hints, and archive the change.
- Clear the Spinel diagnose warnings the new tests and the completion code raised.

---

## Testing

- Run the test of every task test first, red before its fix and green after, and the workflow tdd step confirms every red and green pair of the change.
- Run the shell test tools/glass_warm_floats_test.sh for the reworded shadow rule of docs/design.md.
- Run the security review of the diff, which reports no finding.
- Run the code review of the diff, which reports one finding in round one, the blame float anchor fixed at column minus 2 whatever the border, closed by task 10.1 with its own test, and no finding in the last round.

---

## Notes

None

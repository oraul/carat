feat(chrome): put the editor chrome on one grid in Glass warm

## Summary

Redraws the editor chrome on one grid: the gutter, the tab bar, the command line, the status bar, the splits, the diagnostic edge, and the start screen put every cell on the column the design names, and every frame is bracketed in synchronized output. The screens measured at 80x24, 120x36, and 160x48 showed cells on the wrong column, such as code one cell from the numbers, a status pill of five widths, and a hint block off the gem. The grid is written into docs/design.md as binding rules and each look change is pinned by a test that reads the drawn cells.

---

## Changes

- Bracket every frame in one write that opens with the synchronized output mode and closes with its reset, and end leave with the reset, never querying the mode
- Add the grid to docs/design.md as binding layout rules and bring its alignment, spacing, and element notes into agreement with it
- Give every window a sign column, digits of at least three cells, and two cells after them, so code starts at x+6
- Start tab labels, command-line text, and a message glyph on col 1, drop the visual-mode echo, show the bar cursor in every query, and draw a reading view's active tab as every active tab
- Fill the status pill to 9 cells, put the file at col 11, hold the position in a fixed 7-cell field, group the counts, end the pending keys at cols - 2, and use one drop order for 7 segments
- Meet splits with a joint, draw the winbar strip as one surface, and draw no rule row in a horizontal split
- Cut a diagnostic message so its ellipsis sits at cols - 2
- Centre the start-screen hints on the gem and draw no cursor there
- Draw the hit-enter question and its listing on col 1
- Document the new look in compatibility.md, plugins.md, and architecture.md, with tools tests that pin the wording

---

## Testing

- Run the tdd check over every task and review pair of the change, all 19 pairs confirmed with the test failing before its fix and passing after
- Run the security review of the worktree diff, no open finding
- Run the code review of the worktree diff over four rounds, whose findings about stale wording in compatibility.md, design.md, and plugins.md and the hit-enter column were each fixed test first, and the last round has no open finding

---

## Notes

The change is the second of the five Glass warm round 2 sprints, delivered after the palette. Painter hex values, the float inset, placement, side panels, lists, and motion are left to the other sprints, and the code bugs deferred in docs/sprints/deferred.md are untouched.

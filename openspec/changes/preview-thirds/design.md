# Design

## Context

The sprint file copies in every column, formula, and row. The symbols: b the left border, j the joint, r the right border, P the list's path cells (b+4..j-2), C the preview's code cells (j+4..r-2), R = min(cols - 2, 140) the room. Main has moved since the sprint was planned: look three (grep rows as columns, one cut shape) and the code band sprint landed, and the plugin API already stands at 2.23 (`side_width`), so this delivery's host additions take 2.24.

## Decisions

- Four themes in the sprint's order, tasks 3 and 4 in one theme so a narrow finder list never ships with a right cut; each task has its own test file so that the tdd check never sees a command two tasks share.
- Theme 1, the cut mark: the delivery's choice for where the mark is drawn is the float painter's text row, for every float row whose text is wider than its text area, not a preview flag, so no plugin API is added for it. It paints the row's text over width - 1 cells (width - 3 under ascii), trims the spaces it kept, and puts one `…` (`...` under ascii) right after the last kept character, in the dim group on the float layer, after the tokens; one `put_code` per cut row on the cached display width, no allocation. A window is not a float and keeps the clean cut.
- Tests find the preview's columns from the float (box_left, window.col, window.width, box_right) so a later split change does not restate them.
- Each task's fix commit writes its docs/design.md text, and its delta spec, as the sprint file gives them.

## Risks

- A float row that overflowed with a clean cut before now ends in a mark: tests of other floats with an overflowing row gain it, in the fix commit of task 1.1.
- Allocation budgets: nothing per key; `make bench-budget` stays at the finder 384 and grep 1100.

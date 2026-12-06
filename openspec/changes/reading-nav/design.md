# Design: the reading view's navigation

## Tests

Each task has its own test, since the workflow's tdd proves one command per task: a carat task runs `make test-one T=test/NAME.rb` on a test file named for it. Existing rows that a behavior change moves are updated in that task's fix commit, never loosened. Where a sample drawing is in the sprint file, the test holds it cell for cell.

## Tables (theme 1)

The table of the reading surface is drawn by `MarkdownText.draw_table`, which asks `fit_widths` for its column widths and draws records (`draw_records`) when it gets none. A column is fixed when every body cell holds no space and is at most `WORD_MAX` (24) cells: its width is the widest of its body cells and its header's longest word, at least 2, and it is never cut, so an identifier stays whole. Every other column is flexible. `fit_at` tries the measure and then the figure width: the room is the width less 3 cells a gap, the flexible columns share what the fixed ones leave through `shrink_widths` (the old `column_widths` search, now over a list), and the width is accepted when each flexible column that wraps keeps `WRAP_MIN` (20) cells. When neither is accepted the table is records at the measure, label column the widest header plus 2, so a record is prose, never wider than the measure. `place` already starts a figure run no wider than the measure at the margin and centres a wider one.

The rhythm is in `draw_plain`: when some body cell is wider than its column, one blank row after every body row but the last; else, for more than 10 body rows, one after every fifth body row but the last. A blank row inside a table is a figure row, so the run stays one figure. `table` adds one blank row before a table on the reading surface and `parse` leaves the gap flag set after it, so one blank row follows; the floats keep their rows as they are.

The header takes a new group, `MARKUP_TABLE_HEAD` (`@markup.table.head`, the dim tone, bold only at 16 colours), after `MARKUP_QUOTE`; COUNT is 134 and the layers follow. The rule keeps `MARKUP_MARK`.

## Later themes

Each later theme adds its design and its delta requirements under this change before its first task, as it is applied.

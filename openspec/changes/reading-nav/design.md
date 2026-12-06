# Design: the reading view's navigation

## Tests

Each task has its own test, since the workflow's tdd proves one command per task: a carat task runs `make test-one T=test/NAME.rb` on a test file named for it. Existing rows that a behavior change moves are updated in that task's fix commit, never loosened. Where a sample drawing is in the sprint file, the test holds it cell for cell.

## Tables (theme 1)

The table of the reading surface is drawn by `MarkdownText.draw_table`, which asks `fit_widths` for its column widths and draws records (`draw_records`) when it gets none. A column is fixed when every body cell holds no space and is at most `WORD_MAX` (24) cells: its width is the widest of its body cells and its header's longest word, at least 2, and it is never cut, so an identifier stays whole. Every other column is flexible. `fit_at` tries the measure and then the figure width: the room is the width less 3 cells a gap, the flexible columns share what the fixed ones leave through `shrink_widths` (the old `column_widths` search, now over a list), and the width is accepted when each flexible column that wraps keeps `WRAP_MIN` (20) cells. When neither is accepted the table is records at the measure, label column the widest header plus 2, so a record is prose, never wider than the measure. `place` already starts a figure run no wider than the measure at the margin and centres a wider one.

The rhythm is in `draw_plain`: when some body cell is wider than its column, one blank row after every body row but the last; else, for more than 10 body rows, one after every fifth body row but the last. A blank row inside a table is a figure row, so the run stays one figure. `table` adds one blank row before a table on the reading surface and `parse` leaves the gap flag set after it, so one blank row follows; the floats keep their rows as they are.

The header takes a new group, `MARKUP_TABLE_HEAD` (`@markup.table.head`, the dim tone, bold only at 16 colours), after `MARKUP_QUOTE`; COUNT is 134 and the layers follow. The rule keeps `MARKUP_MARK`.

## Blocks (theme 2)

Headings: `MARKUP_HEADING` becomes the text colour and bold at every depth (the title already is); the minor headings stay dim and regular, and no level gets a group of its own. Docs/design.md says heading bold is content emphasis, as strong text is (task 2.3).

Callouts: `block` adds the quote span only to a row that is no callout; `ReadingState.callout` is set when a callout opens and cleared by a row at quote depth 0 (a text row, a blank line, a fence), so the later paragraphs and items of a callout take no quote tone either. The kind word and the warning mark keep their groups.

Rhythm: `ReadingState.last` holds the kind of block the last row drew (text, list, quote, callout, or a level-three heading). In `parse` a row whose kind differs from the last gets one blank row before it, a source blank line gives one except after a level-three heading, a fence gives one before and after the band, and a heading but level three leaves one after it. Rows the parser flows into one row, the items of a list, and the lines of one quote stay adjacent; the blank rows still collapse to at most two since the rows above a heading are the larger of the two counts, never their sum.

Code band (task 2.2): the band's columns come from `DocsSurface#band_start` and `band_end`, computed once per block in `band`, and `place` puts a figure run that holds a band at `band_start`; the code stands at the margin, and a continuation row's mark takes the cells of the lead, spilling into the code's first cells when the lead is under 2. The right edge of prose is held by a test over every block kind (task 2.2).

Ordered lists (task 2.3): the number column already follows the widest number of a list (`ordered_width`); the task holds it with rows and says the heading rule in docs/design.md.

## Later themes

Each later theme adds its design and its delta requirements under this change before its first task, as it is applied.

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

## Position and the row ruler (theme 3)

A DocsText carries one source line per row, 0-based as a buffer's rows are: `sources`, written by `add_row` from `line_at`, which parse sets to the line it reads before it adds any row, so a blank row takes the line of the row after it. A flowed paragraph or quote adds its lines to one row, so `append_to_last` is followed by `DocsText#note_flow`, which keeps a (row, column, line) triple in `flows` for the column each later line's text starts at; `wrap` asks `source_at(row, column)` for the piece it cuts, a binary search over the triples, so a wrapped row takes the line its first word came from. A table sets `line_at` itself for each row it draws (the header's line, the separator's for the rule, then each body row's), so a record and a wrapped row repeat their row's line; `wrap` copies the line of each row it keeps, a band's rows too. The front matter row takes line 0, a title it draws the line of its `title:` key, a footnote the line that defines it (`ReadingState#note_lines`), and the blank row and rule above the notes the first note's line. `parse` counts the lines it reads, a table and the front matter jumping it by the newlines they consume.

The Buffer of a reading view gets `sources` and `figures` beside its `outline`, from the DocsText, `NO_SOURCES` and `NO_FIGURES` shared for every other buffer.

`ToggleReading` finds the row for line L as the first non-blank row whose source is the greatest one at most L (blank rows are skipped so a blank row before a block is never the block's place); the window's `top` then moves so the cursor row keeps its offset from the top, clamped by `scroll_top_to`. Back, the cursor goes to the cursor row's source line, column 0 unless the row is the first non-blank row of that line and the source's remembered cursor is on it, which keeps its column. `call` takes only the state, as `PinHover` does, and `DocsHandler` passes only the state.

The ruler is the cursor-line layer of `FramePresenter#paint_window`: for a reading view with the cursor on a non-blank figure row, a row takes the layer too when it is a non-blank figure row of the same source line; one integer comparison per visible row, a source and a figure flag read from arrays, and none at 16 colours, where the presenter's `basic_colors` is set.

## Keys (theme 4)

The scope: `Keymap::READING` is `reading`, bound like `PICK` in normal mode of a reading view's buffer and in no editor mode. `Keymap.reading_from(config)` and `pick_from` share one private walk over the configuration's lines of a scope name; `apply` checks a `keymap.reading` line on a keymap of its own, as a pick line is. A project file's line goes through `Config#binding_problem` unchanged, its mode name `reading` being none of `PROMPT_MODES` or `TEXT_MODES`, so it binds the families of `PROJECT_BINDABLE` and never a key sequence, `mode.cmdline`, or `palette.open`. The shipped lines are `q docs.toggle_reading` and `i`, `a`, `o` to `docs.edit_source`, `docs.edit_source_after`, and `docs.edit_source_below`, each with a row in docs/actions.md. `ToggleReading` takes the reading keymap and sets it as the keymap of the view's buffer, as `ShowDefinition` does for a pick list, so `HandleKey#lookup` consults it before the editor's normal mode.

The guard sits in the text itself: a `Buffer` has a `locked` message ("" for an editable buffer) and a `refused` flag, `splice`, the one place the line array changes, leaves the lines alone on a locked buffer and sets `refused`, so `insert`, `delete`, `replace`, `set_lines`, `reload`, undo, and redo are all refused, whoever calls them: a key, an ex command, `:normal`, a plugin's edit request. `ToggleReading` locks the view with the message `reading view · ␣dr to edit` (the leader as the key hints draw it, built from the configuration's leader in `EditorAssembly`). Two places show the message once, dim (an ok outcome, which the message row draws dim): `Dispatcher`, before a handler that `edits?` the command (an `ActionHandler` answers false, and the operator handlers but yank, the standalone edits but `Y`, the visual edits but the yank and the two that swap the selection's ends, the insert-mode entries, the history keys, and the repeats of a substitute answer true), so nothing runs, no register fills, and no mode is entered, and after any handler, when the buffer was refused an edit the handler was not known to make: an ex command typed on the command line runs through the dispatcher (`cmdline.execute`), `:normal` and `:g` included, so `:s` and `:d` are refused the same way. In both a selection ends. `BufferRequests#edit_buffer` answers a failure naming the message before it validates, on a locked buffer. Motions, scrolls, yanks, searches, and `:` are no edits and run as everywhere else.

`EditReadingSource` (`i`, `a`, `o`) toggles back through `ToggleReading` and enters insert mode in the source as `InsertModeHandler` does, before the cursor, after it, or on a new line below that takes the line's indent, then opens a transaction on the source buffer, so the session is one undo step that `LeaveInsert` closes, and starts the dot command's last change, so `.` repeats the insert as `i`, `a`, and `o` of normal mode do. `q` is `docs.toggle_reading`, which toggles back from a reading view.

## Later themes

Each later theme adds its design and its delta requirements under this change before its first task, as it is applied.

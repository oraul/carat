# Design: the reading view's look

## Tests

Each task has its own test, since the workflow's tdd proves one command per task: a carat task runs `make test-one T=test/NAME.rb` on a new test file named for it (a sprint-named file goes to the first task that names it, the other tasks of the sprint reading the same behavior from their own files), a docs or backlog task runs a group of `sh tools/reading_look_test.sh GROUP`. Existing rows that a behavior change moves are updated in that task's fix commit, never loosened.

## The surface (theme 1)

`DocsSurface` is a domain `Data` value: `reading` (bool), `measure` (the cells prose wraps at), `margin` (the cells a reading row starts in), and `figure` (the cells a table, a code band, or a drawing may grow to). `DocsSurface.float(width)` is the float surface (the width for the measure and the figure, no margin); `DocsSurface.reading(window_width)` computes the layout of task 4. `FormatDocs#call(state, text, raw_limit, row_limit, surface)` parses at the surface's figure width and wraps at its measure; `MarkdownText.wrap(doc, set, row_limit, surface)` frames fenced code only for the reading surface, until task 10 replaces the frame with the band. No bool is passed positionally. The async port is not touched: the formatting stays synchronous within READING_RAW_LIMIT, and the test of task 1 holds the manual port's running list empty after a toggle.

## The measure (theme 1)

`DocsSurface.reading(W)` gives measure min(72, W - 4) at least 1, margin max(2, (W - 72) / 2) in whole cells, figure W - 4 at least 1; a window narrower than 6 cells still draws. Prose rows start with the margin as spaces of the view's rows, so the cursor, search, and yank see the drawn text. A table that fits the measure starts at the margin; a wider one is centred in the window within the figure width.

## Later themes

Each later theme adds its delta requirements to the specs under this change before its first task (themes 2 to 6), as they are applied; the tones use the current palette's roles only, no new colour value and no new role.

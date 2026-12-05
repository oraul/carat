# Design: the reading view's look

## Tests

Each task has its own test, since the workflow's tdd proves one command per task: a carat task runs `make test-one T=test/NAME.rb` on a new test file named for it (a sprint-named file goes to the first task that names it, the other tasks of the sprint reading the same behavior from their own files), a docs or backlog task runs a group of `sh tools/reading_look_test.sh GROUP`. Existing rows that a behavior change moves are updated in that task's fix commit, never loosened.

## The surface (theme 1)

`DocsSurface` is a domain `Data` value: `reading` (bool), `measure` (the cells prose wraps at), `margin` (the cells a reading row starts in), and `figure` (the cells a table, a code band, or a drawing may grow to). `DocsSurface.float(width)` is the float surface (the width for the measure and the figure, no margin); `DocsSurface.reading(window_width)` computes the layout of task 4. `FormatDocs#call(state, text, raw_limit, row_limit, surface)` parses at the surface's figure width and wraps at its measure; `MarkdownText.wrap(doc, set, row_limit, surface)` frames fenced code only for the reading surface, until task 10 replaces the frame with the band. No bool is passed positionally. The async port is not touched: the formatting stays synchronous within READING_RAW_LIMIT, and the test of task 1 holds the manual port's running list empty after a toggle.

## The measure (theme 1)

`DocsSurface.reading(W)` gives measure min(72, W - 4) at least 1, margin max(2, (W - 72) / 2) in whole cells, figure W - 4 at least 1; a window narrower than 6 cells still draws. Prose rows start with the margin as spaces of the view's rows, so the cursor, search, and yank see the drawn text. A table that fits the measure starts at the margin; a wider one is centred in the window within the figure width.

## Later themes

Each later theme adds its delta requirements to the specs under this change before its first task (themes 2 to 6), as they are applied; the tones use the current palette's roles only, no new colour value and no new role.

## The tones (theme 2)

Six highlight ids follow `MARKUP_RAW_BLOCK`, in this order, COUNT 130 and the layers following: `MARKUP_TITLE` (`@markup.heading.title`, FG bold), `MARKUP_MINOR` (`@markup.heading.minor`, DIM), `MARKUP_MARK` (`@markup.mark`, FAINT), `MARKUP_RAISE` (`@markup.raise`, FG on FLOAT), `MARKUP_STRIKE` (`@markup.strikethrough`, DIM), and `MARKUP_BAND_LABEL` (`@markup.raise.label`, FAINT on FLOAT). The three existing rows move: `@markup.heading` is FG with no bold, `@markup.raw` FG on FLOAT, `@markup.link.label` FG underlined. Every row uses a role the palettes already have: the raise is the FLOAT role, the faint tone the FAINT role, so no palette gains a colour value. The mark and the band label are decorations held to 3:1, as the line numbers are, in the colour-themes spec and in the test's float helper; every other new tone is text held to 4.5:1 on the background, on the cursor line, and in a float. At 16 colours the title and the heading are bold (the heading has no hue to show it by), the link underlined, and the rest are told by their basic colour, the raise having none of its own since the band is not drawn without colour (task 5.3).

## The design rows (theme 2)

Task 2.1 edits docs/design.md only: the rows of section 4, the strong-bold sentence of section 1, the plain-underline sentence of R6, and a Reading view note in section 8. Its test, `sh tools/reading_look_test.sh design-rows`, reads docs/design.md for each of those and fails before the edit; the script, its tools-test cases, and its docs/codebase-map.md line go when the sprint is delivered, as the sprint-wording tests before it did.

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

## Headings, inline marks, lists, and quotes (theme 3)

The reading look of this theme is the reading surface's alone: `MarkdownText.parse` takes the `DocsSurface` in place of the table width (the width is its figure), and the documentation floats keep their bars, bullets, heading group, and indentation, so a float row never moves. A small `ReadingState` record, built once per parse, holds what the reading surface remembers down the file: whether the title was drawn, the indentations of the open list items, and, per list level, where the scan for the widest number of an ordered list stopped and how wide that was.

Headings. `parse` finds a heading's level before it adds the row, so it adds the blank rows above first (two for a later H1 and an H2, one for the others, none at the top) and holds a blank row below the title, a later H1, and an H2. `block` gives the first H1 `@markup.heading.title`, H1 to H3 `@markup.heading`, and H4 to H6 `@markup.heading.minor`, and draws no marker. A heading starts at the page's left edge and wraps at the measure under its first word, since its row has no prefix.

Inline marks. `inline` takes the surface's reading flag: a code span keeps every byte between its backticks on every surface (an escape, a marker, and a bracket inside it are text), and takes `@markup.raise` on the reading surface and `@markup.raw` on a float; `~~strike~~` drops its tildes and takes `@markup.strikethrough` on the reading surface only. Links, strong, and italic keep their groups, whose looks the tones of theme 2 already moved. A table cell's marks are task 4.1's.

Lists. A row carries its own prefix (`DocsText#prefix`): the cells before its text, which `wrapped` repeats as spaces under a continuation row, so the glyph needs no recognising by its look. An item at level n (the open indentations it is inside of, at most four drawn) starts 3 cells per level in, with `•` at the first level and `◦` below it, in `@markup.mark`, two spaces and its text. A task item draws `○` (mark) or `✓` (dim, its text dim too). An ordered item draws its number and delimiter dim, left-padded to the widest number of its list, found by scanning forward once per list and level, so `9.` stands under `10.`; its text starts one cell after the delimiter. Under the ascii icon set the marks are `*`, `-`, `o`, and `x`.

Quotes. On the reading surface a quote draws `@markup.quote` (dim, italic: the one new highlight id of this theme, Neovim's own name for it, on the existing roles), indented 3 cells per depth with no bar, and a GitHub callout (`[!NOTE]`, `[!TIP]`, `[!IMPORTANT]`, `[!WARNING]`, `[!CAUTION]`) drops its tag for the kind word in `@markup.heading.minor`, a warning or caution first adding `▲` (`!` under ascii) in the warning diagnostic tone. An unknown tag stays text.

The tidy of task 3.3 follows the backlog entry's outline after a check against the code: one `CODE_INDENT`, one heading helper (`heading_level`, which also gives `heading?` and `heading_text`), `wrapped` returning nothing, and one `Buffer.from_docs` over a typed `SyntaxLines` list that `Buffer#styles` holds, so the `styles` line of the lint exemption goes.

## Tables (theme 4)

A table is read once into a scratch `DocsText` that holds a cell per row, its marks read out by `inline` and kept as spans on the reading surface (dropped on a float, whose tables stay bordered and unmarked). Its natural widths are the widest cell of each column, at least CELL_MIN, and a table over the room is narrowed by `column_widths` as before: the room is the figure width less 3 cells between columns on the reading surface, and less the frame (3 per column and 1) on a float.

The reading table has no frame: a header row of cells joined by 3 spaces with `@markup.heading.minor` over each header cell, a rule of the icon set's line glyph in `@markup.mark` as wide as the table, then the body rows, each row the height of its tallest wrapped cell, each cell aligned by `padded`, the row trimmed at its right. A cell wraps through `cell_lines`, which now fills a `DocsText` with the pieces and their spans cut with them, the table moving each piece's spans to its column.

A table that cannot give each column CELL_MIN cells in the room is drawn as records on both surfaces: each body row a record of one row per cell, its header (`@markup.heading.minor` on the reading surface) padded to the widest header plus 2 cells, the value wrapped at the rest of the figure width and hanging at the value column, one blank row between records, and with no body row the headers alone, one a row. `table` no longer answers -2 and `parse` no longer keeps a table's source lines, so the `source` bool goes, and a narrow table's header never joins a paragraph line before it.

Task 4.3 slices a cell at once at its unescaped pipe in `split_cells` (one `byteslice` per cell, the escape `\|` read out by one pass over the slice) and pulls the cut-finding loop `cell_lines` and `wrapped` shared into `cut_piece`, which finds where a piece of at most `width` cells is cut and where the next piece starts. Task 4.4 records the prefix of every row `parse` adds in `DocsText#prefix` (the bars, spaces, bullet or mark of a row, a code block's indent), so `wrapped` hangs a continuation row under it with `hang` (spaces and bars kept, any other cell a space) and never reads a prefix back from the text, a plain row that looks like a prefix hanging under nothing; `DocsText#append_to_last` grows the last row in place, in the place of the aliasing `last_line=`, so a paragraph of many lines is still joined in linear time.

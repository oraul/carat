## ADDED Requirements

### Requirement: A float opened with wrap wraps its lines
`FloatOptions` SHALL gain a `wrap` field (API 2.26), false for `FloatOptions.at` and every float that does not set it, which keeps today's paint. A float opened with wrap SHALL treat the first two cells of every line as its mark column (the plugin's own mark or two spaces) and the rest as text, and SHALL draw a line wider than its text room on further rows, top down from the window's top: each further row starts with a faint `↪` (`>` under `option.icons ascii`, the plain glyph under `NO_COLOR`, in the dim group on the float layer) and a space in the mark column, and its text on the text column after the hang, min(the line's indent, 24, floor(room / 2)), room being the text cells less the two of the mark column. A row SHALL break after the last space or one of `,`, `(`, and `.` that follows some text and lies within its last 16 cells, else at the last text cell; the spaces after a break open no row, a wide character is never split, and nothing is cut sideways, so no row ends in `…`. A line whose rows pass the window's bottom SHALL show the rows that fit. The host SHALL map rows to pieces of lines from the window's top and build them again only when the buffer, the top, the size, or the tabstop changed, so a frame allocates nothing.

#### Scenario: A wrap float paints a long line on further rows with a faint mark
- **WHEN** a float opened with wrap holds a line of 18 text cells on a room of 10
- **THEN** its first row holds the first 10 cells and its second row the mark `↪` and a space in the mark column, then the rest after the hang

#### Scenario: A wrap float breaks after a space within the last 16 cells
- **WHEN** a line has a space within the last 16 cells of its room, and another has none
- **THEN** the first breaks after the space and the second at the last text cell

#### Scenario: A wrap float never splits a wide character
- **WHEN** a wide character would take the last cell of a row and the one after
- **THEN** it starts the next row

#### Scenario: A wrap float hangs a continuation
- **WHEN** a line is indented 8 cells on a room of 10
- **THEN** its further rows hang 5 cells, half the room

#### Scenario: A wrap float shows the rows that fit
- **WHEN** a line's rows pass the window's bottom
- **THEN** the rows that fit are shown and no mark of a cut is drawn

#### Scenario: The mark of a wrap float under ascii and NO_COLOR
- **WHEN** a wrap float is drawn under `option.icons ascii` and under `NO_COLOR`
- **THEN** the mark is `>` in the first and the plain `↪` in the float's own group in the second

#### Scenario: A wrapping float takes no menu row
- **WHEN** a plugin calls `style_float` with a selected row of 0 or more on a float opened with wrap
- **THEN** the request fails with "A wrapping float takes no selected row: -1 for none" and changes nothing, since a wrapping float paints every row in `NormalFloat` with no menu row, bar, or mark; -1 with spans is kept

#### Scenario: A float without wrap keeps its paint
- **WHEN** a float is opened with `FloatOptions.at` or without wrap
- **THEN** a row that runs past its room is cut as before

#### Scenario: The plugin API is 2.26
- **WHEN** the host's API version is read
- **THEN** it is 2.26, which adds `FloatOptions#wrap` to 2.25's container requests, and a plugin written against an older 2.x still loads

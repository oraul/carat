# command-palette Specification

## Purpose
The command palette: one list of every action and ex command with its key and description, filtered by typing, so a user finds and runs a command without knowing its key.

## Requirements

### Requirement: Leader p and F1 open the palette
With the default configuration, in normal mode, `<leader>p` and `<F1>` SHALL open the command palette: a bordered float titled `Commands N/M` (N matching, M listed) whose first row is the query, `> ` and the typed text, where the cursor stands, the command-line row blank, then a row for every core action, enabled plugin action, and ex command, the first selected. A row SHALL show the entry's name (an ex command with its `:`), its first normal-mode key, or nothing, and its description.

#### Scenario: Open with the leader
- **WHEN** the default configuration is loaded on "a.txt" in a 24-row terminal and Space, "p" are typed
- **THEN** the message row is blank, a float titled "Commands" has `> ` on its first row, the cursor after it, and shows rows with names, keys, and descriptions, such as "window.split", "<C-w>s", and "Split window"

#### Scenario: The query is the float's first row (the palette)
- **WHEN** the palette is open and "wsp" is typed, then Left and "x"
- **THEN** the float's first row reads `> wsp`, then `> wsxp`, the cursor stands in that row after the text before the command line's cursor, the message row is blank, and the title reads `Commands N/M` with the matches and the entries

#### Scenario: A screen with no room for a list row
- **WHEN** the screen has too few rows for the float's query row and a list row and the palette is opened
- **THEN** no float shows and the prompt `> ` and the typed text stand on the command-line row

#### Scenario: Open with F1
- **WHEN** `<F1>` is typed in normal mode
- **THEN** the palette opens as with `<leader>p`

#### Scenario: Ex commands are listed
- **WHEN** the palette is open and "nohl" is typed
- **THEN** the row of ":nohlsearch" shows with its description

### Requirement: Typing filters the list
Each character typed at the palette's prompt SHALL filter the list to the entries whose name or description holds the typed characters in order, the first of them (and the first after each `_` typed) starting a word or a dotted segment, ignoring ASCII case and a leading `:`, as the completion popup filters; Backspace SHALL widen it again. A text no entry matches SHALL show an empty float reading "No match". The first entry SHALL be selected after every change of the text.

#### Scenario: Fuzzy match
- **WHEN** the palette is open and "wsp" is typed
- **THEN** the first row is "window.split"

#### Scenario: Description match
- **WHEN** the palette is open and "vertically" is typed
- **THEN** the rows of "window.vsplit" and ":vsplit" show

#### Scenario: Nothing matches
- **WHEN** "zzzzqx" is typed
- **THEN** the float reads "No match"

### Requirement: The best match comes first
The filtered list SHALL put an entry whose name or description starts with the typed text first, then one matching more typed characters consecutively, then the shorter text, and equal matches in the table's order.

#### Scenario: Segment starts win
- **WHEN** the palette is open and "ws" is typed
- **THEN** "window.split" is listed before "window.vsplit"

### Requirement: Ctrl-N and Ctrl-P move the selection
While the palette is open, `<C-n>` SHALL select the next entry and `<C-p>` the previous one, stopping at the ends, and the float SHALL scroll to keep the selected row shown.

#### Scenario: Move down and up
- **WHEN** the palette is open, "split" is typed, and `<C-n>` is typed twice and `<C-p>` once
- **THEN** the second row is selected

### Requirement: Enter runs the selected entry
Enter SHALL close the palette and return to normal mode, then run the selected entry: an action as if its key had been pressed in normal mode (a motion moves, an operator waits for its motion), an ex command as if its full name had been typed after `:` and Enter, its message and error shown as such. Enter with no entry SHALL only close the palette.

#### Scenario: Run an action
- **WHEN** "a.txt" is shown, the palette is open, "wsp" is typed, and Enter is typed
- **THEN** no float shows, the mode is normal, and two windows show

#### Scenario: Run an ex command
- **WHEN** the buffer of "a.txt" is modified, the palette is open, ":write" is selected, and Enter is typed
- **THEN** "a.txt" holds the buffer's text

#### Scenario: An operator waits for its motion
- **WHEN** the palette is open, "operator.delete" is selected, Enter is typed, and then "j" is typed
- **THEN** two lines are deleted

### Requirement: Esc closes the palette
Esc at the palette's prompt SHALL close the float and return to normal mode with nothing run; `:` and the search keys typed while the palette is open SHALL be text of the prompt.

#### Scenario: Cancel
- **WHEN** the palette is open, "split" is typed, and Esc is typed
- **THEN** no float shows, the mode is normal, and one window shows

### Requirement: The palette costs nothing while closed
A key typed while the palette is closed SHALL allocate nothing more than before this capability.

#### Scenario: Benchmark held
- **WHEN** `make bench` runs the `lh` scenario
- **THEN** its allocations per key equal main's recorded figure

### Requirement: Matched characters are marked

The palette SHALL draw the characters the typed text matched in the description of each shown row in `PmenuMatch`, and in `PmenuMatchSel` on the selected row, when the description ranked the entry. A row ranked by its name SHALL mark nothing, the name having no cell in the row. A matched character a column's cut hides SHALL not be drawn. With an empty text nothing SHALL be marked.

#### Scenario: A matched name's letters in PmenuMatch

- **WHEN** the user presses `<Space>p`, types `wsp`, and moves the selection off the `window.split` row
- **THEN** that row, ranked by its name, draws no character in `PmenuMatch`, the name having no cell in the row

#### Scenario: A description match is marked in its column

- **WHEN** the user presses `<Space>p` and types `vertically`
- **THEN** the `window.vsplit` row draws the matched letters of its description in `PmenuMatch` or `PmenuMatchSel`

#### Scenario: The selected row's match in PmenuMatchSel

- **WHEN** the user presses `<Space>p` and types `vertically`
- **THEN** on the selected row the matched letters are drawn in `PmenuMatchSel` and the rest of the description in `PmenuSel`

### Requirement: A row leads with its label and fits its columns by display cells

Each palette row SHALL show, from its text column (two cells in), the entry's description, its readable label, then 2 cells, then its first normal-mode key in a column at the row's right end whose last cell is the float's last text cell, the key right-aligned in it and written in carat notation: the leader as `␣`, a control key as `^W` for `<C-w>`, so `<Space>gp` takes 3 cells. The key column SHALL be as wide as the widest key of the whole result set (the matches of the typed text, not the shown rows), at most 12 cells, so it does not move while the list scrolls, and absent when no match has a key. A row SHALL show no id column: the description runs from its text column to the key column minus 2, so it has the text's width less 4 and less the key column's. Under 24 cells of text the key SHALL be left out, so every row shows its label. No key width SHALL stop the editor.

#### Scenario: A key of wide characters

- **WHEN** `keymap.normal あいうえおかき window.split` is configured and the user presses `<Space>p` and types `window.split`
- **THEN** the palette shows the `window.split` row with its key cut to at most 11 cells ending in `…`, in the last 12 cells of the row, and the editor keeps running

#### Scenario: A key with combining marks

- **WHEN** a key of letters each followed by a combining accent is bound to `window.split` and the user opens the palette and types `window.split`
- **THEN** the key takes one cell per letter, keeps every accent with its letter, and ends at the row's last cell

#### Scenario: No id column

- **WHEN** the user presses `<Space>p` at 80, 120, and 160 columns
- **THEN** no row shows an action name or an ex command's name, and a description that fits the room of the name column and the key column shows whole

#### Scenario: The label first, the key in caret notation on the right

- **WHEN** the user presses `<Space>p` and types `palette.open`
- **THEN** the row reads `Command palette` from cell 2 and ends in `␣p`, the key written in carat notation and right-aligned, its last cell the row's last, two cells at least between the description and the key

#### Scenario: A 29-character name is whole

- **WHEN** the user presses `<Space>p` and types `inner_single`
- **THEN** the row shows the description of `textobject.inner_single_quote` and no name, the id showing only in the bottom border when that row is selected

#### Scenario: A narrow palette leaves the name out

- **WHEN** the screen is 46 columns wide under `option.winborder none`, so the palette's text is 42 columns, and the user presses `<Space>p` and types `window.split`
- **THEN** the `window.split` row reads `Split window` from cell 2 and `^Ws` ends at the row's last cell, no name drawn, and no cell of the row is drawn in `PmenuExtra` or `PmenuExtraSel`

#### Scenario: A palette at the smallest screen shows a label

- **WHEN** the screen is 8 columns wide, the narrowest the palette opens at, under the default border or `option.winborder none`, or the palette's text is under 24 columns, and the user presses `<Space>p` and types `window.split`
- **THEN** the `window.split` row starts with the first characters of `Split window` from cell 0 (cell 2 where the text is 8 cells or more) and shows no key

### Requirement: A cut text is marked

A description wider than its column SHALL be cut at a character boundary, a combining mark kept with its character, its last shown cell `…`, or `>` under `option.icons ascii`, so the cut shows.

#### Scenario: A cut description is marked

- **WHEN** the screen is 80 columns wide and the user presses `<Space>p` and types `completion`, so a description longer than its column shows
- **THEN** that description is cut at a character boundary and its last shown cell is `…`

#### Scenario: An ascii cut mark

- **WHEN** `option.icons ascii` is configured and a description longer than its column shows
- **THEN** its last shown cell is `>`

### Requirement: A palette row stands on the query's column
Each palette row SHALL keep the row anatomy of the list floats: the left border at b, one cell of padding at b+1, the bar of the selected row at b+2, one space, and the row's text at b+4, the column the typed text of the query row starts at (its prompt `>` stands at b+2). The columns of a row SHALL be counted from that text, so a cut and a matched character move by two cells and the row's width stays the float's. The row `No match` SHALL start at b+4 too.

#### Scenario: The rows share the query's column
- **WHEN** the palette opens at 80, 120, or 160 columns
- **THEN** with the box's left border at b, every row's padding at b+1 is empty, the selected row's bar `▎` is at b+2, a space is at b+3, and the text of every row starts at b+4, the column of the typed text, at columns 14, 15, 16, and 17 for b = 13 at 120

#### Scenario: The empty row shares the query's column
- **WHEN** the palette's typed text matches nothing
- **THEN** `No match` starts at b+4

### Requirement: The palette stands on row 2, centred
The palette SHALL draw its top border on row 2, min(cols - 2, 94) cells wide with its left border at floor((cols - width) / 2), whatever the typed text matches.

#### Scenario: The palette stands on row 2 at every size
- **WHEN** the palette opens at 80 by 24, 120 by 36, and 160 by 48
- **THEN** its box and its depth step together span rows 2 to 19 and columns 1 to 78, 13 to 106, and 33 to 126, the box one row and one column smaller

### Requirement: The palette stands on a depth step
The palette SHALL draw a depth step under its box where the host draws it, at 24 bits and at 256 colors with colors on: one column to the right of it and one row below it, from the column after its left corner and the row after its top border, in the SHADOW group, the box one column narrower and one row shorter so the box and its step keep one free cell on each side. Where the step is not drawn, under `NO_COLOR` and at 16 colors, the box SHALL take the step's column back where its width is the screen's room less the step and not capped at its 89 text cells, so its box spans columns 1 to 78 at 80 by 24 where it spans 1 to 77 at 256 colors, and SHALL be as it was where its width is capped (120, 160); its rows stay within its place. The step SHALL NOT animate.

#### Scenario: The step lies under the palette
- **WHEN** the palette opens at 120 by 36 on a terminal of 24 bits or 256 colors
- **THEN** the box spans rows 2 to 18 and columns 13 to 105, and the SHADOW cells are column 106 on rows 3 to 19 and row 19 on columns 14 to 106

#### Scenario: No step without colors
- **WHEN** the palette opens under `NO_COLOR` or at 16 colors
- **THEN** no cell is drawn in the SHADOW group

#### Scenario: The palette takes the step's column back
- **WHEN** the palette opens at 80 by 24 under `NO_COLOR` or at 16 colors
- **THEN** its box spans columns 1 to 78 and no cell is drawn in the SHADOW group, at 120 by 36 and 160 by 48 its box is as it is at 256 colors

### Requirement: The selected command's id shows in the bottom border

The palette SHALL show the id of the selected row's entry, its action name or `:` and the ex command's name, as the float's footer: dim on the bottom edge from b+2, a blank on each side, cut to the edge. With no match the footer SHALL be empty.

#### Scenario: The id of the selected row

- **WHEN** the user presses `<Space>p` and types `window.split`
- **THEN** the bottom border row reads `window.split` from b+2 in the dim group, and moving the selection with `<C-n>` shows the next row's id

#### Scenario: No match

- **WHEN** the user presses `<Space>p` and types text nothing matches
- **THEN** the bottom border carries no text

### Requirement: The palette's keys are built once

The palette SHALL write the keys of its entries in carat notation once, when it opens, and count their cells once, so a frame builds no key string but the blanks of a right-aligned row and the palette's allocations per key do not rise.

#### Scenario: The keys are ready when the palette opens

- **WHEN** the user presses `<Space>p`
- **THEN** the palette's keys hold `␣p` for `palette.open` and its key widths hold 2 for it, before any key is typed

### Requirement: A cut description ends in one shape

A description the palette cuts SHALL end in the cut mark right after its last kept character, the blanks that cut left at its end trimmed first, and the mark SHALL never stand in the cell before the key column or in the row's last cell.

#### Scenario: A cut at a blank keeps no blank before the mark

- **WHEN** a description is cut where its last kept character is a blank
- **THEN** the row shows the text up to the blank's left, then the cut mark, and no blank between them

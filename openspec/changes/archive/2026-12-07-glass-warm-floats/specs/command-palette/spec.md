## ADDED Requirements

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
The palette SHALL draw a depth step under its box: one column to the right of it and one row below it, from the column after its left corner and the row after its top border, in the SHADOW group, the box one column narrower and one row shorter so the box and its step keep one free cell on each side. The step SHALL NOT be drawn under `NO_COLOR` or at 16 colors, and it SHALL NOT animate.

#### Scenario: The step lies under the palette
- **WHEN** the palette opens at 120 by 36 on a terminal of 24 bits or 256 colors
- **THEN** the box spans rows 2 to 18 and columns 13 to 105, and the SHADOW cells are column 106 on rows 3 to 19 and row 19 on columns 14 to 106

#### Scenario: No step without colors
- **WHEN** the palette opens under `NO_COLOR` or at 16 colors
- **THEN** no cell is drawn in the SHADOW group

## MODIFIED Requirements

### Requirement: A row leads with its label and fits its columns by display cells

Each palette row SHALL show, from its text column (two cells in), the entry's description, its readable label, then its name in a 30-cell column, then its first normal-mode key in a 12-cell column at the row's right end, a control key in caret notation (`^W` for `<C-w>`). Each column SHALL start at the same cell on every row. Under 20 description cells the name SHALL be left out, under 12 the key too, so every row shows its label. No key width SHALL stop the editor.

#### Scenario: A key of wide characters

- **WHEN** `keymap.normal あいうえおかき window.split` is configured and the user presses `<Space>p` and types `window.split`
- **THEN** the palette shows the `window.split` row with the name starting 42 cells and the key 12 cells before the row's end, the key cut to at most 11 cells ending in `…`, and the editor keeps running

#### Scenario: A key with combining marks

- **WHEN** a key of letters each followed by a combining accent is bound to `window.split` and the user opens the palette and types `window.split`
- **THEN** the key takes one cell per letter, keeps every accent with its letter, and starts 12 cells before the row's end

#### Scenario: A 29-character name is whole

- **WHEN** the user presses `<Space>p` and types `inner_single`
- **THEN** the row shows `textobject.inner_single_quote` whole from 42 cells before the row's end, followed by a space

#### Scenario: The label first, the key in caret notation on the right

- **WHEN** the user presses `<Space>p` and types `window.split`
- **THEN** the `window.split` row reads `Split window` from cell 2, the name from 42 cells before the row's end, and `^Ws` starting 12 cells before the row's end

#### Scenario: A narrow palette leaves the name out

- **WHEN** the screen is 46 columns wide under `option.winborder none`, so the palette's text is 42 columns, and the user presses `<Space>p` and types `window.split`
- **THEN** the `window.split` row reads `Split window` from cell 2 and `^Ws` from 30 cells, without the name, and no cell of the row is drawn in `PmenuExtra` or `PmenuExtraSel`

#### Scenario: A palette at the smallest screen shows a label

- **WHEN** the screen is 8 columns wide, the narrowest the palette opens at, under the default border or `option.winborder none`, or the palette's text is under 24 columns, and the user presses `<Space>p` and types `window.split`
- **THEN** the `window.split` row starts with the first characters of `Split window` from cell 0 (cell 2 where the text is 8 cells or more) and shows no key, while at 24 columns of text and wider the key `^Ws` starts 12 cells before the row's end

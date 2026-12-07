## MODIFIED Requirements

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

## ADDED Requirements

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

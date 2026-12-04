## ADDED Requirements

### Requirement: The title sits at the left of the top edge
A float's title SHALL be drawn in `FloatTitle` from the cell after the left corner of its top edge, with one blank cell on each side, its count (a last word that starts with a digit, as in `Files 2069`) in `MsgDim`, and cut at a character boundary when the edge is too short for it.

#### Scenario: A left title
- **WHEN** a bordered float 10 columns wide titled "doc" is opened
- **THEN** its top edge reads `╭ doc ───────╮` and the title's cells, its blanks included, are in `FloatTitle`

#### Scenario: A float title's count is dim
- **WHEN** a bordered float 14 columns wide is titled "Files 2069"
- **THEN** its top edge reads `╭ Files 2069 ────╮`, the name and its blanks are in `FloatTitle`, and the count's cells are in `MsgDim`

#### Scenario: A long title is cut at the left
- **WHEN** a bordered float 4 columns wide is titled "a long title"
- **THEN** its top edge holds the corners, a blank on each side, and as much of the title as fits between them

### Requirement: A modal float dims the screen behind it
A modal float, the command palette and a plugin float attached to a prompt (the finder, the pick lists), SHALL dim the screen behind it: before the floats are drawn, the cells of the rows above the message row that hold a glyph in `Normal`, `LineNr`, or a syntax, icon, or markup group SHALL take `IblIndent`, the GUIDE tone, keeping the cell's cursor-line, float, or sidebar layer. The tab row, the status bar, blanks, the message row, and the floats themselves SHALL keep their groups; a float that is not modal (completion, hover, signature, hints, a notification) SHALL leave the text behind it as it is; under `NO_COLOR` nothing SHALL be dimmed. Opening or closing a modal float SHALL repaint every window row.

#### Scenario: A modal float dims the text behind it
- **WHEN** a modal float is open over a window whose text is in `Normal` and a syntax group on the cursor line
- **THEN** the text cells are in `IblIndent`, with the cursor-line layer kept, while the tab row, the message row, a blank cell, and the float's own text keep their groups

#### Scenario: A non-modal float leaves the text behind it in its own colors
- **WHEN** a float that is not modal is open over the same window
- **THEN** every cell behind it keeps its group

#### Scenario: NO_COLOR keeps the text behind a modal float plain
- **WHEN** `NO_COLOR` is set and a modal float is open
- **THEN** the text behind it keeps its groups

#### Scenario: The palette dims the screen behind it and closing it repaints the text in its colors
- **WHEN** the user opens the command palette over a file and closes it with `<Esc>`
- **THEN** the file's text is in `IblIndent` while the palette is open and in its own groups after it closes

#### Scenario: The finder dims the screen behind it and closing it repaints the text in its colors
- **WHEN** the user opens the finder over a file and closes it with `<Esc>`
- **THEN** the file's text is in `IblIndent` while the finder is open and in its own groups after it closes

### Requirement: Floats that share an edge are joined by tees
Where a box's top or bottom corner lies on the opposite corner of another box, in the border group, the painter SHALL draw the cell as a tee, `┬` on a top edge and `┴` on a bottom edge, in the style's own glyph (`╦` and `╩` under `double`, `+` in ASCII, none under `solid`), whichever box is drawn last; boxes that only touch, or leave a column between them, keep their corners.

#### Scenario: Floats that share an edge are joined by tees
- **WHEN** a float of 10 columns at column 4 and a float of 8 columns at column 17, both at row 2 with 2 rows, are open
- **THEN** their top edges read `╭ doc ───────┬──────────╮`, their text rows hold one `│` in column 17, and their bottom edges read `╰────────────┴──────────╯`, the tees in the border group

#### Scenario: The tee does not depend on which float is drawn last
- **WHEN** the right float is opened before the left one
- **THEN** the same rows are drawn

#### Scenario: Floats side by side with no shared edge keep their corners
- **WHEN** the right float starts in column 18
- **THEN** each box keeps its own corners and no tee is drawn

#### Scenario: A tee takes the border style and its ASCII form
- **WHEN** `option.winborder double` or `single` is set, or `option.icons ascii`
- **THEN** the tees are `╦` and `╩`, `┬` and `┴`, or `+`

#### Scenario: A joined frame repaints as a full repaint does
- **WHEN** one of the joined floats is refilled and an edit is made under them
- **THEN** the screen equals a full repaint and the tee stays

## REMOVED Requirements

### Requirement: The title is centered on the top edge
**Reason**: The title moved to the left of the top edge with a dim count (docs/design.md section 1).
**Migration**: The requirement The title sits at the left of the top edge states it.

## MODIFIED Requirements

### Requirement: A float is placed by its spec over the layout
A float SHALL show its buffer in a box of the given text rows and columns, padded by one column on each side and bordered when asked, its top-left corner at the given offset from the editor's top-left cell ("editor") or the cursor cell ("cursor"). The box SHALL stay on the screen above the message row, less its margin when editor-anchored: its size cut first, then moved in. The windows under it SHALL keep their size and text.

#### Scenario: Editor-anchored float with a border and a title
- **WHEN** a float of 2 rows by 10 columns with a border and the title "doc" is opened at row 2, column 4 of the editor in a 40 by 12 editor
- **THEN** rows 2 to 5 from column 4 to 17 show a rounded border with "doc" at the left of its top edge and the float's two lines inside it after one column of padding, and the rest of the rows show the window under it

#### Scenario: Cursor-anchored float
- **WHEN** a float without a border is opened at row 1, column 0 from the cursor while the cursor is on screen row 2, column 8
- **THEN** screen row 3 shows one column of padding at column 8 and the float's first line from column 9

#### Scenario: A float too large for the screen is cut and moved in
- **WHEN** a float of 30 rows by 100 columns is opened at row 5, column 50 in a 40 by 12 editor
- **THEN** its box spans rows 1 to 9 and columns 1 to 38, leaving the top row, the row above the message row, and the first and last columns to the windows under it

### Requirement: A float's text fits the screen beside its frame
A float's frame SHALL be its padding, one column on each side, and its border, one column on each side, when it is bordered and `option.winborder` draws an edge. The floats the editor opens (the palette, the documentation, signature, and definition floats, and the key hints) SHALL lay their rows out no wider than the screen less its margin and that frame, so placement cuts none of their rows.

#### Scenario: The palette keeps its right border while the filter shrinks
- **WHEN** the screen is 120 by 36 or 60 by 24 and "<Space>p" is typed and then a filter one key at a time until nothing matches
- **THEN** after each key every row of the palette's box ends with its right border in the box's last column, and each row is shown whole up to the padding before that border

#### Scenario: Without an edge the palette uses the border columns
- **WHEN** `option.winborder none` is set, the screen is 60 by 24, and "<Space>p" is typed
- **THEN** the palette's text is 56 columns wide, the screen less its margin and its padding, and each row is shown whole

#### Scenario: An 80-column hover row shows its last word
- **WHEN** the screen is 80 columns wide and `K` shows documentation of one paragraph longer than the screen
- **THEN** the float's rows are wrapped at 74 columns and the last word of each row is drawn inside the box, before its right padding and border

#### Scenario: The signature and the peek fit a narrow screen
- **WHEN** the screen is 40 columns wide and a signature label or a peeked definition line is longer than the screen
- **THEN** the float's text is 34 columns wide and shown whole inside its border

#### Scenario: The key hints use the border columns without an edge
- **WHEN** the screen is 38 by 8 and "<Space>x" shows nine hints of 11 cells, or a hint longer than the screen, once under `rounded` and once under `none`
- **THEN** the hints' text is 32 columns wide under `rounded` and 34 under `none`, the docked width, fitting 2 columns of hints, the long hint cut to that width, and every hint row laid out is shown

#### Scenario: The frame rule
- **WHEN** a float's widest text is asked for a 40-column screen under `rounded` and under `none`
- **THEN** it is 34 and 36 columns, and a placed box of that text fills the screen less its margin, never cut

### Requirement: A float's padding takes the float's colors
The padding columns of a float SHALL be blank and drawn in the group of their row: `NormalFloat`, or for a menu `Pmenu`, and `PmenuSel` on its selected row, so a selected row spans the box from edge to edge. The left padding cell of a menu's selected row SHALL hold the bar of the selected row, in `PmenuMarkSel`, unless the row marks itself.

#### Scenario: Padding in NormalFloat
- **WHEN** a bordered float is opened
- **THEN** the cell between its left border and its text and the cell between its text and its right border are blank in `NormalFloat`

#### Scenario: The selected row spans the padding
- **WHEN** the completion popup shows with its first row selected
- **THEN** the popup has no border, the selected row's left padding cell holds the bar in `PmenuMarkSel`, and its right padding cell is in `PmenuSel`

### Requirement: A menu's selected row is the selected row of design section 5
A menu float's selected row, the palette's, the completion menu's, the command line's, and a plugin pick list's, SHALL be drawn as the sapphire bar in `PmenuMarkSel` in the padding cell at the left of its text, the label across its text cells in `PmenuLabelSel`, bold on the selection fill, and `PmenuSel` in the padding cell at the right, with no band of `PmenuSel` under the label; a row whose text starts with the bar, or whose first cell a plugin styled in `PmenuMarkSel`, SHALL keep its own bar and take no second one. The bar SHALL be the `current` glyph of the unicode set, and of the ascii set (`|`) when `option.icons` is `ascii` or under `NO_COLOR`, which keeps the bar and the bold label. Spans of the row (`PmenuMatchSel`, `PmenuExtraSel`) SHALL be drawn over the label.

#### Scenario: A menu's selected row: the bar in PmenuMarkSel, the label in PmenuLabelSel, the fill to the right, and no band; the other rows in Pmenu
- **WHEN** a bordered menu float of three rows with the second selected is painted
- **THEN** the second row's left padding cell holds `▎` in `PmenuMarkSel`, its text cells are in `PmenuLabelSel`, its right padding cell in `PmenuSel`, and the other rows' cells are in `Pmenu` with a blank padding

#### Scenario: Under option.icons ascii the selected row's bar is a pipe
- **WHEN** the same float is painted with `option.icons ascii`
- **THEN** the bar cell holds `|` in `PmenuMarkSel`

#### Scenario: Under NO_COLOR the selected row keeps its bar, as a pipe, and its bold label
- **WHEN** the same float is painted under `NO_COLOR`
- **THEN** the bar cell holds `|` in `PmenuMarkSel` and the text cells are in `PmenuLabelSel`

#### Scenario: A row that starts with the bar keeps its own
- **WHEN** the selected row's text is `▎ two`
- **THEN** the left padding cell holds no bar and takes the fill

#### Scenario: The palette, the completion menu, and the command line's menu draw it at every depth
- **WHEN** the palette, the completion menu, or the command line's menu is open at 24-bit color, at 16 colors, or under `NO_COLOR`
- **THEN** exactly one bar is drawn, on the selected row, and the cells after it are in `PmenuLabelSel`

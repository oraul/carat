## ADDED Requirements

### Requirement: A preview line that runs past the last text cell ends in a dim ellipsis
A float row whose text, past the window's left, is wider than the float's text area SHALL keep its characters on every text cell but the last, trim the spaces it kept at its end (never back past the first text cell), and put one `…` (U+2026) right after the last kept character, so the mark stands on the last text cell at the latest; a wide character that would take the last two cells SHALL be dropped and the mark follow the last character kept; a line exactly as wide as the text area SHALL end on its last cell with no mark; the cell after the text area SHALL stay padding. The mark SHALL be in the dim group on the float layer, painted after the row's tokens, the plain glyph under `NO_COLOR`, and under `option.icons ascii` the three cells `...` ending on the last text cell at the latest. The finder's and the grep's preview rows SHALL be drawn so; a window, the editor or a diff window, SHALL keep the clean cut with no mark.

#### Scenario: A preview line past the last text cell ends in a dim ellipsis
- **WHEN** the finder previews a file whose line is one cell wider than the preview's text area
- **THEN** the line's characters end on the cell before the last text cell, the last text cell holds `…` in the dim group on the float layer, and the cell after it is blank

#### Scenario: A line exactly as wide as the preview has no mark
- **WHEN** the finder previews a file whose line is as wide as the preview's text area
- **THEN** the line ends on the last text cell and no `…` is on the row

#### Scenario: A cut trims the spaces before the mark
- **WHEN** the finder previews a line whose kept cells end in spaces
- **THEN** the `…` stands right after the last character that is not a space

#### Scenario: A wide character at the cut is dropped
- **WHEN** the finder previews a line whose wide character would take the last two text cells
- **THEN** the character is nowhere on the row and the `…` follows the last character kept

#### Scenario: The grep preview marks a cut hit row
- **WHEN** the grep picker's highlighted line is wider than its preview's text area
- **THEN** the hit row's bar stands on the joint plus 2 and its text ends in the `…` on the last text cell at the latest

#### Scenario: The mark under NO_COLOR and under ascii
- **WHEN** a preview line is cut under `NO_COLOR` and under `option.icons ascii`
- **THEN** the mark is the plain `…` in the first and `...` ending on the last text cell at the latest in the second

#### Scenario: A window keeps the clean cut
- **WHEN** a file's line wider than the editor window is shown with wrapping off
- **THEN** it runs to the window's last text column and no `…` is on its row

### Requirement: The finder and grep list take a third of the frame
Beside a preview (a screen of at least 100 columns) the list of the finder, the grep picker, and the buffer and recent pickers SHALL have a text width of (R - 8) / 3 cells, R being min(cols - 2, 140), never under 36 cells, 34 of them path cells after its mark, since the keys in its bottom border end at the column the joint cannot stand left of; the joint SHALL stand on the list's left border plus its text width plus 3, and the preview SHALL take the rest of the frame. The widths SHALL follow the screen's size alone, so no key and no match count moves the joint, and a resize moves it. Without a preview the list SHALL keep the width it has.

#### Scenario: The list takes a third of the frame at 120
- **WHEN** the finder opens at 120 by 36
- **THEN** the list's text is 36 cells wide from column 3, its path text starts on column 5, the joint is on column 40, the preview's code runs 72 cells from column 44, and the right border stands on column 117

#### Scenario: The list takes a third of the frame at 160
- **WHEN** the finder opens at 160 by 48
- **THEN** the list starts on column 10 with a text of 44 cells, the joint is on column 57, and the preview's code runs 86 cells from column 61

#### Scenario: The list never gets fewer than 34 path cells
- **WHEN** the finder opens at 100 by 36
- **THEN** the list's text is 36 cells wide, the joint is on column 40, and the preview's code runs 52 cells

#### Scenario: Grep and the other pickers share the joint
- **WHEN** the grep picker or the buffer picker opens at 120 or 160 columns
- **THEN** its list and preview have the finder's columns

#### Scenario: A narrow screen has no preview
- **WHEN** the screen is 99 columns wide or 80 by 24 and the finder opens
- **THEN** only the list shows, with the width it had before

#### Scenario: Typing never moves the joint and a resize does
- **WHEN** the user types text that matches one file, many, or none, or grep's count grows, and then the screen grows from 120 to 160 columns
- **THEN** the boxes stay as they were while typing, and the joint moves to column 57 on the resize

### Requirement: A finder path wider than the list is cut from the left
A row of the file, buffer, and recent pickers whose path, counted in cells, a wide character taking two, is wider than the list's path cells (P) SHALL show a dim `…` on its first path cell and then the longest tail of the path that starts at a `/` and fits in the P - 1 cells after it, or, when no such tail fits, the last P - 1 cells of the path; a path that fits SHALL show whole with no mark. The folder part SHALL stay dim and the name bright, the matched letters SHALL shift with the cut, and a match in the hidden part SHALL show no span. The highlighted row SHALL take the same cut. A resize SHALL rebuild the cut rows for the new width and typing SHALL NOT.

#### Scenario: A path that fits shows whole
- **WHEN** the finder opens at 120 by 36 and a listed path is 31 cells wide
- **THEN** the path shows whole on columns 5 to 35 with no `…`

#### Scenario: A path is cut from the left at a slash when the tail fits
- **WHEN** a 54-cell path `carat/plugins/deeply_nested_fixtures/finder/matcher.rb` is listed at 120 by 36 and the query is `matcher`
- **THEN** the row reads `…/finder/matcher.rb` on columns 5 to 23, the `…` and `/finder/` dim and `matcher.rb` bright, the match on columns 14 to 20

#### Scenario: A path with no slash tail that fits is cut at its last cells
- **WHEN** a 52-cell path whose last directory is wider than 33 cells with its name is listed at 120 by 36
- **THEN** the row reads `…` and the last 33 cells of the path on columns 5 to 38

#### Scenario: A wider list keeps a longer tail
- **WHEN** the same 54-cell path is listed at 160 by 48
- **THEN** the row reads `…/deeply_nested_fixtures/finder/matcher.rb` on columns 14 to 55, `matcher` marked on columns 46 to 52

#### Scenario: A path of wide characters is cut by its cells
- **WHEN** a path of 20 wide characters and `.md`, 23 characters and 43 cells, is listed at 120 by 36, and another of 15 wide characters, `/`, and `ab.md`, 21 characters and 36 cells
- **THEN** the first reads `…` and its last 15 wide characters and `.md` on columns 5 to 38, and the second reads `…/ab.md` on columns 5 to 11, neither cut on the right by the painter

#### Scenario: A match in the hidden part shows no span
- **WHEN** the query is `deeply matcher` at 120 by 36
- **THEN** no cell of the hidden part or of the `…` is marked and `matcher` is marked on columns 14 to 20

#### Scenario: The highlighted row and the other pickers take the cut
- **WHEN** the cut path is the highlighted row, or the buffer picker lists it
- **THEN** the row reads as the cut row above

#### Scenario: A resize rebuilds the cut
- **WHEN** the screen grows from 120 to 160 columns with the finder open
- **THEN** the row reads the longer tail

#### Scenario: A list without a preview shows every path whole
- **WHEN** the finder opens at 80 by 24 on the same project
- **THEN** every path shows whole from column 5

## MODIFIED Requirements

### Requirement: A wide screen previews the grep row's file around its line
When the screen is at least 100 columns wide the grep picker SHALL show a second bordered float beside its list, titled with the highlighted row's path, showing as many lines of that file as the float is high with the row's line in the middle, from the text the picker read when it opened and never from a new file read. The row's line SHALL start with the list's highlight mark `▎ ` and every other line with two spaces, each line less the indent its shown rows share: the smallest count of leading spaces over the shown lines that are not blank, hidden after the mark or the two spaces, so the bar stands on the joint plus 2, its space on the joint plus 3, and the least indented line starts on the joint plus 4, every other line keeping its indent past it; an empty line SHALL stay empty and not count, and the shared indent SHALL be taken again when the highlight moves to another line. Opening the row SHALL still go to its real line and column. A narrower screen SHALL show no preview.

#### Scenario: A wide screen previews the matched line
- **WHEN** the screen is 120 columns wide on 24 rows and the highlighted row is line 20 of a file of 40 lines
- **THEN** a float titled with the file's path shows lines 11 to 28 with line 20 marked

#### Scenario: A narrow screen shows no grep preview
- **WHEN** the screen is 99 columns wide and the user types a query that matches a line
- **THEN** only the list float shows

#### Scenario: The preview is built from the stored text
- **WHEN** a matched file changes on the disk after the picker opened and the highlight moves to its row
- **THEN** the preview shows the text the picker read when it opened

#### Scenario: A grep preview hides the indent its rows share
- **WHEN** the grep picker previews a window of lines each indented eight spaces or more, one of them empty
- **THEN** the hit's bar stands on the joint plus 2, its space on the joint plus 3, the least indented line's text starts on the joint plus 4, and the empty line stays empty

#### Scenario: A relative indent stays
- **WHEN** one line of that window is indented two spaces more than the others
- **THEN** its text starts on the joint plus 6, and a line cut at the last text cell is cut after the shift

#### Scenario: A preview with an unindented row shifts nothing
- **WHEN** a line of the window has no indent
- **THEN** every line shows as it is, the hit's text on the joint plus 12 when it is indented eight spaces

#### Scenario: The dedent follows the highlight
- **WHEN** the highlight moves to a hit whose window shares a different indent
- **THEN** the preview hides that indent, and the first hit's window hides its own again when the highlight returns

#### Scenario: Enter opens the hit at its real line and column
- **WHEN** the user presses Enter on a hit of an indented line
- **THEN** the file opens at that line and at the column of the first match, the hidden indent counted

### Requirement: The finder's boxes share an edge
The finder SHALL size its boxes from the float frame the host answers, so under every border style the list box starts one column from the screen's left edge, the list box alone ends one column before the screen's right edge, and with the preview the preview box ends one column before the screen's right edge and starts in the list box's last column under a drawn border, sharing its edge, and in the column after the list box under `option.winborder none`. The boxes SHALL never leave a column of the window under them between them.

#### Scenario: The finder boxes share an edge
- **WHEN** the screen is 120 columns wide under the shipped border and the finder opens on a project with a file
- **THEN** the list box spans columns 1 to 40 and the preview box columns 40 to 118, the one border in column 40 drawn `┬` on the top edge

#### Scenario: The finder boxes share an edge without a border
- **WHEN** the screen is 120 columns wide under `option.winborder none` and the finder opens on a project with a file
- **THEN** the list box spans columns 1 to 39 and the preview box columns 40 to 118, no column between them

### Requirement: The grep list is sized as the file finder's list
The grep list SHALL use the width and the place the file finder's list has beside its preview, and its preview the width and the place of the file finder's.

#### Scenario: The grep list is sized as the file finder's list
- **WHEN** the screen is 120 columns wide and the user types a query that matches a line
- **THEN** the list and the preview float have the width and the column of the file finder's list and preview, the joint on column 40

### Requirement: A picker with no match keeps its frame
While no row shows, a finder or grep picker on a screen of at least 100 columns SHALL keep its list box, its preview box, and the join between them, the preview pane empty and untitled, so the frame does not change size while the typed text changes. A narrower screen keeps the list alone.

#### Scenario: The finder keeps its frame with no match
- **WHEN** the finder opens at 120 by 36 and the typed text matches no file
- **THEN** the box spans columns 1 to 118, the top border holds `┬` and the bottom border `┴` at column 40, and the preview pane holds no text

#### Scenario: The grep picker keeps its frame while idle
- **WHEN** the grep picker opens at 120 by 36 with no text typed
- **THEN** the box spans columns 1 to 118 with its join and an empty preview pane

### Requirement: Grep rows are columns of path, line number, and code

A grep row SHALL show, after the list's mark, the file's path, 2 cells, the line number, 2 cells, and the line's code, with no colon. The path column SHALL be as wide as the widest path of the whole result set, at most a third of the list's text width, so it does not move while the list scrolls, and narrower when the code would get fewer than 16 cells, the path column giving way first and keeping at least its `…` and one cell; a shorter path SHALL be padded and a longer one cut from the left, to a dim `…` and the last characters of the path. The line numbers SHALL be right-aligned to the widest number of the result set. The code SHALL have its leading blanks stripped, so it starts at one column on every row. A line the list's edge cuts SHALL end in a dim `…` on the last text cell, after its last kept character, and a line that fits SHALL show whole.

#### Scenario: Paths, numbers, and code stand in columns

- **WHEN** the user presses `<Space>fg` at 80, 120, and 160 columns and types a word held by lines of paths of different lengths, at line numbers of one and two digits, one indented
- **THEN** every row shows its path padded to the widest, two cells, its number right-aligned, two cells, and its code from one column, with no colon

#### Scenario: The path column is cut from the left

- **WHEN** a path is longer than a third of the list's text
- **THEN** its row shows a dim `…` and the last characters of the path in the path column, whose width is that third

#### Scenario: A line cut at the list's edge ends in a dim ellipsis

- **WHEN** a matching line is longer than the room of the code
- **THEN** its row ends in a dim `…` on the list's last text cell, and a line that fits shows whole with no `…`

#### Scenario: The path column gives way before the code gets fewer than 16 cells

- **WHEN** the user presses `<Space>fg` at 120 columns and types a word held by a line whose number has three, four, or five digits
- **THEN** the path is cut to 11, 10, or 9 cells, the number is right-aligned in 3, 4, or 5 cells, and the code takes 16 cells ending on column 38, its cut mark on that column

### Requirement: The finder and the grep picker stand on a depth step
The finder and the grep picker, the buffer and recent pickers included, SHALL draw a depth step under their frame, the list and the preview together, where the host draws it, at 24 bits and at 256 colors with colors on: one column to the right of it and one row below it, from the column after its left corner and the row after its top border, in the SHADOW group; the boxes are one column narrower and one row shorter, so the frame and its step keep one free cell on each side. Where the step is not drawn, under `NO_COLOR` and at 16 colors, the boxes SHALL take its cells back, reading the cell count from the frame the host answers (`FloatFrame#step`): one column wider and one row taller, so the frame keeps one free cell on each side there too, the joint staying where it is at every depth. The step SHALL NOT animate.

#### Scenario: The step lies under the finder
- **WHEN** the finder opens at 120 by 36 on a terminal of 24 bits or 256 colors
- **THEN** the boxes span rows 2 to 31 and columns 1 to 117, and the SHADOW cells are column 118 on rows 3 to 32 and row 32 on columns 2 to 118

#### Scenario: No step without colors
- **WHEN** the finder opens under `NO_COLOR` or at 16 colors
- **THEN** no cell is drawn in the SHADOW group

#### Scenario: The frame takes the step's cells back
- **WHEN** the finder or the grep picker opens under `NO_COLOR` or at 16 colors at 80 by 24, 120 by 36, and 160 by 48
- **THEN** the boxes span rows 2 to 20, 2 to 32, and 2 to 44, and columns 1 to 78, 1 to 118, and 10 to 149, the list's path text is 72 cells wide at 80, the joint stays on 40 at 120 and on 57 at 160 with the preview's code 73 and 87 cells wide, and one more list and preview row is shown than at 256 colors

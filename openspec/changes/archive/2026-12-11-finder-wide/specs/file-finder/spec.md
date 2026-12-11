## RENAMED Requirements

- FROM: `### Requirement: The finder and the grep picker stand on row 2, centred`
- TO: `### Requirement: The finder and the grep picker stand on row 2, as wide as the screen`

## REMOVED Requirements

### Requirement: The finder and grep list take a third of the frame
**Reason**: The user decided on 2026-12-09 that the finder's list is as wide as the widest path of its listing, so a third of the frame, capped at 140 columns, no longer sizes it.
**Migration**: The requirement "The finder and grep list are as wide as the widest path" replaces it.

### Requirement: A preview line that runs past the last text cell ends in a dim ellipsis
**Reason**: The user decided on 2026-12-09, finder option 3, that a preview line wraps with a faint `↪` instead of ending in `…`; the cut stays for the float rows that do not wrap.
**Migration**: The requirement "A float row that runs past the last text cell ends in a dim ellipsis" keeps the cut for floats that do not wrap, and "A preview line that runs past the last text cell wraps" replaces it for the previews.

## MODIFIED Requirements

### Requirement: The finder's boxes share an edge
The finder SHALL size its boxes from the float frame the host answers, so under every border style the list box starts one column from the screen's left edge, the list box alone ends one column before the screen's right edge, and with the preview the preview box ends one column before the screen's right edge and starts in the list box's last column under a drawn border, sharing its edge, and in the column after the list box under `option.winborder none`. The boxes SHALL never leave a column of the window under them between them.

#### Scenario: The finder boxes share an edge
- **WHEN** the screen is 120 columns wide under the shipped border and the finder opens on a project with a file
- **THEN** the list box spans columns 1 to 40 and the preview box columns 40 to 118, the one border in column 40 drawn `┬` on the top edge

#### Scenario: The finder boxes share an edge without a border
- **WHEN** the screen is 120 columns wide under `option.winborder none` and the finder opens on a project with a file
- **THEN** the list box spans columns 1 to 38 and the preview box columns 39 to 118, no column between them

### Requirement: The finder and the grep picker stand on row 2, as wide as the screen
The finder and the grep picker SHALL draw their top border on row 2 and their bottom border on row rows - 4, so a dimmed code row stays free above and below; their box, the list and the preview together, SHALL be cols - 2 cells wide, with its left border on column 1, at every size. The buffer and recent pickers SHALL stand as the finder does.

#### Scenario: The finder stands on row 2 at every size
- **WHEN** the finder or the grep picker opens at 80 by 24, 120 by 36, 160 by 48, and 200 by 50
- **THEN** its box and its depth step together span rows 2 to 20, 2 to 32, 2 to 44, and 2 to 46, and columns 1 to 78, 1 to 118, 1 to 158, and 1 to 198

#### Scenario: The float spans the screen at 120, 160, and 200
- **WHEN** the finder opens on a project whose widest path is 92 cells at 120 by 36, 160 by 48, and 200 by 50 at 24 bits
- **THEN** the frame spans columns 1 to 117, 1 to 157, and 1 to 197, the depth step on columns 118, 158, and 198 and on rows 32, 44, and 46, the top border on row 2 and the bottom border on rows 31, 43, and 45, with 27, 39, and 41 list rows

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
- **THEN** the boxes span rows 2 to 20, 2 to 32, and 2 to 44, and columns 1 to 78, 1 to 118, and 1 to 158, the list's path text is 72 cells wide at 80, the joint stays on 40 at 120 and at 160 with the preview's code 73 and 113 cells wide, and one more list and preview row is shown than at 256 colors

#### Scenario: The wide frame takes the step's cells back
- **WHEN** the finder opens at 160 by 48 on a project whose widest path is 92 cells at 16 colors and under `NO_COLOR`
- **THEN** the right border is on column 158, the preview is one cell wider, and the joint stays on 72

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
- **WHEN** the same 54-cell path is listed at 160 by 48, where the list is as wide as the widest path, 54 cells
- **THEN** the row reads the longest tail, the whole path, on columns 5 to 58, `matcher` marked on columns 49 to 55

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
- **THEN** the row reads the whole path

#### Scenario: A list without a preview shows every path whole
- **WHEN** the finder opens at 80 by 24 on the same project
- **THEN** every path shows whole from column 5

#### Scenario: A path is cut with the new width of the list
- **WHEN** the widest path of the project, 92 cells, is listed at 120 by 36, 160 by 48, and 200 by 50
- **THEN** the row reads a dim `…` and the path's last 33 cells on columns 5 to 38 at 120, a dim `…` and its last 65 cells on columns 5 to 70 at 160, and the whole path on columns 5 to 96 at 200

### Requirement: A wide screen previews the highlighted file
When the screen is at least 100 columns wide a second bordered float, right of the list and titled with the highlighted path, SHALL show the first rows of the highlighted file, following the highlight, its lines wrapping as a line of the preview does; a file that cannot be read SHALL show its message as the only row. A narrower screen SHALL show no preview. The grep picker's preview is its own requirement.

#### Scenario: A wide screen shows the preview
- **WHEN** the screen is 120 columns wide and the highlighted file is `lib/beta.rb` holding `b = 2`
- **THEN** a float titled `lib/beta.rb` shows `b = 2`

#### Scenario: A narrow screen shows no preview
- **WHEN** the screen is 80 columns wide and the finder opens
- **THEN** only the list float shows

### Requirement: The grep preview is centred and clamped at the file's ends
The preview window SHALL hold as many lines as fill the float's rows, the row's line placed so its first row is the one at the middle, the float's height divided by two, where the lines before it fill exactly that many rows and on the nearest row above it where they cannot (a line that wraps takes more than one row), moved to start at line 1 when that is lower, and to end at the file's last line when it would end later; a file with fewer rows SHALL show whole. A line the picker did not store because it is empty SHALL show as an empty line, the empty lines at the file's end included, and the window SHALL cover no line past the last the picker read of a file.

#### Scenario: The preview is centred on the matched line
- **WHEN** the highlighted row is line 50 of a file of 100 lines on a 24-row screen
- **THEN** the preview shows lines 41 to 58 with line 50 the tenth

#### Scenario: The preview is clamped at the file's start and end
- **WHEN** the highlighted row is line 3, or line 38 of 40, or line 1195 of a file of 1200 lines
- **THEN** the preview shows lines 1 to 18, 23 to 40, or 1183 to 1200

#### Scenario: The preview ends at the file's last line
- **WHEN** the highlighted row's file ends in empty lines after its last non-empty line
- **THEN** the preview shows those empty lines below it

#### Scenario: The grep preview centres the hit's first row
- **WHEN** the highlighted line runs 120 cells at 120 by 36, and in another file seven lines of 120 cells stand before it
- **THEN** the hit's first row, its bar on the joint plus 2, is the 15th row of the preview in both, its second row holds the rest after the mark, and the lines before it start on the first row

#### Scenario: The grep preview is clamped at the file's ends with wrapped rows
- **WHEN** the highlighted line is line 3, or line 58 of 60, and runs 120 cells
- **THEN** the preview starts on line 1 with the hit's first row the third, or ends on line 60 on its last row with the hit's first row the 25th

## ADDED Requirements

### Requirement: The finder and grep list are as wide as the widest path
Beside a preview (a screen of at least 100 columns) the list of every picker SHALL have a text width of clamp(P + 2, 36, min(I - 82, floor(I / 2))) cells, P being its listing's widest path in display cells and I being cols - 10, the floor of 36 winning where the minimum is under it. The joint SHALL stand on the list's left border plus its text width plus 3, and the preview SHALL take the rest, at least 80 text cells where the screen has them.

#### Scenario: The list takes its floor at 120
- **WHEN** the finder opens at 120 by 36 on a project of short paths
- **THEN** the list's text is 36 cells wide from column 3, its path text starts on column 5, the joint is on column 40, the preview's code runs 72 cells from column 44, and the right border stands on column 117

#### Scenario: A short project keeps the floor at 160
- **WHEN** the finder opens at 160 by 48 on a project of short paths
- **THEN** the list starts on column 1 with a text of 36 cells, the joint is on column 40, and the preview's code runs 112 cells from column 44

#### Scenario: The list is as wide as the widest path
- **WHEN** the finder opens on a project whose widest path is 92 cells at 120 by 36, 160 by 48, and 200 by 50, and on one whose widest path is 50 cells at 160 by 48 and 200 by 50
- **THEN** the joint is on column 40, 72, and 98 for the first, with the preview's text from column 44 to 115, 76 to 155, and 102 to 195, and on column 56 at both sizes for the second, with the preview's text from column 60 to 155 and from 60 to 195

#### Scenario: The list keeps its floor of 36
- **WHEN** the finder opens on a project whose widest path is 20 cells at 120 by 36, 160 by 48, and 200 by 50
- **THEN** the joint is on column 40 at every size and the preview's text runs from column 44 to column cols - 5

#### Scenario: The list never gets fewer than 34 path cells
- **WHEN** the finder opens at 100 by 36
- **THEN** the list's text is 36 cells wide, the joint is on column 40, and the preview's code runs 52 cells

### Requirement: The finder and grep joint never moves while typing
P SHALL be measured once, when the picker opens: the project's files for the finder and the grep picker, so their joints match, the listed buffers for the buffer picker, the recent files for the recent picker. The widths SHALL follow that listing and the screen's size alone, so no key and no match count moves the joint and a resize does. Without a preview the list SHALL keep the width it has.

#### Scenario: Grep and the other pickers share the joint
- **WHEN** the grep picker or the buffer picker opens at 120 or 160 columns over a project of short paths
- **THEN** its list and preview have the finder's columns

#### Scenario: Grep and the other pickers share the wide joint
- **WHEN** the grep picker opens at 120 by 36, 160 by 48, and 200 by 50 over a project whose widest path is 92 cells, and the buffer picker over the same project with one short buffer open
- **THEN** the grep picker's boxes are the finder's, and the buffer picker's list is 36 cells wide with the joint on column 40

#### Scenario: A narrow screen has no preview
- **WHEN** the screen is 99 columns wide or 80 by 24 and the finder opens
- **THEN** only the list shows, with the width it had before

#### Scenario: A narrow screen keeps its list
- **WHEN** the finder opens at 100 by 30 and at 80 by 24
- **THEN** the joint is on column 40 with the preview's text from 44 to 95 at 100, and at 80 the list alone spans columns 1 to 77 on rows 2 to 19, 15 list rows

#### Scenario: Typing never moves the joint and a resize widens the preview
- **WHEN** the user types text that matches one file, many, or none, or grep's count grows, and then the screen grows from 120 to 160 columns on a project of short paths
- **THEN** the boxes stay as they were while typing, and the joint stays on column 40 on the resize while the preview widens

#### Scenario: Typing never moves the wide joint and a resize does
- **WHEN** the user types a query that leaves only short paths, one match, or none at 160 by 48 on a project whose widest path is 92 cells, and then the screen grows to 200 by 50
- **THEN** the boxes stay as they were while typing and the joint moves from column 72 to column 98 on the resize

### Requirement: A float row that runs past the last text cell ends in a dim ellipsis
A row of a float that is not a menu and does not wrap, whose text, past the window's left, is wider than the float's text area, SHALL keep its characters on every text cell but the last, trim the spaces it kept at its end (never back past the first text cell), and put one `…` (U+2026) right after the last kept character, so the mark stands on the last text cell at the latest; a wide character that would take the last two cells SHALL be dropped and the mark follow the last character kept; a line exactly as wide as the text area SHALL end on its last cell with no mark; the cell after the text area SHALL stay padding. The mark SHALL be in the dim group on the float layer, painted after the row's tokens, the plain glyph under `NO_COLOR`, and under `option.icons ascii` the three cells `...` ending on the last text cell at the latest. The finder's and the grep's preview floats wrap their lines instead and SHALL show no such mark; a window, the editor or a diff window, SHALL keep the clean cut with no mark.

#### Scenario: A float row past the last text cell ends in a dim ellipsis
- **WHEN** a float that does not wrap shows a line one cell wider than its text area
- **THEN** the line's characters end on the cell before the last text cell, the last text cell holds `…` in the dim group on the float layer, and the cell after it is blank

#### Scenario: A line exactly as wide as the float has no mark
- **WHEN** a float that does not wrap shows a line as wide as its text area
- **THEN** the line ends on the last text cell and no `…` is on the row

#### Scenario: The mark under NO_COLOR and under ascii
- **WHEN** a float row is cut under `NO_COLOR` and under `option.icons ascii`
- **THEN** the mark is the plain `…` in the first and `...` ending on the last text cell at the latest in the second

#### Scenario: A preview row has no ellipsis
- **WHEN** the finder or the grep picker previews a line wider than its text area
- **THEN** the line wraps on further rows and no preview row holds `…`

#### Scenario: A window keeps the clean cut
- **WHEN** a file's line wider than the editor window is shown with wrapping off
- **THEN** it runs to the window's last text column and no `…` is on its row

### Requirement: A preview line that runs past the last text cell wraps
The finder's and the grep picker's preview floats SHALL open with wrap, so a preview line wider than the text room (the float's text cells less the two of its mark column, which hold the bar or two spaces) goes on further rows: each further row starts with a faint `↪` and a space in the mark column (the joint plus 2 and plus 3) and its text on the text column (the joint plus 4) after the hang, min(the line's indent once the shared indent is hidden, 24, floor(room / 2)); a row breaks after the last space or one of `,`, `(`, and `.` within its last 16 cells, else at the last text cell, and a wide character is never split. The mark column is empty on a file preview's rows and a grep preview's unmarked rows, so the wrap costs no text cell, and a grep preview's bar `▎` stays on its line's first row. Rows fill top down and a line whose rows pass the bottom shows the rows that fit; nothing is cut sideways and no preview row ends in `…`. The mark is `>` under `option.icons ascii` and the plain `↪` under `NO_COLOR`.

#### Scenario: A long preview line wraps at 120, 160, and 200
- **WHEN** the finder previews a file whose second line is four spaces and 100 `a`, at 120 by 36, 160 by 48, and 200 by 50 over a project whose widest path is 92 cells
- **THEN** the line takes two rows at each size, the first holding four spaces and 68, 76, and 90 `a` from the joint plus 4 and the second the mark on the joint plus 2, the hang of 4, and the rest, and a line of 91 cells takes two rows at 120 and 160 and one at 200

#### Scenario: A line breaks after a space within its last 16 cells
- **WHEN** a preview line of 60 `x`, a space, and 30 `y` meets a text room of 72 cells, and of 80 cells
- **THEN** it breaks after the space at 72, the 30 `y` on the next row, and at the last text cell at 80, the first row holding 19 `y` and the next 11

#### Scenario: A continuation hangs by the line's indent, at most 24
- **WHEN** a preview line is indented 40 cells and holds 80 `b` at 120 by 36
- **THEN** its second row holds the mark on the joint plus 2, 24 blank cells of hang, and the rest from the joint plus 28

#### Scenario: The mark is faint, plain under NO_COLOR, and > under ascii
- **WHEN** a preview line wraps in the dark and light themes, under `NO_COLOR`, and under `option.icons ascii`
- **THEN** the mark is the faint tone on the float layer, the plain `↪` in the float's own group, and `>`

#### Scenario: The grep preview keeps its bar on the first row
- **WHEN** the grep picker previews a hit line of 120 cells at 120 by 36
- **THEN** the bar stands on the joint plus 2 on the line's first row, its rest on a row that starts with the mark, and no row of it ends in `…`


### Requirement: Ctrl-D and Ctrl-U move the highlight half a page
In the finder's prompt, in the file, grep, buffer, and recent pickers, `<C-d>` SHALL move the highlight down and `<C-u>` up by floor(list rows / 2) matches, at least one, stopping at the first and the last match and changing nothing at either end. The list SHALL keep its own top, which moves by the same amount, clamped to 0 and to matches less the list rows, so the highlight keeps its screen row as Vim's `<C-d>` does; `<C-n>`, `<C-p>`, `<Down>`, and `<Up>` SHALL scroll the list only when the highlight leaves its rows, and a change of the query SHALL put the top back to 0. Each key that moves the highlight SHALL refresh the preview once, reading the newly highlighted file once and none of the files it skipped, a grep preview recentring on its hit's line; a key that changes nothing SHALL read nothing.

#### Scenario: A page is half the list rows
- **WHEN** the finder lists 100 files and the user presses `<C-d>` at 80 by 24, 120 by 36, 160 by 48, and 200 by 50
- **THEN** the highlight moves 7, 13, 19, and 20 matches and stays on the list's first row, and `<C-u>` moves it back

#### Scenario: The highlight keeps its screen row and stops at the ends
- **WHEN** the finder lists 100 files at 120 by 36 and the user presses `<C-d>` nine times and `<C-u>` nine times
- **THEN** the highlight stands on matches 13, 26, 39, 52, 65 (row 4), 78 (row 9), 91 (row 22), 99 (row 30), and 99 again with no read, then on 86, 73, 60, 47, 34 (row 30), 21 (row 25), 8 (row 12), 0 (row 4), and 0 again with no read

#### Scenario: The arrows scroll only when the highlight leaves the rows
- **WHEN** the highlight is on match 34 on row 30 with the list's top at 8 and the user presses `<Up>`
- **THEN** the highlight moves to match 33 on row 29 and the top stays at 8

#### Scenario: The preview reads the highlighted file once for each key
- **WHEN** the user presses `<C-d>` on 100 files
- **THEN** the one file read is the file the highlight lands on, none of the 12 it skipped

#### Scenario: Grep pages its hits and the preview recentres
- **WHEN** the grep picker lists 60 hits at 120 by 36 and the user presses `<C-d>`
- **THEN** the highlight moves 13 hits and stays on row 4, the preview's bar standing on the new hit's line

#### Scenario: The buffer and recent pickers page
- **WHEN** the buffer picker or the recent picker lists 40 files at 120 by 36 and the user presses `<C-d>` three times
- **THEN** the highlight moves 13 matches, then 13 more, then stops on the last match on row 30

### Requirement: The paging keys are the finder's prompt's alone and show in the border
`<C-d>` and `<C-u>` SHALL be bound to the finder's actions `plugin.finder.page_down` and `plugin.finder.page_up` only while a picker's prompt is open, as two entries of the keys the picker's prompt takes, so `:` and the palette keep `<C-u>` as `cmdline.delete_line` before the finder opens and after it closes; in the finder `<C-w>` deletes the query a word at a time and `<BS>` a character. The picker SHALL show `^d ^u page` in a border, dim as the list's keys: with a preview in the preview's bottom border from the joint plus 2, the list's keys staying on columns 3 to 37 and the tee on the joint; with no preview after the list's keys, 2 cells apart, from 64 columns, where the whole line (47 cells from column 3) fits; on a narrower screen the page keys SHALL drop first and the list's keys stay as they are. A resize SHALL move the keys between the two borders, and every picker (files, grep, buffers, recent) SHALL show them.

#### Scenario: The command line keeps Ctrl-U as delete line
- **WHEN** the user types `:abc<C-u>` with the finder never opened, and again after it opened and closed
- **THEN** the command line is empty each time

#### Scenario: The page keys sit in the preview's bottom border
- **WHEN** the finder opens at 120 by 36, 160 by 48, and 200 by 50 over a project whose widest path is 92 cells
- **THEN** the bottom border reads the list's keys on columns 3 to 37, `┴` on the joint 40, 72, and 98, and `^d ^u page` from the joint plus 2, dim

#### Scenario: The page keys follow the list's keys with no preview
- **WHEN** the finder opens at 80 by 24, and at 64 by 24
- **THEN** the bottom border reads `⏎ open  ^s split  ^v vsplit  ^t tab  ^d ^u page` on columns 3 to 49

#### Scenario: Narrow screens drop the page keys first
- **WHEN** the finder opens at 63 by 24
- **THEN** the bottom border holds the list's keys alone

#### Scenario: Every picker shows the page keys, and a resize moves them
- **WHEN** the grep, buffer, or recent picker opens at 120 by 36, or the finder resizes from 120 by 36 to 80 by 24 and back
- **THEN** the page keys stand in the preview's border at 120 and in the list's border at 80

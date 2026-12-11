## RENAMED Requirements

- FROM: `### Requirement: The finder and the grep picker stand on row 2, centred`
- TO: `### Requirement: The finder and the grep picker stand on row 2, as wide as the screen`

## REMOVED Requirements

### Requirement: The finder and grep list take a third of the frame
**Reason**: The user decided on 2026-12-09 that the finder's list is as wide as the widest path of its listing, so a third of the frame, capped at 140 columns, no longer sizes it.
**Migration**: The requirement "The finder and grep list are as wide as the widest path" replaces it.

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

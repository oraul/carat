## MODIFIED Requirements

### Requirement: A float keeps a margin from the screen's edges
An editor-anchored float's box SHALL keep one cell from each side of the screen above the message row, so it never covers the first or the last column, the top row, or the row above the message row. A cursor-anchored float SHALL follow its anchor cell to the screen's edge, so a popup's labels stay under the word, except that its right border, when it has one, SHALL keep one cell from the last column: its box moves left to end at the column before the last. A cursor popup with a border (hover, blame, peek) SHALL stand two cells left of the cursor, so its first text column is the cursor's. The box SHALL be cut to keep its margin, and only when the screen cannot hold a one-cell text area with its frame and margin on an axis SHALL the box use the margin cells of that axis.

#### Scenario: A float keeps its margin at the corner
- **WHEN** a bordered float of 1 row by 4 columns is placed at row 10, column 38 of the editor in a 40-column area of 11 rows
- **THEN** its box moves up and left to rows 7 to 9 and columns 31 to 38, one cell inside the area's last row and column

#### Scenario: A cursor float follows its anchor to the edge
- **WHEN** the same float is placed one row below a cursor cell at row 9, column 38
- **THEN** its box spans rows 8 to 10 and columns 31 to 38, its right border one cell inside the area's last column

#### Scenario: A cursor popup's first text column is the cursor's
- **WHEN** a hover or blame float is placed below a cursor cell, at 80, 120, or 160 columns
- **THEN** its box starts two cells left of the cursor column and its first text column is the cursor column

#### Scenario: A screen too small for the margin
- **WHEN** a bordered float of 3 rows by 3 columns is placed in an area of 1 row by 2 columns
- **THEN** its box starts at the area's top-left cell with a one-cell text area

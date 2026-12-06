## MODIFIED Requirements

### Requirement: The current line is highlighted in the current window
When the cursorline option is on, the row of the current window that shows the cursor's line SHALL be drawn over the `CursorLine` background from the window's left edge, the sign column, number, and gap included, to the window's right edge, each cell keeping its foreground and attributes and a group with its own background (the selection) keeping it, and its number SHALL be drawn in `CursorLineNr`. Other windows SHALL show no cursor line, and no window SHALL show one while a visual selection (charwise, linewise, or blockwise) exists, so no row takes the `CursorLine` background, the cursor's number is drawn in `LineNr`, and at 16 colors no cursor-line underline is drawn; the next frame after the selection ends draws it again.

#### Scenario: The cursor line of the current window
- **WHEN** a buffer of three lines is shown with cursorline on and the cursor on line 2
- **THEN** every cell of the second window row from column 0, the number and the blanks after the text included, has the cursor-line background, and the other rows have none

#### Scenario: Only the current window
- **WHEN** two windows show the buffer with cursorline on and the cursor on line 1 of each
- **THEN** only the current window's first row has the cursor-line background

#### Scenario: The highlight follows the cursor
- **WHEN** "j" is pressed with cursorline on and the cursor on line 1
- **THEN** the second row has the cursor-line background and the first row is drawn as without it

#### Scenario: The number on the cursor line
- **WHEN** a buffer is shown with number and cursorline on
- **THEN** the cursor line's number is drawn in `CursorLineNr` over the cursor-line background and the other numbers in `LineNr`

#### Scenario: The gutter on the cursor line
- **WHEN** a buffer is shown with number and cursorline on and the cursor on line 2
- **THEN** the cells of the second row from column 0 to the end of the gutter have the cursor-line background

#### Scenario: Every fifth relative number
- **WHEN** a buffer is shown with relativenumber on
- **THEN** the numbers 5, 10, and the like away from the cursor are drawn in `LineNrFifth`, the other relative numbers in `LineNr`, and with relativenumber off every number but the cursor line's is in `LineNr`

#### Scenario: No cursor line in a visual selection
- **WHEN** a charwise, a linewise, or a blockwise selection is made with cursorline on
- **THEN** no cell of any row takes the cursor-line layer, the cursor line's number is in `LineNr`, and the frame after the mode ends draws the cursor line and its number as before

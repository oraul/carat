## ADDED Requirements

### Requirement: Every frame is bracketed in synchronized output, never queried
Each frame SHALL be written in one write that begins with the synchronized-output begin sequence (CSI ? 2026 h) and ends with its end sequence (CSI ? 2026 l), the cursor hide right after the first and the cursor show right before the last, for a full frame, an incremental frame, and the same frame presented again unchanged. The editor SHALL NOT send a mode query (DECRQM, CSI ? 2026 $ p, or any other) to the terminal, and no option SHALL turn the brackets off.

#### Scenario: A full frame
- **WHEN** the first frame is presented
- **THEN** the one write starts with the begin sequence and the cursor hide, and ends with the cursor show and the end sequence

#### Scenario: An incremental frame
- **WHEN** a later frame differs in one row
- **THEN** the one write starts and ends with the same brackets

#### Scenario: The same frame again
- **WHEN** a frame is presented twice
- **THEN** the second write is the cursor hide, the cursor position, the cursor show, inside the two brackets

#### Scenario: No query
- **WHEN** the editor enters the screen and presents frames
- **THEN** no output holds a mode query

### Requirement: Command-line text starts on column 1
The text of the message row SHALL start on column 1 at every size: the command line's prompt and its typed text, a message, an error's glyph, and a message's own info glyph, column 0 being left to fills, and the cursor of the command line SHALL stand after the typed text counted from column 1.

#### Scenario: The command line and the search prompt
- **WHEN** ":set nu" is typed, and "/line" is typed in another run
- **THEN** the message row reads " :set nu" and " /line" with the cursor at column 8 and 6

#### Scenario: A message and an error
- **WHEN** a search echoes "/line 2", an unknown command shows its error, and a message begins with an info glyph
- **THEN** each reads from column 1, the error's glyph in `DiagnosticError` at column 1, and column 0 stays blank

### Requirement: Every query shows the bar cursor
Every prompt that waits for typed text or an answer SHALL show the bar cursor: the colon prompt, a search, a backward search, the range prompt a visual mode opens, a plugin's prompt, the palette's and the finder's query, and the hit-enter question after a listing, whose cursor SHALL stand after its text.

#### Scenario: The prompts
- **WHEN** ":", "/", "?", "v:" are typed in separate runs, and ":registers" is run
- **THEN** the cursor shape is the bar in each, the hit-enter question's included

### Requirement: The message row holds the command line or a message
The message row SHALL show, in priority order: the command line after ":" in command-line mode, or after a plugin's prompt while one is open; the hit-enter line while a several-line message waits; the pending message set by the last action; else blank. The visual modes and insert mode show no indicator, the status bar's pill saying the mode, and the pending keys, a count or a register among them, end on the last text column, cols - 2, the last column staying free. A message SHALL stay until the next key is handled. The cursor SHALL be placed after the command line text.

#### Scenario: Message replaces nothing
- **WHEN** ":q" is run on a modified buffer
- **THEN** the message row reads "✖ E37: No write since last change (add ! to override)" from column 1, the icon and the space after it in `DiagnosticError`, the code in `ErrorMsg`, and the rest in `Normal`

#### Scenario: An error without a code
- **WHEN** an error message "no such name" is shown
- **THEN** the message row reads "✖ no such name" from column 1, the icon in `DiagnosticError` and the text in `Normal`

#### Scenario: The error icon follows option.icons
- **WHEN** an error message is shown with `option.icons ascii`
- **THEN** the message row starts with "X " from column 1

#### Scenario: An information message is dim
- **WHEN** a message that is not an error is shown
- **THEN** the message row reads the message in `MsgDim`

#### Scenario: The command line's prompt is dim
- **WHEN** ":wq" is typed in command-line mode, or a plugin prompts "Rename to: " with the initial value "a.rb"
- **THEN** the prompt is drawn in `MsgDim` and the typed text in `Normal`

#### Scenario: Pending keys are dim
- **WHEN** the quote key, "a", "2", "d" are pressed
- **THEN** the message row ends with them in `MsgDim`, the last of them on column cols - 2 and the last column blank

#### Scenario: The hit-enter line is a question
- **WHEN** a message of several lines is shown
- **THEN** the hit-enter line in the message row is drawn in `Question`

#### Scenario: The hit-enter line starts on the chrome edge
- **WHEN** a message of several lines is shown
- **THEN** the lines of the listing above it and the hit-enter line start on col 1, col 0 staying blank, and the bar cursor stands right after the last letter of the question

#### Scenario: Message clears on the next key
- **WHEN** a message is showing and "l" is pressed
- **THEN** the message row is blank

#### Scenario: Prompt in place of the colon
- **WHEN** a plugin prompts "Rename to: " with the initial value "a.rb"
- **THEN** the message row reads " Rename to: a.rb" and the cursor is in column 16 of it

#### Scenario: A visual mode echoes nothing
- **WHEN** "v", "V", or "<C-v>" is pressed in normal mode
- **THEN** the message row is blank, and after "v2" it holds "2" alone at the right edge

#### Scenario: NO_COLOR keeps the groups
- **WHEN** the frame presenter is plain, as `NO_COLOR` asks, and an error message is shown
- **THEN** the cells carry the same groups as without it

### Requirement: Splits meet with a joint and the lower winbar is the edge
Where a window's rule meets a separator column the cell SHALL be the joint of the lines that meet (a right tee, a left tee, an up tee, a down tee, or a cross; `+` under ascii), never the column's plain line. A window with another above it in its column and a winbar SHALL put the winbar on the separator row above it, so no rule row is drawn above the lower winbar and the window gains a code row. The cell to the right of a winbar SHALL keep the separator's glyph on the winbar's background, so the strip is one surface across a split.

#### Scenario: A horizontal split draws no rule above the lower winbar
- **WHEN** a window is split horizontally with winbars shown in a 36-row, 120-column frame
- **THEN** the windows are rows 1 to 16 and 18 to 33, row 17 is the lower window's winbar, and no row is a rule of `─`

#### Scenario: A rule meeting the separator is a tee
- **WHEN** the left window of a vertical split is split horizontally with no winbars in a 36-row, 120-column frame
- **THEN** row 17 reads `─` at column 59 and `┤` at column 60; with the right window split instead, row 17 reads `├` at column 60

#### Scenario: The split cell on a winbar row is on the winbar's background
- **WHEN** a window is split vertically with winbars shown
- **THEN** row 0 holds `│` at the separator column in `WinSeparator` of the sidebar layer, and row 1 holds it in `WinSeparator`

#### Scenario: NO_COLOR and 16 colours keep the joint
- **WHEN** the frame presenter is plain, or has 16 colours, with the left window of a vertical split split horizontally
- **THEN** the joint cell still reads `┤`

### Requirement: A cut diagnostic message ends at cols - 2
The diagnostic message after the code of the cursor line SHALL end at the last text column, cols - 2, the last screen column staying free: a window that reaches the last column limits the message to cols - 1, so a message that does not fit is cut with a dim `…` at cols - 2 (78 at 80 columns, 118 at 120, 158 at 160), with or without a sidebar. Spaces before the cut SHALL be trimmed, so the `…` follows the last non-space character and never a space.

#### Scenario: A long message is cut at cols - 2
- **WHEN** a diagnostic message too long for the window is shown on the cursor line at 80, 120, and 160 columns
- **THEN** the `…` stands in column 78, 118, and 158 in `MsgDim` and the last column is blank

#### Scenario: A message that fits stays whole
- **WHEN** a message fills the cells up to column 78 exactly at 80 columns
- **THEN** it is drawn whole, and one cell more is cut with `…` at column 78

#### Scenario: Spaces before the cut are trimmed
- **WHEN** the cut falls right after a space
- **THEN** the `…` follows the last letter, with no space before it

## MODIFIED Requirements

### Requirement: Alternate screen on enter and leave
When the editor starts it SHALL switch the terminal to the alternate screen and clear it; when it ends it SHALL reset the colors, restore the terminal's own cursor shape, show the cursor, restore the main screen, and end synchronized output, in that order, so the shell's content and cursor are as they were and a frame cut off by the exit never leaves the terminal holding updates.

#### Scenario: Enter and leave sequences
- **WHEN** the editor enters and then leaves the screen
- **THEN** the terminal output begins with the alternate-screen enable sequence and ends with the reset of the cursor shape to the terminal's default, the cursor shown, the alternate-screen disable sequence, and the synchronized-output end sequence

### Requirement: Frame layout for one window
A frame of R rows and C columns showing one tab page with one window and no buffer tabs row SHALL use rows 0 to R-3 for the window, row R-2 for the status bar, and row R-1 for the command line or message. Every window row SHALL start with a gutter of the sign column, one cell, then, when the number option is on, right-aligned numbers of width max(3, digits of the line count) followed by two spaces, so the code starts at column 6 under 1000 lines; with the number option off the gutter is the sign column alone. Rows past the end of the buffer SHALL show "~" in column 0.

#### Scenario: Three lines in a six-row frame
- **WHEN** the lines ["one", "two", "three"] are rendered in 6 rows and 14 columns with number on
- **THEN** rows 0 to 2 read "   1  one", "   2  two", "   3  three", row 3 reads "~", row 4 is the status bar, and row 5 is the message row

#### Scenario: Number off
- **WHEN** the same lines are rendered with number off
- **THEN** row 0 reads "one" starting at column 1, after the blank sign column

#### Scenario: Wide gutter
- **WHEN** a buffer with 1000 lines is rendered with number on
- **THEN** the gutter is seven columns wide and row 0 reads "    1  " followed by the text

### Requirement: Signs take a column before the line numbers
An editing window SHALL always be drawn with a sign column one cell wide at its left, before the line numbers, holding each sign's glyph on its row and a blank in `SignColumn` elsewhere, so the line numbers and the text start after it and the first sign that arrives shifts nothing; a plugin's scratch buffer SHALL have a sign column only while it has signs. The numbers SHALL end two cells before the code, so the code starts at the window's x + 6 at 80, 120, and 160 columns, in a split window as in a single one.

#### Scenario: One sign
- **WHEN** the "error" sign of the ascii set is placed on row 1 of a three-line buffer with line numbers on
- **THEN** row 1 of the frame starts with "X  2  " and row 0 starts with "   1  ", the code at the same column as before the sign

#### Scenario: No signs
- **WHEN** the buffer has no signs
- **THEN** row 0 starts with "   1  " and the code starts at column 6

#### Scenario: A split window
- **WHEN** a window is split side by side at 80, 120, or 160 columns
- **THEN** the code of each window starts 6 cells right of its left edge

#### Scenario: The sign column is one cell
- **WHEN** a sign is placed on row 1 of a three-line buffer with line numbers off
- **THEN** row 1 of the frame reads the glyph then the text at once, row 0 a blank cell in `SignColumn` then the text, and the cursor on row 0 is at column 1

### Requirement: Relative line numbers
When the relativenumber option is on, every row other than the cursor row SHALL show its distance from the cursor row; the cursor row SHALL show its absolute number when number is on and 0 otherwise.

#### Scenario: Relative numbers around the cursor
- **WHEN** three lines are rendered with number and relativenumber on and the cursor on row 1
- **THEN** the gutters read "   1  ", "   2  ", "   1  " for rows 0, 1, and 2 respectively, with row 1 showing the absolute number 2

### Requirement: Frame layout for several windows
The frame SHALL show every window in its own rectangle: stacked windows are divided by a separator row across the upper window's width, side-by-side windows by one separator column down to the status bar, every separator in `WinSeparator` but a sidebar's edge. The separators SHALL be the horizontal and vertical lines of the border style of `option.winborder` (`─` and `│` for `rounded` and `single`, `═` and `║` for `double`), the single lines `─` and `│` for `none` and `solid`, which draw no line, and `-` and `|` with `option.icons ascii`. Each window SHALL have its own gutter and text area, rows past its buffer's end SHALL show "~" (blank in a sidebar), and the message row SHALL stay the last row.

#### Scenario: Two stacked windows
- **WHEN** the lines ["one", "two", "three"] are shown in a window split horizontally in a 9-row, 14-column frame
- **THEN** rows 0 to 2 read "   1  one", "   2  two", "   3  three", row 3 is a separator row of "─" in `WinSeparator`, rows 4 to 6 read the same three lines, row 7 is the status bar, and row 8 is the message row

#### Scenario: Two windows side by side
- **WHEN** the lines ["one", "two"] are shown in a window split vertically in a 6-row, 21-column frame
- **THEN** row 0 reads "   1  one │   1  one", with the separator at column 10 in `WinSeparator`, row 4 is the status bar across all 21 columns, and row 5 is the message row

#### Scenario: ASCII separators
- **WHEN** `option.icons` is "ascii" and a window is split vertically and then horizontally
- **THEN** the separator column reads "|" and the separator row reads "-" across its width, both in `WinSeparator`

#### Scenario: Separators follow the border style
- **WHEN** `option.winborder` is `double` and a window is split vertically and then horizontally
- **THEN** the separator column reads "║" and the separator row reads "═", both in `WinSeparator`

#### Scenario: A style with no line keeps the single lines
- **WHEN** `option.winborder` is `none` or `solid` and a window is split vertically and then horizontally
- **THEN** the separator column reads "│" and the separator row reads "─", both in `WinSeparator`

### Requirement: The cursor is placed in the current window
The frame cursor SHALL be placed inside the current window's rectangle, after its gutter, by display width, and each window SHALL scroll on its own to keep its cursor visible with scrolloff.

#### Scenario: Cursor in the bottom window
- **WHEN** a window is split horizontally in a 9-row frame and the bottom window is current with its cursor at (1, 0) and the number column shown
- **THEN** the frame cursor is at row 5, column 6

## REMOVED Requirements

### Requirement: The visual mode indicators are in ModeMsg
**Reason**: the visual modes no longer echo `-- VISUAL --`, `-- VISUAL LINE --`, or `-- VISUAL BLOCK --` on the command line, since the status bar's pill already names the mode.
**Migration**: read the mode in the pill; the pending keys stay in `MsgDim` at the right of the message row.

### Requirement: The message row holds the command line, a message, or the mode indicator
**Reason**: the visual modes no longer show an indicator, so the row holds the command line or a message alone, as the requirement that replaces it says.
**Migration**: read "The message row holds the command line or a message".

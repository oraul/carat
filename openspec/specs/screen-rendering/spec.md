# screen-rendering Specification

## Purpose
Screen rendering turns the editor state into a frame of cells for one window and writes only what changed to the terminal. It fixes the layout of line numbers, text, status line, and message row, how the window scrolls to keep the cursor visible, and the terminal modes used while the editor runs.

## Requirements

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

### Requirement: Relative line numbers
When the relativenumber option is on, every row other than the cursor row SHALL show its distance from the cursor row; the cursor row SHALL show its absolute number when number is on and 0 otherwise.

#### Scenario: Relative numbers around the cursor
- **WHEN** three lines are rendered with number and relativenumber on and the cursor on row 1
- **THEN** the gutters read "   1  ", "   2  ", "   1  " for rows 0, 1, and 2 respectively, with row 1 showing the absolute number 2

### Requirement: The window scrolls to keep the cursor visible with scrolloff
The window SHALL scroll so the cursor row is on screen with at least scrolloff rows above and below it where the buffer allows, and SHALL scroll horizontally so the cursor column is visible when a line is wider than the text area.

#### Scenario: Moving down past the window
- **WHEN** a 20-line buffer is rendered in 8 rows with scrolloff 2 and the cursor moves to row 10
- **THEN** the first window row shows line 8 and the cursor is on the third window row from the bottom, with two rows below it

#### Scenario: Long line scrolls horizontally
- **WHEN** a line of 40 characters is rendered in 12 columns with number off and the cursor at column 30
- **THEN** the cursor is shown inside the frame and the row begins with a character from the line, not column 0

### Requirement: Tabs and wide characters take their display width
A tab character SHALL be displayed as spaces up to the next multiple of tabstop, and a wide character SHALL occupy two cells. The frame cursor SHALL be placed by display width.

#### Scenario: Tab expansion
- **WHEN** the line "a\tb" is rendered with tabstop 4 and number off
- **THEN** the row reads "a   b"

#### Scenario: Wide character
- **WHEN** the line "日x" is rendered with number off and the cursor is on "x"
- **THEN** the frame cursor column is 2

### Requirement: Cursor shape follows the mode
The frame SHALL carry a bar cursor shape in insert mode and on the command line, which every query prompt shares, an underline shape in replace mode, and a block shape in every other mode (normal, the visual modes, and operator-pending), and the terminal SHALL be told the shape when it changes: a steady bar, a steady underline, or a steady block.

#### Scenario: Shape in insert mode
- **WHEN** "i" is pressed
- **THEN** the next frame has the bar cursor shape

#### Scenario: Shape per mode
- **WHEN** a frame is drawn in normal, insert, replace, visual, operator-pending, and command-line mode
- **THEN** its cursor shape is a block, a bar, an underline, a block, a block, and a bar

#### Scenario: Underline sent to the terminal
- **WHEN** a frame with the underline shape follows one with the block shape
- **THEN** the write sets the steady underline cursor, and a later frame with the same shape does not set it again

### Requirement: Only changed cells are written to the terminal
Each frame SHALL be written to the terminal in one write. The first frame and any frame after a size change SHALL be written in full; later frames SHALL write only the runs of cells that changed, each preceded by a cursor position, plus the cursor position and shape. Cells that did not change SHALL not be written, except unchanged cells shorter than a cursor position between two changed runs of one row, which may be written to join them.

#### Scenario: Identical frame writes nothing but the cursor
- **WHEN** a frame is presented twice
- **THEN** the second write contains no cell text

#### Scenario: One changed row
- **WHEN** the next frame differs in row 2 only
- **THEN** the write contains row 2's changed text and no other row's text

#### Scenario: Only the changed part of a row
- **WHEN** a row reads "hello world" and the next frame shows "hello there" on it
- **THEN** the write contains "there", positioned at the column of "t", and does not contain "hello"

#### Scenario: Moving the cursor writes only the ruler
- **WHEN** "l" is pressed in a buffer of 200-column lines shown in a 200-column terminal
- **THEN** the write contains the changed cursor column of the status bar and no text of the buffer

#### Scenario: A wide character is rewritten whole
- **WHEN** a row shows "中b" and the next frame shows "ab" in its place
- **THEN** the write starts at column 0 and contains "ab"

### Requirement: Alternate screen on enter and leave
When the editor starts it SHALL switch the terminal to the alternate screen and clear it; when it ends it SHALL reset the colors, restore the terminal's own cursor shape, show the cursor, restore the main screen, and end synchronized output, in that order, so the shell's content and cursor are as they were and a frame cut off by the exit never leaves the terminal holding updates.

#### Scenario: Enter and leave sequences
- **WHEN** the editor enters and then leaves the screen
- **THEN** the terminal output begins with the alternate-screen enable sequence and ends with the reset of the cursor shape to the terminal's default, the cursor shown, the alternate-screen disable sequence, and the synchronized-output end sequence

### Requirement: Resizing re-lays out the frame
When the terminal size changes between keys the next frame SHALL use the new size, every window of the tab page keeping its place in the layout.

#### Scenario: Terminal shrinks
- **WHEN** the terminal reports 24 rows and then 10 rows
- **THEN** the next frame has 10 rows and the status bar is on row 8

#### Scenario: Split windows after a resize
- **WHEN** a window is split vertically in an 80-column terminal and the terminal becomes 40 columns wide
- **THEN** the next frame still shows two windows side by side with one separator between them

### Requirement: Unprintable code points are shown as escape markers
A code point below 32 in a buffer line SHALL be displayed as a caret and the letter 64 above it, two cells wide. U+007F and the code points U+0080 to U+009F SHALL be displayed as "<" followed by two lowercase hexadecimal digits and ">", four cells wide. Both markers SHALL use the highlight of ordinary text, and the frame cursor on such a code point SHALL be placed on the first cell of its marker.

#### Scenario: Caret notation for a C0 control
- **WHEN** the line "a\x01b" is rendered with number off
- **THEN** the row reads "a^Ab"

#### Scenario: Delete and C1 controls as hexadecimal markers
- **WHEN** the lines "a\u007Fb", "a\u0080b", "a\u009Bb", and "a\u009Db" are each rendered with number off
- **THEN** the rows read "a<7f>b", "a<80>b", "a<9b>b", and "a<9d>b", and the cell after each marker is at column 5

#### Scenario: Cursor over and after a marker
- **WHEN** the line "a\u009Bb" is rendered with number off and the cursor on the second code point, and then on the third
- **THEN** the frame cursor column is 1, and then 5

### Requirement: No control code point reaches a frame cell or the terminal
No cell of a frame SHALL hold a code point below 32, U+007F, or U+0080 to U+009F. Text written to the frame that contains such a code point SHALL store U+FFFD in its cell instead. The bytes written to the terminal for a frame SHALL contain no C0 or C1 code point other than the escape sequences the screen presenter writes itself.

#### Scenario: A rendered line leaves no control code point in the frame
- **WHEN** a line containing U+007F, U+0080, U+009B, and U+009D is rendered
- **THEN** every cell of the frame holds a code point that is 32 or above, not U+007F, and outside U+0080 to U+009F

#### Scenario: Text written to the frame directly
- **WHEN** the text "a\u009Bb" is written to a frame row
- **THEN** the row's cells hold "a", U+FFFD, and "b"

#### Scenario: Terminal bytes for a frame with markers
- **WHEN** a frame drawn from a line containing U+009B and U+009D is presented
- **THEN** the bytes written contain the markers "<9b>" and "<9d>" and, outside the presenter's own escape sequences, no byte sequence encoding a code point from U+0080 to U+009F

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

### Requirement: The selection is drawn with the Visual highlight
In a visual mode the current window SHALL draw every selected character with the Visual highlight group, and the cell after a line's last character when its line break is selected; the cell under the cursor SHALL keep its own highlight so the cursor shows on top. Other windows, including those showing the same buffer, SHALL draw no selection.

#### Scenario: Charwise selection
- **WHEN** "vl" is pressed at (0, 0) of "abc"
- **THEN** the cell of "a" uses the Visual highlight, the cell of "b" under the cursor does not, and the cell of "c" does not

#### Scenario: Linewise selection includes the line end
- **WHEN** "V" is pressed at (0, 0) of "ab"
- **THEN** the cells of "b" and of the line end after it use the Visual highlight

#### Scenario: Two windows on one buffer
- **WHEN** ":split" then "Vj" are pressed
- **THEN** only the current window draws the Visual highlight

### Requirement: A block is drawn on display columns
A blockwise selection SHALL be drawn over the same display columns on every row of the block, from the leftmost to the rightmost cell of the anchor's and the cursor's characters, so a tab or a wide character on its edge is covered cell by cell; after "$" it SHALL reach every row's end.

#### Scenario: Block over a tab
- **WHEN** "<C-v>ljj" is pressed at (0, 1) of ["abcd", "a\tb", "abcd"] with tabstop 4
- **THEN** display columns 1 and 2 of the tab's row use the Visual highlight and its column 3 does not

#### Scenario: Block over a wide character
- **WHEN** "<C-v>j" is pressed at (0, 1) of ["a中b", "abcd"]
- **THEN** the block covers display columns 1 and 2 on both rows

### Requirement: A vertical scroll is sent as a scroll region
When a window that spans the full width of the terminal scrolls vertically by fewer rows than its height between two presented frames, the write SHALL set a scroll region over the window's text rows, scroll it up or down by that many rows, reset the scroll region, and then write only the rows that came into view and the cells that otherwise changed. A window narrower than the terminal SHALL be redrawn by rows instead.

#### Scenario: Scrolling down one line
- **WHEN** the cursor is on the last text row of a full-width window with scrolloff 0 over a longer buffer and "j" is pressed
- **THEN** the write sets the scroll region to the window's text rows, scrolls it up by one row, resets the region, writes the line that came into view at the bottom, and writes fewer than 500 bytes on a 200-column terminal

#### Scenario: Scrolling up one line
- **WHEN** the cursor is on the first text row of a full-width window scrolled past its first line with scrolloff 0 and "k" is pressed
- **THEN** the write sets the scroll region to the window's text rows, scrolls it down by one row, resets the region, and writes the line that came into view at the top

#### Scenario: A window beside another scrolls by rows
- **WHEN** the window is split vertically and the current window scrolls down one line
- **THEN** the write contains no scroll region and rewrites the changed rows of that window

#### Scenario: The first frame after a resize
- **WHEN** the terminal is resized and the window scrolls in the same frame
- **THEN** the frame is written in full without a scroll region

### Requirement: A message of several lines takes the bottom rows
A message of several lines SHALL be drawn over the rows above the message row, its last lines when it is taller than the screen, with "Press ENTER or type command to continue" in the message row and the cursor after it. Enter or Space SHALL dismiss it; any other key SHALL dismiss it and be handled as usual.

#### Scenario: The registers listing
- **WHEN** ":registers" is run after "yy" on ["one"] in a 10-row screen
- **THEN** rows 5 to 8 show the four lines of the listing, row 9 reads "Press ENTER or type command to continue", and the windows are drawn above them

#### Scenario: Enter dismisses
- **WHEN** the listing shows and Enter is pressed
- **THEN** the windows are drawn again, the message row is blank, and the cursor has not moved

#### Scenario: Another key is handled
- **WHEN** the listing shows and "x" is pressed
- **THEN** the listing is gone and the character under the cursor is deleted

### Requirement: A byte outside a well-formed UTF-8 sequence is one replacement cell
Text SHALL be decoded as UTF-8 per RFC 3629, and every byte outside a well-formed sequence (an overlong form, a surrogate, a sequence above U+10FFFF, a truncated sequence, or a lone continuation byte) SHALL be one character of its own, displayed as one U+FFFD cell. No code point above U+10FFFF or from U+D800 to U+DFFF SHALL reach the terminal.

#### Scenario: Hostile sequences decode to replacement characters
- **WHEN** the bytes C0 AF, E0 80 80, ED A0 80, F0 80 80 80, F4 90 80 80, F5 80, E4 B8, and 80 are each decoded
- **THEN** each byte is one character of U+FFFD, one cell wide

#### Scenario: Well-formed sequences at the edges
- **WHEN** the bytes C2 80, E0 A0 80, ED 9F BF, EE 80 80, F0 90 80 80, and F4 8F BF BF are each decoded
- **THEN** each is one character, U+0080, U+0800, U+D7FF, U+E000, U+10000, and U+10FFFF

#### Scenario: A cell beyond Unicode is written as the replacement character
- **WHEN** a frame cell holds the code 0x110000 or 0xD800 and the frame is presented
- **THEN** the bytes written hold U+FFFD for that cell and the presenter raises nothing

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

### Requirement: The cursorline option
The cursorline option SHALL be read from `option.cursorline` lines of the configuration, taking true or false, and set by `:set cursorline` and `:set cul` with Vim's boolean forms `no`, `inv`, a trailing `!`, and a trailing `?`.

#### Scenario: Off
- **WHEN** ":set nocul" is entered
- **THEN** no row has the cursor-line background and ":set cul?" shows "nocursorline"

#### Scenario: A configuration value of the wrong kind
- **WHEN** the project file's first line is "option.cursorline yes"
- **THEN** ".caratrc:1: option.cursorline takes true or false" is reported and the option keeps its value

### Requirement: An ASCII frame under the ascii icon set
With `option.icons ascii` and buffer text that is ASCII, every cell of the frame SHALL hold an ASCII character: the tabs, the window separators, the status bar with its icons and progress bar, and the message row.

#### Scenario: No byte above 127 in an ascii frame
- **WHEN** `option.icons` is "ascii", two files are listed as tabs, the window is split vertically and horizontally, the buffer is modified, and work reports 40 percent
- **THEN** no cell of the frame holds a code point above 127

### Requirement: The bracket matching the cursor's is highlighted
When the cursor of the current window is on one of `(` `)` `[` `]` `{` `}` in normal, operator-pending, or a visual mode, that bracket and its partner SHALL be drawn in `MatchParen`, the partner searched only in the rows the window shows, nested brackets of the kind counted. Nothing SHALL be drawn for a bracket without a partner in view, in insert mode, in other windows, or in a window holding a closed fold, and the Visual selection SHALL win over the pair.

#### Scenario: Both brackets of a pair are drawn
- **WHEN** the cursor is on the opening or the closing bracket of a pair of parentheses, square brackets, or braces, on one row or across rows, nested or not
- **THEN** both brackets are drawn in `MatchParen` and no other cell is

#### Scenario: An unmatched or off-screen pair is not drawn
- **WHEN** the cursor is on a bracket with no partner, or whose partner is not in a row the window shows
- **THEN** no cell is drawn in `MatchParen`

#### Scenario: Only the grammar's modes draw it
- **WHEN** the cursor is on a bracket in insert mode
- **THEN** no cell is drawn in `MatchParen`

#### Scenario: The row repaints when the cursor moves
- **WHEN** the cursor moves onto a bracket, and then off it
- **THEN** its row is drawn again each time, with the bracket in `MatchParen` and then without

#### Scenario: A window with a closed fold draws no pair
- **WHEN** the cursor is on a bracket with its partner in view, in a window that holds a closed fold on another row
- **THEN** no cell is drawn in `MatchParen`

### Requirement: A sidebar meets the editor by its background
A sidebar window SHALL be drawn on the sidebar layer of groups, its rows past its buffer's end blank rather than `~`, and the column between it and the editor SHALL be a blank cell of that layer with no glyph. Where the terminal shows no background change, under `NO_COLOR` or at 16 colors, the separator glyph SHALL stay as the edge.

#### Scenario: A sidebar beside the editor draws no separator glyph
- **WHEN** a sidebar window 12 columns wide and the editor are shown side by side at 256 colors, and then the editor is split in two
- **THEN** every cell of the sidebar, its blank cell at column 12 included, is in the sidebar layer, no cell before the split is in `WinSeparator`, and after it the only separator glyph is "│" between the two editor windows

#### Scenario: Without a background change the sidebar keeps its edge
- **WHEN** the same frame is drawn under `NO_COLOR`, and again at 16 colors
- **THEN** column 12 holds "│" in `WinSeparator`, and drawn again at 256 colors it holds the blank cell

#### Scenario: Rows past a sidebar's text are blank
- **WHEN** a sidebar window holding one line is shown beside the editor, at 24 bits, 16 colors, and under `NO_COLOR`
- **THEN** its rows below the line are blank cells in the sidebar layer, with no `~`, while the editor's rows past its text keep theirs

### Requirement: Bracketed paste is on while the editor runs
When the editor enters the screen it SHALL turn the terminal's bracketed paste on, and when it leaves the screen it SHALL turn it off before it resets the cursor shape and restores the main screen.

#### Scenario: Bracketed paste sequences
- **WHEN** the editor enters and then leaves the screen
- **THEN** the terminal output holds the bracketed paste enable sequence after the alternate-screen enable, and the disable sequence before the cursor shape reset

### Requirement: Format code points are shown as hexadecimal markers
A code point of a buffer line that reorders or hides text, U+061C, U+200B to U+200F, U+2028 to U+202E, U+2060 to U+206F, and U+FEFF, SHALL be displayed as "<" followed by four lowercase hexadecimal digits and ">", six cells wide, in the highlight of ordinary text, and no frame cell SHALL hold one raw. The frame cursor on such a code point SHALL be placed on the first cell of its marker, and the code point after it SHALL start six cells later.

#### Scenario: Override and zero-width marks as hexadecimal markers
- **WHEN** the lines "a‮b", "a​b", and "a﻿b" are each rendered with number off
- **THEN** the rows read "a<202e>b", "a<200b>b", and "a<feff>b", and no cell of the frame holds a format code point

#### Scenario: Cursor over and after a format marker
- **WHEN** the line "a​b" is rendered with number off and the cursor on the second code point, and then on the third
- **THEN** the frame cursor column is 1, and then 7

### Requirement: A diagnostic is drawn on its line
A line with a diagnostic SHALL show its sign in the sign column. The cursor's line in a window SHALL also show its most severe diagnostic's message in `MsgDim` after the code, two cells past the end of the code, cut with `…` at the window's right edge when it does not fit and left out when fewer than two cells remain or the end of the code is scrolled out of view, and the message row SHALL not show it. Another line with an error or a warning SHALL have its code underlined from the diagnostic's column to the end of the line in `DiagnosticUnderline`, a plain underline in the text's own color, and not under `NO_COLOR`, drawn under the Visual selection, the search matches, and the bracket pair's mark, which keep their groups; another line with an information or a hint SHALL show its sign alone. A closed fold's row SHALL show no diagnostic.

#### Scenario: The cursor line's message follows its code
- **WHEN** the cursor is on the line `x = 1` and the server published an error "expected end found EOF" for it, in a 60-column window
- **THEN** the line reads "X  1 x = 1  expected end found EOF" with the message in `MsgDim`, and the message row is blank (`editor_lsp`)

#### Scenario: A long message is cut
- **WHEN** the same line is shown in a 24-column window
- **THEN** the row reads "X  1 x = 1  expected en…", the cut message in `MsgDim` (`editor_lsp`)

#### Scenario: No room for the message
- **WHEN** the same line is shown in a 13-column window, one cell past the gap
- **THEN** the row reads "X  1 x = 1" with no message (`editor_lsp`)

#### Scenario: Another line shows no message
- **WHEN** an error, a warning, an information, and a hint are published for four lines other than the cursor's
- **THEN** no row shows a message and the message row is blank (`editor_lsp`)

#### Scenario: Another line's error and warning are underlined
- **WHEN** an error at column 4 of `y = 2`, a warning at column 0 of `z = 3`, an information, and a hint are published for other lines
- **THEN** the code of the error line from column 4 and of the warning line from column 0 to the line's end is in `DiagnosticUnderline`, and the information and hint lines' code stays in `Normal` (`editor_lsp`)

#### Scenario: The underline lies under a Visual selection
- **WHEN** a Visual selection covers a line holding an error and the cursor is on another line
- **THEN** the selected cells of the error line stay in `Visual`, from the diagnostic's column to the line's end (`adapters_diagnostic_selection`)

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

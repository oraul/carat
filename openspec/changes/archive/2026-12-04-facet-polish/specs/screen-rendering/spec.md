## REMOVED Requirements

### Requirement: Message row content
**Reason**: The cursor line's diagnostic leaves the message row, and is drawn on its own line (docs/design.md section 7); the requirement is added again below under a new name.

## MODIFIED Requirements

### Requirement: Frame layout for several windows
The frame SHALL show every window in its own rectangle: stacked windows are divided by a separator row across the upper window's width, side-by-side windows by one separator column down to the status bar, every separator in `WinSeparator` but a sidebar's edge. The separators SHALL be the horizontal and vertical lines of the border style of `option.winborder` (`─` and `│` for `rounded` and `single`, `═` and `║` for `double`), the single lines `─` and `│` for `none` and `solid`, which draw no line, and `-` and `|` with `option.icons ascii`. Each window SHALL have its own gutter and text area, rows past its buffer's end SHALL show "~" (blank in a sidebar), and the message row SHALL stay the last row.

#### Scenario: Two stacked windows
- **WHEN** the lines ["one", "two", "three"] are shown in a window split horizontally in a 9-row, 14-column frame
- **THEN** rows 0 to 2 read "  1 one", "  2 two", "  3 three", row 3 is a separator row of "─" in `WinSeparator`, rows 4 to 6 read the same three lines, row 7 is the status bar, and row 8 is the message row

#### Scenario: Two windows side by side
- **WHEN** the lines ["one", "two"] are shown in a window split vertically in a 6-row, 21-column frame
- **THEN** row 0 reads "  1 one   │  1 one", with the separator at column 10 in `WinSeparator`, row 4 is the status bar across all 21 columns, and row 5 is the message row

#### Scenario: ASCII separators
- **WHEN** `option.icons` is "ascii" and a window is split vertically and then horizontally
- **THEN** the separator column reads "|" and the separator row reads "-" across its width, both in `WinSeparator`

#### Scenario: Separators follow the border style
- **WHEN** `option.winborder` is `double` and a window is split vertically and then horizontally
- **THEN** the separator column reads "║" and the separator row reads "═", both in `WinSeparator`

#### Scenario: A style with no line keeps the single lines
- **WHEN** `option.winborder` is `none` or `solid` and a window is split vertically and then horizontally
- **THEN** the separator column reads "│" and the separator row reads "─", both in `WinSeparator`

## ADDED Requirements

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

### Requirement: The message row holds the command line, a message, or the mode indicator
The message row SHALL show, in priority order: the command line after ":" in command-line mode, or after a plugin's prompt while one is open; the hit-enter line while a several-line message waits; the pending message set by the last action; the visual mode indicator; else blank. Insert mode shows no indicator. A message SHALL stay until the next key is handled. The cursor SHALL be placed after the command line text.

#### Scenario: Message replaces the mode indicator
- **WHEN** ":q" is run on a modified buffer
- **THEN** the message row reads "✖ E37: No write since last change (add ! to override)", the icon and the space after it in `DiagnosticError`, the code in `ErrorMsg`, and the rest in `Normal`

#### Scenario: An error without a code
- **WHEN** an error message "no such name" is shown
- **THEN** the message row reads "✖ no such name", the icon in `DiagnosticError` and the text in `Normal`

#### Scenario: The error icon follows option.icons
- **WHEN** an error message is shown with `option.icons ascii`
- **THEN** the message row starts with "X "

#### Scenario: An information message is dim
- **WHEN** a message that is not an error is shown
- **THEN** the message row reads the message in `MsgDim`

#### Scenario: The command line's prompt is dim
- **WHEN** ":wq" is typed in command-line mode, or a plugin prompts "Rename to: " with the initial value "a.rb"
- **THEN** the prompt is drawn in `MsgDim` and the typed text in `Normal`

#### Scenario: Pending keys are dim
- **WHEN** the quote key, "a", "2", "d" are pressed
- **THEN** the message row ends with them in `MsgDim`

#### Scenario: The hit-enter line is a question
- **WHEN** a message of several lines is shown
- **THEN** the hit-enter line in the message row is drawn in `Question`

#### Scenario: Message clears on the next key
- **WHEN** a message is showing and "l" is pressed
- **THEN** the message row is blank

#### Scenario: Prompt in place of the colon
- **WHEN** a plugin prompts "Rename to: " with the initial value "a.rb"
- **THEN** the message row reads "Rename to: a.rb" and the cursor is in column 15 of it

#### Scenario: Visual block indicator
- **WHEN** "<C-v>" is pressed in normal mode
- **THEN** the message row reads "-- VISUAL BLOCK --"

#### Scenario: NO_COLOR keeps the groups
- **WHEN** the frame presenter is plain, as `NO_COLOR` asks, and an error message is shown
- **THEN** the cells carry the same groups as without it

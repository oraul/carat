# status-bar Specification

## Purpose
The status bar is the one row above the message row that shows the mode, the current buffer, the cursor, the plugins' segments, and the slots git and language services fill, dropping segments by priority when the terminal is narrow.

## Requirements

### Requirement: One status bar for the tab page
The row above the message row SHALL be one status bar across the full width of the screen, as Neovim's `laststatus=3`, showing the current window's buffer and cursor whichever window is current; no window SHALL have a status line of its own. The bar SHALL be filled in the `StatusLine` group.

#### Scenario: One bar under two windows side by side
- **WHEN** "a.txt" is split vertically in a 6-row, 40-column frame and the left window is current
- **THEN** row 4 is one bar from column 0 to column 39 with no separator column in it, and row 5 is the message row

#### Scenario: The bar follows the current window
- **WHEN** two stacked windows show "a.txt" and "b.txt" and "<C-w>j" moves to the bottom one
- **THEN** the bar names "b.txt" and shows the bottom window's cursor

### Requirement: The segments of the bar and their order
The bar SHALL show, from the left, the mode pill, the file, and the diagnostics counts, and at the right end, in order, the progress of long work, the plugins' segments, the git branch (the reserved slot, and a plugin's segment at its priority, after the other plugins' segments), the `lsp` slot, the file type, the position, and the percent: seven segments, with no encoding (carat reads only utf-8), the file type only when no server names it, and the percent only as `N%`, never as `All`, `Top`, or `Bot`. The pill SHALL be nine cells, columns 0 to 8, for every mode, and the file SHALL stand at column 11. A window that holds no file (a scratch list, the explorer) SHALL show the pill, its name, and the branch alone. Each other segment SHALL be its text with a space on each side, and a segment that starts an independent group, all but the file and the percent, one more cell before it; no separator glyph is drawn.

#### Scenario: A plain buffer in normal mode
- **WHEN** "a.txt", unmodified, with the cursor at (0, 0) and the unicode icons, is shown in a 40-column frame
- **THEN** the bar reads " NORMAL    a.txt" at the left and "1:1 " at the right end, the file at column 11

#### Scenario: A window that holds no file
- **WHEN** a scratch list titled "list" is current, with the branch "main" and two errors, in an 80-column frame
- **THEN** the bar holds the pill, "list" at column 11, and the branch, with no counts, server, file type, or position

### Requirement: The mode pill names the mode
The mode pill SHALL read `NORMAL`, `INSERT`, `VISUAL`, `V-LINE`, `V-BLOCK`, `REPLACE`, `PENDING`, or `COMMAND` for the mode, left-aligned from column 1 in a fill of nine cells, columns 0 to 8, whatever the mode.

#### Scenario: Every mode has its pill
- **WHEN** the bar is drawn in normal, insert, visual, visual line, visual block, replace, operator-pending, and command-line mode
- **THEN** the pill reads NORMAL, INSERT, VISUAL, V-LINE, V-BLOCK, REPLACE, PENDING, and COMMAND

### Requirement: The file, its type, and the cursor segments
The file SHALL be the buffer's path, the scratch title, or `[No Name]`, then a space and the `modified` icon when modified; a path's folder, up to its last `/`, in `StatusLineDim` and the rest in `StatusLine`. The file type SHALL be the filetype, absent when none or when a server's name is shown. The position SHALL be `row:col`, 1-based, and the percent `N%` when the window is scrolled between its top and its bottom, absent otherwise.

#### Scenario: A modified Ruby buffer in insert mode
- **WHEN** "a.rb" is modified, the cursor is at (2, 4), the window shows every line, and the mode is insert, with the unicode icons
- **THEN** the bar starts with " INSERT    a.rb ● " and ends with "ruby" and the position "3:5" in its field

#### Scenario: The folder before the file name
- **WHEN** the bar for "src/lib/a.rb" is drawn, and again with `NO_COLOR` set
- **THEN** "src/lib/" is in `StatusLineDim` and "a.rb" in `StatusLine`, while "a.rb", "/", and a scratch title are wholly in `StatusLine`

### Requirement: The reserved slots stay empty until a service fills them
The git branch, the diagnostics counts, and the `lsp` slot SHALL take no cells while empty and keep their place in the order. A branch SHALL show as the `git` icon, a space, and the name. The diagnostics counts SHALL show each count above zero as its icon (`error`, `warning`, `info`, `hint`), a space, and the number, in that order, each in its own group, two cells between one pair and the next. The `lsp` slot SHALL show the server's name and its state (requirement "The lsp slot names the state").

#### Scenario: Empty slots take no room
- **WHEN** no branch, no diagnostics, and no server are set
- **THEN** the bar shows the same cells as a bar without those slots

#### Scenario: Filled slots
- **WHEN** the branch is "main", there are 2 errors and 1 hint, and the server "ruby-lsp" is ready, with the unicode icons and a wide frame
- **THEN** the left part reads " NORMAL    a.txt   ✖ 2  ◇ 1 " and the right part holds " ± main " before " ruby-lsp ", both in `StatusLineDim`

#### Scenario: The lsp slot keeps its place
- **WHEN** the server "ruby-lsp" is set while a plugin segment "x" is shown
- **THEN** " ruby-lsp " stands after " x " and before the position

### Requirement: A narrow bar drops segments by priority
When the segments do not fit the width, whole segments SHALL be dropped, the lowest priority first and, between equal priorities, the later one first, until the rest fit. The order SHALL be one: a plugin's segment of the lowest priority (10 unless it set another), the file type (20), the server's name (30), the branch (40), cut to fit with a dim `…` before it goes whole, the progress (50), whose label goes before its spinner cell does (the cell then standing at 85, after the position), the percent (55), the counts (70), the position (80). The mode and the file never drop. When the mode and the file alone do not fit, the file SHALL be cut at the right edge.

#### Scenario: Widths drop segments one by one
- **WHEN** the bar for "a.rb" at (0, 0) is drawn 40, 28, 21, and 14 columns wide
- **THEN** it keeps every segment at 40; drops the file type at 28; then the position at 21; and at 14 shows " NORMAL    a.r", the file cut

#### Scenario: One order for every segment
- **WHEN** a Ruby file with a server, a branch, counts, progress, and a position is drawn at every width from 160 down to 12 columns
- **THEN** the server's name goes before the branch is cut, then the progress label goes with the spinner cell staying, then the counts, then the position

#### Scenario: The progress outlives the static labels at 80 columns
- **WHEN** the progress "Indexing" runs beside a server, counts, a branch, and a position at 80 columns
- **THEN** `Indexing… ⠋` shows and the server's name does not

#### Scenario: A plugin segment by its priority
- **WHEN** one plugin's segment has priority 95 and another's 10 and the bar is too narrow for both
- **THEN** the segment of priority 10 is dropped first, and the segment of priority 95 stays after the position has gone

### Requirement: The mode pill's color follows the mode
The mode pill SHALL be drawn in `StatusLineModeNormal` in normal and operator-pending mode, `StatusLineModeInsert` in insert mode, `StatusLineModeVisual` in the three visual modes, `StatusLineModeReplace` in replace mode, and `StatusLineModeCommand` in command-line mode.

#### Scenario: A row per mode
- **WHEN** the bar is drawn in each mode
- **THEN** the pill's cells carry the group of that mode

### Requirement: The slots' colors follow their kind and state
The diagnostics counts SHALL be drawn in `StatusLineDiagnosticError`, `StatusLineDiagnosticWarn`, `StatusLineDiagnosticInfo`, and `StatusLineDiagnosticHint`, the status bar's count groups, on the bar's background. The `lsp` slot's name SHALL be drawn in `StatusLineDim` and its dot, with the hint after it, in `StatusLineLspStarting` while starting or indexing, `StatusLineLspReady` when ready, `StatusLineLspError` when crashed, and `StatusLineDim` when stopped or untrusted.

#### Scenario: A row per state
- **WHEN** the bar is drawn with the server in each state and with a count of each kind
- **THEN** the name's cells are in `StatusLineDim`, the dot's cells carry the group of that state, and each count's cells carry the group of its kind

### Requirement: The lsp slot names the state
The `lsp` slot SHALL show the server's name alone, in `StatusLineDim`, while it is ready, stopped, or in an untrusted directory, the name and after a space a dim ellipsis (`…`, `...` under `option.icons ascii`) while it is starting or indexing, and, after a crash, the `error` icon of the icon set and a space before the name, both in `StatusLineLspError` (bold red), with a space and "crashed :LspRestart" after it in the same group; in an untrusted directory it SHALL add a space and "untrusted :LspStart". No coloured dot SHALL be drawn in any state, so the states differ by glyph and text at every color depth and under `NO_COLOR`; the words "starting", "indexing", and "stopped" and the percent SHALL NOT be drawn; the progress segment shows the percent. The slot's width SHALL follow, two cells more only while it is in error.

#### Scenario: The slot names the state
- **WHEN** the server "ruby-lsp" is ready, indexing at 42 percent, stopped, crashed, and untrusted
- **THEN** the slot reads " ruby-lsp " for ready and stopped, " ruby-lsp … " for indexing, " ✖ ruby-lsp crashed :LspRestart " for the crash, and " ruby-lsp untrusted :LspStart " for the other, and under `option.icons ascii` " ruby-lsp ... " and " X ruby-lsp crashed :LspRestart " for the starting and the crashed server

#### Scenario: Only an error is told by color and glyph
- **WHEN** the slot is drawn for each state
- **THEN** the name and the ellipsis are in `StatusLineDim`, the crash's glyph, name, and hint are in `StatusLineLspError`, and no cell takes `StatusLineLspReady` or `StatusLineLspStarting`

#### Scenario: NO_COLOR keeps the states apart
- **WHEN** the slot is drawn for a ready, a starting, and a crashed server with `NO_COLOR` set
- **THEN** the three rows differ, by the ellipsis and by the glyph before the name

### Requirement: The quiet text and the spacing of the bar
The file name, the position, the plugins' segments, and the progress title SHALL be drawn in `StatusLine`, and the file's folder, the git branch, the server's name, the file type, and the percent in `StatusLineDim`, the quiet text of the bar. The pill and the file SHALL be two cells apart, the position and the percent two, and every other neighbouring pair of segments three, with the same groups under `NO_COLOR`.

#### Scenario: The spacing between the groups
- **WHEN** "a.rb", unmodified, with the branch "main", two errors, and a stopped server "ruby-lsp" is shown in an 80-column frame
- **THEN** the pill and the file are two cells apart, the file and the counts, the counts and the branch, the branch and the server, and the server and the position are three cells apart, and the position and the percent two

#### Scenario: The quiet text
- **WHEN** the bar for "a.rb" with the branch "main" is drawn
- **THEN** the branch and the file type are in `StatusLineDim` and the file and the position are in `StatusLine`

#### Scenario: The bar's groups and spacing
- **WHEN** the bar for "a.rb" with the branch "main", two errors, and a stopped server is drawn in 80 columns, and again with `NO_COLOR` set
- **THEN** the cells carry, from the left, the pill's group, `StatusLine` for the file, the error count group, `StatusLineDim` for the branch, the server, and the file type, `StatusLine` for the position, the gaps, and the fill, and `StatusLineDim` for the percent, with the same cells both times

### Requirement: The bar's groups differ in the bytes the terminal receives
The bar's file name SHALL be written in the sequence of `StatusLine` and its file type in the sequence of `StatusLineDim`, which differ in every terminal: at 16 colors (`TERM=xterm-color`) with basic colors only, at 256 colors (`TERM=xterm`) with 256-color indexes, and under `NO_COLOR`, which keeps the groups, so the name is bold and the type is not at each.

#### Scenario: The bar's bytes at 16 colors, 256 colors, and under NO_COLOR
- **WHEN** the editor runs in a pseudo-terminal at `TERM=xterm-color`, at `TERM=xterm`, and at `TERM=xterm` with `NO_COLOR` set, each with an empty `COLORTERM`, and draws the bar of a Ruby file
- **THEN** the sequence written before the file name differs from the one written before the file type each time, the name's is bold and the type's is not, at 16 colors both hold basic colors only, and at `TERM=xterm` both hold 256-color indexes

### Requirement: The progress segment is a label, an ellipsis, and a spinner

While long work runs, the status bar SHALL show a progress segment at the left of the right group, before the plugins' segments and the branch, at priority 50: a space, the work's title followed by its message when it has one (cut to 40 bytes), a dim `…` (`StatusLineDim`) right after it, a space, one spinner cell, and a space; it SHALL draw no bar cell at any percent. The spinner cell SHALL step through the braille frames `⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏` four times a second in `StatusLineLspStarting`. The segment SHALL be drawn only once the work has run 0.3 seconds, and once drawn SHALL stay 0.5 seconds after the work ends, so work that comes and goes on every buffer switch never makes it blink; the loop SHALL wake for each frame and for the end of the hold.

#### Scenario: The label, the ellipsis, and the spinner, no bar at 40 percent

- **WHEN** work titled `Indexing` reports 40 percent and has run past the show delay
- **THEN** the segment reads ` Indexing… ⠋ `, the ellipsis in `StatusLineDim`, the spinner in `StatusLineLspStarting`, the title in `StatusLine`, and no bar cell

#### Scenario: The cell steps through ⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏ a quarter of a second apart

- **WHEN** the clock moves a quarter of a second at a time while the segment shows
- **THEN** the cell shows ⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏ in order and holds its frame within a quarter of a second

#### Scenario: A progress is drawn only after the show delay

- **WHEN** work started 0.2 seconds ago, and again 0.4 seconds ago
- **THEN** the segment is not drawn the first time and is drawn the second

#### Scenario: A progress that ends before the delay never draws the segment

- **WHEN** work ends 0.1 seconds after it began, and work of 0.1 seconds runs again and again on every buffer switch
- **THEN** the segment is never drawn

#### Scenario: A segment once shown stays the minimum time after its progress ends

- **WHEN** work that was shown ends
- **THEN** the segment stays for 0.5 seconds after the end and then goes

### Requirement: The spinner is the same at every percent and under plain progress

The spinner SHALL be the same with and without a percent. With `option.reducedmotion true` the cell SHALL hold its first frame, and the segment is still drawn. With `option.icons ascii` the ellipsis SHALL be `...` and the frames `|`, `/`, `-`, `\`, four a second; with `NO_COLOR` set and not empty, the same ASCII, the label, the ellipsis, and the spinner all in `StatusLine`.

#### Scenario: With option.reducedmotion the cell holds one frame

- **WHEN** `option.reducedmotion` is true and the segment shows for a second
- **THEN** the cell shows ⠋ throughout (`|` under `option.icons ascii`)

#### Scenario: The ascii icons draw three dots and a pipe

- **WHEN** `option.icons` is "ascii" and work titled `Indexing` reports 40 percent
- **THEN** the segment reads ` Indexing... | ` and the cell steps through `|/-\`

#### Scenario: NO_COLOR draws the same ascii

- **WHEN** `NO_COLOR` is set and work titled `Indexing` reports 40 percent
- **THEN** the segment reads ` Indexing... | ` with every cell in `StatusLine`

#### Scenario: A narrow bar drops the segment before the file type

- **WHEN** the bar is too narrow for every segment
- **THEN** the file type (20) is dropped first, the progress label (50) after the branch is cut (40) and before the counts (70), the spinner cell staying

### Requirement: The bar of a reading view is the pill, reading, and the position
When the current window shows a reading view, the bar SHALL show the mode pill, then `reading` in `StatusLineDim` at column 11, as the file stands, and at the right end the percent (`All`, `Top`, `Bot`, or `N%`) in `StatusLineDim` with one cell of padding after it, and no file, file type, encoding, or `row:col`. The git branch, the diagnostics counts, the plugins' segments, the progress, and the `lsp` slot SHALL keep their places in their groups, and the bar SHALL never be cut at the right edge at 80 columns.

#### Scenario: A reading view at 80 columns
- **WHEN** a reading view that fits its window is shown in an 80-column frame in normal mode
- **THEN** the bar reads " NORMAL    reading" at the left and "All " at the right end, with no file name, `utf-8`, or `1:1`

#### Scenario: A scrolled reading view
- **WHEN** the reading view is longer than its window and scrolled to the middle
- **THEN** the right end reads the percent of the rows above, as `42% `

### Requirement: The bar of a reading view shows the target of the link under the cursor
When the current window shows a reading view and its cursor stands on a link, the bar SHALL show the link's target after `reading` in `StatusLineDim`, as an independent group, cleaned as untrusted text (the escape sequences and controls dropped, a bidirectional control shown as a marker) and cut with `…` (`...` under `option.icons ascii`) when it is longer than 48 cells. It SHALL be the first segment dropped when the row is too narrow, and the bar SHALL show no segment for a cursor that is on no link or on a footnote's mark.

#### Scenario: The bar shows the target under the cursor
- **WHEN** the cursor of a reading view stands on a link to `guide.md`
- **THEN** the bar reads " NORMAL    reading   guide.md" at the left in the dim tone

#### Scenario: A long target is cut
- **WHEN** the target under the cursor is longer than 48 cells
- **THEN** the bar shows its first cells and a dim `…`

#### Scenario: No link under the cursor
- **WHEN** the cursor moves off the link's text
- **THEN** the bar reads as before, with `reading` alone

### Requirement: The position and the percent hold fixed fields
The position SHALL stand in a field of 7 cells right-aligned to the column cols - 7 (columns 107 to 113 at 120 columns), and the percent in a field of 3 cells right-aligned to the column cols - 2, so that two cells separate them and the last column stays free; the percent field stays reserved, blank when the window shows no percent, so that neither the position's digits nor the percent's coming and going move any segment before them. A position wider than 7 cells SHALL grow leftward.

#### Scenario: The position's digits do not move the bar
- **WHEN** the cursor reads 1:1, then 22:11, then 123:45, in 80, 120, and 160 columns
- **THEN** the text ends on the column cols - 7 each time and the segments before it stand where they stood

#### Scenario: The percent ends on the last text column
- **WHEN** the window is scrolled to the middle of a long file
- **THEN** the percent ends on the column cols - 2, two cells after the position, the last column blank

### Requirement: Transient segments grow leftward of the branch
The progress of long work and the plugins' segments SHALL stand to the left of the branch, in the order the progress and then the plugins were shown, so that they grow leftward and the branch holds its column whatever they show. The branch is the reserved `branch` slot, and a plugin's segment at the branch's priority (40), as the git plugin sets its own; the plugins' segments set after it stand left of it too.

#### Scenario: The branch holds
- **WHEN** a plugin's segment, then the progress of long work, are shown beside the branch "main" at 80, 120, and 160 columns
- **THEN** the branch's mark stands on the same column as without them, the segment and the progress ending before it

### Requirement: The diagnostics counts are grouped
The counts SHALL read each count above zero as its icon, one space, and its number, with two cells between one pair and the next (`✖ 1  ▲ 1  ◆ 1`), a count of zero hidden.

#### Scenario: Three counts
- **WHEN** the diagnostics hold one error, one warning, and one information, the file "lib/greet.rb" at 80, 120, and 160 columns
- **THEN** columns 26 to 38 read `✖ 1  ▲ 1  ◆ 1`, each pair in its own count group

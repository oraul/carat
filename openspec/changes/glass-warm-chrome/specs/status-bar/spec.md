## MODIFIED Requirements

### Requirement: The segments of the bar and their order
The bar SHALL show, from the left, the mode pill, the file, the git branch, and the diagnostics counts, and at the right end, in order, the plugins' segments, the `lsp` slot, the file type, the position, and the percent: seven segments, with no encoding (carat reads only utf-8), the file type only when no server names it, and the percent only as `N%`, never as `All`, `Top`, or `Bot`. The pill SHALL be nine cells, columns 0 to 8, for every mode, and the file SHALL stand at column 11. A window that holds no file (a scratch list, the explorer) SHALL show the pill, its name, and the branch alone. Each other segment SHALL be its text with a space on each side, and a segment that starts an independent group, all but the file and the percent, one more cell before it; no separator glyph is drawn.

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
- **THEN** the bar starts with " INSERT    a.rb ● " and ends with "  ruby   3:5 "

#### Scenario: The folder before the file name
- **WHEN** the bar for "src/lib/a.rb" is drawn, and again with `NO_COLOR` set
- **THEN** "src/lib/" is in `StatusLineDim` and "a.rb" in `StatusLine`, while "a.rb", "/", and a scratch title are wholly in `StatusLine`

### Requirement: The quiet text and the spacing of the bar
The file name, the position, the plugins' segments, and the progress title SHALL be drawn in `StatusLine`, and the file's folder, the git branch, the server's name, the file type, and the percent in `StatusLineDim`, the quiet text of the bar. The pill and the file SHALL be two cells apart, the position and the percent two, and every other neighbouring pair of segments three, with the same groups under `NO_COLOR`.

#### Scenario: The spacing between the groups
- **WHEN** "a.rb", unmodified, with the branch "main", two errors, and a stopped server "ruby-lsp" is shown in an 80-column frame
- **THEN** the pill and the file are two cells apart, the file and the branch, the branch and the counts, the server, the file type, and the position are three cells apart, and the position and the percent two

#### Scenario: The quiet text
- **WHEN** the bar for "a.rb" with the branch "main" is drawn
- **THEN** the branch and the file type are in `StatusLineDim` and the file and the position are in `StatusLine`

#### Scenario: The bar's groups and spacing
- **WHEN** the bar for "a.rb" with the branch "main", two errors, and a stopped server is drawn in 80 columns, and again with `NO_COLOR` set
- **THEN** the cells carry, from the left, the pill's group, `StatusLine` for the file, `StatusLineDim` for the branch, the error count group, `StatusLineDim` for the server and the file type, `StatusLine` for the position, the gaps, and the fill, and `StatusLineDim` for the percent, with the same cells both times

### Requirement: The bar of a reading view is the pill, reading, and the position
When the current window shows a reading view, the bar SHALL show the mode pill, then `reading` in `StatusLineDim` at column 11, as the file stands, and at the right end the percent (`All`, `Top`, `Bot`, or `N%`) in `StatusLineDim` with one cell of padding after it, and no file, file type, encoding, or `row:col`. The git branch, the diagnostics counts, the plugins' segments, the progress, and the `lsp` slot SHALL keep their places, and the bar SHALL never be cut at the right edge at 80 columns.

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

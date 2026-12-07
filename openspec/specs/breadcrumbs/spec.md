# breadcrumbs Specification

## Purpose
Breadcrumbs give each file window a winbar naming its file and, when the language server knows the document's symbols, the symbols the cursor is in, shown when two or more file windows share the screen, without ever delaying a key.

## Requirements

### Requirement: File windows show a winbar when two or more are shown
When the tab page shows two or more file windows (windows of the layout whose buffer is not a scratch buffer), each file window with two text rows or more SHALL give its first row to a winbar and show its text from the row below. Slot windows and plugin windows SHALL show no winbar and SHALL NOT be counted. With fewer than two file windows no winbar SHALL show and the windows SHALL keep every row.

#### Scenario: One window has no winbar
- **WHEN** the editor shows "a.txt" in one window
- **THEN** the window's first text row is the screen's first row

#### Scenario: Two windows have winbars
- **WHEN** "a.txt" is shown and `<C-w>v` is pressed
- **THEN** each window's first row shows " a.txt", the left (current) one in `TabLineSel` and the right one in `TabLine`, and each window's text starts on the second row

#### Scenario: Closing back to one window removes the winbar
- **WHEN** "a.txt" is split with `<C-w>s` and `<C-w>c` is pressed
- **THEN** no winbar shows and the window's text starts on the first row again

#### Scenario: The explorer is not a file window
- **WHEN** the explorer is open beside one file window
- **THEN** no winbar shows

#### Scenario: A split count counts text rows
- **WHEN** "a.txt" is shown in one window and "5<C-w>s" is typed
- **THEN** the new window has its winbar and 5 text rows below it

#### Scenario: A window of one text row keeps its row
- **WHEN** two file windows are shown and one has a single text row
- **THEN** that window shows its text row and no winbar

### Requirement: The winbar names the window's file
The winbar SHALL show one space and the window's file path (the scratch title or `[No Name]` otherwise); the leading space, the path, the separators, and the outer names SHALL be in `TabLine`, the quiet dim, for every window, except the last name of the current window's winbar, its innermost symbol when symbols are shown or else its path, which SHALL be bold in `TabLineName`, with no accent fill. The rest of the row SHALL be in `TabLineFill`, cut at the window's right edge.

#### Scenario: Windows on different files named
- **WHEN** "a.txt" is shown and `:vsplit b.txt` is typed
- **THEN** the left winbar shows " b.txt" with the path in `TabLineName` and the right one " a.txt" in `TabLine`

#### Scenario: Only the innermost symbol is in the accent
- **WHEN** the current window's winbar reads " a.rb > Foo > bar"
- **THEN** only "bar" is in `TabLineName` and the rest of the row's text is in `TabLine`

### Requirement: The breadcrumbs option
`option.breadcrumbs` SHALL take `auto` (the default: the winbar shows with two or more file windows), `always` (every file window with two rows or more shows one), or `never` (none shows). Another word SHALL be reported as `file:line: unknown breadcrumbs mode WORD` and keep the value before it.

#### Scenario: Always shows the winbar on one window
- **WHEN** the configuration holds `option.breadcrumbs always` and one file window is shown
- **THEN** the window's first row is its winbar

#### Scenario: Never hides the winbar on two windows
- **WHEN** the configuration holds `option.breadcrumbs never` and `<C-w>v` is pressed
- **THEN** no winbar shows

#### Scenario: An unknown mode is reported
- **WHEN** the configuration holds `option.breadcrumbs sometimes`
- **THEN** the problem `unknown breadcrumbs mode sometimes` is reported at that line and the winbar follows `auto`

### Requirement: The winbar shows the cursor's symbol path
When the language server of the current window's buffer offers `documentSymbolProvider` and its answer for that buffer is held, every winbar of a window showing that buffer SHALL follow the path with ` › ` (` > ` under `option.icons ascii`) and the name of each symbol whose range holds that window's cursor row, outermost first. A window on another buffer SHALL show its path only. Symbol names SHALL be shown without control characters and cut to 40 bytes, at most 500 symbols and 8 levels kept.

#### Scenario: Inside a method of a class
- **WHEN** two windows show "a.rb", the server answers that class `Foo` spans rows 1 to 5 and method `bar` rows 2 to 3, and the current window's cursor is on row 2
- **THEN** the current winbar shows " a.rb › Foo › bar"

#### Scenario: The ASCII separator
- **WHEN** the configuration holds `option.icons ascii` and the same answer is held with the cursor on row 2
- **THEN** the current winbar shows " a.rb > Foo > bar"

#### Scenario: Outside every symbol
- **WHEN** the cursor moves to a row no symbol holds
- **THEN** the winbar shows " a.rb" only, with no new request

#### Scenario: A flat symbol answer
- **WHEN** the server answers a list of symbols with locations instead of children
- **THEN** each symbol whose range holds the cursor row is shown in the answer's order

#### Scenario: A hostile answer is bounded
- **WHEN** the server answers a name holding control characters and longer than 40 bytes, or more than 500 symbols
- **THEN** the name shows without the control characters and cut to 40 bytes, and only the first 500 symbols are kept

### Requirement: Symbol requests never delay a key
The editor SHALL ask for the current window's buffer's symbols only at an idle tick, while a winbar shows, when the server offers `documentSymbolProvider`, once per text of the buffer, with at most one request in flight. A key SHALL be handled at once whether or not a request is in flight, the winbar showing the last answer held. A request unanswered for two seconds SHALL be cancelled, and an answer to any request but the one in flight dropped.

#### Scenario: No winbar, no request
- **WHEN** one window shows "a.rb" and its server offers document symbols
- **THEN** no `textDocument/documentSymbol` request is sent

#### Scenario: No capability, no request
- **WHEN** two windows show "a.rb" and its server does not offer document symbols
- **THEN** no `textDocument/documentSymbol` request is sent and the winbar shows the path

#### Scenario: A slow answer does not hold a key
- **WHEN** a request is in flight and `j` is pressed before its answer
- **THEN** the cursor moves at once and the winbar shows the path, and the symbol path after the answer arrives

#### Scenario: An edit is asked after the answer
- **WHEN** the text changes while a request is in flight
- **THEN** no second request is sent until the answer arrives, and one is sent at the next idle tick after it

#### Scenario: An overdue request is cancelled
- **WHEN** a request is unanswered for two seconds
- **THEN** `$/cancelRequest` is sent with its id, its late answer changes nothing, and no request is sent again until the text changes

### Requirement: The winbar adds no allocation per key while hidden
With no winbar shown, a key SHALL allocate no more objects than before winbars existed, and with winbars shown painting them SHALL allocate nothing.

#### Scenario: Allocations held
- **WHEN** `make bench` runs the `lh` and `j` scenarios
- **THEN** their allocations per key are the figures recorded on main, and `lh-winbar`, two file windows with winbars, allocates as many per key as the same windows with `option.breadcrumbs never`

### Requirement: A split count from a scratch window counts the new window's rows
A split count SHALL give the new window a winbar row only when the new window shows a file and winbars show once the split is made. A split from a scratch window that keeps showing the scratch buffer SHALL get exactly the rows counted, under every breadcrumbs mode.

#### Scenario: A split count from a scratch window
- **WHEN** the configuration holds `option.breadcrumbs always`, the current window shows a scratch buffer, and "5<C-w>s" is typed
- **THEN** the new window shows the scratch buffer with no winbar and 5 text rows

#### Scenario: A split from a scratch window to a file has its row
- **WHEN** the configuration holds `option.breadcrumbs always`, the current window shows a scratch buffer, and `:split b.txt` is typed
- **THEN** the new window's first row is its winbar showing " b.txt" and its text starts on the row below

### Requirement: A language server restart drops the outline
`:LspRestart` SHALL drop the symbols held and the text last asked, so the winbar shows the path until the restarted server answers and that server is asked at the first idle tick once it is ready. No answer to a request sent before the restart SHALL reach the winbar.

#### Scenario: A restart keeps the new outline
- **WHEN** a request is in flight, `:LspRestart` is typed, the restarted server is ready, and it answers the request sent at the next idle tick before the old server's answer arrives
- **THEN** the winbar shows the path after the restart, the restarted server's symbols after its answer, and the old answer changes nothing

### Requirement: A reading view shows a winbar with its section
A window showing a reading view (a scratch buffer of the reading toggle) SHALL give its first two rows to a winbar and a blank row, whatever the number of file windows, unless `option.breadcrumbs` is `never` or the window has fewer than three rows, and show its text from the third row; the blank row stays empty. The winbar SHALL show one space, the file name (the last part of the viewed file's path) in the text color, ` › ` (` > ` under `option.icons ascii`) in the faint tone, and the section the cursor is in, the text of the nearest heading at or above the cursor's row, in the dim tone, on the page's background. With no heading at or above the cursor the section SHALL be the view's title, its first level-one heading (the front matter's `title:` counting as one), and with no title either it SHALL show the file name alone, so the name is shown once and `[reading]` never. A section wider than the room the winbar leaves it SHALL be drawn cut from the left: `…` (`...` under `option.icons ascii`) in the dim tone, then the end of the section that fits, never a cut at the right edge.

#### Scenario: The winbar names the file and the section
- **WHEN** a window shows the reading view of `sample.md`, whose title `Buffer guide` is its first row, with the cursor on it
- **THEN** the window's first row reads ` sample.md › Buffer guide`, its second row is blank, and the text starts on its third row

#### Scenario: The section follows the cursor
- **WHEN** the cursor moves below the heading `Commands`
- **THEN** the winbar's section reads `Commands`

#### Scenario: The title stands before the first heading
- **WHEN** the cursor of a reading view stands above its first heading, on a lead paragraph or on the front matter's row, and the view holds a level-one heading `Buffer guide`
- **THEN** the winbar's section reads `Buffer guide`

#### Scenario: A view with no title shows the name alone
- **WHEN** the cursor stands above the first heading of a view whose headings are all of level 2 or below
- **THEN** the winbar shows the file name alone

#### Scenario: A long section is cut from the left
- **WHEN** the section is longer than the room the winbar leaves it, in a unicode and in an ascii view
- **THEN** the section reads `…` or `...` and then the end of the heading's text, filling the room, and the first words are not drawn

#### Scenario: Never hides the reading winbar
- **WHEN** the configuration holds `option.breadcrumbs never` and a reading view shows
- **THEN** no winbar and no blank row show, and the text starts on the first row

### Requirement: A section cut from the left ends in one shape

A reading winbar's section cut from the left SHALL show the cut mark and then the end of the text that fits, the blanks the cut leaves at the start of that end dropped, so no blank stands between the mark and the first kept character.

#### Scenario: A section cut at a blank keeps no blank after the mark

- **WHEN** a section is cut where the first kept character is a blank
- **THEN** the winbar shows the cut mark and the section's first kept word with no blank between them

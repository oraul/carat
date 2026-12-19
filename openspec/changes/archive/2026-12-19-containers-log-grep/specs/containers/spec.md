## ADDED Requirements

### Requirement: The record filter keeps whole records of the log
The host SHALL keep, on a container's log page, a record filter: a record is a line with a level plus the lines after it with none, and a line before any level line is a record of its own. A filter text is one literal, ASCII smartcase (an ASCII capital makes it case-sensitive); the page SHALL show every record in which any line holds the text, whole, and no other line. The filter SHALL be built as one task under the search budget, a newer text cancelling the older task, and its end SHALL reload the rows once; the text SHALL become the last search, so its matches are tinted and `n` and `N` walk them inside the filtered page. A line that arrives while a filter is on SHALL be tested as it comes, a matching record appended and the others kept and hidden; a record whose later line matches SHALL be shown whole; a line whose scan would cost more than 65536 units (its bytes times the text's) SHALL be shown unscanned, so no arriving line stalls the frame loop. A pattern the budget cannot pay for SHALL stop at it with E363 and leave the page as it was.

#### Scenario: A filter keeps whole records
- **WHEN** the filter text is `ERROR` over a page holding an INFO line, an error with its stack trace, and a WARN line
- **THEN** the page holds the error's lines and none of the others, and the cursor stays on the same source line when it is shown

#### Scenario: The text is smartcase and literal
- **WHEN** the filter text is `0b7e.d19`, `error`, or `Error`
- **THEN** the dot matches only a dot, `error` matches `ERROR` and `error`, and `Error` matches only `Error`

#### Scenario: A line arriving is tested by the filter
- **WHEN** a line arrives while a filter is on
- **THEN** a matching line, or a continuation line of a matching record, is appended with the rest of its record, and any other is kept and hidden

#### Scenario: A pathological filter stops at the budget
- **WHEN** a filter text is long and the lines are many
- **THEN** the task stops with E363 and the page stays as it was

#### Scenario: A stopped filter leaves the last search at the shown filter
- **WHEN** a filter text the budget cannot pay for is asked over a filter the page shows, or over none
- **THEN** the last search is the filter the page shows, its matches shown, or hidden when the page shows none

#### Scenario: A dropped filter task leaves the last search at the shown filter
- **WHEN** the text the page wants returns to the filter it shows before the task asked for another text ended
- **THEN** the task is cancelled and the last search is the filter the page shows, its matches shown, or hidden when the page shows none

#### Scenario: A line too costly to scan arrives shown unscanned
- **WHEN** a line arrives while a filter is on and the scan of the line for the text would cost more than 65536 units, the line's bytes times the text's
- **THEN** the line is not scanned and is appended with the rest of its record, so no line is lost and the frame loop is not stalled

#### Scenario: A filter no record holds leaves no key a hidden line
- **WHEN** a filter matches no record, so the view shows no row
- **THEN** y copies nothing, enter and gF say no file:line on this line, & opens with no placeholder token, * and # say no token under the cursor, and Esc puts the cursor back on the place it had in the log

### Requirement: The & prompt filters the log live
The host SHALL bind `&` in a container's log tab (`keymap.logs`, the action `logs.filter`) to a live prompt on the command line: the prompt `&` dim at col 1, a bar cursor, and the token under the cursor, the run of ASCII letters, digits, and `. : / _ -`, as a dim placeholder while no text is typed, read from the cursor's source line, so a token a wrap split over rows is whole. Enter with no text SHALL accept the placeholder and typing SHALL replace it; each change of the text SHALL ask the page's filter, and the text typed, or the placeholder accepted, SHALL stay the filter when the prompt ends. Escape SHALL end the prompt and put back the filter that stood when it opened. Outside the log tab `&` SHALL keep its global meaning.

#### Scenario: The & prompt opens with the token as its placeholder
- **WHEN** `&` is pressed with the cursor on a request id in the log tab
- **THEN** the command line reads `&` and the request id, both dim, the cursor a bar after the `&`, and no filter is asked yet

#### Scenario: Enter alone accepts the placeholder
- **WHEN** enter is pressed with no text typed, or a text is typed first
- **THEN** the placeholder, or the text, is the filter and the records that hold it are shown

#### Scenario: A placeholder split by a wrap is whole
- **WHEN** `&` is pressed with the cursor on the second row of a request id that a wrap split over two rows
- **THEN** the placeholder is the whole request id

#### Scenario: Escape leaves the filter as it was
- **WHEN** a text is typed and escape is pressed
- **THEN** the page holds the filter that stood when the prompt opened, none when none stood

#### Scenario: A text over the limit says so when the prompt ends
- **WHEN** a text of more than 256 bytes is typed and enter is pressed
- **THEN** the message row says `The filter is at most 256 bytes` as an error

### Requirement: The & prompt shows the count of the matches
While the `&` prompt is open and the page is filtered by the text typed, the host SHALL show the place of the cursor's match among the matches of the text as a dim `[n/N]` at the right of the command line, its last cell one cell before the edge, as a search's count; no count SHALL show for an empty text, a text no line holds, or a text that would run into it. The count SHALL stay at the cursor's cell after enter, and `n` and `N` SHALL go on from it.

#### Scenario: The prompt shows the count of the matches
- **WHEN** the text `0b7e4d19` is typed with the cursor on the third of eleven lines that hold it
- **THEN** the command line ends with `[3/11]`, dim, and `n` after enter shows `[4/11]`

### Requirement: The head row shows the filter
While a filter is on, the head row of the log tab SHALL show after the container's state the readout: `&` dim, a cell, the text, two cells, the source lines shown over the source lines kept dim (`11/38`), then two cells and the follow state; the keys at the right SHALL be `Esc clear  n N match  ⏎ open  ? keys` while a filter is on and `& filter  / search  ]e error  ⏎ open  ? keys` while none is, right-aligned to the last text cell, the hints that do not fit dropping from the left and `? keys` kept last. The counts SHALL follow each line that arrives, shown or hidden, and nothing SHALL be allocated when the head row is painted.

#### Scenario: The head row shows the filter
- **WHEN** a log of 38 kept lines is filtered by `0b7e4d19` and 11 lines hold it, the follow paused with 3 new
- **THEN** the head row reads the state, `& 0b7e4d19`, `11/38`, and `paused · 3 new` in that order, and the keys `Esc clear  n N match  ? keys` at the right where they fit

### Requirement: Escape clears the filter and & reopens it
`Esc` in normal mode in a container's log tab (the action `logs.clear`) SHALL close the topmost float when one is open, and do nothing more for the key that closed the key hints dock; else it SHALL clear the page's filter and hide the matches of the last search, leaving the cursor on the same source line, now in full context. `&` while a filter is on SHALL reopen the prompt with the filter's text, and an empty text with no token under the cursor SHALL clear the filter. Outside the log tab `Esc` SHALL keep its meaning.

#### Scenario: Escape clears the filter and keeps the line
- **WHEN** a filter is on, the cursor is on a source line it shows, and `Esc` is pressed
- **THEN** the whole log is shown again, the cursor on the same source line, and the readout and the highlight are gone

### Requirement: The dock lists the filter keys
The key hints dock `?` opens over a container's log tab SHALL list `&` with the label Filter and `Esc` with the label Clear beside the other log keys, none cut at 80, 120, or 160 columns, each key with its row in docs/actions.md; and the rows text of docs/design.md SHALL name the filter readout of the head row.

#### Scenario: The dock lists the filter keys
- **WHEN** `?` is pressed in the log tab at 80x24, 120x36, or 160x48
- **THEN** the dock shows `&  Filter` and `<Esc>  Clear`, none of its labels cut

### Requirement: The level jumps move between records
The host SHALL bind `]e`, `[e`, `]w`, and `[w` in a container's log tab (`keymap.logs`, the actions `logs.next_error`, `logs.previous_error`, `logs.next_warning`, and `logs.previous_warning`) to a jump of the cursor to the first row of the next or previous record whose level line is ERROR or FATAL (`e`) or WARN or WARNING (`w`), a record being a line with a level plus the lines after it with none, so a stack trace is passed whole. A count SHALL take the count-th record, the last one when fewer are left. The jump SHALL start from the cursor's own record, SHALL be recorded in the jump list, SHALL pause the follow as any motion that leaves the last row does, SHALL walk the records a filter shows and no other, and SHALL be an integer scan over the kept levels that allocates nothing. With no record to go to the cursor SHALL stay and the message row SHALL say `no more errors` or `no more warnings`. Outside the log tab the keys SHALL keep their meaning.

#### Scenario: The jumps walk the errors and the warnings
- **WHEN** the page holds an INFO line, an error record with its stack trace, a WARN line, and a second ERROR line, and `]e` is pressed from the first row, then `]e`, `]e`, `[w`, and `[e`
- **THEN** the cursor lands on the first row of the first error, then of the second error, stays with `no more errors`, lands on the WARN line, and lands on the first error

#### Scenario: A jump pauses the follow
- **WHEN** a jump moves the cursor off the last row of a followed log
- **THEN** the head row reads paused

#### Scenario: The jumps walk the shown records of a filter
- **WHEN** a filter hides the second error and the warning and `]e` or `]w` is pressed
- **THEN** the cursor stays and the message row says `no more errors` or `no more warnings`

### Requirement: The dock lists the level jumps
The key hints dock `?` opens over a container's log tab SHALL list `]e`, `[e`, `]w`, and `[w` as the four keys they are, never as the prefixes `]` and `[`, with the labels Next error, Previous error, Next warning, and Previous warning, none cut at 80, 120, or 160 columns, each key with its row in docs/actions.md, and the head row's keys SHALL name `]e error` while no filter is on.

#### Scenario: The dock lists the level jumps
- **WHEN** `?` is pressed in the log tab at 80x24, 120x36, or 160x48
- **THEN** the dock shows `]e  Next error`, `[e  Previous error`, `]w  Next warning`, and `[w  Previous warning`, none of its labels cut

#### Scenario: The head row names the jump
- **WHEN** the log tab holds no filter
- **THEN** the keys of the head row read `& filter  / search  ]e error  ⏎ open  ? keys`, right-aligned to the last text cell

### Requirement: The open keys open the code a log line names
The host SHALL bind `<CR>` and `gF` in a container's log tab (`keymap.logs`, the action `logs.open`) to opening the file a log line names at its line, in a new tab, the cursor on the line's first non-blank. The place SHALL be the `path:line` of the token under the cursor when it is one, else the first `path:line` of the cursor's source line, read from the whole source line, so a place a wrap split over rows still opens. A path SHALL be a run of letters, digits, and `. : / _ -` that holds a slash, or whose last name has an extension with a letter in it, and a line SHALL be 1 to 9 digits, so a time and a version are no place. Under `option.gt buffers` the file SHALL be a buffer tab in the log's window and under `option.gt tabpages`, or for a log in a split, a tab page after the current one. The log tab SHALL stay, `gT` SHALL come back to it, and its follow SHALL go on. A line that names no place SHALL leave the message row saying `no file:line on this line`. A path that does not exist under the working directory, or that leaves it (an absolute path outside it, `..`, or a link that leads out, resolved as the explorer refuses them), SHALL leave the message row saying `not in this project: ` and the path and line, cut to 48 cells with a `…` when longer; a directory or a file that is no regular one SHALL say why, and none of these SHALL open a tab or a buffer. Outside the log tab the keys SHALL keep their meaning.

#### Scenario: Enter and gF open the file at the line
- **WHEN** `<CR>` or `gF` is pressed on the first row or on the continuation row of a source line that holds `app/services/payment_gateway/client.rb:88:in` in a project that holds the file of 100 lines
- **THEN** the file opens in a new tab with the cursor on the first non-blank of line 88, and `gT` comes back to the log tab

#### Scenario: The token under the cursor is read first
- **WHEN** `<CR>` is pressed on the second of two places of a source line, or on a cell that is no place
- **THEN** the second place opens, or the first place of the line opens

#### Scenario: The log goes on while the file shows
- **WHEN** a line arrives while the file shows
- **THEN** the log page holds the line when `gT` comes back

#### Scenario: A line with no place or a path of no project file is refused
- **WHEN** `<CR>` or `gF` is pressed on a line with no `path:line`, on `lib/missing.rb:4`, on an absolute path outside the project, on `../outside.rb:7`, on a link that leads out of the project, or on a directory
- **THEN** the message row says `no file:line on this line`, `not in this project: ` with the path and line, or that the path is a directory, and no tab or buffer is added

#### Scenario: A path inside the working directory opens, however it is written
- **WHEN** `<CR>` is pressed on an absolute path under the working directory
- **THEN** the file opens at its line

### Requirement: The dock lists the open keys
The key hints dock `?` opens over a container's log tab SHALL list `<CR>` and `gF` with the label Open file:line, `gF` as the key it is and never as the prefix `g`, none cut at 80, 120, or 160 columns, the row of `logs.open` in docs/actions.md SHALL name both keys and what a refusal says, and the head row's keys SHALL name `⏎ open` before `? keys`, with a filter on or none.

#### Scenario: The dock lists the open keys
- **WHEN** `?` is pressed in the log tab at 80x24, 120x36, or 160x48
- **THEN** the dock shows `⏎  Open file:line` and `gF  Open file:line`, none of its labels cut

#### Scenario: The head row names the open key
- **WHEN** the log tab holds no filter, or a filter
- **THEN** the keys of the head row end with `⏎ open  ? keys`, right-aligned to the last text cell

### Requirement: The token keys search the whole token of the log
The host SHALL bind `*` and `#` in a container's log tab (`keymap.logs`, the actions `search.token_forward` and `search.token_backward`) to the search forward and backward for the whole token under the cursor: the run of ASCII letters, digits, and `. : / _ -` the cell under the cursor stands in, read from the cursor's source line, so a token a wrap split over rows is whole, and brackets and quotes are no part of it (a request id, or `app/services/payment_gateway/client.rb:88:in`, the path and the line in one, where the global `*` takes one word). The token SHALL be searched as a literal with a word boundary at each end that is a keyword character, so a request id is not found inside a longer one, from its first cell, with the count taking the count-th match; it SHALL become the last search and a history entry, so its matches are tinted, `n` and `N` continue it, and the count `[n/N]` shows; a jump off the last row SHALL pause the follow. A cell that is no token cell, a blank or a bracket, SHALL leave the cursor and the message row saying `no token under the cursor`. Outside the log tab `*` and `#` SHALL keep `search.word_forward` and `search.word_backward`. The scan is the budgeted search and nothing is allocated per key beyond the search's own.

#### Scenario: A star searches the whole token
- **WHEN** `*` is pressed with the cursor in a request id, and the page holds the id in four lines and an id with another digit after it in a fifth
- **THEN** the cursor lands on the next line that holds the whole id, the count reads `[2/4]`, the id with the other digit is skipped, and after the last match the search wraps to the first and says so

#### Scenario: A hash searches back
- **WHEN** `#` is pressed in a request id
- **THEN** the cursor lands on the previous line that holds the whole id, and wraps to the last one from the first

#### Scenario: A token split by a wrap is read from its source line
- **WHEN** `*` is pressed on the continuation row of a wrapped source line that holds `client.rb:88:in`
- **THEN** the search is for the whole token and lands on the next line that holds it

#### Scenario: A blank names no token
- **WHEN** `*` or `#` is pressed on a blank cell
- **THEN** the cursor stays and the message row says `no token under the cursor`

#### Scenario: A token search pauses the follow
- **WHEN** `*` moves the cursor off the last row of a followed log
- **THEN** the head row reads paused

#### Scenario: Outside the log tab the star keeps its word
- **WHEN** `*` is pressed in a file
- **THEN** the next match of the word under the cursor is found as before

### Requirement: The dock lists the token keys
The key hints dock `?` opens over a container's log tab SHALL list `*` and `#` with the labels Search token and Search token back, none cut at 80, 120, or 160 columns, and the rows of `search.token_forward` and `search.token_backward` in docs/actions.md SHALL name the keys and what a cell with no token says.

#### Scenario: The dock lists the token keys
- **WHEN** `?` is pressed in the log tab at 80x24, 120x36, or 160x48
- **THEN** the dock shows `*  Search token` and `#  Search token back`, none of its labels cut

### Requirement: The restart key restarts the container from its log
The host SHALL bind `r` in a container's log tab (`keymap.logs`, the action `logs.restart`) to the restart of the tab's container, asked of the container port with the container's id and the verb alone, as `r` on its row of the panel does. While the task runs the head row's state SHALL read `restarting…`, the word in its tone and the `…` dim, a line arriving leaving it so, and a second `r` asking the port nothing more; when the task ends the list SHALL be read again and the head row SHALL read the state it gives, and the message row SHALL say `containers: restart NAME: done`. A failed restart SHALL leave the page and the follow as they were and show the tool's reason as an error, as the panel does, and a refused one the reason of the refusal. Outside the log tab `r` SHALL keep its meaning.

#### Scenario: r restarts the container of the log tab
- **WHEN** `r` is pressed in the log tab at 80x24, 120x36, or 160x48
- **THEN** the port is asked to restart the tab's container, the head row reads `restarting…` until the task ends, then the listed state, and the message row says the restart is done

#### Scenario: A failed restart leaves the log as it was
- **WHEN** the restart fails with a reason, or the port refuses it
- **THEN** the message row shows the reason, the head row reads its state and following, and the page keeps its lines

#### Scenario: Outside the log tab r keeps its meaning
- **WHEN** `r` is pressed in a file
- **THEN** no container is restarted

### Requirement: A restart follows the logs again once the follow ended
When a restart asked from the log tab goes well and the tab's follow job has ended (the head row reads ended), the host SHALL follow the container's logs again into the same tab, as the plugin's follow does in the tab's place: the buffer of the earlier job is shown again with a new head and page, the page holding the lines of the new job alone, since the tool replays the history, the cursor on the last row and the head row reading following. A restart that fails, and a restart that finds the follow still running, SHALL start no logs job.

#### Scenario: A restart after the follow ended follows again into the same tab
- **WHEN** the follow ended with the container and `r` restarts it
- **THEN** the port is asked for the logs again, the same buffer and tab show the lines of the new job alone, the cursor on the last row, the head row following

#### Scenario: A failed restart starts no job
- **WHEN** the restart of an ended log fails
- **THEN** the page and the ended state stay and the port is asked for no logs

#### Scenario: A restart while the follow runs starts no job
- **WHEN** `r` restarts a container whose follow still runs
- **THEN** the port is asked for no new logs and the page keeps its lines

### Requirement: The yank key copies the record
The host SHALL bind `y` in normal mode in a container's log tab (`keymap.logs`, the action `logs.yank`) to the copy of the cursor's record whole into the register the command names, the unnamed one by default, as a linewise yank: its level line and the lines after it with none, as source lines, shown or hidden by a filter, never the rows of the page nor a mark or its space, joined by newlines; the cursor SHALL stay, and the message row SHALL say how many lines it copied (`8 lines copied`, `1 line copied`). In visual mode `y` SHALL yank the selection as it does everywhere, and outside the log tab `y` SHALL keep its meaning.

#### Scenario: y copies the record whole
- **WHEN** `y` is pressed on the ERROR line of the error record, or inside its trace on a row of a frame the wrap split, at 80x24, 120x36, or 160x48
- **THEN** the register holds the record's source lines exactly, one source line to a line, and the message row says `8 lines copied`

#### Scenario: A filter keeps the record whole for y
- **WHEN** `y` is pressed in the log tab under a filter that shows the record
- **THEN** the register holds the whole record

#### Scenario: Visual y yanks the selection
- **WHEN** two rows are selected with `V` and `y` is pressed
- **THEN** the register holds the two rows of the buffer

#### Scenario: Outside the log tab y keeps its meaning
- **WHEN** `yy` is pressed in a file
- **THEN** the register holds the line

### Requirement: The dock lists the restart and copy keys
The key hints dock `?` opens over a container's log tab SHALL list `r` and `y` with the labels Restart and Copy record, none cut at 80, 120, or 160 columns, and the rows of `logs.restart` and `logs.yank` in docs/actions.md SHALL name the keys, the head row's `restarting…` and the message of the restart, and the copy's lines-copied message.

#### Scenario: The dock lists the restart and copy keys
- **WHEN** `?` is pressed in the log tab at 80x24, 120x36, or 160x48
- **THEN** the dock shows `r  Restart` and `y  Copy record`, none of its labels cut

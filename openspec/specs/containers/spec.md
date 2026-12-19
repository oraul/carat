# containers Specification

## Purpose

TBD - created by archiving change containers. Update Purpose after archive.

## Requirements

### Requirement: A container is a plain value with a checked id
A container SHALL be a value of its id, name, image, and state, strings the container tool answered and the editor keeps as data. An id SHALL be 12 to 64 hexadecimal digits; any other text SHALL be refused before an argument list is built, and the refusal SHALL reach the caller as a failure, never as a run.

#### Scenario: A container id is 12 to 64 hexadecimal digits
- **WHEN** the texts `0123456789ab`, a 64-digit id, an 11-digit id, a 65-digit id, an id with a `g`, an id with a space, and an empty text are checked
- **THEN** only the first two are ids

### Requirement: The container command is read from the user's files
The container command SHALL be the words of the last `container.command` line of the shipped defaults and the user file, else the first of `docker` and `podman` on an absolute PATH entry. A project file's line SHALL be refused with a note, as a language command is, and any other `container.` setting reported as unknown. With no tool found, an operation SHALL answer that and run nothing.

#### Scenario: The container command comes from a user file
- **WHEN** the user file holds `container.command nerdctl` and a program of that name is installed
- **THEN** a list runs `nerdctl` and no other program

#### Scenario: A project file names no container command
- **WHEN** the project's `.caratrc` holds `container.command evil`
- **THEN** the line is reported as not read from a project file and the setting is unset

#### Scenario: The first of docker or podman is the container tool
- **WHEN** no setting names a command and only `podman` is installed
- **THEN** a list runs `podman`, and when `docker` is installed too it runs `docker`

#### Scenario: No container tool found runs nothing
- **WHEN** no setting names a command and neither tool is installed
- **THEN** a list answers the message that no container tool was found and starts no program

### Requirement: Containers are listed and controlled through one port
The editor SHALL reach containers only through a port with list, start, stop, restart, and logs, each a task on the async port answering plain values to a listener. The one adapter SHALL build the argument lists: `ps --all --no-trunc --format` with a tab-separated template for a list, and a verb with `--` before the id. Text the tool answered SHALL be kept as it came and cleaned only where shown. No use case, plugin, or value SHALL name docker, podman, or nerdctl.

#### Scenario: A list runs the tab-separated template
- **WHEN** a list is asked and `docker` is installed and answers two containers
- **THEN** the listener hears each container's id, name, image, and state and then `done` with no failure

#### Scenario: Actions put the id after a double dash
- **WHEN** start, stop, restart, and logs are asked for one id
- **THEN** each runs its verb with `--` and then the id, and a refused id runs nothing

#### Scenario: A container's name, image, and state are kept as data
- **WHEN** the tool answers a name holding an escape, U+202E, or bytes that are not UTF-8
- **THEN** the container holds the bytes as they came

#### Scenario: A failed list says why
- **WHEN** the tool ends with a status other than 0
- **THEN** the listener hears `done` with a failure naming the status and the tool's first line, cleaned of controls

#### Scenario: A hung container tool ends the list with a failure
- **WHEN** the tool stays silent past the list's deadline of four reads of 30 seconds, or its exit status stays unknown past 30 seconds after its output ended
- **THEN** the child is ended, the listener hears `done` with a failure saying the tool did not answer, and no container

#### Scenario: A slow container tool leaves keys handled and frames drawn
- **WHEN** the tool takes a second to answer a list over real children
- **THEN** the loop turns many times before the answer and no gap between turns passes 0.3 seconds

#### Scenario: The editor never names the tool
- **WHEN** the sources of the use cases, plugins, and values are read
- **THEN** none names docker, podman, or nerdctl outside a comment or string of the adapters, and the lint row fails on a file that does

#### Scenario: The assembly shares the one port
- **WHEN** the editor is assembled over a container port
- **THEN** its reader answers that object, the one the harness's double is

### Requirement: A panel lists the containers and controls them
The containers plugin SHALL open a bottom panel listing each container's name, image, and state through safe text. A key on a row SHALL start, stop, or restart it through the host's container requests, which take only an id, and refresh the list when the task ends, a failure shown as a message. An empty list and a missing tool SHALL each be a row saying so, and a slow tool SHALL leave keys handled and frames drawn.

#### Scenario: The panel lists the containers
- **WHEN** the command runs over a double holding two containers
- **THEN** the bottom slot shows each one's name, image, and state

#### Scenario: Columns count display cells
- **WHEN** a container's name or image holds wide characters or combining marks
- **THEN** the name is cut to 30 cells and the image to 40, and the image and state columns start at the same cell on every row

#### Scenario: A key starts, stops, or restarts the row's container
- **WHEN** a key is pressed on a row
- **THEN** the port is asked for that container's id and the list is read again when the task ends

#### Scenario: An empty list and no tool are rows
- **WHEN** the list is empty, or no tool was found
- **THEN** a row says so

### Requirement: A container's logs fill a read-only buffer
A key on a panel row, `⏎` or `L`, SHALL open that container's logs, `logs --follow`, in a read-only buffer tab named after the container (never its id), focused, that gains each line while the job runs, each line shown as untrusted text, the end of the job as a last line with its status; the panel SHALL close when the tab opens (under `option.gt tabpages` the logs open in a tab page of their own and the panel stays on its own). `plugin.containers.logs` SHALL be `tab` (the default) or `split`, which opens a full-height right edge slot min(floor((cols - 1)/2), cols - 47) columns wide. An edit in that buffer SHALL be refused, `q` SHALL close the tab and end the follow, closing it SHALL cancel the job and stop the child, and a second open of the same container's logs SHALL focus the same tab and reuse the buffer. The buffer SHALL keep the rows of at most 10000 source lines, the oldest 1000 source lines and all their rows dropped when it holds more, and at most 40000 rows, the oldest sources dropped whole when a narrow width passes them.

#### Scenario: Logs arrive line by line
- **WHEN** the key opens a container's logs and the tool writes a line, and later another, while the job runs
- **THEN** the buffer holds each line as it arrives, keys are handled and frames drawn between them, and no end line is there yet

#### Scenario: Each log line is shown as untrusted text
- **WHEN** a line holds an escape sequence, U+202E, a control character, or bytes that are not UTF-8
- **THEN** the buffer holds the line with the sequence and controls dropped, U+202E a space, and each bad byte U+FFFD, and an edit of the buffer is refused with the read-only message

#### Scenario: The end of the job is a last line with its status
- **WHEN** the job ends with a status, or could not run
- **THEN** the buffer's last line says so with the status or the cleaned reason, and no line arrives after it

#### Scenario: Closing the buffer cancels the job
- **WHEN** the logs buffer is closed while the job runs
- **THEN** the plugin cancels the job's task, whose child is ended, and a second open starts a new buffer and a new job

#### Scenario: A second open reuses the buffer
- **WHEN** a container's logs are opened again while the job runs, or after it ended
- **THEN** the same buffer is shown, with no second job while it runs and a new job in the emptied buffer after it ended

#### Scenario: A long job keeps its last lines
- **WHEN** a job has written more than 10000 lines
- **THEN** the buffer holds the rows of at most 10000 source lines, the oldest 1000 and all their rows dropped, and the last row is the newest line's

#### Scenario: The logs open in a tab named after the container
- **WHEN** `⏎` or `L` is pressed on a panel row
- **THEN** a tab named after the container, with no type icon and never its id, shows the logs focused, the panel is closed, and a second open focuses that tab with no second buffer

#### Scenario: The log tab's head row and rows
- **WHEN** the log tab shows at 80x24, 120x36, or 160x48
- **THEN** row 1 is the head row with the name bold at col 1, the state, the follow state, and the keys right-aligned to cols - 2, the log rows run from row 2 to rows - 3, the marks are at col 0 and the text from col 2 to cols - 2, with no number column

#### Scenario: q closes the log tab
- **WHEN** `q` is pressed in the log tab
- **THEN** the tab closes and the follow ends

#### Scenario: The split place opens a right edge slot
- **WHEN** `plugin.containers.logs` is `split` and the logs open
- **THEN** a full-height right edge slot of min(floor((cols - 1)/2), cols - 47) columns shows them, and any other word is refused as an unknown side is

### Requirement: Every log line wraps with the faint wrap mark
A container's log view SHALL be a page the host builds: it keeps the cleaned source lines (at most 10000, each at most 4096 bytes) and the buffer holds their rows wrapped at the window's text width, a line breaking at the last text cell, after a space in the last 16 cells, else after one of `/ : , (` (never inside `::`), else at the cell, a wide character never split; every continuation row SHALL carry the faint `↪` in the mark column and keep the text column, so no character of any line is cut at any size.

#### Scenario: A log line wraps at the last text cell
- **WHEN** a line is longer than the window's text width
- **THEN** it wraps after a space in the last 16 cells, else after a `/ : , (`, else at the cell, and each continuation row has `↪` at col 0

#### Scenario: A line arriving is one splice of its rows
- **WHEN** a source line arrives
- **THEN** it is cleaned, wrapped, and put at the end of the buffer with one set_lines of its rows, one change whatever its row count

#### Scenario: A row cap bounds a narrow width
- **WHEN** the rows of the page pass 40000 at a narrow width
- **THEN** the oldest source lines are dropped whole, and no row of a source line that stays is dropped

#### Scenario: A key on the log page does none of the page's work
- **WHEN** `j`, `k`, a search, or `n` is typed on a page of 10000 source lines
- **THEN** no row is rebuilt, no change is made to the buffer, no task is submitted, and the key allocates no more than a key in a file of the same lines, by half again, the `logs` scenario of the key benchmark holding its budget

#### Scenario: A resize rebuilds the rows
- **WHEN** the terminal is resized
- **THEN** the rows are rebuilt once, 0.15 seconds after the last resize, with the cursor on the same source line

### Requirement: The log view follows the tail and pauses on motion
The log view SHALL follow while its cursor is on the last row, anchored to the bottom with no blank row under the tail; any motion that leaves the last row SHALL pause it, the head row reading `paused · N new`, and `G` SHALL resume it. `<C-d>` and `<C-u>` SHALL move half the log rows, floor(rows / 2).

#### Scenario: The view follows while the cursor is on the last row
- **WHEN** a line arrives while the cursor is on the last row
- **THEN** the cursor moves to the new last row and the view stays anchored to the bottom

#### Scenario: A motion up pauses the follow
- **WHEN** a motion leaves the last row and lines arrive
- **THEN** the view and the cursor stay and the head reads `paused · N new`, and `G` resumes it

### Requirement: A log line's level has a mark and a tone
The level of a line, ERROR, FATAL, WARN, WARNING, INFO, or DEBUG as a whole word in its first 80 bytes, ASCII case ignored, SHALL be that of the line before it when the line holds none. The first row of an ERROR or FATAL line SHALL hold a red `✖` and of a WARN or WARNING line a yellow `▲` at col 0, the level word SHALL be bold red or yellow, the run before it and a bracketed request id dim, and no row SHALL be filled.

#### Scenario: A level has its mark and tone
- **WHEN** an ERROR line and a WARN line are shown
- **THEN** the first has `✖` and a bold red `ERROR`, the second `▲` and a yellow `WARN`, and INFO and DEBUG have no mark

### Requirement: The panel's head names the count and the keys
The containers panel's head row SHALL read `containers` at col 1, the count dim, and its keys right-aligned to cols - 2, whole hints dropping from the right with `? keys` kept; the rows SHALL be name, state, and image, the state toned (`running` dim, `restarting` yellow, `exited` faint), and after `r`, `s`, or `x` the row's state SHALL read `restarting…`, `starting…`, or `stopping…` until the task ends. `<C-d>` and `<C-u>` SHALL move half the panel's rows.

#### Scenario: The panel head names the count and the keys
- **WHEN** the panel shows eight containers at 120x36
- **THEN** its head row holds `containers` at col 1, `8` dim, and `⏎ logs  s start  x stop  r restart  ? keys` ending at col 118

#### Scenario: A state shows its work until the task ends
- **WHEN** `r` is pressed on a row
- **THEN** its state reads `restarting…` until the task ends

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

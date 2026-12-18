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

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
A key on a panel row SHALL open that container's logs, `logs --follow`, in a read-only buffer in the right slot that gains each line while the job runs, each line shown as untrusted text, the end of the job as a last line with its status. An edit in that buffer SHALL be refused, closing it SHALL cancel the job and stop the child, and a second open of the same container's logs SHALL reuse the buffer. The buffer SHALL keep at most 10000 lines, the oldest 1000 dropped when it holds more.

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
- **THEN** the buffer holds at most 10000 lines, the oldest dropped, and the last line is the newest

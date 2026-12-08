## ADDED Requirements

### Requirement: A container is a plain value with a checked id
A container SHALL be a value of its id, name, image, and state, strings the container tool answered and the editor keeps as data. An id SHALL be 12 to 64 hexadecimal digits; any other text SHALL be refused before an argument list is built, and the refusal SHALL reach the caller as a failure, never as a run.

#### Scenario: A container id is 12 to 64 hexadecimal digits
- **WHEN** the texts `0123456789ab`, a 64-digit id, an 11-digit id, a 65-digit id, an id with a `g`, an id with a space, and an empty text are checked
- **THEN** only the first two are ids

### Requirement: The container command is read from the user's files
The container command SHALL be the words of the last `container.command` line of the shipped defaults and the user file, a program and its leading arguments, else the first of `docker` and `podman` found on an absolute PATH entry; a `container.command` line of a project file SHALL be refused with a note and not kept, as a language command is, and any other `container.` setting SHALL be reported as unknown. With no command set and neither tool found, every operation SHALL answer a message that no container tool was found and run nothing.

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
The editor SHALL reach containers only through a port with list, start, stop, restart, and logs, each run as a task on the async port and answered to a listener as plain values. The one adapter SHALL run `ps --all --no-trunc --format` with a template of the id, names, image, and state separated by tabs for a list, and `start`, `stop`, `restart`, and `logs` with `--` before the id, with the command's own leading words first. A name, an image, or a state holding an escape, U+202E, or bytes that are not UTF-8 SHALL be kept as it came and cleaned only where it is shown. No use case, plugin, or value SHALL name docker, podman, or nerdctl.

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
The containers plugin SHALL open a panel in the bottom slot on its command and key, listing each container's name, image, and state through safe text. A key on a row SHALL start, stop, or restart that container through the host's container requests, which take only an id and never an argument list, and refresh the list when the task ends, a failure shown as a message. An empty list and a missing tool SHALL each be answered with a row saying so. A slow tool SHALL leave keys handled and frames drawn.

#### Scenario: The panel lists the containers
- **WHEN** the command runs over a double holding two containers
- **THEN** the bottom slot shows each one's name, image, and state

#### Scenario: A key starts, stops, or restarts the row's container
- **WHEN** a key is pressed on a row
- **THEN** the port is asked for that container's id and the list is read again when the task ends

#### Scenario: An empty list and no tool are rows
- **WHEN** the list is empty, or no tool was found
- **THEN** a row says so

### Requirement: A container's logs fill a read-only buffer
A key on a panel row SHALL open that container's logs, `logs --follow`, in a read-only buffer that gains each line while the job runs, each line shown as untrusted text, the end of the job as a last line with its status. An edit in that buffer SHALL be refused, closing it SHALL cancel the job and stop the child, and a second open of the same container's logs SHALL reuse the buffer.

#### Scenario: Logs arrive line by line
- **WHEN** the key opens a container's logs and the tool writes two lines
- **THEN** the buffer holds the two lines and a last line with the status, and edits are refused

#### Scenario: Closing the buffer cancels the job
- **WHEN** the logs buffer is closed while the job runs
- **THEN** the job is cancelled and a second open starts a new buffer

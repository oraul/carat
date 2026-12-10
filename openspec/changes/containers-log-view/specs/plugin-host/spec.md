## MODIFIED Requirements

### Requirement: A plugin follows a container's logs by an id
API 2.26 SHALL give a plugin `follow_container_logs(id, place)`, `place` being `"tab"` or `"split"`, and keep the 2.25 form `follow_container_logs(id)` with its 2.25 meaning, the right slot. The host SHALL call the port's logs, which refuses an id that is not 12 to 64 hexadecimal digits, and show the job's lines, cleaned as untrusted text, in a read-only buffer of the plugin, named after the container in the tab place. The response SHALL carry the task's id and the buffer's id, a refused request SHALL fail at once and open no buffer, any other place SHALL fail with `No place W: tab or split`, and `cancel_task` SHALL cancel the job.

#### Scenario: A follow answers the task and the buffer
- **WHEN** a plugin follows a container's logs over a double
- **THEN** the response is ok with a task id and the id of a read-only buffer holding the lines the job wrote

#### Scenario: A refused follow opens no buffer
- **WHEN** a plugin follows the logs of an id that is an option, or with no container tool
- **THEN** the response fails with the port's reason and no buffer is opened

#### Scenario: A follow is cancelled by its task id
- **WHEN** a plugin cancels the task id of a follow in flight
- **THEN** the port's task is cancelled and the buffer gains no more lines

#### Scenario: A follow takes a place
- **WHEN** a plugin follows with the place `tab`, with `split`, with the 2.25 form, and with another word
- **THEN** the logs open in a tab, in a right edge slot, in the right slot, and not at all with the reason `No place W: tab or split`

## ADDED Requirements

### Requirement: A plugin gives its scratch buffer a head row
API 2.26 SHALL give a plugin `set_scratch_head(title, count, hints)`, which gives its scratch buffer with that title a head row: the slot's header row SHALL read the title at col 1, the count dim two cells after it, and the hints right-aligned to the last text cell, a hint a key and its label split at the first space, the key in the text colour and the label dim, one cell between them and two between hints; narrower, whole hints SHALL drop from the right and the last SHALL stay. The request SHALL fail, changing nothing, for an unknown title, more than 8 hints, a hint of more than 40 bytes or with a control character, and a count of more than 12 bytes or with one; an empty list SHALL take the head away. The head SHALL be painted when the header row changes, never per key.

#### Scenario: A head names the count and the hints
- **WHEN** a plugin sets the head of its panel to the count `8` and five hints
- **THEN** the header row reads the title, the count, and the hints ending on col cols - 2

#### Scenario: A refused head changes nothing
- **WHEN** a plugin sets a head of nine hints, or a hint holding an escape, or an unknown title
- **THEN** the response fails with the reason and the header row stays as it was

### Requirement: A tokenizer's token may carry a panel row's tones
API 2.26 SHALL let `syntax_group` resolve `MsgDim`, `WarningMsg`, and `NonText`, the dim, yellow, and faint groups, as a successful response whose number is the group's id, and a tokenizer's token in any of them SHALL be kept, a float span in them failing with "No float group N" as before; any other UI group's name SHALL still fail with `No highlight group named <name>`.

#### Scenario: A token in a tone group is kept
- **WHEN** a tokenizer resolves `MsgDim`, `WarningMsg`, and `NonText` with `syntax_group` and returns a token in each
- **THEN** each token is kept and drawn in its group, and a plugin's float span in one of them fails with "No float group N"

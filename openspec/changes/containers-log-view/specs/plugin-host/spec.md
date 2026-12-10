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

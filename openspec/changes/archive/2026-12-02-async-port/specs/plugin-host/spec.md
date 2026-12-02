## ADDED Requirements

### Requirement: A plugin submits and cancels a task through the host
API 2.18 SHALL give a plugin a host request to submit a task and one to cancel it. The result of a task SHALL be delivered to the plugin on the editor thread. A cancel SHALL stop the task before its result arrives, and a plugin that is deactivated SHALL have its tasks cancelled with no result delivered.

#### Scenario: A result is delivered on the editor thread
- **WHEN** a plugin submits a task and it ends
- **THEN** the plugin receives the result on the editor thread

#### Scenario: A cancel stops the task
- **WHEN** a plugin cancels a task before its result arrives
- **THEN** no result is delivered

#### Scenario: A deactivated plugin's tasks end
- **WHEN** a plugin with a task running is deactivated
- **THEN** the task is cancelled and no result is delivered

### Requirement: A plugin names its task and the host names its owner
API 2.18's request to submit a task SHALL take a label. The host SHALL set the owner of the task to the plugin's name and never take it from the plugin. The host SHALL show the label as one line of at most 40 cells, with each control and format character shown as a space, and SHALL refuse a label with nothing left to show.

#### Scenario: The owner is the plugin's name
- **WHEN** a plugin submits a task whose label names another owner
- **THEN** the task is listed under the plugin's name

#### Scenario: A label is cleaned and cut
- **WHEN** a plugin submits a label with control characters, format characters, or more than 40 cells
- **THEN** the task is listed with a one-line label of at most 40 cells with those characters shown as spaces

#### Scenario: An empty label is refused
- **WHEN** a plugin submits a task with an empty label
- **THEN** the request fails with "A task needs a label" and no task is submitted

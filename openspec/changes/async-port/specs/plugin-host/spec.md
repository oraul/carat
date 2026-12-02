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

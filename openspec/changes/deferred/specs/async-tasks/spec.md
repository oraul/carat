## ADDED Requirements

### Requirement: A task can park until a handle is writable
The async port SHALL park a task until a handle can be written, as it parks one until a handle can be read, and a write to a full socket from a task SHALL park the task there with no turn of the loop spent on it. Outside a task the wait SHALL return at once, so a write outside a task does not hang.

#### Scenario: A full socket parks the writing task
- **WHEN** a task writes a frame to a socket whose buffer is full
- **THEN** the task waits until the socket is writable and the loop makes no zero-wait turn for it

#### Scenario: A wait for a writable handle outside a task returns
- **WHEN** a handle is waited on for writing outside any task
- **THEN** the wait returns at once

### Requirement: A failed background task is told once
A background task that fails SHALL raise one error notification, `<task> failed: <first line of the reason>` (`A background task failed: ...` when the task has no label), kept in `:messages`, once per task until `:tasks` is opened and never twice with the same text. A task whose own surface already reports its failure (a plugin task, the container list) SHALL raise none. Nothing in the chrome counts background tasks.

#### Scenario: A failed task raises one error notification
- **WHEN** a labelled background task fails with a reason of several lines
- **THEN** one error notification reads the label, the word failed, and the first line of the reason, and `:messages` keeps it

#### Scenario: A task that reported its own failure raises none
- **WHEN** a plugin task or the container list fails and reports it itself
- **THEN** no notification of the runner appears

#### Scenario: The same failure is not told twice
- **WHEN** a second task fails with the same text before `:tasks` is opened
- **THEN** no second notification appears

### Requirement: The tasks command lists the background work
`:tasks` SHALL list the last 5 failures with their age, the running tasks with their age, and the slowest step of the session with its task label, as a listing like `:messages` with the hit-enter prompt; the editor's idle work is never listed as running; an empty section is left out and nothing at all reads `No background tasks` on the message row; `:tasks clear` forgets the failures and the slowest step; the command has a description, so the palette lists it.

#### Scenario: The tasks command lists the failures, the running tasks, and the slowest step
- **WHEN** a task failed, another runs, and a step ran past the limit, and `:tasks` is run
- **THEN** a listing shows a Failed, a Running, and a Slowest step section, each row with its label, its age or duration, and its detail

#### Scenario: No background work reads as a message
- **WHEN** `:tasks` is run with no failure, no running task, and no slow step
- **THEN** the message row reads `No background tasks`

#### Scenario: Clear forgets the failures and the slowest step
- **WHEN** `:tasks clear` is run
- **THEN** a later `:tasks` lists neither the failures nor the slowest step

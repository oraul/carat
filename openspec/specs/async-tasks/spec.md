# async-tasks Specification

## Purpose

TBD - created by archiving change async-port. Update Purpose after archive.

## Requirements

### Requirement: Async work runs behind one port and never blocks the editor thread
Carat's async work SHALL run behind one async port: a caller submits a task, may cancel it, and has its result applied on the editor thread. The port's first adapter SHALL be a cooperative fiber runner that runs each task as a fiber on the editor thread and waits on `IO.select`, with no fiber scheduler. A task SHALL never make a blocking call directly: it yields to the loop, parks until a handle is readable, reads to the end of a pipe without blocking, or sleeps on a timer the loop wakes.

#### Scenario: Git is read through a pipe while the loop keeps turning
- **WHEN** a task reads the output of git log through a pipe while a CPU task cut into chunks passes between its reads
- **THEN** the task ends with the whole output and the longest gap between two turns of the loop is under the bound the test states

#### Scenario: A key ends the wait
- **WHEN** the loop's tick waits on the parked handles and the terminal's input receives a key
- **THEN** the wait ends and the key is handled as before

### Requirement: A task that never yields is caught
A tick SHALL report a task whose resume ran past a limit without yielding, so a task that blocks the editor thread is found.

#### Scenario: An overrun is reported
- **WHEN** a task runs a loop with no yield past the limit
- **THEN** the tick that resumed it reports the overrun

### Requirement: A cancelled task delivers no result
Cancelling a task SHALL stop it before its next resume and SHALL apply no result of it, whether it waits on a handle, on a timer, or is ready.

#### Scenario: Cancel before the result
- **WHEN** a task is cancelled while it waits for a handle and the handle becomes readable
- **THEN** no result is applied and the task is not resumed

# Deferred

Sprint tasks a delivery did not finish, each with its whole entry.

## Close the backlog entries left on removed v1 code

- From: the review of the v1 removal, 2026-11-30
- Source: the code review of chore/remove-workflow-v1
- Heading: Close the backlog entries left on removed v1 code
- Where: the kept files under `docs/backlog/`, such as `docs/backlog/tools/gates.sh.md`, whose entries name only code the v1 removal deleted, and the entries that name the v1 agent files `.claude/agents/contributor.md`, `planner.md`, `merger.md`, or `runner.md` by line, now the four agent files the rename reused, whose lines they no longer match, and the entries about the read, close, merger, and runner profiles of `tools/agent_guard.sh` and the `write`, `message`, and `wait` steps of `tools/open_pr.sh`, which the trim-guard-rename-workflow change removed
- Accepted when: no kept backlog entry's only location is removed v1 code, each one closed as gone with the removal named
- Entry: the v1 removal deleted the backlog files of removed files but left entries in kept backlog files whose only location is removed v1 code (backlog entries whose only location is removed v1 code), such as the duplicate INSTRUCTION_RECORDS_RE; the planner closes them as gone when it next plans from the backlog.

## Keep the runner's git off global configuration

- From: the review of the v1 removal, 2026-11-30
- Source: the code review of chore/remove-workflow-v1
- Heading: Keep the runner's git off global configuration
- Where: the fetch, merge, commit, and push commands of `.claude/workflows/deliver.js`, the outcome commit after verify, which no origin gate precedes, and the runner profile of `tools/workflow_guard.sh`
- Accepted when: a hooks path or an insteadOf in the global or system configuration acts on none of the runner's git commands, and the push still authenticates
- Entry: the gates read no global or system configuration, but the runner's own git commands do, so branch code run by the checks that writes a hooks path there could act on the fetch or the commit; every runner git command had this before the v1 removal, and the fix must keep the push's credentials and pass the runner's guard, which refuses a hooks path on the command line.

## Stop when the merger reports a conflict on a main already merged

- From: the review of the v1 removal, 2026-11-30
- Source: the code review of chore/remove-workflow-v1
- Heading: Stop when the merger reports a conflict on a main already merged
- Where: the merge of main in `.claude/workflows/deliver.js`, after the merge gates
- Accepted when: a conflict reported while origin/main is already an ancestor of HEAD stops the run with that reason, asking no contributor and pushing nothing again, with a flow2 scenario for it
- Entry: the merge of main then has nothing to commit, so its commit fails and the contributor is asked to resolve a conflict that does not exist; treating it as success instead pushes the same head into the same conflict until the ship limit.

## Park SocketChannel's write on a writable socket

- From: the review of the async port, 2026-12-03, decided by the user
- Source: task 18.3 of the async-port change
- Heading: Park SocketChannel's write on a writable socket
- Where: `write_frame` in `carat/drivers/socket_channel.rb`, and the `AsyncPort` and `FiberRunner` (`carat/drivers/fiber_runner.rb`), which lack a method that parks until a handle is writable
- Accepted when: writing a frame to a full socket parks the task until the socket is writable, a zero-wait turn per loop in a task and a hang outside one both gone, with a test over a socket pair whose buffer is full
- Entry: `write_frame` spins on a full socket, a zero-wait tick per turn inside a task and a hang outside one; the debugger sprint gives SocketChannel its first caller, so it matters then, and the fix needs a writable park (`wait_writable`) on the port that the port lacks.

## Inject the clock into AnsiTerminal

- From: the review of the async port, 2026-12-03, decided by the user
- Source: task 12.7 of the async-port change
- Heading: Inject the clock into AnsiTerminal
- Where: the monotonic clock read of `carat/drivers/ansi_terminal.rb` and `test/drivers_ansi_terminal_clock.rb`
- Accepted when: AnsiTerminal takes a `ClockPort` as `ProcessRunner` does, and its test advances a fake clock instead of sleeping 0.3 seconds
- Entry: AnsiTerminal reads `Process.clock_gettime` itself, so the test of the held reply waits real time; `ProcessRunner` takes an injected `ClockPort`.

## Drop a key typed while the terminal's reply start is held

- From: the review of the async port, 2026-12-03, decided by the user
- Source: task 12.8 of the async-port change
- Heading: Drop a key typed while the terminal's reply start is held
- Where: the held reply of `carat/drivers/ansi_terminal.rb` (`REPLY_SECONDS`) and `test/drivers_ansi_terminal_held_key.rb`
- Accepted when: a key typed while the start of the terminal's background reply is held reaches the editor at once and is not joined to the reply, with a test
- Entry: pre-existing, not caused by the async port: a key typed while the start of the terminal's reply is held joins it, and the drop waits for the idle timeout.

## Show the runner's counters and the running tasks

- From: the review of the async port, 2026-12-03, decided by the user
- Source: tasks 15.7 and 17.3 of the async-port change
- Heading: Show the runner's counters and the running tasks
- Where: `failures`, `overruns`, and `overrun` of `carat/drivers/fiber_runner.rb`, what the editor shows (`docs/design.md`), and `test/drivers_fiber_runner_surface.rb`
- Accepted when: the user is shown what the runner counts (failed tasks, steps past 50 ms) in the place `docs/design.md` names, with the port's table, its doubles, and the design changed with it, or the counters are removed; decided with the running-task count the user decides separately
- Entry: the runner counts failed tasks and overruns but the editor never shows them; what the editor shows is a design choice, overlapping the count of running tasks.

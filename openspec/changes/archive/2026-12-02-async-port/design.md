# Design

## Context

The sprint file `docs/sprints/sprint.20261202T105008Z.md` has nine tasks in the user's order: `async-architecture`, `background-spike`, `idle-scheduler`, `plugin-tasks`, `task-programs`, `git-signs-tasks`, `finder-streaming`, `program-jobs`, `socket-probe`. The first comes from the user's request alone, the other eight leave Pool item 8 of `docs/queue-feature.md`, which keeps its `debug-*` items. Each later task uses the port the second builds.

## Decisions

- Eight themes, in the sprint's order, the fifth holding groups 5 and 6 (the program task and git's signs, which uses it): (1) the architecture text, (2) the port and the runner, (3) the idle scheduler, (4) the plugin tasks, (5) the programs and git's signs, (6) the finder's stream, (7) the jobs, (8) the socket probe. A start applies one theme.
- The port is `AsyncPort` in `carat/ports/`, rank 1, with a double beside the drivers; `FiberRunner` in `carat/drivers/` is its first adapter and the only place that names `Fiber` and `IO.select` for tasks. Use cases and plugins hold the port, never the runner. A task never makes a blocking call directly: it calls `pass`, `wait_readable`, `read_all`, or `sleep`, which park its fiber.
- No fiber scheduler: Spinel supports none, `Fiber.scheduler` is always nil, so the runner is carat's own, ticked by the main loop. `tick(timeout)` resumes ready fibers and due timers, then waits on `IO.select` on the parked handles and the terminal's input, or sleeps when no handle waits, for at most the timeout or the next timer. A key therefore ends the wait as before.
- A task that never yields blocks the editor thread, which cooperative fibers cannot prevent: `tick` times each resume and reports an overrun, and the limit is documented beside the port in `docs/architecture.md` section 8.4. This is decided in task 2.6 once the runner exists.
- The results of a task are applied on the editor thread, in `tick`, never from another thread, so no use case needs a lock. A cancelled task never delivers a result.
- Tests of the document and tool tasks are groups of `tools/async_port_test.sh`, each task its own group, written to fail before the text exists. Tasks on carat code use `make test-one` on their own test file, so no command repeats. The runner's tests use real pipes and the clock, with bounds stated in the test; the git test skips nothing, `git` being a requirement of the repository.
- `docs/architecture.md` is at its byte budget in `tools/docs_lint.sh` (88,053 of 88,064), so the new text is paid for by trimming words elsewhere in the document (the finished roadmap's spike paragraph first), never by raising the budget.
- Section 6's port table gets the `AsyncPort` row with the class in task 2.1, not in task 1.1, because `lint` compares the table with `carat/ports/` method by method and the methods are decided there; section 3 names the port in task 1.1.
- Plugin API 2.18 adds one request to submit a task and one to cancel it (task 4); a plugin still requires only `carat/plugin_api.rb`. A plugin's tasks end when it is deactivated, with no result delivered.
- `socket-probe` records what Spinel at the pin compiles and refuses of the socket library with the reduced probe, so `debug-channel` knows whether it can use a socket or must use pipes.

- Every task carries an owner and a one-line label, and the port records its start time and lists the running tasks. A later running count, a task list, or a notice can then say "git signs" or "grep" without another plugin API version. The label is part of API 2.18 because 2.18 has not shipped; the owner of a plugin's task is the plugin's name, set by the host, so a plugin cannot pose as another owner, and its label is untrusted text cut to one line.

## Risks

- A runner test that bounds a gap in milliseconds can fail on a loaded machine: the bound is stated in the test and set several times above the scratch proof's 19.9 ms.
- Fibers and `Process.wait` on Spinel: `docs/spinel-notes.md` records that a wait inside a fiber waits in place; a program task reaps its child by polling `Process.wait` with `WNOHANG`, never a blocking wait.

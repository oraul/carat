# Proposal: the async port and its fiber runner

## Why

The user asked on 2026-12-02 for carat's async work to run behind one async port, its first adapter a cooperative fiber runner on `IO.select`. Today carat has no way to wait without blocking the editor thread: a plugin's program runs through a blocking capture of up to 2 seconds, the grep picker reads every file before its first frame, and git's signs wait on git. Spinel supports no fiber scheduler (`Fiber.scheduler` is always nil) and has no Ractor runtime, so the shape was proven by a scratch program on Spinel at the pinned commit: a fiber per task, a loop turn that resumes the ready fibers and waits on `IO.select`, 300 lines of `git log` read in 17 ms while a CPU task cut into chunks ran, the longest gap between loop turns 19.9 ms.

## What Changes

- Record the decision in `docs/architecture.md`: sections 1, 2.1, 3, 8.4, and 13 name the async port (submit a task, cancel it, a result applied on the editor thread), the fiber runner as its first adapter, a thread adapter or a Ractor adapter allowed later behind the same port, and the rule that a task never makes a blocking call directly (sprint task 1).
- Build `AsyncPort` and its `FiberRunner` driver (`spawn`, `pass`, `wait_readable`, `read_all`, `sleep`, `tick`, `cancel`, a result applied on the editor thread), a test of git through a pipe while the loop keeps turning, a task that never yields caught, and the main loop calling `tick` in place of its wait (sprint task 2).
- Run the idle work as tasks between keys (3), let a plugin submit and cancel a task through the host as API 2.18 (4), run a program as a task whose output is read without blocking (5), ask git for the signs as tasks (6), stream the grep picker's reads (7), run long programs as cancellable jobs (8), and probe a socket read through the port on Spinel (9).

## Out of scope

- A thread adapter or a Ractor adapter: allowed later behind the same port, built by no task here.
- The debugger items left on Pool item 8 of `docs/queue-feature.md` (`debug-*`); `socket-probe` only tells `debug-channel` whether a socket or a pipe can carry its channel.
- The feature hold of 2026-11-23 for other sprints.

## Docs left unchanged

- CLAUDE.md: unchanged, no hard rule, workflow step, or command of the process changes.
- docs/conventions.md: unchanged unless a task adds a make target; the stack rules stay (no gems, no `IO.popen`).
- docs/workflow.md: unchanged.

## Impact

- `docs/architecture.md`, `docs/spinel-notes.md`, `docs/plugins.md`, `docs/codebase-map.md`, `carat/ports/`, `carat/drivers/`, `carat/adapters/input_controller.rb`, `carat/plugin_api.rb`, `carat/use_cases/plugins/`, `carat/plugins/git_signs/`, `carat/plugins/finder/`, `test/`, `tools/async_port_test.sh`.
- Delta specs for `async-tasks` (new), `plugin-host`, `git-status`, and `file-finder`.

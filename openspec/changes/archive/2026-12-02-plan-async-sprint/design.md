# Design

## Context

Eight of the nine tasks are names on Pool item 8 of `docs/queue-feature.md`, with no backlog entry folded into them; their scope comes from the user's request of 2026-12-02 and from the code they touch. The ninth, `async-architecture`, comes from the request alone. The proof of concept the request cites (a fiber runner on Spinel at the pinned commit reading 300 lines of git log in 17 ms during a chunked CPU task, the longest gap between loop turns 19.9 ms) sets the shape of `background-spike`.

## Decisions

- One sprint, no split, nine tasks in the user's order, as the request says: the architecture decision first, then the port and its fiber runner, then each item that uses the port.
- The port's contract is submit a task, cancel it, and results applied on the editor thread; its first adapter is a cooperative fiber runner (spawn, pass, wait_readable, read_all, sleep, tick) on `IO.select` with no fiber scheduler. A thread or a Ractor adapter may come later behind the same port; tasks never make a blocking call directly.
- The main loop's current wait (`InputController#pump` calling `AnsiTerminal#read_key`, which waits on `IO.select` on the terminal alone) is replaced by the runner's tick, with the terminal's input among the handles tick waits on, so a key still ends the wait.
- Each later task's Accepted when names rows that fail before the fix and keep today's behavior passing: run_program's limits for `task-programs`, the stalled-HEAD rule for `git-signs-tasks`, the per-key bound and safe rows for `finder-streaming`.
- Only the eight async items leave Pool item 8; the `debug-*` items stay, and the line is renamed Debugger with a pointer to the sprint.
- The two grep backlog headings `finder-streaming` answers stay in the backlog: the request names only the queue items, so the sprint cites them in Where and the delivery closes them.

## Risks

- The Spinel bump sprint (`docs/sprints/sprint.20261202T094742Z.md`) also edits the concurrency sections of `docs/architecture.md` and states that carat's concurrency stays threads and queues; this sprint lands after it, and `async-architecture` revises that text to record the port, so the two must not deliver in parallel.
- A task that never yields blocks the editor under a cooperative runner; `background-spike` must catch it or document the limit beside the port.
- Spinel's socket support at the pin is unknown; `socket-probe` records what compiles, and the debugger's channel falls back to pipes when sockets do not.

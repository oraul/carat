feat(async): add the async port and its fiber runner

## Summary

Adds one async port and its first adapter, a cooperative fiber runner on IO.select that the main loop ticks in place of its wait, and moves the editor's idle work, plugin programs, git's signs, and the grep picker's reads onto it. The editor thread no longer blocks on a program, on git, or on reading every file before the first frame, and Spinel has no fiber scheduler or Ractor runtime, so the runner is carat's own and a thread or Ractor adapter may come later behind the same port.

---

## Changes

- Add Ports::AsyncPort (submit, cancel, a result applied on the editor thread, the running tasks with owner, label, and start time) and Drivers::FiberRunner (spawn, pass, wait_readable, read_all, sleep, tick, cancel), which catches a task that raised or never yields and is ticked by the main loop with the terminal's input among the handles it waits on.
- Run the editor's idle work as tasks in slices between keys, never while a key waits, and cancel every running task when the assembly closes so no child is left behind.
- Add API 2.18 so a plugin submits a task with a label and cancels it through the host, the owner set to the plugin's name, its result delivered on the editor thread, its tasks cancelled when it is deactivated or disabled, and at most 16 at once.
- Run a program as a task read without blocking, with the same answers as run_program (64 KiB, killed at 2 seconds, cannot run, UTF-8 only, trusted roots), its child killed and reaped on cancel or past the limit.
- Add program jobs for output past 2 seconds, lines in order cut at 64 KiB, stopped with TERM then KILL, and a socket channel probed on Spinel, with what the pin compiles and refuses recorded in docs/spinel-notes.md.
- Change git signs to ask git as tasks, so keys and frames go on while git runs, an answer for a buffer changed or closed since is dropped, and an ask the host had no room for waits until a task ends.
- Change the grep picker to draw its first frame before its files are read, grow its rows as files arrive with a mark on the count, filter what has arrived, and cancel the load on close.
- Fix the terminal reading so an early tick no longer turns the first byte of an arrow key into a lone Escape or cuts short the held start of the terminal's reply.
- Record the decision in docs/architecture.md (sections 1, 2.1, 3, 6, 8.4, and 13, which rejected async with fibers), the API in docs/plugins.md, the files in docs/codebase-map.md, and the change's specs under openspec.

---

## Testing

- Run sh tools/gates.sh static, all gates pass: trailer on 203 commits, content, snapshots, docs, scenarios, cases, and attribution.
- Run each task's own test red before its fix and green after, the confirmed tasks recorded by the workflow's tdd step.
- Run the security review and the code review over 12 review rounds, each finding added to the change's tasks as a task with its own red test or closed with its reason, and the last round, whose two findings repeated closed ones or described paths no code takes, left no open finding.

---

## Notes

The review findings the user decided to keep as is or to set aside are listed at the end of the archived tasks, and the set-aside ones are in docs/sprints/deferred.md, among them the socket channel's write on a full socket, which matters once the debugger sprint gives it a caller. Program jobs and the socket channel have no production caller yet because the sprint asks for them as the base of the git and debugger sprints, and the thread and Ractor adapters are built by no task here. The squash merge replaces six branch commit subjects longer than 72 characters with the title.

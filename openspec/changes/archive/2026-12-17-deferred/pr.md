chore(deferred): add failure notice and :tasks, close deferred gaps

## Summary

Delivers the deferred plan: a background task that fails now raises one error notification, a new :tasks command lists the background work on demand, and the workflow, terminal, socket, and guard gaps that earlier deliveries set aside are closed. The runner's failure and overrun counts had no surface and the plan's other seven tasks were open, so this empties the deferred sprint except for one new entry; the user chose option A for the counters ("Notice once, then :tasks") on 2026-12-09.

---

## Changes

- Add the failure notice: AsyncPort take_failure answers the first failure of a task as one cleaned line, and the input controller raises one error notification once per task until :tasks is opened, never twice with the same text, and none when the task's owner already told the user (AsyncTask crashed, true in PluginTask and ContainerListing).
- Add :tasks and :tasks clear as a second command of MessagesCommandHandler, listing the last 5 failures, the running tasks, and the session's slowest step from the on-demand AsyncPort report, with the rule in docs/design.md and a row in docs/compatibility.md.
- Remove the runner's failure and overrun counts and their readers; the per-tick overrun stays for the tests and the bench.
- Make AnsiTerminal take a ClockPort so the held reply ages by an injected clock, and let a key typed while the start of the terminal's reply is held reach the editor at once.
- Add wait_writable to the async port, the fiber runner, and ManualAsync, so SocketChannel parks on a full socket and a write outside a task no longer hangs.
- Strengthen the contributor guard so it refuses a write onto build, build/workflow, build/workflow/NAME, tmp, and tmp/.deliver-NAME, and say so in docs/workflow.md.
- Fix the delivery workflow: the runner's git ignores the global and system configuration, a conflict reported while main is already merged stops the run, and the settled check's end line carries the count of missing titles.
- Document the AsyncPort rows and one Concurrency bullet in docs/architecture.md within its byte budget, state the final rules in the archived workflow-fixes proposal, and archive this change.
- Apply the review findings as tasks: round-up edges of the age and duration text, the once-per-task rule, a test that read the wrong task, a lost MainLoop clause, and two badly rewrapped header comments.

---

## Testing

- Run the tdd proof on every task pair of the change in a throwaway worktree, each test failing before its fix and passing after, run exit 0.
- Run make test while applying the tasks, 437 of 437 pass at Spinel pin 22c7b3d3, taken beside other builds on the same machine.
- Run make bench-budget while applying the tasks, every scenario under its budget, the grep scenario at 527.5 objects per key against 528.
- Run tools/load_budget.sh check, no row raised and the new tests' own rows added, and the escape ratchet kept.
- Run the security review of the diff, its round 1 finding on the guard closed by task 8.1, with no open finding at the final head.
- Run the code review of the diff, its findings of rounds 1 to 4 closed by tasks 8.2 to 8.4, 10.1, 11.1, 12.1, and 12.2, with no open finding at the final head.

---

## Notes

The change keeps skip_specs and carries no delta spec because the plans-into-changes rows pin it for a moved plan, so the behavior is held by the tests, docs/design.md, docs/architecture.md, and docs/compatibility.md. Carat use_cases/plugins was left to the parallel use-case-readers-plugins change except the one edit the user allowed, the crashed method of PluginTask. A first build of :tasks as a file of its own read one file short of 49 rows of the load budget, so it is served from messages_command_handler.rb and no row is raised. The one entry left in docs/deferred.md is "Accept a settled title that carries its finding", recorded and not fixed here; the larger merger-guard change is not taken here. The branch is named chore/deferred so that docs-lint reads the change from it.

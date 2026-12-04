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

## Count the missing titles in the settled check's end line

- From: the review of workflow-fixes 2026-12-03
- Source: task 15.1 of the workflow-fixes change
- Heading: Count the missing titles in the settled check's end line
- Where: the settled check of `.claude/workflows/deliver.js` (the awk program and the parse of its output) and its flow2 scenarios
- Accepted when: the awk program prints the count of missing titles in its end line (`settled check end M`), `deliver.js` treats every title as missing unless exactly M `missing` lines were parsed, and a flow2 scenario with about 350 padded titles whose output passes 4000 characters stops on the real open finding
- Entry: the runner returns only the last 4000 characters of a command's output, and the awk program prints one `missing N` line per title it cannot find; a reviewer that pads `settled` with many copies of a 12-character title pushes the early `missing` lines out of the tail while `settled check end` stays, so a real open finding passes as settled; task 15.1 closed the long-title form only; a cap on `closed.length` or a deduplicated `long` before the call is the alternative fix (severity medium).

## Refuse the removal of a message file's parent directory

- From: the review of workflow-fixes 2026-12-03
- Source: task 16.1 of the workflow-fixes change
- Heading: Refuse the removal of a message file's parent directory
- Where: `message_file` in `tools/agent_guard.sh`, its test rows, and `docs/workflow.md` line 51
- Accepted when: the contributor profile also refuses a write target that is build, build/workflow, or build/workflow/NAME, at the project top or under tmp/.deliver-NAME, written or real, the way LOCAL_SETTINGS covers the .claude directory itself, with message-write rows for `rm -r` and `mv` onto build/workflow/NAME
- Entry: `message_file` refuses only a path ending in build/workflow/NAME/message, so an agent with the contributor profile can write its own message in another directory and swap that directory in with `rm -r` then `mv` between the merger guard's cmp and the read of the file; `docs/workflow.md` claims the profile refuses every write of that message file so nothing can change it (severity low); a change to `tools/agent_guard.sh` needs the user's decision.

## Align the workflow-fixes proposal with the final rules

- From: the review of workflow-fixes 2026-12-03
- Source: tasks 12.4 and 16.1 of the workflow-fixes change
- Heading: Align the workflow-fixes proposal with the final rules
- Where: `openspec/changes/workflow-fixes/proposal.md` (the Out of scope bullet on `tools/agent_guard.sh` and the task 2 bullet on `settled`)
- Accepted when: the Out of scope bullet excludes only `tools/gates.sh` and `tools/scan_text.sh` and notes that the change to `tools/agent_guard.sh` of task 16.1 only strengthens it, and the task 2 bullet states the 12.4 rule: only a ticked [review] task with a test proof (or a dup-of one), or a title in args.decided, settles a finding
- Entry: the proposal still says no change to `tools/agent_guard.sh` although task 16.1 adds `message_file`, and it still describes `settled` as findings closed as a task with its reason or decided by the user (severity advisory).

## Contributor guard refuses the GROUP make variable that the generators now take

- From: the review of architecture-map 2026-12-04, round 1.1 (severity medium)
- Source: task 5.6 of the architecture-map change
- Heading: Contributor guard refuses the GROUP make variable that the generators now take
- Where: `MAKE_VARS` and `make_var()` of `tools/agent_guard.sh` (line 84), the guard case at line 606 of `tools/tools_test.sh`, and the `guard-group` group of `tools/architecture_map_test.sh`
- Accepted when: `MAKE_VARS` admits GROUP and no longer AREA, the guard case of `tools/tools_test.sh` takes `GROUP="Ex commands and files"`, a case holds a GROUP value with spaces passing the guard, and `sh tools/architecture_map_test.sh guard-group` passes, after which `guard-group` joins the default groups of that script and its `expect` row joins `tools/tools_test.sh`
- Entry: the architecture-map change renamed the generator variable from AREA to GROUP in the Makefile, `tools/new.sh`, `docs/examples.md`, and the README, but the contributor profile admits only the variables of MAKE_VARS, so `make new-use-case NAME=x GROUP='Windows tabs and buffers'` is refused with "refuse the make variable GROUP" while the AREA form no longer works either, and nothing notices because `tools/tools_test.sh` still runs the guard case with AREA=12; the like-for-like fix is to put GROUP in MAKE_VARS in place of AREA and update those cases, no new reach. The orchestrating session decided and approved it on 2026-12-04, but the permission system refused the edit to `tools/agent_guard.sh` and that refusal stands, so the user decides in the morning. The red test is already committed as the `guard-group` group, run only when named.

## The contributor agent still says the map gives the area of each file

- From: the review of architecture-map 2026-12-04, round 1.1 (severity advisory)
- Source: task 5.7 of the architecture-map change
- Heading: The contributor agent still says the map gives the area of each file
- Where: line 32 of `.claude/agents/contributor.md`
- Accepted when: the line reads "`docs/codebase-map.md`: the group of each file, and the Rules line naming what applies there", that one word alone changing and nothing else in the file
- Entry: the map is now layers and context groups with no areas, so the word "area" in the contributor agent's reading list is stale; the like-for-like fix is one word, "area" to "group". The orchestrating session decided and approved it on 2026-12-04, but the edit lies under `.claude/` and the permission system refused the guard edit of the same round, so the user decides in the morning. The red test is the `agent-wording` group of `tools/architecture_map_test.sh`, run only when named; once the word changes it joins the default groups.

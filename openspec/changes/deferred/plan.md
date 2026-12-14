# Sprint 20261203T220602Z

Decisions: the user's request of 2026-12-03 plans four sprints, one sprint file each, all four confirmed as written, no merge, no drop, delivered after the facet sprint (docs/sprints/sprint.20261202T093540Z.md) and the git sprint (docs/sprints/sprint.20261202T134859Z.md) in this order: security and guards (docs/sprints/sprint.20261203T220600Z.md), features (docs/sprints/sprint.20261203T220601Z.md), deferred (this file), containers (docs/sprints/sprint.20261203T220603Z.md); this sprint holds every entry of docs/sprints/deferred.md, its 10 sections, each moved here whole and the list left empty, as 7 tasks, grouped where they touch the same file: the three entries on .claude/workflows/deliver.js in task 2, the two on the held reply of carat/drivers/ansi_terminal.rb in task 3; the SocketChannel write and the runner's counters both touch carat/drivers/fiber_runner.rb but stay two tasks, since the counters wait on the user's choice of what the editor shows and the write does not; checked at HEAD (f8e8145), none of the 10 entries names only removed v1 code, so none is closed as such, and task 1 closes the backlog entries that do; task 5's change to tools/agent_guard.sh, which the deferred entry says needs the user's decision, is planned by this request and lands after the security sprint's two guard edits, one guard edit at a time; task 7 edits the workflow-fixes proposal, archived since the entry was written, at its archived path; the features sprint's background-theme changes the same held reply before task 3; the user's council items A, B, D to H stay out and the debugger items stay in the feature Pool.

## Task 1: Close the backlog entries left on removed v1 code

- Source: docs/sprints/deferred.md, "Close the backlog entries left on removed v1 code"
- Heading: Close the backlog entries left on removed v1 code
- Where: the kept files under docs/backlog/ outside docs/backlog/tools/, outside the thirty backlog files sweeps two to four (docs/sprints/sprint.20261204T215000Z.md, docs/sprints/sprint.20261204T215001Z.md, docs/sprints/sprint.20261204T215002Z.md) moved whole (narrowed by the user's requests of 2026-12-04 for those sweeps, which close their own v1 entries), and outside the ten backlog files the sweep sprint, docs/sprints/sprint.20261204T002453Z.md, moved whole (narrowed by the user's request of 2026-12-04: docs/backlog/docs/codebase-map.md.md, carat/adapters/json_rpc_language_gateway.rb.md, _general.md, Makefile.md, docs/architecture.md.md, carat/use_cases/handle_key.rb.md, CLAUDE.md.md, carat/domain/keymap.rb.md, carat/domain/buffer_list.rb.md, and bench/run.sh.md, whose v1 entries that sprint closes as gone before this one delivers; by the user's request of 2026-12-04 for folder sweeps: the 235 backlog files the three folder sweeps, docs/sprints/sprint.20261204T221834Z.md, docs/sprints/sprint.20261204T221835Z.md, and docs/sprints/sprint.20261204T221836Z.md, moved whole, each sweep closing its own v1 entries as gone; and by the user's request of 2026-12-03: the tools part, docs/backlog/tools/gates.sh.md and docs/backlog/tools/agent_guard.sh.md among its files, with the close, merger, and runner profile entries, run_state.sh and lane entries, and the duplicate INSTRUCTION_RECORDS_RE, is done by the tools sprint, docs/sprints/sprint.20261203T225535Z.md, which moved all 236 entries of those 16 files and delivers before this one), whose entries name only code the v1 removal (2573b13) or the trim-guard-rename-workflow change deleted; the entries naming .claude/agents/contributor.md, planner.md, merger.md, or runner.md by a v1 line; tools/docs_lint.sh:74 (RETIRED_V1, the retired paths the backlog may still name)
- Accepted when: no kept backlog entry outside docs/backlog/tools/, the sweep sprint's ten files, the thirty files of sweeps two to four, and the folder sweeps' files has removed v1 code as its only location: each such entry is deleted from its backlog file and listed, with its heading and the removal that took its code, in the change's design; an entry that also names kept code keeps only that part; `make docs-lint` passes, and a row of the delivery's tools test (or a scripted check in the design) finds no kept entry whose every backticked or Location path is a RETIRED_V1 path
- Entry: the deferred entry, whole, as docs/sprints/deferred.md held it:
  ## Close the backlog entries left on removed v1 code

  - From: the review of the v1 removal, 2026-11-30
  - Source: the code review of chore/remove-workflow-v1
  - Heading: Close the backlog entries left on removed v1 code
  - Where: the kept files under `docs/backlog/`, such as `docs/backlog/tools/gates.sh.md`, whose entries name only code the v1 removal deleted, and the entries that name the v1 agent files `.claude/agents/contributor.md`, `planner.md`, `merger.md`, or `runner.md` by line, now the four agent files the rename reused, whose lines they no longer match, and the entries about the read, close, merger, and runner profiles of `tools/agent_guard.sh` and the `write`, `message`, and `wait` steps of `tools/open_pr.sh`, which the trim-guard-rename-workflow change removed
  - Accepted when: no kept backlog entry's only location is removed v1 code, each one closed as gone with the removal named
  - Entry: the v1 removal deleted the backlog files of removed files but left entries in kept backlog files whose only location is removed v1 code (backlog entries whose only location is removed v1 code), such as the duplicate INSTRUCTION_RECORDS_RE; the planner closes them as gone when it next plans from the backlog.

## Task 2: The runner's git, the merger's conflict on a merged main, and the settled check's count

- Source: docs/sprints/deferred.md, "Keep the runner's git off global configuration", "Stop when the merger reports a conflict on a main already merged", and "Count the missing titles in the settled check's end line"
- Heading: Keep the runner's git off global configuration; Stop when the merger reports a conflict on a main already merged; Count the missing titles in the settled check's end line
- Where: .claude/workflows/deliver.js: the fetch, merge, commit, and push commands of the runner, and the outcome commit after verify; the merge of main after the merge gates; :219 (SETTLED_AWK, which prints `missing N` per title and `settled check end`) and :263 to :269 (its parse); tools/workflow_guard.sh:128 (the runner profile, which refuses a hooks path on the command line); tools/workflow_test.sh (the flow2 scenarios)
- Accepted when: tools/workflow_test.sh rows that fail before the fix: a hooks path or an insteadOf in a global or system configuration acts on none of the runner's git commands, the push still authenticating and the runner's guard still passing; a conflict reported while origin/main is already an ancestor of HEAD stops the run with that reason, asking no contributor and pushing nothing again, with a flow2 scenario; the awk program's end line carries the count (`settled check end M`), deliver.js treats every title as missing unless exactly M `missing` lines were parsed, and a flow2 scenario with about 350 padded titles whose output passes 4000 characters stops on the real open finding; `make check-stage S=tools-test` passes
- Entry: the deferred entry, whole, as docs/sprints/deferred.md held it:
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
  ## Count the missing titles in the settled check's end line

  - From: the review of workflow-fixes 2026-12-03
  - Source: task 15.1 of the workflow-fixes change
  - Heading: Count the missing titles in the settled check's end line
  - Where: the settled check of `.claude/workflows/deliver.js` (the awk program and the parse of its output) and its flow2 scenarios
  - Accepted when: the awk program prints the count of missing titles in its end line (`settled check end M`), `deliver.js` treats every title as missing unless exactly M `missing` lines were parsed, and a flow2 scenario with about 350 padded titles whose output passes 4000 characters stops on the real open finding
  - Entry: the runner returns only the last 4000 characters of a command's output, and the awk program prints one `missing N` line per title it cannot find; a reviewer that pads `settled` with many copies of a 12-character title pushes the early `missing` lines out of the tail while `settled check end` stays, so a real open finding passes as settled; task 15.1 closed the long-title form only; a cap on `closed.length` or a deduplicated `long` before the call is the alternative fix (severity medium).

## Task 3: AnsiTerminal takes the clock, and a key typed during a held reply start goes through

- Source: docs/sprints/deferred.md, "Inject the clock into AnsiTerminal" and "Drop a key typed while the terminal's reply start is held"
- Heading: Inject the clock into AnsiTerminal; Drop a key typed while the terminal's reply start is held
- Where: carat/drivers/ansi_terminal.rb:153 (now, Process.clock_gettime read in the driver), :32 (REPLY_SECONDS), :147 (timed_out?), :160 (take_reply, where a key joins the held start); carat/drivers/fiber_runner.rb (FiberRunner takes `clock:`, a ClockPort; carat/drivers/process_runner.rb, which the entry names, reads Process.clock_gettime itself at :130 and :301); carat/ports/clock_port.rb; carat/doubles/manual_clock.rb; bin/carat.rb:28 and :29 (the terminal made before the clock, an order the injection changes); test/drivers_ansi_terminal_clock.rb and test/drivers_ansi_terminal_held_key.rb (new)
- Accepted when: rows that fail before the fix: AnsiTerminal takes a ClockPort as FiberRunner does and its held-reply test advances a ManualClock instead of sleeping 0.3 seconds; a key typed while the start of the background reply is held reaches the editor at once and is not joined to the reply; the driver rows of the features sprint's background-theme held
- Entry: the deferred entry, whole, as docs/sprints/deferred.md held it:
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

## Task 4: SocketChannel's write parks on a writable socket

- Source: docs/sprints/deferred.md, "Park SocketChannel's write on a writable socket"
- Heading: Park SocketChannel's write on a writable socket
- Where: carat/drivers/socket_channel.rb:63 (write_frame, which spins on a full socket); carat/ports/async_port.rb:50 (wait_readable, beside which wait_writable goes); carat/drivers/fiber_runner.rb (the parked handles of tick); carat/doubles/manual_async.rb; docs/architecture.md:216 (the AsyncPort row of the port table)
- Accepted when: rows that fail before the fix: over a socket pair whose buffer is full, a frame written from a task parks it until the socket is writable, with no zero-wait turn per loop, and a write outside a task no longer hangs; the port's table, ManualAsync, and the architecture's AsyncPort row gain wait_writable
- Entry: the deferred entry, whole, as docs/sprints/deferred.md held it:
  ## Park SocketChannel's write on a writable socket

  - From: the review of the async port, 2026-12-03, decided by the user
  - Source: task 18.3 of the async-port change
  - Heading: Park SocketChannel's write on a writable socket
  - Where: `write_frame` in `carat/drivers/socket_channel.rb`, and the `AsyncPort` and `FiberRunner` (`carat/drivers/fiber_runner.rb`), which lack a method that parks until a handle is writable
  - Accepted when: writing a frame to a full socket parks the task until the socket is writable, a zero-wait turn per loop in a task and a hang outside one both gone, with a test over a socket pair whose buffer is full
  - Entry: `write_frame` spins on a full socket, a zero-wait tick per turn inside a task and a hang outside one; the debugger sprint gives SocketChannel its first caller, so it matters then, and the fix needs a writable park (`wait_writable`) on the port that the port lacks.

## Task 5: The guard refuses the removal of a message file's parent directory

- Source: docs/sprints/deferred.md, "Refuse the removal of a message file's parent directory"
- Heading: Refuse the removal of a message file's parent directory
- Where: tools/agent_guard.sh:291 (message_file, which refuses only a path ending in build/workflow/NAME/message) and :308, :316 (its callers); tools/tools_test.sh (the message-write rows); docs/workflow.md:51 (the claim that every write of that file is refused)
- Accepted when: tools/tools_test.sh rows that fail before the fix: the contributor profile refuses a write target that is build, build/workflow, or build/workflow/NAME, at the project top or under tmp/.deliver-NAME, written or real, as LOCAL_SETTINGS covers the .claude directory itself, with message-write rows for `rm -r` and `mv` onto build/workflow/NAME; docs/workflow.md:51 matches; this guard edit lands after the security sprint's two
- Entry: the deferred entry, whole, as docs/sprints/deferred.md held it:
  ## Refuse the removal of a message file's parent directory

  - From: the review of workflow-fixes 2026-12-03
  - Source: task 16.1 of the workflow-fixes change
  - Heading: Refuse the removal of a message file's parent directory
  - Where: `message_file` in `tools/agent_guard.sh`, its test rows, and `docs/workflow.md` line 51
  - Accepted when: the contributor profile also refuses a write target that is build, build/workflow, or build/workflow/NAME, at the project top or under tmp/.deliver-NAME, written or real, the way LOCAL_SETTINGS covers the .claude directory itself, with message-write rows for `rm -r` and `mv` onto build/workflow/NAME
  - Entry: `message_file` refuses only a path ending in build/workflow/NAME/message, so an agent with the contributor profile can write its own message in another directory and swap that directory in with `rm -r` then `mv` between the merger guard's cmp and the read of the file; `docs/workflow.md` claims the profile refuses every write of that message file so nothing can change it (severity low); a change to `tools/agent_guard.sh` needs the user's decision.

## Task 6: The runner's counters are shown, or removed

- Source: docs/sprints/deferred.md, "Show the runner's counters and the running tasks"
- Heading: Show the runner's counters and the running tasks
- Where: carat/drivers/fiber_runner.rb:33 and :35 (failures, overruns), :108 (overrun); carat/ports/async_port.rb:38 (running) and :99 (overrun); docs/design.md (where the editor shows state: the status bar and its slots); carat/adapters/status_bar.rb; test/drivers_fiber_runner_surface.rb (new)
- Accepted when: the delivery asks the user where the runner's counts (failed tasks, steps past 50 ms) and the running-task count are shown, with the design's sections as the options, and records the answer in the change's design; then rows that fail before the fix show them in that place, with the port's table, its doubles, and docs/design.md changed with it; or, on the user's word, the counters are removed with their tests
- Entry: the deferred entry, whole, as docs/sprints/deferred.md held it:
  ## Show the runner's counters and the running tasks

  - From: the review of the async port, 2026-12-03, decided by the user
  - Source: tasks 15.7 and 17.3 of the async-port change
  - Heading: Show the runner's counters and the running tasks
  - Where: `failures`, `overruns`, and `overrun` of `carat/drivers/fiber_runner.rb`, what the editor shows (`docs/design.md`), and `test/drivers_fiber_runner_surface.rb`
  - Accepted when: the user is shown what the runner counts (failed tasks, steps past 50 ms) in the place `docs/design.md` names, with the port's table, its doubles, and the design changed with it, or the counters are removed; decided with the running-task count the user decides separately
  - Entry: the runner counts failed tasks and overruns but the editor never shows them; what the editor shows is a design choice, overlapping the count of running tasks.

## Task 7: The workflow-fixes proposal states the final rules

- Source: docs/sprints/deferred.md, "Align the workflow-fixes proposal with the final rules"
- Heading: Align the workflow-fixes proposal with the final rules
- Where: openspec/changes/archive/2026-12-03-workflow-fixes/proposal.md:32 (the Out of scope bullet on tools/agent_guard.sh) and :12 (the task 2 bullet on `settled`); the entry names openspec/changes/workflow-fixes/proposal.md, archived since
- Accepted when: the Out of scope bullet excludes only tools/gates.sh and tools/scan_text.sh and notes that task 16.1's change to tools/agent_guard.sh only strengthens it, and the task 2 bullet states the 12.4 rule (only a ticked [review] task with a test proof, or a dup-of one, or a title in args.decided, settles a finding), checked by a tools/workflow_test.sh row reading the archived proposal that fails before the edit
- Entry: the deferred entry, whole, as docs/sprints/deferred.md held it:
  ## Align the workflow-fixes proposal with the final rules

  - From: the review of workflow-fixes 2026-12-03
  - Source: tasks 12.4 and 16.1 of the workflow-fixes change
  - Heading: Align the workflow-fixes proposal with the final rules
  - Where: `openspec/changes/workflow-fixes/proposal.md` (the Out of scope bullet on `tools/agent_guard.sh` and the task 2 bullet on `settled`)
  - Accepted when: the Out of scope bullet excludes only `tools/gates.sh` and `tools/scan_text.sh` and notes that the change to `tools/agent_guard.sh` of task 16.1 only strengthens it, and the task 2 bullet states the 12.4 rule: only a ticked [review] task with a test proof (or a dup-of one), or a title in args.decided, settles a finding
  - Entry: the proposal still says no change to `tools/agent_guard.sh` although task 16.1 adds `message_file`, and it still describes `settled` as findings closed as a task with its reason or decided by the user (severity advisory).

# Tasks

## 1. The architecture (sprint task 1, async-architecture)

- [x] 1.1 Record the async port, the fiber runner, and the later thread and Ractor adapters in sections 1, 2.1, 3, 8.4, and 13 of docs/architecture.md, which today rejects async with fibers, trimming the roadmap's spike paragraph to stay in the byte budget [sprint 1] (test: sh tools/async_port_test.sh architecture)

## 2. The port and the fiber runner (sprint task 2, background-spike)

- [x] 2.1 Add Ports::AsyncPort (submit, cancel, a result applied on the editor thread) with its row in the port table of section 6 and a manual double [sprint 2] (test: make test-one T=test/ports_async.rb)
- [x] 2.2 Add Drivers::FiberRunner spawn, pass, and tick, a task run as a fiber and resumed each tick [sprint 2] (test: make test-one T=test/drivers_fiber_runner.rb)
- [x] 2.3 Add wait_readable and read_all over a pipe, read_nonblock with exception: false parking on :wait_readable until end of file [sprint 2] (test: make test-one T=test/drivers_fiber_runner_io.rb)
- [x] 2.4 Add sleep, a timer the loop wakes, and tick waiting on IO.select or sleeping for at most the timeout or the next timer [sprint 2] (test: make test-one T=test/drivers_fiber_runner_timers.rb)
- [x] 2.5 Add cancel and a result applied on the editor thread, a cancelled task never resumed and delivering nothing [sprint 2] (test: make test-one T=test/drivers_fiber_runner_results.rb)
- [x] 2.6 Catch a task that never yields with a tick reporting the overrun, and document the limit beside the port in section 8.4 [sprint 2] (test: make test-one T=test/drivers_fiber_runner_overrun.rb)
- [x] 2.7 Run git through a pipe as a task while a CPU task passes between its reads and the loop keeps turning, the longest gap between turns under a stated bound [sprint 2] (test: make test-one T=test/drivers_fiber_runner_git.rb)
- [x] 2.8 Call tick in place of the main loop's wait, the terminal's input among the handles, so a key ends the wait as before [sprint 2] (test: make test-one T=test/drivers_main_loop.rb)

## 3. The idle scheduler (sprint task 3, idle-scheduler)

- [x] 3.1 Submit the idle work (the services' poll, the arrived answers, the notices, the plugins' first idle) to the async port, run in slices between keys, never while a key waits [sprint 3] (test: make test-one T=test/adapters_idle_tasks.rb)
- [x] 3.2 Handle a key arriving during a long idle task at the task's next pass within the tick's bound, and start idle work submitted while a key is pending only after it [sprint 3] (test: make test-one T=test/adapters_idle_keys.rb)

## 4. The plugin tasks (sprint task 4, plugin-tasks)

- [x] 4.1 Add the host request to submit a task (API 2.18) with its result delivered to the plugin on the editor thread [sprint 4] (test: make test-one T=test/plugins_tasks.rb)
- [x] 4.2 Add the host request to cancel a task before its result arrives, and cancel a deactivated plugin's tasks with no result delivered [sprint 4] (test: make test-one T=test/plugins_tasks_cancel.rb)
- [x] 4.3 Record API 2.18 in the version list of docs/plugins.md and carat/plugin_api.rb's VERSION [sprint 4] (test: sh tools/async_port_test.sh plugin-version)

## 5. The programs (sprint task 5, task-programs)

- [x] 5.1 Run a program as a task whose output is read on the fiber runner, the loop turning while a child sleeps a second [sprint 5] (test: make test-one T=test/drivers_program_task.rb)
- [x] 5.2 Answer a program task as run_program does: at most 64 KiB, killed at 2 seconds with its name and "ran past 2 seconds", "cannot run", non-UTF-8 refused, only under a trusted root [sprint 5] (test: make test-one T=test/plugins_program_task.rb)
- [x] 5.3 Kill and reap the child of a cancelled program task [sprint 5] (test: make test-one T=test/drivers_program_task_cancel.rb)

## 6. Git's signs (sprint task 6, git-signs-tasks)

- [x] 6.1 Ask git for the signs and the branch segment as tasks, keys handled and frames drawn while a slow git runs, the answer applied when it comes [sprint 6] (test: make test-one T=test/editor_git_signs_tasks.rb)
- [x] 6.2 Drop an answer for a buffer changed or closed since it was asked, and keep the stalled-HEAD rule [sprint 6] (test: make test-one T=test/editor_git_signs_stale.rb)

## 7. The finder's stream (sprint task 7, finder-streaming)

- [x] 7.1 Draw the grep picker's first frame before its files are read, the rows growing as files arrive with a mark on the count [sprint 7] (test: make test-one T=test/editor_finder_grep_stream.rb)
- [x] 7.2 Filter what has arrived on a key typed during the load, and cancel the load when the picker closes [sprint 7] (test: make test-one T=test/editor_finder_grep_cancel.rb)

## 8. The jobs (sprint task 8, program-jobs)

- [x] 8.1 Run a program past 2 seconds as a job, its output lines reaching its owner in order and its exit status reported when it ends, the loop turning throughout [sprint 8] (test: make test-one T=test/drivers_program_job.rb)
- [x] 8.2 Cancel a job with TERM, then KILL after STOP_SECONDS, and reap the child [sprint 8] (test: make test-one T=test/drivers_program_job_cancel.rb)

## 9. The socket probe (sprint task 9, socket-probe)

- [x] 9.1 Read and write framed messages over a loopback socket from a task through wait_readable while the loop keeps turning, compiled by Spinel at the pin [sprint 9] (test: make test-one T=test/drivers_socket_probe.rb)
- [x] 9.2 Record what Spinel at the pin compiles and refuses of the socket library and its nonblocking reads in docs/spinel-notes.md with the reduced probe [sprint 9] (test: sh tools/async_port_test.sh socket-notes)

## 10. The task names (the user's request of 2026-12-02, from the Facet council)

- [x] 10.1 Give every Domain::AsyncTask an owner and a one-line label, have the port stamp its start time at submit, and add AsyncPort#running answering the id, owner, label, and start time of each running task, a cancelled or ended task no longer listed; the editor's own tasks (the idle work, git_signs, the grep load, program tasks and jobs) each named [user] (test: make test-one T=test/drivers_fiber_runner_names.rb)
- [x] 10.2 Have the plugin's submit_task take a label as API 2.18 before it ships, the owner set by the host to the plugin's name and never taken from the plugin, the label cut to one line of at most 40 cells with control and format characters shown safe, an empty label refused, with its row in docs/plugins.md and the requirements in openspec/specs/async-tasks/spec.md and openspec/specs/plugin-host/spec.md [user] (test: make test-one T=test/plugins_tasks_names.rb)

## 11. The review loop, round 1

- [x] 11.1 Flush a pending escape byte only once ESCAPE_TIMEOUT has passed since it was read, so a task that is ready or a timer that is due, which ends the tick early, no longer turns the first byte of an arrow key into a lone Escape [review] (test: make test-one T=test/adapters_escape_wait.rb)
- [x] 11.2 Drop the held start of the terminal's background reply only when a read waited its timeout or the reply has been held REPLY_SECONDS, so the zero-timeout read after an early tick no longer cuts it short [review] (test: make test-one T=test/drivers_ansi_terminal_reply.rb)
- [x] 11.3 End a task whose run raised as the runner ends a cancelled one: abandon what it holds, tell it it crashed, and apply its empty result, so an idle task that raised is done and the idle work starts again [review] (test: make test-one T=test/drivers_fiber_runner_crash.rb)
- [x] 11.4 Deliver a plugin's task that crashed as a failure and release its slot, and tell a program job's listener it failed, with the child ended [review] (test: make test-one T=test/plugins_tasks_crash.rb)
- [x] 11.5 Keep a task that cancels itself cancelled when it next parks, sleeps, or waits on a handle, so it is never resumed and never delivers [review] (test: make test-one T=test/drivers_fiber_runner_self_cancel.rb)
- [x] 11.6 Word the idle task's header as the design has it: a started slice goes on to its next pass when a key waits, and the task is dropped once the key is read [review] (test: sh tools/async_port_test.sh idle-wording)
- [ ] 11.7 Decide the finding that the idle work spins a core with the real runner, which the code does not do: the task parks READY for six turns, ends, and the next tick waits the whole idle timeout [review] (test: make test-one T=test/adapters_idle_wait.rb)
- [ ] 11.8 Decide the finding that git signs for a buffer edited while git runs stay missing until the next open, save, or focus, which sprint task 6 accepts (an answer for a buffer changed since the ask is dropped) [review] (test: make test-one T=test/editor_git_signs_reask.rb)
- [ ] 11.9 Decide the finding that six commit subjects of the branch are longer than 72 characters, which the squash merge replaces with the pull request title [review] (test: sh tools/async_port_test.sh commit-subjects)
- [ ] 11.10 Decide the finding that the architecture's byte-budget trims reworded text the async port does not touch (section 4.2, the scroll keys of 5.3, the delivered notes of the roadmap) [review] (test: sh tools/async_port_test.sh architecture-kept)

## 12. The review loop, round 2

- [x] 12.1 End a task whose run raised in an order no step can skip: apply its empty result first, a raising abandon or crashed never keeping the owner from hearing, and a task that cancelled itself before raising not abandoned twice [review] (test: make test-one T=test/drivers_fiber_runner_crash_order.rb)
- [x] 12.2 Have the runner catch what the plugin host catches, a ScriptError such as NotImplementedError or a SystemStackError raised in a task's run or apply, counted like any other failure, so no task ends the editor [review] (test: make test-one T=test/drivers_fiber_runner_script_error.rb)
- [x] 12.3 Wait for a pending escape byte the time it has left, not the whole ESCAPE_TIMEOUT again, so a tick shortened by a timer no longer flushes it late [review] (test: make test-one T=test/adapters_escape_remaining.rb)
- [x] 12.4 Hold the start of the terminal's reply REPLY_SECONDS from the last piece that came, not from the first [review] (test: make test-one T=test/drivers_ansi_terminal_reply_grows.rb)
- [x] 12.5 Wrap the idle task's header at the width of the rest of the file [review] (test: sh tools/async_port_test.sh idle-wrap)
- [ ] 12.6 Decide the finding that ProgramJob sets its failure in abandon instead of overriding crashed, which the pinned Spinel refuses: a crashed override of ProgramJob makes Boundary.copied_lines take a poly array and the C compile fail, with a nil, a status, or a string body alike [review] (test: make test-one T=test/use_cases_program_job_crashed.rb)
- [ ] 12.7 Decide the finding that AnsiTerminal reads the monotonic clock itself instead of an injected ClockPort, as ProcessRunner does, so its test sleeps 0.3 seconds [review] (test: make test-one T=test/drivers_ansi_terminal_clock.rb)
- [ ] 12.8 Decide the finding, present before this change, that a key typed while the start of the terminal's reply is held joins it, the drop waiting for the idle timeout [review] (test: make test-one T=test/drivers_ansi_terminal_held_key.rb)

## 13. The review loop, round 3

- [x] 13.1 Guard the job's abandon in cancel as the other call sites guard it, a raise from it counted as a failure and never ending the editor from a key's drop of the idle task [review] (test: make test-one T=test/drivers_fiber_runner_cancel_raise.rb)
- [x] 13.2 Guard the job's redraw? in the tick's apply as its apply is guarded, a raise from it counted and never ending the editor [review] (test: make test-one T=test/drivers_fiber_runner_redraw_raise.rb)
- [x] 13.3 Say in the AsyncTask header that a task that cancels itself is neither told it crashed nor applied, abandon having run once at the cancel, so no owner relies on crashed or the empty result after cancelling its own task [review] (test: sh tools/async_port_test.sh crash-doc)

## 14. The review loop, round 4

- [x] 14.1 Redraw after a job whose apply raised, its changes unknown, as the tick did before apply and redraw? shared a guard [review] (test: make test-one T=test/drivers_fiber_runner_apply_raise.rb)
- [x] 14.2 Never abandon a job whose run ended: cancel skips a task whose fiber is no longer alive, so a cancel landing while its result is applied abandons nothing [review] (test: make test-one T=test/drivers_fiber_runner_cancel_applied.rb)
- [x] 14.3 Make the crash-doc group say the whole sentence, that a task that cancels itself is abandoned once and neither told it crashed nor applied, not only the words the header held before [review] (test: sh tools/tools_test.sh)

## 15. The review loop, round 5

- [x] 15.1 Keep an ask the host refused for lack of room waiting and submit it again when a task of the plugin ends or is cancelled, so buffers opened together past the plugin's 16 tasks still get their signs and segment [review] (test: make test-one T=test/editor_git_signs_many.rb)
- [x] 15.2 Kill the child of a program task whose output passed the 64 KiB limit as the read stops, as a child past its deadline is killed, so one that is blocked on its pipe is not left running with nothing tracking it [review] (test: make test-one T=test/plugins_program_task_limit.rb)
- [x] 15.3 Remove the stray double blank line after end_job in the process runner [review] (test: sh tools/async_port_test.sh blank-lines)
- [ ] 15.4 Decide the finding that the finder starts a pointless load task, or reads every file, for a non-grep picker, which the code does not do: close sets a new index, so loading? is false for any picker opened after one that is closed, and a picker is never opened over another [review] (test: make test-one T=test/editor_finder_grep_closed.rb)
- [ ] 15.5 Decide the finding that Plugin#forget clears the asks without cancelling their tasks, which only activate calls, after a deactivate that cleared the asks and the host that cancelled all of the plugin's tasks, so no ask holds one then [review] (test: make test-one T=test/editor_git_signs_forget.rb)
- [ ] 15.6 Decide the finding that ProgramJob#run spins when read_within answers nil at once, which the real runner does only outside a task and ManualAsync only for a silent open pipe, neither a path of the editor [review] (test: make test-one T=test/use_cases_program_job_nil.rb)
- [ ] 15.7 Decide the finding that the runner's failure and overrun counters are never surfaced to the user, a choice of what the editor shows that sprint task 2 leaves to the later threads sprint [review] (test: make test-one T=test/drivers_fiber_runner_surface.rb)
- [ ] 15.8 Decide the finding that git signs joins the whole buffer's lines to keep the text it asked for, a copy per ask that sprint task 6 accepts to drop an answer for an edited buffer [review] (test: make test-one T=test/editor_git_signs_copy.rb)
- [ ] 15.9 Decide the finding that ProgramJob, JobListener, SocketChannel, begin_job, end_job, and job_status are not called from a production path, which sprint tasks 8 and 9 ask for as the base of the git and debugger sprints [review] (test: make test-one T=test/drivers_program_job_wired.rb)
- [ ] 15.10 Decide again the findings of tasks 11.7, 11.8, and 11.9, the burst of zero-wait turns of the idle task, git signs of a buffer edited while git runs, and the commit subjects over 72 characters, which the round repeated [review] (test: sh tools/async_port_test.sh commit-subjects)

## 16. The review loop, round 6

- [x] 16.1 Cut every line a program job hands its listener at 64 KiB before a character, the line whose break comes in a later chunk than the one that filled the limit included, so no listener hears a line the header promises it never will [review] (test: make test-one T=test/drivers_program_job_long.rb)
- [x] 16.2 Declare API 2.18 in the manifests of the test plugins that submit a task, which declared 2.17, so the tests run against a manifest that matches the API they use [review] (test: sh tools/async_port_test.sh test-versions)
- [ ] 16.3 Decide again the findings of tasks 11.7, 11.8, 11.9, and 15.8, the burst of zero-wait turns of the idle task, git signs of a buffer edited while git runs, the commit subjects over 72 characters, and the whole-buffer join of git signs, which the second round of the loop repeated [review] (test: make test-one T=test/editor_git_signs_fingerprint.rb)

## 17. The review loop, round 7

- [x] 17.1 Have the manual port's cancel call the task's abandon once, as the fiber runner's does, so a test over the harness sees the cancel-to-abandon path of a plugin task and a job [review] (test: make test-one T=test/ports_async_abandon.rb)
- [x] 17.2 Drop the require of task_requests from plugin_task.rb, which task_requests requires back, so the three files hold no circular require [review] (test: sh tools/async_port_test.sh requires)
- [ ] 17.3 Decide again the finding that the runner's failure and overrun counters are never surfaced, now a medium one, which task 15.7 holds for the user: what the editor shows is a design choice, and the port's table, its doubles, and docs/design.md would change with it [review] (test: make test-one T=test/drivers_fiber_runner_surface.rb)
- [ ] 17.4 Decide the finding that GitSigns cancel skips the ask after the one it removes, which no path reaches while refresh cancels before it adds, so a buffer holds one ask [review] (test: make test-one T=test/editor_git_signs_cancel_two.rb)
- [ ] 17.5 Decide the finding that SocketChannel loops when called outside a task, which its header rules out and its one caller, a task, honours [review] (test: make test-one T=test/drivers_socket_probe_off_task.rb)
- [ ] 17.6 Decide the finding that FakeProcesses keeps the writer of a silent or held capture open after end_capture, a descriptor of a test double that ends with its test [review] (test: make test-one T=test/doubles_fake_processes_close.rb)

## 18. The review loop, round 8

- [ ] 18.1 Cut a line of continuation bytes alone at the limit, which no character boundary lies in, so the cut never backs up to zero and a job never delivers empty pieces for ever [review] (test: make test-one T=test/drivers_program_job_long.rb)
- [ ] 18.2 Cancel every running task when the assembly closes, so the child of a program task or job is ended and reaped as the editor quits and not left to find its closed pipe [review] (test: make test-one T=test/adapters_editor_assembly_close.rb)
- [ ] 18.3 Decide the finding that SocketChannel write_frame spins on a full socket, a zero-wait tick per turn inside a task and a hang outside one, which task 17.5 held for the outside case alone: the writable park needs a runner method the port lacks [review] (test: make test-one T=test/drivers_socket_write_full.rb)
- [ ] 18.4 Decide again the findings of tasks 11.9, 12.7, 12.8, 15.6, 15.9, 17.3, 17.4, and the eight commit subjects over 72 characters, which the round repeated; each is held for the user [review] (test: make test-one T=test/editor_git_signs_cancel_again.rb)

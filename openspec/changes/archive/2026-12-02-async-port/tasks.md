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

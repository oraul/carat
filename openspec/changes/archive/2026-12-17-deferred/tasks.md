# Tasks

## 1. The backlog and the workflow (sprint tasks 1 and 2)

- [x] 1.1 No kept backlog entry has removed v1 code as its only location [sprint 1] (gone: grep -r -E "$(sed -n "s/^RETIRED_V1='\(.*\)'$/\1/p" tools/docs_lint.sh)" docs/backlog)
- [x] 1.2 A hooks path or an insteadOf in a global or system configuration acts on none of the runner's git commands [sprint 2] (test: sh tools/workflow_test.sh deferred-git-config)
- [x] 1.3 A conflict reported while origin/main is already an ancestor of HEAD stops the run with that reason [sprint 2] (test: sh tools/workflow_test.sh deferred-merged-main)
- [x] 1.4 The settled check's end line carries the count of missing titles and a padded list stops on the real open finding [sprint 2] (test: sh tools/workflow_test.sh deferred-settled-count)

## 2. The terminal's held reply (sprint task 3)

- [x] 2.1 AnsiTerminal takes a ClockPort and its held-reply tests advance a ManualClock in place of sleeping [sprint 3] (test: make test-one T=test/drivers_ansi_terminal_clock.rb)
- [x] 2.2 A key typed while the start of the terminal's reply is held reaches the editor at once [sprint 3] (test: make test-one T=test/drivers_ansi_terminal_held_key.rb)

## 3. The socket write (sprint task 4)

- [x] 3.1 The async port, the fiber runner, and ManualAsync gain wait_writable, and the architecture row with them [sprint 4] (test: make test-one T=test/drivers_fiber_runner_writable.rb)
- [x] 3.2 SocketChannel's write parks on a full socket and a write outside a task no longer hangs [sprint 4] (test: make test-one T=test/drivers_socket_channel_full.rb)

## 4. The guard (sprint task 5)

- [x] 4.1 The contributor profile refuses a write target that is build, build/workflow, or build/workflow/NAME [sprint 5] (test: sh tools/deferred_test.sh guard-message-parents)
- [x] 4.2 docs/workflow.md says what the guard refuses of the message file and its parent directories [sprint 5] (test: sh tools/deferred_test.sh guard-message-docs)

## 5. The failure notice (sprint task 6, first half)

- [x] 5.1 AsyncPort#take_failure answers the first failure of a task as cleaned text, and "" when there is none, with no allocation per key [sprint 6] (test: make test-one T=test/drivers_fiber_runner_failures.rb)
- [x] 5.2 AsyncTask#crashed answers whether the owner told the user, and PluginTask and ContainerListing answer true [sprint 6] (test: make test-one T=test/drivers_fiber_runner_told.rb)
- [x] 5.3 A failed task raises one error notification in the input controller, once per task and never twice with the same text [sprint 6] (test: make test-one T=test/adapters_task_failure_notice.rb)

## 6. The tasks command (sprint task 6, second half)

- [x] 6.1 The runner keeps the last 5 failures and the session's slowest step, drops the overrun count with its tests, and keeps the per-tick overrun [sprint 6] (test: make test-one T=test/drivers_fiber_runner_slowest.rb)
- [x] 6.2 AsyncPort#report answers the listing of failures, running tasks, and slowest step on demand, the idle work never listed [sprint 6] (test: make test-one T=test/drivers_fiber_runner_report.rb)
- [x] 6.3 :tasks and :tasks clear show the report as a listing and are wired in the assembly [sprint 6] (test: make test-one T=test/use_cases_ex_tasks.rb)
- [x] 6.4 docs/design.md, docs/architecture.md, and docs/compatibility.md state the background tasks rule, the port rows, and the :tasks row [sprint 6] (test: sh tools/deferred_test.sh tasks-docs)
- [x] 6.5 :tasks is a variant of MessagesCommandHandler and no file of its own, held in the assembly's ledger under that handler [sprint 6] (test: make test-one T=test/adapters_assembly.rb)

## 7. The archived proposal (sprint task 7)

- [x] 7.1 The archived workflow-fixes proposal states the final rules [sprint 7] (test: sh tools/workflow_test.sh deferred-fixes-proposal)

## 8. Review round 1.1

- [x] 8.1 Guard still allows swapping tmp/.deliver-NAME, the ancestor of the refused directories (finding: Guard still allows swapping tmp/.deliver-NAME, the ancestor of the refused directories) [review] (test: sh tools/deferred_test.sh guard-tmp-ancestor)
- [x] 8.2 span_text prints "0 min" for ages from 59.95 to 59.99 seconds (finding: span_text prints "0 min" for ages from 59.95 to 59.99 seconds) [review] (test: make test-one T=test/drivers_fiber_runner_span.rb)
- [x] 8.3 The failure notice is raised once until :tasks is opened, not once per task as design.md and the compatibility row say (finding: The failure notice is raised once until :tasks is opened, not once per task as design.md and the compatibility row say) [review] (test: make test-one T=test/adapters_task_failure_pertask.rb)
- [x] 8.4 span_text prints 1000 ms for a duration from 999.5 to 999.99 ms (finding: span_text prints 1000 ms for a duration from 999.5 to 999.99 ms) [review] (test: make test-one T=test/drivers_fiber_runner_span_ms.rb)

## 9. The archived plan (found by the verify run)

- [x] 9.1 The workflow tests read the deferred plan where the archive left it [sprint 7] (test: sh tools/workflow_test.sh deferred-plan-archived)

## 10. Review round 1.2

- [x] 10.1 InputController#tasks_opened is called only by tests (finding: InputController#tasks_opened is called only by tests) [review] (test: sh tools/deferred_test.sh controller-tasks-opened)

## 11. Review round 1.3

- [x] 11.1 use_cases_ex_tasks fails at the head: its second failure now comes from another task (finding: use_cases_ex_tasks fails at the head: its second failure now comes from another task) [review] (test: sh tools/deferred_test.sh tasks-test-pertask)

## 12. Review round 1.4

- [x] 12.1 Concurrency paragraph loses the MainLoop clause beyond the three trims the design names (finding: Concurrency paragraph loses the MainLoop clause beyond the three trims the design names) [review] (test: sh tools/deferred_test.sh concurrency-clause)
- [x] 12.2 Header comments rewrapped badly in fiber_task.rb and fiber_runner.rb (finding: Header comments rewrapped badly in fiber_task.rb and fiber_runner.rb) [review] (test: sh tools/deferred_test.sh fiber-comments)

## 13. CI of the pull request

- [x] 13.1 The palette scenario allocates no more per key than main, the filter keeping each name without its colons (test: make test-one T=test/editor_palette_filter_allocs.rb)

## 14. Review round 3.1

- [x] 14.1 least returns 1 million when every try is spoiled, so the allocation check passes with no measurement (finding: least returns 1 million when every try is spoiled, so the allocation check passes with no measurement) [review] (test: make test-one T=test/editor_palette_filter_least.rb)

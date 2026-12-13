# Tasks

## 1. Type every slot Spinel widens in the adapters and the drivers

- [x] 1.1 No widened slot starts in carat/drivers/process_runner.rb, runtime_queue.rb, or socket_channel.rb: the pipe ends are read through typed locals, the queue pops a typed message, a method that ends in a statement of a kind of its own ends in nil [sprint 1] (test: make test-one T=test/drivers_process_runner.rb)
- [x] 1.2 The same for carat/drivers/fiber_runner.rb, with the cancel and finish parameters its callers widen [sprint 1] (test: make test-one T=test/drivers_fiber_runner.rb)
- [x] 1.3 The same for carat/drivers/disk_files.rb [sprint 1] (test: make test-one T=test/drivers_disk_files.rb)
- [x] 1.4 The same for carat/adapters/json_rpc_language_gateway.rb and carat/adapters/language_session.rb, whose JSON values are converted to typed values at the boundary [sprint 1] (test: make test-one T=test/adapters_language_gateway.rb)
- [x] 1.5 The same for the language clients (completion, hover, definition, signature, and symbol clients, and the symbol outline) [sprint 1] (test: make test-one T=test/adapters_signature.rb)
- [x] 1.6 The same for the container adapters (container_listing, container_outcome, command_containers) [sprint 1] (test: make test-one T=test/adapters_command_containers.rb)
- [x] 1.7 The same for carat/adapters/idle_task.rb and carat/adapters/reading_pacer.rb, whose async port calls end in nil [sprint 1] (test: make test-one T=test/adapters_idle_tasks.rb)
- [x] 1.8 The same for carat/adapters/reading_rebuild.rb [sprint 1] (test: make test-one T=test/drivers_reading_rebuild.rb)
- [x] 1.9 The same for the painters (painted_rows, status_bar, frame_presenter, screen_presenter) [sprint 1] (test: make test-one T=test/adapters_status_bar.rb)
- [x] 1.10 The same for carat/adapters/editor_assembly.rb, carat/adapters/input_controller.rb, and carat/drivers/ansi_terminal.rb [sprint 1] (test: make test-one T=test/adapters_assembly.rb)
- [x] 1.11 The widening scope names carat/adapters/ and carat/drivers/ whole and no widened slot starts there for bin/carat.rb, the test runner, and the test programs measured [sprint 1] (test: sh tools/rbs_adapters_test.sh scopes)
- [x] 1.12 The design records the layer's --warn-widen count, its reasoned untyped count, and the baseline rows before and after at d6d4a5f0, with the analysis seconds and the runner's rounds won back [sprint 1] (test: sh tools/rbs_adapters_test.sh figures)
- [x] 1.13 One entry of docs/sprints/deferred.md records what the typing leaves in the layer, with counts per root [sprint 1] (test: sh tools/rbs_adapters_test.sh deferred)
- [x] 1.14 The sweep's recorded count of reasoned untyped is a ceiling of the tree's count, not an equality, so a layer that lowers the count passes [sprint 1] (test: sh tools/untyped_reasons_test.sh docs)

## 2. Fix every signature the code contradicts in the adapters and the drivers

Measured at d6d4a5f0 once theme 1 was applied (`--strict-rbs` compiles of `bin/carat.rb` and the runner, `-c -O 0`): one error is located in the two directories, the return pin of `JsonRpcLanguageGateway#content_changes` (declared `Hash[String, untyped]`, widened to untyped), and the others belong to the plugins (`carat/plugins/git/plugin.rb`, `test/plugins_containers_table.rb`, `test/plugins_git_docs.rb`) and to the use cases (`carat/use_cases/plugins/file_requests.rb`).

- [x] 2.1 The gateway's content_changes answers the Hash[String, untyped] its pin declares, so no --strict-rbs error is located in carat/adapters/json_rpc_language_gateway.rb [sprint 2] (test: make test-one T=test/adapters_hover.rb)
- [x] 2.2 The strict scope names carat/adapters/ and carat/drivers/ whole and no --strict-rbs error is located there for bin/carat.rb, the test runner, and the test programs measured [sprint 2] (test: sh tools/rbs_adapters_test.sh strict)
- [x] 2.3 The design records the layer's --strict-rbs errors and its reasoned untyped count before and after at d6d4a5f0, every untyped left in the two directories' signatures carrying its reason [sprint 2] (test: sh tools/rbs_adapters_test.sh strict-figures)

## 3. Findings of review round 1.1

The red of task 1.14 removed nothing and added an assertion the tree already met, so its check proved a relaxation, not a behavior; the history is kept (shared history is not rewritten) and task 3.1 gives the ceiling a case that only the new rule refuses.

- [x] 3.1 The t1-14 red adds an assertion that passes before its fix (finding: The t1-14 red adds an assertion that passes before its fix): `tools/untyped_reasons.sh recorded DESIGN DIR...` reads the count a design records and refuses one below the tree's, and the docs group applies it [review] (test: sh tools/untyped_reasons_test.sh recorded)
- [x] 3.2 sent_lines copies the whole sent document on every content_changes call (finding: sent_lines copies the whole sent document on every content_changes call): the gateway compares the sent lines with the buffer's element by element and copies them only when the lines differ [review] (test: make test-one T=test/adapters_gateway_sync.rb)
- [x] 3.3 A blank line is left before the class end in five files (finding: A blank line is left before the class end in five files): no file of carat/adapters/ or carat/drivers/ has a blank line before an end line [review] (test: sh tools/rbs_adapters_test.sh blank-ends)

## 4. Findings of review round 1.2

- [x] 4.1 The blank-ends group of rbs_adapters_test.sh has no case in tools_test.sh (finding: The blank-ends group of rbs_adapters_test.sh has no case in tools_test.sh): tools/tools_test.sh runs the group blank-ends of the adapters test, and the group wired-blank-ends holds it [review] (test: sh tools/rbs_adapters_test.sh wired-blank-ends)
- [x] 4.2 The recorded group of untyped_reasons_test.sh has no case in tools_test.sh (finding: The recorded group of untyped_reasons_test.sh has no case in tools_test.sh): tools/tools_test.sh runs the group recorded of the reasons test, and the group wired-recorded holds it [review] (test: sh tools/rbs_adapters_test.sh wired-recorded)
- [x] 4.3 The blank-ends comment names a check the group does not make (finding: The blank-ends comment names a check the group does not make): the comment above group_blank_ends names no origin/main, and the group blank-ends-comment holds it [review] (test: sh tools/rbs_adapters_test.sh blank-ends-comment)
- [x] 4.4 tools/rbs_adapters_test.sh is listed after rbs_guard_test.sh (finding: tools/rbs_adapters_test.sh is listed after rbs_guard_test.sh): the list of tool tests in docs/codebase-map.md names rbs_adapters_test.sh before rbs_guard_test.sh, and the group map-order holds it [review] (test: sh tools/rbs_adapters_test.sh map-order)

## 5. Findings of review round 1.3

- [x] 5.1 group_blank_ends_comment reads a line of the previous comment block (finding: group_blank_ends_comment reads a line of the previous comment block): comment_above answers the contiguous comment above a function and the group reads it, with no line of an earlier block and no dead awk rule, and the group comment-block holds it [review] (test: sh tools/rbs_adapters_test.sh comment-block)

## 6. Findings of review round 1.4

- [x] 6.1 The writer thread reads the shared @outboxes array that spawn appends to (finding: The writer thread reads the shared @outboxes array that spawn appends to): spawn hands its own local queue to write_input, which hands it to drain through the thread block, so the thread never touches @outboxes, and the group drain-queue holds it [review] (test: sh tools/rbs_adapters_test.sh drain-queue)

## 7. Findings of review round 1.5

- [x] 7.1 diagnostics are built before the open-document check (finding: diagnostics are built before the open-document check): receive checks that the server holds the uri in its versions before it calls diagnostics_of, so a publication for a document never opened builds no Diagnostic, and the group publish-open holds it, wired by the group wired-publish-open [review] (test: sh tools/rbs_adapters_test.sh publish-open)

## 8. Findings of review round 1.6

- [x] 8.1 The wired-publish-open group has no case in tools_test.sh, so rbs_review_test.sh wired fails (finding: The wired-publish-open group has no case in tools_test.sh, so rbs_review_test.sh wired fails): tools/tools_test.sh runs the group wired-publish-open of the adapters test after the publish-open case, so every dispatched group has its case [review] (test: sh tools/rbs_review_test.sh wired)

## 9. Findings of review round 2.1

The outcome step reads a task's sprint number from the `[sprint N]` tag, and the tasks 2.1 to 2.3 carried `[sprint 1]`, so no task served sprint task 2 and the step set it aside in docs/sprints/deferred.md though the delivery did it. The tags are the fault, so the tags change and the entry goes.

- [x] 9.1 Task 2 is deferred as unfinished though the same delivery did it and ticked it (finding: Task 2 is deferred as unfinished though the same delivery did it and ticked it): the tasks 2.1 to 2.3 carry [sprint 2] and docs/sprints/deferred.md holds no entry of the sprint's task 2, and the group sprint-tags holds it [review] (test: sh tools/rbs_adapters_test.sh sprint-tags)
- [x] 9.2 The sprint-tags group has no case in tools_test.sh (finding: The sprint-tags group has no case in tools_test.sh): tools/tools_test.sh runs the group sprint-tags of the adapters test, and the group wired-sprint-tags holds it [review] (test: sh tools/rbs_adapters_test.sh wired-sprint-tags)

## 10. CI failure of the pull request

The check run "spin" failed in make tools-test: the figures group of rbs_helpers_test.sh runs git merge-base on the commit of main the design names, and CI checks out two commits (fetch-depth 2), so once main moves past that commit it is absent and git answers 128. The adapters test makes the same check. A clone that cut the history short cannot say whether HEAD holds the commit, so it passes; a whole clone still checks.

- [x] 10.1 holds_commit in both tests answers a commit a shallow clone does not hold as unverifiable, not as missing (finding: the figures group fails in a shallow clone of CI): rbs_helpers_test.sh and rbs_adapters_test.sh check the merged-in commit through holds_commit, which passes for a commit a shallow clone lacks and fails for one a whole clone does not hold, and the group shallow-ancestry holds it [review] (test: sh tools/rbs_adapters_test.sh shallow-ancestry)
- [x] 10.2 The shallow-ancestry group has no case in tools_test.sh (finding: the shallow-ancestry group has no case in tools_test.sh): tools/tools_test.sh runs the group shallow-ancestry of the adapters test, and the group wired-shallow-ancestry holds it [review] (test: sh tools/rbs_adapters_test.sh wired-shallow-ancestry)

## 11. Findings of review round 1.1 after the CI failure

The pull request text was written before the CI-failure tasks 10.1 and 10.2, so its counts and its Changes list miss them. Its counts follow tasks.md, so the test reads them from there.

- [x] 11.1 The pull request text predates tasks 10.1 and 10.2 and counts 30 tasks (finding: The pull request text predates tasks 10.1 and 10.2 and counts 30 tasks): pr.md counts every task of tasks.md and the review tasks from 3.1 to the last, and a Changes bullet names the shallow-clone fix of holds_commit, and the group pr-text holds it [review] (test: sh tools/rbs_adapters_test.sh pr-text)
- [x] 11.2 The pr-text group has no case in tools_test.sh (finding: The pr-text group has no case in tools_test.sh): tools/tools_test.sh runs the group pr-text of the adapters test, and the group wired-pr-text holds it [review] (test: sh tools/rbs_adapters_test.sh wired-pr-text)

## 12. Findings of review round 3.1

The strict group of tools/rbs_use_cases_test.sh took a compile for run only when its log held a strict-rbs error line, which a clean tree no longer prints; the use cases test is merged from main, and the group is not wired in tools_test.sh because it compiles, so the delivery repairs it and holds it with a compiling group of the adapters test, which tools-test leaves out as it does the group strict.

- [x] 12.1 The strict group of rbs_use_cases_test.sh fails on the merged tree because no strict error is left to print (finding: The strict group of rbs_use_cases_test.sh fails on the merged tree because no strict error is left to print): the group proves the compile ran from the spinel-timing line of the analysis fixpoint, which a clean compile always prints, and the group use-cases-strict of the adapters test holds it [review] (test: sh tools/rbs_adapters_test.sh use-cases-strict)

## 13. Findings of review round 1.1 after round 3.1

Three advisory findings: the pull request text leaves round 3.1 out of its Testing bullet, the comment above the adapters cases of tools/tools_test.sh names two of the three compiling groups, and window/showMessage reads a float type as information where the old comparison read 1.0 as an error. The first two are held by one group each of the adapters test, which also checks the case of tools/tools_test.sh that runs it, since the groups need no compile; the third is held by a test of its own.

- [x] 13.1 pr.md Testing section does not name review round 3.1 (finding: pr.md Testing section does not name review round 3.1): the Testing bullet of the code review names the round 3.1 and the round 1.1 after it, and the group pr-rounds holds it, run by tools/tools_test.sh [review] (test: sh tools/rbs_adapters_test.sh pr-rounds)
- [x] 13.2 Comment above the adapters cases names only the groups scopes and strict as compiling (finding: Comment above the adapters cases names only the groups scopes and strict as compiling): the comment names scopes, strict, and use-cases-strict, the three groups the cases leave out, and the group cases-comment holds it, run by tools/tools_test.sh [review] (test: sh tools/rbs_adapters_test.sh cases-comment)
- [x] 13.3 window/showMessage with a float type now reads as information (finding: window/showMessage with a float type now reads as information): server_count reads an Integer or a Float and takes the integer part as percent_given does, so a type of 1.0 shows an error again [review] (test: make test-one T=test/adapters_message_type.rb)

## 14. Finding of review round 1.2 after round 3.1

One low finding: task 13.3 widened server_count to a Float, and a language server, an untrusted process, may write 1e999, which Json.parse turns into Infinity and which then reaches Float#to_i (a FloatDomainError in CRuby, undefined in Spinel); percent_given had the same hazard. The float is kept only when it lies between the bounds of a 32-bit integer, found with comparisons alone (an Infinity or a NaN fails them), and any other reads as 0.

- [x] 14.1 server_count calls to_i on any server Float, so 1e999 reaches Float#to_i as Infinity (finding: server_count calls to_i on any server Float, so 1e999 reaches Float#to_i as Infinity): server_count and percent_given read a Float as its integer part only when it lies below 2147483647.0 and above -2147483648.0, any other (Infinity, 1e30) as 0, and the test adapters_float_count holds it [review] (test: make test-one T=test/adapters_float_count.rb)

## 15. Findings of review round 1.3 after round 3.1

Two findings. The low one is about the commit of the test of task 14.1, which carried no Co-Authored-By trailer: by the user's decision the message of that commit, unpushed, was reworded with git filter-branch over the range after the pushed head, its tree, parents, and the merge of main unchanged, so every commit of the branch ends with the trailer once and the finding is gone. The advisory one is about percent_given: an Integer percent past 100 reads as 100, and a Float past the 32-bit bounds read as 0 since task 14.1, so one value read by two spellings gave two answers; a Float at or above 100 reads as 100, one at or below 0 as 0, and a NaN, which fails both comparisons, as 0.

- [x] 15.1 Commit 0f29c42d has no Co-Authored-By trailer (finding: Commit 0f29c42d has no Co-Authored-By trailer): the commit message was reworded to end with the trailer, so no commit lacks it, and the note in pr.md and the group pr-trailer that held it are taken out [review] (gone: grep -n -e 0f29c42d -e pr-trailer tools/rbs_adapters_test.sh tools/tools_test.sh openspec/changes/archive/2026-12-13-rbs-adapters/pr.md)
- [x] 15.2 A Float percentage of 100 or more reads as 0 where an Integer one reads as 100 (finding: A Float percentage of 100 or more reads as 0 where an Integer one reads as 100): percent_given answers 100 for a Float at or above 100.0 and 0 for one at or below 0.0, a NaN still 0, and server_count keeps whole_part, and the test adapters_percent_bound holds it [review] (test: make test-one T=test/adapters_percent_bound.rb)

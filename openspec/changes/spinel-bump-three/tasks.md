# Tasks

The earlier run of this change (pin 5d4a2888, archived 2026-12-11, its commits in this branch's history) is kept below as a record, each of its tasks open again: the merge of main put every file it touched back to main's, with SPINEL_REF at d6d4a5f0, since each result held only at that run's pin. An indented line under an open task says what the new pin must judge again. The earlier run's commits carry the scopes t1-1 to t5-5, so the contributor reads them as history and writes new test and fix commits for each reopened task.

## 1. The pin

Order of the theme: 1.6 (the gate, measured in a scratch tree at the newest commit) comes before the pin moves, then 1.7, then 1.1 and the rest; SPINEL_REF stays at d6d4a5f0 until 1.6 holds.

- [ ] 1.6 Gate the bump: make analysis-budget and make metrics-compare pass at the newest commit with their bounds as they stand, and every verify step takes 600 s or less, the figures in this design; else SPINEL_REF stays at d6d4a5f0, docs/deferred.md gets the regression entry with its per-pass table at both pins and the bisect's first bad commit, and the run stops to ask the user [sprint 1] (test: sh tools/spinel_pin_test.sh gate)
- [ ] 1.7 Confirm at delivery the newest commit of Spinel's default branch with the remote listing and record it in full in this design, never 5d4a2888 [sprint 1] (test: sh tools/spinel_pin_test.sh newest)
- [ ] 1.1 Pin SPINEL_REF at 5d4a28885c4a22bf633db91e758fa282afafa9c6, the newest commit of Spinel's default branch, and move the pin test and its tools_test rows to the new and old pins [sprint 1] (test: sh tools/spinel_pin_test.sh pin)
  Reopened: the pin is the commit 1.7 records, not 5d4a2888, and lands only after 1.6 holds; the merge put SPINEL_REF back at d6d4a5f0 and the pin test and its tools_test rows back to main's.
- [ ] 1.2 Confirm at the new pin that Spinel's header generator is unchanged, so make spinel-header leaves the vendored header as it is, and say so in the comment of the ported generator [sprint 1] (test: sh tools/spinel_pin_test.sh header)
  Reopened: the generator is compared again at the new commit, and a changed one is ported in this change.
- [ ] 1.3 Record the test-build and diagnose seconds at the new pin beside d6d4a5f0's in the compile-time note of docs/spinel-notes.md [sprint 1] (test: sh tools/spinel_pin_test.sh timing)
  Reopened: the figures are measured at the new commit; the earlier run's 5d4a2888 figures (test-build over 600 s) are history, and main's note was rewritten since.
- [ ] 1.4 Record the SP_TIMING phase figures and the size of the generated C at d6d4a5f0 and at the new pin, for one editor test and for the runner, cold and with a warm cache, as the baseline of the build-time sprint [sprint 1] (test: sh tools/spinel_pin_test.sh baseline)
  Reopened: measured again at the new commit, beside main's figures, which the build-time sprints changed (narrow test loads, sharded runner).
- [ ] 1.5 Type the receivers of two-argument slices (ManifestCheck.check_actions, the Dockerfile and Ruby tokenizer tests, the tabs and windows tests), since the new Spinel turns a slice of an untyped value into the new of every record with an initialize, whose versioned entry stores an integer into a pinned array and fails the C compile of the runner [sprint 1] (test: sh tools/spinel_pin_test.sh poly-slice)
  Reopened: main typed ManifestCheck.check_actions since (it takes a PluginApi::Manifest), and the other receivers go back to main's form with the merge; the new commit decides which slices still fail the C compile.

## 2. The notes and the concurrency facts

- [ ] 2.1 Recheck the dated facts of docs/spinel-notes.md at the new pin [sprint 2] (test: sh tools/spinel_pin_test.sh facts)
  Reopened: the notes changed on main (the RBS notes of Signatures and inference, the widening guard), and the facts are rechecked at the new commit, not 5d4a2888.
- [ ] 2.2 Recheck the open notes of docs/spinel-notes.md at the new pin, and name each pitfall that is gone with its workaround for theme 3 [sprint 2] (test: sh tools/spinel_pin_test.sh open-notes)
  Reopened: the open notes are main's, rechecked at the new commit.
- [ ] 2.3 Leave no note citing d6d4a5f0 as the pin [sprint 2] (test: sh tools/spinel_pin_test.sh pin-cites)
  Reopened: main's notes cite d6d4a5f0 again until the pin moves.
- [ ] 2.4 Confirm the concurrency facts of docs/architecture.md at the new pin and move the commit its lines name [sprint 2] (test: sh tools/spinel_pin_test.sh concurrency)
  Reopened: confirmed against Spinel's sources at the new commit, and main's lines name d6d4a5f0 again.

## 3. The workarounds

- [ ] 3.1 Judge every workaround the notes name at the new pin with a probe and list each removal and each kept workaround in this change's design [sprint 3] (test: sh tools/spinel_pin_test.sh workarounds)
  Reopened: the judgments below were made at 5d4a2888; main added uses since (Motions.add_start calls Position.sure), so each is judged at the new commit.
- [ ] 3.2 Drop Position.sure and its three calls, whose pitfall is gone at the new pin, and refuse it in lint [sprint 3] (test: make test-one T=test/lint_class_methods.rb)
  Reopened: the removal went with the merge, which kept main's Position.sure and its calls (TextObjects.pair and Motions.add_start); judged again at the new commit.
- [ ] 3.3 Fill the array of ListTree#walk and ListTree#visit in place, whose empty-array pitfall is gone for them at the new pin [sprint 3] (test: make test-one T=test/use_cases_plugin_files.rb)
  Reopened: ListTree is main's again; judged again at the new commit.

## 4. The new Spinel support

- [ ] 4.1 Confirm each support the request names at the new pin with a reduced probe and record the probes and what they printed in this change's design [sprint 4] (test: sh tools/spinel_pin_test.sh support-probes)
  Reopened: the probes are rerun at the new commit.
- [ ] 4.2 Adopt each support where it makes carat's code simpler, each with a row that fails before the rewrite, and list every place adopted and every candidate left with its reason in this design, none past ALLOC_BUDGET, SCENARIO_BUDGETS or ANALYSIS_ROUNDS [sprint 4] (test: sh tools/spinel_pin_test.sh adopt-places)
  Added: the earlier run adopted nothing (its Adoption judgments below) and entered the task in the deferred file, which the merge dropped; the plan's task 4 asks for the adoptions or the reason of each.

## 5. Review findings

- [ ] 5.1 No task adopts the library support the proposal and sprint promise (finding: No task adopts the library support the proposal and sprint promise) [review] (test: sh tools/spinel_pin_test.sh adoptions)
  Reopened: its fix went with the merge; task 4.2 is the task it asked for.
- [ ] 5.2 Missing space after = in `rest =action.start_with?` (finding: Missing space after = in `rest =action.start_with?`) [review] (test: make test-one T=test/lint_assignment_spacing.rb)
  Reopened: the lint rule and its test went with the merge; main's ManifestCheck was rewritten, so the finding is judged again.
- [ ] 5.3 test/lint_assignment_spacing.rb is appended after test/smoke_editor.rb, out of the list's sorted order (finding: test/lint_assignment_spacing.rb is appended after test/smoke_editor.rb, out of the list's sorted order) [review] (test: sh tools/spinel_pin_test.sh map-order)
  Reopened: follows 5.2, and main's map and runner list moved.
- [ ] 5.4 Task 3.3 leaves no row that fails if ListTree goes back to returning arrays (finding: Task 3.3 leaves no row that fails if ListTree goes back to returning arrays) [review] (test: sh tools/spinel_pin_test.sh in-place-guard)
  Reopened: follows 3.3.
- [ ] 5.5 Proposal says deferred.md stays as it is, but the change adds an entry to it (finding: Proposal says deferred.md stays as it is, but the change adds an entry to it) [review] (test: sh tools/spinel_pin_test.sh out-of-scope)
  Reopened: the proposal is main's generated one now; the deferred file is docs/deferred.md, and the gate of 1.6 may add an entry to it.

## 6. The MessageHistory alias

Plan task 5, delivered inside theme 1 right after the pin moves and before theme 1's make check.

- [ ] 6.1 Record in this design the cc failure at the new pin: make test-build fails in the C compiler on sp_MessageHistory_initialize_entry1 (the generated C assigning sp_int to sp_StrArray*, -Werror=int-conversion, seen at 3f2edb3f), with the failing line; or, if the pin no longer miscompiles the alias, say so and name the pin [sprint 5] (test: sh tools/spinel_pin_test.sh alias-cc)
- [ ] 6.2 Drop the alias H = D::MessageHistory at test/domain_messages.rb:9 and write D::MessageHistory, its assertions and snapshot unchanged, red as the cc failure of 6.1, or by a red commit that keeps every row passing when the pin does not miscompile it, the design saying so [sprint 5] (test: make test-one T=test/domain_messages.rb)

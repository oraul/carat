# Tasks

The tasks of this change are numbered from theme 7, since the scopes t1-1 to t5-5 belong to the commits of the earlier run at 5d4a2888, which stay in this branch's history; its tasks are kept as a record in design.md (Earlier run at 5d4a2888 (superseded)). The merge of main put every file that run touched back to main's, with SPINEL_REF at d6d4a5f0, so each task below is delivered anew at the newest commit. The themes run in the order of the plan: the gate and the pin, the alias and the cycle the pin miscompiles (plan task 5, right after the pin moves and before the make check of the next theme), what else the pin breaks and its figures, the notes, the workarounds, the new support. A task is listed in the order it is delivered, which is not always the order of its number (8.3 comes before 8.2).

## 7. The gate and the pin

SPINEL_REF stays at d6d4a5f0 until 7.1 holds; 7.1 is measured in a scratch tree at the newest commit, with the carat fixes of themes 8 and 9 that the pin needs to compile.

- [x] 7.1 Gate the bump: make analysis-budget and make metrics-compare pass at the newest commit with their bounds as they stand, and every verify step takes 600 s or less, the figures in this design; else SPINEL_REF stays at d6d4a5f0, docs/deferred.md gets the regression entry with its per-pass table at both pins and the bisect's first bad commit, and the run stops to ask the user [sprint 1] (test: sh tools/spinel_pin_test.sh gate)
- [x] 7.2 Confirm at delivery the newest commit of Spinel's default branch with the remote listing and record it in full in this design, never 5d4a2888 [sprint 1] (test: sh tools/spinel_pin_test.sh newest)
- [x] 7.3 Pin SPINEL_REF at the newest commit of Spinel's default branch that 7.2 records, only after 7.1 holds, and move the pin test and its tools_test rows to the new and old pins [sprint 1] (test: sh tools/spinel_pin_test.sh pin)
- [x] 7.4 Confirm at the new pin that Spinel's header generator is unchanged, so make spinel-header leaves the vendored header as it is, and say so in the comment of the ported generator; a changed generator is ported in this change [sprint 1] (test: sh tools/spinel_pin_test.sh header)
- [x] 7.5 Type the name lists of the ported header generator so that it compiles with --strict-rbs at the new pin, which refuses its empty array literals as Array[untyped], and regenerates the vendored header with no diff [sprint 1] (test: sh tools/spinel_pin_test.sh generator)

## 8. The miscompiles the new pin brings

Plan task 5, delivered right after the pin moves, before the make check of theme 9, with the cycle that fails the same compile: the shard compile fails on both, so the cycle (8.3) is fixed before the alias (8.2), each with the test that turns green by it alone.

- [x] 8.1 Record in this design the cc failures at the new pin: make test-build fails in the C compiler on sp_Walker_initialize_entry (an sp_oint assigned to an sp_int member) and on sp_MessageHistory_initialize_entry1 (the generated C assigning sp_int to sp_StrArray*, -Werror=int-conversion, seen at 3f2edb3f), with the failing lines; or, if the pin no longer miscompiles them, say so and name the pin [sprint 5] (test: sh tools/spinel_pin_test.sh alias-cc)
- [x] 8.3 Break the require cycle of Walker and Motions by requiring Motions after the class Walker, so that Spinel makes no versioned initializer entry for Walker, whose Struct version-0 initializer fails the C compile of the editor and of every shard at the new pin [sprint 1] (test: make dev-build)
- [x] 8.2 Drop the alias H = D::MessageHistory at test/domain_messages.rb:9 and write D::MessageHistory, its assertions and snapshot unchanged, red as the cc failure of 8.1 in the shard compile that holds the test (a single compile of the test does not miscompile it at the new pin: the design says so), or by a red commit that keeps every row passing when the pin does not miscompile it [sprint 5] (test: make test-build-shard-1)

## 9. What else the pin breaks and its figures

- [x] 9.1 Type the receivers of two-argument slices that the new commit's compile of the runner still fails on (main typed ManifestCheck.check_actions already), since the new Spinel turns a slice of an untyped value into the new of every record with an initialize, whose versioned entry stores an integer into a pinned array; or say in the design that none is left once the alias is gone [sprint 1] (test: sh tools/spinel_pin_test.sh poly-slice)
- [x] 9.2 Record the test-build and diagnose seconds at the new pin beside d6d4a5f0's in the compile-time note of docs/spinel-notes.md [sprint 1] (test: sh tools/spinel_pin_test.sh timing)
- [x] 9.3 Record the SP_TIMING phase figures and the size of the generated C at d6d4a5f0 and at the new pin, for one editor test and for the runner, cold and with a warm cache, as the baseline of the build-time sprint [sprint 1] (test: sh tools/spinel_pin_test.sh baseline)
- [x] 9.4 Make a compile of one editor test refuse nothing at the new pin: the call of the private submit_job (PluginTasks, GitRequests) hands AsyncPort#submit one subclass of its signed base, which the new Spinel takes for the slot's type and --strict-rbs refuses as a dropped pin in test/editor_key_hints.rb and test/editor_motions.rb [sprint 1] (test: make test-one T=test/editor_key_hints.rb)
- [x] 9.5 Keep the pinned Array[ContainerListener] of FakeContainers unboxed in a compile of test/domain_reading_diagram.rb, whose warning the new Spinel prints [sprint 1] (test: make test-one T=test/domain_reading_diagram.rb)
- [x] 9.6 Lower the rows of tools/escape_budget.txt to the figures at the new pin, which widens far fewer slots (116 slots in the compile of bin/carat.rb against 1090 at d6d4a5f0), so the ratchet holds at what the new pin measures [sprint 1] (test: sh tools/spinel_pin_test.sh escape-rows)
- [x] 9.7 Keep the figures tests of the typing changes (tools/rbs_*_test.sh) at the pin their designs recorded, d6d4a5f0, instead of the Makefile's pin that the bump moves, so the figures an archived change measured stay checked as they are [sprint 1] (test: sh tools/spinel_pin_test.sh recorded-pins)

## 10. The notes and the concurrency facts

- [x] 10.1 Recheck the dated facts of docs/spinel-notes.md at the new pin [sprint 2] (test: sh tools/spinel_pin_test.sh facts)
- [x] 10.2 Recheck the open notes of docs/spinel-notes.md at the new pin, and name each pitfall that is gone with its workaround for theme 11 [sprint 2] (test: sh tools/spinel_pin_test.sh open-notes)
- [x] 10.3 Leave no note citing d6d4a5f0 as the pin [sprint 2] (test: sh tools/spinel_pin_test.sh pin-cites)
- [x] 10.4 Confirm the concurrency facts of docs/architecture.md at the new pin and move the commit its lines name [sprint 2] (test: sh tools/spinel_pin_test.sh concurrency)
- [x] 10.5 Measure the upstream probes of docs/deferred.md (U1, U2, S1 to S5) again at the new pin: move each Site line to the line the new pin holds and each band to the ratio the probe measures [sprint 2] (test: sh tools/spinel_pin_test.sh upstream-pin)

## 11. The workarounds

- [x] 11.1 Judge every workaround the notes name at the new pin with a probe and list each removal and each kept workaround in this change's design [sprint 3] (test: sh tools/spinel_pin_test.sh workarounds)
- [x] 11.2 Drop Position.sure and its calls (TextObjects.pair and Motions.add_start), whose pitfall is gone at the new pin, and refuse it in lint [sprint 3] (test: make test-one T=test/lint_class_methods.rb)
- [x] 11.3 Fill the array of ListTree#walk and ListTree#visit in place, whose empty-array pitfall is gone for them at the new pin [sprint 3] (test: make test-one T=test/use_cases_plugin_files.rb)
- [x] 11.4 Drop the two base-type hand-offs the pin no longer needs: CompletionPort's base raises as its siblings do instead of answering a request nobody fills, and PluginTasks and GitRequests call the port's submit with their own task instead of a private submit_job signed with the base [sprint 3] (test: make test-one T=test/use_cases_plugins.rb)

## 12. The new Spinel support

- [x] 12.1 Confirm each support the request names at the new pin with a reduced probe and record the probes and what they printed in this change's design [sprint 4] (test: sh tools/spinel_pin_test.sh support-probes)
- [x] 12.2 Adopt each support where it makes carat's code simpler, each with a row that fails before the rewrite, and list every place adopted and every candidate left with its reason in this design, none past ALLOC_BUDGET, SCENARIO_BUDGETS or ANALYSIS_ROUNDS [sprint 4] (test: sh tools/spinel_pin_test.sh adopt-places)

## 13. The tasks of the earlier run

The commits of the earlier run (the scopes t1-1 to t5-5) stay in this branch's history, and the check of the commit scopes (guard lows) reads each scope as a task of this tasks.md. Delivered last, so that the tasks they duplicate are done first.

- [x] 13.1 Name each scope of the earlier run's commits (1.1 to 1.5, 2.1 to 2.4, 3.1 to 3.3, 4.1, 5.1 to 5.5) in this tasks.md as a record: a (dup-of: ID) of the task of themes 7 to 12 that redoes it (design.md, Earlier run at 5d4a2888, names which), or a (gone: COMMAND) where its code is gone from main's tree, with no new test and no commit of those scopes [sprint 4] (test: git switch -q -c tdd-scopes-$$ && { sh tools/guard_lows_test.sh commit-scopes; r=$?; git switch -q --detach; git branch -q -D tdd-scopes-$$; exit $r; })

- [x] 1.1 Pin SPINEL_REF at the earlier run's commit [sprint 1] (dup-of: 7.3)
- [x] 1.2 Confirm the header generator unchanged at the earlier run's pin [sprint 1] (dup-of: 7.4)
- [x] 1.3 Record the test-build and diagnose seconds at the earlier run's pin [sprint 1] (dup-of: 9.2)
- [x] 1.4 Record the SP_TIMING phase figures at the earlier run's pin [sprint 1] (dup-of: 9.3)
- [x] 1.5 Type the receivers of two-argument slices at the earlier run's pin [sprint 1] (dup-of: 9.1)
- [x] 2.1 Recheck the dated facts of the notes at the earlier run's pin [sprint 2] (dup-of: 10.1)
- [x] 2.2 Recheck the open notes at the earlier run's pin [sprint 2] (dup-of: 10.2)
- [x] 2.3 Leave no note citing d6d4a5f0 as the pin, as the earlier run did [sprint 2] (dup-of: 10.3)
- [x] 2.4 Confirm the concurrency facts at the earlier run's pin [sprint 2] (dup-of: 10.4)
- [x] 3.1 Judge every workaround at the earlier run's pin [sprint 3] (dup-of: 11.1)
- [x] 3.2 Drop Position.sure and its three calls [sprint 3] (dup-of: 11.2)
- [x] 3.3 Fill the array of ListTree#walk and ListTree#visit in place [sprint 3] (dup-of: 11.3)
- [x] 4.1 Confirm each named support with a reduced probe at the earlier run's pin [sprint 4] (dup-of: 12.1)
- [x] 5.1 No task adopts the library support the proposal and sprint promise [sprint 4] (dup-of: 12.2)
- [x] 5.2 Missing space after = in rest =action.start_with?, code gone from main's ManifestCheck [sprint 1] (gone: grep -rn "rest =action" carat)
- [x] 5.3 The lint test of assignment spacing, a file main's tree does not hold [sprint 1] (gone: grep -rn "lint_assignment_spacing" test tools docs Makefile)
- [x] 5.4 Task 3.3 leaves no row that fails if ListTree goes back to returning arrays, the rows of 11.3 reach the walk and the visit [sprint 3] (dup-of: 11.3)
- [x] 5.5 Proposal says deferred.md stays as it is, a line this proposal does not hold [sprint 4] (gone: cat openspec/changes/spinel-bump-three/proposal.md openspec/changes/archive/2026-12-16-spinel-bump-three/proposal.md 2>/dev/null | grep -n "stays as it is")

## 14. Review round 1

- [x] 14.1 Position.sure lint matches any name that ends in Position: anchor the match of the Position.sure rule to a non-identifier character before Position, with a row for a name that only ends in Position (finding: Position.sure lint matches any name that ends in Position) [review] (test: make test-one T=test/lint_class_methods_names.rb)

## 15. Review round 2

- [x] 15.1 Default run of spinel_pin_test.sh fails group pr-text against the archived spinel-bump-two pr.md: check only the groups that change's header listed, in a fixed list, with a row for the group in tools_test.sh (finding: Default run of spinel_pin_test.sh fails group pr-text against the archived spinel-bump-two pr.md) [review] (test: sh tools/spinel_pin_test.sh pr-text)
- [x] 15.2 The rbs_*_test.sh 'the Makefile names a pin' row now tests a constant: read the Makefile's pin into live as rbs_helpers_test.sh does and measure that (finding: The rbs_*_test.sh 'the Makefile names a pin' row now tests a constant) [review] (test: sh tools/spinel_pin_test.sh live-pin)

## 16. Review round 3

- [x] 16.1 compile_root_cause_test.sh note group fails: open questions turned into Closed lines: accept a Closed at bullet for the questions closed at the pin, and keep the one question still open with its tried text, with the row in the note group (finding: compile_root_cause_test.sh note group fails: open questions turned into Closed lines) [review] (test: sh tools/compile_root_cause_test.sh note)
- [x] 16.2 Two blank lines in a row in tools_test.sh fail the tools-test-blank-line group: delete one of the two, the group naming the line of each second blank line (finding: Two blank lines in a row in tools_test.sh fail the tools-test-blank-line group) [review] (test: sh tools/tools_backlog_test.sh tools-test-blank-line)
- [x] 16.3 Lines added to the first 406 lines of deferred.md fail the plan-deferred-move pins: the entries need the Figures bullets, so the pin follows the line of the 30th From line, a row says so, and its history row still holds (finding: Lines added to the first 406 lines of deferred.md fail the plan-deferred-move pins) [review] (test: sh tools/workflow_test.sh plan-deferred-move)
- [x] 16.4 Position.sure rule misses a call written without parentheses: match Position.sure followed by a non-identifier character, with rows for the forms (finding: Position.sure rule misses a call written without parentheses) [review] (test: make test-one T=test/lint_class_methods_calls.rb)

## 17. Verify fixes

- [x] 17.1 Make the plans-into-deferred group follow the plan of spinel-bump-three to its archive path: the entry cites exactly one of the open and the dated archive path, and that file exists (test: sh tools/workflow_test.sh plans-into-deferred)
- [x] 17.2 Count only the exact probe rows in the group order check of tools_speed_test.sh, so the rows of the upstream-pin group are no timed probe, with a stub toolchain on its PATH (test: sh tools/tools_speed_test.sh order)
- [x] 17.3 Search the open and the archive path of the proposal in the gone search of 5.5, so it exits 1 before and after the archive [sprint 4] (dup-of: 5.5)

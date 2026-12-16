# Tasks

The tasks of this change are numbered from theme 7, since the scopes t1-1 to t5-5 belong to the commits of the earlier run at 5d4a2888, which stay in this branch's history; its tasks are kept as a record in design.md (Earlier run at 5d4a2888 (superseded)). The merge of main put every file that run touched back to main's, with SPINEL_REF at d6d4a5f0, so each task below is delivered anew at the newest commit. The themes run in the order of the plan: the gate and the pin, the alias the pin miscompiles (plan task 5, right after the pin moves and before the make check of the next theme), what the pin breaks and its figures, the notes, the workarounds, the new support.

## 7. The gate and the pin

SPINEL_REF stays at d6d4a5f0 until 7.1 holds; 7.1 is measured in a scratch tree at the newest commit.

- [ ] 7.1 Gate the bump: make analysis-budget and make metrics-compare pass at the newest commit with their bounds as they stand, and every verify step takes 600 s or less, the figures in this design; else SPINEL_REF stays at d6d4a5f0, docs/deferred.md gets the regression entry with its per-pass table at both pins and the bisect's first bad commit, and the run stops to ask the user [sprint 1] (test: sh tools/spinel_pin_test.sh gate)
- [ ] 7.2 Confirm at delivery the newest commit of Spinel's default branch with the remote listing and record it in full in this design, never 5d4a2888 [sprint 1] (test: sh tools/spinel_pin_test.sh newest)
- [ ] 7.3 Pin SPINEL_REF at the newest commit of Spinel's default branch that 7.2 records, only after 7.1 holds, and move the pin test and its tools_test rows to the new and old pins [sprint 1] (test: sh tools/spinel_pin_test.sh pin)
- [ ] 7.4 Confirm at the new pin that Spinel's header generator is unchanged, so make spinel-header leaves the vendored header as it is, and say so in the comment of the ported generator; a changed generator is ported in this change [sprint 1] (test: sh tools/spinel_pin_test.sh header)

## 8. The alias the new pin miscompiles

Plan task 5, delivered right after the pin moves, before the make check of theme 9.

- [ ] 8.1 Record in this design the cc failure at the new pin: make test-build fails in the C compiler on sp_MessageHistory_initialize_entry1 (the generated C assigning sp_int to sp_StrArray*, -Werror=int-conversion, seen at 3f2edb3f), with the failing line; or, if the pin no longer miscompiles the alias, say so and name the pin [sprint 5] (test: sh tools/spinel_pin_test.sh alias-cc)
- [ ] 8.2 Drop the alias H = D::MessageHistory at test/domain_messages.rb:9 and write D::MessageHistory, its assertions and snapshot unchanged, red as the cc failure of 8.1, or by a red commit that keeps every row passing when the pin does not miscompile it, the design saying so [sprint 5] (test: make test-one T=test/domain_messages.rb)

## 9. What the pin breaks and its figures

- [ ] 9.1 Type the receivers of two-argument slices that the new commit's compile of the runner still fails on (main typed ManifestCheck.check_actions already), since the new Spinel turns a slice of an untyped value into the new of every record with an initialize, whose versioned entry stores an integer into a pinned array [sprint 1] (test: sh tools/spinel_pin_test.sh poly-slice)
- [ ] 9.2 Record the test-build and diagnose seconds at the new pin beside d6d4a5f0's in the compile-time note of docs/spinel-notes.md [sprint 1] (test: sh tools/spinel_pin_test.sh timing)
- [ ] 9.3 Record the SP_TIMING phase figures and the size of the generated C at d6d4a5f0 and at the new pin, for one editor test and for the runner, cold and with a warm cache, as the baseline of the build-time sprint [sprint 1] (test: sh tools/spinel_pin_test.sh baseline)

## 10. The notes and the concurrency facts

- [ ] 10.1 Recheck the dated facts of docs/spinel-notes.md at the new pin [sprint 2] (test: sh tools/spinel_pin_test.sh facts)
- [ ] 10.2 Recheck the open notes of docs/spinel-notes.md at the new pin, and name each pitfall that is gone with its workaround for theme 11 [sprint 2] (test: sh tools/spinel_pin_test.sh open-notes)
- [ ] 10.3 Leave no note citing d6d4a5f0 as the pin [sprint 2] (test: sh tools/spinel_pin_test.sh pin-cites)
- [ ] 10.4 Confirm the concurrency facts of docs/architecture.md at the new pin and move the commit its lines name [sprint 2] (test: sh tools/spinel_pin_test.sh concurrency)

## 11. The workarounds

- [ ] 11.1 Judge every workaround the notes name at the new pin with a probe and list each removal and each kept workaround in this change's design [sprint 3] (test: sh tools/spinel_pin_test.sh workarounds)
- [ ] 11.2 Drop Position.sure and its calls (TextObjects.pair and Motions.add_start), whose pitfall is gone at the new pin, and refuse it in lint [sprint 3] (test: make test-one T=test/lint_class_methods.rb)
- [ ] 11.3 Fill the array of ListTree#walk and ListTree#visit in place, whose empty-array pitfall is gone for them at the new pin [sprint 3] (test: make test-one T=test/use_cases_plugin_files.rb)

## 12. The new Spinel support

- [ ] 12.1 Confirm each support the request names at the new pin with a reduced probe and record the probes and what they printed in this change's design [sprint 4] (test: sh tools/spinel_pin_test.sh support-probes)
- [ ] 12.2 Adopt each support where it makes carat's code simpler, each with a row that fails before the rewrite, and list every place adopted and every candidate left with its reason in this design, none past ALLOC_BUDGET, SCENARIO_BUDGETS or ANALYSIS_ROUNDS [sprint 4] (test: sh tools/spinel_pin_test.sh adopt-places)

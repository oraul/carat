# Tasks

The themes run in the order of the plan: the gate and the pin with the fixes its compile needs (plan task 1), the slot where a ProgramJob and an AsyncTask meet (plan task 5, right after the pin moves and before the make check of the next theme), what else the pin breaks and its figures (plan task 1), the notes (plan task 2), the workarounds (plan task 3), the new support (plan task 4). A start applies one theme. A task is listed in the order it is delivered.

## 1. The gate and the pin

SPINEL_REF stays at 22c7b3d3 until 1.5 holds. The gate is measured with the toolchain of this worktree (`make toolchain SPINEL_REF=...`, whose `tmp/.toolchain` and `tmp/.spinel` are real directories of its own), on a tree with the two fixes the pin's compile of the test runner needs (1.2 and 1.3) and the escape rows at the pin (1.4).

- [x] 1.1 Confirm at delivery the newest commit of Spinel's default branch with the remote listing and record it in full in this design, never 22c7b3d3, an older commit, or a fork [sprint 1] (test: sh tools/spinel_pin_test.sh newest)
- [x] 1.2 Keep the readers of the two Spill doubles (test/plugins_program_task.rb and test/plugins_program_task_limit.rb) typed: at the new pin the compile of the whole test runner widens their killed reader to untyped, which the widen guard fails [sprint 1] (test: make widen-origins T=test/runner/run_all.rb)
- [x] 1.3 Give the time setter of ManualAsync a name no other class holds, so that the shards that never set it no longer compile a never-bound parameter of now=, which the escape ratchet fails [sprint 1] (test: make test-build-shard-2)
- [x] 1.4 Lower the rows of tools/escape_budget.txt to the figures at the new pin where they fall, never raise one [sprint 1] (test: sh tools/spinel_pin_test.sh escape-rows)
- [x] 1.5 Gate the bump: make analysis-budget and make metrics-compare pass at the new pin with their bounds as they stand, and every verify step takes 600 s or less, the figures in this design with the pin they were measured at; else SPINEL_REF stays at 22c7b3d3, docs/deferred.md gets the regression with its figures at both pins, and the run stops to ask the user [sprint 1] (test: sh tools/spinel_pin_test.sh gate)
- [x] 1.6 Pin SPINEL_REF at the commit 1.1 records, only after 1.5 holds, and move the pin test and its tools_test rows to the new and old pins [sprint 1] (test: sh tools/spinel_pin_test.sh pin)
- [x] 1.7 Confirm at the new pin that Spinel's header generator is unchanged, so make spinel-header leaves the vendored header as it is, and say so in the comment of the ported generator [sprint 1] (test: sh tools/spinel_pin_test.sh header)

## 2. The slot where a ProgramJob and an AsyncTask meet

- [x] 2.1 Find at the new pin, with make widen-origins and make build, the slot where a ProgramJob and an AsyncTask meet, and record in this design the slot, its file and line, and the lines the widen guard printed there; where the pin no longer widens it, record what make widen-origins prints there and say so, naming the pin [sprint 5] (test: sh tools/spinel_pin_test.sh program-job-slot)

## 3. What else the pin breaks and its figures

- [x] 3.1 Record the test-build and diagnose seconds at the new pin beside 22c7b3d3's in the compile-time note of docs/spinel-notes.md [sprint 1] (test: sh tools/spinel_pin_test.sh timing)
- [x] 3.2 Record the SP_TIMING phase figures and the size of the generated C at 22c7b3d3 and at the new pin, for one editor test and for the runner, cold and with a warm cache, as the build-time baseline [sprint 1] (test: sh tools/spinel_pin_test.sh baseline)

## 4. The notes and the concurrency facts

- [x] 4.1 Recheck the dated facts of docs/spinel-notes.md at the new pin [sprint 2] (test: sh tools/spinel_pin_test.sh facts)
- [x] 4.2 Recheck the open notes of docs/spinel-notes.md at the new pin, and name each pitfall that is gone with its workaround for theme 5 [sprint 2] (test: sh tools/spinel_pin_test.sh open-notes)
- [x] 4.3 Leave no note citing 22c7b3d3 as the pin [sprint 2] (test: sh tools/spinel_pin_test.sh pin-cites)
- [x] 4.4 Confirm the concurrency facts of docs/architecture.md at the new pin and move the commit its lines name [sprint 2] (test: sh tools/spinel_pin_test.sh concurrency)
- [x] 4.5 Measure the upstream probes of docs/deferred.md (U1, U2, S1 to S5) again at the new pin: move each Site line and each band to what the probe measures [sprint 2] (test: sh tools/spinel_pin_test.sh upstream-pin)

## 5. The workarounds

- [x] 5.1 Judge every workaround the notes name at the new pin with a probe and list each removal and each kept workaround in this design [sprint 3] (test: sh tools/spinel_pin_test.sh workarounds)
- [x] 5.2 Take Mode.visual_kind back to a case on the constants, the `when CONST` pitfall being gone at the new pin, rewrite its note as a fact and delete the half of its backlog entry [sprint 3] (test: sh tools/spinel_pin_test.sh when-const)
- [x] 5.3 Drop the private submit of CommandContainers that hands a task to the port as its base, the pitfall of the entries being gone at the new pin [sprint 3] (test: make test-one T=test/adapters_command_containers.rb)
- [x] 5.4 Drop the private submit of FakeContainers that hands a call to the port as its base [sprint 3] (test: make test-one T=test/doubles_fake_containers.rb)
- [x] 5.5 Drop the private submit of InputController that hands the idle task to the port as its base [sprint 3] (test: make test-one T=test/adapters_input_controller_background.rb)
- [x] 5.6 Drop the private submit of ReadingRebuild that hands a task to the port as its base [sprint 3] (test: make test-one T=test/drivers_reading_rebuild.rb)
- [x] 5.7 Move the pin of the plan-deferred-move group from 413 to 420, the line of the 30th entry's From line after the figures bullets task 4.5 added inside the first 30 entries of docs/deferred.md [sprint 3] (test: sh tools/workflow_test.sh plan-deferred-move)
- [x] 5.8 Write the three closed notes (PluginLink, the desugar, the runner links) as "Closed at SHA: the question" again, still closed at the new pin, as the root-cause note group reads them [sprint 3] (test: sh tools/spinel_pin_test.sh closed-notes)
- [x] 5.9 Write the link of a PluginEntry through link= and drop its attach, whose versioned-entry pitfall a revert showed gone at the new pin [sprint 3] (test: make test-one T=test/use_cases_plugins.rb)

## 6. The new Spinel support

- [x] 6.1 Confirm each support that landed after 22c7b3d3 and could touch carat's code with a reduced probe and record the probes and what they printed in this design [sprint 4] (test: sh tools/spinel_pin_test.sh support-probes)
- [x] 6.2 Adopt each support where it makes carat's code simpler, each with a row that fails before the rewrite, and list every place adopted and every candidate left with its reason in this design, none past ALLOC_BUDGET, SCENARIO_BUDGETS or ANALYSIS_ROUNDS [sprint 4] (test: sh tools/spinel_pin_test.sh adopt-places)

## 7. Review findings

- [ ] 7.1 Queue pin comments and test names still say only the Tools test speed bullet is dropped (finding: Queue pin comments and test names still say only the Tools test speed bullet is dropped) [review] (test: sh tools/workflow_test.sh plans-into-queue-pin)

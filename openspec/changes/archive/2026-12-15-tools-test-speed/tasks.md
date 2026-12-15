# Tasks

## 1. The tools tests: a stamp that stays, a scoped run, measured gains

- [x] 1.1 The stubs of build_repeats_test.sh, rbs_guard_test.sh, and rbs_strict_test.sh pass BUILD_STAMP under their own stub directory, and a run of their build groups leaves the real build/build.stamp as it was [sprint 1] (test: sh tools/tools_speed_test.sh stamp)
- [x] 1.2 TOOLS_TEST_ONLY makes tools_test.sh run only the rows of its groups and print which ran, unset runs every row, and an unknown group is refused with exit 2 [sprint 1] (test: sh tools/tools_speed_test.sh filter)
- [x] 1.3 tools/tools_scope.sh maps a tools script to its own groups, the tools tests that name it, and its section [sprint 1] (test: sh tools/tools_speed_test.sh scope-map)
- [x] 1.4 The map sends docs/, the Makefile, .claude/, the shared helpers, and every path it does not know to every group [sprint 1] (test: sh tools/tools_speed_test.sh scope-all)
- [x] 1.5 make tools-test-changed runs the groups of the diff from BASE (default origin/main) through TOOLS_TEST_ONLY [sprint 1] (test: sh tools/tools_speed_test.sh changed)
- [x] 1.6 The tools-test stage of verify and CI's tools-test step pass no TOOLS_TEST_ONLY, and the count of a full run is the same [sprint 1] (test: sh tools/tools_speed_test.sh full)
- [x] 1.7 contributor.md tells the contributor to iterate on the task's own command plus make tools-test-changed, within its budget [sprint 1] (test: sh tools/tools_speed_test.sh contributor)
- [x] 1.8 docs/conventions.md and docs/workflow.md name make tools-test-changed and TOOLS_TEST_ONLY [sprint 1] (test: sh tools/tools_speed_test.sh scoped-docs)
- [x] 1.9 TOOLS_TEST_TIMES=FILE records the seconds of each case, pooled or serial [sprint 1] (test: sh tools/tools_speed_test.sh times)
- [x] 1.10 design.md records the start figures at the pin, the seconds of the slowest groups, and the row counts of tools_test.sh and every script it runs [sprint 1] (test: sh tools/tools_speed_test.sh design)
- [x] 1.11 No script that tools_test.sh runs holds fewer assertion calls than design.md lists [sprint 1] (test: sh tools/tools_speed_test.sh rows)
- [x] 1.12 A case of tools_test.sh sees no TOOLS_TEST_ONLY, TOOLS_TEST_LIST, or TOOLS_TEST_TIMES, so a nested run is whole and keeps its own file [sprint 1] (test: sh tools/tools_speed_test.sh env)
- [x] 1.13 workflow_test.sh with no group runs its default list in shares side by side, the 270 s of one process cut to the longest share [sprint 1] (test: sh tools/tools_speed_test.sh workflow-shards)
- [x] 1.14 The timed probes run first and the longest pooled cases next, so the pool never drains for a probe while a long case runs [sprint 1] (test: sh tools/tools_speed_test.sh order)
- [x] 1.15 The rows that run first sit below the first banner of tools_test.sh, so no slice of tools_backlog_test.sh holds them [sprint 1] (test: sh tools/tools_speed_test.sh order-slices)

## 2. The workflow: the PATH of the proof, the merger's lookup, check stages detached and flagged

- [x] 2.1 A task whose command runs spinel or spin by bare name is confirmed by tdd under runs_at and prove_gone [sprint 2] (test: sh tools/workflow_test.sh tdd-path-spinel)
- [x] 2.2 A command that runs ruby reaches the refusing stub of tools/noruby under runs_at and under prove_gone [sprint 2] (test: sh tools/workflow_test.sh tdd-path-ruby)
- [x] 2.3 The PATH of both is the one make gives a recipe, and the memo keys and verdicts of existing tasks are unchanged [sprint 2] (test: sh tools/workflow_test.sh tdd-path-order)
- [x] 2.4 workflow.sh's usage text says the PATH [sprint 2] (test: sh tools/workflow_test.sh tdd-path-usage)
- [x] 2.5 The merger's prompt in deliver.js hands it the lookup with the full branch, head=OWNER:BRANCH [sprint 2] (test: sh tools/workflow_test.sh merger-head-prompt)
- [x] 2.6 merger.md step 1 says the head is the full branch name, its type/ prefix included, within its 8 KiB budget [sprint 2] (test: sh tools/workflow_test.sh merger-head-doc)
- [x] 2.7 The guard admits the read of a head of type/NAME and refuses head=OWNER:NAME, saying the head is the full branch [sprint 2] (test: sh tools/workflow_test.sh merger-head-guard)
- [x] 2.8 Verify starts each check stage detached into a log under build/workflow/CHANGE/ named after the stage and the head, its process group recorded [sprint 2] (test: sh tools/workflow_test.sh stage-start)
- [x] 2.9 Verify waits on a stage in runner starts of at most 540 s, the log's run-exit line deciding, and a long stage reports its real exit and the tail of its output [sprint 2] (test: sh tools/workflow_test.sh stage-wait)
- [x] 2.10 A wait whose output ends in still running is followed by another wait, never a contributor start or a second run [sprint 2] (test: sh tools/workflow_test.sh stage-still)
- [x] 2.11 A stage still running at 800 s has its group ended (TERM, then KILL) and fails verify with its seconds, the ceiling, and its output's tail [sprint 2] (test: sh tools/workflow_test.sh stage-ceiling)
- [x] 2.12 A wait at a moved head fails, and a stage that ended without its run-exit line fails at once with that reason [sprint 2] (test: sh tools/workflow_test.sh stage-head)
- [x] 2.13 The tdd proof keeps its own behavior and rows, sharing the detached start and wait with the stages where the code allows [sprint 2] (test: sh tools/workflow_test.sh stage-tdd-kept)
- [x] 2.14 docs/workflow.md step 4 says every check stage runs detached with waits of at most 540 s and a ceiling of 800 s a stage [sprint 2] (test: sh tools/workflow_test.sh stage-docs)
- [x] 2.15 Each check stage's seconds are measured where it runs and recorded under build/workflow/CHANGE/, a line per stage and head [sprint 2] (test: sh tools/workflow_test.sh stage-seconds)
- [x] 2.16 A stage that passes at or over 450 s is flagged by name with its seconds and the line in verify's report, a stage under it is not [sprint 2] (test: sh tools/workflow_test.sh stage-flag)
- [x] 2.17 The flag never fails or skips a stage and never raises the 800 s ceiling [sprint 2] (test: sh tools/workflow_test.sh stage-flag-pass)
- [x] 2.18 docs/workflow.md names the warning line of 450 s [sprint 2] (test: sh tools/workflow_test.sh stage-flag-docs)

## 3. A local check the way CI runs it

- [x] 3.1 A check named tools-test-ci runs make tools-test with SPINEL_SRC at an empty directory, so a test that reads Spinel's sources without CI providing them fails locally [sprint 3] (test: sh tools/tools_speed_test.sh ci-source)
- [x] 3.2 The check never touches the real tmp/.spinel, its listing and checked-out commit the same before and after [sprint 3] (test: sh tools/tools_speed_test.sh ci-real-spinel)
- [x] 3.3 A fixture that reads SPINEL_SRC's sources fails under the check and passes with the source [sprint 3] (test: sh tools/tools_speed_test.sh ci-fixture)
- [x] 3.4 The check runs in a clone at depth 2 when the design measures it affordable, and a fixture that reads history past a first parent fails there and passes in a full clone [sprint 3] (test: sh tools/tools_speed_test.sh ci-shallow)
- [x] 3.5 The check runs the rows of make tools-test, none skipped, and docs/conventions.md names it and when to run it [sprint 3] (test: sh tools/tools_speed_test.sh ci-docs)
- [x] 3.6 The check's command sees no MAKELEVEL, MAKEFLAGS, or MFLAGS of the make that started it, as in CI [sprint 3] (test: sh tools/tools_speed_test.sh ci-make-env)
- [x] 3.7 The check's command sees none of the TOOLS_CI variables, so the check's own tests pass inside it [sprint 3] (test: sh tools/tools_speed_test.sh ci-env)

## 4. Review round 1 of the delivery

- [x] 4.1 Three tools_speed_test.sh groups (design, order, order-slices) are never run by make tools-test (finding: Three tools_speed_test.sh groups (design, order, order-slices) are never run by make tools-test) [review] (test: sh tools/tools_speed_test.sh wired)
- [x] 4.2 workflow_test.sh with no group passes with 0/0 when its default list cannot be read (finding: workflow_test.sh with no group passes with 0/0 when its default list cannot be read) [review] (test: sh tools/tools_speed_test.sh workflow-empty)
- [x] 4.3 tools_ci.sh leaves its clones in TMPDIR when interrupted (finding: tools_ci.sh leaves its clones in TMPDIR when interrupted) [review] (test: sh tools/tools_speed_test.sh ci-trap)

- [x] 4.4 A deleted tools test script makes make tools-test-changed fail with unknown group (finding: A deleted tools test script makes make tools-test-changed fail with unknown group) [review] (test: sh tools/tools_speed_test.sh scope-deleted)

## 5. Review round 1.3 of the delivery

- [x] 5.1 A relative TOOLS_TEST_TIMES path is truncated in one directory and written in another (finding: A relative TOOLS_TEST_TIMES path is truncated in one directory and written in another) [review] (test: sh tools/tools_speed_test.sh times-relative)
- [x] 5.2 group_stamp can leave its planted stamp in the real build/build.stamp when interrupted (finding: group_stamp can leave its planted stamp in the real build/build.stamp when interrupted) [review] (test: sh tools/tools_speed_test.sh stamp-trap)
- [x] 5.3 A new tools test script that tools_test.sh does not run gives a scoped run that passes with 0 rows (finding: A new tools test script that tools_test.sh does not run gives a scoped run that passes with 0 rows) [review] (test: sh tools/tools_speed_test.sh scope-empty)

## 6. Review round 1.4 of the delivery

- [x] 6.1 tools_ci.sh trap on TERM runs only after the foreground check ends (finding: tools_ci.sh trap on TERM runs only after the foreground check ends) [review] (test: sh tools/tools_speed_test.sh ci-trap-fg)
- [x] 6.2 stamp and stamp-trap groups both plant and restore the real build/build.stamp with no mutual exclusion (finding: stamp and stamp-trap groups both plant and restore the real build/build.stamp with no mutual exclusion) [review] (test: sh tools/tools_speed_test.sh stamp-lock)

## 7. Review round 1.5 of the delivery

- [x] 7.1 stamp_lock takeover of a dead holder's lock can remove a live run's lock (finding: stamp_lock takeover of a dead holder's lock can remove a live run's lock) [review] (test: sh tools/tools_speed_test.sh stamp-steal)

## 8. Review round 1.6 of the delivery

- [x] 8.1 WORKFLOW_TEST_SHARDS=0 or a non-number runs no group and exits 0 (finding: WORKFLOW_TEST_SHARDS=0 or a non-number runs no group and exits 0) [review] (test: sh tools/tools_speed_test.sh workflow-shards-bad)

## 9. Verify failure 1 of the delivery

- [x] 9.1 The design of the change is found among the archives, not the design of its planning change [sprint 1] (test: sh tools/tools_speed_test.sh design-found)
- [x] 9.2 The stamp, stamp-trap, stamp-lock, and stamp-steal rows run in turn, never side by side in the pool [sprint 1] (test: sh tools/tools_speed_test.sh stamp-serial)

## 10. Review round 2.1 of the delivery

- [ ] 10.1 Plan tasks 4 to 8 are deferred though the delivery finished them (finding: Plan tasks 4 to 8 are deferred though the delivery finished them) [review] (test: sh tools/tools_speed_test.sh deferred-served)

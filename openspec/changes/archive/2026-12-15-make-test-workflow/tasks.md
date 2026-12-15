# Tasks

Each plan task is a theme, in the order of the dependence: the measurement (plan task 1), the up-to-date check and make test-one (task 2), the Makefile review that shares that check (task 4), the runner path of make test-one (task 3), the faster suite (task 5), the workflow's own steps (task 6). The sprint number of a task is its plan task.

## 1. Measure the suite and the inner loop, part by part

- [x] 1.1 tools/run_tests.sh records the milliseconds of each test it runs in times.tsv beside the outputs, in the order of the tests [sprint 1] (test: sh tools/test_timing_test.sh run-times)
- [x] 1.2 make test-one keeps Spinel's phase report of its compile in build/test-one/NAME.timing and prints the unit summary of dev_compile [sprint 1] (test: sh tools/test_timing_test.sh one-report)
- [x] 1.3 tools/test_timing.sh report prints the seconds of each part from the phase reports, the times file, and the part seconds [sprint 1] (test: sh tools/test_timing_test.sh report)
- [x] 1.4 tools/test_timing.sh slowest ranks the tests to run by their seconds and to compile by what they load [sprint 1] (test: sh tools/test_timing_test.sh slowest)
- [x] 1.5 make test-timing times each part of PARTS and prints the report [sprint 1] (test: sh tools/test_timing_test.sh target)
- [x] 1.6 tools/test_timing.sh counts prints the assertions of every test and fails on a count that dropped or a test that vanished against BASE [sprint 1] (test: sh tools/test_timing_test.sh counts)
- [x] 1.7 design.md records the figures at the pin, the slowest tests, the repeated setups, and each candidate gain for the inner loop and for CI [sprint 1] (test: sh tools/test_timing_test.sh design)

## 2. make test-one skips a compile nothing changed, and never runs a stale binary

- [x] 2.1 tools/up_to_date.sh check says up to date only when the binary, its stamp, and the key of Spinel, the flags, and the pin agree and no file of the load graph is newer [sprint 2] (test: sh tools/up_to_date_test.sh check)
- [x] 2.2 The stamp is written only after a compile that passed, and a compile that fails or warns leaves no binary and no stamp [sprint 2] (test: sh tools/up_to_date_test.sh stamp)
- [x] 2.3 make test-one skips the compile and says so when up to date, recompiles on a changed test, loaded file, flag, pin, or Spinel, and compares the snapshot on every call [sprint 2] (test: sh tools/up_to_date_test.sh test-one)
- [x] 2.4 docs/conventions.md says what make test-one skips and when [sprint 2] (test: sh tools/up_to_date_test.sh docs-one)
- [x] 2.5 design.md records the seconds of an unchanged rerun of make test-one T=test/domain_buffer.rb before and after [sprint 2] (test: sh tools/up_to_date_test.sh figures-one)

## 3. Every build and test rule of the Makefile: no compile without a change, no needless step

- [x] 3.1 dev_compile (dev-build, the shards of test-build, bench-budget) skips its compile when up to date, recompiles on a change, and leaves no binary after a failed or warned compile [sprint 4] (test: sh tools/up_to_date_test.sh dev-compile)
- [x] 3.2 types and gen-config skip their compile when up to date by the same check and leave no binary after a failed or warned compile [sprint 4] (test: sh tools/up_to_date_test.sh types-gen-config)
- [x] 3.3 The duplicated or needless steps the review found are removed or shared, no stage, check, assertion, or snapshot comparison dropped, the checks before and after listed in the design [sprint 4] (test: sh tools/up_to_date_test.sh steps)
- [x] 3.4 docs/conventions.md's command table says what dev-build, test-build, bench-budget, types, and gen-config skip [sprint 4] (test: sh tools/up_to_date_test.sh docs-makefile)
- [x] 3.5 design.md records the seconds of make check and make stages before and after [sprint 4] (test: sh tools/up_to_date_test.sh figures-makefile)

## 4. make test-one runs the named test from an up-to-date runner

- [x] 4.1 make test-one runs the test from build/test/run_all when the shard that holds it is up to date for every file it loads [sprint 3] (test: sh tools/up_to_date_test.sh runner-path)
- [x] 4.2 make test-one compiles the test alone when the test or a file it loads is newer than its shard, or the runner is missing, failed, or warned, and a test missing from the runner never passes [sprint 3] (test: sh tools/up_to_date_test.sh single-path)
- [x] 4.3 The output of the test equals its snapshot byte for byte on both paths [sprint 3] (test: sh tools/up_to_date_test.sh both-paths)
- [x] 4.4 docs/conventions.md says which path make test-one runs and when [sprint 3] (test: sh tools/up_to_date_test.sh docs-runner)
- [x] 4.5 design.md records the seconds of each path [sprint 3] (test: sh tools/up_to_date_test.sh figures-runner)

## 5. The suite itself, faster, with no check lost

- [x] 5.1 A row of tools-test fails when the assertions of a test dropped against the record, wired into tools/tools_test.sh [sprint 5] (test: sh tools/suite_faster_test.sh counts-row)
- [x] 5.2 The tools tests' own gain the design names, its seconds before and after recorded, no row lost [sprint 5] (test: sh tools/suite_faster_test.sh tools-gain)
- [x] 5.3 The generators check's gain the design names, its seconds before and after recorded, no step lost [sprint 5] (test: sh tools/suite_faster_test.sh generators-gain)
- [x] 5.4 The test programs' gain the design names (shared harness setup, a setup computed once, repeated scenarios grouped), its seconds before and after recorded, no assertion, snapshot, or test lost [sprint 5] (test: sh tools/suite_faster_test.sh harness-gain)
- [x] 5.5 docs/deferred.md holds the entry for the test that make test-one cannot compile in 1,200 s (adapters_frame_presenter), with the figures of the design, for Spinel's side [sprint 5] (test: sh tools/suite_faster_test.sh deferred-frame)

## 6. The workflow's own steps, proposed with numbers

- [x] 6.1 design.md lists each change to the workflow's own steps that tasks 1 to 5 suggest, each with its measured seconds per delivery [sprint 6] (test: sh tools/workflow_steps_test.sh proposals)
- [x] 6.2 docs/conventions.md and docs/workflow.md name every command tasks 2 to 5 changed, and fail a row while they name the old behavior [sprint 6] (test: sh tools/workflow_steps_test.sh docs-commands)
- [x] 6.3 A change to deliver.js or tools/workflow.sh is applied only once the user approves it, with a row that fails before it; one not approved goes whole to docs/deferred.md with its numbers [sprint 6] (test: sh tools/workflow_steps_test.sh approved-or-deferred)

## 7. Findings of review round 1.1

- [x] 7.1 generators copy sits at a predictable path in the shared temporary directory (finding: generators copy sits at a predictable path in the shared temporary directory) [review] (test: sh tools/suite_faster_test.sh generators-owner)
- [x] 7.2 lock takeover of a dead run can be won by two runs at once (finding: lock takeover of a dead run can be won by two runs at once) [review] (test: sh tools/suite_faster_test.sh generators-takeover)
- [x] 7.3 deferred entry on content-keyed stamps for dev-build, test-build, and bench-budget (verify-speed) still says to be weighed after make-test-workflow task 4 (finding: deferred entry on content-keyed stamps still says to be weighed after make-test-workflow task 4) [review] (test: sh tools/suite_faster_test.sh deferred-stamps)

## 8. Findings of review round 1.2

- [x] 8.1 eval of GIT_CONFIG_COUNT from the environment runs any text it holds (finding: eval of GIT_CONFIG_COUNT from the environment runs any text it holds) [review] (test: sh tools/suite_faster_test.sh gitconfig-count)
- [x] 8.2 Stamps ignore the warning guard, so a tightened guard is skipped as up to date (finding: Stamps ignore the warning guard, so a tightened guard is skipped as up to date) [review] (test: sh tools/up_to_date_test.sh guard-key)

## 9. Findings of review round 1.3

- [x] 9.1 A run killed between making the lock and writing its pid leaves a lock no run can take over (finding: A run killed between making the lock and writing its pid leaves a lock no run can take over) [review] (test: sh tools/suite_faster_test.sh generators-nopid)
- [x] 9.2 A GIT_CONFIG_COUNT with a leading zero aborts the tools test with Illegal number (finding: A GIT_CONFIG_COUNT with a leading zero aborts the tools test with Illegal number) [review] (test: sh tools/suite_faster_test.sh gitconfig-zeros)

## 10. Findings of review round 1.4

- [x] 10.1 A claim directory left by a killed takeover leaves the dead lock for good (finding: A claim directory left by a killed takeover leaves the dead lock for good) [review] (test: sh tools/suite_faster_test.sh generators-staleclaim)

## 11. Findings of review round 1.5

- [x] 11.1 Two runs can both remove a stale takeover claim and both take over the same dead lock (finding: Two runs can both remove a stale takeover claim and both take over the same dead lock) [review] (test: sh tools/suite_faster_test.sh generators-reapclaim)
- [x] 11.2 A lock whose pid was reused by another live process is never taken over (finding: A lock whose pid was reused by another live process is never taken over) [review] (test: sh tools/suite_faster_test.sh generators-pidreuse)

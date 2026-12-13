# Tasks

## 1. Memoize the tdd proof and run at most 2 proofs at once

- [x] 1.1 tdd records each verdict a run came out with as wanted under build/workflow/memo/ and reads it instead of running the pair again: a pair already proven runs nothing, and a refusal is never stored [sprint 1] (test: sh tools/workflow_test.sh tdd-memo-hit)
- [x] 1.2 The memo is keyed by the commit, the normalized command, the sha256 of tmp/.toolchain/bin/spinel, and the pin: a new commit, another toolchain, or another pin runs again [sprint 1] (test: sh tools/workflow_test.sh tdd-memo-key)
- [x] 1.3 tdd runs at most 2 proofs at once and prints the same confirmed and refused lines in the order of the tasks [sprint 1] (test: sh tools/workflow_test.sh tdd-memo-parallel)
- [x] 1.4 docs/workflow.md and the header of tools/workflow.sh say the memo, where it lives, and the 2 proofs at once [sprint 1] (test: sh tools/workflow_test.sh tdd-memo-docs)

## 2. Fold make diagnose's live legs into the compiles that already run

- [x] 2.1 dev-build and test-build compile with SPINEL_WARN_UNRESOLVED=1 and fail on an unresolved warning line of a stub spinel [sprint 2] (test: sh tools/build_repeats_test.sh unresolved-dev)
- [x] 2.2 test-one, build, and gen-config compile with SPINEL_WARN_UNRESOLVED=1 and fail on an unresolved warning line of a stub spinel [sprint 2] (test: sh tools/build_repeats_test.sh unresolved-others)
- [x] 2.3 diagnose leaves FAST_STAGES and CHECK_STAGES, and make diagnose and make diagnose-one stay [sprint 2] (test: sh tools/build_repeats_test.sh stages)
- [x] 2.4 The stages tools/workflow.sh names for a code change no longer include diagnose [sprint 2] (test: sh tools/build_repeats_test.sh workflow-stages)
- [x] 2.5 The design records why each leg of diagnose is covered and the seconds of verify before and after, and docs/conventions.md says the new rule [sprint 2] (test: sh tools/build_repeats_test.sh diagnose-docs)

## 3. Run the tests 4 at a time, the results in the original order

- [x] 3.1 tools/run_tests.sh prints each test's line and diff in the order of its arguments, with the summary line and the exit status of one job, byte for byte against a run of one job [sprint 3] (test: sh tools/build_repeats_test.sh tests-order)
- [x] 3.2 tools/run_tests.sh runs 4 tests at once, each in a process of its own [sprint 3] (test: sh tools/build_repeats_test.sh tests-four)
- [x] 3.3 The design records the seconds of make test-run before and after, and docs/conventions.md says the 4 at once [sprint 3] (test: sh tools/build_repeats_test.sh tests-docs)

## 4. Run generators-check as a second CI job

- [x] 4.1 .github/workflows/ci.yml runs make generators-check in a second job, and spin no longer runs it [sprint 4] (test: sh tools/build_repeats_test.sh ci-jobs)
- [x] 4.2 The second job has the scope decision of tools/ci_scope.sh, the toolchain and unit caches, and the refusing ruby of spin [sprint 4] (test: sh tools/build_repeats_test.sh ci-job-setup)
- [x] 4.3 The design says how the second job reports to the required checks, and docs/conventions.md says the two jobs [sprint 4] (test: sh tools/build_repeats_test.sh ci-docs)

## 5. Guard against an analysis regression on a bump

- [x] 5.1 tools/analysis_budget.sh fails a root whose analysis milliseconds over its an_cls_facts milliseconds exceed a bound, real d6d4a5f0 lines passing and real 5d4a2888 lines failing [sprint 5] (test: sh tools/build_repeats_test.sh budget-ratio)
- [x] 5.2 The Makefile holds the bounds, the runner's and the other roots', set at the d6d4a5f0 figures and only ever tightened [sprint 5] (test: sh tools/build_repeats_test.sh budget-bounds)
- [x] 5.3 tools/metrics.sh records and compares with main the total rounds, an_settle_seed_boxes changed=, and infer_write_types calls, failing when one grew [sprint 5] (test: sh tools/build_repeats_test.sh metrics-fields)
- [x] 5.4 tools/build_baseline.sh has a true analysis column, the analysis phase itself [sprint 5] (test: sh tools/build_repeats_test.sh baseline-analysis)
- [x] 5.5 The Makefile comment says the measured 28 s, and the peak memory is recorded through make [sprint 5] (test: sh tools/build_repeats_test.sh budget-memory)
- [x] 5.6 The design records the figures each bound was set from, at d6d4a5f0 and 5d4a2888 [sprint 5] (test: sh tools/build_repeats_test.sh budget-figures)

## 6. Review round 1.1

- [x] 6.1 The runner's ratio bound 6.2 sits 2 percent over the highest figure the design records (finding: The runner's ratio bound 6.2 sits 2 percent over the highest figure the design records) [review] (test: sh tools/build_repeats_test.sh review-ratio-repeat)
- [x] 6.2 Running 4 tests at once exposes tests that create the shared build/test-files directory by check-then-mkdir (finding: Running 4 tests at once exposes tests that create the shared build/test-files directory by check-then-mkdir) [review] (test: sh tools/build_repeats_test.sh review-test-files-dir)

## 7. Review round 1.2

- [x] 7.1 The ratio repeat compiles with --strict-rbs, so for a runner the wrapper retries without it the repeat is refused and never counts (finding: The ratio repeat compiles with --strict-rbs, so for a runner the wrapper retries without it the repeat is refused and never counts) [review] (test: sh tools/build_repeats_test.sh review-repeat-strict)
- [x] 7.2 The ANALYSIS_RATIO comment gives the runner's measured figures as 5.5 to 5.9, but the design records 4.80 to 6.07 (finding: The ANALYSIS_RATIO comment gives the runner's measured figures as 5.5 to 5.9, but the design records 4.80 to 6.07) [review] (test: sh tools/build_repeats_test.sh review-ratio-comment)
- [x] 7.3 The generators job runs make dev-build, so it also runs the analysis ratio check and the repeat that checks runs (finding: The generators job runs make dev-build, so it also runs the analysis ratio check and the repeat that checks runs) [review] (test: sh tools/build_repeats_test.sh review-generators-ratio)

## 8. Review round 1.3

- [x] 8.1 The five review groups of build_repeats_test.sh are not run by make tools-test (finding: The five review groups of build_repeats_test.sh are not run by make tools-test) [review] (test: sh tools/build_repeats_test.sh review-tools-rows)
- [x] 8.2 A red run that never started is memoized as a failing red (finding: A red run that never started is memoized as a failing red) [review] (test: sh tools/workflow_test.sh review-red-unstarted)
- [x] 8.3 record names its temp file by $$, which both background proofs share (finding: record names its temp file by $$, which both background proofs share) [review] (test: sh tools/workflow_test.sh review-record-temp)

## 9. Verify failure

- [ ] 9.1 make check-stage S=diagnose passes with a notice, since the verify of a delivery runs the stages of main's copy of tools/workflow.sh, which still names diagnose (test: sh tools/build_repeats_test.sh verify-retired)

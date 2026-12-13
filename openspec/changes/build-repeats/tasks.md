# Tasks

## 1. Memoize the tdd proof and run at most 2 proofs at once

- [ ] 1.1 tdd records each verdict of a run under build/workflow/memo/ and reads it instead of running the pair again: a pair already proven runs nothing [sprint 1] (test: sh tools/workflow_test.sh tdd-memo-hit)
- [ ] 1.2 The memo is keyed by the commit, the normalized command, the sha256 of tmp/.toolchain/bin/spinel, and the pin: a new commit, another toolchain, or another pin runs again [sprint 1] (test: sh tools/workflow_test.sh tdd-memo-key)
- [ ] 1.3 A refusal is never stored: the next run runs the pair again [sprint 1] (test: sh tools/workflow_test.sh tdd-memo-refusal)
- [ ] 1.4 tdd runs at most 2 proofs at once and prints the same confirmed and refused lines in the order of the tasks [sprint 1] (test: sh tools/workflow_test.sh tdd-memo-parallel)
- [ ] 1.5 docs/workflow.md and the header of tools/workflow.sh say the memo, where it lives, and the 2 proofs at once [sprint 1] (test: sh tools/workflow_test.sh tdd-memo-docs)

## 2. Fold make diagnose's live legs into the compiles that already run

- [ ] 2.1 dev-build and test-build compile with SPINEL_WARN_UNRESOLVED=1 and fail on an unresolved warning line of a stub spinel [sprint 2] (test: sh tools/build_repeats_test.sh unresolved-dev)
- [ ] 2.2 test-one, build, and gen-config compile with SPINEL_WARN_UNRESOLVED=1 and fail on an unresolved warning line of a stub spinel [sprint 2] (test: sh tools/build_repeats_test.sh unresolved-others)
- [ ] 2.3 diagnose leaves FAST_STAGES and CHECK_STAGES, and make diagnose and make diagnose-one stay [sprint 2] (test: sh tools/build_repeats_test.sh stages)
- [ ] 2.4 The stages tools/workflow.sh names for a code change no longer include diagnose [sprint 2] (test: sh tools/build_repeats_test.sh workflow-stages)
- [ ] 2.5 The design records why each leg of diagnose is covered and the seconds of verify before and after, and docs/conventions.md says the new rule [sprint 2] (test: sh tools/build_repeats_test.sh diagnose-docs)

## 3. Run the tests 4 at a time, the results in the original order

- [ ] 3.1 tools/run_tests.sh prints each test's line and diff in the order of its arguments, with the summary line and the exit status of one job, byte for byte against a run of one job [sprint 3] (test: sh tools/build_repeats_test.sh tests-order)
- [ ] 3.2 tools/run_tests.sh runs 4 tests at once, each in a process of its own [sprint 3] (test: sh tools/build_repeats_test.sh tests-four)
- [ ] 3.3 The design records the seconds of make test-run before and after, and docs/conventions.md says the 4 at once [sprint 3] (test: sh tools/build_repeats_test.sh tests-docs)

## 4. Run generators-check as a second CI job

- [ ] 4.1 .github/workflows/ci.yml runs make generators-check in a second job, and spin no longer runs it [sprint 4] (test: sh tools/build_repeats_test.sh ci-jobs)
- [ ] 4.2 The second job has the scope decision of tools/ci_scope.sh, the toolchain and unit caches, and the refusing ruby of spin [sprint 4] (test: sh tools/build_repeats_test.sh ci-job-setup)
- [ ] 4.3 The design says how the second job reports to the required checks, and docs/conventions.md says the two jobs [sprint 4] (test: sh tools/build_repeats_test.sh ci-docs)

## 5. Guard against an analysis regression on a bump

- [ ] 5.1 tools/analysis_budget.sh fails a root whose analysis milliseconds over its an_cls_facts milliseconds exceed a bound, real d6d4a5f0 lines passing and real 5d4a2888 lines failing [sprint 5] (test: sh tools/build_repeats_test.sh budget-ratio)
- [ ] 5.2 The Makefile holds the bounds, the runner's and the other roots', set at the d6d4a5f0 figures and only ever tightened [sprint 5] (test: sh tools/build_repeats_test.sh budget-bounds)
- [ ] 5.3 tools/metrics.sh records and compares with main the total rounds, an_settle_seed_boxes changed=, and infer_write_types calls, failing when one grew [sprint 5] (test: sh tools/build_repeats_test.sh metrics-fields)
- [ ] 5.4 tools/build_baseline.sh has a true analysis column, the analysis phase itself [sprint 5] (test: sh tools/build_repeats_test.sh baseline-analysis)
- [ ] 5.5 The Makefile comment says the measured 28 s, and the peak memory is recorded through make [sprint 5] (test: sh tools/build_repeats_test.sh budget-memory)
- [ ] 5.6 The design records the figures each bound was set from, at d6d4a5f0 and 5d4a2888 [sprint 5] (test: sh tools/build_repeats_test.sh budget-figures)

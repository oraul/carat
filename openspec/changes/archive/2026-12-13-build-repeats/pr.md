perf(build): memoize tdd, run tests 4 at once, guard the analysis

## Summary

Cuts the repeated work of the build and the delivery: the tdd proof is memoized, the tests run 4 at a time, make diagnose no longer runs as a stage, and CI runs the generators check as a second job. It also adds a guard against an analysis regression on a Spinel bump, since the whole-program analysis is 81 to 84 percent of a warm compile and carat ran it far more often than needed. No editor behavior changes.

---

## Changes

- Memoize the tdd proof under build/workflow/memo/, keyed by the commit, the normalized command, the sha256 of the installed spinel, and the pin, never storing a refusal, and run at most 2 proofs at once with the same confirmed and refused lines in task order.
- Fold the live legs of make diagnose into the compiles that already run: SPINEL_WARN_UNRESOLVED=1 in dev-build, test-build, test-one, build, and gen-config, with diagnose leaving FAST_STAGES, CHECK_STAGES, and the stages the workflow names, and staying a target to run by hand.
- Run up to 4 tests at a time in tools/run_tests.sh, printing each line, diff, summary, and exit status in the order of the arguments exactly as one job does, and make build/test-files once before the first test.
- Run make generators-check as a second CI job beside the checks, with spin joining both so the required check still fails when either fails.
- Add an analysis ratio bound to tools/analysis_budget.sh, 6.2 for the runner and 4.4 for the other roots, which fails a root only when a second compile of it is over too, and which is only ever tightened.
- Record and compare with main the total rounds, the settle changes, and the infer_write_types calls in tools/metrics.sh, and add a true analysis column and the peak memory to the baseline rows.
- Fix the Makefile comment to the measured 28 s, say 4.8 to 6.1 for the runner's ratio figures, and make make check-stage S=diagnose pass with a notice, since the verify of this change runs main's stage list.
- Document the memo and the 2 proofs at once in docs/workflow.md, the new compile rule, the 4 tests at once, and the two CI jobs in docs/conventions.md, and the figures each decision rests on in the design.

---

## Testing

- Run the tdd proof of the change, all 30 tasks confirmed: every test fails at its red commit and passes at its fix.
- Run sh tools/build_repeats_test.sh verify-retired, tests-order, and ci-jobs, and sh tools/workflow_test.sh tdd-memo-hit again on the final head, all pass.
- Measure make test-run at Spinel d6d4a5f0 on a machine at load average 2.3 to 2.7: 130 s with RUN_TESTS_JOBS=1 and 64 s with 4 at once, 416 of 416 tests passing with the same lines both times.
- Measure the diagnose stage of verify at d6d4a5f0 at load average 2.3 to 3.1: 264 s before and 0 s after, with make dev-build and make test-build passing with SPINEL_WARN_UNRESOLVED=1 and printing no unresolved line.
- Run the security review and the code review of the diff over several rounds: the security review and the code review together raised 8 findings in three rounds, each added to tasks.md and fixed test first, and no finding of either stays open.
- Run BASE=origin/main sh tools/gates.sh pr-body on this body, which passes.

---

## Notes

All wall-clock figures name the pin d6d4a5f0 and a load of other work on the same 4 cores, so they are noisy by about 15 s. The second CI job exists only on a pull request, so its saving is not measured here and belongs to the first CI run after the merge. The editor's ratio bound is 4.4 and not the sprint's 3.8, since the editor's own reports at d6d4a5f0 are 3.94 to 4.19; it is to be tightened once typing and the root-cause sprint move it. The verify of this change names diagnose through main's copy of tools/workflow.sh, which is why make check-stage S=diagnose passes with a notice until main no longer names it. This sprint runs beside rbs-tests and rbs-strict by the user's decision of 2026-12-13 and keeps to tools, the Makefile, the CI file, and the process docs.

perf(test): skip unchanged compiles and measure the test workflow

## Summary

Adds a measurement of the test suite and the inner loop, and makes make test-one and every compile of the Makefile skip a compile nothing changed, with no check lost. A rerun of make test-one took 4 to 6 s of mostly Spinel analysis even when nothing changed, and an unchanged make stages rerun took 115 s, so the loop of a contributor and the reruns of verify paid for compiles they did not need. The check reads Spinel's own load graph, and a stale or warned binary never runs.

---

## Changes

- Add tools/test_timing.sh and make test-timing, which report the seconds of each test, each part of the suite, and the phases of make test-one, and count the assertions of every test so a later change cannot drop one unseen.
- Add tools/up_to_date.sh, the check that a binary is current for everything its program loads, keyed on Spinel's load graph, the flags, and the pin, and make a stamp only after a compile passed the warning guard.
- Make make test-one skip a compile that is up to date, run the named test from an up-to-date runner shard, and compile alone only when the runner is stale, comparing the snapshot byte for byte on every path.
- Make dev-build, the shards of test-build, bench-budget, types, gen-config, and make build skip a compile nothing changed, and remove the duplicated or needless steps the review of the Makefile found, with no stage or check dropped.
- Speed up the suite itself: tools/run_tests.sh starts the slowest tests first, the tools tests sign no fixture commit, and tools/generators_check.sh copies the tree to a stable directory of the user so its compile cache serves the next run.
- Add a row to the tools tests that fails when the assertions of a test dropped against the base of the branch.
- Fix the findings of review rounds 1.1 to 1.5: a private directory for the generators copy, a lock takeover won by one run only, stale and reused locks and claims taken over, a git config count read only as a number, and stamps that hold the content of the warning guard.
- Document the new commands and the figures with their Spinel pin in docs/conventions.md, docs/workflow.md, docs/codebase-map.md, and the design of the change, and propose the workflow's own step changes with their seconds.
- Defer two entries to docs/deferred.md: the test that make test-one cannot compile alone in 1,200 s, and the stable directory of the tdd proof, which edits tools/workflow.sh and waits for the user.

---

## Testing

- Run the tdd proof of the change, which checks the red and the fix commit of each of its 40 tasks in a throwaway worktree, all 40 confirmed.
- Run make tools-test-changed, whose diff reaches every group of the tools tests, 1394 of 1394 pass.
- Run the up-to-date and test-timing test groups directly, both pass.
- Run the security review by the reviewer agent over the worktree diff in five rounds, each finding closed by a ticked review task with a red test, and the round after the fixes gave no finding.
- Run the code review by the reviewer agent in the same five rounds, each finding closed the same way, and the round after the fixes gave no finding.
- Run the pr-body gate on this body, which passes.

---

## Notes

Developed on the toolchain of the worktree, Spinel d6d4a5f0, and every figure in the design names its pin and the load of the machine. A make test-one of one test took 36 to 43 s when the plan was written and takes 4 to 6 s at main 888a1df0, since compile-root-cause and narrow-loads landed first, so the design states the smaller gains plainly. Verify and CI keep the full tools-test and every check stage, and no test, assertion, ratio, or budget is skipped or loosened. The proposal W1 to W7 of the design that edit tools/workflow.sh or the deliver workflow are not applied and wait for the user. The user decided on 2026-12-14 to put this change before the Spinel bump, and on 2026-12-15 to deliver rbs-escapes right after it.

perf(tools): speed up tools tests and run long check stages detached

## Summary

Makes the tools tests quicker to run and the workflow steadier on a long check stage: every verify stage now runs detached with bounded waits, a scoped tools-test serves the contributor's inner loop, and the tools tests no longer erase the real build stamp. On 2026-12-14 the tools-test stage passed the runner's 600 s command limit twice and verify counted it as failed with no exit code, and the bottleneck review found test time, not compile time, to be the next cost of a delivery. The full suite stays in verify and CI, with nothing skipped, disabled, or loosened.

---

## Changes

- Run every check stage detached into a log under build/workflow/CHANGE/, wait on it in runner starts of at most 540 s, end its process group at a ceiling of 800 s, and report its real exit and output tail, sharing the detached start and wait with the tdd proof.
- Flag a check stage that passes at or over 450 s by name with its seconds in verify's report, without ever failing, skipping, or raising the 800 s ceiling of a stage.
- Add TOOLS_TEST_ONLY to tools/tools_test.sh, the path-to-group map tools/tools_scope.sh, and make tools-test-changed, so a contributor runs only the groups a diff touches, and tell the contributor to use it in .claude/agents/contributor.md.
- Add make tools-test-ci with tools/tools_ci.sh, which runs the tools tests in a depth-2 clone with SPINEL_SRC filled from the pin like CI's step, never touching the real tmp/.spinel.
- Speed up the full tools-test by running workflow_test.sh in shares, starting the timed probes and the longest cases first, and recording each case's seconds with TOOLS_TEST_TIMES.
- Keep the tools tests off the real build stamp by passing BUILD_STAMP in the stubs of build_repeats_test.sh, rbs_guard_test.sh, and rbs_strict_test.sh, so a later make build is up to date instead of a full compile.
- Give the tdd proof's runs_at and prove_gone the PATH make gives a recipe, so a task test that runs spinel, spin, or ruby by bare name behaves as it does under make.
- Look the pull request up by the full branch name in the merger's prompt and merger.md, and make the guard refuse a head with no type prefix while saying why.
- Fix defects found by review in the new scripts, among them trap handling in tools_ci.sh, a lock takeover of the stamp groups, a bad shard count, and a deleted test script in the scope map.
- Document the new commands and the stage rules in docs/conventions.md, docs/workflow.md, and docs/codebase-map.md, and record the figures at the pin in the archived design.

---

## Testing

- Ran the tdd proof over the change's 54 tasks, each with a red test that fails before its fix and passes after, all confirmed.
- Ran sh tools/tools_test.sh at Spinel d6d4a5f0, 1,317 rows against 1,302 at the start, in 383 s against 486 s at the start, one run each, with the row count of every tools test script the same or higher.
- Ran make check-stage S=tools-test at the head in 450 s against 497 s at the start, under the 800 s ceiling of a stage, and make tools-test-ci at the head in 361 s, depth 2.
- Ran make tools-test-changed for a one-script change, 21 s for tools/job_pool_test.sh and 23 s for tools/rbs_strict_test.sh, against 383 s for the whole run.
- Ran the security review of the worktree diff over each round, and every finding was closed by a review task with its own red test, none left open at the last round.
- Ran the code review of the worktree diff over each round, and its findings, a dozen in all, were each closed by a review task with its own red test, none left open at the last round.

---

## Notes

The plan's figures of 194 s and 300 s after the earlier fix were not reproduced on this machine, so the design records the measured ones with their pin. Two by-name migration groups of tools/workflow_test.sh (plans-into-queue-feature and plans-into-ci) already failed at the start because docs/queue-feature.md changed after the file they compare with, and round3b, which runs every one-time group, fails with them; they lie outside this plan, so the user decides them. make tools-test-ci is a target and not a verify stage because a stage would double the 361 s of the whole run against the 450 s warning line and the 800 s ceiling.

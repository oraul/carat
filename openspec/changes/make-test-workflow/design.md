# Design

## Context

- main is at 888a1df0 and Spinel is pinned at d6d4a5f0, the toolchain of the worktree; every figure below names that pin and was measured on this machine (four cores, shared with other deliveries, so the load average is written beside each figure).
- The plan was written on 2026-12-11. Since then plans-as-changes, plans-into-changes, and tools-test-speed (888a1df0) moved the lines it names, and compile-root-cause and narrow-loads cut what a test program loads: a make test-one that took 36 to 43 s at planning takes 4 to 6 s here. The tasks keep their purpose and the figures are measured again; where a gain shrinks, the design says so plainly instead of keeping the plan's number.
- tools-test-speed already delivered the scoped tools tests (TOOLS_TEST_ONLY, make tools-test-changed, make tools-test-ci), TOOLS_TEST_TIMES (the seconds of each tools case), detached check stages in verify, and the tdd proof's PATH; this change builds on them and undoes none.
- The new tests live in scripts of their own, a group a task, run as rows of tools/tools_test.sh: tools/test_timing_test.sh (theme 1), tools/up_to_date_test.sh (themes 2 to 4), tools/suite_faster_test.sh (theme 5), tools/workflow_steps_test.sh (theme 6).

## Decisions

- The up-to-date check reads Spinel's own answer, `spinel $(spin flags) --dump-load-graph ROOT`, which prints every file the program loads (71 for test/domain_buffer.rb at this pin, the toolchain's builtins among them) in 50 ms, not a guess of ours; `spin flags --deps` names the toolchain files a rule depends on, and SPINEL_SKIP_BUILD_IF would run after the analysis, which is the cost to save, so it is not used.
- A binary is current when it exists, its stamp holds the key (the root, Spinel's version line, the flags, the pin), and no file of the load graph, no toolchain file `spin flags --deps` names, and no Spinel binary is newer than the stamp. The stamp is written only after the compile passed the guard of tools/spinel_warnings.sh, and the compile removes the binary and the stamp before it starts and again when it fails or warns, so no stale binary and no binary of a warned compile is left for tools/run_tests.sh.
- The measurement is a script and a target (tools/test_timing.sh, make test-timing) that read the reports the builds already write, plus two records added where the numbers are born: the seconds of each test (tools/run_tests.sh) and make test-one's phase report.
- The assertions of a test are the number its snapshot's last line prints (`NAME: N passed, 0 failed`), so the count needs no run: tools/test_timing.sh counts reads the snapshots and, against a base commit, fails a count that dropped or a test that vanished.

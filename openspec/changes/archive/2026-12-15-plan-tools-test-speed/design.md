# Design

## Context

- main is at ab20f4ee, after plans-as-changes (#415) and plans-into-changes (#417). Spinel is pinned at d6d4a5f0.
- `make check-stage S=tools-test` ran for 300 s with exit 0 after compile-root-cause's fix 2 (#414), down from runs that passed 600 s. `sh tools/tools_test.sh` went from 498 s to 194 s.
- verify (`.claude/workflows/deliver.js:461-480`) runs each check stage in one runner start. Only the tdd proof runs detached (`tddStart`, `tddWait`, `tddProof`, :59-85 and :443-456).
- `runs_at` (`tools/workflow.sh:162-179`) sets PREFIX but not PATH. `prove_gone` (:290-299) sets neither. Make puts `tools/noruby` and `PREFIX/bin` first on the PATH of every recipe (`Makefile:268`).
- The merger's step 1 (`.claude/agents/merger.md:17`) names `head=OWNER:BRANCH`. The guard admits only `head=OWNER:TYPE/NAME` (`tools/workflow_guard.sh:103-104`).
- `group_of` (`tools/tools_test.sh:1282-1285`) prints a file's codebase-map heading for the new.sh rows. It holds no tools-test group.
- The stub_make functions of build_repeats_test.sh, rbs_guard_test.sh, and rbs_strict_test.sh run make in the real repository without BUILD_STAMP. `Makefile:393` removes `build/build.stamp`.

## Decisions

- One plan with eight tasks, in the request's order. The request names one change and one branch, so it is not split.
- No item is a security item, so none comes first.
- Task 2 sets one ceiling of 800 s for every check stage, the user's figure for tools-test. Waits stay at most 540 s each, like the tdd proof's.
- Task 3 flags a stage at 450 s, three quarters of the runner's 600 s limit. The gated bump needs every step under that limit. The delivery may measure and name a stricter line, but never a looser one.
- Task 7 builds the filter beside `group_of`, on the tools tests' own groups. `group_of` keeps its job. The contributor stops and asks if it reads the request otherwise.
- The council's later ranks stay out: the user asked for them in a follow-up request, and none is both small and separate from these tasks.
- The order goes into the Decisions of `docs/queue-feature.md`. The queues hold the order of the changes, and the feature queue has 539 bytes of headroom. No queue line, backlog entry, or deferred entry holds this work, so none moves.
- make-test-workflow's plan is frozen and is not edited. Its tasks 5 and 6 measure from where this delivery leaves the tools tests and the workflow.

## Risks

- Tasks 2, 3, and 6 change `deliver.js`. Tasks 4 and 5 change `tools/workflow.sh` and the Makefile, which make-test-workflow also touches. The queue order keeps the two deliveries apart.
- Running every stage detached adds runner starts to verify. The design of the delivery measures that cost against the stages it saves from a timeout.
- A shallow run in task 5 may cost too much. The plan lets the delivery drop it, with the seconds recorded.

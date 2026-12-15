# Design

## Context

- main is at 888a1df0, with tools-test-speed merged (#422). Spinel is pinned at d6d4a5f0. What tools-test-speed delivered:
  - verify runs each check stage detached, with waits of at most 540 s, an 800 s ceiling, and a warning at 450 s;
  - `make tools-test-changed` and `TOOLS_TEST_ONLY` exist;
  - `make tools-test-ci` runs the tools tests the way CI does;
  - the tools tests' stubs keep off the real build stamp.
  The plan builds on all of this and re-plans none of it.
- The council's figures:
  - A delivery takes about 8 h: contributor build 39%, idle 21%, verify 15%, fixes 16%, CI wait 5%.
  - A verify pass takes 13 to 15 min: tools-test 5.8, build 1.5, test-build 1.2, test-run 1.2, metrics 1.2, bench-budget 0.8, dev-build 0.7, gates 0.5, and the tdd wait 2.1.
  - CI's checks job takes 8.3 to 13.7 min, of which its Tools step is 235 to 342 s.
- In `verify()` (`.claude/workflows/deliver.js:555-595`), every stage runs in turn from the top after any failure. The tdd proof runs last, after gates. On a failed pass, the Verify loop (`:642-652`) starts a contributor and calls verify again from scratch.
- Inside tools-test, `pool_timed` (`tools/job_pool.sh:53-66`) runs the seven upstream-* probes alone. Each probe judges a ratio of Spinel's speed, so it is sensitive to load. upstream-reachable failed once at 6.07 against 6.0.
- In ci.yml (`.github/workflows/ci.yml`), the jobs checks and generators run side by side, and spin needs both. Tools is a step inside checks, before its compiles.
- `stages` (`tools/workflow.sh:558-567`) never lists generators-check. `preflight push` (`:518-546`) checks only the branch name. `tools/pr_scan.sh` runs only in CI's scan workflow.
- `prove_gone` (`tools/workflow.sh:294-304`) runs its search on every proof. The memo (`:189-227`) holds only the verdicts of test pairs.
- build/spinel-cache is shared by every delivery through Prepare's links (`deliver.js:483`), and nothing prunes it. Measured at planning: 17 GB in 56,660 objects, 13 GB free, on a relatime mount. No object was last read more than 3 days ago, and none was last written more than 7 days ago.

## Decisions

- One plan with six tasks, in the request's order: ranks 2, 4, 5, 7, 9, and 10. The request names one change and one branch, so it is not split.
- No item is a security item, so none comes first. Task 3 adds the text scan before the push but removes no check.
- The content-keyed stamps (the second part of item 1) go to `docs/deferred.md`, not into the plan. The request plans them only if small. They are not small:
  - the council sized them medium;
  - make-test-workflow's task 4, delivered first, plans the up-to-date skip of the same three compiles, so planning them here would put one piece of work in two changes.
  The deferred entry asks for them to be weighed once that task lands.
- Task 1 counts a failed stage's first run at the new head as that stage's run in the full list at the same head. No stage is skipped: every stage passes at the head that is pushed.
- Task 1 starts the tdd proof when verify starts and waits on it after the compile stages, before tools-test. This way the proof never runs beside the timed upstream-* probes, as the council's list of what not to do requires. The overlap is kept only if the measurement shows the probes no noisier. Otherwise the reorder alone is kept.
- Task 4 waits until task 1 is measured, as the request says. Rank 6 is not planned, so its condition is that no timed probe runs beside the joint target. A measured contention that moves a ratio or a warning sends the task whole to `docs/deferred.md` with its figures. No bound is widened.
- Task 6 chooses N from measured figures, not from a guess. A failed prune never stops a delivery, since it guards only the disk, and the report says it failed.

## Awaiting the user

- Rank 6 is not planned. It would scope the timed upstream-* pin probes of tools-test by path, so they run whenever SPINEL_REF in the Makefile, tools/spinel*, or `docs/spinel-notes.md` changes, locally and in CI. That narrows when a check runs, so it waits for the user's decision. The council's figures: about 1 to 1.5 min per pass and per CI run on deliveries that do not touch the pin, about 3 to 6 min per delivery, and fewer load-induced flakes. The probes failed once locally and once in CI (job 151882442751), at about 45 min to 1 h each. Moving the probes to a by-hand target stays ruled out either way.

## Left where it is

- Rank 8 stays in `docs/deferred.md` as the council found it: its plugins-out entry, and a narrower editor harness. The Spinel-only levers stay there too: an analysis cache between runs, skipping unchanged fixpoint passes, pruning unreached classes, and skipping preprocessing on full hits. Nothing is sent to Spinel or its maintainers.
- No queue line or backlog entry holds this work, and no deferred entry does either, so none moves. The order goes in the plan's Decisions line and here, not in the queues, as for the plans written since plans-into-changes.

## Risks

- Tasks 1, 3, 5, and 6 change `deliver.js` and `tools/workflow.sh`. Tasks 3 and 4 change the Makefile, and task 2 changes ci.yml. make-test-workflow (its task 6 proposes changes to the workflow's own steps) and rbs-escapes change some of the same files first. So the Where lines cite 888a1df0, and the delivery reads each one again at its base. Where make-test-workflow already delivered a part of a task, the delivery proves that part with its row and does not repeat it.
- Starting the tdd proof early could slow the compile stages it overlaps. That is why task 1 measures, and keeps only the reorder if the overlap costs more than it saves.
- generators-check adds 144 to 233 s wherever it runs. Task 3 runs it only for the generators' paths, and the delivery checks those paths against the reds that motivated it.
- A prune that races a compile could turn a warm compile cold or break it. Task 6 refuses to prune while any compile runs, and its N is chosen so warm compiles stay warm.

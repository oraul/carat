chore(plans): plan verify-speed, the later ranks of the council

## Summary

Plans verify-speed, the later ranks of the bottleneck council, as one six-task plan in its own change, and records the one part left out in the deferred list. A delivery takes about 8 hours and a verify pass 13 to 15 minutes, so the plan sets down the next changes that cut the wait without checking anything less.

---

## Changes

- Add the plan of verify-speed (openspec/changes/verify-speed/plan.md) with six tasks: a failed stage runs first and the tdd proof starts early, Tools becomes a CI job of its own, the generators check and the pull request text scan run before the push, dev-build and bench-budget share one make -j target when measured clean, the tdd proof memoizes gone verdicts, and a cache-prune target runs from Prepare.
- Add the change proposal, and the archived change plan-verify-speed with its proposal, design, and tasks.
- Add a deferred entry for content-keyed stamps for dev-build, test-build, and bench-budget, which is not small and overlaps task 4 of make-test-workflow.
- Fix the plan-deferred-move pins in tools/workflow_test.sh to read the first 406 lines of the deferred list, so they still pass when the planner appends an entry to its end.
- Add a tools_test.sh row that runs those pins on a deferred list with an appended entry and expects all six to pass.

---

## Testing

- Run sh tools/workflow_test.sh plan-deferred-move, 7 of 7 pass.
- Run sh tools/workflow.sh plan-check verify-speed, the plan is ok with 6 tasks.
- Run the new tools_test.sh row on a deferred list with an appended entry, it fails at its own test commit and passes after the fix.
- Run the security review, it found nothing to change.
- Run the code review, it found that the row of the deferred pin fix came after the fix and that task 2.1 lacked its test and fix commit pair, both closed by task 2.1 of the archived tasks, and its last round found nothing open.

---

## Notes

The two review findings were settled by moving the test commit before the fix commit with a non-interactive rebase of this run's own unpushed branch, keeping every row and assertion; nothing already on the remote was rewritten. The plan is delivered later on branch chore/verify-speed, after make-test-workflow and rbs-escapes and before the gated Spinel bump. Rank 6 (scoping the timed upstream probes by path) awaits the user's decision, and rank 8 stays in the deferred list.

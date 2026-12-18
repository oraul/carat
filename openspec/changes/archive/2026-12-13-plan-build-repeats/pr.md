chore(sprints): plan build-repeats and amend build-time sprints

## Summary

Plans the build-time work as sprint files: one new sprint, build-repeats, and amendments to four planned sprints, with the queue order of track A rewritten to match. A read-only council found that Spinel's whole-program analysis is 81 to 84 percent of a warm compile and that carat runs it far more often than it needs to, and the user took all four of its recommended decisions. The change writes plans only, so no editor behavior, tool, or test changes here.

---

## Changes

- Add the build-repeats sprint with five tasks: the tdd proof memoized with at most 2 proofs at once, make diagnose folded into the compiles that already run, the tests run 4 at a time, generators-check as a second CI job, and a guard against an analysis regression on a bump
- Amend the compile-root-cause sprint to start at the current pin, add the user's measurements and the bisect, and add a task to split the runner into shards only if the gain beats the noise band
- Amend the Spinel bump sprint to move after root cause and to land only when the regression guard passes and no verify step needs over 600 s
- Amend the rbs-strict sprint to record its rows at the current pin and to add a row that the runner is never compiled again without the strict flag
- Amend the make-test-workflow sprint to stay last and to drop what build-repeats covers
- Rewrite track A's order in docs/queue-feature.md within its byte budget
- Archive the OpenSpec change plan-build-repeats with its proposal, design, and tasks

---

## Testing

- Run sh tools/workflow.sh sprint-check on each of the five written or amended sprint files, all report ok
- Run the security review of the diff, no finding was raised, so the change has no review task
- Run the code review of the diff, no finding was raised, so the change has no review task
- Run tools/gates.sh pr-body on this body, it passes

---

## Notes

The change is outside the roadmap of docs/architecture.md and sets skip_specs, so it has no delta spec. Build-repeats touches tools, the Makefile, CI, and the workflow, and rbs-strict also edits the Makefile and CI, so whichever of the two merges second merges main and resolves test first. The sprints themselves do every delivery, measurement, and code change.

chore(plans): plan tools-test-speed, faster tools tests

## Summary

Plans the change tools-test-speed, a set of 8 tasks that make the tools tests faster and the workflow robust to a long check stage. The tools tests passed the runner's 600 s command limit twice during one delivery and the stage was counted as failed with no exit code, so the next deliveries need that time cut and the stage bounded. This change only plans the work and changes no editor behavior.

---

## Changes

- Add the plan of tools-test-speed under openspec/changes/tools-test-speed with its proposal and an openspec file that skips specs, covering faster tools tests, detached check stages with bounded waits, a flag for a stage nearing the limit, and the PATH of a recipe for the tdd proof.
- Add to the plan a local check shaped like CI, the merger's lookup of a pull request by the full branch name, a scoped tools test for the contributor's inner loop, and tools tests kept off the real build stamp.
- Record the order in the Decisions of docs/queue-feature.md: tools-test-speed right after plans-into-changes and before make-test-workflow and spinel-bump-three, with cf-solve-notes allowed beside it.
- Archive the planning change plan-tools-test-speed with its proposal, design, and tasks.

---

## Testing

- Run the plan check for tools-test-speed, it passes with 8 tasks.
- Run the security review of the diff, it reports no finding.
- Run the code review of the diff, it reports no finding.

---

## Notes

Planning only: no code, test, or Makefile changes, so the deliveries of the 8 tasks follow in their own pull request on branch chore/tools-test-speed. The later ranks of the bottleneck council are left for a follow-up request.

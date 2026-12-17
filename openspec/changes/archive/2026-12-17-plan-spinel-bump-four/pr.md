chore(plans): plan spinel-bump-four, the fourth Spinel bump

## Summary

Plans the fourth Spinel bump as the change spinel-bump-four and queues it next, so the delivery that follows can move the pin without further planning. A Spinel newer than the pin stops the build on a slot where a ProgramJob and an AsyncTask meet, so the pin has to move and that slot has to be fixed test first.

---

## Changes

- Add the plan of spinel-bump-four with five tasks: pin the newest gated Spinel, recheck the notes and probes, drop the workarounds it no longer needs, adopt new support where simpler, and fix the ProgramJob and AsyncTask slot test first.
- Add the short proposal and the skip_specs marker of spinel-bump-four, since the change alters no editor behavior.
- Record the order in the Decisions of docs/queue-feature.md: spinel-bump-four next, then use-case-readers-language and its chain, and mark spinel-bump-three as merged.
- Add and archive the plan-spinel-bump-four change that holds this planning work, with its proposal, design, and tasks.

---

## Testing

- Run sh tools/workflow.sh plan-check spinel-bump-four, which reports plan: ok, 5 tasks.
- Run the proposal check of the review task, which finds that proposal.md names the slot as plan task 5, and it passes.
- Ran the security review of the diff, which found nothing to fix, as the change holds only plans and a queue line.
- Ran the code review of the diff, which found one item, the proposal listing the tasks in another order than the plan numbers them, fixed test first, and the next round found nothing open.

---

## Notes

No code, Makefile line, or pin changes here. The contributor confirms the newest Spinel commit when the delivery of spinel-bump-four runs. Nothing is sent to Spinel or its maintainers.

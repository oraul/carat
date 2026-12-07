docs(plan): plan the preview sprint, thirds and an honest cut

## Summary

Plans the finder and grep preview sprint on the user's decision of 2026-12-07, "Go on preview B and keep the planner choice", by writing one sprint file with five tasks and recording the decision where the queue and the code band sprint can see it. Look two narrowed the preview, which shows 53 code cells at 120 columns and cuts 21 of 28 matcher.rb rows with no mark, so a cut row reads like a finished one while the list beside it stays mostly empty. The sprint takes candidate B, thirds and an honest cut, with its four grafts and grep at thirds like the finder; this change plans only and changes no editor behavior.

---

## Changes

- Add docs/sprints/sprint.20261207T185512Z.md, five tasks in the council's order: the dim ellipsis on a preview line cut at the last text cell, the grep preview hiding the indent its shown rows share, the list at a third of the frame for the finder and grep, finder paths cut from the left, and the float taking back the depth step's cells where the step is not drawn.
- Note the user's acceptance in task 4 of docs/sprints/sprint.20261207T171431Z.md, so the code band sprint keeps the planner's 256-colour cursor-line index, 233 in carat-dark and 230 in carat-light.
- Record the decision in the user's words in the Decisions of docs/queue-feature.md, with the preview sprint ordered after code bands and before containers.
- Shorten two older lines of docs/queue-feature.md to stay within the lane budget, their sprint files keeping the user's words.
- Defer candidate D's stacked preview under 100 columns to docs/sprints/deferred.md as its own entry.
- Add the OpenSpec change plan-preview-thirds, archived with no delta specs, since the delivery of the sprint writes the specs for file-finder and command-palette.

---

## Testing

- Run sh tools/workflow.sh sprint-check on the new sprint file, which reports ok with 5 tasks, the one test of the change's task 1.1.
- Run sh tools/workflow.sh sprint-check on the code band sprint after the edit to its task 4, which reports ok with 5 tasks.
- Run sh tools/workflow.sh open on the change, which reports 0 open and 1 done.
- Run the security review of the worktree diff, which found no issue: the diff holds only docs and OpenSpec files and no code, secret, URL, or email address.
- Run the code review of the worktree diff, which left no finding open and added no review task to the change.

---

## Notes

None

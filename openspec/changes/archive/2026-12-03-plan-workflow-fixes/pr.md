docs(sprints): plan the workflow-fixes sprint to deliver first

## Summary

Plans the workflow-fixes sprint as the first sprint to deliver, ahead of the architecture-and-map, facet design, and git sprints. The user asked on 2026-12-03 to fix the issues on the merge and in the workflow as the priority, after the merges of the async work were refused and its delivery stopped or slowed on avoidable causes.

---

## Changes

- Add a sprint file of seven tasks in the user's order: merge-standalone, review-settled, review-both-skills, resume-at-head, body-gate-words, verify-one-tdd, tdd-real-red, each proved by a tools test that fails before its fix.
- Record the user's decisions in the sprint's Decisions line: the allow rule for the gh api squash merge beside the kept deny of gh pr merge, advisory findings looping as now, and the two deferred workflow items staying deferred.
- Change the Hold decision of the feature queue to give the new delivery order: workflow fixes, architecture and map, facet design, then git.
- Archive the plan-workflow-fixes OpenSpec change with its proposal, design, and one task, without a delta spec since no editor behavior changes.

---

## Testing

- Run the sprint check on the new sprint file, which reports 7 tasks and passes.
- Run the security review on the diff, which is documentation only, and no finding is recorded in the change's tasks.
- Run the code review on the diff, and no finding is recorded in the change's tasks.
- Run the pr-body gate on this body before returning it, and it passes.

---

## Notes

No code, agent, guard, or settings file changes here; the sprint's tasks make those changes when it is delivered, including the allow rule in the project settings. The two workflow items already in the deferred list stay deferred, and no queue line, backlog entry, or deferred entry is moved.

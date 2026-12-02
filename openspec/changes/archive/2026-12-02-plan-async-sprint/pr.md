docs(plan): plan the async work into one sprint

## Summary

Plans the async work as one sprint file of nine tasks, so the deliver workflow can pick it up as one delivery after the Spinel bump. The user asked on 2026-12-02 for the async work fiber-first behind one async port, and the eight async items waited as a single line of the feature queue.

---

## Changes

- Add docs/sprints/sprint.20261202T105008Z.md, nine tasks in the user's order: async-architecture, background-spike, idle-scheduler, plugin-tasks, task-programs, git-signs-tasks, finder-streaming, program-jobs, socket-probe
- Put async-architecture first, so docs/architecture.md records the decision before any code: one async port whose first adapter is a cooperative fiber runner on IO.select, with a thread or Ractor adapter allowed later and no blocking call made directly by a task
- Point each task's Where and Accepted when at the code at HEAD, and give background-spike a test that runs git through a pipe while the editor loop keeps turning
- Move the eight async items out of Pool item 8 of docs/queue-feature.md, which keeps its debug items and is renamed Debugger
- Archive the plan-async-sprint OpenSpec change, with no delta spec because no editor behavior changes

---

## Testing

- Run sh tools/workflow.sh sprint-check on the new sprint file, which reports ok with 9 tasks
- Run sh tools/gates.sh origin, which reports ok
- Not run in this step: the security review and the code review, since the diff holds only planning documents, the sprint file, a queue edit, and an archived change, with no code

---

## Notes

Planning only: the feature hold of 2026-11-23 still stops any delivery of this sprint until the user lifts it for it. The async-architecture text must agree with what the Spinel bump sprint writes into the same sections of docs/architecture.md. The debug items stay on Pool item 8 and out of scope.

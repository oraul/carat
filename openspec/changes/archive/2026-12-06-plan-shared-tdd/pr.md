docs(plan): plan the shared tdd command rule first in line

## Summary

Plans the shared tdd command rule as one small sprint file, first in line for the next delivery. The Glass warm round 2 palette delivery is stopped because tools/workflow.sh refuses two tasks that name one test command, and the rule has to reach main before the palette resumes. The sprint ports the reviewed implementation from the palette branch in two tasks, the test first.

---

## Changes

- Add docs/sprints/sprint.20261206T085212Z.md with task 1, tdd stops refusing a command another task names and requires a shared command to pass at the parent of each red commit
- Add task 2 to the same sprint, the tdd sentence of docs/workflow.md and the tdd header of tools/workflow.sh say the shared rule, behind doc rows written first
- Document the decision in docs/queue-feature.md: the sprint goes first, before the palette sprint, and the contributor tier line is marked merged to stay within the queue budget
- Archive the plan-shared-tdd OpenSpec change with its proposal, design, and tasks, no delta spec since no spec states the duplicate rule

---

## Testing

- Run sh tools/workflow.sh sprint-check on the new sprint file, ok with 2 tasks
- Run make docs-lint, all checks ok
- Run make gates against origin/main, all checks ok
- the security review of the diff found nothing to fix, the diff holds only docs and OpenSpec files, no review task was added to tasks.md
- the code review of the diff found nothing to fix, no review task was added to tasks.md

---

## Notes

No tool, test, or code under carat/ changes in this pull request, only the plan. The sprint is delivered next, and its tdd is judged by main's rule of today, so its two tasks name two different commands. The reviewer agent file still lists a test that reuses another task's command among the code review findings, left as is because the request names no change to it.

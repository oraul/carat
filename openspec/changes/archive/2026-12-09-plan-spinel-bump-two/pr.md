docs(plan): plan the second spinel bump after sweep one

## Summary

Plans the second Spinel bump as one sprint file, on the user's request of 2026-12-09 to plan a bump and put it after the task now running. The pin has stood at 13ec4862 since the last bump and Spinel's default branch has moved on, and the deliver workflow only delivers sprint files; this change plans only and changes no editor behavior.

---

## Changes

- Add docs/sprints/sprint.20261209T075308Z.md, one sprint of three tasks in order: pin Spinel at the newest commit of its default branch when the delivery runs and fix in carat's code what it breaks, recheck the Spinel notes and the concurrency facts at the new pin, and drop the workarounds the new pin no longer needs, each with a test
- Queue the sprint on track A of docs/queue-feature.md right after sweep one and before the deferred sprint, sweeps two to eight, mermaid-diagrams, motion, and features
- Add the OpenSpec change plan-spinel-bump-two with its proposal and design, archived with no delta spec

---

## Testing

- Run sh tools/workflow.sh sprint-check on the new sprint file, the test of the change's one task, and it passes
- Run the security review of the worktree diff, which found no issue: the diff holds only docs and OpenSpec files and no code, secret, URL, or email address
- Run the code review of the worktree diff, which left no finding open and added no review task to the change
- Run BASE=origin/main sh tools/gates.sh pr-body on this body, and it passes

---

## Notes

No item leaves a queue or a backlog file, since the bump comes from the request alone, and the entries of docs/sprints/deferred.md stay deferred. The target is not fixed: the contributor confirms the newest Spinel commit at delivery and records it in the design, with 0d9ab3b1a, the head on 2026-12-09, as the lower bound. Every failure, warning, or budget overrun the new Spinel brings is fixed in carat's code, never by an older pin or a raised budget. Sweep one's task 4 rewrites parts of the Makefile and an open note, so the bump starts from main after sweep one merges, and its Where lines may move.

docs(sprints): plan the architecture-and-map sprint and update two

## Summary

Plans one new sprint that rewrites the architecture document to each layer's concept and hard rules, turns the codebase map into a table of contents, and makes class header comments the class documentation. The user asked for it after the async sprint merged, with the facet and git sprints updated and the delivery order set: the new sprint first, then facet, then git.

---

## Changes

- Add the architecture-and-map sprint file of four tasks (architecture-rules, map-contents, class-headers, map-checks), with the architecture council's verdict recorded in its Decisions line.
- Update the facet sprint: move explorer-git out, add one-accent, status-spinner, and empty-states as tasks 10 to 12, refresh the Where line references against main, and drop the stale feature-hold sentence.
- Update the git sprint: add explorer-git as task 2 after git-panel, reading status through task 1's reader on the async port, so git-push-pull and git-diff-blame become tasks 3 and 4.
- Move two backlog entries out of the frame presenter and tab bar backlog files into one-accent, the task they wait on.
- Queue light-theme-contrast as item 13 of the feature queue and record the new delivery order in its Decisions.
- Add the plan-architecture-map OpenSpec change, archived, with no delta specs since no editor behavior changes.

---

## Testing

- Run the sprint format check on the new architecture-and-map sprint file, ok with 4 tasks.
- Run the sprint format check on the updated facet sprint file, ok with 12 tasks.
- Run the sprint format check on the updated git sprint file, ok with 4 tasks.
- No code changes, so no make test run applies; the security review and the code review skills were not run by this body step and no result of either was reported to it.

---

## Notes

No delivery happens here, and the council items A, B, D to H stay out until the user says yes. The facet and git sprint files are edited in place, against the workflow's rule that a written sprint file is not changed, because the user's request names both and what changes in each. The new sprint's first task rewrites text that two tools tests pin (the async port test and the Spinel pin test), so it rewrites those tests with the document.

docs(sprints): plan the commit guard sprint

## Summary

Plans the commit guard sprint: a new sprint file of three tasks that makes the contributor's Bash guard refuse a commit subject over 72 characters and settles two guard entries that were waiting in the deferred list. The contributor agent keeps writing subjects of 73 to 76 characters, and the workflow catches them only after a start or at the push, which costs reword starts. The change writes the plan only and changes no editor behavior; the fixes happen when the sprint is delivered.

---

## Changes

- Add the sprint file docs/sprints/sprint.20261204T092013Z.md with three tasks: the guard refusing a commit subject over 72 characters with its test cases and a sharper contributor line, the GROUP make variable in place of AREA in the guard, and the one word of the contributor reading list
- Move the deferred entries about the GROUP make variable and the stale word area in the contributor agent into the sprint file whole and delete them from docs/sprints/deferred.md
- Record the delivery order in docs/queue-feature.md: the commit guard sprint after the README sprint and before the tools sprint
- Archive the plan-commit-guard OpenSpec change with its proposal, design, and tasks, with no delta spec

---

## Testing

- Run the sprint check on the new sprint file, which reports ok with 3 tasks
- Run the content and trailer gates against origin/main, all pass
- Run the pull request body gate on this body, which passes
- Run the security review of the worktree diff, which reported no finding
- Run the code review of the worktree diff, which reported no finding

---

## Notes

None

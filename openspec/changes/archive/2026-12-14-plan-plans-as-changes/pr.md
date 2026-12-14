chore(sprints): plan plans-as-changes, the last sprint file

## Summary

Plans the last sprint file, D1 plans-as-changes, which moves every plan from docs/sprints into its own OpenSpec change as plan.md. The user decided that a separate sprint directory duplicates OpenSpec, so the plan now travels with its change and is archived with it; this change only writes the plan and changes no editor behavior.

---

## Changes

- Add docs/sprints/sprint.20261214T071526Z.md, one sprint of six tasks: workflow.sh plan-check and outcome, deliver.js taking change and branch, the docs_lint freeze of plan.md, the move of deferred.md to docs/deferred.md, the deletion of the 35 finished sprint files, and the prose with CLAUDE.md's three approved lines only
- Add the OpenSpec change plan-plans-as-changes, archived, with its proposal, design, and tasks, and no delta spec
- Add tools/plans_as_changes_sprint_test.sh and its tools_test.sh cases, which pin that task 1's Accepted when line ends with its Ship step sentence
- Fix task 1's Accepted when line, which stopped mid-phrase after Ship
- Document the new test in docs/codebase-map.md

---

## Testing

- Run sh tools/workflow.sh sprint-check on the new sprint file, it passes
- Run sh tools/plans_as_changes_sprint_test.sh, it passes after the fix and failed before it
- Run the security review of the diff, it found nothing to fix
- Run the code review of the diff, it found one finding, the cut-off Accepted when line of task 1, closed by a test-first fix and a ticked review task

---

## Notes

The sprint is delivered alone after compile-root-cause and readme-demo have merged, then D2 moves the 17 pending sprint files and deletes this one. Neither running sprint file, worktree, nor branch is touched, and no sprint file is moved or deleted here.

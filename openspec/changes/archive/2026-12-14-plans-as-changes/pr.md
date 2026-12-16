feat(workflow): keep each plan in its change as plan.md

## Summary

Makes each plan travel with its OpenSpec change as openspec/changes/NAME/plan.md, which only the planner may add, and drops the docs/sprints directory of finished sprint files. The user asked why a sprint file is needed when OpenSpec exists, so the plan now lives and is archived with its change instead of being a second record. The plan format is unchanged, and the deliver workflow takes a change and a branch where it took a sprint file.

---

## Changes

- Change tools/workflow.sh so plan-check CHANGE, outcome CHANGE and preflight contributor CHANGE read the change's plan.md, open or archived, and sprint-check is no longer a command.
- Change the deliver workflow to take a change and a branch, refuse a change without a plan.md and a sprint argument before any agent starts, and commit docs/deferred.md at the Ship step.
- Add the plan.md freeze to tools/docs_lint.sh: no branch edits, deletes or retypes a plan.md that stood at its base, open or archived, and only the archive move of the branch's own change is allowed.
- Move docs/sprints/deferred.md to docs/deferred.md and repoint every reader, test and comment.
- Remove the 35 finished sprint files, their one-shot tests and their rows in tools/tools_test.sh and docs/codebase-map.md, and keep the 17 pending sprint files and the sprint file of this change for the next change to move.
- Change the 17 From citations of docs/deferred.md and one line of docs/spinel-notes.md that name deleted sprint files to plain text without backticks, and repin the md5 of the From lines, so the paths check of tools/docs_lint.sh is not loosened.
- Repair three rows for CI's checkout in tools/workflow_test.sh: the git identity of the Ship step test, the history row cut at HEAD, and the cases row that reads the merge commit's first parent where origin/main is absent.
- Document plans as changes in CLAUDE.md, docs/workflow.md, the planner, contributor and reviewer agents, docs/conventions.md, docs/codebase-map.md and README.md, where CLAUDE.md changes by the three lines the user approved and nothing else.

---

## Testing

- Run the test of every one of the 79 tasks in a throwaway worktree through the tdd proof, each fails before its fix and passes after it, and the run exits 0.
- Run the security review of the diff, no finding is left open.
- Run the code review of the diff, it found 13 findings, the review tasks of tasks.md: six in theme 7 about the plan.md freeze and the plan.md read at Ship, and seven in theme 9, review round 3, about the pull request text, the history row of plan-deferred-move, the tags of the CI repairs, the design's list, the count of citations in the pull request text, and the tasks the proposal names, each closed by a ticked review task with a test that failed before its fix.
- Run the gates pr-body check on this body, it passes.

---

## Notes

The user decided this change runs alone after compile-root-cause and readme-demo, then the next change moves the 17 pending sprint files and deletes docs/sprints. No deferred task is reported, because a deferral would recreate docs/sprints/deferred.md. The citations of the deleted sprint files stay as plain text because they record where an entry came from, no gate is loosened and docs_lint gets no exemption, and the archived OpenSpec changes and git history still hold the files. The branch of a delivery is type/CHANGE, which docs/workflow.md now says, since the archive-move exemption of the freeze reads the change from the branch name. No editor behavior changes, so the change has no delta spec.

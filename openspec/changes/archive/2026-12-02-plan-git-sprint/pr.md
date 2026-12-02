docs(sprints): plan the git sprint of three tasks

## Summary

Plans the git work as one sprint file of three tasks, git-panel, git-push-pull, and git-diff-blame, and records that the feature hold of 2026-11-23 was lifted entirely on 2026-12-02. The user asked for the git items the feature queue already holds as one sprint after the async sprint, with no new magit-style design, and the deliver workflow needs a sprint file to deliver them. Every git process in the sprint runs through the async port of the async sprint, never a blocking call on the editor thread.

---

## Changes

- Add the sprint file docs/sprints/sprint.20261202T134859Z.md with the three tasks in the user's order, each with its Where, its Accepted when rows against a stub git, and the safety words on every git argv
- Move git-panel out of Pool item 9 and git-push-pull and git-diff-blame out of Pool item 10 of docs/queue-feature.md, and remove the Held line under Sprint 33
- Record in the queue's Decisions that the hold was lifted entirely on 2026-12-02, with the delivery order of the planned sprints: the Spinel bump, the async sprint, the facet design sprint, then the git sprint
- Add tools/git_sprint_test.sh, which pins the review findings raised on the sprint wording (hooks, signing, transports, pathspecs, filter drivers, root handling, the host-built commit request), run by tools/tools_test.sh
- Document the new test in docs/codebase-map.md
- Rename a local variable in test/adapters_screen_presenter.rb so Spinel no longer types a receiver as poly and warns on open
- Add the change plan-git-sprint under openspec/changes/archive with its proposal, design, and 41 ticked tasks, no delta specs

---

## Testing

- Run sh tools/git_sprint_test.sh, all 38 groups pass
- Run sh tools/workflow.sh sprint-check on the new sprint file, ok with 3 tasks
- Run sh tools/gates.sh static, all gates ok (trailer over 129 commits, content, snapshots, docs, scenarios, cases, attribution)
- Run the security review and the code review over the diff for six rounds, folding every finding into the change as a test-first review task (2.1 to 2.40); the sixth round's single finding is fixed and its test passes

---

## Notes

This is planning only: no editor behavior changes, so the change has no delta spec, and the sprint must not be delivered before the async sprint merges, since its tasks use that sprint's port, plugin task request, program task, and jobs. git-push-pull is the one task that loosens the transport policy, for its two dedicated commands only, so the security review of that task needs to read it closely. git-signs-tasks stays in the async sprint, and the magit-style design stays set aside for later. tools/git_sprint_test.sh pins the sprint wording by design and is dropped once the sprint is delivered.

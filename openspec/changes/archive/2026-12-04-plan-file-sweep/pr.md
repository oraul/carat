docs(sprints): plan the file sweep sprint from ten backlog files

## Summary

Plans the file sweep sprint, one sprint file holding the 377 backlog entries of ten backlog files and changing no editor behavior. The entries were written against workflow v1, the old CLAUDE.md, or an older map and architecture, so many name text and code that no longer exist and the live ones cite stale lines. The sprint has one task per file, each closing the gone entries, re-pointing the live ones, and fixing the live ones test first at delivery.

---

## Changes

- Add the sweep sprint file docs/sprints/sprint.20261204T002453Z.md with 10 tasks, one per backlog file in the order the user gave
- Move the 377 entries of the ten backlog files into the sprint file whole and remove the emptied backlog files
- Narrow Pool item 9 and eight other entries of docs/queue-backlog.md to their parts outside those files and record the plan in its Decisions
- Record the delivery order and the three tracks in the Decisions of docs/queue-feature.md
- Narrow the first task of the deferred sprint file to the backlog files outside tools and these ten
- Point the open note on build/carat.rbs in docs/spinel-notes.md at its entry's new place
- Point the v1-records row of tools/workflow_test.sh at two backlog files that stay and rename the matching case in tools/tools_test.sh
- Add the archived OpenSpec change plan-file-sweep with no delta specs

---

## Testing

- Run sh tools/workflow.sh sprint-check on the new sprint file, it reports ok with 10 tasks
- Run sh tools/workflow.sh stages, it names docs-lint, gates, and tools-test as the steps this diff needs
- Run BASE=origin/main sh tools/gates.sh pr-body on this body, it passes
- Run the security review of the diff from origin/main, no finding, since the diff only moves text and plans work
- Run the code review of the diff from origin/main, no finding

---

## Notes

The sprint is not delivered here, its triage happens at delivery against main then. The frame presenter and the process runner are left out on purpose because the facet, git, containers, and deferred sprints change them.

docs(sprints): plan the tools sprint from the tools backlog

## Summary

Plans the tools sprint, one sprint file holding the whole backlog of every file under tools/, so the deliver workflow can triage and fix it in one delivery. The backlog of 16 files (236 entries) was written before the v1 removal cut tools/gates.sh and tools/tools_test.sh down, so many entries name deleted code and the live ones cite stale lines.

---

## Changes

- Add the sprint file docs/sprints/sprint.20261203T225535Z.md with 10 tasks, one per tool file with the small files grouped, each closing the entries on removed code, re-pointing the live ones, and fixing them test first
- Move the 236 entries of the 16 files under docs/backlog/tools/ into the sprint file whole and remove the emptied backlog files
- Remove sprint-29-lows from Pool item 6 of docs/queue-backlog.md and narrow tools-lows-c, ci-trust-lows, and tools-bugs to their parts outside tools/
- Record the delivery order in docs/queue-feature.md, with the tools sprint after the README sprint and before the facet sprint
- Narrow the first task of the deferred sprint to the backlog files outside tools/, and point the security sprint's citation of the rules.sh entry at its new place
- Change the v1-records row of tools/workflow_test.sh to name a backlog file that stays, and add a tools/tools_test.sh case running that group
- Add and archive the OpenSpec change plan-tools-sprint, with no delta spec since no editor behavior changes

---

## Testing

- Run sh tools/workflow.sh sprint-check on the new sprint file, ok with 10 tasks
- Run make docs-lint, all checks ok
- Run sh tools/workflow_test.sh v1_records, the group passes
- The security review of the diff found nothing, and the change adds no review task
- The code review of the diff found nothing, and the change adds no review task

---

## Notes

The triage happens at delivery, against the code then on main, since the README and architecture sprints touch several tools files first, so each Where line gives the lines at planning. The security sprint's tools items (skill-guard, risky-config-pager, lane-guard-lows-c) stay where they are, and the two guard edits of this sprint land before them. scan-scheme-host and ruby-guard hold no backlog entry and stay in the queue.

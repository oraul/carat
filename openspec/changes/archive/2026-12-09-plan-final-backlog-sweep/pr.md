docs(plan): plan the last backlog sweep, sweep eight

## Summary

Plans sweep eight, one sprint file that takes the last 246 backlog entries from 33 files so that docs/backlog/ holds no entry once the queued sweeps and this one merge. The earlier sweeps held these files until Glass warm round 2 merged, and round 2, facet-polish, and containers have now merged, so the hold is lifted.

---

## Changes

- Add docs/sprints/sprint.20261209T055814Z.md, sweep eight, with 18 tasks: one per larger backlog file, one per folder of small files, the security entries first and docs/compatibility.md last
- Move all 246 entries into the sprint whole and remove the 33 backlog files, keeping docs/backlog/.gitkeep because the docs name the folder
- Lift the hold in docs/queue-backlog.md and remove the queue items whose last parts moved, each line copied whole into a task Entry, then renumber the Pool
- Queue sweep eight on track A after sweep seven in docs/queue-feature.md and remove the feature queue items whose last parts moved, then renumber the Pool
- Point the v1-records row of tools/workflow_test.sh and the backlog-moved group of tools/readme_rewrite_test.sh at the sprint file, and rename the two tools/tools_test.sh cases that run them
- Archive the OpenSpec change plan-final-backlog-sweep, which carries no delta spec

---

## Testing

- Run sh tools/workflow.sh sprint-check on the new sprint file, the check of the change's one task, and it passes
- Run the security review of the worktree diff, which finds nothing
- Run the code review of the worktree diff, which finds nothing
- Run BASE=origin/main sh tools/gates.sh pr-body on this body, and it passes

---

## Notes

This change plans work and changes no editor behavior, so no code or spec changes. Each entry is triaged against main when sweep eight is delivered, and the entries in docs/sprints/deferred.md stay deferred because they are not backlog files. The request estimated about 270 entries and the files hold 246.

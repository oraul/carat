docs(plan): plan three backlog sweeps around glass warm round 2

## Summary

Plans three more sweeps of the backlog's largest files as three sprint files of ten tasks each, and holds the sixteen backlog files that Glass warm round 2 will touch. The user asked for more sweeps and for the files that affect the glass warmer to wait, so the next files by entry count take their places and no entry is lost or kept in two places.

---

## Changes

- Add three sprint files, sweeps two to four with 136, 89, and 65 entries, one task per backlog file, each closing as gone the entries whose code no longer exists, re-pointing the live ones, and fixing the live ones test first.
- Move the 290 entries of thirty backlog files whole into those sprint files and remove the emptied files.
- Hold sixteen backlog files for Glass warm round 2, listed at the top of docs/queue-backlog.md and recorded in a decision of docs/queue-feature.md with the delivery order.
- Tell in each sprint task that an entry which changes the look, or whose fix needs a held file, goes to docs/sprints/deferred.md for after round 2.
- Remove the paste-tidy and plugin-host-move queue items and narrow the queue items whose parts moved into the sprints.
- Condense the feature queue's Hold decision, naming the five sprints merged since by pull request, so the new decision fits its budget.
- Narrow the first task of the deferred sprint to leave out the thirty files.
- Point the v1-records row of tools/workflow_test.sh at two held backlog files and rename the tools/tools_test.sh case that runs it.
- Add tools/backlog_sweeps_sprint_test.sh, which pins the hold wording of two sweep-two tasks, with its cases in tools/tools_test.sh and its line in docs/codebase-map.md.
- Add and archive the OpenSpec change plan-backlog-sweeps, with no delta spec as no editor behavior changes.

---

## Testing

- Run sh tools/workflow.sh sprint-check on each of the three sprint files, each reports ok with 10 tasks.
- Run sh tools/workflow_test.sh v1_records, 11 of 11 pass.
- Run sh tools/backlog_sweeps_sprint_test.sh, both groups fail on the design lines because the test reads the design at its unarchived path and the change is now archived.
- Run the security review of the diff, no finding is left open.
- Run the code review of the diff, it raised one finding in each of rounds 1.1 and 1.2, both applied test first and settled, and no finding is left open.

---

## Notes

The tools/backlog_sweeps_sprint_test.sh design lines read the change's unarchived design path and so fail after the archive; the test says it is dropped once sweep two is delivered, and make tools-test runs only its refusal cases, which do not read the design. Nothing is delivered here: the triage of each entry happens when its sprint is delivered, against main then. The sixteen held backlog files stay in place as the next sweep's candidates.

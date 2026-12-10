docs(plan): plan the third spinel bump after the log and finder sprints

## Summary

Plans the third Spinel bump as one sprint of four tasks, and queues it on track A after the log and finder sprints and before the deferred sprint. The user asked for one more bump that also improves carat's code, so the sprint moves the pin to the newest Spinel at delivery, rechecks the notes, drops the workarounds the new pin no longer needs, and adopts the new Spinel support where it makes the code simpler.

---

## Changes

- Add the sprint file docs/sprints/sprint.20261210T134632Z.md with four tasks in order: pin Spinel at the newest commit of its default branch and fix what it breaks, recheck the notes and concurrency facts, drop the workarounds the new pin no longer needs, and adopt the new support where simpler, each with a test.
- Queue the sprint in docs/queue-feature.md on track A after containers-log-view, containers-log-grep, and finder-wide, and before the deferred sprint, and record spinel-bump-two as merged in #393.
- Archive the OpenSpec change plan-spinel-bump-three with its proposal, design, and tasks, with no delta spec since no editor behavior changes.

---

## Testing

- Run sh tools/workflow.sh sprint-check on the new sprint file, ok with 4 tasks.
- Run BASE=origin/main sh tools/gates.sh static, every gate ok: trailer, content, snapshots, docs, scenarios, cases, attribution.
- The security review of the diff found nothing to fix: it added no task to tasks.md, and the diff holds only planning documents with no code, secret, URL, or email address.
- The code review of the diff found nothing to fix: it added no task to tasks.md.

---

## Notes

The sprint names no fixed target: the contributor confirms the newest Spinel commit when the delivery runs, 4e3d1a2b4 being only the lower bound seen at planning. Any failure, warning, or budget overrun the new pin brings is fixed in carat's code, never by an older pin or a raised budget. This is the last bump the user asked for.

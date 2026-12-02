docs(plan): plan the spinel bump into one sprint

## Summary

Plans the Spinel bump as one sprint file of four tasks, so the pin can move to the head of Spinel's master branch before the async sprint. The pin is about 2876 commits behind, and the notes, the concurrency facts, and the workarounds that rest on the old pin must be checked again against the new one.

---

## Changes

- Add a sprint of four tasks in the requested order: spinel-bump, spinel-notes-recheck, concurrency-facts, spinel-workarounds, each with its sources, where, and an accepted-when that fails before its fix.
- Move spinel-workarounds out of Pool item 10 of docs/queue-feature.md, and remove the six backlog entries the queue had folded into it, now cited by the sprint's fourth task.
- Add tools/sprint_refs_test.sh, which checks the lines of docs/spinel-notes.md the sprint cites and the Json reader counts and lint reads it states, and run its refusals from tools/tools_test.sh.
- Correct the sprint's note line numbers and reader counts, which the code review found off by one or miscounted.
- Document the new test in docs/codebase-map.md.
- Archive the plan-spinel-bump OpenSpec change, which changes no editor behavior.

---

## Testing

- Run tools/tools_test.sh through the stage check, 617 of 617 cases pass, including the sprint refs cases.
- Run the workflow's sprint check on the sprint file, it passes.
- Run the security review on the diff, no security finding.
- Run the code review on the diff, round 1 found two findings, the off-by-one note citations and the reader counts, each fixed test first with its own red test, and no finding remains.

---

## Notes

None of the four tasks is delivered by this change, it only plans them. The feature hold of 2026-11-23 still stops any delivery from starting until the user lifts it. The sprint requires every failure the new Spinel brings to be fixed in carat's code, never by pinning an older Spinel, and carat's concurrency stays threads and queues as the base for the async sprint.

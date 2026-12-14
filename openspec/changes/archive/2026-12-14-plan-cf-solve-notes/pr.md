chore(sprints): plan cf-solve-notes for the spinel notes

## Summary

Plans the cf-solve-notes sprint, which records four ideas for Spinel's class-flow solve (cf_solve and cf_call) as local notes in the Spinel notes. The user asked how cf_solve and cf_call could be changed, was told four ideas, and answered "About the cf solve, put on spinel notes". No editor behavior changes here: the sprint that follows writes the note, test first.

---

## Changes

- Add the sprint file docs/sprints/sprint.20261214T061617Z.md with one docs task, a short note in the section "Analysis, tests, and the runner" of docs/spinel-notes.md next to the root-cause note, for the four ideas: skip unreached scopes, a worklist, the fixed shape of a call computed once, and work shared across the three modes.
- Record in the sprint the figures the note carries, from a local scratch experiment at the Spinel pin d6d4a5f0, and mark the ideas that were not measured as not measured, each with what is unknown.
- Record the user's decisions in the sprint: the note is local only, nothing is sent to Spinel or its maintainers, and carat never pins a patched or forked Spinel.
- Add the OpenSpec change plan-cf-solve-notes, archived with its proposal, design, and one task for writing the sprint, with no delta spec since no editor behavior changes.

---

## Testing

- Run sh tools/workflow.sh sprint-check on the new sprint file, it passes.
- Run the tools/gates.sh pr-body check on this body, it passes.
- Run the security review of the diff, the workflow archived the change only after a round with no finding.
- Run the code review of the diff, the workflow archived the change only after a round with no finding.

---

## Notes

The sprint is delivered after compile-root-cause merges, since that delivery writes the root-cause note in the same section and the deferred list entry S5 that idea 1 names. The compile-root-cause sprint, delivered at the same time, is not touched, and neither is docs/sprints/deferred.md or any other planned sprint file. No backlog entry, queue line, or deferred entry held this work, so none moves.

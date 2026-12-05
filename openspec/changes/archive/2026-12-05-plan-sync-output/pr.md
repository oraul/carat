docs(plan): plan synchronized output into glass warm look one

## Summary

Plans synchronized output into Glass warm look one as a new task 8, so every frame carat paints is bracketed in CSI ? 2026 h and CSI ? 2026 l in its one write, and the leave sequence ends with CSI ? 2026 l. The user decided on 2026-12-05 to add it, after plan-glass-warm (#372) left it out with the declined eased scroll; on terminals that hold updates a frame larger than one pty read is then never painted half-written. No editor behavior changes in this pull request.

---

## Changes

- Add task 8 to docs/sprints/sprint.20261205T113101Z.md, written first in the file and delivered first: the bracket around the existing cursor hide and show, leave ending with the closing bracket, never a DECRQM or any mode query, no option, the raw-byte screen tests updated once, the allocation budgets held, and one line in docs/architecture.md beside the screen presenter rule
- Extend that sprint's Decisions line with the user decision, the delivery order 8, 1, 2, 3, 4, 5, 6, 7 that keeps tasks 1 to 7 numbered as other sprint files cite them, and a note for the user to check once on a real Terminal.app that the private mode is ignored silently
- Record the user decision, in the user's words, in the Decisions of docs/queue-feature.md
- Shorten the Track D and sweeps lines of the feature queue Decisions, the first naming its three sprint files as a range and the second pointing to the sweep sprint files for the widened overlap list, to keep the queue within its budget
- Add the archived OpenSpec change plan-sync-output, with no delta specs

---

## Testing

- Run sh tools/workflow.sh sprint-check on docs/sprints/sprint.20261205T113101Z.md, ok with 8 tasks
- Run make check-stage S=docs-lint, all checks pass, the feature queue at 6,924 of its 6,976 bytes
- Run BASE=origin/main sh tools/gates.sh static, every gate passes
- Run the security review on the branch diff, no finding
- Run the code review on the branch diff, no finding

---

## Notes

The task is planned only, nothing is delivered here. Look one still starts after the palette sprint merged and triages its Where lines against main as it then stands, so the screen presenter line numbers may have moved by then. The other Glass warm sprints are unchanged, and the eased scroll stays declined.

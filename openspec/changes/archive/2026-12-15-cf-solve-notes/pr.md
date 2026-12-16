docs(spinel-notes): note the class-flow solve and its four ideas

## Summary

Adds one local note to docs/spinel-notes.md on how Spinel's class-flow solve (cf_solve and cf_call) could be made cheaper, with four ideas, their measured figures, and what is unknown. The user asked for it to be put on the Spinel notes and decided that nothing is sent to Spinel, so the note is local only and carat never pins a patched or forked Spinel.

---

## Changes

- Document the class-flow solve in docs/spinel-notes.md at pin d6d4a5f0: three solves per analysis, every node walked every round, and the figures from a local scratch experiment.
- Document four ideas, skip unreached scopes, a worklist, the fixed shape of a call computed once, and work shared across the three modes, each with what it changes, its figures or not measured, and what is unknown.
- Point idea 1 at S5 of docs/deferred.md and name the narrow loading of task 3 of compile-root-cause as carat's own lever for the same cost.
- Add tools/cf_solve_notes_test.sh with six groups, list it in docs/codebase-map.md, and run each group from tools/tools_test.sh.
- Fix the plans-into-moved, plans-into-proposals, and plans-into-mapped rows of tools/workflow_test.sh so they also read a change from its archived directory, which is where every delivered change of the 17 moved ones ends up.
- Keep the queue pin of docs/queue-feature.md: the pin keeps main's 40 lines, and queue_untouched reads the file without the Tools test speed bullet; a new row, plans-into-queue-pin, asserts the 40 lines, and the old row and its assertion are kept.
- Archive the change as cf-solve-notes with its design and tasks.

---

## Testing

- Run each group of tools/cf_solve_notes_test.sh (note, ideas, links, wired, pointer, prtext), all pass.
- Run the workflow_test.sh groups plans-into-archived, plans-into-queue-feature, plans-into-queue-pin, plans-into-moved, plans-into-proposals, and plans-into-mapped, all pass with 4, 5, 2, 87, 51, and 34 rows.
- Run the tdd proof of the change, which replays the red and green commit of each of its tasks 1.1 to 1.4, 2.1, 2.2, 3.1, 3.2, and 3.3, all confirmed.
- Run the security review of the diff, no finding; the change holds documents and tests only.
- Run the code review of the diff, two findings, that the note named task 2 of compile-root-cause for the narrow loading where it is task 3, and that this text still described a 41-line queue pin; fixed test first by tasks 2.1 and 2.2, and the next round had no finding.

---

## Notes

The widening past docs was approved by the session under the user's standing rule after the verify step failed on two rows of tools/workflow_test.sh: the archived path is the general fix, and the queue pin stays at main's 40 lines because the plan of tools-test-speed added a Decisions bullet to docs/queue-feature.md, which main's own filter in queue_untouched already leaves out. No row is dropped or loosened. tools-test-speed runs beside this change and also edits tools/workflow_test.sh; if it merges first, main is merged and both edits kept. The note cites Spinel functions by name, not by line, and the figures come from one machine, two runs each.

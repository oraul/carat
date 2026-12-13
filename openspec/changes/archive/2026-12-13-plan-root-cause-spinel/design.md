# Design

## Context

- Spinel is pinned at d6d4a5f0. The plan was written on main 353f48ad, after build-repeats (#404) merged. The council measured on main 554a8cd0, with the toolchain of each pin (d6d4a5f0 and 3f2edb3f) built under tmp/.
- rbs-tests is being delivered. rbs-strict, compile-root-cause, and the gated bump follow, and the user is asked before make-test-workflow.
- compile-root-cause had five tasks: the root cause, narrow loads, balloon fixes, the upstream list, and the shards if measured. The council's fixes fill in what those tasks left open.

## Decisions

- No new sprint. Every fix fits compile-root-cause or the bump, as the user asked ("Amend only compile-root-cause, and the bump sprint if C4 goes there").
- No security item is in the request, so none comes first.
- The council's items map onto compile-root-cause:
  - C1 becomes task 2, whose form the user decided: narrow requires.
  - C2, C3, and C5 become new tasks 3, 4, and 6.
  - C6 is the existing shards task, now task 8.
  - C7 becomes new task 9.
  - S1 to S5 join the upstream list, now task 7.
- The tasks are renumbered in delivery order. C2 and C3 have to land before the shards and C7 are measured, and the remaining balloon fixes follow C1 to C3. The Decisions line names the old and new numbers, and the old text's references (the typing task, the shards task) now name the new numbers. No other file cites those numbers; the bump cites only "compile-root-cause task 1", which is still task 1.
- C4 goes into the bump as its task 5. Its red, the cc failure in sp_MessageHistory_initialize_entry1, shows only at the new pin, and compile-root-cause builds at d6d4a5f0. Task 1 of the bump now says task 5 is delivered right after the pin moves, before its make check. If the pin confirmed at delivery no longer miscompiles, the alias is still dropped by a red commit that keeps the rows passing, the same pattern as the bump's task 3.
- C2's guard (an_settle_seed_boxes changed= above 0 fails a root) goes test first on today's runner, which re-runs once at both pins. C3 then makes the guard pass on the library root at the newest pin and goes after the next raisers the guard finds.
- C5 measures main as build-repeats left it before it changes anything. A part main already gives is recorded and not changed.
- Each new or amended task carries the user's words and the council's figures in its Entry. Task 1's Entry holds the council's findings whole.
- Where lines: those this amendment adds cite 353f48ad, and the older ones stay at 656bb0ec (compile-root-cause) and f9cbd81f (the bump). Spinel's file:line references are the council's reading, which the delivery confirms at the commit each one names.
- Measurements at 3f2edb3f are only ever taken in a scratch tree, as diagnosis, never as a pin. A fork is never pinned; S1 to S5 are written to be offered upstream with their figures.
- No item moves: no backlog entry or queue line holds this work. docs/queue-feature.md already names this order (root cause, then bump three gated) and stays at its 6976-byte budget untouched.

## Risks

- The figures carry up to 24% noise between identical programs. Each task records before and after at d6d4a5f0 through make, and the conditional tasks (8, 9) act only on a gain beyond the noise band of about 15 s.
- Task 2 touches about 27 library files and about 191 tests. Converting them in batches, each under a budget that is only tightened, keeps any one delivery round small.
- The seed guard could fail a root for a cause only Spinel can remove (S4). Tasks 3 and 4 clear the carat causes first. A root still failing after them means a cause the delivery records, and no budget is raised to live with it.
- The council inferred, without measuring, that C2 also removes the --strict-rbs refusal. Task 3 records the refusal count before and after instead of assuming it.

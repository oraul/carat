# Design

## Context

- Spinel is pinned at d6d4a5f0. The plan was written on main 80ecfae1; the council read main 5acf28a4.
- rbs-tests is being delivered. rbs-strict is next.
- The bump to the newest Spinel (`docs/sprints/sprint.20261210T134632Z.md`) is held. Its branch measured 5d4a2888 with every type-inferring pass about 10x slower.
- The Makefile, `tools/workflow.sh`, `tools/run_tests.sh`, and `.github/workflows/ci.yml` run the analysis of the same sources several times per delivery, and run in sequence on 4 cores.

## Decisions

- One new sprint, build-repeats, with five tasks in the user's order (a) to (e), each test first through make with a tools test row. The user named every task, so the sprint is not split.
- No security item is in the request, so none comes first.
- build-repeats runs now beside rbs-tests and rbs-strict. It touches tools/, the Makefile, CI, and the workflow; rbs-strict also edits the Makefile and CI. Whichever of the two merges second merges main and resolves test first.
- The user approved the workflow and stage changes ("Approve all"). So build-repeats changes `tools/workflow.sh`, the stage lists, verify, and CI directly. make-test-workflow's task 6 still asks first for any change it proposes itself.
- Amendments are written into the planned sprint files, not into new ones, so every item stays in exactly one sprint:
  - rbs-strict: the Decisions line, a row in task 1, and the pin of task 2's figures.
  - compile-root-cause:
    - the Decisions line;
    - task 1's measurements and bisect;
    - task 3's typing of the Array[untyped] ivars and constants read with [i], only if the bisect implicates the memo;
    - task 4's per-pass table and first bad commit;
    - a new task 5, the runner shards, only if measured (the user's decision 4).
  - The bump: a Decisions amendment that wins over its older ordering, and the gate in task 1's Accepted when line, which falls back to d6d4a5f0 and a deferred entry. After the bump the user is asked before anything else starts.
  - make-test-workflow: the start condition, and the parts that build-repeats covers, marked as set aside in tasks 4, 5, and 6.
- The amended sprints' Decisions lines say the amendment of 2026-12-13. Their old Where lines stay, cited at their planning commits. The new sprint cites the lines at 80ecfae1.
- The queue's Order line names the new track A order, and keeps the measured RBS order and "widening origins" that the widen-origins queue group reads. The Build time line keeps "rbs-domain typed carat/domain/". To stay within 6976 bytes, the stale "first, before Spinel bump three" of the logs line and "merged at its end" of the build time line are dropped.
- No item moves: no backlog entry or queue line holds this work.

## Risks

- build-repeats and rbs-strict both edit the Makefile's compile rules and CI. The merge of main by whichever lands second resolves this, test first.
- Taking diagnose out of the stages could drop a check. Task 2 proves each live leg failing in the guarded compiles before diagnose leaves.
- The bounds of task 5 are set at today's figures on a shared 4-core machine. They are ratios, so they move less with load than seconds do. They are only ever tightened.
- The queue is exactly at its byte budget. The next planner that edits it has to shorten a delivered line first.

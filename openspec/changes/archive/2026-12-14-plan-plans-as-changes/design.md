# Design

## Context

- main is at fcf057f4 and Spinel is pinned at d6d4a5f0.
- docs/sprints/ holds 52 sprint files and deferred.md (21 entries): 35 finished once compile-root-cause (20261211T110417Z) and readme-demo (20261214T062324Z) merge, and 17 pending.
- deliver.js copies main's tools/ at Prepare (`deliver.js:418`), and its Ship runs `outcome CHANGE SPRINT && git add docs/sprints` (`:562`). A running delivery breaks if main drops those first.
- `planner_branch` (`tools/docs_lint.sh:291-297`) knows the planner's lane by an added sprint file. Nothing stops a contributor from editing a sprint file today.
- `stays` (`tools/gates.sh:240-248`) accepts "- PATH: unchanged, REASON" from any proposal.md in the diff.

## Decisions

- One sprint, D1, with six tasks, (a) to (f) of the request in its order. It is not split, as the user asked.
- No security item is in the request, so none comes first.
- D1 is the last sprint file. It stays in docs/sprints/ after D1, because D1's own Ship runs main's old `outcome` against it. D2 deletes it.
- plan.md keeps the sprint format byte for byte, so `plan-check` is `sprint-check` at a new path, and the `[sprint N]` tag of tasks.md stays.
- The freeze lets a branch other than a planner's move its own change's plan.md, unchanged, into openspec/changes/archive/DATE-CHANGE/. An archive move is not a planner's added plan.md: git's pathspec `*` crosses slashes, so the lane check must exclude archive/.
- The gates.sh risk gets a row: a planned change's proposal.md, added beside its plan.md, never satisfies "unchanged, REASON" for a delivery's process change.
- Every test is written first, in tools/workflow_test.sh, or beside docs_lint's and gates' own rows in tools/tools_test.sh, and run by make tools-test.
- CLAUDE.md changes by the three approved lines only. Any other CLAUDE.md change is a stop for the user.
- No item moves: no backlog entry, queue line, or deferred entry holds this work.

## Risks

- A deferral in D1 would recreate docs/sprints/deferred.md through main's old outcome. The sprint requires none. If one cannot be avoided, D2 folds it into docs/deferred.md.
- D1 touches 3 scripts, about 10 prose files, and about 20 tests, and the about 80 workflow_test.sh groups that pass a sprint path change mechanically. Each test edit needs its red and green proof.
- Tests that read a deleted finished file (spinel_pin_test.sh, glass_warm_plan_test.sh) must drop those reads in D1, while their reads of pending files stay for D2.
- make-test-workflow (20261211T110418Z) cites workflow.sh and deliver.js lines that D1 moves, so its contributor re-reads them.
- The word "sprint" survives in the `[sprint N]` tag, the plan format, and the queues' `## Sprint N` sections. Renaming them is a later, optional chore.

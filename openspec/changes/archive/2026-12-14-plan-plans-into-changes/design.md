# Design

## Context

- main is at c9bab128 and Spinel is pinned at d6d4a5f0.
- docs/sprints/ holds 19 sprint files: 17 pending, D1's own (20261214T071526Z, finished at #415), and scan-text-locale's (20261214T075947Z, finished at #413).
- 13 of the pending files name their delivering change in their own Decisions line and in the queues. The user named the other four: features, deferred, mermaid-diagrams, and glass-warm-motion. The 17 names are distinct, and none is an open or archived change.
- `plan-check CHANGE` (`tools/workflow.sh:95-118`) reads `openspec/changes/CHANGE/plan.md` in the sprint format, so a moved sprint file passes it as it is.
- The queues cite docs/sprints/ 26 times, and docs/deferred.md 25 times, one of them backticked. Several tests read pending files there.

## Decisions

- One plan, D2, with three tasks, items 1 to 3 of the request in its order. It is not split.
- No security item is in the request, so none comes first.
- "The paths it cites to other sprint files" means the paths into docs/sprints/. A pending file becomes its plan.md path, and docs/sprints/deferred.md becomes docs/deferred.md. Finished files stay as plain-text history, as D1 left them.
- Each `git mv` is committed before its text is rewritten, so `git log --follow` keeps the history.
- The queues stay within their budgets. The feature queue has 8 bytes of headroom. Citations of finished files may be dropped to make room, as the request allows, and the budgets are never raised.
- CLAUDE.md does not change. Any change it seems to need is a stop for the user.
- No item moves: no backlog entry, queue line, or deferred entry holds this work.

## Risks

- D2's branch adds 17 plan.md files. `planner_branch` (`tools/docs_lint.sh:298-307`) reads it as the planner's lane, so both queues are checked. The freeze lets the branch edit the plan.md files it adds.
- The guard row has to tell real reads of docs/sprints/ apart from fixtures in throwaway repositories (`group_plan_lane`) and from plain-text history.
- The workflow_test.sh groups that grep docs/sprints/ for an entry (tidy3, round13, round3b, round5b) must find it again in a plan.md or in docs/deferred.md.

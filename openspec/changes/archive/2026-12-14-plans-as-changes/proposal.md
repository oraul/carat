# Proposal: plans as changes

## Why

The user asked on 2026-12-14 "why do we need the sprint if we already have the openspec?", then "Hmm maybe dropping is better, so we maintain cleanse the repo". A read-only council (four analysts and a judge, at main fcf057f4) decided: docs/sprints/ is dropped. Each plan becomes openspec/changes/NAME/plan.md in today's sprint format, which only the planner may edit (it is frozen), archived with its change. docs/sprints/deferred.md moves to docs/deferred.md. The order, the tracks, and what runs beside what stay in docs/queue-feature.md and docs/queue-backlog.md, keyed by change name. The user decided the same day: this change (D1) runs alone after compile-root-cause and readme-demo have merged, then D2 (plans-into-changes) moves the 17 pending sprint files, then make-test-workflow and the rest of the chain. The sprint file of this change is `docs/sprints/sprint.20261214T071526Z.md`. This change adds no editor behavior.

## What Changes

- tools/workflow.sh: `sprint-check FILE` becomes `plan-check CHANGE` reading openspec/changes/CHANGE/plan.md in the same format, `outcome CHANGE` reads that plan.md and writes docs/deferred.md, `preflight contributor CHANGE` takes the change, and the header says so (tasks 1.1 to 1.4).
- .claude/workflows/deliver.js: a delivery takes `{ change, branch }` and needs the change's plan.md, the `sprint` argument is refused, plan mode stays for the planner, the plan verify loops plan-check over openspec/changes/*/plan.md, and the Ship step runs `outcome CHANGE` and commits docs/deferred.md (tasks 2.x).
- tools/docs_lint.sh: the planner's branch is the one that adds an openspec/changes/NAME/plan.md, and no branch, a planner's too, modifies or deletes a plan.md that stood at its base (the freeze); a pending planned change's proposal.md does not satisfy the "unchanged, REASON" check of tools/gates.sh for a delivery (tasks 3.x).
- docs/sprints/deferred.md moves to docs/deferred.md with `git mv`, and every reader is repointed (tasks 4.x).
- The 35 finished sprint files, the one-shot tests that pin them, and their rows in tools/tools_test.sh and docs/codebase-map.md are deleted (tasks 5.x).
- The citations of the deleted sprint files in docs/deferred.md (17 From lines) and docs/spinel-notes.md (line 122) lose their backticks and stay as plain text, as the user decided; no check is loosened (task 5.39).
- The findings of review round 3 (tasks 9.1 to 9.7): the pull request text counts the tasks and names the CI repairs, its review bullet counts the review tasks, its citation count is the 17 that docs/deferred.md holds, the history row of plan-deferred-move asks a shallow checkout only where the move is cut off, the CI repairs carry the tags of the plan tasks that own their rows, the design list has no split, and this proposal names the tasks of the round.
- The prose: exactly the three approved lines of CLAUDE.md, docs/workflow.md, the planner, contributor, and reviewer agents, docs/conventions.md, docs/codebase-map.md, and README.md (tasks 6.x).

## Capabilities

None: no editor behavior changes (`skip_specs`).

## Constraints

- CLAUDE.md changes by exactly the three edits the user approved ("Approve now"): line 27 "- The planner writes every plan into openspec/changes/NAME/plan.md, which only the planner edits.", line 28 "- The deliver workflow delivers one planned change: the contributor applies its plan's tasks test first," with the rest of the line unchanged, line 29 "- Work set aside goes to docs/deferred.md." Any other CLAUDE.md change is a stop for the user.
- The 17 pending sprint files and this change's own sprint file stay in docs/sprints/ untouched; D2 moves them and rewrites the queue citations.
- The delivery's outcome reports no deferred task: a deferral would recreate docs/sprints/deferred.md through main's old outcome.
- The archived OpenSpec changes are history and are not rewritten.
- Every test that runs spinel or spin puts the toolchain on its own PATH, since the tdd proof replays task commands outside make.
- Nothing is skipped, disabled, or quarantined, no assertion is lost, no budget or guard is loosened.

## Out of scope

- D2 (plans-into-changes): moving the 17 pending sprint files and deleting docs/sprints/.
- Nothing is sent to Spinel or its maintainers.

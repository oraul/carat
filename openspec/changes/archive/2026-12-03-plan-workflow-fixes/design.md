# Design

## Context

The seven items come from the user's request alone; no queue line, backlog entry, or deferred entry holds them. The architecture-and-map, facet, and git sprints are planned and not yet delivered; the new sprint goes before all three and none of them is edited.

## Decisions

- One sprint, no split, seven tasks in the user's order. They touch the same few files (`.claude/workflows/deliver.js`, `.claude/agents/merger.md` and `contributor.md`, `tools/workflow.sh`, `tools/workflow_guard.sh`, `.claude/settings.json`, and `tools/workflow_test.sh`), so splitting them would only make parallel deliveries meet.
- Every Accepted when names `tools/workflow_test.sh` rows that fail before the fix, with `make check-stage S=tools-test` passing after it.
- `merge-standalone` names the guard's merger profile in its Where and Accepted when: at planning `tools/workflow_guard.sh` refuses gh, a redirect, and any chained command for the merger, and checks the squash merge only as an mcp__github__ call, so the gh api call must be admitted there with the same checks (squash, origin's repository, a listed worktree head, the archived pr.md's title and body).
- `body-gate-words` changes no gate: `tools/gates.sh` checks only "security review" in the Testing section at planning, and the task tells the packaging start the words and has it run the gate itself.
- The Decisions line of the sprint records the user's decisions as the request states them: the allow rule for the gh api merge beside the kept deny of `gh pr merge`, advisory findings looping as now, and the two deferred workflow items staying deferred.
- The feature queue's Hold decision is shortened to fit the new order in its byte budget.

## Risks

- `merge-standalone` changes the merger's guard and the project settings, which the contributor's rules hand to the user when a review finding asks for them; here the sprint task itself asks, from the user's request.
- `resume-at-head` adds a head read where a step has none; the contributor keeps the runner starts it adds few.

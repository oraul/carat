# Proposal: add the two tools queue items to the tools sprint

## Why

The user asked on 2026-12-03 to put every tools file in the same sprint. The tools sprint (docs/sprints/sprint.20261203T225535Z.md, planned by plan-tools-sprint, #356) left out two docs/queue-backlog.md items, `ruby-guard` (tools/agent_guard.sh) and `scan-scheme-host` (tools/scan_text.sh), because they have only a queue line and no backlog entry. Asked whether to add them, the user did not answer within 5 minutes, and the user's standing rule of 2026-12-03 is to apply the recommendation, add both, when they do not answer within 5 minutes.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Amend `docs/sprints/sprint.20261203T225535Z.md` (tools): `ruby-guard` joins task 1 (the guard) and `scan-scheme-host` joins task 5 (the rules and the two scanners), each in the task's Source, Heading, Where, Accepted when, and Entry, its queue line as its Entry; the amendment recorded in its Decisions.
- Remove both from Pool item 8 of `docs/queue-backlog.md`, which keeps `main-docs-lint`, and record the move in its Decisions.

## Out of scope

- Any other sprint change; the delivery order stays as recorded.
- Any delivery: the fixes happen when the tools sprint is delivered.

## Impact

- The tools sprint file and `docs/queue-backlog.md`.
- No delta specs (`skip_specs: true`).
- CLAUDE.md: unchanged, no process file changes.

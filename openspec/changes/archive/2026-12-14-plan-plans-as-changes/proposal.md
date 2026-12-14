# Proposal: plan plans-as-changes, the last sprint file

## Why

On 2026-12-14 the user asked "why do we need the sprint if we already have the openspec?", then "Hmm maybe dropping is better, so we maintain cleanse the repo". A read-only council of four analysts and a judge, at main fcf057f4, decided:

- docs/sprints/ is dropped. Each plan becomes `openspec/changes/NAME/plan.md` in today's sprint format, only the planner edits it, and it is archived with its change.
- docs/sprints/deferred.md moves to docs/deferred.md.
- The order, the tracks, and what runs beside what stay in docs/queue-feature.md and docs/queue-backlog.md, keyed by change name.

The user's decisions the same day, asked and answered:

- "After the two running": D1 is delivered alone, once compile-root-cause and readme-demo have merged, then D2, then make-test-workflow and the rest of the chain.
- "Approve now": exactly three CLAUDE.md edits, lines 27 to 29, quoted in the sprint's Decisions line, and no other CLAUDE.md change.
- "Use these names": features (20261203T220601Z), deferred (20261203T220602Z), mermaid-diagrams (20261204T152750Z), and glass-warm-motion (20261205T113104Z), for D2.

The deliver workflow still delivers sprint files, so D1 is planned as one, the last.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261214T071526Z.md`, D1, plans-as-changes (6 tasks, change plans-as-changes, branch chore/plans-as-changes):
  - task 1: tools/workflow.sh, `plan-check CHANGE`, `outcome CHANGE` writing docs/deferred.md, `preflight contributor CHANGE`, the header;
  - task 2: .claude/workflows/deliver.js, `{ change, branch }`, refused without the change's plan.md, plan mode kept, the plan verify over openspec/changes/*/plan.md, the defer commit adding docs/deferred.md;
  - task 3: tools/docs_lint.sh, the planner lane by an added plan.md, the freeze of plan.md, and a row for the gates.sh "unchanged, REASON" risk;
  - task 4: `git mv docs/sprints/deferred.md docs/deferred.md` and every reader repointed;
  - task 5: the 35 finished sprint files deleted with their one-shot tests and rows;
  - task 6: the prose, CLAUDE.md's three approved lines only, docs/workflow.md, the agents, docs/conventions.md, docs/codebase-map.md, README.md.

## Out of scope

- Any delivery or code change. The sprint does those.
- D2, plans-into-changes, planned after D1 merges as the first plan.md: it moves the 17 pending sprint files, deletes this sprint file and docs/sprints/, and rewrites the queue citations.
- The 17 pending sprint files and the two running ones, which stay as written.
- The archived OpenSpec changes, which are history.
- Backlog, queue, and deferred entries: none holds this work, so none moves.
- Anything sent to Spinel or its maintainers.

## Impact

- One new sprint file under `docs/sprints/`.
- No delta specs (`skip_specs: true`).

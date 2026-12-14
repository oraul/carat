# Proposal: plan plans-into-changes, the first plan.md

## Why

On 2026-12-14 the user asked "why do we need the sprint if we already have the openspec?", then "Hmm maybe dropping is better, so we maintain cleanse the repo"; the council's verdict drops docs/sprints/. D1, plans-as-changes, merged at main c9bab128 (#415), so the planner now writes every plan into `openspec/changes/NAME/plan.md`. D2, plans-into-changes, finishes the move: the 17 pending sprint files become plan.md files, the two finished ones and docs/sprints/ go, and every citation is rewritten. The user's decision "Use these names" names the four changes whose sprint files named none: features, deferred, mermaid-diagrams, and glass-warm-motion.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `openspec/changes/plans-into-changes/plan.md`, D2 (3 tasks, change plans-into-changes, branch chore/plans-into-changes), with its `.openspec.yaml` (`skip_specs: true`) and a short proposal.md:
  - task 1: the 17 pending sprint files moved by `git mv` to their changes' plan.md, each with its `.openspec.yaml` and proposal.md;
  - task 2: the finished sprint files of plans-as-changes and scan-text-locale deleted, then docs/sprints/;
  - task 3: every citation of docs/sprints/ rewritten to the plan.md paths, and a guard row.

## Out of scope

- Any delivery or code change. The plan does those.
- CLAUDE.md, which D1 already changed.
- The archived OpenSpec changes, which are history.
- Backlog, queue, and deferred entries: none holds this work, so none moves.
- Anything sent to Spinel or its maintainers.

## Impact

- One new planned change under `openspec/changes/plans-into-changes/`.
- No delta specs (`skip_specs: true`).

# Proposal: plans-into-changes, the pending plans move into their changes

## Why

D1, plans-as-changes, merged at main c9bab128 (#415): every plan now lives in its change as `openspec/changes/NAME/plan.md`. The 17 pending sprint files, D1's own finished sprint file, and scan-text-locale's finished one still sit in docs/sprints/, and the queues, the deferred list, and several tests still cite them there. The user decided on 2026-12-14 to drop docs/sprints/ ("Hmm maybe dropping is better, so we maintain cleanse the repo").

## What Changes

The plan is `openspec/changes/plans-into-changes/plan.md`, three tasks, delivered on branch chore/plans-into-changes:

- task 1: `git mv` each of the 17 pending sprint files to `openspec/changes/NAME/plan.md`, with its `.openspec.yaml` and a short proposal.md, its citations of other sprint files rewritten to their plan.md paths;
- task 2: delete the two finished sprint files, then docs/sprints/;
- task 3: rewrite every citation of docs/sprints/ to the plan.md paths, with a guard row that fails if docs/sprints/ reappears.

## Out of scope

- CLAUDE.md, which D1 already changed; a needed change is a stop for the user.
- The archived OpenSpec changes, which are history.
- Any editor behavior.

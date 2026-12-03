# Proposal: plan the README sprint

## Why

The user asked on 2026-12-03 for one sprint of one task, `readme-rewrite`: README.md, 47,506 bytes in 203 lines with paragraphs past a thousand characters, was written for agents and is rewritten for people, with the same hygiene as CLAUDE.md and docs/architecture.md, its details moved to the docs that own them and a Mermaid flowchart of the delivery pipeline. The deliver workflow delivers sprint files, so the plan writes the one sprint file and records where it falls in the delivery order.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261203T223853Z.md` (README), 1 task: `readme-rewrite`, its scope as the user confirmed it, the diagram included.
- Record the delivery order in the Decisions of `docs/queue-feature.md`: architecture and map, README, facet, git, then security, features, deferred, containers.

## Out of scope

- Any delivery.
- The entries of `docs/backlog/README.md.md`, cited by the sprint, not moved: by the user's words the task closes those the rewrite makes obsolete and moves the others with their text.

## Impact

- The new sprint file and `docs/queue-feature.md`.
- No delta specs (`skip_specs: true`).

# Design

## Context

The request is one small sprint of two tasks, first in line. It reverses task 12 of the workflow hardening sprint (`docs/sprints/sprint.20261204T180731Z.md`, merged as #371), which moved the contributor to the top tier. No backlog entry or queue line holds these items, so the user's request is their Source and each Entry quotes the user's tasks.

## Decisions

- One sprint file, two tasks, in the user's order: the model: line with its row first, then the docs.
- No tier name is written outside an agent's model: line, since the scanner allows it nowhere else. The user's words are quoted with each tier name as its place among the three short tier aliases of TIERS, as the workflow hardening sprint did.
- A grep at planning over `docs/`, `.claude/`, `openspec/specs`, `README.md`, and `tools/` found no sentence saying the contributor runs on the top tier, outside the row title task 1 changes. So task 2 asks the delivery to grep again and to add the reason to step 2 of `docs/workflow.md`, the planner's reading of "updated with the reason". The delivered sprint file and the archived workflow-hardening change are records and stay.
- No openspec spec states the contributor's tier, so no delta spec is planned; task 2 adds one only if the delivery finds such a spec.
- The feature queue had 19 bytes left of its 6,976. The Decisions line is added and room is made by marking merged work merged (#368 and #371, dropping the priority that only the merged workflow hardening sprint held) and by naming the three sweep files as a range; no open decision loses a fact.

## Risks

- The delivery edits `.claude/agents/contributor.md`, which the contributor's rules card names. The sprint's Decisions line records that the user decided this edit, so the contributor applies it and does not stop.

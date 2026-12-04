# Proposal: plan the reading view and Mermaid sprints on track D

## Why

On 2026-12-04 the user read two design councils and decided them. The first covers the Markdown reading view: a calm page with a centred measure, tone instead of boxes, the place kept both ways, and heading jumps and links. The second covers drawing Mermaid diagrams: an engine in core behind a format-neutral reader seam, drawn through the async port in slices. The user asked for three sprints, one sprint file each, on a new track D in this order: the reading view's look, its navigation, then Mermaid diagrams. The user also asked to keep the async port in mind for every piece of work longer than a frame. The deliver workflow delivers sprint files, so this plan writes the three files and moves the queue items and backlog entries they take.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261204T152748Z.md` (reading view, the look), 13 tasks: the reading council's sprint 1 tasks 1 to 11, 17, and 18.
- Add `docs/sprints/sprint.20261204T152749Z.md` (reading view, navigation), 6 tasks: the reading council's sprint 1 tasks 12 to 16, and search of the drawn text.
- Add `docs/sprints/sprint.20261204T152750Z.md` (Mermaid diagrams), 15 tasks: the engine council's 14 tasks with the reader-seam task after its task 4.
- Move the queue items `markdown-reading-e` (Pool 7) and `mermaid-spike`, `mermaid-flowchart`, and `mermaid-sequence` (Pool 9) of `docs/queue-feature.md` into the sprints. `vim-folds-d`, `tree-spike`, and `markdown-preview` stay.
- Move the backlog entries a task fixes anyway into it whole: two of the three entries of `docs/backlog/carat/use_cases/docs/format_docs.rb.md`, four of the seven of `docs/backlog/carat/domain/markdown_text.rb.md`, one of the two of `docs/backlog/carat/domain/docs_text.rb.md`, and the only entry of the backlog file of `carat/use_cases/docs/toggle_reading.rb`, which is deleted with it.
- Record track D and the new track B (facet, features, Glass warm round 2) in the Decisions of `docs/queue-feature.md`.

## Out of scope

- Any delivery. The work happens when each sprint is delivered: reading-look on feature/reading-view-look, reading-nav on feature/reading-view-navigation, and mermaid-diagrams on feature/mermaid-diagrams.
- The keyword colour move and the warm palette values, which belong to Glass warm round 2 (not yet planned).
- The backlog entries of the four named files that no task fixes anyway, which stay where they are.
- Any change to the other sprint files.

## Impact

- The three new sprint files, `docs/queue-feature.md`, and the four backlog files.
- No delta specs (`skip_specs: true`).
- CLAUDE.md: unchanged, no process file changes.

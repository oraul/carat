# Design

## Context

The request names three sprints in a fixed order on a new track D. The content comes from two design councils the user decided on 2026-12-04. Their reports live outside the repository and are temporary. Every rule, cap, and drawing a task needs is therefore copied into the sprint files, and no file names the reports. Only the queue item `markdown-reading-e` and the three mermaid items exist as queue lines. The other tasks are the councils' tasks, and the user's request is their Source.

## Decisions

- Three sprint files, one second apart, in the user's order: the look (13 tasks), navigation (6 tasks), Mermaid diagrams (15 tasks). The split follows the user's request, not the councils' two-sprint proposal.
- Every sprint's Decisions line holds all of the user's decisions: the five reading-council answers, the reader seam, the engine council's five answers, async, and the track change. The keyword colour move is recorded as Glass warm round 2's, and the plugin-hook answer as superseded.
- A backlog entry moves only when its task fixes it anyway, and it moves whole:
  - into look task 1: the floats' table proof (the surface request keeps the floats unchanged);
  - into look task 6: the formatter's periodic findings (the markers dropped inside code spans);
  - into look task 9: the three table entries of markdown_text.rb and docs_text.rb's markdown-reading-c findings (the frameless tables remove the narrow-table source path and the bar hang);
  - into look task 10: the short fence names;
  - into navigation task 1: ToggleReading's unused Command (that task rewrites the call).
  The other entries of those files stay.
- `markdown-reading-e` goes on look task 1 (the surface request), as the request and the council place it. Its entry notes that its earlier scope, rules and list gaps, is drawn by look tasks 7 and 11.
- Async proof per sprint:
  - look: one row showing that the toggle submits no task, since its formatting stays synchronous;
  - navigation, task 3: a key handled between two slices of a rebuild, a cancel on leave, and overrun at 0.0 on the real FiberRunner;
  - Mermaid, tasks 6 and 13: the same three rows, plus the bench's overrun at 0.0 at the caps.
  ManualAsync's overrun is always 0.0, so these rows name FiberRunner.
- The drawings a test compares cell for cell are copied verbatim from the report by script: mockup A for look task 12, and drawings A, C, and D for Mermaid tasks 9, 11, and 12. Each sits in a fence at column 0, with the planner's reading of its source beside it. The test may adjust the source, never the rows.
- The Where lines cite main at planning (0fea9ab). Navigation and Mermaid build on the sprints before them, so they triage their lines against main when they start.
- The queue's Hold line gets track B's new list and a pointer to the new Track D line, so the two lines do not contradict each other.

## Risks

- The look sprint and the sweep sprint (its "Small surface and wording tidy" entry) both touch the framed flag. The features sprint's task 3 also touches markdown_text's width counting. Each sprint's Decisions line says the later delivery triages its part against main.
- The records layout of the table fallback, the ASCII glyphs of the diagram map, and the sources of the drawings are the planner's readings. Each is marked as such so the delivery can settle it in its spec.

# Design

## Context

The request names one item, `readme-rewrite`, which no queue line or backlog entry holds; the user defined its scope on 2026-12-03 and confirmed it as written. The architecture-and-map sprint is being delivered now; the facet, git, security, features, deferred, and containers sprints wait behind it.

## Decisions

- One sprint file, one task, no split, as the user asked. Its timestamp is the planning time; the delivery order is recorded in its Decisions line and in the Hold decision of docs/queue-feature.md, which places it right after the architecture-and-map sprint and before the facet sprint.
- The twelve entries of docs/backlog/README.md.md stay in place and are cited: the task closes the obsolete ones and moves the others with their text, so if the task is deferred no entry is lost.
- The three Ruby tests the user names read no README.md text at planning, only README file names; the sprint says so, and they change only if the rewrite gives them a reason.
- The gates' README rows (tools/gates.sh, which requires README.md on a make target, configuration, compatibility, process, or spec change) follow the new text: where the moved text now lives in another doc, that doc is what the gate asks for. This is the planner's reading of "follow the new text", recorded in the sprint's Decisions.
- The Accepted when line puts the docs-lint rows first (README.md's byte budget, the paragraph length, one mermaid block naming the four agents with no link), so each fails before the rewrite.

## Risks

- The architecture-and-map sprint also edits the BUDGETS lines of tools/docs_lint.sh and docs/conventions.md; delivering this sprint after it keeps the two from meeting.
- The diagram must hold no link; the docs-lint content scan and the new mermaid row both catch one.

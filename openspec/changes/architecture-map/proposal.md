# Proposal: rewrite the architecture and the map

## Why

The user asked on 2026-12-03, after the async sprint merged (#350), for an architecture-and-map sprint delivered first. The architecture council found the architecture sound and the documents too heavy: `docs/architecture.md` is 88 KB of class descriptions that the code headers and the map already hold, its numbered section references break whenever a section moves, the codebase map lists every class with its methods in feature areas that no check ties to the layers, and three classes of `carat/domain/json.rb` have no header while the `ProcessRunner` header lists too few threads.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it changes documents and their checks, no editor behavior.

- Task 1, `architecture-rules` (items 1.1 to 1.9): `docs/architecture.md` holds only each layer's concept and hard rules, the Clean Architecture rules of what may never mix, and the Spinel and concurrency rules, each lint-checked rule tagged lint-checked or review, with no class description; the testing section moves to `docs/conventions.md` and the Spinel pin facts to `docs/spinel-notes.md`; `test/lint.rb` finds the port table by its heading name and refuses `Ports::` in a plugin; `tools/docs_lint.sh` refuses a numbered section reference to the architecture, checks that a heading-name reference resolves, and holds the document to its own byte budget; `docs/architecture.md` is added to `tools/rules.sh` (`documentation()` and `TOOLS_RE`) and the stages of `tools/workflow.sh`, so a document-only change still runs the lint test; the tests that pin its text are rewritten to the new headings.
- Task 2, `map-contents`: `docs/codebase-map.md` becomes a table of contents by layer, then context group, then class and file names, each group with a boundary description and a "Uses:" line, files that are not classes listed in groups too, colliding class names qualified; `test/lint.rb` reads it so.
- Task 3, `class-headers`: class header comments are the class documentation, read with ruby-lsp, recorded in `docs/conventions.md` with ruby-lsp allowed as a reading tool while CRuby never builds or tests carat; the three `json.rb` classes get a header and the `ProcessRunner` header names every thread.
- Task 4, `map-checks`: the lint test refuses a file in two groups or none, a class under `carat/` with no header, a group with no boundary, a group whose "Uses:" line differs from the `require_relative` edges of its files, `Thread.new` outside `carat/drivers/`, and `Fiber.new` outside `carat/drivers/fiber_runner.rb`.

## Impact

- README.md: two lines change, the description of `docs/architecture.md` and the docs-lint line, since the agent file `.claude/agents/contributor.md` cites the architecture by heading now; no command or behavior it describes changes.
- docs/architecture.md: rewritten (task 1).
- CLAUDE.md, docs/conventions.md, docs/workflow.md: docs/conventions.md changes (the testing section, the class header rule); CLAUDE.md and docs/workflow.md unchanged.

## Out of scope

Council items A, B, D to H stay out until the user says yes. No queue line or backlog entry moves; the backlog files of `docs/architecture.md` and `docs/codebase-map.md` are cited, not moved. The rank table of `test/lint.rb` stays as it is. Editor behavior, `docs/actions.md`, and `docs/compatibility.md` do not change.

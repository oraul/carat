# Design

## Context

The sprint file `docs/sprints/sprint.20261203T120216Z.md` has four tasks in the user's order: `architecture-rules`, `map-contents`, `class-headers`, `map-checks`. All come from the user's request alone. The input is the architecture council's verdict, recorded in the sprint as decisions.

## Decisions

- Four themes, in the order of the code they touch, one applied per start: (1) the checks of the architecture document (tasks 1.1 to 1.3: `test/lint.rb`, `tools/docs_lint.sh`, `tools/rules.sh`, `tools/workflow.sh`); (2) the architecture document itself and the tests that pin its text (1.4 to 1.9); (3) the map (2.1, 2.2); (4) the headers and the map checks (3.x, 4.x).
- Test commands never repeat, so each lint row group that needs its own command is its own test program beside `test/lint_boundary.rb`, which requires `lint` and calls `LintTest` helpers: `test/lint_architecture.rb`, `test/lint_map.rb`, `test/lint_map_tree.rb`, `test/lint_headers.rb`, `test/lint_headers_tree.rb`, `test/lint_groups.rb`, `test/lint_uses.rb`, `test/lint_threads.rb`; each is added to `test/runner/run_all.rb` with a committed `.expected`. The tools tasks are groups of one new script, `tools/architecture_map_test.sh`, run by `tools/tools_test.sh` the way `tools/async_port_test.sh` is; a group is written to fail on the tree before its fix.
- The port table is found by the heading named `Ports` (the title after the `#` marks and any number), so the test needs no section number; the problem messages say "the Ports section of docs/architecture.md".
- A section reference to `docs/architecture.md` is `` `docs/architecture.md`, HEADING `` or "the HEADING section of `docs/architecture.md`", HEADING being a heading of the file as written; docs-lint refuses the word "section" followed by a number within a reference to the architecture, and checks that each cited heading exists. The architecture itself cites its own sections by heading name.
- The new headings of `docs/architecture.md`: Principles, Layers, Entities, Edit path, Syntax path, Use cases, Ports, Adapters, Drivers, Plugins, Configuration, Spinel rules, Concurrency, Decisions, and a Roadmap that lists the delivered items by name only: `openspec/config.yaml` asks every proposal to name its roadmap item and the code map's delivered changes cite it, and neither file is in the sprint's tasks, so the list stays short rather than going. The repository layout section goes, since `docs/conventions.md` (Layout) and the code map place every file.
- Each rule that `test/lint.rb` or another gate checks is tagged `lint-checked` in the document, each other rule `review`; the tag is the first word of the rule's bullet, so a reader and a test tell them apart.
- The byte budget of `docs/architecture.md` is 30000, set after the rewrite fits it with headroom; docs-lint's BUDGETS line replaces the 90000 raised for async.
- The map's "Uses:" check reads the `require_relative` edges the way the layer require check does, grouping each file by its map group; a file that is in no group or two is refused before the edges are read.

## Risks

- The rewrite deletes text three tools tests pin; each of those groups is rewritten in the red commit of the task that rewrites its section, so the old and new tests never disagree about the same tree.
- A map group's boundary may not match the require graph at first; the rewrite of the map follows the edges the checker reads, and a group that must reach outside lists it in "Uses:".
- `.claude/agents/contributor.md` names section numbers of the architecture; converting that reference edits a file under `.claude/`, which the user's sprint names and which the guard may refuse; if it does, the task stops with the question.

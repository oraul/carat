# Proposal: rewrite the README for people

## Why

The user asked on 2026-12-03 for one sprint, one task `readme-rewrite`, delivered right after the architecture-and-map sprint. README.md is 47 KB in 203 lines, with ten lines past a thousand characters and a summary paragraph of 4,865 bytes; it was written for agents, and a person opening the repository cannot find what carat is, how to start it, or what to read next. CLAUDE.md and `docs/architecture.md` already follow a hygiene (short, budgeted, checked) that the README does not.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it changes documents and their checks, no editor behavior.

- Task 1, `readme-rewrite`, in two themes: the README's details first move to the documents that own them, nothing lost (the make target table and the build steps to `docs/conventions.md`; the gates and the document budget to `docs/workflow.md`; the configuration to `docs/examples.md`; the search, substitute, global, syntax highlighting, file tree, icons, starting, cursor, leader key, completion, command line, and summary text to `docs/compatibility.md`); then README.md is rewritten for people in the order of the sprint file (what carat is, a quick start of three commands, what it does today, first steps, where everything else lives, how it is built with AI with one Mermaid flowchart, the license with the Spinel notice).
- `tools/docs_lint.sh` gives README.md a byte budget that leaves room for the diagram, refuses a README paragraph past a set length, and checks that README.md holds exactly one fenced mermaid block, naming the planner, contributor, reviewer, and merger, with no link in it.
- `tools/gates.sh`: the rows that required README.md (a default configuration change, a spec change) require the document that now holds the moved text.
- The tests that read README text follow the new text; the entries of `docs/backlog/README.md.md` the rewrite makes obsolete are closed as such and the others move with their text to the backlog file of the document that now holds it.
- Review round 1 (theme 4): the `make docs-lint` row of `docs/conventions.md` and the budget paragraph of `docs/workflow.md` name the README budget, paragraph limit, and mermaid rule; `commit-scopes` fails when a branch has task scopes and no tasks.md of its change; the remaining backlog entry of `README.md` drops its stale line number.

## Impact

- README.md: rewritten.
- docs/conventions.md, docs/workflow.md, docs/examples.md, docs/compatibility.md: receive the moved text.
- tools/docs_lint.sh, tools/gates.sh, tools/tools_test.sh, tools/readme_rewrite_test.sh (new), tools/guard_lows_test.sh, tools/architecture_map_test.sh, tools/workflow_test.sh: the checks and the tests that read README text.
- CLAUDE.md: unchanged, the hard rules and the command list it holds do not change.

## Out of scope

No queue line holds the item. Editor behavior, `docs/actions.md`, and `docs/plugins.md` do not change. The three tests that name README only as a file name (`test/use_cases_toggle_reading.rb`, `test/domain_filetype.rb`, `test/plugins_explorer.rb`) change only if the rewrite gives them a reason. The Makefile's `FILE ?= README.md` stays: the file still exists.

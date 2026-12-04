# Proposal: plan the file sweep sprint

## Why

The user asked on 2026-12-04 for one more sweep sprint on the recipe of the tools sprint, holding several backlog files chosen per file, the files with the most entries: docs/codebase-map.md, the language gateway, the general file, the Makefile, docs/architecture.md, HandleKey, CLAUDE.md, the keymap, the buffer list, and bench/run.sh, 377 entries in all. Many of them were written against workflow v1, the old CLAUDE.md, or the map and architecture the architecture sprint rewrites, so they name text and code that no longer exist, and the live ones cite stale lines. The user confirmed: per file, these files, one sprint. The deliver workflow delivers sprint files, so the plan writes the one sprint file and moves every entry into it.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261204T002453Z.md` (sweep), 10 tasks, one per backlog file in the user's order, each closing as gone the entries whose code or text no longer exists, re-pointing the live ones, and fixing the live ones test first.
- Move the 377 entries of the ten backlog files into the sprint file whole, and remove the emptied files.
- Remove `tools-bugs` from Pool item 9 of `docs/queue-backlog.md`, its last part being a Makefile.md entry; narrow `bench-scenarios`, `tools-lows-c`, `plugin-host-tidy-b`, `domain-names-tidy`, `keymap-grammar-tidy`, `map-currency`, `testing-tidy`, and `lsp-gateway-split` to their parts outside those files; record the plan in its Decisions.
- Record the delivery order and the three tracks in the Decisions of `docs/queue-feature.md`: architecture and map, README, tools, facet, git, security, sweep, features, deferred, containers; A: architecture, README, tools, security, sweep, deferred; B: facet, features; C: git, containers.
- Narrow the deferred sprint's first task (`docs/sprints/sprint.20261203T220602Z.md`) to the backlog files outside tools/ and these ten.
- Point `docs/spinel-notes.md`'s open note on build/carat.rbs at its entry's new place.
- Point the v1-records row of `tools/workflow_test.sh` at two backlog files that stay, renaming the `tools/tools_test.sh` case that runs the group.

## Out of scope

- Any delivery: the triage happens at delivery, against main then.
- carat/adapters/frame_presenter.rb (the facet sprint is changing it) and carat/drivers/process_runner.rb (the git, containers, and deferred sprints change it), left out on purpose.
- Feature Pool item 12's `bidi-controls`, whose line names no gateway part.

## Impact

- The new sprint file, `docs/queue-feature.md`, `docs/queue-backlog.md`, the deferred sprint file, `docs/spinel-notes.md`, ten backlog files removed, and one row each in `tools/workflow_test.sh` and `tools/tools_test.sh`.
- No delta specs (`skip_specs: true`).
- CLAUDE.md: unchanged, no process file changes.

# Proposal: sweep ten backlog files

## Why

The user's request of 2026-12-04 planned this sprint (docs/sprints/sprint.20261204T002453Z.md): ten backlog files, 377 entries, moved whole into the sprint file and their backlog files removed. Most describe text or code that the architecture-and-map change, the README rewrite, the v1 removal (2573b13, #343), the trim-guard-rename-workflow change (915da83, #344), and the tools-backlog change have since replaced, and the live ones cite lines that moved. Each task of the sprint closes the entries whose text is gone, re-points the live ones at today's lines in the design, and fixes the live ones test first.

## What Changes

- The codebase map (sprint task 1): the 73 entries are accounted for. The map is now a table of contents (a path and its class names per file, a Belongs, Stays out, Uses, and Rules line per group), so the 67 entries about method lists, Designs, Flow, and What lines, plugin API numbers, lane shares, and v1 tools are closed as gone or as duplicates of one search each. Five live parts are fixed: the Delivered changes list (its three unnumbered lines and where it ends), the two unwrapped comment lines of EditorState, the carat.rb comment on what bin/*.rb require, Buffer#blanks (public, used only inside), and the README's prerequisites (no `node`, which `make doctor` needs).
- The Makefile (sprint task 4): the 43 entries are accounted for. Four are gone or fixed already, 20 close as duplicates of one fix each (toolchain-clean alone is eight records), and 19 are fixed or moved, each test first: make types writes outside the scanned tree, toolchain-clean removes SPINEL_SRC and PREFIX only, .PHONY lists every documented target, BUILD_BINS reads bin/, one run mode of tools/spinel_warnings.sh and one dev_compile define replace the repeated compile recipes, spinel-rev prints a commit or fails, snapshots fails on a crash, doctor checks make, git, and curl, the help lines and comments say what the targets do, the Spinel checkout is made by tools/spinel_checkout.sh, bench-budget gates cmdline-tab and runs grep once. The three Spinel entries move to the backlog of docs/spinel-notes.md, two measured entries to docs/backlog/Makefile.md, and the OpenSpec lockfile question to docs/sprints/deferred.md.
- The architecture (sprint task 5): the 30 entries are accounted for. The rewrite of docs/architecture.md (199 lines of concepts, no class description) left 25 as gone and one as a duplicate; three live parts are fixed, each test first (floats in the Entities section, the process port's capture as the one-shot path, and how the TerminalPort row answers background), the file staying within its docs-lint budget by trimming three repeats; the Vim messages entry moves whole to docs/backlog/carat/domain/messages.rb.md, since its eighteen-file fix needs a compiled run.
- The language gateway, the general backlog, HandleKey, CLAUDE.md, the keymap, the buffer list, and the benchmark runner (sprint tasks 2 to 10, the Makefile and the architecture apart): one task each now, which accounts for the file's entries in this tasks.md and the design when its theme is applied; the live fixes become tasks of that theme then, each test first.

No editor behavior changes, so the change has no delta spec.

## Documents

- docs/codebase-map.md: the Delivered changes section and the map's new test group, in the tools tests group
- README.md: the prerequisites name `node`
- docs/spinel-notes.md: the note on make types says it is fixed
- docs/codebase-map.md: tools/spinel_checkout.sh
- docs/sprints/deferred.md: the OpenSpec pin question
- docs/backlog/docs/spinel-notes.md.md and docs/backlog/Makefile.md: the entries that stay open
- docs/architecture.md: floats, the one-shot path, the TerminalPort row
- docs/backlog/carat/domain/messages.rb.md: the Vim messages entry
- CLAUDE.md: unchanged, no hard rule and no command changes
- docs/workflow.md: unchanged

## Out of scope

carat/adapters/frame_presenter.rb and carat/drivers/process_runner.rb with their backlog files, which other sprints change now, and every backlog file outside the ten.

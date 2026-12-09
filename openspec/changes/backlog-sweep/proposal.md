# Proposal: sweep ten backlog files

## Why

The user's request of 2026-12-04 planned this sprint (docs/sprints/sprint.20261204T002453Z.md): ten backlog files, 377 entries, moved whole into the sprint file and their backlog files removed. Most describe text or code that the architecture-and-map change, the README rewrite, the v1 removal (2573b13, #343), the trim-guard-rename-workflow change (915da83, #344), and the tools-backlog change have since replaced, and the live ones cite lines that moved. Each task of the sprint closes the entries whose text is gone, re-points the live ones at today's lines in the design, and fixes the live ones test first.

## What Changes

- The codebase map (sprint task 1): the 73 entries are accounted for. The map is now a table of contents (a path and its class names per file, a Belongs, Stays out, Uses, and Rules line per group), so the 67 entries about method lists, Designs, Flow, and What lines, plugin API numbers, lane shares, and v1 tools are closed as gone or as duplicates of one search each. Five live parts are fixed: the Delivered changes list (its three unnumbered lines and where it ends), the two unwrapped comment lines of EditorState, the carat.rb comment on what bin/*.rb require, Buffer#blanks (public, used only inside), and the README's prerequisites (no `node`, which `make doctor` needs).
- The language gateway, the general backlog, the Makefile, the architecture, HandleKey, CLAUDE.md, the keymap, the buffer list, and the benchmark runner (sprint tasks 2 to 10): one task each now, which accounts for the file's entries in this tasks.md and the design when its theme is applied; the live fixes become tasks of that theme then, each test first.

No editor behavior changes, so the change has no delta spec.

## Documents

- docs/codebase-map.md: the Delivered changes section and the map's new test group, in the tools tests group
- README.md: the prerequisites name `node`
- CLAUDE.md: unchanged, no hard rule and no command changes
- docs/workflow.md: unchanged

## Out of scope

carat/adapters/frame_presenter.rb and carat/drivers/process_runner.rb with their backlog files, which other sprints change now, and every backlog file outside the ten.

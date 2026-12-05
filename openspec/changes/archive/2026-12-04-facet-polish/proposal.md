# Proposal: the Facet design polish

## Why

The user's request of 2026-12-02 put every Facet design item (Pool item 6 of `docs/queue-feature.md`) into one sprint, `docs/sprints/sprint.20261202T093540Z.md`, and the requests of 2026-12-03 added `one-accent`, `status-spinner`, and `empty-states`. `docs/design.md` decides each look; the shipped code still differs in the places section 7 lists. The user's relayed request for this delivery is "It's only a rewrite": every task here rewrites how existing surfaces are drawn, and no key, command, option, or file format changes.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it is the design polish of `docs/design.md`, task by task from the sprint file, twelve sprint tasks in seven themes, one theme a start.

- Floats and the painter (sprint tasks 1 and 2): a modal float (the palette, a plugin float attached to a prompt such as the finder) dims the window text behind it to the GUIDE tone, never under NO_COLOR; float and notice titles sit at the left corner with a dim count; the grep title takes the one `Name N/M` form; the float key's box queries move into `FloatPainter`.
- Splits and diagnostics (tasks 3 and 9): the split separators follow the border style and ascii; the cursor line's diagnostic shows after its code.
- Glyphs (task 4): one meaning per glyph.
- Plugin tokens (task 5): the palette's key cell, one lookup for a plugin's unlisted float, and the bounds of a span and a token length each with a row.
- The finder and empty views (tasks 6 and 12): one frame with its keys in the border, the dim folder and sapphire letters, the preview's mark, checked group ids; an empty view names its key.
- Key hints and the start screen (tasks 7 and 8): the hints docked above the status bar; the gem in half blocks.
- One accent and the spinner (tasks 10 and 11): one selected-row look, the sidebar header and tab head in their own groups; progress as a dim `…` and one spinner cell.

Each theme's delta specs are written by the start that applies it, so the spec text and the tests that name its scenarios land together.

## Out of scope

- Light-theme contrast (`BORDER`, `SEARCH`), queued on its own; council items A, B, D to H; the explorer's git marks, which moved to the git sprint.
- Any change to `tools/gates.sh`, `tools/scan_text.sh`, `tools/agent_guard.sh`, `tools/workflow_guard.sh`, or `.claude/`.

## Impact

- README.md: unchanged, this is a rewrite of how existing surfaces are drawn and no command, binding, option, or make target changes.
- docs/architecture.md: unchanged, no layer, port, or roadmap item changes.
- docs/design.md: sections 1, 4, 5, 7, and 8 follow each closed row.
- CLAUDE.md: unchanged, the only process file touched is the Makefile, whose bench-budget budget figure and comment gain the grep scenario, and no make target is added or removed.

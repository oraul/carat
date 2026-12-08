# Proposal: The code band, padded

## Why

The user's decision of 2026-12-07 on the code band council, delivered from docs/sprints/sprint.20261207T171431Z.md, takes candidate C, the padded band, for the Markdown reading view. The council measured today's bands: every syntax token in a highlighted block is drawn on the page ground, not the band ground (14 cells in a five-line ruby block, 135 in a long one), a band's width follows its widest row so the page has a ragged right edge, a wrapped row fills the band to the edge with no right inset, the label ends one cell from the edge, code in a list item takes the list's indent, a band has no padding above or below although a cell is twice as tall as it is wide, and at 256 colours the cursor line and the band share one index (235 in carat-dark, 255 in carat-light).

## What Changes

- Task 1, theme 1: a band layer of groups beside the cursor-line, float, and sidebar layers, so the tokens of a band keep the band ground, on and off the cursor line; the split cell's guard reads the sidebar layer only.
- Task 2, theme 2: one band width for every block, two empty cells on each side of the code, a word wrap with a hanging indent, the label ending at the measure end with a 2-cell gap, and a list item's block on the item's text column with the item's indent stripped.
- Task 3, theme 3: one fill-only band row above and one below the code, only where a band is drawn (24 bits and 256 colours), each carrying its fence line.
- Task 4, theme 4: at 256 colours the cursor line takes an index of its own, 233 in carat-dark and 230 in carat-light, apart from the band's.
- Task 5, theme 5: docs/design.md's reading view line and formula line take candidate C's text, checked by a tools test; the delta specs of this change (markdown-reading, color-themes) bring the specs to match.

## Impact

- carat/domain: `Highlight` (the band layer, `base`), `Themes` (the band layer's entries, the 256 cursor-line index), `DocsSurface` (the one band width), `MarkdownText` (band, band_line: insets, wrap, label, pad rows, the list strip), `DocsText` (copy_spans with a layer).
- carat/adapters: `LinePainter` (paint_tokens), `FramePresenter` (the split cell's guard), `SgrTable` (134 more sequences, at theme load only).
- carat/use_cases: `FormatReading` keeps deciding the band at format time; no change expected.
- docs: design.md (the reading view line, the formula line), codebase-map.md (the new tools test).
- tools: code_band_docs_test.sh, wired into tools_test.sh.
- Delta specs: markdown-reading (the rhythm, the band, the colourless drawing, a new pad-row requirement) and color-themes (the band layer, the cursor line's own 256 index).
- docs/architecture.md: unchanged, no layer, port, or rule changes.
- docs/compatibility.md: unchanged, no key, option, command, or file format changes.

## Out of scope

- A per-block wrap toggle, centring a wide block like a figure (candidate D), and candidate B without pad rows.
- The mermaid diagrams sprint and the motion sprint, which follow and take this band rule and this cursor-line index.

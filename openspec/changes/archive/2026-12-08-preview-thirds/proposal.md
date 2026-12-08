# Proposal: The preview in thirds, with an honest cut

## Why

The user's decision of 2026-12-07 on the preview council, delivered from docs/sprints/sprint.20261207T185512Z.md, takes candidate B, "thirds and an honest cut", for the finder's and grep's preview, with grep at thirds like the finder. The council measured a list that keeps half the frame however short its paths are (45 of 53 cells empty with "Makefile" typed) while the preview beside it cuts code with no sign that it is cut, a grep preview that shows the file's indentation as is (about 10 of its 53 code cells blank), finder paths that a right cut would hide the name of, and floats that reserve the depth step's cells at 16 colours and under NO_COLOR, where no step is drawn.

## What Changes

- Theme 1, sprint task 1: a preview line that runs past the last text cell ends in a dim `…` right after the last kept character, on r-2 at the latest, trailing spaces trimmed; a window keeps the clean cut.
- Theme 2, sprint task 2: a grep preview hides the indent its shown rows share, keeping its bar column and space (j+2, j+3).
- Theme 3, sprint tasks 3 and 4, one delivery so a narrow list never ships with a right cut: the finder and grep list takes a third of the frame (wL = (R - 8)/3, never narrower than its border hints), grep's path column gives way before its code column gets fewer than 16 cells, and finder paths are cut from the left with a dim `…`, at a "/" when the tail fits.
- Theme 4, sprint task 5: where the depth step is not drawn (16 colours, NO_COLOR), the float takes its cells back, the host answering the step's cells in `FloatFrame#step`.
- docs/design.md takes the page's rule text with each task; the delta specs bring file-finder (and command-palette for task 5) in line.

## Impact

- carat/adapters: `FloatPainter` (the cut mark, the dedent's painted spans), `LinePainter` if the shifted paint needs it.
- carat/plugins/finder: `plugin.rb` (the split, the left cut, the step), `grep.rb` (the dedent, the path column's give).
- carat: `plugin_api.rb` and `use_cases/plugins` for the host calls a theme adds (documented in docs/plugins.md with the API's next minor version).
- carat/use_cases/discovery/follow_palette.rb: the palette's step cells.
- docs: design.md, plugins.md, codebase-map.md.
- Delta specs: file-finder, command-palette.
- docs/architecture.md: unchanged, no layer, port, or rule changes.
- docs/compatibility.md: unchanged, no key, option, command, or file format changes.

## Out of scope

- Candidate D's stacked preview under 100 columns (deferred), candidate A (the list capped at 48 path cells), candidate C (the list sized to the paths), and D's half split for grep.

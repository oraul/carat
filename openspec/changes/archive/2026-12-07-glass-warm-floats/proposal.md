# Proposal: Glass warm look two, the float inset and the placement of every float

## Why

The user's decisions of 2026-12-05 on the Glass warm council and the design refinement council plan Glass warm round 2 as five sprints on track B; this is the third, delivered from docs/sprints/sprint.20261205T113102Z.md after look one merged. The refinement council measured the floats at 80x24, 120x36, and 160x48 and found cells on the wrong column: a finder preview two cells left of the grep preview, palette rows two cells left of their query, an empty sentence off the list column, a hover whose code sits two cells right of its prose, modal floats glued under the tab bar with no centring, a hover that covers the status bar, a completion with no frame whose docs pane touches it, notices in three ragged boxes, and key hints in one 11-row column. Look one wrote the grid into docs/design.md (section 9); this sprint moves the floats onto it, painter constants and placement rules only, with no hex.

## What Changes

- Task 1, theme 1: the list inset. The finder's file preview text starts at j+4 with the bar column empty, the palette's rows stand on pad, bar, space, text so the query and the rows share col 17 at 120, and the empty sentence of the finder, grep, and palette starts on the list column.
- Task 1, theme 2: a hover's fenced code starts on the prose column, marked by its fill and not by an indent.
- Task 2 (themes 3 and 4): every modal float has its top border on row 2, the finder and grep run to rows - 4 at width min(cols - 2, 140), the palette and pick lists are min(cols - 2, 94) wide, all centred by floor; the finder keeps its frame with no matches; behind a modal float no cursor line and no bold number draw, and every backdrop cell draws in GUIDE on BG.
- Task 3 (theme 5): a depth step of one column and one row in the SHADOW group under modal floats only; design.md's "no shadows" is reworded to that rule.
- Task 4 (theme 6): cursor popups anchor on the cursor column, flip above when they do not fit above the status bar, keep off the right edge, and blame values start in one column.
- Task 5 (theme 7): the completion menu is framed with the shared inset, its docs pane joined on the right when 24 cells fit or not drawn, its detail column dim.
- Task 6 (theme 8): the notices stack in one frame of one width, titles on FLOAT, a level glyph, and a long notice wraps to three rows and ends in a dim ellipsis.
- Task 7 (theme 9): key hints in four columns (three under 100 columns) of short labels, two cells between the hints of every border, group labels in regular weight.

## Impact

- carat/adapters: `FloatPainter`, `FramePresenter`, `LinePainter`, `FloatBoxes`.
- carat/domain: `FloatWindow`, `Themes`, `Notices`, `DocsSurface`, `MarkdownText`.
- carat/use_cases: `FollowPalette`, `ShowHover`, `OpenDefinitionFloat`, `ShowKeyHints`, completion, `FormatDocs`.
- carat/plugins: finder, git.
- docs: design.md (the shadow rule), compatibility.md, codebase-map.md.
- Delta specs: each theme adds the delta specs of the requirements it changes in its first commit, beside the code it reads (file-finder, command-palette now).
- docs/compatibility.md: updated in the theme that changes the row it holds.
- docs/architecture.md: unchanged, no layer, port, or rule of the architecture changes; the floats keep their layers and the plugin API keeps its version.

## Out of scope

- Painter hex values (the palette sprint); the gutter, status bar, and chrome (look one); the side panels and lists (look three); motion.
- The code bugs deferred in docs/sprints/deferred.md.

# Proposal: the reading view's navigation

## Why

The user's requests of 2026-12-04 plan three sprints on track D; this is the second, delivered from docs/sprints/sprint.20261204T152749Z.md, after reading-look merged: the reading view's navigation. The reading council the user read and decided on 2026-12-04 found that every toggle loses your place, the view never reflows on resize, and there is no way to find a section or follow a link. The user's decisions of 2026-12-05 add the refinement council's reading fixes to the head of the sprint: tables that fit the measure and breathe by rows, headings that read as headings, callouts that read in full strength, one code band, one right edge, one rhythm of blank rows, aligned ordered lists, and a row ruler on a table's cursor row.

## What Changes

- Task 7 (theme 1): reading-view tables are adaptive-ruler: identifiers kept whole in fixed columns, flexible columns wrapping at least 20 cells, a table fitting the measure or the figure width or drawn as records at the measure, one blank row between rows that wrap or after every fifth row of a long body, one blank row before and after a table, the header in a new group `@markup.table.head`.
- Task 8 (theme 2): bold headings H1 to H3, callouts in full strength, one code band width, one right edge, one rhythm of blank rows, and aligned ordered lists.
- Tasks 1 and 9 (theme 3): a row-to-source map that keeps the place both ways, `ToggleReading#call` taking only the state, and the row ruler.
- Task 2 (theme 4): the `keymap.reading` scope, an edit guard in the editing path, `q`, and `i`, `a`, `o` to the source.
- Task 3 (theme 5): the view rebuilt on `:w` and on a debounced resize through the async port, in slices for a large file, anchored on the cursor's line.
- Task 4 (theme 6): `]]`, `[[`, `gO`, the heading landing on the window's third row, and the winbar's section.
- Task 5 (theme 7): links stepped, followed, and come back from, the target in the status bar, footnote jumps.
- Task 6 (theme 8): `/`, `?`, `n`, and `N` over the drawn text.

## Impact

- carat/domain: `MarkdownText`, `DocsText`, `DocsSurface`, `Highlight`, `Themes`, `Keymap`, `Config`.
- carat/use_cases: `ToggleReading`, `DocsHandler`, the search and the definition use cases, a rebuild task.
- carat/adapters: `LinePainter`, `FramePresenter`, `Winbar`, `StatusBar`, `EditorAssembly`.
- openspec/specs: `markdown-reading`, `color-themes`, and `breadcrumbs` (the reading winbar's title and cut), and the specs of the later themes as they are applied.
- docs/design.md, docs/codebase-map.md, docs/actions.md, config/default.caratrc, and the backlog entry task 1 closes.
- README.md: unchanged, the reading view's keys and look are not described there.
- docs/compatibility.md: unchanged, theme 1 adds no Neovim command and changes none, and the keys of the later themes are recorded as those themes are applied
- docs/architecture.md: the configuration's scopes name `keymap.reading` beside `keymap.pick`; the change adds no layer, port, or use case kind, and the rebuild uses the existing async port.
- Every task is accepted beside its named test with `lh` 26.0, `j` 27.0, and `insert` 26.0 held (make bench-budget).
- The change delivers no roadmap item of docs/architecture.md; it extends the markdown reading view that the reading-look change delivered.

## Out of scope

The palette values of Glass warm round 2 (the code band's ground, the dark text colour, the quiet pill, the keyword colour), the diagram flip `za` and the Mermaid drawing (sprint 3), eased scrolling (the user ruled it out), and the floats' frameless tables (R8), which reuse theme 1's fit from the palette sprint.

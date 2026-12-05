# Proposal: the reading view's look

## Why

The user's requests of 2026-12-04 plan three sprints on track D; this is the first, delivered from docs/sprints/sprint.20261204T152748Z.md: the reading view's look. The reading council the user read and decided on 2026-12-04 found that the view looks like an editor buffer, not a page: text touches column 0, every heading is bold sapphire, code spans are green (which means added), boxes surround tables, code, and quotes, the chrome speaks editor (the file name twice, `[reading]`, the encoding, line and column), and Mermaid shows as dim raw source with no label. The user answered "Yes to all five recommendations" and, on the sprint, decided that the colour values stay those of the current palette (Glass warm round 2 retunes them later) and that the formatting stays synchronous within READING_RAW_LIMIT.

## What Changes

- Task 1: `FormatDocs#call` and `MarkdownText.wrap` take one surface value (`DocsSurface`, reading or float, carrying the measure, the margin, and the figure width) in place of the bare `framed` bool; the documentation floats (hover, completion docs) draw as today, a table included, now proven by rows and said in the specs; toggling a file of READING_RAW_LIMIT bytes submits no task.
- Task 4: a centred 72-column measure with a left margin of whole cells, figures to the window width minus 4.
- Tasks 2 and 3: docs/design.md records the reading glyphs, the link underline, and strong bold; new highlight ids and tones for the reading view on the current palette's roles.
- Tasks 5 to 8: headings by tone and space with no marks; inline marks (a code span on the raise, links underlined, strong bold, markers kept inside code, strike); lists with faint bullets, nesting, hanging numbers, and task lists; quotes and callouts in dim with no bar.
- Task 9: frameless tables with a records fallback, and the four backlog entries it fixes.
- Tasks 10, 11, 13: the code band, short fence names, `↪` rows, and the indent without colour; the rule, images, footnotes, and the front matter row; a mermaid fence as a band labelled `diagram · not drawn`.
- Task 12: the reading winbar (the file name, a faint separator, the section) and a blank row after it, and the reading status bar (the pill, `reading`, the position).
- The queue item `markdown-reading-e` leaves Pool item 7 of docs/queue-feature.md, and the backlog entries a task fixes leave their backlog files, whole, into it.

## Impact

- carat/domain: `DocsSurface` (new), `MarkdownText`, `DocsText`, `Highlight`, `Themes`, `Buffer`.
- carat/use_cases/docs: `FormatDocs`, `ToggleReading`, `ShowHover`; carat/use_cases/completion: `ShowCompletionDocs`; carat/use_cases: `ArrangeView`; carat/adapters: `Winbar`, `StatusBar`, `FramePresenter`.
- openspec/specs: `markdown-reading`, `hover-docs`, `color-themes`, `breadcrumbs`, and `status-bar`.
- docs/design.md, docs/codebase-map.md, docs/queue-feature.md, and the backlog files named by the sprint.
- docs/architecture.md: unchanged, the reading look adds no layer, use case, or port: a domain value (`DocsSurface`), a parse state (`ReadingState`), and a list class (`SyntaxLines`) beside the formatter
- Every task is accepted beside its named test with `lh` 26.0, `j` 27.0, and `insert` 26.0 held (make bench-budget).

## Out of scope

The palette values of Glass warm round 2 (the warm hex values, the keyword colour muted one step), navigation and re-wrap on resize (sprint 2), and the drawing of diagrams (sprint 3). The documentation floats stay as they are.

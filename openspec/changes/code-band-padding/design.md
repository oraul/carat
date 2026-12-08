# Design

## Context

The sprint file copies in every column, formula, and test row. The symbols: W the window's columns, m = max(2, floor((W - 72) / 2)) the margin, M = min(72, W - 4) the measure, e = m + M - 1 the measure end, L = max(2, m - 2) and R = min(W - 3, m + M + 1) the band's first and last cell. At 80, 120, and 160 columns: m 4, 24, 44; e 75, 95, 115; L 2, 22, 42; R 77, 97, 117.

## Decisions

- Five themes in the sprint's order, one per task, each with its own test files so that the tdd check never sees a command two tasks share.
- Theme 1 splits in three: the layer in Highlight and Themes (test/domain_theme.rb), the tokens drawn on it (test/domain_reading_band_ground.rb), the split cell's guard (test/adapters_frame_presenter.rb). The band layer is BAND_LAYER = COUNT * 4 and LIMIT = COUNT * 5; each entry keeps the group's foreground and attributes over BAND unless the group has a ground of its own, with the group's own 16-colour entry. `Highlight.base` strips it first. `MarkdownText.band_line` copies a block's token spans with the band layer added, so a token keeps BAND where `Frame#lift` adds the cursor-line layer (it lifts only ids below COUNT, so a band id is never lifted). `paint_tokens` adds its layer only to an id below BAND_LAYER. `paint_split_cell` reads `>= SIDEBAR_LAYER && < BAND_LAYER`, a method the test can call.
- Theme 2: `DocsSurface.band_end` ignores the widest row, so every band is L..R; the code's room is e - m + 1 cells; a row breaks after a space or one of `,` `(` `.` within the last 16 cells of the room, else hard at the room's end; a continuation starts at m + min(indent, 24, room / 2) after the faint mark in the band's first cell; the label needs a 2-cell gap. The list strip keeps the fence line's own indent on the parse state when the fence opens and strips up to it from every code row. All of it runs at format time.
- Theme 3: the pad rows are fill-only band rows from the opening and closing fence lines, counted against row_limit, only where `DocsSurface.band` is set, which `FormatReading` decides at format time from the colour depth and NO_COLOR.
- Theme 4: the cursor line's 256 index is the nearest xterm index by OKLab distance that is neither BG's nor BAND's and keeps the cursor-line contrast; the sprint computed 233 (carat-dark) and 230 (carat-light) and the delivery recomputes over every group.
- Theme 5: the delta specs name the scenarios the tests name, which the gates check.
- The delta specs are written with the proposal because `openspec validate` refuses a change without one. The band requirement is removed and added again as "The reading view draws fenced code as a padded band", since a modified requirement must keep every scenario it has, and "A wide code row widens the band" no longer holds. They name these scenarios, which the tests name in comments:
  - markdown-reading: "A band and a table are parted from the text around them", "A code band at 80 columns", "A code band at 60, 100, and 160 columns", "A wide code row wraps inside the band", "A code line wider than the band", "A wrapped row hangs under its code", "A row with no break wraps at the measure end", "A label names an unhighlighted block", "A highlighted block has no label", "The label gives way to a long first line", "A code band under ascii", "The band's ground and its cursor row", "A band's tokens keep the band ground", "A code block in a list item stands on the item's column", "A band has a fill row above and below its code", "No pad row without colour", "A pad row is a row of the band", "A toggle lands on a pad row and back on its fence line", "Search skips the pad rows", "Code without colour";
  - color-themes: "A band layer keeps a token on the band ground", "The cursor line has an index of its own at 256 colours".

## Risks

- The Where lines were taken at main 1298ce2a and moved by a few lines; the delivery triages them against main as it stands.
- Pad rows move the rows after a band down by 2 per band: many fixtures that hold a fence change in the fix commit of the task that adds them.
- Allocation budgets: nothing per key; the geometry, wrap, pad rows, and strip run at format time. `make bench-budget` stays at main's.
- The 256-colour cursor line in carat-light is barely visible on the page (230 on 231); the user accepted it on 2026-12-07.

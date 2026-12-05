## ADDED Requirements

### Requirement: The bar of a reading view is the pill, reading, and the position
When the current window shows a reading view, the bar SHALL show the mode pill, then `reading` in `StatusLineDim` with one more cell before it than a segment's own padding (as an independent group), and at the right end the percent (`All`, `Top`, `Bot`, or `N%`) in `StatusLineDim` with one cell of padding after it, and no file, file type, encoding, or `row:col`. The git branch, the diagnostics counts, the plugins' segments, the progress, and the `lsp` slot SHALL keep their places, and the bar SHALL never be cut at the right edge at 80 columns.

#### Scenario: A reading view at 80 columns
- **WHEN** a reading view that fits its window is shown in an 80-column frame in normal mode
- **THEN** the bar reads " NORMAL   reading" at the left and "All " at the right end, with no file name, `utf-8`, or `1:1`

#### Scenario: A scrolled reading view
- **WHEN** the reading view is longer than its window and scrolled to the middle
- **THEN** the right end reads the percent of the rows above, as `42% `

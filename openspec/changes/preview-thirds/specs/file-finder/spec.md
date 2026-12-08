## ADDED Requirements

### Requirement: A preview line that runs past the last text cell ends in a dim ellipsis
A float row whose text, past the window's left, is wider than the float's text area SHALL keep its characters on every text cell but the last, trim the spaces it kept at its end (never back past the first text cell), and put one `…` (U+2026) right after the last kept character, so the mark stands on the last text cell at the latest; a wide character that would take the last two cells SHALL be dropped and the mark follow the last character kept; a line exactly as wide as the text area SHALL end on its last cell with no mark; the cell after the text area SHALL stay padding. The mark SHALL be in the dim group on the float layer, painted after the row's tokens, the plain glyph under `NO_COLOR`, and under `option.icons ascii` the three cells `...` ending on the last text cell at the latest. The finder's and the grep's preview rows SHALL be drawn so; a window, the editor or a diff window, SHALL keep the clean cut with no mark.

#### Scenario: A preview line past the last text cell ends in a dim ellipsis
- **WHEN** the finder previews a file whose line is one cell wider than the preview's text area
- **THEN** the line's characters end on the cell before the last text cell, the last text cell holds `…` in the dim group on the float layer, and the cell after it is blank

#### Scenario: A line exactly as wide as the preview has no mark
- **WHEN** the finder previews a file whose line is as wide as the preview's text area
- **THEN** the line ends on the last text cell and no `…` is on the row

#### Scenario: A cut trims the spaces before the mark
- **WHEN** the finder previews a line whose kept cells end in spaces
- **THEN** the `…` stands right after the last character that is not a space

#### Scenario: A wide character at the cut is dropped
- **WHEN** the finder previews a line whose wide character would take the last two text cells
- **THEN** the character is nowhere on the row and the `…` follows the last character kept

#### Scenario: The grep preview marks a cut hit row
- **WHEN** the grep picker's highlighted line is wider than its preview's text area
- **THEN** the hit row's bar stands on the joint plus 2 and its text ends in the `…` on the last text cell at the latest

#### Scenario: The mark under NO_COLOR and under ascii
- **WHEN** a preview line is cut under `NO_COLOR` and under `option.icons ascii`
- **THEN** the mark is the plain `…` in the first and `...` ending on the last text cell at the latest in the second

#### Scenario: A window keeps the clean cut
- **WHEN** a file's line wider than the editor window is shown with wrapping off
- **THEN** it runs to the window's last text column and no `…` is on its row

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

## MODIFIED Requirements

### Requirement: A wide screen previews the grep row's file around its line
When the screen is at least 100 columns wide the grep picker SHALL show a second bordered float beside its list, titled with the highlighted row's path, showing as many lines of that file as the float is high with the row's line in the middle, from the text the picker read when it opened and never from a new file read. The row's line SHALL start with the list's highlight mark `▎ ` and every other line with two spaces, each line less the indent its shown rows share: the smallest count of leading spaces over the shown lines that are not blank, hidden after the mark or the two spaces, so the bar stands on the joint plus 2, its space on the joint plus 3, and the least indented line starts on the joint plus 4, every other line keeping its indent past it; an empty line SHALL stay empty and not count, and the shared indent SHALL be taken again when the highlight moves to another line. Opening the row SHALL still go to its real line and column. A narrower screen SHALL show no preview.

#### Scenario: A wide screen previews the matched line
- **WHEN** the screen is 120 columns wide on 24 rows and the highlighted row is line 20 of a file of 40 lines
- **THEN** a float titled with the file's path shows lines 11 to 28 with line 20 marked

#### Scenario: A narrow screen shows no grep preview
- **WHEN** the screen is 99 columns wide and the user types a query that matches a line
- **THEN** only the list float shows

#### Scenario: The preview is built from the stored text
- **WHEN** a matched file changes on the disk after the picker opened and the highlight moves to its row
- **THEN** the preview shows the text the picker read when it opened

#### Scenario: A grep preview hides the indent its rows share
- **WHEN** the grep picker previews a window of lines each indented eight spaces or more, one of them empty
- **THEN** the hit's bar stands on the joint plus 2, its space on the joint plus 3, the least indented line's text starts on the joint plus 4, and the empty line stays empty

#### Scenario: A relative indent stays
- **WHEN** one line of that window is indented two spaces more than the others
- **THEN** its text starts on the joint plus 6, and a line cut at the last text cell is cut after the shift

#### Scenario: A preview with an unindented row shifts nothing
- **WHEN** a line of the window has no indent
- **THEN** every line shows as it is, the hit's text on the joint plus 12 when it is indented eight spaces

#### Scenario: The dedent follows the highlight
- **WHEN** the highlight moves to a hit whose window shares a different indent
- **THEN** the preview hides that indent, and the first hit's window hides its own again when the highlight returns

#### Scenario: Enter opens the hit at its real line and column
- **WHEN** the user presses Enter on a hit of an indented line
- **THEN** the file opens at that line and at the column of the first match, the hidden indent counted

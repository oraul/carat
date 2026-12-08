## MODIFIED Requirements

### Requirement: The reading view keeps one rhythm of blank rows
In the reading view the blank rows between blocks SHALL follow one rule: two before a later level-one and a level-two heading, one before a level-three heading and before every other block (a paragraph, a list, a quote, a callout, a rule, a table, a code band), none after a level-three heading, one after the title and after every other heading but level three, and one after every table, code band, and rule. Lines of one block, such as the items of a list, SHALL stay adjacent, and a blank run SHALL read as at most two rows. A code band SHALL have no blank row inside it: its one fill row above and below its code are rows of the band, and the blank rows of this rule stand outside them.

#### Scenario: Blank rows around a heading
- **WHEN** the reading view of a Markdown file holding a paragraph, a level-two heading, a paragraph, a level-three heading, and a paragraph shows
- **THEN** two blank rows precede the level-two heading and one follows it, one blank row precedes the level-three heading and none follows it

#### Scenario: A block that follows another has one blank row before it
- **WHEN** the reading view of a Markdown file holding a paragraph, a list, a callout, a paragraph, a quote, and a paragraph, each directly after the one before with no blank line between, shows
- **THEN** one blank row stands between each two of them, and none between the items of the list

#### Scenario: A band and a table are parted from the text around them
- **WHEN** a paragraph, a fenced block, and a paragraph follow one another with no blank line between them
- **THEN** one blank page row stands before the band's top fill row and one after its bottom fill row, and none inside it

#### Scenario: Nothing follows a level three heading
- **WHEN** the reading view of a Markdown file holding a level-three heading, a blank line, and a paragraph shows
- **THEN** the paragraph's row follows the heading's with no blank row between

#### Scenario: A blank run reads as two rows at most
- **WHEN** a paragraph, a band, and a level-two heading follow one another with blank lines between them
- **THEN** one blank page row stands between the paragraph and the band and two between the band and the heading

### Requirement: The reading view keeps code indented without colour
When the terminal shows 16 colours or fewer, or `NO_COLOR` is set, the reading view SHALL not draw the code band or its fill rows: the code SHALL keep an indent of 2 cells past the prose column, with no label and no wrapped-row mark, and the documentation floats SHALL keep their 2-cell indent as they are.

#### Scenario: Code without colour
- **WHEN** the reading view of a Markdown file holding a fenced block shows at 16 colours, and again under `NO_COLOR`
- **THEN** the code rows start 2 cells past the prose column, no row holds a label, a raise span, a fill row, or a wrapped-row mark, and at 256 colours the same block is a band

## ADDED Requirements

### Requirement: The reading view draws fenced code as a padded band
In the reading view a fenced code block SHALL be drawn as a band of `@markup.raise`, the text color on the palette's band ground (`BAND`, its own role, a little off the page's ground), of one width for every block whatever its widest row: from column L = max(2, margin - 2) to column R = min(W - 3, margin + measure + 1) of a window W columns wide (columns 2 to 77 in an 80-column window), with the code from column L + 2 to column R - 2, so that two empty cells stand on each side of the code (the code from the margin to the measure's end, columns 4 to 75 at 80 columns), with no frame, the blank lines of the block kept inside it. A code line wider than the code's room SHALL wrap after a space or one of `,`, `(`, and `.` within the last 16 cells of the room, else on a character boundary at the room's end, and each continuation row SHALL start with `↪` (`>` under ascii) in `@markup.raise.label` in the band's first cell, a space, and the continuation at the margin plus min(the line's indent past the block's, 24, half the room), so that the indent of a line is kept under its comment. A block that is not highlighted SHALL show its fence name, or `code` for a fence that names none, in `@markup.raise.label` ending at the last cell of the code's room, on its first row only, only when that row is not wrapped and leaves at least 2 cells between its last code cell and the label, and a highlighted block SHALL show no label. A code block in a list item SHALL have its band from the item's text column less 2 to column R and its code at the item's text column, the item's indent stripped from every code row up to the fence line's own indent. The tokens of a highlighted block SHALL keep their syntax groups, drawn on the band ground, with or without the cursor line. `@markup.raise.label` SHALL be faint on the band ground, and a cell of the band in `@markup.raise`, a token, or the label SHALL keep the band ground on the cursor line, with no cursor-line tint, so that the block cursor alone marks the cursor's row there.

#### Scenario: A code band at 80 columns
- **WHEN** the reading view of a Markdown file holding a paragraph and a block fenced as `text` with the lines `x = 1`, an empty line, and `yy = 22` shows in an 80-column window
- **THEN** each row of the block spans columns 2 to 77 in `@markup.raise`, its code starts at column 4 as the paragraph does, columns 2, 3, 76, and 77 hold no glyph, the empty line is a row of the band, and no frame or border shows

#### Scenario: A code band at 60, 100, and 160 columns
- **WHEN** the same file shows in a window of 60, 100, or 160 columns
- **THEN** each row of the block spans columns 2 to 57, 12 to 87, or 42 to 117, and its code starts at the prose column, 4, 14, or 44, and ends at 55, 85, or 115 at the latest

#### Scenario: A wide code row wraps inside the band
- **WHEN** a code line of 90 cells with no break character shows in a window of 100 columns, and another in a window of 160 columns
- **THEN** the band spans columns 12 to 87 in the first and 42 to 117 in the second, the line wraps at the measure's end, column 85 and column 115, and its continuation starts with `↪` in the band's first cell

#### Scenario: A code line wider than the band
- **WHEN** a code line of 80 characters shows in the reading view of a 60-column window
- **THEN** it wraps at the measure's end on a character boundary and the continuation row starts with `↪` in `@markup.raise.label` in the band's first cell, a space, and the rest of the line at the code's first cell

#### Scenario: A wrapped row hangs under its code
- **WHEN** a ruby block holds a row indented 6 cells past the fence's whose comment runs past the measure, and a row of the edge document's first block of 141 cells, in windows of 80, 120, and 160 columns
- **THEN** each breaks after the last space within the room's last 16 cells, and its continuation holds the rest from the margin plus 6 for the first and from the margin for the second, `↪` in the band's first cell, no row holding a code cell past the measure

#### Scenario: A row with no break wraps at the measure end
- **WHEN** a code row of 90 `x` shows in windows of 80, 120, and 160 columns
- **THEN** the first row holds `x` from the margin to the measure's end and the second `↪` in the band's first cell and 18 `x` from the margin

#### Scenario: A label names an unhighlighted block
- **WHEN** a block fenced as `text` and a block fenced with no name show and neither is highlighted
- **THEN** the first row of the first band has `text` and of the second `code`, each in `@markup.raise.label`, ending at the measure's end with at least 2 cells between the code and the label

#### Scenario: A highlighted block has no label
- **WHEN** a block whose fence names a language an enabled plugin tokenizes shows
- **THEN** its rows hold no label and its tokens keep their syntax groups over the band

#### Scenario: The label gives way to a long first line
- **WHEN** the first code line of an unhighlighted block leaves fewer than 2 cells for its label, or wraps
- **THEN** the label is left out

#### Scenario: A code band under ascii
- **WHEN** `option.icons ascii` is set and a fenced block with a wrapped line shows
- **THEN** the continuation row starts with `>` and no row holds a character above code point 127

#### Scenario: The band's ground and its cursor row
- **WHEN** the reading view shows a band in `carat-dark` at 24 bits and the cursor stands on one of its rows
- **THEN** the band's cells are the text color on #2a2622, the label is faint on #2a2622, and those cells on the cursor's row carry the same ground, with no cursor-line tint

#### Scenario: A band's tokens keep the band ground
- **WHEN** the reading view shows a highlighted ruby block in `carat-dark` and `carat-light` at 24 bits and at 256 colours, with `option.cursorline` on and off and the cursor on one of its rows
- **THEN** every cell of every row of the band, the cells of `def`, `end`, and the method names included, is on the band ground (#2a2622 and #f2ede5, 235 and 255) with its syntax foreground and attributes

#### Scenario: A code block in a list item stands on the item's column
- **WHEN** a block fenced as `sh` stands in a bullet item in windows of 80, 120, and 160 columns
- **THEN** its band spans the item's text column less 2 to column R (5 to 77, 25 to 97, 45 to 117), its code stands at the item's text column (7, 27, 47) with no indent of the list in it, and its label `sh` ends at the measure's end

### Requirement: The reading view has a fill row above and below a band
In the reading view of a terminal that shows more than 16 colours with `NO_COLOR` unset, a code band SHALL have one fill row above its first code row and one below its last, in `@markup.raise` over the same columns as the band's rows, every cell a space, with no label and no mark. The top fill row SHALL carry the opening fence's source line and the bottom one the closing fence's. The blank page row before and after the band SHALL stay. A fill row SHALL be a row for `j` and `k`, the cells of it keep the band ground on the cursor line, with the block cursor alone marking it, and no search match SHALL start in it.

#### Scenario: A band has a fill row above and below its code
- **WHEN** the reading view of the edge-case document, a file of seven fenced blocks, shows at 80, 120, and 160 columns at 24 bits and at 256 colours
- **THEN** each band has one fill row of `@markup.raise` on the band ground above and one below its code rows, with no label and no mark, and the blank page rows around the bands are as before

#### Scenario: No pad row without colour
- **WHEN** the same file shows at 16 colours, and again under `NO_COLOR`
- **THEN** no fill row is drawn and the rows are the plain drawing's

#### Scenario: A pad row is a row of the band
- **WHEN** the cursor steps with `j` through a band with `option.cursorline` set
- **THEN** it stands on the top fill row, each code row, and the bottom fill row in turn, every cell of each keeping the band ground with no cursor-line tint

#### Scenario: A toggle lands on a pad row and back on its fence line
- **WHEN** `<leader>dr` is typed with the cursor on a block's opening fence line, and again with the cursor on its top fill row
- **THEN** the view opens with the cursor on the top fill row, and the source shows with the cursor on the opening fence line

#### Scenario: Search skips the pad rows
- **WHEN** `/` finds a word and `n` is typed in a view whose bands have fill rows
- **THEN** no match is found or tinted in a fill row, and the position the status bar shows counts the rows as drawn

## REMOVED Requirements

### Requirement: The reading view draws fenced code as a band
**Reason**: the band is of one width for every block, padded by two cells on each side and by a fill row above and below, and wraps with a hanging indent, by the user's decision of 2026-12-07 on the code band council.
**Migration**: the requirement "The reading view draws fenced code as a padded band" holds its scenarios, rewritten.

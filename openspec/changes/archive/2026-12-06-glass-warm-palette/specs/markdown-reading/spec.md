## MODIFIED Requirements

### Requirement: The reading view draws fenced code as a band
In the reading view a fenced code block SHALL be drawn as a band of `@markup.raise`, the text color on the palette's band ground (`BAND`, its own role, a little off the page's ground), hung 2 cells into the margin, so that it spans the measure and 2 cells at each side (columns 2 to 77 in an 80-column window) and the code stands at the prose column, with no frame and no padding row, the blank lines of the block kept inside it. A code line wider than the measure SHALL wrap on a character boundary and each continuation row SHALL start with `↪` (`>` under ascii) in `@markup.raise.label`. A block that is not highlighted SHALL show its fence name, or `code` for a fence that names none, in `@markup.raise.label` at the band's top right when its first row leaves room for it, and a highlighted block SHALL show no label. The tokens of a highlighted block SHALL keep their syntax groups. `@markup.raise.label` SHALL be faint on the band ground, and a cell of the band in `@markup.raise` or its label SHALL keep the band ground on the cursor line, with no cursor-line tint, so that the block cursor alone marks the cursor's row there.

#### Scenario: A code band at 80 columns
- **WHEN** the reading view of a Markdown file holding a paragraph and a block fenced as `text` with the lines `x = 1`, an empty line, and `yy = 22` shows in an 80-column window
- **THEN** each row of the block spans columns 2 to 77 in `@markup.raise`, its code starts at column 4 as the paragraph does, the empty line is a row of the band, and no frame, padding row, or border shows

#### Scenario: A code line wider than the band
- **WHEN** a code line of 80 characters shows in the reading view of a 60-column window
- **THEN** it wraps at the measure on a character boundary and the continuation row starts with `↪` in `@markup.raise.label`, the code under the first row's code

#### Scenario: A label names an unhighlighted block
- **WHEN** a block fenced as `text` and a block fenced with no name show and neither is highlighted
- **THEN** the first row of the first band ends with `text` and of the second with `code`, each in `@markup.raise.label`, one cell before the band's right edge

#### Scenario: A highlighted block has no label
- **WHEN** a block whose fence names a language an enabled plugin tokenizes shows
- **THEN** its rows hold no label and its tokens keep their syntax groups over the band

#### Scenario: The label gives way to a long first line
- **WHEN** the first code line of an unhighlighted block leaves no room for its label
- **THEN** the label is left out and the line is drawn whole

#### Scenario: A code band under ascii
- **WHEN** `option.icons ascii` is set and a fenced block with a wrapped line shows
- **THEN** the continuation row starts with `>` and no row holds a character above code point 127

#### Scenario: The band's ground and its cursor row
- **WHEN** the reading view shows a band in `carat-dark` at 24 bits and the cursor stands on one of its rows
- **THEN** the band's cells are the text color on #2a2622, the label is faint on #2a2622, and those cells on the cursor's row carry the same ground, with no cursor-line tint

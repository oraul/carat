## MODIFIED Requirements

### Requirement: The documentation float shows markdown as rows
The float SHALL show the markdown laid out as rows: heading markers, emphasis, code span backticks, and link markup taken out, list markers as bullets, block quotes as bars, and fenced code on the prose column, flush with the prose and marked by its fill and not by an indent. Each row SHALL be at most 80 columns and within the screen, longer lines wrapped at a space and never broken inside their own indent, bullet, or bars. The float SHALL be at most 20 rows high, bordered, its first text column the cursor column, its right border at most at the column before the last, below the cursor, or above it when its box, borders included, is higher than the code rows under the cursor row (it flips when its height is more than rows - 3 less the cursor row) and above has more room, so it never covers the status bar or the command line.

#### Scenario: Markup laid out
- **WHEN** the answer is a heading, a paragraph with `**strong**` and `` `code` ``, a list, and a fenced block
- **THEN** the float shows the heading's text, the paragraph without markers, bullet rows, and the code on the prose column, its fill marking it

#### Scenario: Documentation markers under ascii
- **WHEN** `option.icons ascii` is set and documentation with a list, a quote, and a thematic break is laid out
- **THEN** the rows read `* ` for each bullet, `| ` for each quote level, and a rule of `-`, with no character above code point 127

#### Scenario: A hover's code block stands on the prose column
- **WHEN** a hover answer holds a paragraph and a fenced block, at 80, 120, or 160 columns
- **THEN** the first character of the code is on the column of the first character of the prose, and the code's cells are drawn in the raw block group

#### Scenario: A hover's first text column is the cursor column
- **WHEN** a hover shows at 80, 120, or 160 columns
- **THEN** its box starts two cells left of the cursor column, and a box that would reach the last column ends at the column before it

#### Scenario: A hover flips above rather than cover the status bar
- **WHEN** a 10-row hover box is asked with the cursor on row 24 of 36, and again with the cursor on row 23
- **THEN** with the cursor on row 24 the box is on rows 14 to 23, its bottom border right above the cursor row, and with the cursor on row 23 it is on rows 24 to 33

#### Scenario: A wrapped bullet keeps its bullet with its text
- **WHEN** a bullet row holds one word wider than the float
- **THEN** the bullet and the start of the word share the first row

### Requirement: Documentation floats draw tables bordered
A Markdown table in a hover answer or in an item's completion documentation SHALL be drawn in the float as columns inside borders from the icon set, the header parted from the body by a rule, exactly as the documentation floats drew it before the reading view took a surface of its own: the float surface keeps its bordered tables and its flush code. A table the float cannot fit SHALL be drawn as records, as the reading view does, and never as its source lines.

#### Scenario: A table in a hover float
- **WHEN** a hover answer holds a two-column table and the float shows
- **THEN** the float's rows hold the table inside borders, its header parted from its body by a rule, no row wider than the float's text

#### Scenario: A table in the completion documentation
- **WHEN** the selected completion item's documentation holds a two-column table
- **THEN** the documentation float's rows draw it the same way

#### Scenario: A table the float cannot fit
- **WHEN** a hover answer holds a three-column table and the float's text is 15 columns wide
- **THEN** each body row is drawn as records of a header and a value, and no source line shows

## ADDED Requirements

### Requirement: The reading view keeps the identifiers of a table whole
A column of a table in the reading view whose body cells hold no space and are at most 24 cells wide SHALL be fixed: as wide as its widest body cell or its header's longest word, at least 2 cells, and never cut, so an identifier such as `db.statement_timeout` is drawn whole at every width. Every other column SHALL be flexible and share the room the fixed columns leave.

#### Scenario: A reference table at 80 and 100 columns
- **WHEN** the reading view of a Markdown file holding a three-column table whose last column holds long sentences shows in a window of 80 or 100 columns
- **THEN** the table is 72 cells wide from the left margin, its first column 20 cells and its second 11, and `db.statement_timeout` is drawn whole

#### Scenario: A reference table at 60 columns
- **WHEN** the same table shows in a window of 60 columns
- **THEN** it is drawn as records at the measure from the margin, `db.statement_timeout` whole

### Requirement: The reading view fits a table to the measure
A table in the reading view SHALL be drawn at the measure when every flexible column that wraps keeps at least 20 cells, else at the figure width on the same rule, else as records at the measure from the margin. A table no wider than the measure SHALL start at the left margin, and one that needs the figure width SHALL be centred in the window, at least 2 cells in.

#### Scenario: A short table keeps its natural width
- **WHEN** the reading view of a Markdown file holding a three-column table of four short rows shows in a window of 60, 80, or 100 columns
- **THEN** the table is drawn at the left margin with columns of 4, 17, and 17 cells at every width

#### Scenario: A table of many columns is records
- **WHEN** a table of eight columns, two of them long text, shows in a window of 60, 80, or 100 columns
- **THEN** it is drawn as records at the measure from the margin

#### Scenario: A table that needs the figure width is centred
- **WHEN** a table of three columns of 24 cells shows in a window of 100 columns
- **THEN** it is wider than the measure and is centred, starting at column 11

### Requirement: The reading view breathes a table by rows
In the reading view a table SHALL have one blank row before it and one after it. When some body row is taller than one line, one blank row SHALL follow every body row but the last; otherwise, for a body of more than 10 rows, one blank row SHALL follow every fifth body row but the last. A blank row inside a table SHALL never follow the header or its rule.

#### Scenario: A table that wraps has a blank row between its rows
- **WHEN** the reading view of a Markdown file holding a table whose long cells wrap shows in an 80-column window
- **THEN** one blank row stands between every two body rows and none after the last

#### Scenario: A long table that never wraps has a blank row after every fifth row
- **WHEN** a table of 30 rows, none of which wraps, shows in an 80-column window
- **THEN** 5 blank rows stand in it, one after every fifth row and none after the last

#### Scenario: A table of ten rows has none
- **WHEN** a table of 10 body rows that never wrap shows
- **THEN** no blank row stands inside it

#### Scenario: A table is parted from the text around it
- **WHEN** a paragraph, a table, and a paragraph follow one another with no blank line between them
- **THEN** one blank row stands before the table and one after it

## MODIFIED Requirements

### Requirement: The reading view draws tables with no frame
A Markdown table (a header row holding `|`, a separator row of `-` cells with an optional `:` at either end, and the rows holding `|` after it) SHALL show in the reading view with no frame, no separator row, and no source pipe: its header in `@markup.table.head`, one rule of `@markup.mark` under the header exactly as wide as the table, its columns 3 cells apart and each aligned as its separator cell says (`---` or `:--` left, `:-:` center, `--:` right), and each cell keeping its inline marks. The rule is `─`, and `-` with `option.icons ascii`.

#### Scenario: A three-column table at 100 columns
- **WHEN** the reading view of a Markdown file holding a three-column table with a left, a center, and a right aligned column shows in a 100-column window
- **THEN** the header row is drawn in `@markup.table.head`, a rule of `@markup.mark` as wide as the table follows it, and each cell is aligned as its column says, no row holding a frame character or a source pipe

#### Scenario: A table under ascii
- **WHEN** `option.icons ascii` is set and the reading view of a Markdown file holding a table shows
- **THEN** the rule is drawn with `-` and no row holds a character above code point 127

#### Scenario: A cell keeps its marks
- **WHEN** a table cell holds a code span, a strong run, and a link
- **THEN** the cell is drawn with `@markup.raise`, `@markup.strong`, and `@markup.link.label`, its markers dropped

### Requirement: A table that cannot fit is drawn as records
When a table cannot be fitted to the measure or the figure width (the reading view fits a table to the measure), the reading view SHALL draw each body row as a record at the measure from the margin: one row per cell, its header in `@markup.heading.minor` padded to the widest header plus 2 cells, then the cell's value, a wrapped value continuing under the value column, one blank row between records. A table SHALL never scroll sideways and never show its source lines.

#### Scenario: A table that cannot fit
- **WHEN** a three-column table with two body rows shows in a window whose measure is under 12 columns
- **THEN** each body row is drawn as three rows, a header and its value each, with one blank row between the two records, and no source line shows

#### Scenario: A narrow table right after text
- **WHEN** a table that cannot fit directly follows a paragraph line
- **THEN** the paragraph line keeps its own row and the records follow it after one blank row

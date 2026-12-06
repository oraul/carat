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

### Requirement: The reading view draws headings in their style
In the reading view a heading SHALL read as its text with no marker, colour, or underline, starting at the page's left edge and wrapping at the measure under its first word: the first level-one heading in `@markup.heading.title` (the text colour, bold), a level-one to level-three heading in `@markup.heading` (the text colour, bold at every depth), and a level-four to level-six heading in `@markup.heading.minor` (dim, regular). No level SHALL have a group or a colour of its own.

#### Scenario: A heading in the reading view
- **WHEN** the reading view of a Markdown file holding the line `## Title` shows
- **THEN** its row reads `Title`, drawn in `@markup.heading`

#### Scenario: The first level one heading is the title
- **WHEN** the reading view of a Markdown file holding `# Guide`, a paragraph, and `# Other` shows
- **THEN** `Guide` is drawn in `@markup.heading.title` with one blank row below it, and `Other` in `@markup.heading`

#### Scenario: Minor headings take their tone
- **WHEN** the reading view of a Markdown file holding a level-three and a level-four heading shows
- **THEN** the level-three heading is drawn in `@markup.heading` and the level-four heading in `@markup.heading.minor`, neither with a marker

#### Scenario: A heading wraps under its first word
- **WHEN** a heading longer than the measure shows
- **THEN** it wraps at the measure and each row starts at the left margin

#### Scenario: A later heading is bold
- **WHEN** the reading view of a Markdown file holding a title and a level-one, a level-two, a level-three, and a level-four heading shows in `carat-dark`
- **THEN** the title and the level-one to level-three headings are drawn in the text color and bold at 24 bits, 256 colors, and 16 colors, and the level-four heading dim and regular

### Requirement: The reading view draws quotes in dim with no bar
In the reading view a block quote SHALL be drawn in `@markup.quote` (dim and italic), indented 3 cells per depth with no bar at any depth, and a wrapped quote SHALL continue at its text column. A callout (the quote a callout tag opens, its later paragraphs and list items too) SHALL take no `@markup.quote`: its text is drawn in the text color, regular.

#### Scenario: A quote has no bar
- **WHEN** the reading view of a Markdown file holding a quote and a quote inside it shows
- **THEN** their rows start 3 and 6 cells in, drawn in `@markup.quote`, and no row holds `│` or `|`

#### Scenario: A wrapped quote hangs at its text column
- **WHEN** a quote longer than the measure shows
- **THEN** each later row starts at the quote's text column

#### Scenario: A callout is drawn in full strength
- **WHEN** the reading view of a Markdown file holding the callout `> [!WARNING]` with the text `Take care.`, a second paragraph of the callout after a bare `>` line, and a plain quote after a blank line shows
- **THEN** no row of the callout holds `@markup.quote`, its text starts 3 cells in in the text color, and the plain quote's row keeps `@markup.quote`

### Requirement: The reading view names a callout by its kind
In the reading view a GitHub callout (`[!NOTE]`, `[!TIP]`, `[!IMPORTANT]`, `[!WARNING]`, or `[!CAUTION]`) SHALL drop its bracket tag and start with its kind word (`Note`, `Tip`, `Important`, `Warning`, `Caution`) in `@markup.heading.minor`, a warning or a caution first drawing `▲` (`!` under ascii) in the warning tone and a space. Any other tag SHALL stay text.

#### Scenario: A callout names its kind
- **WHEN** the reading view of a Markdown file holding the quote `> [!NOTE]` and `> Keep this.`, and another holding `> [!WARNING]` and `> Take care.`, shows
- **THEN** the rows read `Note Keep this.` and `▲ Warning Take care.`, the kind words in `@markup.heading.minor` and the triangle in the warning tone, with no bracket tag

#### Scenario: An unknown callout tag stays text
- **WHEN** the reading view of a Markdown file holding the quote `> [!OTHER] text` shows
- **THEN** the row keeps `[!OTHER] text`

### Requirement: The reading view keeps one rhythm of blank rows
In the reading view the blank rows between blocks SHALL follow one rule: two before a later level-one and a level-two heading, one before a level-three heading and before every other block (a paragraph, a list, a quote, a callout, a rule, a table, a code band), none after a level-three heading, one after the title and after every other heading but level three, and one after every table, code band, and rule. Lines of one block, such as the items of a list, SHALL stay adjacent, and a blank run SHALL read as at most two rows. A code band SHALL have no padding row inside it.

#### Scenario: A block that follows another has one blank row before it
- **WHEN** the reading view of a Markdown file holding a paragraph, a list, a quote, a callout, and a paragraph, each directly after the one before with no blank line between, shows
- **THEN** one blank row stands between each two of them, and none between the items of the list

#### Scenario: A band and a table are parted from the text around them
- **WHEN** a paragraph, a fenced block, and a paragraph follow one another with no blank line between them
- **THEN** one blank row stands before the band and one after it, and none inside it

#### Scenario: Nothing follows a level three heading
- **WHEN** the reading view of a Markdown file holding a level-three heading, a blank line, and a paragraph shows
- **THEN** the paragraph's row follows the heading's with no blank row between

#### Scenario: A blank run reads as two rows at most
- **WHEN** a paragraph, a band, and a level-two heading follow one another with blank lines between them
- **THEN** one blank row stands between the paragraph and the band and two between the band and the heading

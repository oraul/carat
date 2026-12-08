# markdown-reading Specification

## Purpose
Show a Markdown file in its window as reading text, headings, lists, quotes, and code laid out and styled at a readable measure, within the icon set and bounded, and back to the file with one key.

## Requirements

### Requirement: The reading toggle shows a Markdown buffer as reading text
In normal mode `<leader>dr` (`docs.toggle_reading`) SHALL, in a window showing a buffer whose path ends in `.md` or `.markdown`, show in that window a scratch buffer titled `[reading] PATH` holding the file laid out for the reading surface, in the same styles, its fenced code drawn as a band, every row at most the window's width. A buffer that is not Markdown SHALL be refused with the message `Not a Markdown buffer` and nothing else changes.

#### Scenario: Toggling a Markdown buffer into the reading view
- **WHEN** a window shows `notes.md` holding a heading, a paragraph, a list, a quote, and a fenced block, and `<leader>dr` is typed
- **THEN** the window shows `[reading] notes.md` with the heading's text, the paragraph without markers, bullet rows, indented quote rows, and the code on a band, no row wider than the window

#### Scenario: A buffer that is not Markdown
- **WHEN** a window shows `main.rb` and `<leader>dr` is typed
- **THEN** the message reads `Not a Markdown buffer` and the window still shows `main.rb`

### Requirement: The reading toggle returns to the file
Pressed in the reading view, `<leader>dr` SHALL show the file again in the window, its cursor on the source line of the cursor's row of the view (the reading view keeps the place when it toggles).

#### Scenario: Toggling back to the source
- **WHEN** the reading view of `notes.md` shows and `<leader>dr` is typed
- **THEN** the window shows `notes.md` again with the cursor on the source line of the view's cursor row, where it was before the first toggle when the view's cursor was not moved

### Requirement: The reading view keeps to the icon set
The reading view SHALL draw its bullets, task marks, rule, wrapped-code mark, front matter row, and footnote numbers from the icon set: `•`, `◦`, `○`, `✓`, a row of `─`, `↪`, `⋯` and `·`, and the superscript digits with `option.icons unicode` or `nerd`, and `*`, `-`, `o`, `x`, a row of `-`, `>`, `...` and `-`, and `^` before a number with `option.icons ascii`, so a document of ASCII text reads as ASCII only.

#### Scenario: The ascii set draws plain characters
- **WHEN** `option.icons ascii` is set and the reading view of an ASCII document with a list, a nested quote, a thematic break, a wrapped code line, front matter, and a footnote shows
- **THEN** its rows hold no character above code point 127 and no box-drawing cell

### Requirement: The reading view is untrusted and bounded
Escape sequences and control characters in the file SHALL be dropped from the reading view. At most 262,144 bytes of the file SHALL be read and at most 10,000 rows kept; a line crossing that cap SHALL be read only up to it.

#### Scenario: Hostile text in a Markdown file
- **WHEN** the Markdown file holds escape sequences and control characters
- **THEN** the reading view holds no escape byte and no control character

#### Scenario: An over-cap document
- **WHEN** the Markdown file holds a megabyte of text
- **THEN** the reading view holds at most 10,000 rows and at most 262,144 bytes of the file's text

#### Scenario: An over-cap line
- **WHEN** the Markdown file holds one line longer than 262,144 bytes
- **THEN** at most 262,144 bytes of that line are gathered for the reading view, cut on a character boundary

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

### Requirement: A table wider than the measure wraps its cells
When a table at its natural width is wider than the reading view's figure width, its columns SHALL be narrowed, the widest first, and their cells wrapped onto further lines of their row, so that no row is wider than the figure width and every column keeps its alignment.

#### Scenario: A three-column table wider than 60 columns
- **WHEN** a three-column table with a left, a center, and a right aligned column, wider than 56 columns, shows in the reading view of a 60-column window
- **THEN** no row is wider than 56 columns, the long cells wrap onto further lines of their row, and every column keeps its alignment

### Requirement: The reading view flows paragraphs and quotes to the measure
The lines of a paragraph SHALL show in the reading view as one text wrapped at the window's measure, and the lines of a block quote at one depth and indentation as one quote text wrapped at the measure, each later row starting at the quote's text column. A heading, a thematic break, a list item, fenced code, an indented code line, in a quote too, a table, a blank line, or a line ending in two spaces SHALL end the flowing text, and lines of different quote depths SHALL not flow together.

#### Scenario: A two-line paragraph at 60 columns
- **WHEN** the reading view of a Markdown file holding a paragraph written on two short lines shows in a 60-column window
- **THEN** the paragraph reads as one row holding both lines' words parted by one space

#### Scenario: A two-line quote at 60 columns
- **WHEN** the reading view of a Markdown file holding a block quote written on two short `>` lines shows in a 60-column window
- **THEN** the quote reads as one row indented 3 cells holding both lines' words parted by one space

#### Scenario: A flowed quote wider than the measure
- **WHEN** the reading view of a Markdown file holding a block quote whose lines together are wider than 60 columns shows in a 60-column window
- **THEN** every row of the quote starts at the quote's text column and no row is wider than 60 columns

#### Scenario: Two lines indented four spaces
- **WHEN** the reading view of a Markdown file holding two consecutive lines each indented four spaces shows in a 60-column window
- **THEN** each line keeps its own row, as code, and the two do not flow into one

#### Scenario: Two indented code lines in a quote
- **WHEN** the reading view of a Markdown file holding the quote lines `>     x = 1` and `>     y = 2` shows in a 60-column window
- **THEN** each line keeps its own row inside the quote's indent, indented as code, and the two do not flow into one

#### Scenario: A quote line mixing spaces and markers
- **WHEN** the reading view of a Markdown file holding the line ` >  >  b`, alone or after the quote line `> > a`, shows in a 60-column window
- **THEN** it reads `b` indented 6 cells for its two quote levels, the same text whether it starts its own row or joins `a`'s row

### Requirement: A table ends where another block starts
The rows of a table SHALL end at a blank line, a line holding no `|`, or a line that opens another block (a heading, a block quote, a list item, or a fence) even when it holds a `|`; that line SHALL show as its own row after the table.

#### Scenario: A heading with a pipe right after a table
- **WHEN** the reading view of a Markdown file holding a table directly followed by a heading line holding a `|` shows
- **THEN** the table's last row is followed by the heading's text as its own row, not by another table row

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

### Requirement: The reading view asks for the reading surface
The reading view SHALL be formatted for the reading surface and the documentation floats for the float surface, one surface value naming which, so a change to the reading look never changes a float. A file of at most 262,144 bytes SHALL be formatted when the toggle runs, on the editor's thread, and no task SHALL be submitted for it.

#### Scenario: A file at the raw cap
- **WHEN** `<leader>dr` is typed on a Markdown file of 262,144 bytes
- **THEN** the view shows at once and the async port's running list is empty

### Requirement: The reading view is a centred page
In a window W columns wide the reading view SHALL wrap its prose, ragged right, at a measure of min(72, W - 4) columns, at least 1, starting at a left margin of max(2, (W - 72) / 2) whole cells of spaces. A figure (a code block, a table, a drawing) MAY grow to W - 4 columns, and a window under 6 columns SHALL still draw.

#### Scenario: A table wider than the measure
- **WHEN** a table wider than the measure shows in a window W columns wide
- **THEN** it is centred in the window and spans at most columns 2 to W - 3

#### Scenario: A table that fits the measure
- **WHEN** a table no wider than the measure shows
- **THEN** it starts at the left margin as prose does

#### Scenario: A page at 80 columns
- **WHEN** the reading view of a Markdown file holding a long paragraph shows in an 80-column window
- **THEN** the paragraph's rows start 4 cells in and none holds more than 72 columns of text

#### Scenario: A page at 60 columns
- **WHEN** the same file shows in a 60-column window
- **THEN** the rows start 2 cells in and none holds more than 56 columns of text

#### Scenario: A page at 100 columns
- **WHEN** the same file shows in a 100-column window
- **THEN** the rows start 14 cells in and none holds more than 72 columns of text

### Requirement: The reading view keeps code spans literal and draws inline marks in their tones
A code span SHALL keep every byte between its backticks in the reading view and in the documentation floats, so `**kwargs` and `a_b_c` read as written with no strong or italic run inside. In the reading view a code span SHALL be drawn in `@markup.raise`, a link's text in `@markup.link.label` with its target never shown, strong text in `@markup.strong`, emphasized text in `@markup.italic`, and struck text in `@markup.strikethrough` with its tildes dropped.

#### Scenario: A code span keeps its markers
- **WHEN** the reading view of a Markdown file holding the code spans `**kwargs` and `a_b_c` shows
- **THEN** its row reads `**kwargs` and `a_b_c` as written, each drawn in `@markup.raise`, with no strong or italic run

#### Scenario: Inline marks in their tones
- **WHEN** the reading view of a Markdown file holding a link, a strong run, an emphasized run, and a struck run shows
- **THEN** the link's text is drawn in `@markup.link.label` and its target is not shown, and the other runs in `@markup.strong`, `@markup.italic`, and `@markup.strikethrough`, the tildes dropped

### Requirement: The reading view draws bullets and tasks with faint marks
In the reading view a list item SHALL start 3 cells in per nesting level, at most four levels drawn and a deeper item at the fourth, with `•` at the first level and `◦` below it in `@markup.mark`, then two spaces and its text. A task item SHALL start with `○` in `@markup.mark` when open, or `✓` in `@markup.heading.minor` with its text in the same tone when done. A wrapped item SHALL continue under its text, and with `option.icons ascii` the marks SHALL be `*`, `-`, `o`, and `x`.

#### Scenario: A bullet list nests up to four levels
- **WHEN** the reading view of a Markdown file holding a bullet list nested five levels deep shows
- **THEN** the first level reads `•  text`, each deeper level starts 3 cells further in with `◦`, and the fifth is drawn at the fourth level, each mark in `@markup.mark`

#### Scenario: A task list
- **WHEN** the reading view of a Markdown file holding `- [ ] open` and `- [x] done` shows
- **THEN** the first row reads `○  open` with `○` in `@markup.mark`, and the second `✓  done` with the row in `@markup.heading.minor`

#### Scenario: A wrapped item hangs under its text
- **WHEN** a list item longer than the measure shows
- **THEN** each later row starts under the first row's text

#### Scenario: List marks under ascii
- **WHEN** `option.icons ascii` is set and the reading view of a Markdown file holding a nested list and a task list shows
- **THEN** the marks are `*`, `-`, `o`, and `x`, and no row holds a character above code point 127

### Requirement: The reading view right-aligns the numbers of an ordered list
In the reading view an ordered item SHALL start with its number and delimiter in `@markup.heading.minor`, left-padded to the widest number of its list so the delimiters stand in one column, and its text one cell after the delimiter: the list's one text column is the left margin plus the digits of its largest number plus 2, while a bullet's text stays 3 cells after the margin.

#### Scenario: An ordered list aligns its numbers
- **WHEN** the reading view of a Markdown file holding an ordered list of ten items shows
- **THEN** `9.` stands under `10.`, each number and delimiter in `@markup.heading.minor`, and each text starts one cell after its delimiter

#### Scenario: A list of twelve has one text column
- **WHEN** the reading view of a Markdown file holding an ordered list of twelve items shows in an 80-column window
- **THEN** every item's text starts in column 8, the margin 4 plus 2 digits plus 2, and the dots stand in column 6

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

### Requirement: A table that cannot fit is drawn as records
When a table cannot be fitted to the measure or the figure width (the reading view fits a table to the measure), the reading view SHALL draw each body row as a record at the measure from the margin: one row per cell, its header in `@markup.heading.minor` padded to the widest header plus 2 cells, then the cell's value, a wrapped value continuing under the value column, one blank row between records. A table SHALL never scroll sideways and never show its source lines.

#### Scenario: A table that cannot fit
- **WHEN** a three-column table with two body rows shows in a window whose measure is under 12 columns
- **THEN** each body row is drawn as three rows, a header and its value each, with one blank row between the two records, and no source line shows

#### Scenario: A narrow table right after text
- **WHEN** a table that cannot fit directly follows a paragraph line
- **THEN** the paragraph line keeps its own row and the records follow it after one blank row

### Requirement: The reading view keeps code indented without colour
When the terminal shows 16 colours or fewer, or `NO_COLOR` is set, the reading view SHALL not draw the code band or its fill rows: the code SHALL keep an indent of 2 cells past the prose column, with no label and no wrapped-row mark, and the documentation floats SHALL keep their 2-cell indent as they are.

#### Scenario: Code without colour
- **WHEN** the reading view of a Markdown file holding a fenced block shows at 16 colours, and again under `NO_COLOR`
- **THEN** the code rows start 2 cells past the prose column, no row holds a label, a raise span, a fill row, or a wrapped-row mark, and at 256 colours the same block is a band

### Requirement: The reading view draws a thematic break as a centred rule
In the reading view a thematic break SHALL be drawn as a rule of 6 cells (`──────`, `------` with `option.icons ascii`) in `@markup.mark`, centred in the measure, with one blank row above and below it.

#### Scenario: A thematic break is a centred rule
- **WHEN** the reading view of a Markdown file holding a paragraph, `---`, and a paragraph shows in an 80-column window
- **THEN** the rule stands in columns 37 to 42 in `@markup.mark` with one blank row on each side

### Requirement: The reading view draws an image as the word image and its alt text
In the reading view an image `![alt](path)` SHALL be drawn as the word `image` in `@markup.mark`, two cells, then the alt text in `@markup.quote`, its path never shown.

#### Scenario: An image shows its alt text
- **WHEN** the reading view of a Markdown file holding `![The graph](g.png)` shows
- **THEN** the row reads `image  The graph`, `image` in `@markup.mark` and the alt text in `@markup.quote`

### Requirement: The reading view draws footnotes as superscripts and collects the notes
In the reading view a footnote reference `[^name]` SHALL be drawn as a superscript number in `@markup.heading.minor`, numbered by the order of the first use of its name, and the notes (`[^name]: text` lines) SHALL be collected at the end of the page under a rule, each as its number and its text in `@markup.heading.minor`. A note no reference names SHALL follow the others, and a reference with no note SHALL still be drawn.

#### Scenario: A footnote reference is a superscript
- **WHEN** the reading view of a Markdown file holding `One[^b] and two[^a] and one again[^b].` shows
- **THEN** the row reads `One¹ and two² and one again¹.` with each number in `@markup.heading.minor`

#### Scenario: The notes collect under a rule
- **WHEN** the same file holds the notes `[^a]: Second.` and `[^b]: First.` between its paragraphs
- **THEN** the notes are not drawn where they stand, and after the page a blank row, a rule, and the rows `¹ First.` and `² Second.` follow, in `@markup.heading.minor`

#### Scenario: A reference with no note
- **WHEN** a reference names a footnote the file does not define
- **THEN** it is drawn as a superscript and no note row follows

### Requirement: The reading view draws front matter as one dim row
In the reading view front matter, a `---` line on the first line and the lines up to the next `---` or `...` line, SHALL be drawn as one row `⋯ front matter · N lines` (`... front matter - N lines` under ascii) in `@markup.heading.minor`, N the lines between the two delimiters, and its `title:` value SHALL be drawn as the page's title, in `@markup.heading.title` with one blank row below it, when the file holds no level-one heading. Front matter with no closing line SHALL read as text.

#### Scenario: Front matter is one dim row
- **WHEN** the reading view of a Markdown file starting with `---`, `title: Guide`, `tags: a`, and `---`, then a paragraph, shows
- **THEN** the first row reads `⋯ front matter · 2 lines` in `@markup.heading.minor` and the front matter's source lines are not drawn

#### Scenario: A title stands in for a missing heading
- **WHEN** that file holds no level-one heading
- **THEN** `Guide` is drawn in `@markup.heading.title` after a blank row below the front matter row, with one blank row below it, and when the file holds a level-one heading the title row is not drawn

#### Scenario: Unclosed front matter reads as text
- **WHEN** the first line is `---` and no closing line follows
- **THEN** the first line is read as a thematic break and the rest as text

### Requirement: The reading view shows a mermaid fence as a labelled band
In the reading view a fenced block whose language is `mermaid` SHALL be drawn as a code band labelled `diagram · not drawn` (`diagram - not drawn` under ascii) in `@markup.raise.label` in place of its fence name, its source never highlighted, and a block fenced as another language SHALL stay a plain code block whatever its text holds.

#### Scenario: A mermaid fence is a labelled band
- **WHEN** the reading view of a Markdown file holding a block fenced as `mermaid` with the line `flowchart LR` shows
- **THEN** the band's first row ends with `diagram · not drawn` in `@markup.raise.label` and holds the source line as written

#### Scenario: Mermaid text in another fence stays code
- **WHEN** a block fenced as `text` holds the line `flowchart LR`
- **THEN** its label is `text`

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

### Requirement: The reading view keeps the place when it toggles
The reading toggle SHALL carry the cursor's place both ways through the source line each row of the reading view is drawn from. Toggling from the source with the cursor on line L SHALL open the view with the cursor on the first row drawn from L, or, when L draws no row, from the nearest line before it that does, in column 0. Toggling back SHALL put the source's cursor on the source line of the cursor's row, in the column the source cursor had when it was left when the cursor's row is the first row drawn from that line and that line is where it was left, else in column 0. The view's first shown row SHALL be chosen so the cursor stays on the same screen row where the view's length allows it, both ways. A document cut at the raw cap SHALL map its last rows to the last line read.

#### Scenario: A toggle in lands on the cursor's line
- **WHEN** a window shows a Markdown file whose line 9 is a paragraph that the reading view wraps to three rows, with the cursor on line 9, and `<leader>dr` is typed
- **THEN** the cursor is on the first of those three rows

#### Scenario: A toggle in from a line that draws no row
- **WHEN** the cursor stands on a blank line between two paragraphs and `<leader>dr` is typed
- **THEN** the cursor is on the first row of the paragraph above the blank line

#### Scenario: A toggle back lands on the row's line
- **WHEN** the reading view's cursor stands on the second row of a table record whose source is line 7 and `<leader>dr` is typed
- **THEN** the source shows with the cursor on line 7, column 0

#### Scenario: The cursor keeps its screen row
- **WHEN** the cursor of a long file stands on the 10th row of the window and `<leader>dr` is typed, and again to go back
- **THEN** the cursor stands on the 10th row of the window in the view and in the source, where the length of each allows it

### Requirement: The reading view keeps the source line of every row
A document laid out for the reading surface SHALL carry, for each of its rows, the source line it was drawn from: a row of a paragraph or a quote that flows several source lines into one the line each piece of its text came from, a row of a table the line of that table row (its header's line for the header, its separator's for the rule under it), a row of a record the line of its table row, a row of a code band the line of that code, a blank row the line of the row after it, the front matter row the line of its opening delimiter, a drawn title the line that names it, and a footnote the line that defines it.

#### Scenario: A flowed paragraph's rows take the line of each piece
- **WHEN** a paragraph of three source lines is wrapped to rows at a narrow measure
- **THEN** each row takes the line its first word came from

#### Scenario: A table's rows and a record's rows
- **WHEN** a table of two body rows is drawn as a table, and as records
- **THEN** its header row takes the header's line, its rule the separator's line, each body row its line, and each row of a record the line of its body row

### Requirement: The reading view's cursor line covers a table row
In the reading view, with `option.cursorline` set and the cursor on a row of a table, a record, or a code band, the cursor line SHALL cover every non-blank row of that figure whose source line is the cursor row's, with the same width as the cursor line of prose, so a table row that wraps or a whole record is shown as one; a blank row of a table SHALL never take it, and a row of prose keeps the cursor line of its one row. A code span on those rows SHALL keep its `@markup.raise` background. At 16 colors, where the cursor line is an underline, only the cursor's row SHALL carry it.

#### Scenario: A table row that wraps
- **WHEN** the cursor stands on a body row of a table whose cell wraps to three rows in an 80-column window, with `option.cursorline` set
- **THEN** all three rows carry the cursor line, the blank rows between table rows carry none, and `j` moves it to the next table row

#### Scenario: A record
- **WHEN** the cursor stands on a row of a record
- **THEN** every row of that record carries the cursor line

#### Scenario: Prose keeps one row
- **WHEN** the cursor stands on a row of a paragraph that wraps
- **THEN** only that row carries the cursor line

#### Scenario: Sixteen colors
- **WHEN** the terminal shows 16 colors and the cursor stands on a table row that wraps
- **THEN** only the cursor's row carries the cursor line

### Requirement: The reading view has a keymap scope of its own
Configuration lines `keymap.reading <keys> <action>` SHALL bind in normal mode of a reading view's buffer and in no editor mode, as `keymap.pick` binds in a pick list, a later line winning and `none` removing a binding. The shipped defaults SHALL bind `q` to `docs.toggle_reading` and `i`, `a`, and `o` to `docs.edit_source`, `docs.edit_source_after`, and `docs.edit_source_below`. A project's file SHALL bind a `keymap.reading` line under the rules of its other lines: an action of the families it may bind, never a key sequence, and never an action that opens a prompt.

#### Scenario: The shipped reading keys
- **WHEN** the shipped configuration is read
- **THEN** the reading keymap binds `q`, `i`, `a`, and `o` to the four actions, and the editor's normal keymap binds none of those four actions

#### Scenario: A reading line binds only in the reading view
- **WHEN** a configuration holds `keymap.reading x docs.toggle_reading`
- **THEN** `x` is bound in the reading keymap, and `x` of the editor's normal mode is still its own binding

#### Scenario: A project file's reading line
- **WHEN** a project file holds a `keymap.reading` line for an action of a family it may bind, one for a key sequence to replay, and one for `mode.cmdline`
- **THEN** the first is kept and the other two are reported and skipped

### Requirement: The reading view jumps by heading and lists its outline
In normal mode of a reading view `]]` SHALL move the cursor to the next heading of level 1 to 3 and `[[` to the previous one, a count repeating the jump and stopping at the last or first heading, and moving nothing and reporting nothing when there is no heading in that direction. `gO` SHALL open the outline through the definition pick list: one row per heading in order, a heading of level 1 or 2 at the edge and a deeper one indented in the dim tone, the list's cursor on the section the view's cursor is in, titled `Outline`. `<CR>` SHALL close it and put the view's cursor on the chosen heading, and `<Esc>` or `q` SHALL close it with the cursor kept. The shipped defaults SHALL bind `]]` to `docs.next_heading`, `[[` to `docs.prev_heading`, and `gO` to `docs.outline` in `keymap.reading`, and `q` to `float.close` in `keymap.pick`. A view with no heading SHALL answer `No headings`.

#### Scenario: A jump to the next and the previous heading
- **WHEN** the cursor of a reading view with headings of levels 1, 2, 4, and 3 stands on the first heading and `]]` is typed, then again, then `[[`
- **THEN** the cursor stands on the level-2 heading, then on the level-3 heading (the level-4 heading is no stop), then on the level-2 heading

#### Scenario: A count and the ends
- **WHEN** `5]]` is typed in a view whose cursor is above its last two headings, and `]]` again
- **THEN** the cursor stands on the last heading of level 1 to 3 and then does not move, with no message

#### Scenario: The outline lists the headings
- **WHEN** `gO` is typed in a reading view whose cursor is under a level-3 heading
- **THEN** a list titled `Outline` shows one row per heading, the level-1 and level-2 rows at the edge and the others indented, its cursor on the row of the level-3 heading

#### Scenario: Choosing a heading
- **WHEN** `<CR>` is typed on a row of the outline
- **THEN** the list closes and the view's cursor stands on that heading, its row the window's third row

#### Scenario: Closing the outline
- **WHEN** `q` or `<Esc>` is typed in the outline
- **THEN** the list closes and the view's cursor has not moved

### Requirement: A jump lands the heading on the window's third row
A jump to a heading of a reading view (`]]`, `[[`, and a choice of the outline) SHALL show the heading on the third row of the window's text, the window's first row being the heading's row less 2 and at least the first row of the text, so the two blank rows above the heading and the section below it show. A reading view SHALL scroll with a scrolloff of at most 2 rows, so the option's value never moves the heading off that row.

#### Scenario: A jump far down
- **WHEN** `]]` moves the cursor to a heading far below the window's text
- **THEN** the heading is drawn on the third row of the window's text

#### Scenario: A jump near the top
- **WHEN** the heading jumped to is on the first or second row of the text
- **THEN** the window shows the text from its first row

### Requirement: The reading view cannot be edited
A reading view SHALL refuse every edit: the keys `x`, `d`, `c`, `s`, `r`, `p`, `P`, `J`, `u`, `<C-r>`, `.`, `>`, `<`, `~`, the visual edits, and every entry into insert mode other than `i`, `a`, and `o` of the reading keymap SHALL leave the view's text unchanged and show one dim message, `reading view · ␣dr to edit` with the leader as the key hints show it. The refusal SHALL be made in the editing path, so an ex command (`:s`, `:d`, `:normal`) and a plugin's edit request on the view are refused the same way. Motions, scrolls, yanks, and searches SHALL work as everywhere else.

#### Scenario: An edit key shows one dim message
- **WHEN** the cursor stands on a row of text in a reading view and `x`, `dd`, `p`, `J`, `~`, `>>`, `u`, or `.` is typed
- **THEN** the view's text is as before and the message row shows the dim message

#### Scenario: An insert entry stays in normal mode
- **WHEN** `I`, `A`, `O`, `s`, `S`, `C`, `R`, or `cc` is typed in a reading view
- **THEN** the editor stays in normal mode, the text is as before, and the message row shows the dim message

#### Scenario: A visual edit
- **WHEN** a selection is made in a reading view and `d`, `c`, or `J` is typed
- **THEN** the view's text is as before and the message row shows the dim message

#### Scenario: An ex command and a plugin edit
- **WHEN** `:s/a/b/`, `:d`, or `:normal x` runs on a reading view, or a plugin asks to edit it
- **THEN** the view's text is as before and the refusal shows the same message

#### Scenario: Motions are not edits
- **WHEN** `j`, `k`, `<C-d>`, `<C-u>`, `gg`, `G`, and `yy` are typed in a reading view
- **THEN** the cursor moves as it does in any buffer and the message row shows no refusal

### Requirement: The reading view leaves for the source on q, i, a, and o
In normal mode of a reading view, `q` SHALL leave the view as `<leader>dr` does, keeping the place; `i`, `a`, and `o` SHALL leave the view and open the source at the source line of the cursor's row in insert mode, `i` before the cursor, `a` after it, and `o` on a new line below the line, taking its indent when `autoindent` is set. The insert session SHALL be one undo step.

#### Scenario: q leaves the view
- **WHEN** `q` is typed in the reading view of `notes.md`
- **THEN** the window shows `notes.md` in normal mode with the cursor on the source line of the view's cursor row

#### Scenario: i opens the source in insert mode
- **WHEN** the cursor stands on the row drawn from line 3 of the source and `i` is typed, then `X` and `<Esc>`
- **THEN** the window shows the source in insert mode at line 3 before the typing, and line 3 holds the `X` afterwards, undone whole by one `u`

#### Scenario: a appends
- **WHEN** `a` is typed on a row drawn from line 3
- **THEN** the source shows in insert mode with the cursor one column to the right of where `i` puts it

#### Scenario: o opens a line below
- **WHEN** `o` is typed on a row drawn from line 3, a line of one source line
- **THEN** the source gains an empty line after line 3 and the cursor stands on it in insert mode

### Requirement: The reading view rebuilds on write and on resize without waiting for a key
The reading view of a Markdown file SHALL be rebuilt from its source when the source is written (`:w`, from any window) and, after a pause of about 0.15 seconds, when the width of the window that shows it changes, never on a keystroke and never on an edit of the source before it is written. The rebuild SHALL be a task of the async port: a newer rebuild of a view cancels the older one, a resize back to the width the view holds cancels the pending one, and the old rows stay on screen until the result is applied. A source of more than 32768 bytes SHALL be formatted in slices with the port's pass between them, so keys are read between two slices. Each window that shows the view SHALL keep its cursor on the row drawn from the source line it was on, and its screen row where the view allows. Leaving the view (`q`, `<leader>dr`, `:bd`, or a buffer switch) SHALL cancel its rebuild, whose result is never applied.

#### Scenario: A write rebuilds the view
- **WHEN** the source of a shown reading view is edited and written from another window
- **THEN** the view shows the written text once the port has run its task, and shows the old text until then

#### Scenario: An edit alone rebuilds nothing
- **WHEN** the source is edited and not written
- **THEN** the view keeps its text, however many ticks pass

#### Scenario: A resize is debounced and a newer one wins
- **WHEN** the window is resized twice before the pause has passed
- **THEN** one reading task runs, and the view is wrapped at the second width

#### Scenario: A large source is formatted in slices
- **WHEN** the view of a source of more than 32768 bytes is rebuilt
- **THEN** the task parks at the port's pass between slices, and a small source is formatted with none

#### Scenario: The cursor keeps its line
- **WHEN** a rebuild changes how many rows the text above the cursor takes
- **THEN** the cursor stands on the row drawn from the same source line

#### Scenario: Leaving cancels
- **WHEN** the view is left while its rebuild is pending
- **THEN** the port holds no reading task and nothing is applied

### Requirement: The reading view keeps the target of each link and its place
The reading view SHALL keep, for each inline link `[text](target)` of the Markdown, the link's target and the row and the columns its text is drawn in, a link wrapped onto more rows keeping a piece for each row. The target is the text between the parentheses: inside angle brackets when it has them, else up to the first space (a title after it is dropped), with every bidirectional control shown as a marker `<U+XXXX>`; the source's escape sequences and controls are dropped before, as for all text. An image, a code span, and the text of a float SHALL keep no link. A footnote's mark SHALL keep its place and the name it refers to, and the row of its note the number it has, so a jump can go between them.

#### Scenario: A link keeps its target and its columns
- **WHEN** the reading text of `see [the guide](guide.md) and [top](#top)` is built
- **THEN** it holds two links, with the targets `guide.md` and `#top`, each in the row and the columns of its drawn text

#### Scenario: A wrapped link keeps a piece for each row
- **WHEN** the text of a link is wider than the room left in its row, so it is drawn on two rows
- **THEN** each row holds a piece with the same target, and the second is marked as the continuation of the first

#### Scenario: A target is cleaned
- **WHEN** a link's target is inside angle brackets, has a title after a space, or holds a right-to-left override
- **THEN** the kept target is the path alone, or shows the override as a marker `<U+202E>`

#### Scenario: A target with balanced parentheses is kept whole
- **WHEN** a link's target holds balanced parentheses, as in `[x](a_(b).md)`, or its angle-bracket form holds a closing parenthesis, as in `[x](<a).md>)`
- **THEN** the kept target is `a_(b).md` or `a).md`, the link ends at the parenthesis that balances the first

#### Scenario: An angle-bracket target with an escaped bracket
- **WHEN** a link's angle-bracket target holds a backslash-escaped `>`, as in `[x](<a\>b>)`
- **THEN** the kept target is `a>b`: the target ends at the first `>` no backslash escapes, the same one the link's end is found past

#### Scenario: A footnote mark and its note keep their places
- **WHEN** a text holds a footnote reference and the note it names
- **THEN** the mark's row and columns hold the reference and the note's row holds the number of the note

### Requirement: The reading view steps between links and follows them
In normal mode of a reading view `]l` SHALL move the cursor to the first cell of the next link and `[l` to the previous one, a count repeating the step and stopping at the last or first link, and a link wrapped onto more rows being one stop. `<CR>` and `gd` SHALL follow the link under the cursor, the cursor standing on any cell of its text. A relative target to a Markdown file (`.md` or `.markdown`) SHALL open that file in its own reading view; a target `#anchor`, alone or after a Markdown target, SHALL put the cursor on the heading whose GitHub-style slug (lowercased, punctuation dropped, spaces as hyphens, a repeated slug taking `-1`, `-2` after it) matches, the heading landing on the window's third row; any other relative file SHALL open as source. A target resolved against the Markdown file's directory that lies outside the project root, with every link resolved, SHALL be shown in a dim message and never opened; a target with a scheme (letters, then `:` before any `/`) SHALL be external, never opened; a file that does not exist SHALL show the dim message `No such file: ` and the cleaned target. Each follow SHALL add the position it left to the window's jump list, so `<C-o>` returns to the link's row in the view it left, which stays loaded until then. With the cursor on a footnote's `¹`, `gd` SHALL put the cursor on its note and `<C-o>` SHALL come back. The shipped defaults SHALL bind `]l` to `docs.next_link`, `[l` to `docs.prev_link`, and `<CR>` and `gd` to `docs.follow_link` in `keymap.reading`.

#### Scenario: Stepping between links
- **WHEN** `]l` is typed in a reading view with three links, from above the first, then `[l`
- **THEN** the cursor stands on the first cell of the first link, then of the second after another `]l`, and `[l` brings it back to the first

#### Scenario: A count and the ends of the links
- **WHEN** `9]l` is typed with two links below the cursor, and `]l` again
- **THEN** the cursor stands on the last link and then does not move

#### Scenario: Following a relative Markdown link
- **WHEN** `<CR>` is typed on a link to `other.md` that exists
- **THEN** the window shows the reading view of `other.md`

#### Scenario: Following an anchor
- **WHEN** `<CR>` is typed on a link to `#second-part`, or to `other.md#second-part`
- **THEN** the cursor stands on the heading `Second part` of the view, its row the window's third row

#### Scenario: Following a link to another file
- **WHEN** `gd` is typed on a link to `notes.txt`
- **THEN** the window shows `notes.txt` as source

#### Scenario: A target outside the project is shown and not opened
- **WHEN** `<CR>` is typed on a link to `../outside.md` that resolves outside the project root
- **THEN** a dim message shows the target and the window still shows the view

#### Scenario: An external target is never opened
- **WHEN** `<CR>` is typed on a link whose target starts with a scheme
- **THEN** nothing opens and the window still shows the view

#### Scenario: A missing file
- **WHEN** `<CR>` is typed on a link to `gone.md`, which does not exist
- **THEN** the dim message reads `No such file: gone.md` and the window still shows the view

#### Scenario: Coming back after a follow
- **WHEN** `<C-o>` is typed after a link was followed
- **THEN** the window shows the view that was left, its cursor on the link's row

#### Scenario: Coming back releases the view followed from
- **WHEN** `<C-o>` brings a window back to the view a link was followed from, and a buffer switch then leaves it
- **THEN** the view leaves the buffer list as any other scratch buffer, since it is no longer kept

#### Scenario: Kept views are bounded
- **WHEN** links are followed one after another, from a reading view to a reading view, more times than the buffer list keeps views
- **THEN** the oldest views followed from leave the buffer list as scratch buffers, so the list never holds more than eight of them whatever the walk back is

#### Scenario: A footnote jump
- **WHEN** `gd` is typed on a footnote's mark, then `<C-o>`
- **THEN** the cursor stands on the note at the end of the view, and then on the mark again

### Requirement: The reading view searches the drawn text
In normal mode of a reading view `/`, `?`, `n`, and `N` SHALL search the rows as drawn, so a word inside strong text, a link's text, a table cell, a record, a list item, a callout, or a code row of a band SHALL be found at its drawn column and a phrase SHALL be found across the places where markup stood, while the markup that is not drawn (strong marks, a link's brackets, parentheses, and target, a fence line, a callout's tag, a table's separator row) SHALL never match. A match SHALL start inside the drawn text of its row: one starting in the blanks before the first drawn cell or after the last (the margin, a table's or a band's padding), or on the wrap mark of a continued code row and the space after it, SHALL be neither found nor tinted. After `/`, `?`, `n`, or `N` finds a match in a reading view the command line SHALL show the match's place among the matches as a dim `[3/12]` at its right, the last cell standing one cell before the edge, while the cursor stays on that match and the matches are shown, counting each match the search can find and showing nothing when the count cost more than the search budget. The tint of a match SHALL cover the match only: the cells of the row around it keep their tones. A rebuild of the view SHALL keep the last search, so `n` goes on from the cursor with the same pattern.

#### Scenario: A word of any block is found where it is drawn
- **WHEN** `/needle` is typed in a reading view whose paragraph holds `**strongneedle**`, whose list, callout, table, record, and code band each hold a word ending in `needle`, and `n` is typed
- **THEN** each match puts the cursor on the cells of `needle` as the row draws them, in the order of the rows

#### Scenario: A phrase runs across the markup
- **WHEN** `/strongneedle and a linkneedle` is typed over `**strongneedle** and a [linkneedle](target.md)`
- **THEN** the cursor stands on the first cell of `strongneedle`

#### Scenario: The markup never matches
- **WHEN** `/\*\*`, `/](`, `/target.md`, or a fence of three backticks is typed in a reading view of a page that holds strong text, a link, and a fenced block
- **THEN** each answers `E486: Pattern not found` and the cursor does not move

#### Scenario: The margin and the wrap mark never match
- **WHEN** `/^ `, `/↪`, or a space and `$` is typed over a page with a wrapped code row
- **THEN** each answers `E486: Pattern not found`, and a search for a space finds the first space between two drawn words

#### Scenario: The match count
- **WHEN** `/needle` is typed over a page holding seven matches, then `n`, then `N`, then `N` again
- **THEN** the right of the command line shows a dim `[1/7]`, `[2/7]`, `[1/7]`, then `[7/7]` with the wrap message at the left, and `j` takes it away

#### Scenario: The tint covers the match only
- **WHEN** a match lies inside a strong run or a link's text
- **THEN** its cells take the `Search` group and the cells of the run before it keep the tone of the strong run or the link, and no margin cell of any row is tinted

#### Scenario: A rebuild keeps the last search
- **WHEN** a match was found and the window is resized, the rebuild applied, and `n` typed
- **THEN** the cursor goes to a match of the same pattern, the command line showing it

### Requirement: The reading view keeps to one right edge
In the reading view no drawn character of prose, a heading, a list, a quote, a callout, or a record SHALL stand at or past the column margin + measure, whatever the window: column 75 is the last at 80 columns and column 85 the last at 100.

#### Scenario: No drawn character of prose, a list, a quote, a callout, or a record passes the measure
- **WHEN** the reading view of a Markdown file holding long paragraphs, lists, an ordered list, quotes, a callout, and a table drawn as records shows in a window of 60, 80, 100, or 160 columns
- **THEN** no row of them reaches past column 57, 75, 85, or 115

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

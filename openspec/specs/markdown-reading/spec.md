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
Pressed in the reading view, `<leader>dr` SHALL show the file again in the window, with its cursor where it was before the reading view showed.

#### Scenario: Toggling back to the source
- **WHEN** the reading view of `notes.md` shows and `<leader>dr` is typed
- **THEN** the window shows `notes.md` again with the cursor where it was before the first toggle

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
A Markdown table (a header row holding `|`, a separator row of `-` cells with an optional `:` at either end, and the rows holding `|` after it) SHALL show in the reading view with no frame, no separator row, and no source pipe: its header in `@markup.heading.minor`, one rule of `@markup.mark` under the header exactly as wide as the table, its columns 3 cells apart and each aligned as its separator cell says (`---` or `:--` left, `:-:` center, `--:` right), and each cell keeping its inline marks. The rule is `─`, and `-` with `option.icons ascii`.

#### Scenario: A three-column table at 100 columns
- **WHEN** the reading view of a Markdown file holding a three-column table with a left, a center, and a right aligned column shows in a 100-column window
- **THEN** the header row is drawn in `@markup.heading.minor`, a rule of `@markup.mark` as wide as the table follows it, and each cell is aligned as its column says, no row holding a frame character or a source pipe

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
In the reading view a heading SHALL read as its text with no marker, colour, or underline, starting at the page's left edge and wrapping at the measure under its first word: the first level-one heading in `@markup.heading.title`, a level-one to level-three heading in `@markup.heading`, and a level-four to level-six heading in `@markup.heading.minor`.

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
In the reading view an ordered item SHALL start with its number and delimiter in `@markup.heading.minor`, left-padded to the widest number of its list so the delimiters stand in one column, and its text one cell after the delimiter.

#### Scenario: An ordered list aligns its numbers
- **WHEN** the reading view of a Markdown file holding an ordered list of ten items shows
- **THEN** `9.` stands under `10.`, each number and delimiter in `@markup.heading.minor`, and each text starts one cell after its delimiter

### Requirement: The reading view draws quotes in dim with no bar
In the reading view a block quote SHALL be drawn in `@markup.quote` (dim and italic), indented 3 cells per depth with no bar at any depth, and a wrapped quote SHALL continue at its text column.

#### Scenario: A quote has no bar
- **WHEN** the reading view of a Markdown file holding a quote and a quote inside it shows
- **THEN** their rows start 3 and 6 cells in, drawn in `@markup.quote`, and no row holds `│` or `|`

#### Scenario: A wrapped quote hangs at its text column
- **WHEN** a quote longer than the measure shows
- **THEN** each later row starts at the quote's text column

### Requirement: The reading view names a callout by its kind
In the reading view a GitHub callout (`[!NOTE]`, `[!TIP]`, `[!IMPORTANT]`, `[!WARNING]`, or `[!CAUTION]`) SHALL drop its bracket tag and start with its kind word (`Note`, `Tip`, `Important`, `Warning`, `Caution`) in `@markup.heading.minor`, a warning or a caution first drawing `▲` in the warning tone. Any other tag SHALL stay text.

#### Scenario: A callout names its kind
- **WHEN** the reading view of a Markdown file holding the quote `> [!NOTE]` and `> Keep this.`, and another holding `> [!WARNING]` and `> Take care.`, shows
- **THEN** the rows read `Note Keep this.` and `▲ Warning Take care.`, the kind words in `@markup.heading.minor` and the triangle in the warning tone, with no bracket tag

#### Scenario: An unknown callout tag stays text
- **WHEN** the reading view of a Markdown file holding the quote `> [!OTHER] text` shows
- **THEN** the row keeps `[!OTHER] text`

### Requirement: The reading view parts headings by blank rows
In the reading view one blank row SHALL follow the title, a later level-one heading, and a level-two heading, and two blank rows SHALL precede a later level-one and a level-two heading and one a level-three heading and the minor ones, every other gap staying one row.

#### Scenario: Blank rows around a heading
- **WHEN** the reading view of a Markdown file holding a paragraph, a level-two heading, a paragraph, a level-three heading, and a paragraph shows
- **THEN** two blank rows precede the level-two heading and one follows it, one blank row precedes the level-three heading and none follows it

### Requirement: A table that cannot fit is drawn as records
When a table cannot give each column 2 cells within the figure width, the reading view SHALL draw each body row as a record: one row per cell, its header in `@markup.heading.minor` padded to the widest header plus 2 cells, then the cell's value, a wrapped value continuing under the value column, one blank row between records. A table SHALL never scroll sideways and never show its source lines.

#### Scenario: A table that cannot fit
- **WHEN** a three-column table with two body rows shows in a window whose figure width is under 12 columns
- **THEN** each body row is drawn as three rows, a header and its value each, with one blank row between the two records, and no source line shows

#### Scenario: A narrow table right after text
- **WHEN** a table that cannot fit directly follows a paragraph line
- **THEN** the paragraph line keeps its own row and the records follow it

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

### Requirement: The reading view keeps code indented without colour
When the terminal shows 16 colours or fewer, or `NO_COLOR` is set, the reading view SHALL not draw the code band: the code SHALL keep an indent of 2 cells past the prose column, with no label and no wrapped-row mark, and the documentation floats SHALL keep their 2-cell indent as they are.

#### Scenario: Code without colour
- **WHEN** the reading view of a Markdown file holding a fenced block shows at 16 colours, and again under `NO_COLOR`
- **THEN** the code rows start 2 cells past the prose column, no row holds a label, a raise span, or a wrapped-row mark, and at 256 colours the same block is a band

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

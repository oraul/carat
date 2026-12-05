## ADDED Requirements

### Requirement: The reading view asks for the reading surface
The reading view SHALL be formatted for the reading surface and the documentation floats for the float surface, one surface value naming which, so a change to the reading look never changes a float. A file of at most 262,144 bytes SHALL be formatted when the toggle runs, on the editor's thread, and no task SHALL be submitted for it.

#### Scenario: A file at the raw cap
- **WHEN** `<leader>dr` is typed on a Markdown file of 262,144 bytes
- **THEN** the view shows at once and the async port's running list is empty

### Requirement: The reading view is a centred page
In a window W columns wide the reading view SHALL wrap its prose at a measure of min(72, W - 4) columns, at least 1, starting at a left margin of max(2, (W - 72) / 2) whole cells of spaces, ragged right. A figure (a code block, a table, a drawing) MAY grow to W - 4 columns: a table that fits the measure starts at the margin as prose does, a wider one is centred in the window from column 2 to column W - 3 at its widest. No prose row SHALL be wider than the measure, and a window under 6 columns SHALL still draw.

#### Scenario: A page at 80 columns
- **WHEN** the reading view of a Markdown file holding a long paragraph shows in an 80-column window
- **THEN** the paragraph's rows start 4 cells in and none holds more than 72 columns of text

#### Scenario: A page at 60 columns
- **WHEN** the same file shows in a 60-column window
- **THEN** the rows start 2 cells in and none holds more than 56 columns of text

#### Scenario: A page at 100 columns
- **WHEN** the same file shows in a 100-column window
- **THEN** the rows start 14 cells in and none holds more than 72 columns of text

## MODIFIED Requirements

### Requirement: The reading toggle shows a Markdown buffer as reading text
In normal mode `<leader>dr` (`docs.toggle_reading`) SHALL, in a window showing a buffer whose path ends in `.md` or `.markdown`, show in that window a scratch buffer titled `[reading] PATH` holding the file laid out for the reading surface, in the same styles, its fenced code framed, every row at most the window's width. A buffer that is not Markdown SHALL be refused with the message `Not a Markdown buffer` and nothing else changes.

#### Scenario: Toggling a Markdown buffer into the reading view
- **WHEN** a window shows `notes.md` holding a heading, a paragraph, a list, a quote, and a fenced block, and `<leader>dr` is typed
- **THEN** the window shows `[reading] notes.md` with the heading's text, the paragraph without markers, bullet rows, bar rows, and the code inside a frame, no row wider than the window

#### Scenario: A buffer that is not Markdown
- **WHEN** a window shows `main.rb` and `<leader>dr` is typed
- **THEN** the message reads `Not a Markdown buffer` and the window still shows `main.rb`

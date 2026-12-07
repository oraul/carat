## ADDED Requirements

### Requirement: A file preview stands on the list's text column
A file preview, after the joint at column j, SHALL start its text at j+4 with the pad j+1, the bar column j+2, and the space j+3 empty, the column the grep preview's text has. No coloured cell SHALL touch a border.

#### Scenario: The preview text stands at the grep preview's column
- **WHEN** the finder and the grep picker open on a 120-column and a 160-column screen over a file holding `needle one`
- **THEN** the finder's preview text starts at j+4 with the pad, the bar column, and the space empty, at column 63 at 120, the column the grep preview's text starts at

### Requirement: The empty sentence stands on the list's text column
The finder's and the grep picker's empty sentence `No matches  Esc close`, and the grep picker's hint, SHALL start at b+4 after the left border at b, the pad at b+1 and the mark column and a space between, the column a row's text has: its row's text is two spaces, then the sentence.

#### Scenario: The empty sentence stands on the list's column
- **WHEN** the finder or the grep picker opens at 80, 120, or 160 columns and the typed text matches nothing
- **THEN** `No matches  Esc close` starts at column 5, the column of the list text and of the typed text, the padding and the mark column empty

#### Scenario: The grep hint stands on the list's column
- **WHEN** the grep picker opens with no text typed
- **THEN** its hint starts at column 5

### Requirement: The finder and the grep picker stand on row 2, centred
The finder and the grep picker SHALL draw their top border on row 2 and their bottom border on row rows - 4, so a dimmed code row stays free above and below; their box, the list and the preview together, SHALL be min(cols - 2, 140) cells wide, with its left border at floor((cols - width) / 2). The buffer and recent pickers SHALL stand as the finder does.

#### Scenario: The finder stands on row 2 at every size
- **WHEN** the finder or the grep picker opens at 80 by 24, 120 by 36, and 160 by 48
- **THEN** its box and its depth step together span rows 2 to 20, 2 to 32, and 2 to 44, and columns 1 to 78, 1 to 118, and 10 to 149

### Requirement: The finder and the grep picker stand on a depth step
The finder and the grep picker, the buffer and recent pickers included, SHALL draw a depth step under their frame, the list and the preview together: one column to the right of it and one row below it, from the column after its left corner and the row after its top border, in the SHADOW group; the boxes are one column narrower and one row shorter, so the frame and its step keep one free cell on each side. The step SHALL NOT be drawn under `NO_COLOR` or at 16 colors, and it SHALL NOT animate.

#### Scenario: The step lies under the finder
- **WHEN** the finder opens at 120 by 36 on a terminal of 24 bits or 256 colors
- **THEN** the boxes span rows 2 to 31 and columns 1 to 117, and the SHADOW cells are column 118 on rows 3 to 32 and row 32 on columns 2 to 118

#### Scenario: No step without colors
- **WHEN** the finder opens under `NO_COLOR` or at 16 colors
- **THEN** no cell is drawn in the SHADOW group

### Requirement: A picker with no match keeps its frame
While no row shows, a finder or grep picker on a screen of at least 100 columns SHALL keep its list box, its preview box, and the join between them, the preview pane empty and untitled, so the frame does not change size while the typed text changes. A narrower screen keeps the list alone.

#### Scenario: The finder keeps its frame with no match
- **WHEN** the finder opens at 120 by 36 and the typed text matches no file
- **THEN** the box spans columns 1 to 118, the top border holds `┬` and the bottom border `┴` at column 59, and the preview pane holds no text

#### Scenario: The grep picker keeps its frame while idle
- **WHEN** the grep picker opens at 120 by 36 with no text typed
- **THEN** the box spans columns 1 to 118 with its join and an empty preview pane

## MODIFIED Requirements

### Requirement: The grep preview follows the highlight and the query
The preview SHALL show the highlighted row's file and line after each move of the highlight and each change of the query, and while no row shows, with the empty query or a query that matches nothing, the preview pane SHALL stay open and empty, so the frame keeps its size.

#### Scenario: The preview follows the highlight and the query
- **WHEN** the highlight moves to a row of another file, or the query changes so another line is first
- **THEN** the preview shows that row's file around its line

#### Scenario: An empty result shows no preview
- **WHEN** the query matches no line
- **THEN** the list float and an empty preview float show, joined as with a match

### Requirement: The finder keeps its floats across keys
While the finder is open and its boxes keep their size, every key that changes the typed text or moves the highlight SHALL show the new rows and title in the same list float, and the new preview in the same preview float while a preview shows; the preview float SHALL stay open and empty while no row shows, and close only when the screen is too narrow for a preview, and a resize that changes a box SHALL open that float again at its new box.

#### Scenario: Typing keeps the list float
- **WHEN** the finder is open on an 80-column screen and the user types `bet` and three backspaces
- **THEN** the tab page holds one float, the list float the finder opened with, titled `Files 3/3`

#### Scenario: Moving the highlight keeps both floats
- **WHEN** the finder is open on a 120-column screen and the user presses `<C-n>`
- **THEN** the list and the preview are the floats the finder opened with, the preview titled `lib/alpha.rb`

#### Scenario: The preview closes and returns
- **WHEN** on a 120-column screen the user types `zzz`, then three backspaces
- **THEN** after `zzz` only the list float shows, and after the backspaces the list float is the one the finder opened with and a preview shows again

#### Scenario: A resize opens the floats at the new size
- **WHEN** the finder is open on a 120-column screen and the screen narrows to 80 columns
- **THEN** one list float shows, as wide as the list the finder opens on an 80-column screen

### Requirement: The finder is one frame with its keys in the border
The list and the preview of a picker SHALL read as one frame: the preview's box starts in the list's last column, so the two boxes share one edge that the painter joins with `┬` on the top edge and `┴` on the bottom edge (`+` under `option.icons ascii`, no tee under `option.winborder none`, where the boxes keep the column between them), the query on the list's first row, the title on the left with the count. The list's bottom border SHALL hold `⏎ open  ^s split  ^v vsplit  ^t tab` in every picker, dim, from the cell after its corner, and keep it with no preview and across refills.

#### Scenario: The finder is one frame with its keys in the border
- **WHEN** the user presses `<Space>ff` on a 120-column screen in a project with three files
- **THEN** row 2 reads `╭ Files 3/3 ` and dashes up to `┬ docs/guide.md ` and dashes to `╮`, and row 20 reads `╰ ⏎ open  ^s split  ^v vsplit  ^t tab ` and dashes up to `┴` and dashes to `╯`, the keys dim on the float

#### Scenario: The finder's joined frame has one │ between the list and the preview
- **WHEN** the same finder is open
- **THEN** every row between the corners holds one `│` in the column the boxes share

#### Scenario: A finder without a preview keeps its keys
- **WHEN** the screen is 80 columns wide
- **THEN** the list's bottom border holds the keys and its own corners

#### Scenario: The buffer and grep pickers have the finder's keys
- **WHEN** the user opens the buffer picker or the grep picker
- **THEN** the list's bottom border holds the same keys

#### Scenario: The finder's frame under option.icons ascii
- **WHEN** `option.icons ascii` is set and the finder opens on a 120-column screen
- **THEN** the corners and the joints are `+`, the edges `-` and `|`, and the keys stay in the bottom border

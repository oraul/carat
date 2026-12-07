## MODIFIED Requirements

### Requirement: Documentation markdown reads as plain text
The documentation SHALL be shown as plain text: heading markers, emphasis markers, inline code backticks, and link and image markup SHALL be taken out with their text kept; a list item's marker SHALL read as a bullet; a block quote's markers as bars; fenced code SHALL show its lines on the prose column, with no indent and without its fences; runs of blank lines SHALL read as one.

#### Scenario: Markup taken out
- **WHEN** the documentation is "# Title\n\nUse **`map`** or [each](#each).\n\n- one\n\n```ruby\nx = 1\n```"
- **THEN** the float shows "Title", "", "Use map or each.", "", "• one", "", "x = 1"

### Requirement: The popup stands below the word or above it
The popup SHALL be framed by a border drawn as option.winborder draws it, below the cursor's row with its top border on the row under it, its labels on the word's first column, or above the row, its bottom border on the row above the cursor's, when fewer rows are free below than the popup needs and more are free above. Its box SHALL end on the row rows - 3 at most, so it never covers the status bar or the command line, and its text rows are cut to the rows free.

#### Scenario: Above the word at the bottom of the screen
- **WHEN** the cursor is on the last text row and the popup opens
- **THEN** the popup's frame ends on the row above the cursor

### Requirement: A row shows the kind icon, the label, and the detail
Each row SHALL stand on the one inset of every list float: the border at b, the padding at b+1, the selected row's bar at b+2, a space, the icon of the candidate's kind (looked up by the name `kind_<kind>` in the icons option's set) at b+4, a space, the label at b+6 on the word's first column, and the detail or type aligned in a column on the right; b is the word's column less 6, and at least 1, where the label shifts right. The selected row SHALL be drawn in `PmenuSel` and the others in `Pmenu`, its bar in `PmenuMarkSel`, never touching the border; the detail SHALL be drawn dim, in `PmenuExtra`, and in its selected form on the selected row. A label or detail wider than its column SHALL be cut at a character boundary.

#### Scenario: A row's cells
- **WHEN** the popup shows "file_name" of kind "variable" with detail "String" with the ascii icons
- **THEN** its row reads "v file_name  String" from the kind letter and carries `PmenuSel` when selected

#### Scenario: The popup pads one column
- **WHEN** the popup shows under a typed word
- **THEN** the screen shows one padding column in `Pmenu` or `PmenuSel` on each side of the rows' text, inside the border, and each label under the typed word

#### Scenario: The popup keeps the inset
- **WHEN** the popup shows under a typed word at 80, 120, or 160 columns
- **THEN** the screen shows the border at the word's column less 6, the padding empty at b+1, the selected row's bar at b+2 with the cell at b+3 empty, the kind letter at b+4, and each label at b+6

#### Scenario: The frame stays on the screen
- **WHEN** the word's column less 6 is under 1
- **THEN** the border is on column 1 and the label stands to the right of the word's column

#### Scenario: The detail is dim
- **WHEN** a row has a detail
- **THEN** the detail's cells are drawn in `PmenuExtra`, and in `PmenuExtraSel` on the selected row, and the label and the kind letter keep the menu's groups

### Requirement: The selected item's documentation shows beside the popup
While the completion popup shows and its selected item has documentation, the editor SHALL show that documentation in a pane joined to the popup's right border: the two frames share that column, which turns into `┬` on the top row and `┴` on the bottom row, at the popup's rows and as tall as it, its text at the joint + 2, at most 60 columns wide with longer lines wrapped. The pane SHALL be drawn only when 24 cells fit between the joint and the last column but one, never on the popup's left, and SHALL follow the selection and the popup's place and close whenever the popup closes. An item without documentation SHALL show no pane.

#### Scenario: Documentation beside the selected item
- **WHEN** the source documents "final" as "Ends the block." and "fi" is typed in insert mode
- **THEN** the popup selects "final" and a pane joined on the popup's right shows "Ends the block." from the joint + 2, the joint a tee on its top and bottom rows

#### Scenario: The float follows the selection
- **WHEN** the pane shows "final"'s documentation and Ctrl-N selects "filter", which has none
- **THEN** no pane shows and the popup's right border is its own

#### Scenario: The float closes with the popup
- **WHEN** the pane shows and Esc, Enter, or a space is typed
- **THEN** no float shows

#### Scenario: No room on the right
- **WHEN** fewer than 24 cells fit between the popup's right border and the last column but one, as at 80 columns with the explorer open
- **THEN** no pane shows, on the right or on the popup's left

#### Scenario: Long documentation
- **WHEN** an item's documentation is one paragraph of 300 characters
- **THEN** the pane is at most 60 columns wide and shows the paragraph wrapped at word boundaries

## MODIFIED Requirements

### Requirement: The explorer is a built-in plugin enabled by default
The `explorer` plugin SHALL be compiled into the editor and enabled by the shipped configuration with the lines `plugin.explorer.enabled true`, `plugin.explorer.width 0` (the width rule below), `plugin.explorer.side left`, `plugin.explorer.show_hidden false`, and `plugin.explorer.ignore .git build tmp`. Its default binding SHALL be `<leader>e` in normal mode for `plugin.explorer.toggle`, given by the plugin, so a user binding of the same keys replaces it.

#### Scenario: Enabled with its options
- **WHEN** the editor starts with the shipped configuration
- **THEN** the explorer plugin is enabled and its `width` option reads "0"

#### Scenario: Disabled by the configuration
- **WHEN** a configuration line is "plugin.explorer.enabled false" and `<leader>e` is pressed
- **THEN** no tree window opens

### Requirement: The tree opens at clamp(cols - 87, 24, 36) cells
With no `plugin.explorer.width` above 0, the tree window SHALL open at clamp(cols - 87, 24, 36) cells plus the layout's 1-cell edge, so the file window keeps room for its code; a positive `plugin.explorer.width` SHALL win, and so SHALL a positive `option.layout.left_width` (or `right_width` at the right).

#### Scenario: The width follows the screen
- **WHEN** `<leader>e` is pressed at 80, 120, and 160 columns with no width set
- **THEN** the tree window is 24, 33, and 36 cells wide and the file window starts at columns 25, 34, and 37

#### Scenario: An explicit width wins
- **WHEN** the configuration sets `plugin.explorer.width 30` and `<leader>e` is pressed at 120 columns
- **THEN** the tree window is 30 cells wide

### Requirement: The cursor row is the explorer's marked row
The tree SHALL draw its cursor row, while the tree has the focus and the row holds an entry, as a list's selected row: the bar glyph in its first cell (col 0) in PmenuMarkSel, the selection fill over the whole panel row, the sidebar's edge cell included, and the label in PmenuLabelSel, bold, for a file, in PmenuSel, regular, for a folder. The icon and the git letter SHALL lose their colour to the label. An empty-folder sentence and a tree out of focus SHALL take no bar and no fill. The text of a tree line SHALL leave its marker column blank, and the current file's line SHALL be marked with `mark_scratch_row` only.

#### Scenario: The cursor row takes the bar, the fill, and a bold file label
- **WHEN** the tree is focused with its cursor on a file at 80, 120, and 160 columns
- **THEN** col 0 of the row is the bar in PmenuMarkSel, the cells to the edge cell are PmenuLabelSel on the sidebar layer, and the code window takes none of it

#### Scenario: A folder's label stays regular on the fill
- **WHEN** the cursor stands on a folder
- **THEN** the bar and the fill are the same, the label is in PmenuSel, and the edge cell holds that fill

#### Scenario: The cursor row and the current file are one row
- **WHEN** the cursor moves onto the current file
- **THEN** that row takes the bar, the fill, and the bold label, and the row the cursor left has none of them

### Requirement: The current file keeps only a bright name
While the cursor stands on another row, or the tree is out of focus, the row of the current file SHALL draw no bar, no fill, and no bold: the cells of its text in the plain group SHALL take SidebarProject, the head's bright group, the icon and the git letter keeping their colour. With the cursor on that row, the cursor row's rule SHALL apply.

#### Scenario: The current file keeps only a bright name
- **WHEN** the tree is open on b.rb and the cursor is on a.md, or the tree is out of focus
- **THEN** the cells of the name b.rb are SidebarProject on the sidebar layer, col 0 is blank, and no cell of the row holds a selection fill

### Requirement: The cursor row stays visible in light at 256 colors
In every light palette at 256 colors the selection fill of the cursor row SHALL differ from the sidebar's tone by at least two gray steps (20 or more on a channel, of the colors shown).

#### Scenario: The cursor row stays visible in light at 256 colors
- **WHEN** the tree's cursor row is drawn in carat-light, carat-blue, one_light, and light_plus at 256 colors
- **THEN** its fill and the sidebar's tone are 20 or more apart on a channel

## ADDED Requirements

### Requirement: A cut name ends in one shape

A name the tree cuts, with or without a git mark after it, SHALL end in the dim cut mark right after its last kept character, the blanks that cut left at its end trimmed first, and a mark SHALL stand in the last cell of its row after one blank.

#### Scenario: A name cut at a blank keeps no blank before the mark

- **WHEN** a name is cut where its last kept character is a blank
- **THEN** the row shows the name's kept text, the dim cut mark right after it, and no blank between them

#### Scenario: A long name with no git mark is cut

- **WHEN** a name is longer than the row
- **THEN** the row ends in the dim cut mark after the name's kept characters

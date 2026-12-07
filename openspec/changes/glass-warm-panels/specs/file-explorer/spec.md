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

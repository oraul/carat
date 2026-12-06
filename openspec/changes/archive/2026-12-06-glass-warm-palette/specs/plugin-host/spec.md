## MODIFIED Requirements

### Requirement: A plugin resolves highlight group names through the host
`syntax_group(name)` SHALL answer the id of a syntax group or a file-icon group by its name, or `Added`, `Removed`, or `Folded` (API 2.22), the groups of a diff's lines, as a successful response whose number is the id, and fail with `No highlight group named <name>` for any other name, the other UI groups included.

#### Scenario: Resolving a group
- **WHEN** a plugin asks for `String` while activating
- **THEN** the response succeeds and its number is the String group's id

#### Scenario: Resolving a file-icon group
- **WHEN** a plugin asks for `DevIconRb`
- **THEN** the response succeeds and its number is the DevIconRb group's id

### Requirement: A float span admits only the popup menu's five groups beside the token groups
A span's group SHALL be a syntax, file-icon, or markup group, `PmenuSel`, `PmenuMatch`, `PmenuMarkSel`, `PmenuLabelSel` (the last two from API 2.15), or `PmenuExtra` (from API 2.21); any other id SHALL fail with "No float group N". `syntax_group` SHALL resolve those five names, and `Added`, `Removed`, and `Folded` (from API 2.22, for a tokenizer's tokens, a float span in them failing with "No float group N"), and still refuse every other UI group's name, and a tokenizer's token in any of the five popup menu groups SHALL still be dropped, a token in `Added`, `Removed`, or `Folded` being kept.

#### Scenario: A tokenizer's diff groups are kept and a span in them refused
- **WHEN** a tokenizer resolves `Added`, `Removed`, and `Folded` with `syntax_group` and returns a token in each, and a plugin styles its float with a span in `Folded`
- **THEN** the three tokens are kept and drawn in their groups, and the span fails with "No float group N"

#### Scenario: Other UI groups are refused
- **WHEN** the plugin styles its float with a span in `Visual`, `PmenuMatchSel`, `Normal`, `MsgDim`, a negative id, or an id past the last group
- **THEN** each request fails with "No float group N" and the float keeps its previous style

#### Scenario: The popup menu groups resolve
- **WHEN** a plugin asks `syntax_group` for "PmenuSel", "PmenuMatch", "PmenuMarkSel", "PmenuLabelSel", "PmenuExtra", and "Visual"
- **THEN** the first five answer their group ids and "Visual" fails with "No highlight group named Visual"

#### Scenario: The selected row's mark and label groups style a span
- **WHEN** a plugin styles its float with its first row selected, a `PmenuMarkSel` span on its first cell and a `PmenuLabelSel` span on the rest of the row
- **THEN** the request succeeds, the first cell is in `PmenuMarkSel`, the rest of the row's text in `PmenuLabelSel`, and the row's padding in `PmenuSel`

#### Scenario: A PmenuExtra span is drawn dim
- **WHEN** a plugin styles its float with a `PmenuExtra` span over three cells of a row
- **THEN** the request succeeds and those cells are in `PmenuExtra`

### Requirement: A plugin gives its float a footer
The request `set_float_footer(window, text)` (API 2.21) SHALL give one of the plugin's floats, 0 for the current window, the text of its bottom edge: drawn dim from the cell after the left corner with a blank on each side, cut to fit between the corners, in the title's group under `NO_COLOR`; `""` SHALL remove it. A refill (`set_float_lines`) SHALL keep it, and a float with no edge SHALL draw none. The request SHALL fail with "No float N" for another plugin's float or an id no float has.

#### Scenario: A footer sits in the bottom border
- **WHEN** a plugin opens a bordered float 20 columns wide titled "doc" and sets its footer to `^s split`
- **THEN** its bottom edge reads `╰ ^s split ────────────╯`, the footer and its blanks drawn dim on the float, and its top edge is unchanged

#### Scenario: A footer survives a refill and an empty one removes it
- **WHEN** the plugin refills the float's lines and then sets its footer to `""`
- **THEN** the footer shows after the refill and the bottom edge is plain after the empty footer

#### Scenario: A long footer is cut at the corner
- **WHEN** the plugin sets a footer longer than the room between the corners of a float 6 columns wide
- **THEN** the corners, a blank on each side, and as much of the footer as fits show

#### Scenario: A footer in ASCII and under NO_COLOR
- **WHEN** `option.icons ascii` is set, or `NO_COLOR`, and the plugin sets a footer
- **THEN** the footer sits in the ASCII border, and under `NO_COLOR` in the title's group

#### Scenario: A bad footer request is refused
- **WHEN** the plugin sets the footer of an id no float has, or another plugin sets it
- **THEN** each request fails with "No float N"

#### Scenario: The plugin API is 2.21
- **WHEN** the host's API version is read
- **THEN** it is 2.22, which holds 2.21's footer and adds the diff groups, and a plugin written against an older 2.x still loads

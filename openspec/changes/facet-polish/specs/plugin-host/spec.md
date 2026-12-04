## ADDED Requirements

### Requirement: A plugin gives its float a footer
The request `set_float_footer(window, text)` (API 2.19) SHALL give one of the plugin's floats, 0 for the current window, the text of its bottom edge: drawn dim from the cell after the left corner with a blank on each side, cut to fit between the corners, in the title's group under `NO_COLOR`; `""` SHALL remove it. A refill (`set_float_lines`) SHALL keep it, and a float with no edge SHALL draw none. The request SHALL fail with "No float N" for another plugin's float or an id no float has.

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

#### Scenario: The plugin API is 2.19
- **WHEN** the host's API version is read
- **THEN** it is 2.19, and a plugin written against an older 2.x still loads

## MODIFIED Requirements

### Requirement: Guides only in file windows
Guides SHALL be drawn only in windows showing a file buffer: a plugin's buffer (the explorer, a pick list), a float, and the start screen SHALL show none, and no guide SHALL be drawn on a cell a visual selection covers, the guides outside the selection staying and the guides returning on the next frame after the mode ends.

#### Scenario: A plugin's window
- **WHEN** a window shows an indented buffer that a plugin owns
- **THEN** its leading whitespace is blank

#### Scenario: A float
- **WHEN** a float shows indented lines over a file window
- **THEN** the float's rows show no guide

#### Scenario: A visual selection
- **WHEN** rows of an indented buffer are selected in a visual mode
- **THEN** their selected cells hold no guide glyph, the guides before the selection's first column and in the other rows stay, and the next frame after the mode ends draws them again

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

### Requirement: The guides option
`option.indentguides` SHALL take `true`, `false`, or `scope`, off in fresh options and `scope` in the shipped configuration, and a line with another value SHALL be reported as `file:line: option.indentguides takes true, false, or scope`, keeping the value before it. With the option off no guide is drawn, with `true` every guide of the indentation is drawn, and with `scope` only the guide of the cursor's block is drawn, in `IblScope` as the solid scope glyph, so a file window shows no other guide and a window that is not the current one shows none.

#### Scenario: Off draws none
- **WHEN** `option.indentguides false` is set and an indented line is shown
- **THEN** its leading whitespace is blank

#### Scenario: True draws every guide
- **WHEN** `option.indentguides true` is set and an indented block is shown
- **THEN** every guide is drawn, the cursor's block in `IblScope` and the others in `IblIndent`, as before

#### Scenario: Scope draws the cursor's block alone
- **WHEN** `option.indentguides scope` is set, the cursor is in a block indented by four spaces, and the lines beside it are indented too
- **THEN** only the guide of the cursor's block is drawn, in `IblScope`, over the rows of the block, and no `IblIndent` guide is drawn on any row

#### Scenario: The shipped configuration draws the block's guide
- **WHEN** the editor starts with the shipped configuration only
- **THEN** `option.indentguides` is `scope` and the guide character is `┊`

#### Scenario: A value that is not a guide setting
- **WHEN** a configuration line reads `option.indentguides yes`
- **THEN** the problem `file:line: option.indentguides takes true, false, or scope` is reported and the guides keep their earlier setting

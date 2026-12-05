## ADDED Requirements

### Requirement: A group underlines the code of a diagnostic
The group table SHALL hold `DiagnosticUnderline` after `TabLineName`, before the syntax groups: the theme's text color on the terminal's own background, underlined at every depth, so the code of an error or a warning on another line is underlined without a color of its own; a plugin token SHALL NOT carry it.

#### Scenario: The group is a UI group
- **WHEN** the group named `DiagnosticUnderline` is looked up
- **THEN** it is a UI group, not one a plugin token may carry, drawn with the underline attribute (`editor_lsp`)

### Requirement: The start screen's gem has two seam groups
The editor SHALL know the UI groups `StartGemLeft` and `StartGemRight`, after `DiagnosticUnderline` and before the syntax groups, colored in every palette as `Function` on `Keyword` and `Keyword` on `Function`, for the start screen's half-block cells where the crown meets the pavilion; they carry no text, so no contrast rule holds them, and a plugin cannot use them for tokens.

#### Scenario: The gem's seam groups
- **WHEN** the group table is read
- **THEN** its UI groups end with `StartGemLeft` and `StartGemRight` before `Comment`, and a plugin token naming either is refused

### Requirement: The sidebar head has its own three groups
The editor SHALL know the UI groups `SidebarProject`, `SidebarDot`, and `SidebarBranch`, after `StartGemRight` and before the syntax groups, colored in every palette as the text color, the faint color, and the dim color, none with a background of its own, for the sidebar's head and the titles of a slot's views (the shown one in `SidebarProject`, the others in `SidebarBranch`); the dot is a decoration held to 3:1, the other two to 4.5:1, as the contrast rules hold every group, and a plugin token SHALL NOT carry any of them.

#### Scenario: The sidebar head's groups
- **WHEN** the group table is read
- **THEN** its UI groups end with `SidebarProject`, `SidebarDot`, and `SidebarBranch` before `Comment`, none has a background, and a plugin token naming one is refused

## MODIFIED Requirements

### Requirement: Each sign is drawn in the group of its kind
A sign SHALL be drawn in the highlight group of its icon: `error` in `DiagnosticError`, `warning` in `DiagnosticWarn`, `info` in `DiagnosticInfo`, `hint` in `DiagnosticHint`, `git_added` in `Added`, `git_changed` in `Changed`, `git_deleted` and `git_topdelete` in `Removed`, and any other icon in `SignColumn`; a diagnostic sign SHALL take the group of its severity, and empty sign cells stay in `SignColumn`.

#### Scenario: Diagnostic signs are red and yellow
- **WHEN** an error sign is on row 0 and a warning sign on row 1, with carat-dark and with carat-light
- **THEN** the frame draws the error glyph in `DiagnosticError`, written in the palette's red, and the warning glyph in `DiagnosticWarn`, written in its yellow

#### Scenario: Git signs are green and cyan
- **WHEN** the git signs plugin marks row 0 added and row 1 changed, with carat-dark and with carat-light
- **THEN** the frame draws the added glyph in `Added`, written in the palette's green, and the changed glyph in `Changed`, written in its cyan

#### Scenario: A sign of another icon keeps the sign column's group
- **WHEN** a plugin places a sign with the icon `ruby`
- **THEN** its glyph is drawn in `SignColumn`

#### Scenario: A diagnostic sign takes its severity's group
- **WHEN** a language server publishes an error on row 0 and a warning on row 1
- **THEN** the sign of row 0 is in `DiagnosticError` and that of row 1 in `DiagnosticWarn`

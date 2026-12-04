## ADDED Requirements

### Requirement: A group underlines the code of a diagnostic
The group table SHALL hold `DiagnosticUnderline` after `TabLineName`, before the syntax groups: the theme's text color on the terminal's own background, underlined at every depth, so the code of an error or a warning on another line is underlined without a color of its own; a plugin token SHALL NOT carry it.

#### Scenario: The group is a UI group
- **WHEN** the group named `DiagnosticUnderline` is looked up
- **THEN** it is a UI group, not one a plugin token may carry, drawn with the underline attribute (`editor_lsp`)

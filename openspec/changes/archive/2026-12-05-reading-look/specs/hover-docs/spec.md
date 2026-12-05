## ADDED Requirements

### Requirement: Documentation floats draw tables bordered
A Markdown table in a hover answer or in an item's completion documentation SHALL be drawn in the float as columns inside borders from the icon set, the header parted from the body by a rule, exactly as the documentation floats drew it before the reading view took a surface of its own: the float surface keeps its bordered tables and its indented code. A table the float cannot fit SHALL be drawn as records, as the reading view does, and never as its source lines.

#### Scenario: A table in a hover float
- **WHEN** a hover answer holds a two-column table and the float shows
- **THEN** the float's rows hold the table inside borders, its header parted from its body by a rule, no row wider than the float's text

#### Scenario: A table in the completion documentation
- **WHEN** the selected completion item's documentation holds a two-column table
- **THEN** the documentation float's rows draw it the same way

#### Scenario: A table the float cannot fit
- **WHEN** a hover answer holds a three-column table and the float's text is 15 columns wide
- **THEN** each body row is drawn as records of a header and a value, and no source line shows

### Requirement: A short fence name is highlighted as its filetype
A fence named by a short name SHALL be highlighted as its filetype: a name that no plugin tokenizes as it stands, but that the filetype table resolves as an extension (`rb` for `ruby`), SHALL be tokenized by the plugin of the type it resolves to, in the documentation floats and the reading view alike.

#### Scenario: A short fence name is highlighted
- **WHEN** a hover answer holds a fenced block opened by "```rb" with the line "# note" and the Ruby plugin is enabled
- **THEN** the float draws "note" in the `Comment` group, as it does for a block fenced "```ruby"


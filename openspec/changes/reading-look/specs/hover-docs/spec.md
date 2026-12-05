## ADDED Requirements

### Requirement: Documentation floats draw tables bordered
A Markdown table in a hover answer or in an item's completion documentation SHALL be drawn in the float as columns inside borders from the icon set, the header parted from the body by a rule, exactly as the documentation floats drew it before the reading view took a surface of its own: the float surface keeps its bordered tables and its indented code.

#### Scenario: A table in a hover float
- **WHEN** a hover answer holds a two-column table and the float shows
- **THEN** the float's rows hold the table inside borders, its header parted from its body by a rule, no row wider than the float's text

#### Scenario: A table in the completion documentation
- **WHEN** the selected completion item's documentation holds a two-column table
- **THEN** the documentation float's rows draw it the same way

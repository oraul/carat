## MODIFIED Requirements

### Requirement: Documentation markdown reads as plain text
The documentation SHALL be shown as plain text: heading markers, emphasis markers, inline code backticks, and link and image markup SHALL be taken out with their text kept; a list item's marker SHALL read as a bullet; a block quote's markers as bars; fenced code SHALL show its lines on the prose column, with no indent and without its fences; runs of blank lines SHALL read as one.

#### Scenario: Markup taken out
- **WHEN** the documentation is "# Title\n\nUse **`map`** or [each](#each).\n\n- one\n\n```ruby\nx = 1\n```"
- **THEN** the float shows "Title", "", "Use map or each.", "", "• one", "", "x = 1"

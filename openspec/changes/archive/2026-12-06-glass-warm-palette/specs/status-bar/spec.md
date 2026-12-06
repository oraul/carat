## MODIFIED Requirements

### Requirement: The lsp slot names the state
The `lsp` slot SHALL show the server's name alone, in `StatusLineDim`, while it is ready, stopped, or in an untrusted directory, the name and after a space a dim ellipsis (`…`, `...` under `option.icons ascii`) while it is starting or indexing, and, after a crash, the `error` icon of the icon set and a space before the name, both in `StatusLineLspError` (bold red), with a space and "crashed :LspRestart" after it in the same group; in an untrusted directory it SHALL add a space and "untrusted :LspStart". No coloured dot SHALL be drawn in any state, so the states differ by glyph and text at every color depth and under `NO_COLOR`; the words "starting", "indexing", and "stopped" and the percent SHALL NOT be drawn; the progress segment shows the percent. The slot's width SHALL follow, two cells more only while it is in error.

#### Scenario: The slot names the state
- **WHEN** the server "ruby-lsp" is ready, indexing at 42 percent, stopped, crashed, and untrusted
- **THEN** the slot reads " ruby-lsp " for ready and stopped, " ruby-lsp … " for indexing, " ✖ ruby-lsp crashed :LspRestart " for the crash, and " ruby-lsp untrusted :LspStart " for the other, and under `option.icons ascii` " ruby-lsp ... " and " X ruby-lsp crashed :LspRestart " for the starting and the crashed server

#### Scenario: Only an error is told by color and glyph
- **WHEN** the slot is drawn for each state
- **THEN** the name and the ellipsis are in `StatusLineDim`, the crash's glyph, name, and hint are in `StatusLineLspError`, and no cell takes `StatusLineLspReady` or `StatusLineLspStarting`

#### Scenario: NO_COLOR keeps the states apart
- **WHEN** the slot is drawn for a ready, a starting, and a crashed server with `NO_COLOR` set
- **THEN** the three rows differ, by the ellipsis and by the glyph before the name

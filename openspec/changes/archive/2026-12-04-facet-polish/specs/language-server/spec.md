## MODIFIED Requirements

### Requirement: A diagnostic message is one bounded line
A diagnostic message SHALL be drawn with each line feed, carriage return, and tab turned into a space, every other control character removed, at most 500 bytes, and cut at the window's right edge with `…`.

#### Scenario: A message of two lines
- **WHEN** the server publishes the message "expected end\nfound EOF" with an escape sequence after it
- **THEN** the cursor line shows "expected end found EOF" followed by the sequence without its escape character, after its code (`editor_lsp`)

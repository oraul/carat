## ADDED Requirements

### Requirement: A key typed while the terminal's reply is held reaches the editor
While the start of the terminal's background reply is held for its rest, a key typed SHALL reach the editor at once and SHALL NOT be joined to the reply: a byte the answer can never hold (anything outside the answer's own characters) ends the held start as cut short, and the editor takes it and the bytes after it as keys.

#### Scenario: A key typed while the reply start is held is not joined to it
- **WHEN** the start of the reply is held and a key the answer cannot hold is typed
- **THEN** the key is answered by the read at once and the reply is not parsed with it

## ADDED Requirements

### Requirement: Keys read straight after a paste's end mark are dropped
The decoder SHALL drop every key read in the same feed straight after the end mark of a bracketed paste, so a terminal that passes the mark through inside clipboard text cannot have the bytes of that read after it run as typed keys; a later read decodes as usual.

#### Scenario: Bytes after a mid-paste end mark
- **WHEN** a paste whose text holds the end mark arrives followed, in the same read, by Escape and ":w!" and Enter
- **THEN** the keys after the mark are dropped, none is run as a key

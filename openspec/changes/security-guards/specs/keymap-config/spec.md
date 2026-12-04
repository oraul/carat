## ADDED Requirements

### Requirement: A lone prefix of a configured binding times out
In a grammar mode, a key sequence that is only the prefix of a binding set by the user's or a project's configuration SHALL wait for the rest of the sequence no longer than `timeoutlen`, then be dropped as an unbound sequence; the built-in multi-key commands keep waiting without a limit.

#### Scenario: A configured prefix with nothing bound at its own
- **WHEN** the user binds `<leader>x` in normal mode and presses `<leader>` alone
- **THEN** the editor leaves the pending state after `timeoutlen` milliseconds

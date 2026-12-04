## ADDED Requirements

### Requirement: A lone prefix of a configured binding times out
In a grammar mode, a key sequence that is only the prefix of bindings set by the user's or a project's configuration, and of no shipped default or plugin binding, SHALL wait for the rest of the sequence no longer than `timeoutlen`, then be dropped as an unbound sequence, unless the key hints open first: they open after `option.keyhints.delay`, and the keys then wait for the next key as a shipped prefix does. The built-in multi-key commands keep waiting without a limit.

#### Scenario: A configured prefix with nothing bound at its own
- **WHEN** the user binds `Qx` in normal mode, turns the key hints off with `option.keyhints.delay 0`, and presses `Q` alone
- **THEN** the editor leaves the pending state after `timeoutlen` milliseconds

#### Scenario: A configured prefix whose hints open
- **WHEN** the user binds `Qx` in normal mode and presses `Q` alone with the default key hints delay
- **THEN** the hints open before `timeoutlen` and the editor keeps waiting for the next key

## ADDED Requirements

### Requirement: A broken sequence fires its longest bound prefix
When the keys pressed so far match no binding and are a prefix of none, whether a key broke them or timeoutlen ended the wait, and a proper prefix of them is bound, the editor SHALL dispatch the binding of the longest such prefix and handle the keys after it again as keys, as Vim does; with no prefix bound the keys are dropped as an unbound sequence is. The binding a timeout fires SHALL be followed as a typed key is.

#### Scenario: A key that breaks a sequence keeps the bound prefix
- **WHEN** "a" and "ajk" are bound in normal mode, and "a", "j", "Q" are pressed
- **THEN** the action bound to "a" runs, "j" runs again as a key, and "Q" is unbound

#### Scenario: A timeout at broken keys fires the bound prefix
- **WHEN** "<C-q>" is bound in insert mode to close the completion popup and "<C-q><Down><Down>" is bound, the popup shows, "<C-q>" and "<Down>" are pressed, and timeoutlen passes
- **THEN** the popup closes and "<Down>" runs again as a key

### Requirement: A keymap.completion line binds one key
The completion layer SHALL be asked for a single key, so a `keymap.completion` line of more than one key SHALL be reported as `file:line: a completion binding takes one key` and not bound.

#### Scenario: A two-key completion line is reported
- **WHEN** the configuration holds `keymap.completion ab completion.next`
- **THEN** the problem names the file and line, and "a" is unbound in the completion layer

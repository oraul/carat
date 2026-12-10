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

### Requirement: A plugin cannot set keymap.pick or keymap.reading
Only the configuration's `keymap.pick` and `keymap.reading` lines SHALL bind in the scope of a pick list or a reading view, so a plugin's such line SHALL be reported as `a plugin cannot set keymap.pick` (or `keymap.reading`) as a `keymap.leader` line of a plugin is, and not accepted without effect.

#### Scenario: A plugin's keymap.pick line is reported
- **WHEN** a plugin's defaults hold `keymap.pick x plugin.probe.go`
- **THEN** the plugin's errors name the line and say a plugin cannot set keymap.pick

### Requirement: A scoped line binds only a known action
A `keymap.pick` or `keymap.reading` line whose action name is not known SHALL be reported as an unknown action and SHALL NOT be bound in the scope's keymap.

#### Scenario: An unknown pick action is unbound
- **WHEN** the configuration holds `keymap.pick zq foo.bar` and `foo.bar` is no action
- **THEN** the problem names the file and line, and "zq" is unbound in the pick list's keymap

### Requirement: A key sequence value is checked at load
A keymap value that is no action name SHALL be parsed with the leader when its line is applied: an unknown key name SHALL be reported as `file:line: unknown key <Name>` and the line not bound, and a good sequence SHALL be stored with `<leader>` expanded, so it replays as typed.

#### Scenario: A sequence with an unknown name is reported at load
- **WHEN** the configuration holds `keymap.normal y <Nope>w`
- **THEN** the problem names the file and line, and "y" is unbound

#### Scenario: A sequence with the leader is expanded
- **WHEN** the leader is Space and the configuration holds `keymap.normal x <leader>w`
- **THEN** "x" replays the keys Space and w

#### Scenario: A sequence with an Alt of less-than is stored as it replays
- **WHEN** the configuration holds `keymap.normal x <A-<>`
- **THEN** the stored sequence parses back to the Alt of less-than, and "x" replays it

### Requirement: The leader is one key
A `keymap.leader` line SHALL name exactly one key: a word that spells two or more keys SHALL be reported as `file:line: keymap.leader takes one key` and skipped, so the leader stays as it was.

#### Scenario: A leader of two keys is reported
- **WHEN** the configuration holds `keymap.leader ab`
- **THEN** the problem names the file and line, and the leader is the backslash

### Requirement: A group name goes with its plugin
A name a plugin's `keymap.group` line gave a prefix SHALL be dropped when the plugin is removed, and a name the configuration gave SHALL stay.

#### Scenario: A disabled plugin's group name is gone
- **WHEN** a plugin names the prefix "<leader>x" and the plugin is removed
- **THEN** the key hints of "<leader>x" show no title from the plugin

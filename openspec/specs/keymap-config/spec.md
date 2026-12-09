# keymap-config Specification

## Purpose
Key bindings come only from JSON configuration: one map per mode from a key sequence in Vim notation to an action name or a key sequence to replay. The keymap decides, key by key, whether a sequence is complete, still a prefix, or unbound, and the editor waits a bounded time on an ambiguous prefix.

## Requirements

### Requirement: Bindings are loaded from the configuration per mode
Key bindings SHALL come from every enabled plugin's manifest defaults and then from the `keymap.<mode> <keys> <action>` lines of the configuration files in load order, so a later binding of the same keys replaces an earlier one, `none` removes it, and no binding comes from anywhere else. Keys in Vim notation SHALL bind what they denote, <leader> being the last `keymap.leader` value or a backslash. An action name is dotted segments; any other value is keys to replay.

#### Scenario: Default normal-mode binding
- **WHEN** the default configuration is loaded and the key "j" is pressed in normal mode
- **THEN** the action "cursor.down" is selected

#### Scenario: Leader binding
- **WHEN** the default configuration is loaded, which sets "keymap.leader <Space>", and the keys Space, "w", "s" are pressed in normal mode
- **THEN** the action "window.split" is selected, and Space then "w" alone is a prefix

#### Scenario: Insert-mode binding
- **WHEN** the default configuration is loaded and Escape is pressed in insert mode
- **THEN** the action "mode.normal" is selected

#### Scenario: Plugin default binding
- **WHEN** the hello plugin is enabled and Space, "h", "h" are pressed in normal mode
- **THEN** the action "plugin.hello.greet" is selected

#### Scenario: Configuration wins over a plugin
- **WHEN** a configuration line is "keymap.normal <leader>hh cursor.down" and the hello plugin is enabled
- **THEN** Space, "h", "h" select "cursor.down"

#### Scenario: Configuration unbinds a plugin key
- **WHEN** a configuration line is "keymap.normal <leader>hh none" and the hello plugin is enabled
- **THEN** Space, "h", "h" are unbound

#### Scenario: A later line rebinds
- **WHEN** the user file binds "Q" in normal mode to "cursor.down" and the project file binds it to "none"
- **THEN** "Q" is unbound

### Requirement: A multi-key binding waits for the rest of its sequence
When the keys pressed so far are a proper prefix of a bound sequence and not themselves bound, the editor SHALL wait for the next key without dispatching anything. In normal, operator-pending, and the visual modes the wait SHALL have no time limit, as Neovim's built-in commands have none; in insert and command-line modes the keys SHALL be resolved after "timeoutlen" as an unbound sequence.

#### Scenario: Prefix of gg
- **WHEN** "g" is pressed in normal mode with the default configuration
- **THEN** no action is dispatched and the editor is waiting for a second key

#### Scenario: Completing gg
- **WHEN** "g" then "g" are pressed in normal mode
- **THEN** the action "cursor.buffer_start" is dispatched once

#### Scenario: The wait outlasts timeoutlen
- **WHEN** "g" is pressed in normal mode on the last line, more than timeoutlen passes, and "g" is pressed
- **THEN** the cursor goes to the first line

#### Scenario: A key that continues nothing drops the prefix
- **WHEN** "g" is pressed in normal mode, more than timeoutlen passes, and Escape is pressed
- **THEN** nothing is pending and the buffer and cursor are unchanged

#### Scenario: Insert mode resolves after timeoutlen
- **WHEN** the configuration binds "jk" in insert mode, "j" is pressed in insert mode, and timeoutlen passes
- **THEN** "j" is inserted at the cursor

### Requirement: An ambiguous prefix resolves after timeoutlen
When the keys pressed so far are bound and are also a prefix of a longer binding, the editor SHALL wait up to "timeoutlen" milliseconds for the next key; if none arrives in that time it SHALL dispatch the shorter binding.

#### Scenario: Shorter binding fires on timeout
- **WHEN** the configuration binds "a" to one action and "ab" to another, "a" is pressed, and timeoutlen passes
- **THEN** the action bound to "a" is dispatched

#### Scenario: Longer binding fires when completed in time
- **WHEN** the configuration binds "a" and "ab", and "a" then "b" are pressed within timeoutlen
- **THEN** only the action bound to "ab" is dispatched

### Requirement: An unbound sequence is dropped
When the keys pressed so far match no binding and are a prefix of none, the editor SHALL discard them; in insert mode and command-line mode the printable keys among them SHALL be inserted as text instead.

#### Scenario: Unbound key in normal mode
- **WHEN** "Q" is pressed in normal mode with the default configuration
- **THEN** nothing is dispatched and the buffer and cursor are unchanged

#### Scenario: Printable key in insert mode
- **WHEN** "z" is pressed in insert mode
- **THEN** "z" is inserted at the cursor

### Requirement: A binding may replay a key sequence
A binding whose value is a key sequence in Vim notation rather than an action name SHALL replay those keys through the keymap of the current mode as if typed. Replay SHALL stop after 100 nested replays so a self-referencing binding cannot loop forever.

#### Scenario: Leader w writes the file
- **WHEN** the user file holds "keymap.normal <leader>w :w<CR>", as the old default did, and Space then "w" are pressed in normal mode on a buffer with a path
- **THEN** the file is written exactly as if ":w" and Enter had been typed

### Requirement: Malformed bindings are reported and skipped
A keymap line that names an unknown mode, does not have exactly keys and an action, or whose key notation cannot be parsed SHALL be reported as `file:line: message` and skipped, and the rest of the configuration SHALL still load.

#### Scenario: One bad key among good ones
- **WHEN** the project file's first line binds "<Nope>" in normal mode and its second line binds "j"
- **THEN** ".caratrc:1: unknown key <Nope>" is reported and "j" is bound

#### Scenario: Unknown mode
- **WHEN** the project file's first line is "keymap.command x cursor.down"
- **THEN** ".caratrc:1: unknown mode command" is reported

#### Scenario: Missing action
- **WHEN** the project file's first line is "keymap.normal x"
- **THEN** ".caratrc:1: keymap.normal takes keys and an action" is reported

### Requirement: Unknown action names are reported when the configuration loads
When the configuration is loaded, a binding whose value is an action name that neither the editor nor a registered plugin declares SHALL be reported as `file:line: unknown action NAME` and SHALL not be added, while every other binding still loads. After startup the message row SHALL show the first report as an error, with the number of further reports.

#### Scenario: Unknown action in a binding
- **WHEN** the project file's first line is "keymap.normal zq foo.bar" and the editor starts on "a.txt"
- **THEN** the message row shows ".caratrc:1: unknown action foo.bar" as an error, and pressing "z", "q" does nothing

#### Scenario: Several unknown actions
- **WHEN** the project file binds "zq" in normal mode to "foo.bar" on line 1 and "zw" in insert mode to "foo.baz" on line 2
- **THEN** both are reported and the message row shows ".caratrc:1: unknown action foo.bar (and 1 more)"

#### Scenario: A plugin action is known
- **WHEN** a configuration line binds "zh" in normal mode to "plugin.hello.greet" and the hello plugin is registered
- **THEN** nothing is reported and "z", "h" greets

#### Scenario: The default configuration is clean
- **WHEN** the editor starts with the default configuration
- **THEN** no configuration problem is reported

### Requirement: A keymap value with an illegal byte never stops the editor
Deciding whether a keymap value names an action SHALL read its bytes and SHALL never fail, whatever bytes the value holds, when the configuration loads, when a plugin's bindings are checked, and when a bound key is pressed. A value holding a byte outside a well-formed UTF-8 sequence is not an action name.

#### Scenario: Illegal byte in a trusted binding
- **WHEN** the user file binds "x" in normal mode to "a" followed by the byte FF and ".b", and the editor starts on "a.txt"
- **THEN** the editor starts, the message row shows "~/.config/carat/caratrc:1: illegal byte" as an error, and the rest of the configuration loads

#### Scenario: Illegal byte asked of the action check
- **WHEN** the value "plugin." followed by the byte FF is checked as an action name
- **THEN** it is not an action name and nothing is raised

### Requirement: A binding of more than 64 keys is reported and skipped
A keymap line whose key notation reads as more than 64 keys SHALL be reported as `file:line: more than 64 keys` and skipped, in any configuration file and in a plugin's default bindings, while every other line still loads. A binding of exactly 64 keys SHALL still be bound, and removing a plugin's bindings SHALL never fail on a long binding.

#### Scenario: A binding one key too long
- **WHEN** the project file's first line binds a sequence of 65 "j" keys in normal mode to "cursor.down"
- **THEN** ".caratrc:1: more than 64 keys" is reported and the sequence is not bound

#### Scenario: A binding at the limit
- **WHEN** the project file's first line binds a sequence of 64 "j" keys in normal mode to "cursor.down"
- **THEN** nothing is reported and the 64 keys are bound to "cursor.down"

#### Scenario: A plugin's long binding
- **WHEN** a plugin's default bindings hold a line of 65 keys and a line of 64, and the plugin's bindings are then removed
- **THEN** the long line is recorded as an error of the plugin's bindings and is not bound, and the removal drops the 64-key binding

### Requirement: Every core action carries a short description
Every action the editor's core registers SHALL carry a description of 1 to 32 characters saying what it does, for the key hints to show beside its keys; an action name no core handler registers SHALL have the empty description, a plugin's actions keeping the descriptions of their manifest.

#### Scenario: A window action is described
- **WHEN** the editor starts with the default configuration
- **THEN** "window.split" is described as "Split window" and "file.save" as "Save file"

#### Scenario: Every core action is described
- **WHEN** the editor starts with the default configuration
- **THEN** every registered core action has a description of 1 to 32 characters, and an unregistered name has the empty description

### Requirement: Unbinding with none leaves no empty prefix
A `none` line SHALL remove the binding of its keys and leave no prefix that leads to no binding, so the shorter keys keep their own binding and dispatch at once; keys that were never bound SHALL stay unbound, and longer bindings that begin with the unbound keys SHALL stay.

#### Scenario: A two-key none unbinding leaves no prefix
- **WHEN** the configuration binds "x" in normal mode, then has the line "keymap.normal xy none"
- **THEN** "x" matches its own binding and is not a prefix, and "xy" is unbound

#### Scenario: A none unbinding keeps the longer bindings
- **WHEN** the configuration binds "xyz" in normal mode, then has the line "keymap.normal xy none"
- **THEN** "xy" is a prefix and "xyz" still matches

### Requirement: A binding resolved by timeoutlen is followed as a typed key
When timeoutlen resolves the pending keys, the editor SHALL follow the result as it follows a typed key: the completion menu, the documentation float, the definition float, the signature help, the palette, and a plugin prompt each update or close as they would after the same action typed in full.

#### Scenario: A timeoutlen binding closes the hover
- **WHEN** the documentation float shows, a binding that moves the cursor is also a prefix of a longer binding, its keys are typed, and timeoutlen passes
- **THEN** the cursor moves and the documentation float is closed

### Requirement: A lone prefix of a configured binding times out
In a grammar mode, a key sequence that is only the prefix of bindings set by the user's or a project's configuration, and of no shipped default or plugin binding, SHALL wait for the rest of the sequence no longer than `timeoutlen`, then be dropped as an unbound sequence, unless the key hints open first: they open after `option.keyhints.delay`, and the keys then wait for the next key as a shipped prefix does. The built-in multi-key commands keep waiting without a limit.

#### Scenario: A configured prefix with nothing bound at its own
- **WHEN** the user binds `Qx` in normal mode, turns the key hints off with `option.keyhints.delay 0`, and presses `Q` alone
- **THEN** the editor leaves the pending state after `timeoutlen` milliseconds

#### Scenario: A configured prefix whose hints open
- **WHEN** the user binds `Qx` in normal mode and presses `Q` alone with the default key hints delay
- **THEN** the hints open before `timeoutlen` and the editor keeps waiting for the next key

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

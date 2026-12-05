## REMOVED Requirements

### Requirement: A waiting prefix shows the next keys
**Reason**: The hints dock above the status bar, not in a centered bottom panel; the requirement is added again below with the docked scenarios (docs/design.md section 7).

## ADDED Requirements

### Requirement: A waiting prefix shows the next keys in a docked panel
In normal, visual, and operator-pending mode, when the keys typed so far begin a longer binding of the mode's keymap and are not bound themselves, and no key arrives for `option.keyhints.delay` milliseconds, the editor SHALL show a bordered float docked across the bottom of the editor above the status bar, as wide as the text room of the screen, titled on the left with the keys as the screen draws them (`␣` for the space, `⏎` for Enter, `^W` for Ctrl-W) and the prefix's group name, with `⌫ back Esc close` in its bottom border, and one entry per key that may follow, in the keymap's order. The float is not modal: it SHALL NOT dim the screen behind it.

#### Scenario: Leader hints
- **WHEN** the default configuration is loaded on "a.txt" in a 24-row terminal, Space is typed, and the delay passes with no key
- **THEN** the float is titled "␣ leader" and shows entries such as "w  +windows", "q  +quit", "f  +files", "b  +buffers", and "d  +docs"

#### Scenario: Group hints list actions
- **WHEN** Space and "w" are typed and the delay passes
- **THEN** the float is titled "␣w windows" and lists "s  Split window" and "v  Split window vertically" among the window keys, with the descriptions the actions are registered with

#### Scenario: No hint before the delay
- **WHEN** Space is typed and the next key arrives before the delay passed
- **THEN** no float ever shows

#### Scenario: The hints dock above the status bar
- **WHEN** Space is typed on an 80 by 24 screen and the delay passes, then the screen is resized to 60 columns
- **THEN** the hints box spans columns 1 to 78 with its bottom border on row 21, the row above the status bar, and after the resize it spans columns 1 to 58 on the same row

#### Scenario: The footer names the keys that leave
- **WHEN** the leader hints show
- **THEN** the bottom border reads `⌫ back Esc close` in the dim group

## MODIFIED Requirements

### Requirement: Each hint row names what its key does
Each hint entry SHALL show the key as the screen draws it (`^S` for Ctrl-S), then the description of the action it runs, a plus and the group name of a key that begins more bindings, or the replayed keys of a key-sequence binding. The entries SHALL run down up to four columns, fewer when the widest entry does not fit that many in the text room, and as many as the room above the status bar needs; what does not fit SHALL be left out. The text of an entry that begins more bindings, its plus and name, SHALL be drawn in `PmenuMatch`, sapphire; an action's entry SHALL be drawn plain; under `NO_COLOR` every entry is plain.

#### Scenario: A group without a name
- **WHEN** the configuration binds `<leader>xa` to `cursor.up` and `<leader>xb` to `cursor.down` with no group line for `<leader>x`, Space is typed, and the delay passes
- **THEN** the leader hints show "x  +cursor"

#### Scenario: Ctrl-W in columns
- **WHEN** `<C-w>` is typed in a 12-row terminal and the delay passes
- **THEN** the float is titled "^W window" and lists the `<C-w>` keys as "^S  Split window" and the like, in more than one column

#### Scenario: Four columns with the prefixes in sapphire
- **WHEN** nine groups `a` to `i` are bound under `<leader>x`, named "group-a" to "group-i", and Space and "x" are typed on an 80-column screen and the delay passes
- **THEN** the float is 3 rows of 3 columns starting at cells 0, 19, and 38, the entries running down each column, each "+group-k" text in `PmenuMatch` and each key plain

### Requirement: The next key closes the hints
The hints float SHALL close on the next key, which is then handled as it would be with no float: it completes, continues, or cancels the binding, and Esc cancels the pending keys. Backspace over keys that wait, when no binding takes it after them, SHALL drop the last pending key instead, ending the keys when none is left. When the keys still begin a longer binding after it, the hints SHALL show again for the shorter or longer keys once the delay passes.

#### Scenario: A key completes the binding
- **WHEN** the leader hints show and "w", then "s" are typed
- **THEN** the hints float is gone and two windows show

#### Scenario: Esc cancels
- **WHEN** the leader hints show and Esc is typed
- **THEN** no float shows, no key is pending, and the editor is in normal mode

#### Scenario: The next level shows after the delay
- **WHEN** the leader hints show, "w" is typed, and the delay passes again
- **THEN** a float titled "␣w windows" lists the window keys

#### Scenario: Backspace goes back
- **WHEN** the hints of Space and "w" show and Backspace is typed, and the delay passes
- **THEN** the hints float closed at once, the keys pending were Space alone, and a float titled "␣ leader" shows; a second Backspace ends the keys with the cursor where it was

### Requirement: The defaults name the shipped groups
The default configuration SHALL name the leader `leader`, the leader groups `w` windows, `q` quit, `f` files, `b` buffers, `d` docs, and the prefixes `g` goto, `z` view, and `<C-w>` window.

#### Scenario: Shipped groups
- **WHEN** `g` is typed with the default configuration and the delay passes
- **THEN** the float's title is "g goto" and the leader hints, opened later, are titled "␣ leader" and show "w  +windows"

### Requirement: A hint row is cut by display cells

Each hint entry SHALL be cut at a character boundary to at most the width of its column in terminal cells, so text of wide characters never reaches past the float's box, and a combining mark SHALL stay with the character before it.

#### Scenario: A remap of wide characters

- **WHEN** a group of `<leader>x` is named with a text of fifty wide characters on an 80-column screen and the user waits after `<Space>x`
- **THEN** the hints float shows the group's entry cut to at most 74 cells, its box no wider than 74 cells of text, and the editor keeps running

### Requirement: An unnamed group is named by its actions
A key that begins more bindings and that no `keymap.group` line names SHALL show, in its hint entry, a plus and the first dotted segment shared by every action bound under it, or `+group` when the actions share none or a key sequence is bound under it.

#### Scenario: A group of mixed actions
- **WHEN** the configuration binds `<leader>xa` to `cursor.up` and `<leader>xb` to `window.split`, or `<leader>xa` to the keys `:w<CR>`, with no group line, Space is typed, and the delay passes
- **THEN** the leader hints show "x  +group"

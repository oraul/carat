# key-hints Specification

## Purpose
The key hints of normal, visual, and operator-pending modes: after a key that begins longer bindings waits, a float lists what may follow, so a user finds a command by pressing its group's key and reading the list.

## Requirements

### Requirement: Each hint row names what its key does
Each hint entry SHALL show the key as the screen draws it (`^S` for Ctrl-S), then the description of the action it runs, a plus and the group name of a key that begins more bindings, or the replayed keys of a key-sequence binding. The entries SHALL run down four columns, three under 100 screen columns, of floor((cols - 4) / n) cells from column 3 (a column holding fewer than 16 cells gives way to one less), as many rows as the room above the status bar allows; what does not fit SHALL be left out. Each key SHALL be right-aligned in the widest key of its column, then two cells, then its label, cut to the column less that key and four cells and, when cut, ending in a dim `…` with its trailing blanks left out, so two cells stay free before the next column. The text of an entry that begins more bindings, its plus and name, SHALL be drawn in `PmenuMatch`, sapphire; an action's entry SHALL be drawn plain; under `NO_COLOR` every entry is plain.

#### Scenario: A group without a name
- **WHEN** the configuration binds `<leader>xa` to `cursor.up` and `<leader>xb` to `cursor.down` with no group line for `<leader>x`, Space is typed, and the delay passes
- **THEN** the leader hints show "x  +cursor"

#### Scenario: Ctrl-W in columns
- **WHEN** `<C-w>` is typed in a 12-row terminal and the delay passes
- **THEN** the float is titled "^W window" and lists the `<C-w>` keys as "^S  Split window" and the like, in more than one column

#### Scenario: Four columns with the prefixes in sapphire
- **WHEN** nine groups `a` to `i` are bound under `<leader>x`, named "group-a" to "group-i", and Space and "x" are typed on an 80-column screen and the delay passes
- **THEN** the float is 3 rows of 3 columns of 25 cells starting at cells 0, 25, and 50, the entries running down each column, each "+group-k" text in `PmenuMatch` and each key plain

#### Scenario: The columns of the leader
- **WHEN** the leader's nine entries show at 80 by 24, 120 by 36, or 160 by 48
- **THEN** the dock is 5 rows with its bottom border on row rows - 3, its keys start at columns 3, 28, and 53 at 80, 3, 32, 61 (and 90 with more entries) at 120, and 3, 42, 81 (and 120) at 160, and the explorer's entry reads "Toggle the file tree"

#### Scenario: Group labels are regular at 24 bits and 256 colors
- **WHEN** the leader's hints show at 80 by 24, 120 by 36, or 160 by 48 and the terminal draws 24 bits or 256 colors
- **THEN** every cell of a "+group" label is in `PmenuMatch`, drawn in regular weight (attribute 0) in the accent, clay under carat-dark; at 16 colors alone `PmenuMatch` stays bold, as bold stands in for tone there, as it does for the table headers of docs/design.md

#### Scenario: A key is right-aligned in its column
- **WHEN** `a` and `^S` are two entries of one column
- **THEN** their keys end in one cell, the labels start two cells after it, in one column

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

### Requirement: A bound prefix waits for timeoutlen without hints
Keys that are bound and also begin a longer binding SHALL show no hints; `timeoutlen` SHALL resolve them as before.

#### Scenario: Bound prefix
- **WHEN** the configuration binds `<leader>x` and `<leader>xa`, Space and "x" are typed, and `timeoutlen` passes
- **THEN** no float showed and the action of `<leader>x` ran

### Requirement: keyhints.delay sets the wait
`option.keyhints.delay` SHALL take a number of milliseconds from 0 to 10000, 300 by default; 0 SHALL turn the hints off. A value of another kind or outside the range SHALL be reported as `file:line: option.keyhints.delay takes a number from 0 to 10000` and leave the value before it.

#### Scenario: Off
- **WHEN** the configuration holds `option.keyhints.delay 0`, Space is typed, and a second passes with no key
- **THEN** no float shows

#### Scenario: Out of range
- **WHEN** a configuration line is `option.keyhints.delay 20000`
- **THEN** the problem `.caratrc:1: option.keyhints.delay takes a number from 0 to 10000` is reported and the delay stays 300

### Requirement: keymap.group names a prefix
A configuration line `keymap.group <keys> <name>` SHALL name the normal-mode prefix the keys spell, in Vim notation with `<leader>`, for the hints; a later line for the same keys wins, and a project file's group line SHALL be read, as it binds nothing: a group line SHALL NOT change what any key looks up. A line without exactly keys and a name SHALL be reported as `file:line: keymap.group takes keys and a name`.

#### Scenario: A user names a group
- **WHEN** the user file holds `keymap.group <leader>w panes` and Space is typed and the delay passes
- **THEN** the leader hints show "w  panes"

#### Scenario: A group under a bound key
- **WHEN** `j` is bound to `cursor.down` and a configuration line is `keymap.group jk x`
- **THEN** `j` still matches at once, with no wait for a second key

#### Scenario: A malformed group line
- **WHEN** a configuration line is `keymap.group <leader>w`
- **THEN** the problem `.caratrc:1: keymap.group takes keys and a name` is reported

### Requirement: The defaults name the shipped groups
The default configuration SHALL name the leader `leader`, the leader groups `w` windows, `q` quit, `f` files, `b` buffers, `d` docs, and the prefixes `g` goto, `z` view, and `<C-w>` window.

#### Scenario: Shipped groups
- **WHEN** `g` is typed with the default configuration and the delay passes
- **THEN** the float's title is "g goto" and the leader hints, opened later, are titled "␣ leader" and show "w  +windows"

### Requirement: Hints cost nothing while none shows
A key typed while no hints float shows and no key is pending SHALL allocate nothing more than before this capability, and the editor SHALL read the clock for the hints only when a key is pending.

#### Scenario: Benchmark held
- **WHEN** `make bench` runs the `lh` and `j` scenarios
- **THEN** their allocations per key equal main's recorded figures

### Requirement: A hint row is cut by display cells

Each hint label SHALL be cut at a character boundary to the width of its column in terminal cells less its key and four, so text of wide characters never reaches past its column or the float's box, and a combining mark SHALL stay with the character before it.

#### Scenario: A remap of wide characters

- **WHEN** a group of `<leader>x` is named with a text of fifty wide characters on an 80-column screen and the user waits after `<Space>x`
- **THEN** the hints float shows the group's entry cut to its column and ending in a dim `…`, its box no wider than 74 cells of text, and the editor keeps running

### Requirement: An unnamed group is named by its actions
A key that begins more bindings and that no `keymap.group` line names SHALL show, in its hint entry, a plus and the first dotted segment shared by every action bound under it, or `+group` when the actions share none or a key sequence is bound under it.

#### Scenario: A group of mixed actions
- **WHEN** the configuration binds `<leader>xa` to `cursor.up` and `<leader>xb` to `window.split`, or `<leader>xa` to the keys `:w<CR>`, with no group line, Space is typed, and the delay passes
- **THEN** the leader hints show "x  +group"

### Requirement: A waiting prefix shows the next keys in a docked panel
In normal, visual, and operator-pending mode, when the keys typed so far begin a longer binding of the mode's keymap and are not bound themselves, and no key arrives for `option.keyhints.delay` milliseconds, the editor SHALL show a bordered float docked across the bottom of the editor above the status bar, as wide as the text room of the screen, titled on the left with the keys as the screen draws them (`␣` for the space, `⏎` for Enter, `^W` for Ctrl-W) and the prefix's group name, with `⌫ back  Esc close` in its bottom border, and one entry per key that may follow, in the keymap's order. The float is not modal: it SHALL NOT dim the screen behind it.

#### Scenario: Leader hints
- **WHEN** the default configuration is loaded on "a.txt" in a 24-row terminal, Space is typed, and the delay passes with no key
- **THEN** the float is titled "␣ leader" and shows entries such as "w  +windows", "q  +quit", "f  +files", "b  +buffers", and "d  +docs"

#### Scenario: Group hints list actions
- **WHEN** Space and "w" are typed and the delay passes
- **THEN** the float is titled "␣w windows" and lists "s  Split window" and "v  Split window vertic…" (the label cut to its column) among the window keys, with the descriptions the actions are registered with

#### Scenario: No hint before the delay
- **WHEN** Space is typed and the next key arrives before the delay passed
- **THEN** no float ever shows

#### Scenario: The hints dock above the status bar
- **WHEN** Space is typed on an 80 by 24 screen and the delay passes, then the screen is resized to 60 columns
- **THEN** the hints box spans columns 1 to 78 with its bottom border on row 21, the row above the status bar, and after the resize it spans columns 1 to 58 on the same row

#### Scenario: The footer names the keys that leave
- **WHEN** the leader hints show
- **THEN** the bottom border reads `⌫ back  Esc close` in the dim group

### Requirement: A window's own keys show in the dock on question mark
A core action `hints.window` SHALL open the key hints dock over the root of the focused buffer's own keymap in normal mode, titled with the surface (`containers` in the panel, the container's name in the log tab) with `Esc close` in its border, each key right-aligned in the widest key of its column with a short label; the next key SHALL close the dock and run. `?` SHALL bind it in the panel's keymap and the log tab's keys, and stay `search.backward` elsewhere.

#### Scenario: The panel's keys show in the dock
- **WHEN** `?` is pressed in the containers panel
- **THEN** the dock titled `containers` lists the panel's keys with short labels, and the next key closes it and runs

#### Scenario: The log tab's keys show in the dock
- **WHEN** `?` is pressed in a container's log tab
- **THEN** the dock titled with the container's name lists the log keys, and `/` then `N` still searches up

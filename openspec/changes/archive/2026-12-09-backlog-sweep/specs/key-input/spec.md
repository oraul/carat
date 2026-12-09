## MODIFIED Requirements

### Requirement: Pasted text is inserted, never run
A pasted code SHALL NOT be looked up in a keymap. Insert mode SHALL insert it as text, a pasted newline breaking the line; the command line SHALL take its printable characters and drop a newline; normal and the visual modes SHALL put it as the next requirement says; no other mode SHALL do anything with it.

#### Scenario: A paste in insert mode runs nothing
- **WHEN** a paste holding an Escape and ":w!" arrives in insert mode
- **THEN** the editor stays in insert mode and the colon and the text after it are in the buffer

#### Scenario: A paste in normal mode runs nothing
- **WHEN** a paste holding "dd:q!" and a newline arrives in normal mode
- **THEN** the text is put after the cursor, no command line opens, and the editor does not quit

## ADDED Requirements

### Requirement: Pasted text is put in normal and visual modes
In normal mode the text of the pasted characters one read held SHALL be put after the cursor as a charwise put does, a pasted newline breaking the line there, as one undo step, with the cursor on the last character put and no register written. In a visual mode that text SHALL replace the selection as P does, which ends the mode and leaves every register alone.

#### Scenario: A paste in normal mode is one undo step
- **WHEN** "xy" is pasted in normal mode on a line "ab" with the cursor on "a", and "u" is typed
- **THEN** the line was "axyb" with the cursor on "y", and it is "ab" again

#### Scenario: A paste in visual mode replaces the selection
- **WHEN** "b" and "c" of "abcd" are selected and "XY" is pasted
- **THEN** the line is "aXYd", the editor is in normal mode, and the unnamed register holds what it held before

### Requirement: Waiting keys come before a paste
Keys the keymap still waits on when a paste begins SHALL be resolved first, as timeoutlen resolves them, so the pasted text does not come before them.

#### Scenario: Waiting keys come before a paste
- **WHEN** "jk" is bound in insert mode, "j" is typed, and "x" is pasted
- **THEN** the line holds "j" and then "x"

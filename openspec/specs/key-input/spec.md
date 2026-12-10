# key-input Specification

## Purpose
Key input turns the bytes a terminal sends into key codes the editor can bind, and defines the Vim key notation that configuration files use to name keys. One code represents one key press so the rest of the editor never sees escape sequences.

## Requirements

### Requirement: Printable characters decode to their code point
A UTF-8 encoded printable character arriving from the terminal SHALL decode to one key whose code is its Unicode code point, including multi-byte characters.

#### Scenario: ASCII letter
- **WHEN** the byte for "a" arrives
- **THEN** one key with code 97 is produced

#### Scenario: Multi-byte character
- **WHEN** the UTF-8 bytes for "é" arrive in one read
- **THEN** one key with code 233 is produced

#### Scenario: Multi-byte character split across reads
- **WHEN** the first byte of "é" arrives in one read and the second in the next
- **THEN** no key is produced after the first read and one key with code 233 after the second

### Requirement: Control keys decode to their byte
A control byte SHALL decode to a key whose code is the byte value, so Enter is 13, Tab is 9, Backspace is 127 or 8, and Ctrl plus a letter is the letter's position in the alphabet.

#### Scenario: Enter and Ctrl-C
- **WHEN** the bytes 13 and 3 arrive
- **THEN** the keys 13 and 3 are produced, in that order

### Requirement: Escape sequences decode to special keys
The sequences terminals send for the arrow keys, Home, End, Insert, Delete, Page Up, Page Down, and F1 to F12, in both the CSI form and the SS3 form, SHALL decode to one key each with a code above the Unicode range. A modifier parameter in a CSI sequence SHALL be accepted and ignored, except for Ctrl on Page Up and Page Down, which decode to the keys Ctrl-PageUp and Ctrl-PageDown (`<C-PageUp>` and `<C-PageDown>`), and for Ctrl or Shift on Left and Right.

#### Scenario: Arrow keys
- **WHEN** the bytes of ESC [ A, ESC [ B, ESC [ C, and ESC [ D arrive
- **THEN** the keys Up, Down, Right, and Left are produced

#### Scenario: Tilde-terminated keys
- **WHEN** the bytes of ESC [ 3 ~ and ESC [ 5 ~ arrive
- **THEN** the keys Delete and Page Up are produced

#### Scenario: SS3 form
- **WHEN** the bytes of ESC O H arrive
- **THEN** the key Home is produced

#### Scenario: Modified arrow
- **WHEN** the bytes of ESC [ 1 ; 3 C arrive
- **THEN** the key Right is produced

#### Scenario: Ctrl-PageDown and Ctrl-PageUp decode to their own keys
- **WHEN** the bytes of ESC [ 6 ; 5 ~ and ESC [ 5 ; 5 ~ arrive
- **THEN** the keys Ctrl-PageDown and Ctrl-PageUp are produced, and "<C-PageDown><C-PageUp>" in notation gives the same codes and formats back to the same names

### Requirement: A lone Escape is the Escape key after a short wait
An Escape byte that is not followed by more bytes within the escape timeout SHALL decode to the Escape key, code 27, so that pressing Escape alone is recognized without a terminator.

#### Scenario: Escape alone
- **WHEN** the byte 27 arrives and the escape timeout passes with no further bytes
- **THEN** the key 27 is produced

#### Scenario: Escape followed by a sequence in the next read
- **WHEN** the byte 27 arrives and the bytes "[A" arrive before the escape timeout
- **THEN** only the key Up is produced

### Requirement: Alt plus a key decodes as an Alt-flagged key
An Escape byte immediately followed by a printable character in the same read SHALL decode to that character's code with the Alt flag bit set.

#### Scenario: Alt-x
- **WHEN** the bytes 27 and "x" arrive in one read
- **THEN** one key is produced whose code is 120 with the Alt flag set

### Requirement: Vim key notation names every key
The editor SHALL parse key notation into key codes and format key codes back into notation. Plain characters stand for themselves; the named keys are <CR>, <Esc>, <Tab>, <BS>, <Space>, <Del>, <Up>, <Down>, <Left>, <Right>, <S-Left>, <S-Right>, <C-Left>, <C-Right>, <Home>, <End>, <PageUp>, <PageDown>, <Insert>, <F1> to <F12>, <lt>, and <Bar>; <C-x> is Ctrl plus a key, <A-x> and <M-x> are Alt plus a key, and <leader> expands to the configured leader. Names are case-insensitive.

#### Scenario: Sequence with named keys
- **WHEN** the notation ":w<CR>" is parsed
- **THEN** the codes are 58, 119, 13

#### Scenario: Control and Alt keys
- **WHEN** "<C-r>" and "<A-x>" are parsed
- **THEN** the codes are 18 and 120 with the Alt flag

#### Scenario: Leader expands
- **WHEN** "<leader>w" is parsed with the leader " "
- **THEN** the codes are 32, 119

#### Scenario: Round trip
- **WHEN** each code of the keys Up, 13, 27, 3, and 97 is formatted
- **THEN** the results are "<Up>", "<CR>", "<Esc>", "<C-c>", and "a"

#### Scenario: Malformed notation is an error
- **WHEN** the notation "<Nope>" is parsed
- **THEN** parsing reports an error naming the unknown key instead of producing codes

### Requirement: Ctrl and Shift arrows are their own keys
Left and Right with a modifier that holds Ctrl, or Shift without Ctrl, SHALL decode to the keys Ctrl-Left, Ctrl-Right, Shift-Left, and Shift-Right. A key of these four that a mode does not bind SHALL act as the plain Left or Right the mode binds.

#### Scenario: Ctrl and Shift arrows decode to their own keys
- **WHEN** the bytes of ESC [ 1 ; 5 D, ESC [ 1 ; 5 C, ESC [ 1 ; 2 D, and ESC [ 1 ; 2 C arrive
- **THEN** the keys Ctrl-Left, Ctrl-Right, Shift-Left, and Shift-Right are produced, and their notation gives the same codes and formats back to the same names

#### Scenario: An unbound Ctrl or Shift arrow acts as the plain arrow
- **WHEN** Ctrl-Right is typed in normal mode
- **THEN** the cursor moves one character right, as Right does

### Requirement: Shift-Tab is its own key
The decoder SHALL turn `ESC [ Z` into the `<S-Tab>` key, which key notation SHALL read and write as `<S-Tab>`, and encode SHALL turn back into `ESC [ Z`.

#### Scenario: Shift-Tab decodes to its own key
- **WHEN** the bytes `ESC [ Z` arrive
- **THEN** the decoded key is `<S-Tab>`

### Requirement: Bracketed paste decodes to text
The text between the bracketed paste marks (`ESC [ 200 ~` and `ESC [ 201 ~`) SHALL decode to text codes, each flagged as pasted, and never to keys: a printable character, including a multi-byte one and an illegal byte as U+FFFD, is its code point; a tab is a tab; a carriage return, a line feed, or both is one newline; every other control byte, Escape included, is dropped. A paste cut short by a read SHALL wait for the rest, and a lone Escape inside it SHALL NOT become the Escape key.

#### Scenario: Escape and colon in a paste are text
- **WHEN** the bytes of a paste holding "a", Escape, ":w!" arrive
- **THEN** the codes produced are flagged as pasted, the Escape is dropped, and none is the Escape key

#### Scenario: A paste split across reads
- **WHEN** a paste arrives in reads cut inside the start mark, inside a character, and inside the end mark
- **THEN** its text decodes whole and the keys after the end mark decode as keys

#### Scenario: Newlines in a paste
- **WHEN** a paste holds a line feed, a carriage return, and a CRLF
- **THEN** each is one pasted newline

### Requirement: Pasted text is inserted, never run
A pasted code SHALL NOT be looked up in a keymap. Insert mode SHALL insert it as text, a pasted newline breaking the line; the command line SHALL take its printable characters and drop a newline; normal and the visual modes SHALL put it as the next requirement says; no other mode SHALL do anything with it.

#### Scenario: A paste in insert mode runs nothing
- **WHEN** a paste holding an Escape and ":w!" arrives in insert mode
- **THEN** the editor stays in insert mode and the colon and the text after it are in the buffer

#### Scenario: A paste in normal mode runs nothing
- **WHEN** a paste holding "dd:q!" and a newline arrives in normal mode
- **THEN** the text is put after the cursor, no command line opens, and the editor does not quit

### Requirement: Keys read straight after a paste's end mark are dropped
The decoder SHALL drop every key read in the same feed straight after the end mark of a bracketed paste, so a terminal that passes the mark through inside clipboard text cannot have the bytes of that read after it run as typed keys; a later read decodes as usual.

#### Scenario: Bytes after a mid-paste end mark
- **WHEN** a paste whose text holds the end mark arrives followed, in the same read, by Escape and ":w!" and Enter
- **THEN** the keys after the mark are dropped, none is run as a key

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

## MODIFIED Requirements

### Requirement: Typing lists the matching lines best first
Every change of the typed text SHALL list again, among the stored lines the key checks within its per-key bound, the lines that hold every term of the text as a substring, in any order, ignoring ASCII case; the terms are the runs of bytes between spaces, and a text with no term lists nothing. Each row SHALL show the file's path, the line number, and the line's text, as the columns of the grep rows. With no match the float SHALL read `No matches  Esc close`. Letters that appear in order but not together SHALL NOT match.

#### Scenario: Typing lists the matching lines best first
- **WHEN** the user types `hello`
- **THEN** the rows run from the line holding it as a whole word on the shorter path to the lines on longer paths, equal paths in listing order

#### Scenario: Scattered letters do not match
- **WHEN** the user types `wrt` and no line holds those three bytes together
- **THEN** the float reads `No matches  Esc close`

#### Scenario: Two terms match in any order
- **WHEN** the user types `open explorer` or `explorer open` and a line reads `explorer open`
- **THEN** the line is listed for both, and a line holding only one of the terms is not listed

#### Scenario: Case is ignored in the query
- **WHEN** the user types `EXPLORER`
- **THEN** the same rows are listed as for `explorer`

#### Scenario: A query of only spaces lists nothing
- **WHEN** the user types spaces only
- **THEN** the float reads `Type to search the files' lines`

#### Scenario: No line matches
- **WHEN** the user types a text no line holds
- **THEN** the float reads `No matches  Esc close`

## ADDED Requirements

### Requirement: Grep rows are columns of path, line number, and code

A grep row SHALL show, after the list's mark, the file's path, 2 cells, the line number, 2 cells, and the line's code, with no colon. The path column SHALL be as wide as the widest path of the whole result set, at most a third of the list's text width, so it does not move while the list scrolls; a shorter path SHALL be padded and a longer one cut from the left, to a dim `…` and the last characters of the path. The line numbers SHALL be right-aligned to the widest number of the result set. The code SHALL have its leading blanks stripped, so it starts at one column on every row. A line the list's edge cuts SHALL end in a dim `…` on the last text cell, after its last kept character, and a line that fits SHALL show whole.

#### Scenario: Paths, numbers, and code stand in columns

- **WHEN** the user presses `<Space>fg` at 80, 120, and 160 columns and types a word held by lines of paths of different lengths, at line numbers of one and two digits, one indented
- **THEN** every row shows its path padded to the widest, two cells, its number right-aligned, two cells, and its code from one column, with no colon

#### Scenario: The path column is cut from the left

- **WHEN** a path is longer than a third of the list's text
- **THEN** its row shows a dim `…` and the last characters of the path in the path column, whose width is that third

#### Scenario: A line cut at the list's edge ends in a dim ellipsis

- **WHEN** a matching line is longer than the room of the code
- **THEN** its row ends in a dim `…` on the list's last text cell, and a line that fits shows whole with no `…`

### Requirement: A cut grep line ends in one shape

A grep line the list's edge cuts SHALL end in the dim cut mark right after its last kept character, the blanks that cut left at its end trimmed first, so the mark stands on the cell after the text it keeps; a dim cell SHALL be the mark's, wherever it stands.

#### Scenario: A grep line cut at a blank keeps no blank before the mark

- **WHEN** a matching line is cut where its last kept character is a blank
- **THEN** its row shows the kept text, the dim mark right after it, and no blank between them

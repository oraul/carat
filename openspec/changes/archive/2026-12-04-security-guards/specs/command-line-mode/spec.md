## ADDED Requirements

### Requirement: Ex ranges resolve offsets, patterns, and marks
A range SHALL also accept `+N` and `-N` after an address or alone (a sign alone is one), `;` between two addresses (the second counted from the first), `/pattern/` and `?pattern?` (searched from the cursor line, or from the first address of a `;`, forward or backward, wrapping, under the search work budget), and the marks `'a` to `'z`, which SHALL answer "E20: Mark not set" since the editor has no named marks yet; a count typed before `:` SHALL start the command line with `.,.+(count-1)`, `.` for one.

#### Scenario: A relative range
- **WHEN** the cursor is on line 2 and `:.,+3s/a/b/` runs
- **THEN** lines 2 to 5 are substituted

#### Scenario: A semicolon
- **WHEN** the cursor is on line 4 and `:1;+2d` runs
- **THEN** lines 1 to 3 are deleted

#### Scenario: A count before the colon
- **WHEN** `3:` is typed
- **THEN** the command line holds `.,.+2`

#### Scenario: A named mark
- **WHEN** `:'a,'bd` runs
- **THEN** the message is "E20: Mark not set" and nothing changes

#### Scenario: A pattern address
- **WHEN** `:/foo/d` runs
- **THEN** the next line holding "foo" is deleted

## MODIFIED Requirements

### Requirement: A wrong range is refused
A range reaching past the last line or before the first SHALL report "E16: Invalid range", a first address after the second "E493: Backwards range given", `'<` or `'>` with no selection "E20: Mark not set", a range before a command that takes none "E481: No range allowed", and a mark other than `'<`, `'>`, and `'a` to `'z` "Not implemented: range " followed by the range; none SHALL change anything.

#### Scenario: Past the end
- **WHEN** ":5s/a/b/" is run on a buffer of three lines
- **THEN** the message is "E16: Invalid range" and nothing changes

#### Scenario: Backwards
- **WHEN** ":3,1s/a/b/" is run
- **THEN** the message is "E493: Backwards range given" and nothing changes

#### Scenario: No selection yet
- **WHEN** ":'<,'>s/a/b/" is run in a window that never had a visual selection
- **THEN** the message is "E20: Mark not set"

#### Scenario: A command that takes no range
- **WHEN** ":1,2w" is run
- **THEN** the message is "E481: No range allowed" and nothing is written

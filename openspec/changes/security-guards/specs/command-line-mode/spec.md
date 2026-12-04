## ADDED Requirements

### Requirement: Ex ranges resolve offsets, patterns, and marks
A range SHALL also accept `+N` and `-N` after an address or alone, `;` between two addresses (the second counted from the first), `/pattern/` and `?pattern?`, and the marks `'a` to `'z`, as Vim does, and a count after a command that takes one SHALL give the range from the cursor line to count minus one lines below, clamped to the last line; none answers "Not implemented: range x".

#### Scenario: A relative range
- **WHEN** the cursor is on line 2 and `:.,+3s/a/b/` runs
- **THEN** lines 2 to 5 are substituted

#### Scenario: A pattern address
- **WHEN** `:/foo/d` runs
- **THEN** the next line holding "foo" is deleted

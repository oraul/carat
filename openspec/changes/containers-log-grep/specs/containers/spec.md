## ADDED Requirements

### Requirement: The record filter keeps whole records of the log
The host SHALL keep, on a container's log page, a record filter: a record is a line with a level plus the lines after it with none, and a line before any level line is a record of its own. A filter text is one literal, ASCII smartcase (an ASCII capital makes it case-sensitive); the page SHALL show every record in which any line holds the text, whole, and no other line. The filter SHALL be built as one task under the search budget, a newer text cancelling the older task, and its end SHALL reload the rows once; the text SHALL become the last search, so its matches are tinted and `n` and `N` walk them inside the filtered page. A line that arrives while a filter is on SHALL be tested as it comes, a matching record appended and the others kept and hidden; a record whose later line matches SHALL be shown whole. A pattern the budget cannot pay for SHALL stop at it with E363 and leave the page as it was.

#### Scenario: A filter keeps whole records
- **WHEN** the filter text is `ERROR` over a page holding an INFO line, an error with its stack trace, and a WARN line
- **THEN** the page holds the error's lines and none of the others, and the cursor stays on the same source line when it is shown

#### Scenario: The text is smartcase and literal
- **WHEN** the filter text is `0b7e.d19`, `error`, or `Error`
- **THEN** the dot matches only a dot, `error` matches `ERROR` and `error`, and `Error` matches only `Error`

#### Scenario: A line arriving is tested by the filter
- **WHEN** a line arrives while a filter is on
- **THEN** a matching line, or a continuation line of a matching record, is appended with the rest of its record, and any other is kept and hidden

#### Scenario: A pathological filter stops at the budget
- **WHEN** a filter text is long and the lines are many
- **THEN** the task stops with E363 and the page stays as it was

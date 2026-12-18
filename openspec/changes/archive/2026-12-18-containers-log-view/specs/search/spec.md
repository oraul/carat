## ADDED Requirements

### Requirement: The match count shows in the log view
A search in a container's log view SHALL draw `[n/N]` dim at the right of the command line ending at cols - 2, as the reading view does, and `/ ? n N * #` SHALL never match the mark column or the space after it.

#### Scenario: The log view counts its matches
- **WHEN** `/` and `n` search the log view
- **THEN** `[3/11]` is drawn dim at the right of the command line, and no match is on the mark column

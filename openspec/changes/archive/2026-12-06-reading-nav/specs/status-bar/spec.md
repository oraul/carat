## ADDED Requirements

### Requirement: The bar of a reading view shows the target of the link under the cursor
When the current window shows a reading view and its cursor stands on a link, the bar SHALL show the link's target after `reading` in `StatusLineDim`, as an independent group, cleaned as untrusted text (the escape sequences and controls dropped, a bidirectional control shown as a marker) and cut with `…` (`...` under `option.icons ascii`) when it is longer than 48 cells. It SHALL be the first segment dropped when the row is too narrow, and the bar SHALL show no segment for a cursor that is on no link or on a footnote's mark.

#### Scenario: The bar shows the target under the cursor
- **WHEN** the cursor of a reading view stands on a link to `guide.md`
- **THEN** the bar reads " NORMAL   reading   guide.md" at the left in the dim tone

#### Scenario: A long target is cut
- **WHEN** the target under the cursor is longer than 48 cells
- **THEN** the bar shows its first cells and a dim `…`

#### Scenario: No link under the cursor
- **WHEN** the cursor moves off the link's text
- **THEN** the bar reads as before, with `reading` alone

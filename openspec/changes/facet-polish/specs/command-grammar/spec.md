## MODIFIED Requirements

### Requirement: The keys of a pending command are shown
While a register, count, operator, or multi-key binding is pending in normal or operator-pending mode, the message row SHALL show the keys typed so far at its right edge in `MsgDim`, the space drawn as `␣`, and SHALL clear them when the command completes or is cancelled.

#### Scenario: Pending operator with a count
- **WHEN** the quote key, "a", "2", "d" are pressed
- **THEN** the message row ends with "\"a2d"

#### Scenario: Cleared after completion
- **WHEN** "2dd" has been pressed
- **THEN** the message row shows no pending keys

#### Scenario: The leader is drawn as a space mark
- **WHEN** Space and "x" are pressed and the keys wait
- **THEN** the message row ends with "␣x" in `MsgDim`

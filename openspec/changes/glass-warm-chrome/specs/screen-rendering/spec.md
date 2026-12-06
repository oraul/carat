## ADDED Requirements

### Requirement: Every frame is bracketed in synchronized output, never queried
Each frame SHALL be written in one write that begins with the synchronized-output begin sequence (CSI ? 2026 h) and ends with its end sequence (CSI ? 2026 l), the cursor hide right after the first and the cursor show right before the last, for a full frame, an incremental frame, and the same frame presented again unchanged. The editor SHALL NOT send a mode query (DECRQM, CSI ? 2026 $ p, or any other) to the terminal, and no option SHALL turn the brackets off.

#### Scenario: A full frame
- **WHEN** the first frame is presented
- **THEN** the one write starts with the begin sequence and the cursor hide, and ends with the cursor show and the end sequence

#### Scenario: An incremental frame
- **WHEN** a later frame differs in one row
- **THEN** the one write starts and ends with the same brackets

#### Scenario: The same frame again
- **WHEN** a frame is presented twice
- **THEN** the second write is the cursor hide, the cursor position, the cursor show, inside the two brackets

#### Scenario: No query
- **WHEN** the editor enters the screen and presents frames
- **THEN** no output holds a mode query

## MODIFIED Requirements

### Requirement: Alternate screen on enter and leave
When the editor starts it SHALL switch the terminal to the alternate screen and clear it; when it ends it SHALL reset the colors, restore the terminal's own cursor shape, show the cursor, restore the main screen, and end synchronized output, in that order, so the shell's content and cursor are as they were and a frame cut off by the exit never leaves the terminal holding updates.

#### Scenario: Enter and leave sequences
- **WHEN** the editor enters and then leaves the screen
- **THEN** the terminal output begins with the alternate-screen enable sequence and ends with the reset of the cursor shape to the terminal's default, the cursor shown, the alternate-screen disable sequence, and the synchronized-output end sequence

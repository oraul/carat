## MODIFIED Requirements

### Requirement: Plain notifications under NO_COLOR

With `NO_COLOR` set and not empty, the notification frame SHALL be drawn with `+`, `-`, and `|`, a notice's level glyph in ASCII (`i`, `!`, `X`), and every cell of it in the `Normal` group.

#### Scenario: A plain frame
- **WHEN** `NO_COLOR` is set and an error notification arrives
- **THEN** its frame's corners read `+`, its top border holds `X`, and its cells are in `Normal`

### Requirement: A notification is a box at the top right

The notifications SHALL stand in one bordered frame at the top right, its top border on the row under the buffer tabs and its right border on the column cols - 2, as wide as the widest notice's text plus four, at most 60 and half the screen, so the frame is cols 39 to 78 at 80 columns and cols 59 to 118 at 120 when the text is long. Each notice SHALL be one top border row and its text rows: the first notice's top border has the frame's corners and each later one joins the notice above with `├` and `┤`, so no `╰──╯` ever stands over a `╭──╮`, and the last notice closes the frame. A notice's top border SHALL be marked by its level glyph (`✖` error, `▲` warning, `◆` information) at the left with a blank on each side as a float title, never by a word, drawn in that level's group on the float's fill, its text in `NormalFloat`. A text longer than the frame's text width SHALL wrap at a blank to at most three rows and, when it goes on, its third row SHALL be cut one cell short and end in a dim `…` (`...` under ascii) with its trailing blanks left out. A notice that would reach the status bar and those after it SHALL NOT be drawn; no notification changes a buffer, cursor, or mode.

#### Scenario: Three notices share one frame
- **WHEN** an info, a warning, and an error notification of at most 20 cells arrive at 80, 120, or 160 columns
- **THEN** the frame is 24 cells wide with its right border on column cols - 2, its top border holds `◆`, the two joins hold `▲` and `✖` between `├` and `┤`, and its last row is the only `╰──╯`

#### Scenario: A long notice caps the frame
- **WHEN** a notification of 80 cells arrives at 80, 120, or 160 columns
- **THEN** the frame is 40, 60, or 60 cells wide and its right border is on column cols - 2

#### Scenario: The title is on the float
- **WHEN** a notification shows
- **THEN** the cells of its title, the blanks and the glyph, are in the level's group on the float layer, not on the screen's fill

#### Scenario: A long notice wraps and ends in a mark
- **WHEN** a notification of fifty three-cell words arrives at 120 columns
- **THEN** its text shows on three rows broken at blanks, the third ending in a dim `…` on the last text cell, and a text of three full rows ends in none

#### Scenario: A warning shows at the top right
- **WHEN** a warning notification `disk almost full` arrives on a 60-column screen
- **THEN** rows 0 to 2 end one column before the right edge with a frame whose top border holds `▲` and whose middle row holds `disk almost full`

#### Scenario: A notification title is at the left like a float title
- **WHEN** `option.winborder double` is set and a warning notification `disk almost full` arrives on a 60-column screen
- **THEN** its top border reads `╔ ▲ ═══════════════╗`, the glyph and its blanks in the warning's group

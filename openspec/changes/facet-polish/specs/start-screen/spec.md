## MODIFIED Requirements

### Requirement: The gem forms in six frames
The start screen SHALL show six frames 0.125 seconds apart: a point; the gem's table; its crown; its pavilion, completing the gem; a sparkle at its top; and the wordmark `c a r a t` with the version dim under it and the key hints in two columns under that. The last frame SHALL stay until a key arrives.

#### Scenario: Frames on the clock
- **WHEN** the start screen starts and the clock moves on by 0.125 seconds at a time
- **THEN** each move shows the next frame, the last at 0.625 seconds, and later moves change nothing

#### Scenario: Hints
- **WHEN** the last frame shows
- **THEN** under the wordmark and the version, the hints read, in a left column, `i` insert text, `:e` open a file, and `:q` quit, and in a right column `␣p` commands, `␣e` explorer, and `␣bb` buffers

### Requirement: A small window shows only the wordmark
When the current window's text area is smaller than 40 columns or 16 rows the start screen SHALL show only the wordmark, centred and cut at the window's edge.

#### Scenario: Small terminal
- **WHEN** the editor starts with no argument on a 10 by 40 terminal
- **THEN** the window shows `c a r a t` on its middle row and no gem

### Requirement: The gem takes the theme's colors
The start screen's cells SHALL carry the theme's groups: `Operator`, `Function`, and `Keyword` for the facets, `StartGemLeft` and `StartGemRight` for the cells where the crown meets the pavilion, `Type` for the point, `Title` for the sparkle and the wordmark, `MsgDim` for the version, `Special` for the hint keys, and `Comment` for the hint text.

#### Scenario: Colors
- **WHEN** the last frame shows on a 256-color terminal with the default theme
- **THEN** the wordmark's cells and the sparkle's carry `Title`, the version's `MsgDim`, and the hint keys' `Special`

## ADDED Requirements

### Requirement: The gem is drawn in half blocks
At 24 bits and at 256 colors the gem SHALL be drawn from the small table in `carat/domain/start_gem.rb`, two pixels to a cell: `▀` where only the upper pixel shows, `▄` where only the lower one does, `█` where both show in one tone, and `▀` in two colors where they differ, the sparkle staying sapphire. Each of the six reveal steps SHALL show the pixels of its stage: none at the first step (the point alone), the table at the second, the crown's facets at the third, the pavilion from the fourth.

#### Scenario: The gem is drawn in half blocks
- **WHEN** the start screen shows each of its frames on a 24 by 80 terminal at 256 colors
- **THEN** the gem's seven rows from row 4 and column 31 read the test card of the frame's stage, the point alone at the first frame

#### Scenario: A cell where the crown meets the pavilion has two colors
- **WHEN** the last frame shows
- **THEN** the `▀` cells of the crown's left and right facets over the pavilion's are in `StartGemLeft` (`Function` over `Keyword`) and `StartGemRight` (`Keyword` over `Function`), and the cells of the table over the pavilion's centre are `█` in `Operator`

#### Scenario: The triangles stay at 16 colors
- **WHEN** the last frame shows on a terminal of 16 colors
- **THEN** the gem is the triangles `◢◣◥◤` and the blocks of its facets, with no half block

### Requirement: The hints sit in two columns
The key hints of the last frame SHALL stand in two columns of three rows, each a key and its words, under the dim version; under `NO_COLOR` the leader `␣` is spelled `SPC `.

#### Scenario: The hints sit in two columns
- **WHEN** the last frame shows on a 24 by 80 terminal
- **THEN** rows 16 to 18 read a key at column 21 and its words at column 28, then a key at column 42 and its words at column 49

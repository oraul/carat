## MODIFIED Requirements

### Requirement: The palette stands on a depth step
The palette SHALL draw a depth step under its box where the host draws it, at 24 bits and at 256 colors with colors on: one column to the right of it and one row below it, from the column after its left corner and the row after its top border, in the SHADOW group, the box one column narrower and one row shorter so the box and its step keep one free cell on each side. Where the step is not drawn, under `NO_COLOR` and at 16 colors, the box SHALL take the step's column back where its width is the screen's room less the step and not capped at its 89 text cells, so its box spans columns 1 to 78 at 80 by 24 where it spans 1 to 77 at 256 colors, and SHALL be as it was where its width is capped (120, 160); its rows stay within its place. The step SHALL NOT animate.

#### Scenario: The step lies under the palette
- **WHEN** the palette opens at 120 by 36 on a terminal of 24 bits or 256 colors
- **THEN** the box spans rows 2 to 18 and columns 13 to 105, and the SHADOW cells are column 106 on rows 3 to 19 and row 19 on columns 14 to 106

#### Scenario: No step without colors
- **WHEN** the palette opens under `NO_COLOR` or at 16 colors
- **THEN** no cell is drawn in the SHADOW group

#### Scenario: The palette takes the step's column back
- **WHEN** the palette opens at 80 by 24 under `NO_COLOR` or at 16 colors
- **THEN** its box spans columns 1 to 78 and no cell is drawn in the SHADOW group, at 120 by 36 and 160 by 48 its box is as it is at 256 colors

## ADDED Requirements

### Requirement: The float frame answers the depth step's cells
`float_frame(border)` (API 2.24) SHALL answer, beside its edge, padding, and margin, a `step`: 1 where the host draws the depth step of a modal float, at 24 bits and at 256 colors with colors on, and 0 at 16 colors and under `NO_COLOR`, where no step is drawn and the float may use its cells. A failed frame SHALL carry a step of 0.

#### Scenario: The step follows the colour depth
- **WHEN** a plugin asks for the frame at 24 bits, at 256 colors, at 16 colors, and under `NO_COLOR` at 256 colors and at 24 bits
- **THEN** `step` is 1, 1, 0, 0, and 0

#### Scenario: A failed frame takes no step
- **WHEN** the frame request fails
- **THEN** its `step` is 0

#### Scenario: The plugin API is 2.24
- **WHEN** the host's API version is read
- **THEN** it is 2.24, which adds `FloatFrame#step` to 2.23's `side_width`, and a plugin written against an older 2.x still loads

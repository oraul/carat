## MODIFIED Requirements

### Requirement: The gem takes the theme's colors
The start screen's cells SHALL carry the theme's groups: `Operator`, `Function`, and `Keyword` for the facets, `StartGemLeft` and `StartGemRight` for the cells where the crown meets the pavilion, `Type` for the point, `StartSparkle` for the sparkle, `Title` for the wordmark, `MsgDim` for the version, `Special` for the hint keys, and `Comment` for the hint text.

#### Scenario: Colors
- **WHEN** the last frame shows on a 256-color terminal with the default theme
- **THEN** the wordmark's cells carry `Title`, the sparkle's `StartSparkle`, the version's `MsgDim`, and the hint keys' `Special`

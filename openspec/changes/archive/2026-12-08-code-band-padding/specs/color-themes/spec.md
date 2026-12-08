## ADDED Requirements

### Requirement: A band layer keeps a token on the band ground
Every group SHALL have a band id, its id plus `Highlight::BAND_LAYER`, which keeps the group's foreground and attributes and takes `BAND` as its background at 24 bits and at 256 colors unless the group has one of its own; a group with the terminal's foreground SHALL take the palette's text color there. At 16 colors the band id SHALL equal the group. `Highlight.base` SHALL strip the layer, the layers SHALL be 134, 268, 402, 536 for the cursor line, the floats, the sidebar, and the band, and the limit of an id 670.

#### Scenario: A band layer keeps a token on the band ground
- **WHEN** a group is looked up on the band layer in the six palettes
- **THEN** its foreground and attributes are the group's, its background `BAND`'s at 24 bits and 256 colors unless it has its own, at 16 colors it equals the group, and `Highlight.base` strips the layer

### Requirement: The cursor line has an index of its own at 256 colors
At 256 colors the cursor line's index SHALL differ from the page's and from `BAND`'s, in `carat-dark` 233 and in `carat-light` 230, so that a cursor-lit blank prose row and an empty band row read apart; every text group on it SHALL keep 4.5:1 and every decoration group 3:1. The cursor line at 24 bits and at 16 colors SHALL not change.

#### Scenario: The cursor line has an index of its own at 256 colours
- **WHEN** the cursor line's ground is read in `carat-dark` and `carat-light` at 256 colors and at 24 bits
- **THEN** the 256 indexes are 233 and 230, distinct from `BAND`'s 235 and 255 and from the page's 234 and 231, the 24-bit values are #27231f and #f1ebe2, and the contrast rules of the cursor line hold

## ADDED Requirements

### Requirement: A palette row stands on the query's column
Each palette row SHALL keep the row anatomy of the list floats: the left border at b, one cell of padding at b+1, the bar of the selected row at b+2, one space, and the row's text at b+4, the column the typed text of the query row starts at (its prompt `>` stands at b+2). The columns of a row SHALL be counted from that text, so a cut and a matched character move by two cells and the row's width stays the float's. The row `No match` SHALL start at b+4 too.

#### Scenario: The rows share the query's column
- **WHEN** the palette opens at 80, 120, or 160 columns
- **THEN** with the box's left border at b, every row's padding at b+1 is empty, the selected row's bar `▎` is at b+2, a space is at b+3, and the text of every row starts at b+4, the column of the typed text, at columns 14, 15, 16, and 17 for b = 13 at 120

#### Scenario: The empty row shares the query's column
- **WHEN** the palette's typed text matches nothing
- **THEN** `No match` starts at b+4

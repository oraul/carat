## ADDED Requirements

### Requirement: A file preview stands on the list's text column
A file preview, after the joint at column j, SHALL start its text at j+4 with the pad j+1, the bar column j+2, and the space j+3 empty, the column the grep preview's text has. No coloured cell SHALL touch a border.

#### Scenario: The preview text stands at the grep preview's column
- **WHEN** the finder and the grep picker open on a 120-column and a 160-column screen over a file holding `needle one`
- **THEN** the finder's preview text starts at j+4 with the pad, the bar column, and the space empty, at column 63 at 120, the column the grep preview's text starts at

### Requirement: The empty sentence stands on the list's text column
The finder's and the grep picker's empty sentence `No matches  Esc close`, and the grep picker's hint, SHALL start at b+4 after the left border at b, the pad at b+1 and the mark column and a space between, the column a row's text has: its row's text is two spaces, then the sentence.

#### Scenario: The empty sentence stands on the list's column
- **WHEN** the finder or the grep picker opens at 80, 120, or 160 columns and the typed text matches nothing
- **THEN** `No matches  Esc close` starts at column 5, the column of the list text and of the typed text, the padding and the mark column empty

#### Scenario: The grep hint stands on the list's column
- **WHEN** the grep picker opens with no text typed
- **THEN** its hint starts at column 5


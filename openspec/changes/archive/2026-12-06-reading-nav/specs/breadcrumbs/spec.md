## MODIFIED Requirements

### Requirement: A reading view shows a winbar with its section
A window showing a reading view (a scratch buffer of the reading toggle) SHALL give its first two rows to a winbar and a blank row, whatever the number of file windows, unless `option.breadcrumbs` is `never` or the window has fewer than three rows, and show its text from the third row; the blank row stays empty. The winbar SHALL show one space, the file name (the last part of the viewed file's path) in the text color, ` › ` (` > ` under `option.icons ascii`) in the faint tone, and the section the cursor is in, the text of the nearest heading at or above the cursor's row, in the dim tone, on the page's background. With no heading at or above the cursor the section SHALL be the view's title, its first level-one heading (the front matter's `title:` counting as one), and with no title either it SHALL show the file name alone, so the name is shown once and `[reading]` never. A section wider than the room the winbar leaves it SHALL be drawn cut from the left: `…` (`...` under `option.icons ascii`) in the dim tone, then the end of the section that fits, never a cut at the right edge.

#### Scenario: The winbar names the file and the section
- **WHEN** a window shows the reading view of `sample.md`, whose title `Buffer guide` is its first row, with the cursor on it
- **THEN** the window's first row reads ` sample.md › Buffer guide`, its second row is blank, and the text starts on its third row

#### Scenario: The section follows the cursor
- **WHEN** the cursor moves below the heading `Commands`
- **THEN** the winbar's section reads `Commands`

#### Scenario: The title stands before the first heading
- **WHEN** the cursor of a reading view stands above its first heading, on a lead paragraph or on the front matter's row, and the view holds a level-one heading `Buffer guide`
- **THEN** the winbar's section reads `Buffer guide`

#### Scenario: A view with no title shows the name alone
- **WHEN** the cursor stands above the first heading of a view whose headings are all of level 2 or below
- **THEN** the winbar shows the file name alone

#### Scenario: A long section is cut from the left
- **WHEN** the section is longer than the room the winbar leaves it, in a unicode and in an ascii view
- **THEN** the section reads `…` or `...` and then the end of the heading's text, filling the room, and the first words are not drawn

#### Scenario: Never hides the reading winbar
- **WHEN** the configuration holds `option.breadcrumbs never` and a reading view shows
- **THEN** no winbar and no blank row show, and the text starts on the first row

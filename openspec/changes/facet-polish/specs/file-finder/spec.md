## ADDED Requirements

### Requirement: The rows are capped and the title counts lines
At most 200 rows SHALL be kept, and the title SHALL count the matching lines over the lines stored, so a count of lines above 200 shows the cap.

#### Scenario: The rows are capped and the title counts lines
- **WHEN** 250 lines of one file match
- **THEN** 200 rows are kept and the title reads `Grep 250/250`

#### Scenario: The title counts the matching lines over the lines read
- **WHEN** 250 lines of one file and one line of another match
- **THEN** the title reads `Grep 251/251`

### Requirement: The finder is one frame with its keys in the border
The list and the preview of a picker SHALL read as one frame: the preview's box starts in the list's last column, so the two boxes share one edge that the painter joins with `┬` on the top edge and `┴` on the bottom edge (`+` under `option.icons ascii`, no tee under `option.winborder none`, where the boxes keep the column between them), the query on the list's first row, the title on the left with the count. The list's bottom border SHALL hold `⏎ open ^s split ^v vsplit ^t tab` in every picker, dim, from the cell after its corner, and keep it with no preview and across refills.

#### Scenario: The finder is one frame with its keys in the border
- **WHEN** the user presses `<Space>ff` on a 120-column screen in a project with three files
- **THEN** row 1 reads `╭ Files 3/3 ` and dashes up to `┬ docs/guide.md ` and dashes to `╮`, and row 20 reads `╰ ⏎ open ^s split ^v vsplit ^t tab ` and dashes up to `┴` and dashes to `╯`, the keys dim on the float

#### Scenario: The finder's joined frame has one │ between the list and the preview
- **WHEN** the same finder is open
- **THEN** every row between the corners holds one `│` in the column the boxes share

#### Scenario: A finder without a preview keeps its keys
- **WHEN** the screen is 80 columns wide, or the typed text matches no file
- **THEN** the list's bottom border holds the keys and its own corners

#### Scenario: The buffer and grep pickers have the finder's keys
- **WHEN** the user opens the buffer picker or the grep picker
- **THEN** the list's bottom border holds the same keys

#### Scenario: The finder's frame under option.icons ascii
- **WHEN** `option.icons ascii` is set and the finder opens on a 120-column screen
- **THEN** the corners and the joints are `+`, the edges `-` and `|`, and the keys stay in the bottom border

### Requirement: The finder styles its rows only with groups the host resolved
The finder SHALL check the host's answer for the group names `PmenuMarkSel` and `PmenuLabelSel` when it activates, and when either was refused it SHALL style the highlighted row with no span, the selection fill alone, so no request names an unresolved group.

#### Scenario: A host that accepts the group names gets the row's spans
- **WHEN** the finder opens and the highlight moves on a host that resolves both names
- **THEN** each restyle holds the highlighted row's `PmenuMarkSel` span on its bar and `PmenuLabelSel` span on its label

#### Scenario: A host that refuses the group names leaves the selection fill alone
- **WHEN** the finder opens and the highlight moves on a host that refuses both names
- **THEN** each restyle holds no span, every request succeeds, and none names group 0

### Requirement: The grep preview marks its matched line with the sapphire bar alone
The grep preview's matched line, which starts with `▎ `, SHALL have its bar drawn in `PmenuMatch`, sapphire and bold on the float, and its text and every other line in `NormalFloat`, with no fill, after every refill and under every color depth; under `NO_COLOR` the bar SHALL be the plain glyph.

#### Scenario: The preview's matched line has the sapphire bar alone
- **WHEN** the user opens the grep picker on a 120-column screen and types a word one line of the highlighted file holds
- **THEN** the bar cell of the preview's matched line is in `PmenuMatch`, bold, sapphire under truecolor and bold and not reversed at 16 colors, with the padding, the space after the bar, the text, and every other line's cells in `NormalFloat`

#### Scenario: The bar follows the highlight
- **WHEN** the highlight moves to a row of another file
- **THEN** the preview of that file has the bar on its matched line

#### Scenario: The matched line's bar under NO_COLOR
- **WHEN** `NO_COLOR` is set
- **THEN** the bar is the plain glyph in `NormalFloat`

### Requirement: The finder's folders are dim and its matched letters sapphire
Each row of the list SHALL draw the folder of its path (the characters up to and including the last `/`) in `PmenuExtra`, the dim group, the file name in the row's own group, and the letters the typed text matched in `PmenuMatch`, sapphire and bold (`PmenuMatchSel` on the highlighted row, whose folder keeps `PmenuLabelSel`), for a file row and for a grep row alike (a grep row's matched words in its text). The finder SHALL do so only where the host resolved the group names and the row's text is printable ASCII, and under `NO_COLOR` the spans SHALL not be drawn.

#### Scenario: A file row has its folder dim and its matched letters sapphire
- **WHEN** the user types `a` in the file picker
- **THEN** the row `lib/alpha.rb` has `lib/` in `PmenuExtra`, the `a` of `alpha.rb` in `PmenuMatch`, and the rest in `Pmenu`

#### Scenario: The highlighted row keeps its label and shows its matched letters
- **WHEN** the highlighted row is `lib/a.txt`
- **THEN** its folder is in `PmenuLabelSel` and the `a` of `a.txt` in `PmenuMatchSel`

#### Scenario: The matched letters are drawn at every color depth
- **WHEN** the theme is `carat-dark` under truecolor or 16 colors
- **THEN** the matched letter is sapphire and bold under truecolor, and the letter and the folder differ from the file name at 16 colors

#### Scenario: Initials and several terms mark every term's place
- **WHEN** the user types `lb rb`
- **THEN** the `l` and the `b` of `lib/beta.rb` are matched for `lb` and the `rb` at its end

#### Scenario: A grep row has its folder dim and its matched words sapphire
- **WHEN** the user types `needle` in the grep picker
- **THEN** the folder of each row is in `PmenuExtra` and each `needle` of its text in `PmenuMatch`, in `PmenuMatchSel` on the highlighted row

#### Scenario: The spans are not drawn under NO_COLOR
- **WHEN** `NO_COLOR` is set
- **THEN** the folder and the matched letters keep the row's group

## REMOVED Requirements

### Requirement: The rows are capped and the title says so
**Reason**: The grep title counts the matching lines over the lines read (docs/design.md section 1, one Name N/M form).
**Migration**: The requirement The rows are capped and the title counts lines states it.

## MODIFIED Requirements

### Requirement: Space f g opens the grep picker
In normal mode `<leader>fg` SHALL open the finder's content picker: the prompt `> ` and a bordered float titled `Grep L/N` (L matching lines, N lines stored, the one `Name N/M` form of every picker), reading `Type to search the files' lines` until text is typed. The key SHALL be a default binding of the plugin, which the configuration may replace, and the action SHALL be listed in the palette.

#### Scenario: Space f g opens the picker
- **WHEN** the user presses `<Space>fg`
- **THEN** the mode is command-line and a float titled `Grep 0/N` reads `Type to search the files' lines`

### Requirement: The finder's boxes share an edge
The finder SHALL size its boxes from the float frame the host answers, so under every border style the list box starts one column from the screen's left edge, the list box alone ends one column before the screen's right edge, and with the preview the preview box ends one column before the screen's right edge and starts in the list box's last column under a drawn border, sharing its edge, and in the column after the list box under `option.winborder none`. The boxes SHALL never leave a column of the window under them between them.

#### Scenario: The finder boxes share an edge
- **WHEN** the screen is 120 columns wide under the shipped border and the finder opens on a project with a file
- **THEN** the list box spans columns 1 to 59 and the preview box columns 59 to 118, the one border in column 59 drawn `┬` on the top edge

#### Scenario: The finder boxes share an edge without a border
- **WHEN** the screen is 120 columns wide under `option.winborder none` and the finder opens on a project with a file
- **THEN** the list box spans columns 1 to 59 and the preview box columns 60 to 118, no column between them

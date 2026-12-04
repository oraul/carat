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

### Requirement: The finder's empty list names the key that leaves
When no file or line matches the typed text, the list SHALL read the one sentence `No matches  Esc close`, drawn in `PmenuExtra`, the dim group, where the host resolved it, with no row highlighted; the grep picker's hint before any text is typed stays as it is, and under `NO_COLOR` the sentence is plain.

#### Scenario: The finder's empty list names the key that leaves
- **WHEN** the user types `zzz` in the file picker or the grep picker
- **THEN** the list reads `No matches  Esc close` with every cell in `PmenuExtra`

#### Scenario: The empty list under NO_COLOR
- **WHEN** `NO_COLOR` is set and the typed text matches nothing
- **THEN** the sentence is the same and its cells keep the float's group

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

### Requirement: Typing filters the files best match first
Every change of the typed text SHALL filter the listed files again. The text is terms between spaces, and a file SHALL match when its relative path matches every term, in any order, ignoring ASCII case. A text with no term (empty, or only spaces) SHALL list every file in listing order. The highlight SHALL return to the first row. With no match the float SHALL read `No matches  Esc close`.

#### Scenario: Typing filters the files
- **WHEN** the finder lists `lib/alpha.rb`, `lib/beta.rb`, and `docs/guide.md` and the user types `bet`
- **THEN** the float is titled `Files 1/3` and lists only `lib/beta.rb`

#### Scenario: No file matches
- **WHEN** the user types a text no path matches
- **THEN** the float is titled `Files 0/M` and reads `No matches  Esc close`

#### Scenario: A query of spaces lists every file in listing order
- **WHEN** the user types only spaces
- **THEN** every file is listed in listing order

#### Scenario: Ten thousand files are listed and filtered
- **WHEN** the project holds 10,000 files and the user types two letters
- **THEN** the finder lists all 10,000 and shows the matches of the two letters

### Requirement: A pick opens in the window, a split, a vertical split, or a tab page
`<CR>` SHALL close the finder and open the highlighted file in the editing window; `<C-x>` and `<C-s>` in a horizontal split of it, `<C-v>` in a vertical split, and `<C-t>` as a tab, as the next requirement says. The mode SHALL be normal afterwards and the floats gone. `<CR>` with no match SHALL keep the finder open on the typed text: the prompt with the same text, the float reading `No matches  Esc close`, and nothing opened, so a typo costs only the keys that fix it.

#### Scenario: Enter opens the file
- **WHEN** the user types `bet` and presses `<CR>`
- **THEN** the current buffer is `lib/beta.rb`, in the same window, in normal mode, and no float shows

#### Scenario: Ctrl-X opens it in a split
- **WHEN** the user presses `<C-x>` on a highlighted file
- **THEN** the window is split and the new, current window shows the file

#### Scenario: Ctrl-V opens it in a vertical split
- **WHEN** the user presses `<C-v>` on a highlighted file
- **THEN** the window is split side by side and the new, current window shows the file

#### Scenario: Ctrl-T opens it in a tab page
- **WHEN** `option.gt tabpages` is set and the user presses `<C-t>` on a highlighted file
- **THEN** a second tab page is current and shows the file

#### Scenario: Enter with no match opens nothing
- **WHEN** nothing matches and the user presses `<CR>`
- **THEN** no file is opened and the current buffer is unchanged

#### Scenario: Enter with no match keeps the finder open
- **WHEN** the user presses `<C-p>`, types `zzqx`, which no file matches, and presses `<CR>`
- **THEN** the mode is still command-line with the prompt reading `> zzqx`, the float reads `No matches  Esc close`, and the current buffer is unchanged

#### Scenario: The query is kept for a correction
- **WHEN** after `<C-p>zzqx<CR>` the user presses `<BS>` four times and types `bet`, then `<CR>`
- **THEN** the current buffer is `lib/beta.rb` and no float shows

### Requirement: Typing lists the matching lines best first
Every change of the typed text SHALL list again, among the stored lines the key checks within its per-key bound, the lines that hold every term of the text as a substring, in any order, ignoring ASCII case; the terms are the runs of bytes between spaces, and a text with no term lists nothing. Each row SHALL show the file's path, the line number, and the line's text. With no match the float SHALL read `No matches  Esc close`. Letters that appear in order but not together SHALL NOT match.

#### Scenario: Typing lists the matching lines best first
- **WHEN** the user types `hello`
- **THEN** the rows run from the line holding it as a whole word on the shorter path to the lines on longer paths, equal paths in listing order

#### Scenario: Scattered letters do not match
- **WHEN** the user types `wrt` and no line holds those three bytes together
- **THEN** the float reads `No matches  Esc close`

#### Scenario: Two terms match in any order
- **WHEN** the user types `open explorer` or `explorer open` and a line reads `explorer open`
- **THEN** the line is listed for both, and a line holding only one of the terms is not listed

#### Scenario: Case is ignored in the query
- **WHEN** the user types `EXPLORER`
- **THEN** the same rows are listed as for `explorer`

#### Scenario: A query of only spaces lists nothing
- **WHEN** the user types spaces only
- **THEN** the float reads `Type to search the files' lines`

#### Scenario: No line matches
- **WHEN** the user types a text no line holds
- **THEN** the float reads `No matches  Esc close`

### Requirement: A path matches a term as a substring or as runs at word starts
A path SHALL match a term in one of two ways and in no other: the term is a contiguous substring of the path, or it is at most four contiguous runs, in order, each run after the first starting at a segment or word start (the first byte, after `/`, `_`, `-`, `.`, or a space, or an uppercase letter after a lowercase one), as initials do. A run that starts inside a word SHALL NOT match.

#### Scenario: Initials match
- **WHEN** the finder lists `lib/alpha.rb`, `lib/beta.rb`, and `docs/guide.md` and the user types `la`
- **THEN** the float is titled `Files 1/3` and lists only `lib/alpha.rb`

#### Scenario: A run that starts mid-word does not match
- **WHEN** the finder lists `lib/alpha.rb`, `lib/beta.rb`, and `docs/guide.md` and the user types `ibh`
- **THEN** the float is titled `Files 0/3` and reads `No matches  Esc close`

#### Scenario: A scattered path is not listed
- **WHEN** the finder lists `ezzzxpzzzlzzzozzzrzzezrrr` and the user types `explorer`
- **THEN** that path is not listed

#### Scenario: Two terms match in any order
- **WHEN** the finder lists `lib/beta.rb` and the user types `beta lib` or `lib beta`
- **THEN** `lib/beta.rb` is listed, and a path that lacks one of the terms is not

#### Scenario: A multi-byte path matches by its bytes
- **WHEN** the finder lists `src/café.rb` and `src/cafe.rb` and the user types `café`
- **THEN** only `src/café.rb` is listed

#### Scenario: Case is ignored
- **WHEN** the finder lists `lib/beta.rb` and the user types `BET`
- **THEN** the float lists `lib/beta.rb`

### Requirement: The highlighted row is the sapphire bar, the selection fill, and a bold label
In every picker of the finder the highlighted row SHALL start with `▎ `, the others with two spaces, no row with `> `. It SHALL be drawn in the selection fill (`PmenuSel`), its `▎` in `PmenuMarkSel` and its label in `PmenuLabelSel`, the other rows in `Pmenu`, at every color depth, under `NO_COLOR`, under `option.icons ascii`, and after every refill. An empty list SHALL show no highlighted row.

#### Scenario: The selected row under truecolor
- **WHEN** the user presses `<Space>ff` in a project with three files on a 24-bit terminal
- **THEN** the first row reads `▎ docs/guide.md`, its `▎` cell is in `PmenuMarkSel` in the theme's sapphire on the selection color and bold, its label cells in `PmenuLabelSel`, bold on the selection color, the float's padding on that row in `PmenuSel`, and the second row in `Pmenu` with no `>` on any row

#### Scenario: The selected row at 16 colors
- **WHEN** the same finder is drawn at 16 colors
- **THEN** the `▎` and label cells carry their groups, whose 16-color attributes are reverse and bold

#### Scenario: The selected row under NO_COLOR
- **WHEN** `NO_COLOR` is set and the user presses `<Space>ff`
- **THEN** the first row reads `▎ docs/guide.md`, its `▎` cell in `PmenuMarkSel` and its label in `PmenuLabelSel`, bold

#### Scenario: The selected row under option.icons ascii
- **WHEN** `option.icons ascii` is set and the user presses `<Space>fr` after opening `lib/beta.rb`
- **THEN** the edge is drawn in `+`, `-`, and `|`, the first row reads `▎ lib/beta.rb` with its `▎` in `PmenuMarkSel` and its label in `PmenuLabelSel`

#### Scenario: The style follows the highlight
- **WHEN** the user presses `<Space>ff` and then `<C-n>`
- **THEN** the second row is the one in `PmenuMarkSel` and `PmenuLabelSel` and the first is in `Pmenu`, reading `  docs/guide.md`

#### Scenario: A grep row is styled as a file row
- **WHEN** the user presses `<Space>fg` and types a word one line holds
- **THEN** the highlighted grep row starts with `▎ ` and is drawn in `PmenuMarkSel` and `PmenuLabelSel`

#### Scenario: No match shows no highlighted row
- **WHEN** the typed text matches no file
- **THEN** the float reads `No matches  Esc close` in `PmenuExtra`

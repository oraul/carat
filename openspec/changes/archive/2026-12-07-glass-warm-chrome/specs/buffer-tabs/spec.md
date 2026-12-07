## ADDED Requirements

### Requirement: A reading view's tab is the active tab
While a reading view is the current window's buffer, the tab of the listed file it shows SHALL be the selected tab, in `TabLineSel` like every active tab, and the other tabs in `TabLine`; with no listed file of that path no tab SHALL be selected. A reading view SHALL cost no allocation to find its file.

#### Scenario: A reading view of a listed file
- **WHEN** "docs/guide.md" and "b.txt" are listed and the current window shows the reading view of "docs/guide.md"
- **THEN** the tab of "guide.md" is in `TabLineSel` and the tab of "b.txt" in `TabLine`

## MODIFIED Requirements

### Requirement: A tab is a name and a mark, with no icon
Each tab SHALL read a space, the last segment of the path or `[No Name]`, a space, the `modified` icon or a space, and a space, in list order, with no file icon, gem, or separator glyph, so the label starts on column 1 (the editor's first column plus one), the mark of a 10-cell name sits on column 12 with column 13 free, and two tabs stand two blank cells apart. The current tab SHALL be in `TabLineSel`, bold on the editor's background with no accent fill; the others in `TabLine`. Under 16 colors and NO_COLOR the row SHALL have no fill, the current tab bold and every other name in `Normal`.

#### Scenario: Two tabs, one modified
- **WHEN** "src/a.rb" is modified and "b.txt" is current
- **THEN** row 0 reads " a.rb ●  b.txt" from column 0, the label at column 1 and the mark at column 6, the second tab in the selected group, with no `│` in the row

#### Scenario: A 10-cell name
- **WHEN** a modified file with a 10-cell name is listed before "b.txt"
- **THEN** its mark is at column 12, column 13 is blank inside the same tab, and the next label starts at column 15

#### Scenario: The selected tab has no icon and no fill
- **WHEN** "a.rb" is current among two listed files
- **THEN** every cell of its tab is in `TabLineSel`, the other tab is in `TabLine`, and no cell of either is a file icon

#### Scenario: Tabs under every icon set
- **WHEN** "a.txt" is current among "a.txt" and "b.txt", with the unicode, nerd, or ascii icons
- **THEN** row 0 reads " a.txt    b.txt" from column 0, with no icon, gem, `|`, or `*`

#### Scenario: The tab row at 16 colors and NO_COLOR
- **WHEN** two files are listed and the frame is drawn with 16 colors, and again with NO_COLOR
- **THEN** the selected tab is in `TabLineSel`, the other tab is in `Normal`, and the cells past the tabs are in `Normal`, with no `TabLineFill`

#### Scenario: The first tab beside a sidebar
- **WHEN** the tabs row is painted from column 14
- **THEN** the first label is at column 15

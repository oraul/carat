## MODIFIED Requirements

### Requirement: Frame layout for several windows
The frame SHALL show every window in its own rectangle: stacked windows are divided by a separator row across the upper window's width, side-by-side windows by one separator column down to the status bar, every separator in `WinSeparator` but a sidebar's edge. The separators SHALL be the horizontal and vertical lines of the border style of `option.winborder` (`─` and `│` for `rounded` and `single`, `═` and `║` for `double`), the single lines `─` and `│` for `none` and `solid`, which draw no line, and `-` and `|` with `option.icons ascii`. Each window SHALL have its own gutter and text area, rows past its buffer's end SHALL show "~" (blank in a sidebar), and the message row SHALL stay the last row.

#### Scenario: Two stacked windows
- **WHEN** the lines ["one", "two", "three"] are shown in a window split horizontally in a 9-row, 14-column frame
- **THEN** rows 0 to 2 read "  1 one", "  2 two", "  3 three", row 3 is a separator row of "─" in `WinSeparator`, rows 4 to 6 read the same three lines, row 7 is the status bar, and row 8 is the message row

#### Scenario: Two windows side by side
- **WHEN** the lines ["one", "two"] are shown in a window split vertically in a 6-row, 21-column frame
- **THEN** row 0 reads "  1 one   │  1 one", with the separator at column 10 in `WinSeparator`, row 4 is the status bar across all 21 columns, and row 5 is the message row

#### Scenario: ASCII separators
- **WHEN** `option.icons` is "ascii" and a window is split vertically and then horizontally
- **THEN** the separator column reads "|" and the separator row reads "-" across its width, both in `WinSeparator`

#### Scenario: Separators follow the border style
- **WHEN** `option.winborder` is `double` and a window is split vertically and then horizontally
- **THEN** the separator column reads "║" and the separator row reads "═", both in `WinSeparator`

#### Scenario: A style with no line keeps the single lines
- **WHEN** `option.winborder` is `none` or `solid` and a window is split vertically and then horizontally
- **THEN** the separator column reads "│" and the separator row reads "─", both in `WinSeparator`

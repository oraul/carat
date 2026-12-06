## MODIFIED Requirements

### Requirement: The theme option selects a shipped theme
The `option.theme` line of the configuration SHALL select the palette: Carat's own `carat-dark` (the default) and `carat-light`, `carat-blue` (Carat's blue palettes, kept as a theme of its own), or `one_dark`, `one_light`, `dark_plus`, or `light_plus`; an unknown name SHALL be reported as `file:line: unknown theme NAME` and keep the theme set before it. When the terminal reports its background, `carat-dark` and `carat-light` SHALL be drawn as one family, `carat-light` for a light report and `carat-dark` for a dark one, `carat-blue` as its light or dark variant by the same report, and with no report as the palette the option names; `one_dark`, `one_light`, `dark_plus`, and `light_plus` SHALL be drawn as named whatever the report. The option and `:set theme?` SHALL keep the name the user set, not the variant drawn.

#### Scenario: Default theme
- **WHEN** the editor starts with the shipped configuration
- **THEN** the colors are those of `carat-dark`

#### Scenario: Light theme
- **WHEN** a configuration line is "option.theme light_plus"
- **THEN** the Comment group is written with `light_plus`'s comment color

#### Scenario: Alias
- **WHEN** a configuration line is "option.theme carat-light"
- **THEN** the colors are those of Carat's own `carat-light`, which is no alias: its colors differ from `one_light`'s

#### Scenario: Unknown theme
- **WHEN** the project file's first line is "option.theme solarized"
- **THEN** ".caratrc:1: unknown theme solarized" is reported and the colors are those of `carat-dark`

#### Scenario: The reported background picks the carat palette
- **WHEN** the terminal reports a light background with `option.theme carat-dark`, or a dark one with `option.theme carat-light`
- **THEN** the colors are those of `carat-light` for the light report and `carat-dark` for the dark one

#### Scenario: No report keeps the named palette
- **WHEN** the terminal reports no background
- **THEN** the colors are those of the palette `option.theme` names, `carat-dark` by default

#### Scenario: The other palettes ignore the report
- **WHEN** the terminal reports a light or a dark background with `option.theme one_dark`, `one_light`, `dark_plus`, or `light_plus`
- **THEN** the colors are those of the palette named

#### Scenario: carat-blue is a shipped theme
- **WHEN** a configuration line is "option.theme carat-blue"
- **THEN** no problem is reported and the colors are today's blue palette: its dark array for a dark report or none, its light array for a light report

### Requirement: The colorscheme command switches the palette at once
`:colo[rscheme] <name>` SHALL make the shipped palette of that name the theme at once: the next frame SHALL be drawn in full, every cell in its group's colors in the new palette at the terminal's color depth, the background option kept, as at startup. `:set theme=<name>` and `:set background=<word>` SHALL repaint in the same way. A background the terminal reports after the first frame SHALL repaint once, in the palette the report picks, and the same report again SHALL repaint nothing.

#### Scenario: Switching to each shipped palette
- **WHEN** `:colorscheme <name>` is run for each shipped palette name, from another palette, at 256 colors
- **THEN** the message row is empty, `:colorscheme` shows `<name>`, and the frame is written in full with every group it holds in `<name>`'s sequences

#### Scenario: Switching at 16 colors
- **WHEN** the palette changes on a terminal of 16 colors
- **THEN** the next frame is written in full with each group in the new palette's 16-color sequence

#### Scenario: Set theme repaints
- **WHEN** `:set theme=one_dark` is run
- **THEN** the frame is written in full with every group it holds in `one_dark`'s sequences

#### Scenario: Set background repaints
- **WHEN** `:set bg=terminal` is run
- **THEN** the frame is written in full and a Normal cell is preceded by `\e[0m`, the terminal's own colors

#### Scenario: A reported background repaints once
- **WHEN** the terminal answers "light" after the first frame with `option.theme carat-dark`, and a frame is drawn, and another frame is drawn
- **THEN** the first of them is written in full in `carat-light`'s sequences and the second is not, and `:set theme?` still shows `carat-dark`

### Requirement: The mode pills read on their accents
In every shipped palette the mode pills SHALL be drawn bold, the pill of normal mode, which operator-pending shares, quiet: the palette's text color on its pill fill (`PILL`, the selection's tone, 1.15:1 against the bar) and, at 16 colors, black on index 4; the other pills SHALL keep a strong accent under the palette's color for text on it: green for insert, purple for visual, red for replace, and cyan for the command line and every query picker's prompt. A fill so means "not normal mode". Every pill SHALL read at 4.5:1 or more at 24-bit and 256 colors.

#### Scenario: Every palette's pills pass
- **WHEN** the contrast of the five pill groups of the six shipped palettes is measured
- **THEN** none is below 4.5:1

#### Scenario: The command pill is cyan
- **WHEN** the command line or a query picker's prompt is open in any shipped palette
- **THEN** the pill is drawn in `StatusLineModeCommand`, the palette's text on a strong accent over its cyan, bold

#### Scenario: The normal pill is quiet
- **WHEN** `carat-dark` or `carat-light` is drawn and the editor is in normal or operator-pending mode
- **THEN** the pill is drawn in `StatusLineModeNormal`, the palette's text color bold on #3d322b (#dec5b1 in `carat-light`), and at 16 colors black on index 4, while the insert, visual, replace, and command pills keep their filled accents

### Requirement: Markup groups for documentation
The group table SHALL hold thirteen markup groups after the file-icon groups: Neovim's tree-sitter captures for the first six, the reading view's tones after them. Every shipped palette SHALL color each on its own roles, each on roles the palette holds, and each SHALL show at 16 colors by a basic color or an attribute. A plugin token MAY carry a markup group.

#### Scenario: The markup groups by name
- **WHEN** the group names after the file-icon groups are listed
- **THEN** they are `@markup.heading`, `@markup.strong`, `@markup.italic`, `@markup.raw`, `@markup.link.label`, `@markup.raw.block`, `@markup.heading.title`, `@markup.heading.minor`, `@markup.mark`, `@markup.raise`, `@markup.strikethrough`, `@markup.raise.label`, and `@markup.quote`, and a plugin token may name each

#### Scenario: The markup groups' looks
- **WHEN** `one_dark` is drawn
- **THEN** `@markup.heading` is the text color with no bold at 24 bits and 256 colors (bold at 16 colors, where nothing else shows it), `@markup.strong` the text color and bold, `@markup.italic` the text color and italic, `@markup.raw` its own text color (`RAW_FG`) on the raise (`RAISE`, the float's own `RAISE_FLOAT` inside a float), `@markup.link.label` the text color and underlined, and `@markup.raw.block` dim gray

#### Scenario: The reading tones' looks
- **WHEN** `carat-dark` is drawn
- **THEN** `@markup.heading.title` is the text color and bold, `@markup.heading.minor` and `@markup.strikethrough` are dim, `@markup.mark` is faint, `@markup.raise` is the text color on the band ground (`BAND`), `@markup.raise.label` is faint on the band ground, and `@markup.quote` is dim and italic

### Requirement: Editor highlights take their colors from the theme
The status lines, the tab line, the line numbers, the sign column, the selection, and error messages SHALL be written in the colors and attributes the theme gives their groups.

#### Scenario: Status line
- **WHEN** a frame with a status line is written in truecolor with `carat-dark`
- **THEN** the status line's cells are preceded by the foreground and background of `carat-dark`'s StatusLine

#### Scenario: Rows past the end draw nothing
- **WHEN** a buffer shorter than its window is drawn
- **THEN** the rows past its last line hold no `~` and no other glyph, and are blank in the editor's own ground

## ADDED Requirements

### Requirement: The shared groups take the Glass warm rows
Every palette SHALL draw `FloatTitle` in the text color on the float's ground, bold, `PmenuMatch` in the accent (`MARK`) on the float's ground, regular and bold only at 16 colors (`PmenuMatchSel` staying the text color), `@markup.raw` and `@markup.raise` as the markup requirement says, and the editor SHALL know two more UI groups after `SidebarBranch`, `StartSparkle` (the accent, no ground of its own) and `Shadow` (`SHADOW_FG` on `SHADOW`, the depth step under modal floats, shown at 24 bits and 256 colors and off at 16 colors); the syntax groups SHALL then start at 77. A group's float layer for `@markup.raw` SHALL take `RAISE_FLOAT` for its ground.

#### Scenario: A float's title and matched letters
- **WHEN** `carat-dark` is drawn at 24 bits
- **THEN** `FloatTitle` is #ded6ca bold on #2a2622 and `PmenuMatch` is #d97757, not bold, on #2a2622, bold at 16 colors

#### Scenario: A code span in a float
- **WHEN** a code span is drawn in a float of `carat-dark`
- **THEN** its ground is #393530, the palette's `RAISE_FLOAT`, and its text #ded6ca

#### Scenario: Two new UI groups
- **WHEN** the group names after `SidebarBranch` are listed
- **THEN** they are `StartSparkle` and `Shadow`, `Comment` is the first syntax group, and a plugin token may name neither

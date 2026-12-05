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

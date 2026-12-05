## MODIFIED Requirements

### Requirement: Markup groups for documentation
The group table SHALL hold thirteen markup groups after the file-icon groups: Neovim's tree-sitter captures for the first six, the reading view's tones after them. Every shipped palette SHALL color each on its own roles, with no new colour value and no new role, and each SHALL show at 16 colors by a basic color or an attribute. A plugin token MAY carry a markup group.

#### Scenario: The markup groups by name
- **WHEN** the group names after the file-icon groups are listed
- **THEN** they are `@markup.heading`, `@markup.strong`, `@markup.italic`, `@markup.raw`, `@markup.link.label`, `@markup.raw.block`, `@markup.heading.title`, `@markup.heading.minor`, `@markup.mark`, `@markup.raise`, `@markup.strikethrough`, `@markup.raise.label`, and `@markup.quote`, and a plugin token may name each

#### Scenario: The markup groups' looks
- **WHEN** `one_dark` is drawn
- **THEN** `@markup.heading` is the text color with no bold at 24 bits and 256 colors (bold at 16 colors, where nothing else shows it), `@markup.strong` the text color and bold, `@markup.italic` the text color and italic, `@markup.raw` the text color on the float's background, `@markup.link.label` the text color and underlined, and `@markup.raw.block` dim gray

#### Scenario: The reading tones' looks
- **WHEN** `carat-dark` is drawn
- **THEN** `@markup.heading.title` is the text color and bold, `@markup.heading.minor` and `@markup.strikethrough` are dim, `@markup.mark` is faint, `@markup.raise` is the text color on the float's background, `@markup.raise.label` is faint on the float's background, and `@markup.quote` is dim and italic

### Requirement: Text groups meet WCAG AA contrast
In every shipped palette, drawn with the theme's background, every group that carries text SHALL have a contrast ratio of at least 4.5:1, and every decoration group (`NonText`, `EndOfBuffer`, `WinSeparator`, `FloatBorder`, `Whitespace`, `SignColumn`, the file-icon groups, the reading marks) at least 3:1, at 24-bit colors and the 256 written. `TabLineFill`, `PmenuSbar`, and `PmenuThumb` are exempt; the guides, Carat's `Whitespace`, Carat's `WinSeparator`, and float borders have their own rules.

#### Scenario: Every palette passes
- **WHEN** the contrast of every group of `carat-dark`, `carat-light`, `one_dark`, `one_light`, `dark_plus`, and `light_plus` is measured
- **THEN** no text group is below 4.5:1 and no decoration group below 3:1

#### Scenario: The reading marks are decorations
- **WHEN** the contrast of `@markup.mark` and `@markup.raise.label` is measured in any shipped palette
- **THEN** it is at least 3:1, since they carry bullets, rules, and a band's label in the faint tone as the line numbers do

#### Scenario: Comments are readable
- **WHEN** the contrast of `carat-dark`'s Comment is measured
- **THEN** it is at least 4.5:1

### Requirement: Groups in a float stay readable over its background
A syntax or markup group drawn inside a float SHALL keep its foreground and attributes and take NormalFloat's background unless it has a background of its own. In every shipped palette, drawn with the theme's background, every syntax and markup group that carries text SHALL have a contrast of at least 4.5:1 over that background, and the two reading decoration groups `@markup.mark` and `@markup.raise.label` at least 3:1, at 24-bit colors and at the 256 colors written for them.

#### Scenario: Every palette passes in a float
- **WHEN** the contrast of every syntax and markup group of the six shipped palettes is measured over the float background
- **THEN** no text group is below 4.5:1 and `@markup.mark` and `@markup.raise.label` are not below 3:1

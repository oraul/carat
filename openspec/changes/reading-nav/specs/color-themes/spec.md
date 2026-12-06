## MODIFIED Requirements

### Requirement: Markup groups for documentation
The group table SHALL hold fourteen markup groups after the file-icon groups: Neovim's tree-sitter captures for the first six, the reading view's tones after them. Every shipped palette SHALL color each on its own roles, each on roles the palette holds, and each SHALL show at 16 colors by a basic color or an attribute. A plugin token MAY carry a markup group.

#### Scenario: The markup groups by name
- **WHEN** the group names after the file-icon groups are listed
- **THEN** they are `@markup.heading`, `@markup.strong`, `@markup.italic`, `@markup.raw`, `@markup.link.label`, `@markup.raw.block`, `@markup.heading.title`, `@markup.heading.minor`, `@markup.mark`, `@markup.raise`, `@markup.strikethrough`, `@markup.raise.label`, `@markup.quote`, and `@markup.table.head`, and a plugin token may name each

#### Scenario: The markup groups' looks
- **WHEN** `one_dark` is drawn
- **THEN** `@markup.heading` is the text color with no bold at 24 bits and 256 colors (bold at 16 colors, where nothing else shows it), `@markup.strong` the text color and bold, `@markup.italic` the text color and italic, `@markup.raw` its own text color (`RAW_FG`) on the raise (`RAISE`, the float's own `RAISE_FLOAT` inside a float), `@markup.link.label` the text color and underlined, and `@markup.raw.block` dim gray

#### Scenario: The reading tones' looks
- **WHEN** `carat-dark` is drawn
- **THEN** `@markup.heading.title` is the text color and bold, `@markup.heading.minor` and `@markup.strikethrough` are dim, `@markup.mark` is faint, `@markup.raise` is the text color on the band ground (`BAND`), `@markup.raise.label` is faint on the band ground, `@markup.quote` is dim and italic, and `@markup.table.head` is dim, bold only at 16 colors

# icons Specification

## Purpose
Icons are the glyphs the editor and its plugins show for folders, files, file types, and diagnostics, chosen by name from one of three sets so a terminal without a Nerd Font still shows something sensible.

## Requirements

### Requirement: The icons option selects the icon set
The option "icons" SHALL take the values "unicode", "nerd", and "ascii", "unicode" being the default, and SHALL be read from the `option.icons` line of the configuration; "nerd" SHALL stay selectable by that line; any other value SHALL be reported as `file:line: unknown icon set NAME` and keep the set before it.

#### Scenario: Default set
- **WHEN** the shipped configuration is loaded
- **THEN** the icons option is "unicode"

#### Scenario: Nerd stays selectable
- **WHEN** the project file's first line is "option.icons nerd"
- **THEN** the icons option is "nerd", no problem is reported, and "folder_closed" yields the nerd glyph U+F07B

#### Scenario: Invalid value
- **WHEN** the project file's first line is "option.icons emoji"
- **THEN** the icons option stays "unicode" and ".caratrc:1: unknown icon set emoji" is reported

### Requirement: The icon table maps names to one glyph per set
The table SHALL hold, for each set, a glyph for the names folder_closed, folder_open, file, symlink, modified, current, error, warning, info, hint, ruby, json, markdown, toml, makefile, shell, c, yaml, git, lock, and default. The nerd set SHALL use Nerd Font code points in the private use areas, the unicode set SHALL use triangles, bullets, bars, and geometric shapes outside the private use areas, but for the shell's `$`, which has no emoji form, and the ascii set SHALL use ASCII characters only. An unknown name SHALL yield the empty string.

#### Scenario: Every name in every set
- **WHEN** each listed name is looked up in each set
- **THEN** each yields a non-empty glyph, the nerd glyphs are in the private use areas, the ascii glyphs are ASCII, and the unicode glyphs are neither but for the shell's `$`

#### Scenario: Ascii folder
- **WHEN** "folder_closed" is looked up in the ascii set
- **THEN** the glyph is ">"

#### Scenario: Current marker
- **WHEN** "current" is looked up in the ascii set and in the unicode set
- **THEN** the glyphs are "|" and "▎", the bar of a current row, never a chevron

#### Scenario: Unknown name
- **WHEN** "nope" is looked up
- **THEN** the glyph is ""

### Requirement: Plugins get icons by name through the host
A plugin SHALL ask the host for an icon by name and receive the glyph of the configured set, never choosing a code point itself, so changing the option switches every icon in the editor.

#### Scenario: Switching the set
- **WHEN** the hello plugin greets with icons "nerd" and again with icons "ascii"
- **THEN** the first message starts with the nerd info glyph and the second with "i"

### Requirement: Private use area glyphs are one cell wide
Code points U+E000 to U+F8FF and U+F0000 to U+FFFFD SHALL have display width 1, so a Nerd Font glyph takes one cell in the frame.

#### Scenario: Nerd glyph width
- **WHEN** the display width of U+F07B and of U+F0001 is computed
- **THEN** both are 1

### Requirement: The icon table holds the completion kinds
The table SHALL also hold, in each set, a glyph for the completion kind names kind_text, kind_method, kind_function, kind_constructor, kind_field, kind_variable, kind_class, kind_module, kind_property, kind_keyword, kind_snippet, and kind_constant. The nerd set SHALL use private use area glyphs, kind_method, kind_function, and kind_constructor each its own, one cell wide, from the range U+EA60 to U+EBEB, and the unicode and ascii sets SHALL use the same letter, so no kind shares a mark with another icon.

#### Scenario: Every kind in every set
- **WHEN** each kind name is looked up in each set
- **THEN** each yields a non-empty glyph, the nerd glyphs are in the private use areas, and the unicode and ascii glyphs are the same ASCII letter

#### Scenario: A completion kind
- **WHEN** "kind_function" is looked up in the ascii set and "kind_class" in the unicode set
- **THEN** the glyphs are "f" and "C"

#### Scenario: The nerd kinds each have their own glyph
- **WHEN** "kind_method", "kind_function", and "kind_constructor" are looked up in the nerd set
- **THEN** the three glyphs differ from one another and from every other kind's, and each is one code point from U+EA60 to U+EBEB

### Requirement: The default set's glyphs take one cell in any font
Every glyph of the default set, "unicode", SHALL be a single character of display width 1 outside the private use areas, so a terminal font without Nerd Font glyphs draws every icon in one cell.

#### Scenario: Every default glyph is one cell outside the private use areas
- **WHEN** each icon name is looked up in the default set
- **THEN** each glyph is one character whose display width is 1 and whose code point is in neither private use area

### Requirement: The icon table holds the branch counts
The table SHALL hold, for each set, a glyph for the names `ahead` and `behind`: a Nerd Font arrow in the private use areas in the nerd set, `↑` and `↓` in the unicode set, and `^` and `v` in the ascii set.

#### Scenario: The ahead and behind glyphs per set
- **WHEN** "ahead" and "behind" are looked up in the unicode and the ascii sets
- **THEN** they are "↑" and "↓", then "^" and "v"

### Requirement: The icon table holds the git line signs
The table SHALL hold, for each set, a glyph for the names `git_added`, `git_changed`, `git_deleted`, and `git_topdelete`: a Nerd Font diff glyph in the private use areas in the nerd set (`git_topdelete` sharing `git_deleted`'s), `▎`, `╏`, `▁`, and `▔` in the unicode set, and `+`, `~`, `_`, and `'` in the ascii set; the scrollbar thumb's `┃` SHALL be no icon's.

#### Scenario: The git sign glyphs per set
- **WHEN** "git_added", "git_changed", "git_deleted", and "git_topdelete" are looked up in the unicode and the ascii sets
- **THEN** they are "▎", "╏", "▁", and "▔", then "+", "~", "_", and "'"

### Requirement: Each glyph of the default set has one meaning
In the unicode set `◆` SHALL be held by `info` alone, `▸` by `folder_closed` alone, `◇` by `hint` alone, `≡` by `json`, `toml`, and `yaml`, which are data, and `•` by `file`, `default`, `makefile`, and `c`; `▎` SHALL be held by `current` and `git_added`, no icon SHALL hold the AI's `◈`, the AI's `✦`, `▣`, or the scrollbar thumb's `┃`, and in the ascii set `+` SHALL be held by `git_added` alone.

#### Scenario: A clash settled
- **WHEN** the names holding `◆`, `◈`, `✦`, `▣`, `▸`, `◇`, `≡`, `•`, `▎`, and `┃` in the unicode set and `+` in the ascii set are listed
- **THEN** they are `info`, none, none, none, `folder_closed`, `hint`, `json`, `toml`, and `yaml`, `file`, `default`, `makefile`, and `c`, `current` and `git_added`, none, and `git_added`

### Requirement: The unicode set draws the refreshed glyphs
The unicode set SHALL draw `↦` for `symlink`, so `→` is the whitespace mark alone, `$` for `shell`, `≡` for `json`, `toml`, and `yaml`, `•` for `makefile` and `c`, and `╏` for `git_changed`, a shape apart from the added sign's `▎` and from the indent guide's `┊`; it SHALL draw none of `▹ ▿ ◦ ◌ ⇡ ⇣ ✕ ℂ ⊡ ⊞ ≣`.

#### Scenario: The seven changes
- **WHEN** "symlink", "shell", "json", "toml", "yaml", "makefile", "c", and "git_changed" are looked up in the unicode set
- **THEN** they are "↦", "$", "≡", "≡", "≡", "•", "•", and "╏"

#### Scenario: A rejected glyph
- **WHEN** each name is looked up in the unicode set
- **THEN** none of the names holds `▹`, `▿`, `◦`, `◌`, `⇡`, `⇣`, `✕`, `ℂ`, `⊡`, `⊞`, or `≣`

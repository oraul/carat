## MODIFIED Requirements

### Requirement: The icon table maps names to one glyph per set
The table SHALL hold, for each set, a glyph for the names folder_closed, folder_open, file, symlink, modified, current, error, warning, info, hint, ruby, json, markdown, toml, makefile, shell, c, yaml, git, lock, and default. The nerd set SHALL use Nerd Font code points in the private use areas, the unicode set SHALL use triangles, bullets, and geometric shapes outside the private use areas, and the ascii set SHALL use ASCII characters only. An unknown name SHALL yield the empty string.

#### Scenario: Every name in every set
- **WHEN** each listed name is looked up in each set
- **THEN** each yields a non-empty glyph, the nerd glyphs are in the private use areas, the ascii glyphs are ASCII, and the unicode glyphs are neither

#### Scenario: Ascii folder
- **WHEN** "folder_closed" is looked up in the ascii set
- **THEN** the glyph is ">"

#### Scenario: Current marker
- **WHEN** "current" is looked up in the ascii set and in the unicode set
- **THEN** the glyphs are "|" and "▎", the bar of a current row, never a chevron

#### Scenario: Unknown name
- **WHEN** "nope" is looked up
- **THEN** the glyph is ""

### Requirement: The icon table holds the completion kinds
The table SHALL also hold, in each set, a glyph for the completion kind names kind_text, kind_method, kind_function, kind_constructor, kind_field, kind_variable, kind_class, kind_module, kind_property, kind_keyword, kind_snippet, and kind_constant. The nerd set SHALL use private use area glyphs, and the unicode and ascii sets SHALL use the same letter, so no kind shares a mark with another icon.

#### Scenario: Every kind in every set
- **WHEN** each kind name is looked up in each set
- **THEN** each yields a non-empty glyph, the nerd glyphs are in the private use areas, and the unicode and ascii glyphs are the same ASCII letter

#### Scenario: A completion kind
- **WHEN** "kind_function" is looked up in the ascii set and "kind_class" in the unicode set
- **THEN** the glyphs are "f" and "C"

### Requirement: The icon table holds the branch counts
The table SHALL hold, for each set, a glyph for the names `ahead` and `behind`: a Nerd Font arrow in the private use areas in the nerd set, `↑` and `↓` in the unicode set, and `^` and `v` in the ascii set.

#### Scenario: The ahead and behind glyphs per set
- **WHEN** "ahead" and "behind" are looked up in the unicode and the ascii sets
- **THEN** they are "↑" and "↓", then "^" and "v"

### Requirement: The icon table holds the git line signs
The table SHALL hold, for each set, a glyph for the names `git_added`, `git_changed`, `git_deleted`, and `git_topdelete`: a Nerd Font diff glyph in the private use areas in the nerd set (`git_topdelete` sharing `git_deleted`'s), `▎`, `▎`, `▁`, and `▔` in the unicode set, and `+`, `~`, `_`, and `'` in the ascii set; the scrollbar thumb's `┃` SHALL be no icon's.

#### Scenario: The git sign glyphs per set
- **WHEN** "git_added", "git_changed", "git_deleted", and "git_topdelete" are looked up in the unicode and the ascii sets
- **THEN** they are "▎", "▎", "▁", and "▔", then "+", "~", "_", and "'"

## ADDED Requirements

### Requirement: Each glyph of the default set has one meaning
In the unicode set `◆` SHALL be held by `info` alone, `▸` by `folder_closed` alone, `◇` by `hint` alone, and `▣` by `json` alone, no icon SHALL hold the AI's `◈` or the scrollbar thumb's `┃`, and in the ascii set `+` SHALL be held by `git_added` alone.

#### Scenario: A clash settled
- **WHEN** the names holding `◆`, `◈`, `▸`, `◇`, `▣`, and `┃` in the unicode set and `+` in the ascii set are listed
- **THEN** they are `info`, none, `folder_closed`, `hint`, `json`, none, and `git_added`

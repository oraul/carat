## MODIFIED Requirements

### Requirement: Icons are drawn in their file type's color
Each line's icon SHALL be drawn in the file-icon group of its kind: `DevIconFolder` for a directory, `DevIconSymlink` for a symbolic link, the group of its file type for a file (`DevIconRb`, `DevIconJson`, `DevIconMd`, `DevIconToml`, `DevIconMakefile`, `DevIconSh`, `DevIconC`, `DevIconYml`, `DevIconGitIgnore`, `DevIconLock`), and `DevIconDefault` otherwise; the rest of the line SHALL keep the normal group. In every shipped palette every file icon group SHALL be written in the dim role and `DevIconFolder` in the faint role, so the glyph carries the type and no icon takes a hue.

#### Scenario: A Ruby file and a directory
- **WHEN** the icons option is "unicode", the root holds "b.rb" and "docs/", and the tree is shown
- **THEN** the cell of "▸" on the "docs" line is in DevIconFolder, the cell of "◊" on the "b.rb" line is in DevIconRb, and the cells of "b.rb" are in the normal group

#### Scenario: The icons are quiet
- **WHEN** each shipped palette is drawn
- **THEN** the twelve file-icon groups other than `DevIconFolder` are the dim role with no background and no attribute, and `DevIconFolder` is the faint role, at 24 bits and 256 colors

#### Scenario: Syntax off
- **WHEN** `:syntax off` is run with the tree shown
- **THEN** every icon cell is in the normal group

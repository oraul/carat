## MODIFIED Requirements

### Requirement: The tree lists the root and its entries in order
The root, which is the working directory when the tree first opens, SHALL have no line of its own, the tab row's head naming it: the first line SHALL be the first entry of the root. Each entry SHALL be on its own line, indented two spaces per level below the root's entries, as the entry's icon, a space, and its name; directories SHALL come before files, and each group SHALL be sorted by name ignoring case. Every line SHALL start with a one-cell marker column. A root with no entry to list SHALL show the one line ` Empty folder  a add`, dim in the comment group, which names the key that creates, and no entry stands on it.

#### Scenario: Top level
- **WHEN** the working directory "proj" holds "b.rb", "Lib/", "a.md", and "docs/", and the tree is opened with the ascii icon set
- **THEN** the lines are " > docs", " > Lib", " m a.md", and " r b.rb"

#### Scenario: Nested
- **WHEN** "docs" is expanded and holds "guide.md"
- **THEN** the line after " - docs" is "   m guide.md"

#### Scenario: An empty folder names its key
- **WHEN** the tree is opened on a root with no entry to list
- **THEN** its one line is ` Empty folder  a add`, drawn in the comment group, and `a` creates in the root

#### Scenario: The tree starts at the root's entries
- **WHEN** the tree is opened on "proj" holding "docs/" and "a.md" with the unicode icon set
- **THEN** the head above the tree names "proj", the first tree row is " ▸ docs", and no line of the tree is the root

### Requirement: Icons come from the icon table by name
Each line SHALL use the configured icon set: folder_closed or folder_open for a directory by its state, symlink for a symbolic link, and for a file the icon of its type: ruby for ".rb", json for ".json", markdown for ".md", toml for ".toml", makefile for "Makefile", shell for ".sh", c for ".c" and ".h", yaml for ".yml" and ".yaml", git for ".gitignore", ".gitattributes", and ".gitmodules", lock for ".lock", and default otherwise.

#### Scenario: Unicode set
- **WHEN** the icons option is "unicode" and the root holds "a.rb" and "src/"
- **THEN** the lines are " ▸ src" and " ◊ a.rb"

#### Scenario: Nerd set
- **WHEN** the icons option is "nerd" and the root holds "Makefile"
- **THEN** its line holds the makefile glyph of the nerd set before " Makefile"

#### Scenario: Symlink
- **WHEN** the root holds a symbolic link "link"
- **THEN** its line uses the symlink icon

### Requirement: Icons are drawn in their file type's color
Each line's icon SHALL be drawn in the file-icon group of its kind: `DevIconFolder` for a directory, `DevIconSymlink` for a symbolic link, the group of its file type for a file (`DevIconRb`, `DevIconJson`, `DevIconMd`, `DevIconToml`, `DevIconMakefile`, `DevIconSh`, `DevIconC`, `DevIconYml`, `DevIconGitIgnore`, `DevIconLock`), and `DevIconDefault` otherwise; the rest of the line SHALL keep the normal group.

#### Scenario: A Ruby file and a directory
- **WHEN** the icons option is "unicode", the root holds "b.rb" and "docs/", and the tree is shown
- **THEN** the cell of "▸" on the "docs" line is in DevIconFolder, the cell of "◊" on the "b.rb" line is in DevIconRb, and the cells of "b.rb" are in the normal group

#### Scenario: Syntax off
- **WHEN** `:syntax off` is run with the tree shown
- **THEN** every icon cell is in the normal group

### Requirement: The icon colors follow the syntax switch
The tree's icons SHALL be drawn plain while syntax highlighting is off.

#### Scenario: Syntax on again
- **WHEN** `:syntax on` follows `:syntax off` with the tree shown
- **THEN** the cell of "◊" on the "b.rb" line is in DevIconRb again

### Requirement: The current file is marked and revealed
The line of the file shown in the current window SHALL carry the `current` icon, the bar, in the marker column and SHALL be the current row, drawn as the selected row of design section 5 (the host's `mark_scratch_row`): the bar in its marker cell in `PmenuMarkSel` and the rest of the row, the label, bold in `PmenuLabelSel` on the selection fill (the bar and the bold label under `NO_COLOR` too), and the directories between the root and that file SHALL be expanded, when the tree opens and whenever another file becomes current. A file outside the root, an unnamed buffer, or a plugin window SHALL change nothing.

#### Scenario: Revealed on open
- **WHEN** the editor shows "lib/deep/x.rb" and the tree is opened with the ascii set
- **THEN** "lib" and "deep" are expanded, the line of "x.rb" starts with "|", and the tree's cursor is on it

#### Scenario: Follows another file
- **WHEN** the tree is open and ":e docs/guide.md" is run in the file window
- **THEN** "docs" is expanded and the line of "guide.md" is marked

#### Scenario: The current row is a full-width highlight
- **WHEN** the tree is open with the unicode icon set and "a.md" is the current file
- **THEN** the first cell of the "a.md" row holds "▎" in `PmenuMarkSel`, its other cells across the window are in `PmenuLabelSel`, and the other rows are not

#### Scenario: The highlight follows the current file
- **WHEN** ":e b.rb" is run in the file window
- **THEN** the highlight and the bar are on the "b.rb" row and the "a.md" row has neither

#### Scenario: The explorer's current row is the bar and a bold label across the tree
- **WHEN** the tree is open at 24-bit color, at 16 colors, and under `NO_COLOR`
- **THEN** the current row's first cell is in `PmenuMarkSel` and its other cells in `PmenuLabelSel` in each


## MODIFIED Requirements

### Requirement: The git panel lists the changed files of the working tree
The `git` plugin SHALL open, on its command `:Git` and its key `<leader>gs`, a panel in a slot (`plugin.git.side`, default right, `plugin.git.width`, default 0, which is the sidebar rule clamp(cols - 87, 24, 36) cells, a positive value of at least 12 winning) listing the entries of `git status --porcelain -z --untracked-files=all`, one row each: the path, then the staged letter and the unstaged letter in the last two cells, a blank for none, an untracked file showing `?` in the unstaged cell. An untracked directory SHALL be listed as its files, never as a directory row. A rename or a copy SHALL be one row whose second NUL-separated path is read as part of the entry, and a conflicted entry (`UU`, `AA`, `DD`) SHALL show its two letters.

#### Scenario: The panel lists the changed files with their letters
- **WHEN** git answers a modified, a staged added, and an untracked file and the panel is opened
- **THEN** the panel holds one row for each with its letters right-aligned in the last two cells

#### Scenario: An untracked directory is listed as its files
- **WHEN** git answers the files of an untracked directory one by one
- **THEN** the panel lists each file and no row for the directory

#### Scenario: A rename's second path is part of its entry
- **WHEN** git answers a rename entry followed by its original path
- **THEN** the panel shows one row, the new path, and the original path is not a row of its own

#### Scenario: A conflicted entry shows both letters
- **WHEN** git answers entries `UU`, `AA`, and `DD`
- **THEN** each row shows its two letters, the staged and the unstaged column apart

#### Scenario: The status panel takes the sidebar width
- **WHEN** the panel opens at 80, 120, and 160 columns with no width set
- **THEN** it is 24, 33, and 36 cells wide, 25, 34, and 37 with its edge, and an explicit `plugin.git.width` wins

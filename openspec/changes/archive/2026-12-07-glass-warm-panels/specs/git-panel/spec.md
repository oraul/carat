## MODIFIED Requirements

### Requirement: The git panel lists the changed files of the working tree
The `git` plugin SHALL open, on its command `:Git` and its key `<leader>gs`, a panel in a slot (`plugin.git.side`, default right, `plugin.git.width`, default 0, which is the sidebar rule clamp(cols - 87, 24, 36) cells, a positive value of at least 12 winning) listing the entries of `git status --porcelain -z --untracked-files=all`, one row each under a heading in sentence case: `Staged` for the entries with a staged letter and `Changes` for the entries with an unstaged letter, an untracked file showing `?`, a group with no entry having no heading, a file staged and changed again a row of both, and a conflicted entry (`UU`, `AA`, `DD`) a row of Changes. A row is the path, then its group's letter, one letter in the second to last cell with the last cell free, coloured (A green, M cyan, D red, the others dim), and the panel's title and rows start on the panel's first cell. The cursor row of the panel SHALL be a list's selected row: the bar in the panel's edge cell, the selection fill from the edge cell to the last column, and the label bold; a heading takes no bar and no fill, and the cursor opens on the first entry. The `No changes` sentence of a clean tree, the note of a list cut at the read cap, and the sentence of a failed status SHALL each be one dim token over the whole line, an empty state that takes no bar, no fill, and no bold label under the cursor. An untracked directory SHALL be listed as its files, never as a directory row. A rename or a copy SHALL be one row whose second NUL-separated path is read as part of the entry.

#### Scenario: The panel lists the changed files with their letters
- **WHEN** git answers a modified, a staged added, and an untracked file and the panel is opened
- **THEN** the panel holds one row for each under its heading with its letter right-aligned in the second to last cell

#### Scenario: The entries group under Staged and Changes
- **WHEN** git answers a staged file, a file staged and changed again, an unstaged file, an untracked file, and a conflicted one
- **THEN** the panel lists Staged with the first two and Changes with the changed again file, the unstaged, the untracked, and the conflicted one, each with the letter of its group, and a group with no entry has no heading

#### Scenario: The cursor row is a selected row
- **WHEN** the panel is opened at 80, 120, and 160 columns
- **THEN** the cursor stands on the first entry, whose edge cell is the bar, whose cells to the last column are the selection fill with a bold label, and no heading takes a bar

#### Scenario: A note row takes no cursor-row fill
- **WHEN** the panel is opened over a clean tree, or over a status that failed, at 80, 120, and 160 columns
- **THEN** the sentence is dim on the panel tone and its edge cell, its cells to the last column, take no bar and no fill

#### Scenario: An untracked directory is listed as its files
- **WHEN** git answers the files of an untracked directory one by one
- **THEN** the panel lists each file and no row for the directory

#### Scenario: A rename's second path is part of its entry
- **WHEN** git answers a rename entry followed by its original path
- **THEN** the panel shows one row, the new path, and the original path is not a row of its own

#### Scenario: A conflicted entry shows both letters
- **WHEN** git answers entries `UU`, `AA`, and `DD`
- **THEN** each is a row of Changes showing its unstaged letter

#### Scenario: The panel's title and rows start on one column
- **WHEN** the panel and the diff are opened
- **THEN** the title of each starts on the column of its rows

#### Scenario: The status panel takes the sidebar width
- **WHEN** the panel opens at 80, 120, and 160 columns with no width set
- **THEN** it is 24, 33, and 36 cells wide, 25, 34, and 37 with its edge, and an explicit `plugin.git.width` wins

### Requirement: Unstaging asks whether HEAD resolves
`u` SHALL first run `git rev-parse --verify --quiet HEAD` from the root with `--no-optional-locks`. With a commit it SHALL run `restore --staged -- PATH`; while HEAD does not resolve it SHALL run `rm --cached --force -- PATH`, since there is nothing to restore from. A staged rename SHALL be unstaged through both its new and its original path.

#### Scenario: A repository with a commit unstages with restore
- **WHEN** HEAD resolves and `u` is pressed on a staged file
- **THEN** the file is restored from the index after the HEAD check

#### Scenario: A repository with no commit unstages with rm cached
- **WHEN** HEAD does not resolve and `u` is pressed on a staged file
- **THEN** git runs `rm --cached --force -- PATH`

#### Scenario: A file staged in a repository with no commit is edited and unstaged
- **WHEN** a file is staged in a repository with no commit, edited, and unstaged
- **THEN** it is staged with add, shows under both headings, Staged and Changes, each with its letter, and is unstaged with `rm --cached --force`, never restore

#### Scenario: A staged rename is unstaged through both its paths
- **WHEN** HEAD resolves and `u` is pressed on a staged rename
- **THEN** git runs `restore --staged -- NEW ORIGINAL`

## ADDED Requirements

### Requirement: A cut path is cut from the left

A panel row's path longer than the room its letter column leaves SHALL show a dim cut mark and the last characters of the path, so the file name always shows, with the letter column unmoved.

#### Scenario: A long path is cut from the left

- **WHEN** a changed file's path is longer than the room of its row
- **THEN** the row starts with the dim cut mark, then the path's last characters, a blank, and the letter in its column

## ADDED Requirements

### Requirement: The tree shows each file's git state
Inside a git repository under a root of `language.trusted_roots`, the tree SHALL show the state of a changed file as one letter in the last cell of its row, right-aligned with a space before it: `M` for a modified file (a rename, a copy, and a conflict included), `A` for an added one, `?` for an untracked one, and `D` for a deleted one, drawn in the file-icon groups the themes color cyan (`DevIconSymlink`), green (`DevIconSh`), dim (`DevIconDefault`), and red (`DevIconRb`); and a folder holding a changed file at any depth, collapsed or not, SHALL show the icon set's modified glyph (the dot) in the last cell in the cyan group. A file git does not list, and every row of a tree outside a git repository, SHALL show nothing there. A name too long to leave room for the mark SHALL be cut with an ellipsis. A path git gave that holds a control character or an invisible format character (U+202E, U+200B, the soft hyphen, U+0600 to U+0605, U+06DD, U+070F, U+08E2, U+180E, U+2060 to U+206F, U+FFF9 to U+FFFB, U+1D173 to U+1D17A, a tag character U+E0000 to U+E007F, an escape) SHALL show `!` in dim in place of its letter, and its row SHALL show each such character in the name as `?`; no text of git's is drawn.

#### Scenario: A modified, an added, an untracked, and a deleted file
- **WHEN** git lists ` M b.rb`, `A  c.txt`, `?? d.txt`, and ` D gone.txt` and the tree shows those files
- **THEN** their rows end in `M` in cyan, `A` in green, `?` in dim, and `D` in red, in the last cell

#### Scenario: A folder holding a change
- **WHEN** git lists `?? lib/deep/x.rb` and `lib` is collapsed
- **THEN** the `lib` row ends in the dot in cyan, and a folder holding no change shows none

#### Scenario: A tree outside a git repository
- **WHEN** git does not answer a repository root for the tree's root
- **THEN** no row shows a mark

#### Scenario: A narrow explorer colors no mark that is not drawn
- **WHEN** the explorer's width is under six cells and a file is modified
- **THEN** no mark is drawn and no cell of its row is colored as a mark

#### Scenario: A path holding a format code point shows a marker
- **WHEN** git lists a file whose name holds U+202E
- **THEN** its row shows the name with `?` for U+202E and `!` in dim in the last cell

### Requirement: The git state is read as tasks on the async port
The tree SHALL read the state when it opens, on the refresh key, and when its root changes, as three program tasks of the async port and never through a blocking request: `git rev-parse --show-toplevel` from the tree's root, the check of the repository's filter drivers from the repository root, and `git status --porcelain -z --untracked-files=all` from it, each carrying the safety words (`-c protocol.ext.allow=never -c core.fsmonitor=false`), `-C DIRECTORY`, and `--no-optional-locks`. The tree SHALL be drawn and keys handled while git runs, the marks appearing when the status answers. A repository whose own configuration (its file, a file it includes, or config.worktree) sets a filter driver SHALL show no mark and run no status. A refusal of the host (a root outside `language.trusted_roots`, git not on the PATH), a failed task, and a text that is not a repository root SHALL leave no mark and no message, and the marks read for an earlier root SHALL be dropped, so no row of a new root shows a letter or a dot of the old one. A status of 65,532 bytes or more SHALL be read as cut: its last record is dropped.

#### Scenario: The letters come from tasks
- **WHEN** the tree opens in a trusted repository
- **THEN** the tree is drawn with no mark at once, nothing has run, and git is then asked for the root, the filter drivers, and the status as tasks with the safety words

#### Scenario: A slow git leaves keys handled and frames drawn
- **WHEN** git has not answered the status and a key moves the cursor
- **THEN** the key is handled and a frame drawn, and the marks appear when git answers

#### Scenario: Outside a trusted root no git runs
- **WHEN** the tree's root is outside every root of `language.trusted_roots`
- **THEN** no git runs and no row shows a mark

#### Scenario: A refused status after a reroot leaves no old mark
- **WHEN** the tree shows marks and its root changes to a directory whose status the host refuses
- **THEN** no row shows a letter or a dot

#### Scenario: A filter driver of the repository's own file
- **WHEN** the configuration check lists `filter.x.clean` from the repository's own file
- **THEN** no status runs and no row shows a mark, while the same key from the user's global file changes nothing

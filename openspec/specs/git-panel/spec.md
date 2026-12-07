# git-panel Specification

## Purpose

TBD - created by archiving change git-tools. Update Purpose after archive.

## Requirements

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

### Requirement: A long status is cut at a whole record
A status output at or above the read cap of 65,532 bytes SHALL show the list cut at a whole record, ending with a truncated marker row.

#### Scenario: A status past the read cap ends with a truncated marker
- **WHEN** git answers more untracked files than the read cap holds
- **THEN** the panel lists whole entries only and its last row is the truncated marker

### Requirement: Names from git are shown as safe text
The panel SHALL show each path with its control characters and invisible format characters (an escape, U+202E, the soft hyphen, U+0600 to U+0605, U+06DD, U+070F, U+08E2, U+180E, U+2060 to U+206F, U+FFF9 to U+FFFB, U+1D173 to U+1D17A, the tag characters U+E0000 to U+E007F) as spaces, so a name cannot send an escape sequence or reorder its row.

#### Scenario: An invisible format character shows as a space
- **WHEN** git answers a file named with U+2060 between two letters beside one named with the letters alone
- **THEN** the panel shows a space in place of U+2060, and the explorer shows `?` and the marker

#### Scenario: A name holding an escape and U+202E shows safe
- **WHEN** git answers a file whose name holds an escape character and U+202E
- **THEN** the panel's row holds neither character

### Requirement: Enter opens the file under the cursor
Enter on a row SHALL open the file in the editing window, its path joined to the repository root when the row is in a subdirectory, a renamed file by its new path.

#### Scenario: Enter opens the file
- **WHEN** the cursor is on the row of a.txt and Enter is pressed
- **THEN** a.txt is the buffer of the editing window

#### Scenario: Enter on a path in a subdirectory opens the file joined to the root
- **WHEN** the cursor is on the row `src/b.txt` and Enter is pressed
- **THEN** the file at the repository root joined to `src/b.txt` opens

### Requirement: Git runs on the async port under the safety words
Every git process of the panel SHALL run as a task on the async port, never through `run_program`, with `-c protocol.ext.allow=never -c core.fsmonitor=false`, and the status with `-C ROOT` (ROOT found by `git rev-parse --show-toplevel` and checked by the host against `language.trusted_roots`, so it may lie above the working directory) and `--no-optional-locks`. While git waits, keys SHALL be handled and frames drawn, and outside a root of `language.trusted_roots` no git SHALL run.

#### Scenario: Git runs with the safety words and the root
- **WHEN** the panel is opened in a repository under a trusted root
- **THEN** git is asked for the root and then the status, each with the safety words, the status with `-C ROOT` and `--no-optional-locks`

#### Scenario: A slow git leaves keys handled
- **WHEN** git has not answered the status and a key is pressed
- **THEN** the key is handled and a frame is drawn, and the list is applied when git answers

#### Scenario: Outside a trusted root no git runs
- **WHEN** the working directory is outside every root of `language.trusted_roots` and the panel is opened
- **THEN** no git command starts and the panel lists nothing

### Requirement: The panel stages and unstages the file under the cursor
`s` in the panel SHALL run `git --literal-pathspecs add -- PATH` and `u` SHALL run `git --literal-pathspecs restore --staged -- PATH`, each with the safety words and `-C ROOT`, as a task on the async port, and then list the changed files again. The path SHALL be one word after `--`, so a file named `--help` or `:(glob)*` is staged by itself. A failed run SHALL be shown and leave the list as it was.

#### Scenario: s stages the file under the cursor
- **WHEN** the cursor is on the row of a.txt and `s` is pressed
- **THEN** git runs the add of a.txt alone as a task and the list is read again

#### Scenario: A name that looks like an option or a pathspec stages itself
- **WHEN** the cursor is on a row named `--help` or `:(glob)*` and `s` is pressed
- **THEN** the argv holds that name alone after `--`

#### Scenario: u unstages the file under the cursor
- **WHEN** the cursor is on the row of a staged file and `u` is pressed
- **THEN** git runs the restore of that file alone from the index

#### Scenario: A failed add is shown and the list stays
- **WHEN** the add fails
- **THEN** the message says so and the panel keeps its rows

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

### Requirement: The panel opens from a subdirectory
The repository root found by `git rev-parse --show-toplevel` MAY lie above the working directory: the plugin SHALL use it as `-C ROOT` for every later git argv, with the file paths relative to it, and the host SHALL check ROOT against `language.trusted_roots`, so with a root outside every trusted root no status runs and the panel lists nothing.

#### Scenario: The panel opens from a subdirectory and stages a file of a sibling directory
- **WHEN** the working directory is /project/sub, /project is trusted, and `s` is pressed on a row of `other/b.txt`
- **THEN** git runs the add of `other/b.txt` with `-C /project`

### Requirement: Every git argv carries the safety words
Every git argv of the plugin SHALL be built in one place and carry `-c protocol.ext.allow=never -c core.fsmonitor=false`, and every read-only one (rev-parse, ls-files, cat-file, config, diff, blame, status) SHALL carry `--no-optional-locks` as well; a command that changes the index SHALL read its paths literally. The plugin SHALL submit no argv that fails that check, and no commit, push, or pull argv SHALL be built.

#### Scenario: Every read-only git argv carries the safety words and no optional locks
- **WHEN** an argv is built for rev-parse, ls-files, cat-file, config, diff, blame, or status
- **THEN** it holds the safety words and `--no-optional-locks`

#### Scenario: A command that is not read-only is not built as one
- **WHEN** an argv is asked for add, commit, or no command as a read-only one, or for status, commit, push, or pull as a change
- **THEN** none is built

#### Scenario: A stub git fails an argv without the words
- **WHEN** an argv lacks the safety words, or is read-only without `--no-optional-locks`
- **THEN** the stub git's check fails it

#### Scenario: A session of the panel runs only safe git
- **WHEN** the panel is listed, a file staged, and files unstaged with and without a commit
- **THEN** every git command run passes the check

### Requirement: A status that fails is shown in place of the list
A status whose task fails, as one naming a file in bytes that are not UTF-8 does since the host fails a program task whole on them, SHALL leave the panel with the failure message as its one row, as safe text, in place of the list, and no row of an earlier list SHALL be left to act on. No raw byte of a name SHALL reach the panel.

#### Scenario: A name that is not UTF-8 shows safe
- **WHEN** git answers a status holding a file name in bytes that are not UTF-8
- **THEN** the panel's one row is the host's message and holds no raw byte

#### Scenario: A list is replaced by the message and no key acts on it
- **WHEN** a refresh meets such a name after a list was shown
- **THEN** the message replaces the list and `s`, `u`, and Enter run no git and open nothing

### Requirement: The panel commits with a message read through a prompt
`c` in the panel SHALL open a prompt for the commit message and, on Enter, ask the host to commit with it; a cancelled prompt SHALL run nothing and an empty message SHALL show the host's reason. The panel SHALL read the list again when the commit job ends.

#### Scenario: c opens a prompt and the list is read again after the commit
- **WHEN** `c` is pressed, a message typed, and Enter pressed
- **THEN** the host runs the commit and the panel lists the changed files again when it ends

#### Scenario: A cancelled prompt and an empty message run nothing
- **WHEN** the prompt is cancelled, or Enter is pressed with no message
- **THEN** no commit runs, and the empty message shows why

### Requirement: A filter driver of the repository's own configuration refuses the commands that can run it
Before the status, an add, a commit, and a pull the plugin SHALL read `git config --includes --show-origin --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$` from the root, with the safety words and `--no-optional-locks`, and SHALL refuse the command with a message naming the key, running no git beyond the check, while a key comes from the scope `local` (the repository's own file and a file it includes) or `worktree` (config.worktree). A key of the scope `system`, `global`, or `command`, and a key that is no filter command (a partial clone's `remote.NAME.partialclonefilter`), SHALL NOT be refused. A refused status SHALL show the message as the panel's one row.

#### Scenario: A filter driver of the repository's own file refuses the status
- **WHEN** the check answers `filter.lfs.clean` from the scope `local` and the panel is opened
- **THEN** the status does not run and the message and the panel's one row say the command was refused

#### Scenario: A filter driver of an included file or config.worktree refuses the status
- **WHEN** the check answers a filter key from a file the repository's file includes, or from config.worktree
- **THEN** the status does not run

#### Scenario: The user's own configuration and a partial clone's filter are not refused
- **WHEN** the check answers a filter key from the global or system scope, the command line, or only `remote.origin.partialclonefilter`
- **THEN** the status runs and the list is shown

#### Scenario: A filter driver refuses staging
- **WHEN** a filter driver of the repository is set and `s` is pressed
- **THEN** no add runs and the message names the key, while `u` still runs

#### Scenario: A filter driver refuses the commit
- **WHEN** a filter driver of the repository is set and a commit message is entered
- **THEN** no commit job starts and the message names the key

#### Scenario: A filter driver refuses the pull
- **WHEN** a filter driver of the repository is set and a pull is asked for
- **THEN** no pull job starts, no `git pull` runs, and the message names the key, while a pull with no such key runs after the check

### Requirement: A command and a key push and pull the branch as jobs
`:GitPush` and `<leader>gp` SHALL first read the repository root alone and check it from that root as a pull does (a root that is no one absolute line, or outside `language.trusted_roots`, runs no push), then ask the host to push, `:GitPull` and `<leader>gl` to pull, the current branch to or from its upstream, as jobs of the host's transport request, and `:GitCancel` and `<leader>gx` SHALL cancel the job that runs. The panel SHALL read its list again when the job ends, when it is open, and the host SHALL show the job's lines as untrusted text and its exit status. A refusal of the host, as outside a trusted root, SHALL be shown as an error, and a cancel with no job running SHALL say so.

#### Scenario: A command pushes as a job
- **WHEN** `:GitPush` is run
- **THEN** keys are handled while the job waits, the host-built push runs, and its last line and exit status are shown when it ends

#### Scenario: A key pushes and a key pulls
- **WHEN** `<leader>gp` and then `<leader>gl` are pressed
- **THEN** the push runs, then the pull with `--ff-only --no-edit`

#### Scenario: A cancel ends the job
- **WHEN** `:GitCancel` is run while a push has not ended
- **THEN** the job stops, the message says so, and a pull may start

#### Scenario: The counts and the list are read again
- **WHEN** a push or a pull ends, with the panel open
- **THEN** the branch segment shows the counts git now reports and the panel lists the changed files again

### Requirement: A pull that moved HEAD marks the buffers of its files
A pull SHALL first read the repository root alone, and refuse with a message, running no other git, unless the answer is exactly one absolute line; it SHALL then check the filter drivers from that root, which the host holds to the trusted roots, and read HEAD from that root as a task of its own, whose failure (a repository with no commit yet) leaves the pull running with no comparison. When the pull ends with status 0 it SHALL read HEAD again and, when it moved and both are full object names, the files that differ between the two, with a read-only diff. The plugin SHALL ask the host to mark the open buffers of those files as changed on disk and say how many it marked. A path that is absolute or leaves the repository SHALL NOT be read as a file of the repository. A pull that ends with another status, leaves HEAD where it was, or has no HEAD before it SHALL mark nothing, and the host's git_change event SHALL make git_signs read the branch, its counts, and the text at HEAD again.

#### Scenario: A pull that moved HEAD marks the buffers of its files
- **WHEN** a pull moves HEAD and a.txt and sub/d.txt differ between the two, with those buffers open
- **THEN** both become modified and the message says 2 open buffers changed on disk

#### Scenario: A pull needs one clean root read first
- **WHEN** a pull starts and the root read answers nothing, fails, answers two lines, or answers a relative path
- **THEN** no filter check and no pull run and the message says the repository root could not be read

#### Scenario: The root is read and checked before the push
- **WHEN** a push starts under a trusted working directory and the root read answers one absolute line
- **THEN** the filter check runs from that root, where the host refuses a root outside every trusted root, and the push runs only after it; a filter driver the check finds does not refuse the push, and a root that is not one clean absolute line runs no check and no push

#### Scenario: A push or pull while a pull runs is refused and the pull still marks
- **WHEN** a pull job runs and a push or a pull starts by a command or a key
- **THEN** the plugin refuses at once with "A push or pull is already running", asks no git, resets none of the running pull's state, and the pull, when it ends, marks the buffers of the files it changed

#### Scenario: A repository with no commit yet still pulls
- **WHEN** the root is read and HEAD does not resolve
- **THEN** the filter check runs from the root and the pull runs, and no buffer is marked

#### Scenario: A pull that cannot fast-forward marks nothing
- **WHEN** the pull ends with status 128
- **THEN** its status and last line are shown as an error, HEAD is not read again, and no buffer is marked

#### Scenario: HEAD that did not move or is not an object name marks nothing
- **WHEN** HEAD after the pull is the same, or is not a full object name
- **THEN** no file is listed and no buffer is marked

#### Scenario: A path that leaves the repository marks nothing
- **WHEN** the diff names an absolute path or one holding `..`
- **THEN** no buffer is marked

### Requirement: A command and a key show the blame of the cursor's line in a float
`:GitBlame` and `<leader>gb` SHALL show the blame of the cursor's line in a float at the cursor, from `git blame --porcelain --no-textconv -L LINE,LINE -- PATH` with the safety words, `--no-optional-locks`, and `-C` the repository root (found by `git rev-parse --show-toplevel` from the working directory), the path relative to the root so a subdirectory works, the installed git accepting `--no-textconv` so a textconv driver of the repository never runs. The float SHALL hold the commit (its first eight characters), the author, the date in the author's own zone, and the summary, the author and the summary as safe text, each after its label padded to 9 cells (7 for the longest label plus 2) so the four values start in one column, and its first text column SHALL be the cursor's; a line the working tree has not committed yet, the commit of all zeros, SHALL be shown as not committed yet with no commit, author, or date. Before the blame the plugin SHALL run, as tasks of the async port, the root alone, which SHALL be exactly one absolute line, the host holding it to `language.trusted_roots` as `-C` of the next command (a trusted working directory says nothing of the repository above it), the tracked check `git ls-files --error-unmatch -z -- PATH`, the filter check, `rev-parse --verify --quiet HEAD`, and `cat-file -t HEAD:./PATH`. An answer that is no blame SHALL say so for the line and open no float, and a modified buffer SHALL be told that the blame is of the saved file.

#### Scenario: A key shows the blame of the cursor's line in a float
- **WHEN** `<leader>gb` is pressed on the second line of a tracked file with a commit
- **THEN** the key returns at once, git runs the root, the four checks and the blame of line 2 alone, and the float holds the commit, author, date, and summary as safe text, and Esc closes it

#### Scenario: The blame values share a column
- **WHEN** the blame float shows at 80, 120, or 160 columns
- **THEN** the labels commit, author, date, and summary are followed by spaces to 9 cells, the four values start 9 cells after the float's first text column, and that column is the cursor column

#### Scenario: The blame float's first text column is the cursor's under every border style
- **WHEN** the blame float shows under `option.winborder` single, double, solid, or none
- **THEN** its box stands the border cells and one padding cell left of the cursor (two under a drawn border, one under none) and its first text column is the cursor column

#### Scenario: A line not committed yet is shown so
- **WHEN** git answers the zero commit for the line
- **THEN** the float holds one row saying it is not committed yet

#### Scenario: A blame from a subdirectory runs from the root
- **WHEN** the working directory is a subdirectory of the repository
- **THEN** the root is asked first and every later command is `-C` the root, the path relative to it

#### Scenario: A modified buffer is told the blame is of the saved file
- **WHEN** the buffer has unsaved changes and `<leader>gb` is pressed
- **THEN** the saved file is blamed and the message says so

#### Scenario: A blame git cannot make for the line says so
- **WHEN** git answers nothing for the line
- **THEN** no float opens and the message names the line

#### Scenario: A slow git leaves keys handled while the blame waits
- **WHEN** the blame has not answered
- **THEN** keys are handled and frames drawn, and the float opens when git answers

#### Scenario: The installed git accepts --no-textconv and runs no driver
- **WHEN** the argv the plugin built is run by the installed git over a file with a textconv driver set
- **THEN** git answers the blame and the driver does not run

### Requirement: A command and a key open the file's diff against HEAD beside it
`:GitDiff` and `<leader>gd` SHALL open the current file's diff against HEAD in a scratch buffer in the panel's slot, beside the file, from `git diff HEAD --no-color --no-ext-diff --no-textconv -- PATH` with the safety words, `--literal-pathspecs`, `--no-optional-locks`, and `-C` the repository root (found by `git rev-parse --show-toplevel` from the working directory), so a change staged and not yet committed is in it, and the path relative to the root so a subdirectory works. Before the diff the plugin SHALL run, as tasks of the async port, the root alone, which SHALL be exactly one absolute line, the host holding it to `language.trusted_roots` as `-C` of the next command (a trusted working directory says nothing of the repository above it), the tracked check `git ls-files --error-unmatch -z -- PATH`, the filter check of the repository, and `rev-parse --verify --quiet HEAD`. The scratch buffer's lines SHALL be safe text, ending at a whole line with a marker row when the output reached the read cap, and the diff buffer's first row SHALL be a marker row starting with U+0001, which no panel row can hold, and the plugin's tokenizer SHALL take a buffer for a diff only by that marker, so a file name of the panel never makes a row take a diff color; it SHALL color a file header as a comment, a hunk line in Folded (dim), an added line in Added, and a removed line in Removed, the `+` or `-` prefix staying in column 1 of every added and removed line, the one cue of a diff line that is not a color. A diff with no line SHALL show a note and open nothing, `q` in the diff SHALL close it, and a modified buffer SHALL be told that the diff is of the saved file.

#### Scenario: A key opens the diff against HEAD beside the file
- **WHEN** `<leader>gd` is pressed over a tracked file with a commit
- **THEN** the key returns at once, git runs the root, the tracked check, the filter check, HEAD, and the diff against HEAD, and the diff is in a scratch window beside the file's

#### Scenario: The added and removed lines are colored by the tokenizer
- **WHEN** the diff is shown
- **THEN** its header lines are comments, its hunk line is folded, a removed line is removed, and an added line is added

#### Scenario: A file name cannot make the panel take diff colors
- **WHEN** the panel's first row is a file named `diff --git x` and a later row is a file named `-x`, `+x`, or `@@x`
- **THEN** no panel row is drawn in a diff color

#### Scenario: q closes the diff
- **WHEN** `q` is pressed in the diff
- **THEN** its window and buffer close

#### Scenario: A modified buffer is told the diff is of the saved file
- **WHEN** the buffer has unsaved changes and `<leader>gd` is pressed
- **THEN** the diff of the saved file is shown and the message says so

#### Scenario: A file with no change against HEAD shows a note
- **WHEN** git answers an empty diff
- **THEN** nothing opens and the message says there is no change against HEAD

#### Scenario: A diff past the read cap ends with a marker
- **WHEN** the diff reaches the read cap of 65,532 bytes
- **THEN** the buffer ends at a whole line and a marker row

#### Scenario: A file named *.rb is read literally
- **WHEN** a tracked file named `*.rb` is open beside modified a.rb and b.rb
- **THEN** the tracked check and the diff carry `--literal-pathspecs` and the name after `--`, and only its own diff is shown

#### Scenario: A slow git leaves keys handled while the diff waits
- **WHEN** the diff has not answered
- **THEN** keys are handled and frames drawn, and the diff is shown when git answers

### Requirement: The diff and the blame check the repository root first
The diff and the blame SHALL ask for the repository root alone before any other git, from the working directory, and SHALL run nothing more unless the answer is exactly one absolute line with no control character; every later command SHALL be `-C` that root with the path relative to it, which the host SHALL hold to `language.trusted_roots`, so a repository above a trusted working directory that no root names runs nothing.

#### Scenario: A diff and a blame run from the repository root
- **WHEN** the working directory is /project/sub, /project is trusted and the root answers /project
- **THEN** every command after the root is `-C /project`, the path `sub/x.txt`

#### Scenario: A root outside every trusted root runs no diff and no blame
- **WHEN** the root answers a directory outside every root of `language.trusted_roots`
- **THEN** only the question for the root ran and the host refuses the next command

#### Scenario: A root that is not one absolute line runs no diff and no blame
- **WHEN** the root answers nothing, two lines, a relative path, or a line holding a control character
- **THEN** only the question for the root ran and the message names the repository root

### Requirement: The diff and the blame refuse what git cannot show
The diff and the blame SHALL refuse with a message, and run no diff or blame, a buffer with no file and a path outside the working directory (no git run at all), a file the tracked check does not name (only that check run), a repository with no commit (the check, the filter check, and HEAD run), a repository whose own configuration sets a filter driver (the check and the filter check run, the message naming the key), and, for the blame alone, a file added and not committed (the check that HEAD holds the file run, no blame). The diff of a file added and not committed SHALL be shown, the whole file as added, and a filter driver of the user's own configuration SHALL NOT refuse either.

#### Scenario: A buffer with no file, and a path outside the tree, run no git
- **WHEN** `<leader>gd` or `<leader>gb` is pressed in a buffer with no file or over a file outside the working directory
- **THEN** no git runs and the message says why

#### Scenario: An untracked file runs only the tracked check
- **WHEN** the tracked check names no file
- **THEN** only that check ran and the message says the file is not tracked

#### Scenario: A repository with no commit runs no diff and no blame
- **WHEN** HEAD does not resolve
- **THEN** the checks and HEAD ran, no diff or blame ran, and the message says there is no commit

#### Scenario: A file added and not committed has a diff and no blame
- **WHEN** HEAD holds no such file
- **THEN** the blame is refused with a message and no blame runs, while the diff against HEAD runs and shows the whole file as added

#### Scenario: A filter driver of the repository refuses the diff and the blame
- **WHEN** the filter check answers a key of the scope `local`
- **THEN** nothing runs after the check and the message names the key

#### Scenario: The user's own filter driver is not refused
- **WHEN** the filter check answers a key of the scope `global`
- **THEN** the diff runs

### Requirement: The panel and the explorer read the root from one clean line
The git panel and the explorer's git state SHALL run nothing after the repository root question unless its answer is exactly one absolute line holding no control character, as the pull, the diff, and the blame do, so an answer of two lines is never read as the root named by its first line, and every reader strips only the one trailing line feed, so a carriage return before it is a control character and no root; the panel SHALL say the repository could not be read, and the explorer SHALL show no mark.

#### Scenario: A root answer of two lines runs nothing more
- **WHEN** the root question answers `/project` and a second line
- **THEN** no filter check and no status run, the panel lists nothing and says so, and the explorer shows no mark

#### Scenario: A root answer holding a control character runs nothing more
- **WHEN** the root question answers a line holding a control character
- **THEN** no filter check and no status run

#### Scenario: A root answer ending in a carriage return runs nothing more
- **WHEN** the root question answers `/project`, a carriage return, and a line feed, for the panel, the explorer, the diff, or the blame
- **THEN** no other git runs, as the directory git named is not `/project`

### Requirement: A cut path is cut from the left

A panel row's path longer than the room its letter column leaves SHALL show a dim cut mark and the last characters of the path, so the file name always shows, with the letter column unmoved.

#### Scenario: A long path is cut from the left

- **WHEN** a changed file's path is longer than the room of its row
- **THEN** the row starts with the dim cut mark, then the path's last characters, a blank, and the letter in its column

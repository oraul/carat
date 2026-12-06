## MODIFIED Requirements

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

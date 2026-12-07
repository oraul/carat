## MODIFIED Requirements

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

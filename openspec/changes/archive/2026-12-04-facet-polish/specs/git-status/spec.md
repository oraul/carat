## MODIFIED Requirements

### Requirement: Signs mark the lines that differ from HEAD
Under a trusted root, the `git_signs` plugin SHALL place on a buffer whose file is below the editor's working directory the `git_added` icon on each line added since HEAD, the `git_changed` icon on each line of a run that replaced lines, and the `git_deleted` icon on the line above a run of removed lines, or the `git_topdelete` icon on the first line when the run was at the top.

#### Scenario: Each sign kind shows on its lines
- **WHEN** git holds "one two three four five" at HEAD, one word a line, and the buffer reads "one TWO three new four"
- **THEN** the second line has the `git_changed` sign, the fourth the `git_added` sign, the fifth the `git_deleted` sign, and the first and third none

#### Scenario: Lines removed at the top mark the first line
- **WHEN** git holds "zero one two" at HEAD and the buffer reads "one two"
- **THEN** the first line has the `git_topdelete` sign and the second none

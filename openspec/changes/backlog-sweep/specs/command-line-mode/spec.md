## ADDED Requirements

### Requirement: A scratch buffer is no unsaved work to Edit and Exit
":e" SHALL leave a plugin's scratch buffer with edited lines as it leaves any buffer with no unsaved work, and ":x" SHALL neither write such a buffer nor stop at it, as they do for a buffer with no change.

#### Scenario: Edit over an edited scratch buffer under nohidden
- **WHEN** a plugin's scratch window holds edited lines, `option.hidden` is off, and ":e b.txt" is run
- **THEN** the window shows "b.txt" and no E37 is given

#### Scenario: Exit on an edited scratch buffer
- **WHEN** a plugin's scratch window holds edited lines in the only window and ":x" is run
- **THEN** no file is written and the editor ends

## ADDED Requirements

### Requirement: The rows are capped and the title counts lines
At most 200 rows SHALL be kept, and the title SHALL count the matching lines over the lines stored, so a count of lines above 200 shows the cap.

#### Scenario: The rows are capped and the title counts lines
- **WHEN** 250 lines of one file match
- **THEN** 200 rows are kept and the title reads `Grep 250/250`

#### Scenario: The title counts the matching lines over the lines read
- **WHEN** 250 lines of one file and one line of another match
- **THEN** the title reads `Grep 251/251`

## REMOVED Requirements

### Requirement: The rows are capped and the title says so
**Reason**: The grep title counts the matching lines over the lines read (docs/design.md section 1, one Name N/M form).
**Migration**: The requirement The rows are capped and the title counts lines states it.

## MODIFIED Requirements

### Requirement: Space f g opens the grep picker
In normal mode `<leader>fg` SHALL open the finder's content picker: the prompt `> ` and a bordered float titled `Grep L/N` (L matching lines, N lines stored, the one `Name N/M` form of every picker), reading `Type to search the files' lines` until text is typed. The key SHALL be a default binding of the plugin, which the configuration may replace, and the action SHALL be listed in the palette.

#### Scenario: Space f g opens the picker
- **WHEN** the user presses `<Space>fg`
- **THEN** the mode is command-line and a float titled `Grep 0/N` reads `Type to search the files' lines`

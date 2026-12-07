## ADDED Requirements

### Requirement: A section cut from the left ends in one shape

A reading winbar's section cut from the left SHALL show the cut mark and then the end of the text that fits, the blanks the cut leaves at the start of that end dropped, so no blank stands between the mark and the first kept character.

#### Scenario: A section cut at a blank keeps no blank after the mark

- **WHEN** a section is cut where the first kept character is a blank
- **THEN** the winbar shows the cut mark and the section's first kept word with no blank between them

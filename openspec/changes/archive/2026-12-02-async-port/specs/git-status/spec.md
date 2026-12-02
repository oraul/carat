## ADDED Requirements

### Requirement: The signs wait on git without blocking the editor
The signs and the branch segment SHALL be asked of git as tasks of the async port, so keys are handled and frames drawn while git runs. The answer SHALL be applied when git answers, and an answer for a buffer changed or closed since it was asked SHALL be dropped.

#### Scenario: A slow git
- **WHEN** git takes a second to answer and keys are typed meanwhile
- **THEN** each key is handled and a frame drawn before git answers, and the signs and the branch segment appear when it does

#### Scenario: The buffer changed since the ask
- **WHEN** the buffer is edited or closed before git answers
- **THEN** the answer is dropped

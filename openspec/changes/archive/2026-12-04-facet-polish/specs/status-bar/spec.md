## REMOVED Requirements

### Requirement: Progress segment
**Reason**: The bar of ten cells gave way to a label, an ellipsis, and one spinner cell (docs/design.md section 7); the requirement is added again below under a new name.

### Requirement: Progress without a percent and plain progress
**Reason**: The bar is gone, so the cases of a bar without a percent, an ascii bar, and a plain bar are gone; the spinner rules are added again below under a new name.

## ADDED Requirements

### Requirement: The progress segment is a label, an ellipsis, and a spinner

While long work runs, the status bar SHALL show a progress segment before the `lsp` slot, at priority 35: a space, the work's title followed by its message when it has one (cut to 40 bytes), a dim `…` (`StatusLineDim`) right after it, a space, one spinner cell, and a space; it SHALL draw no bar cell at any percent. The spinner cell SHALL step through the braille frames `⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏` four times a second in `StatusLineLspStarting`. The segment SHALL be drawn only once the work has run 0.3 seconds, and once drawn SHALL stay 0.5 seconds after the work ends, so work that comes and goes on every buffer switch never makes it blink; the loop SHALL wake for each frame and for the end of the hold.

#### Scenario: The label, the ellipsis, and the spinner, no bar at 40 percent

- **WHEN** work titled `Indexing` reports 40 percent and has run past the show delay
- **THEN** the segment reads ` Indexing… ⠋ `, the ellipsis in `StatusLineDim`, the spinner in `StatusLineLspStarting`, the title in `StatusLine`, and no bar cell

#### Scenario: The cell steps through ⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏ a quarter of a second apart

- **WHEN** the clock moves a quarter of a second at a time while the segment shows
- **THEN** the cell shows ⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏ in order and holds its frame within a quarter of a second

#### Scenario: A progress is drawn only after the show delay

- **WHEN** work started 0.2 seconds ago, and again 0.4 seconds ago
- **THEN** the segment is not drawn the first time and is drawn the second

#### Scenario: A progress that ends before the delay never draws the segment

- **WHEN** work ends 0.1 seconds after it began, and work of 0.1 seconds runs again and again on every buffer switch
- **THEN** the segment is never drawn

#### Scenario: A segment once shown stays the minimum time after its progress ends

- **WHEN** work that was shown ends
- **THEN** the segment stays for 0.5 seconds after the end and then goes

### Requirement: The spinner is the same at every percent and under plain progress

The spinner SHALL be the same with and without a percent. With `option.reducedmotion true` the cell SHALL hold its first frame, and the segment is still drawn. With `option.icons ascii` the ellipsis SHALL be `...` and the frames `|`, `/`, `-`, `\`, four a second; with `NO_COLOR` set and not empty, the same ASCII, the label, the ellipsis, and the spinner all in `StatusLine`.

#### Scenario: With option.reducedmotion the cell holds one frame

- **WHEN** `option.reducedmotion` is true and the segment shows for a second
- **THEN** the cell shows ⠋ throughout (`|` under `option.icons ascii`)

#### Scenario: The ascii icons draw three dots and a pipe

- **WHEN** `option.icons` is "ascii" and work titled `Indexing` reports 40 percent
- **THEN** the segment reads ` Indexing... | ` and the cell steps through `|/-\`

#### Scenario: NO_COLOR draws the same ascii

- **WHEN** `NO_COLOR` is set and work titled `Indexing` reports 40 percent
- **THEN** the segment reads ` Indexing... | ` with every cell in `StatusLine`

#### Scenario: A narrow bar drops the segment before the file type

- **WHEN** the bar is too narrow for every segment
- **THEN** the progress segment (35) is dropped after the file type (30) and before the branch (40)

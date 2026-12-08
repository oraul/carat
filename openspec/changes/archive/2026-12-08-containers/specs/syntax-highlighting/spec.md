## ADDED Requirements

### Requirement: Dockerfile and Containerfile are their own file type
A file named `Dockerfile` or `Containerfile`, with a suffix after a dot, or ending in `.dockerfile` SHALL be of the filetype `dockerfile`, as `:set filetype=dockerfile` sets it, with `#` as its comment marker. Its tokenizer SHALL color instructions in any case, comments, strings, variables, a backslash continuation, and a here-document, their state carried from line to line.

#### Scenario: The names are detected as dockerfile
- **WHEN** `Dockerfile`, `Containerfile`, `Dockerfile.dev`, `Containerfile.dev`, and `app.dockerfile` are opened
- **THEN** each is of the filetype `dockerfile`

#### Scenario: The tokenizer colors a line of each kind
- **WHEN** an instruction, a comment, a string, and a variable are tokenized
- **THEN** each gets its group

#### Scenario: A continuation and a here-document carry their state
- **WHEN** a line ends in a backslash, or opens `RUN <<EOF`
- **THEN** the next lines are tokenized as its continuation, or as the here-document until `EOF`

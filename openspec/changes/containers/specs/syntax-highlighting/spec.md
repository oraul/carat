## ADDED Requirements

### Requirement: Dockerfile and Containerfile are their own file type
A file named `Dockerfile` or `Containerfile`, one named `Dockerfile.` or `Containerfile.` followed by a suffix, and one ending in `.dockerfile` SHALL be of the filetype `dockerfile`, as `:set filetype=dockerfile` sets it, with `#` as its comment marker. Its tokenizer SHALL color the instructions in any case, comments, strings, variables as `$NAME` and `${NAME}`, a line continued by a backslash, and a here-document from `<<EOF` to `EOF`, the state of a continuation and of a here-document carried from line to line.

#### Scenario: The names are detected as dockerfile
- **WHEN** `Dockerfile`, `Containerfile`, `Dockerfile.dev`, `Containerfile.dev`, and `app.dockerfile` are opened
- **THEN** each is of the filetype `dockerfile`

#### Scenario: The tokenizer colors a line of each kind
- **WHEN** an instruction, a comment, a string, and a variable are tokenized
- **THEN** each gets its group

#### Scenario: A continuation and a here-document carry their state
- **WHEN** a line ends in a backslash, or opens `RUN <<EOF`
- **THEN** the next lines are tokenized as its continuation, or as the here-document until `EOF`

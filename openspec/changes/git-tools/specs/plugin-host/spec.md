## ADDED Requirements

### Requirement: The host checks the directory of a git argv against the trusted roots
A program the host runs for a plugin, by `run_program` or as a task, whose argv is `git` SHALL be refused, with nothing started, when a `-C` directory before any `--` is not an absolute path with no dot segment under a root of `language.trusted_roots`, or when the roots are not known. The working directory being trusted SHALL NOT make the repository above it trusted.

#### Scenario: A root outside every trusted root is refused by the host
- **WHEN** the working directory is /project/sub, only /project/sub is a trusted root, and a plugin runs git with `-C /project`
- **THEN** the request fails naming `language.trusted_roots` and no program starts

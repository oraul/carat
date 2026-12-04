## ADDED Requirements

### Requirement: The host checks the directory of a git argv against the trusted roots
A program the host runs for a plugin, by `run_program` or as a task, whose argv is `git` SHALL be refused, with nothing started, when a `-C` directory before any `--` is not an absolute path with no dot segment under a root of `language.trusted_roots`, or when the roots are not known. The working directory being trusted SHALL NOT make the repository above it trusted.

#### Scenario: A root outside every trusted root is refused by the host
- **WHEN** the working directory is /project/sub, only /project/sub is a trusted root, and a plugin runs git with `-C /project`
- **THEN** the request fails naming `language.trusted_roots` and no program starts

### Requirement: The generic program requests refuse commit, push, and pull
A git argv whose subcommand, read past git's global options (`-C`, `-c`, `--git-dir`, `--work-tree`, and the others that take a value), is `commit`, `push`, or `pull`, or whose global options set an alias or an include (`-c alias.x=`, `--config-env alias.x=`), SHALL be refused by `run_program` and by the program task, with nothing started, since the host's own requests run those under their policy words. Another subcommand, a word after `--`, and a program that is not git SHALL run as before.

#### Scenario: The generic requests refuse commit, push, and pull
- **WHEN** a plugin runs `git commit`, `git push`, `git pull`, or one of them behind global options or an alias set on the command line, by `run_program` or as a program task
- **THEN** the request fails saying that commit, push, and pull run only through the host's own requests, and nothing starts

#### Scenario: Other git subcommands and words that only read like one still run
- **WHEN** a plugin runs `git status`, `git log --grep commit`, or `git diff -- commit`
- **THEN** the program runs

#### Scenario: A program other than git is not read as git
- **WHEN** a plugin runs `echo commit`
- **THEN** the program runs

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

### Requirement: The commit is a host request run as a job
API 2.19 SHALL give a plugin a host request, `commit(message)`, with the message as its only input. The host SHALL build the argv `git -c protocol.ext.allow=never -c core.fsmonitor=false -c core.hooksPath=/dev/null -c commit.gpgsign=false commit -m MESSAGE`, set `GIT_EDITOR` to `true` and keep the program environment of `run_program`, and run it as a job on the async port in the working directory, refused outside a trusted root, for a message of blanks, holding a NUL, or past 16,384 bytes, and while a commit runs. The host SHALL show the job's first line, which says that hooks and signing are off, each line of its output as untrusted text, and its exit status, an error for a status that is not 0, and SHALL tell the plugin when the job ends with a task result of the job's id.

#### Scenario: c reads the message through a prompt and commits as a job
- **WHEN** the plugin asks for a commit with the message `fix a`
- **THEN** git runs the host-built argv as a job, the first line shown says hooks and signing are off, and the exit status is shown when it ends

#### Scenario: A commit that fails shows its status
- **WHEN** the job ends with a status that is not 0
- **THEN** the message row shows the status and the last line as an error

#### Scenario: A line of the job is shown as safe text
- **WHEN** the job writes an escape sequence
- **THEN** no escape reaches the message row

#### Scenario: One commit runs at a time
- **WHEN** a commit is asked for while one runs
- **THEN** the request fails with "A commit is already running" and starts no job

#### Scenario: The request builds the argv from the message alone
- **WHEN** the message reads like options, is blank, or holds a NUL
- **THEN** it is one word after `-m`, or the request fails, and no other word of the plugin's reaches the argv

#### Scenario: A commit runs only under a trusted root
- **WHEN** the working directory is outside every root of `language.trusted_roots`
- **THEN** the request fails and no job starts

### Requirement: Push and pull are a host request of one word run as a job
API 2.20 SHALL give a plugin a host request, `transport(word)`, whose only input is the word `push` or `pull`. The host SHALL build the argv itself, `git push` or `git pull --ff-only --no-edit` under the safety words, with no remote, URL, refspec, or option from the plugin, and run it as a job on the async port in the working directory. The request SHALL fail for any other word, while a push or a pull runs, and outside a trusted root, starting nothing. The host SHALL show the job's lines as untrusted text and its exit status, an error for a status that is not 0, and tell the plugin when the job ends with a task result of the job's id.

#### Scenario: The host builds the argv of a push and of a pull
- **WHEN** a plugin asks for `push`, then for `pull`
- **THEN** git runs `push` and `pull --ff-only --no-edit` with no other word of the plugin's

#### Scenario: A word that is not push or pull is refused
- **WHEN** a plugin sends a remote, a URL, a refspec, an option, an empty word, or `PUSH`
- **THEN** the request fails with "A transport takes the word push or pull" and no job starts

#### Scenario: A pull that cannot fast-forward ends with its status
- **WHEN** the pull job ends with a status that is not 0
- **THEN** the message row shows the status and the last line as an error and no merge was started

#### Scenario: One push or pull runs at a time
- **WHEN** a request arrives while a push or a pull runs
- **THEN** it fails with "A push or pull is already running" and starts no job

#### Scenario: A push or a pull runs only under a trusted root
- **WHEN** the working directory is outside every root of `language.trusted_roots`
- **THEN** the request fails and no job starts

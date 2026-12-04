## ADDED Requirements

### Requirement: The host checks the directory of a git argv against the trusted roots
A program the host runs for a plugin, by `run_program` or as a task, whose argv is `git` SHALL be refused, with nothing started, when a `-C` directory, or the value of `--git-dir` or `--work-tree` (also as `--git-dir=VALUE`), among its global options is not an absolute path with no dot segment under a root of `language.trusted_roots`, or when the roots are not known. The working directory being trusted SHALL NOT make the repository above it trusted.

#### Scenario: A root outside every trusted root is refused by the host
- **WHEN** the working directory is /project/sub, only /project/sub is a trusted root, and a plugin runs git with `-C /project`
- **THEN** the request fails naming `language.trusted_roots` and no program starts

#### Scenario: A git-dir or a work-tree outside every trusted root is refused
- **WHEN** only /project is a trusted root and a plugin runs git with `--git-dir=/elsewhere/.git`, `--git-dir /elsewhere/.git`, or `--work-tree /elsewhere`
- **THEN** the request fails naming `language.trusted_roots` and no program starts, while the same options under /project run

#### Scenario: A -C after the subcommand is not a directory
- **WHEN** a plugin runs `git grep -C 3 x`, `git diff -C HEAD`, or `git -C /project log -C`
- **THEN** the program runs, no word after the subcommand being checked as a directory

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
API 2.19 SHALL give a plugin a host request, `commit(message)`, with the message as its only input. The host SHALL build the argv `git -c protocol.ext.allow=never -c core.fsmonitor=false -c core.hooksPath=/dev/null -c commit.gpgsign=false commit -m MESSAGE`, set `GIT_EDITOR` to `true` and keep the program environment of `run_program`, and run it as a job on the async port in the working directory, refused outside a trusted root, for a message of blanks, holding a NUL, or past 16,384 bytes, and while a commit runs. The host SHALL show the job's first line, which says that hooks and signing are off, each line of its output as untrusted text, and its exit status, an error for a status that is not 0, and SHALL tell the plugin when the job ends with a task result of the job's id. The host SHALL read no repository root: a trusted working directory makes no repository above it trusted, so the plugin owns the check of the repository root, asking git for it and holding it to `language.trusted_roots` before it calls.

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
API 2.20 SHALL give a plugin a host request, `transport(word)`, whose only input is the word `push` or `pull`. The host SHALL build the argv itself, `git push` or `git pull --ff-only --no-edit` under the safety words, with no remote, URL, refspec, or option from the plugin, and run it as a job on the async port in the working directory. The request SHALL fail for any other word, while a push or a pull runs, and outside a trusted root, starting nothing. The host SHALL show the job's lines as untrusted text and its exit status, an error for a status that is not 0, and tell the plugin when the job ends with a task result of the job's id. The host reads no repository root: a trusted working directory makes no repository above it trusted, so the plugin owns the check of the repository root, asking git for it and holding it to `language.trusted_roots` before it calls.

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

### Requirement: The push and the pull run with their own policy and environment
The argv of the push and of the pull SHALL carry, after the safety words, `-c core.hooksPath=/dev/null`, `-c core.sshCommand=ssh -o BatchMode=yes`, `-c credential.helper=`, `-c core.askPass=`, `-c push.gpgSign=false`, `-c merge.verifySignatures=false`, `-c gpg.program=`, and `-c gpg.ssh.program=`. The host SHALL set their environment itself, never from the plugin: `GIT_ALLOW_PROTOCOL` to `https:ssh` (file, git, and ext stay refused), `GIT_TERMINAL_PROMPT` to `0`, with no input, and remove `GIT_SSH_COMMAND`, `GIT_SSH`, `GIT_ASKPASS`, and `SSH_ASKPASS` from the child's environment. The process port SHALL remove a variable whose name is given with a leading minus.

#### Scenario: The two programs carry the policy words and the environment
- **WHEN** a plugin asks for `push` and for `pull`
- **THEN** the process port receives the safety words and the policy words on the command line, `GIT_ALLOW_PROTOCOL` set to `https:ssh`, `GIT_TERMINAL_PROMPT` set to `0`, and the four variables marked for removal

#### Scenario: The driver removes a variable of the editor's environment
- **WHEN** the editor's own environment sets `GIT_SSH_COMMAND` and the process runner starts a program with `-GIT_SSH_COMMAND` in its environment
- **THEN** the program sees the variable unset

#### Scenario: Every other program keeps an empty GIT_ALLOW_PROTOCOL
- **WHEN** a plugin runs a program, or a commit
- **THEN** `GIT_ALLOW_PROTOCOL` is the empty string and no variable is removed

### Requirement: A push or a pull ends with a git_change event and can be cancelled
API 2.20 SHALL add the event `git_change`, queued for the current buffer when the job of a `transport` request ends, with no plugin as its cause, so a plugin that shows what git tells of the repository asks git again. `cancel_task` with the id `transport` answered SHALL end the job's child, deliver no result, and let another push or pull start; any other id of a job SHALL fail with "No task N".

#### Scenario: git_signs reads the counts again after a push
- **WHEN** a push job ends and the branch's counts changed
- **THEN** the segment of git_signs shows the new counts

#### Scenario: A cancel ends the job
- **WHEN** a plugin cancels the push it started before it ends
- **THEN** its child is ended, no result is delivered, and a pull may start

### Requirement: A plugin marks the open buffers of changed files
API 2.20 SHALL give a plugin a host request, `mark_changed(paths)`, that marks each open, non-scratch buffer whose file is one of the paths, absolute or taken from the working directory, as changed on disk: the buffer SHALL stay listed with its text and become modified, as the buffer of a deleted file does. The response's number SHALL be how many buffers were marked, 0 being no failure.

#### Scenario: Buffers of the paths become modified
- **WHEN** a plugin marks `/project/a.txt` and `/project/sub/d.txt` while buffers of a.txt, b.txt, and sub/d.txt are open
- **THEN** the buffers of a.txt and sub/d.txt are modified, the buffer of b.txt is not, and the number is 2

## MODIFIED Requirements

### Requirement: The host runs a program with every git transport refused
Every program the `run_program` request starts, and every program of a task or a job but the push and the pull of the `transport` request, SHALL have `GIT_ALLOW_PROTOCOL` set to the empty string in its environment, beside `GIT_NO_LAZY_FETCH=1`, so a git it runs allows no transport, whatever the repository's configuration says and also with a git older than 2.44, which ignores `GIT_NO_LAZY_FETCH`, and a fetch, lazy or not, reaches no remote and starts no command. The push and the pull alone SHALL run with `GIT_ALLOW_PROTOCOL` set to `https:ssh`.

#### Scenario: run_program allows no transport
- **WHEN** a plugin under a trusted root runs a program
- **THEN** the process port receives `GIT_NO_LAZY_FETCH` set to `1` and `GIT_ALLOW_PROTOCOL` set to the empty string

#### Scenario: The driver adds an empty variable to the child environment
- **WHEN** the process runner captures a program with `GIT_ALLOW_PROTOCOL` set to the empty string
- **THEN** the program sees the variable set, and empty

#### Scenario: Only the push and the pull allow https and ssh
- **WHEN** a plugin asks for `push`
- **THEN** the process port receives `GIT_ALLOW_PROTOCOL` set to `https:ssh`, and the next program the plugin runs receives it empty again

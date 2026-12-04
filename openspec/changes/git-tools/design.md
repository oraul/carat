# Design: the git tools

## Context

`git_signs` asks git for the branch, the counts, and a file's text as program tasks of the async port (`host.submit_task("program", argv, label)`), which the host checks as `run_program` does (a trusted root, a name on the PATH) and runs through `ProgramRead`: at most 64 KiB, cut before a character, `PROGRAM_ENVIRONMENT` added (`GIT_NO_LAZY_FETCH=1`, an empty `GIT_ALLOW_PROTOCOL`). The async sprint also built `ProgramJob`, a program with no deadline whose output lines reach a listener, but no plugin request reaches it yet.

## Decisions

- One new plugin, `git` (`carat/plugins/git/`), not a growth of `git_signs`: the signs plugin keeps its own asks and tests (`editor_git_signs*` still pass), the new one owns the panel, the status reader, staging, the commit, push, and pull, the diff, and the blame. Both are registered in `config/plugins.caratrc`.
- The status reader is its own file set under the plugin (`StatusReader`, `StatusList`, `StatusEntry`), so the explorer of task 2 reads the same list. A plugin may require only the plugin API and files of its own directory, so how the explorer reaches the reader is decided in the theme of task 2 and written into this file then; it stays a single parser.
- A plugin may not require another plugin's directory, so the `git` plugin keeps its own `SafeText`, a copy of the finder's: the one sanitizer of its rows. Moving it into the plugin API is left to the backlog.
- The read cap is the host's: a task answers at most 65,532 bytes of text the host may have cut (the constant `git_signs` calls `TEXT_LIMIT`). An answer at or above it is read as cut: the last record is dropped, so the list ends at a whole record, and a truncated marker row follows. A status output of fewer bytes is whole. This also covers more untracked files than the cap, since `--untracked-files=all` lists them one by one.
- A rename or a copy entry (`R` or `C` in the staged or unstaged column) is followed by a second NUL-separated path, the original, which the reader takes as part of the entry. The default `--porcelain -z` format gives the new path first.
- The panel's rows are the name, cut to the window, then the two status letters in the last two cells, the staged letter first and the unstaged second, a blank for none; an untracked file shows `?` in the unstaged cell. The rows go through `SafeText`. A conflicted entry (`UU`, `AA`, `DD`) shows its two letters as git gives them.
- The repository root is `git rev-parse --show-toplevel`, run first as a task with the safety words and `--no-optional-locks`; every later git argv of the sprint is `git SAFE -C ROOT --no-optional-locks ...`, a path root-relative. Until the host check of the trusted roots lands (theme 2), the plugin accepts a ROOT only when it is the working directory or below it, since the host trusts the working directory and a parent could lie outside every trusted root.
- Bytes that are not UTF-8: a program task fails whole on them with the host's message ("git answered bytes that are not UTF-8"), so the list cannot show such a name with a `?`. Decided in theme 2: the panel shows that message as its one row in place of the list and clears its entries, which is safe and acts on no file; showing the other files needs the host to give a task's text with the bad bytes replaced, a change to every program task that is left to the backlog, since it needs a new kind of task. `SafeText` still shows any such byte as `?` for a name that does reach it.
- The root of every git argv: the plugin builds each argv in `Argv` (the safety words, `--no-optional-locks` on a read-only one, `--literal-pathspecs` on a change of the index) and checks it with `Argv.safe?` before it submits. The host, in `FileRequests`, refuses a git argv whose `-C` directory is not an absolute path with no dot segment under a root of `language.trusted_roots`, so the plugin no longer limits ROOT to the working directory and the panel opens from a subdirectory. A symbolic link in ROOT is not resolved, as the working directory's is not.
- Keys: the panel's own keymap through `open_scratch` bindings, configuration lines of the manifest; the leader group `g` of `config/default.caratrc` names `<leader>g` git.

## Themes

1. The status reader, the panel, and opening a file (tasks 1.1 to 1.4).
2. Staging, unstaging, and the root and trust of every git argv (1.5 to 1.9).
3. The host policy: the generic requests refuse commit, push, and pull; the commit request as a job; filter drivers refused (1.10 to 1.13).
4. The explorer's git state (2.1, 2.2).
5. Push and pull (3.1 to 3.4).
6. The diff and the blame (4.1 to 4.3).

## Risks

- The tasks are large; each theme leaves the editor usable, and a task that cannot meet its whole sprint line says so in the summary and goes to `docs/sprints/deferred.md` by the workflow's outcome step.

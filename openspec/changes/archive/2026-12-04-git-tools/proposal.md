# Proposal: the git tools

## Why

The user asked on 2026-12-02 for one git sprint from the git items the queue already holds, and on 2026-12-03 moved `explorer-git` into it after `git-panel`. Carat shows the git branch and the signs of one file (the `git_signs` plugin) but cannot list the changed files, stage one, commit, push, pull, show a diff against HEAD, or blame a line, and its file tree shows no git state. Every git process of this sprint runs through the async port the async sprint built (a task, or a job for a long one), never a blocking call on the editor thread, and every git argv carries the safety words, since a repository's configuration is untrusted text.

## What Changes

This change delivers roadmap item 14 of `docs/architecture.md` (`plugin-git-and-formatting`, its git half) as the new compiled plugin `git`, beside `git_signs`, which stays as it is.

- Sprint task 1, `git-panel`: the `git` plugin lists the changed files of `git status --porcelain -z --untracked-files=all` in a panel with right-aligned letters, opens a file, stages and unstages one, and commits through a host-built request run as a job; the host refuses a commit, push, or pull argv on its generic program and task requests, runs git under the hooks-off and signing-off policy, and refuses a filter driver the repository's own configuration sets.
- Sprint task 2, `explorer-git`: the explorer shows each file's git state, read through the status reader of task 1 as a task on the async port.
- Sprint task 3, `git-push-pull`: a dedicated host request takes the word push or pull and builds the argv and the environment itself, as a job.
- Sprint task 4, `git-diff-blame`: the diff of the current file against HEAD in a scratch buffer beside it, and the blame of the cursor's line in a float, both as tasks.

The change is applied in themes, one a start, each task test first; the delta specs of a theme are written with the theme.

## Out of scope

- A new magit-style design: the user set it aside for later.
- `git-signs-tasks`, which stayed in the async sprint, and the lint panel, the Claude bridge, and the other items of Pool items 9 and 10.
- The backlog entries cited by the tasks (`BRANCH and COUNTS repeat git_signs' safety arguments`, blame as virtual text): cited, not moved.

## Docs left unchanged

- CLAUDE.md: unchanged, no hard rule, workflow step, or command of the process changes.
- docs/conventions.md: unchanged, no make target or convention changes.
- docs/workflow.md: unchanged.

## Impact

- README.md: changed in the theme that adds the panel, one sentence naming the `git` plugin beside `git_signs`; the later themes add their commands to it.
- docs/architecture.md: unchanged, roadmap item 14 already names git as a plugin and the layer rules are met by a plugin that requires only the plugin API.
- `carat/plugins/git/`, `carat/plugin_api.rb`, `carat/use_cases/plugins/`, `carat/plugins/explorer/`, `config/`, `docs/plugins.md`, `docs/actions.md`, `docs/codebase-map.md`, `test/`.
- Delta specs: `git-panel` (new), `plugin-host`, and `file-explorer`, each with its theme.

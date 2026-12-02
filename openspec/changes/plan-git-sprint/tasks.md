# Tasks

## 1. The sprint

- [x] 1.1 write sprint 20261202T134859Z (test: sh tools/workflow.sh sprint-check docs/sprints/sprint.20261202T134859Z.md)

## 2. Review findings

- [x] 2.1 [review] name the diff as the saved file against HEAD, `git diff HEAD`, with a staged-only change and an unsaved buffer as rows (test: sh tools/git_sprint_test.sh diff)
- [x] 2.2 [review] add `--no-textconv` to the blame command and a stub textconv driver row (test: sh tools/git_sprint_test.sh blame)
- [x] 2.3 [review] set the hooks, signing, ssh command, and credential helper policy of the commit, push, and pull commands, with a stub hook row (test: sh tools/git_sprint_test.sh hooks)
- [x] 2.4 [review] name how the host recognises push and pull (a dedicated request with a fixed argv) and make the pull `--ff-only --no-edit` (test: sh tools/git_sprint_test.sh sync)
- [x] 2.5 [review] stage and unstage with `--literal-pathspecs` and `--`, with rows for names that look like options and pathspecs (test: sh tools/git_sprint_test.sh paths)
- [x] 2.6 [review] list the specs and the docs row the transport change of task 2 changes, and require its delta spec (test: sh tools/git_sprint_test.sh specs)
- [x] 2.7 [review] add rows for renames, copies, conflicts, the two status columns, and paths relative to the repository root (test: sh tools/git_sprint_test.sh status)

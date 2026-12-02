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
- [x] 2.8 [review] carry the safety words on every git argv of the sprint, the commit, push, and pull included, with askpass and fsmonitor stub rows (test: sh tools/git_sprint_test.sh safety)
- [x] 2.9 [review] name the transports the push and the pull allow and keep file, git, and ext refused, with an uploadpack stub row (test: sh tools/git_sprint_test.sh transports)
- [x] 2.10 [review] unstage with rm --cached while HEAD does not resolve, and both paths of a staged rename (test: sh tools/git_sprint_test.sh unstage)
- [ ] 2.11 [review] list untracked files one by one with --untracked-files=all and add an untracked directory row (test: sh tools/git_sprint_test.sh untracked)
- [ ] 2.12 [review] name the git run that decides a file is tracked, the blame line range, and the rows for no commit and an uncommitted line (test: sh tools/git_sprint_test.sh tracked)
- [ ] 2.13 [review] name where the push and pull request, its docs row, its spec, and each job's fixed environment are added (test: sh tools/git_sprint_test.sh request)
- [ ] 2.14 [review] record in the test's header that the tools case runs only its refusals in an empty directory, so a sprint edit needs no tools-test run, and that the test is dropped once the sprint is delivered; the finding's premise (a CI scope miss) is wrong (test: sh tools/git_sprint_test.sh scope)

# Tasks

## 1. The status reader, the panel, and opening a file (sprint task 1, git-panel)

- [x] 1.1 Read `git status --porcelain -z --untracked-files=all` into entries: the staged and the unstaged column, a conflicted entry, a rename or a copy with its second path read as part of the entry, a list cut at a whole record with a truncated marker past the read cap, names through the plugin's safe text [sprint 1] (test: make test-one T=test/plugins_git_status.rb)
- [x] 1.2 A command and its key open the git panel in a slot, listing the changed files with right-aligned letters, from git run as tasks on the async port (rev-parse then status, each `-c protocol.ext.allow=never -c core.fsmonitor=false`, `-C ROOT`, `--no-optional-locks`), never through run_program, an untracked directory listed as its files [sprint 1] (test: make test-one T=test/editor_git_panel.rb)
- [x] 1.3 Enter on a row opens the file joined to the repository root, a row of a subdirectory too, a renamed file by its new path [sprint 1] (test: make test-one T=test/editor_git_panel_open.rb)
- [x] 1.4 A slow git leaves keys handled and frames drawn while the list waits, and nothing runs outside a trusted root [sprint 1] (dup-of: 1.2)
  the async port, the safety words, and the trusted-root refusal were the work of 1.2, whose rows already hold; test/editor_git_panel_slow.rb adds the real fiber runner with a held git as proof, passing at once, so it has no red commit of its own

## 2. Staging and the root of every git argv (sprint task 1, git-panel)

- [x] 1.5 Stage and unstage the file under the cursor with `git --literal-pathspecs add -- PATH` and `restore --staged -- PATH`, then refresh the list, a file named `--help` or `:(glob)*` staging only itself [sprint 1] (test: make test-one T=test/editor_git_stage.rb)
- [x] 1.6 Unstage with `rm --cached --force -- PATH` while HEAD does not resolve, and a staged rename through both its paths [sprint 1] (test: make test-one T=test/editor_git_unstage.rb)
- [x] 1.7 Open the panel from a subdirectory with ROOT checked against language.trusted_roots by the host, and stage a file of a sibling directory [sprint 1] (test: make test-one T=test/editor_git_root.rb)
- [x] 1.8 Every git argv of the sprint carries the safety words and `--no-optional-locks` on each read-only one (rev-parse, ls-files, cat-file, config, diff, blame), a stub git that fails a run without it [sprint 1] (test: make test-one T=test/editor_git_words.rb)
- [x] 1.9 A file name holding bytes that are not UTF-8 shown safe [sprint 1] (test: make test-one T=test/editor_git_bytes.rb)

## 3. The host policy of the commit (sprint task 1, git-panel)

- [x] 1.10 The generic program and task requests refuse a git argv whose subcommand is commit, push, or pull [sprint 1] (test: make test-one T=test/use_cases_git_refusal.rb)
- [x] 1.11 The commit request: a host-built argv `git commit -m MESSAGE` run as a job with hooks and signing off and `GIT_EDITOR=true`, its exit status shown, the message read through a prompt [sprint 1] (test: make test-one T=test/editor_git_commit.rb)
- [x] 1.12 The commands that can run a filter driver (status, add, diff, blame, pull, commit) refused with a message while the repository's own configuration sets one [sprint 1] (test: make test-one T=test/editor_git_filters.rb)
- [x] 1.13 A docs row and a table-driven test for every command, key, and option of the panel, the commit request in docs/plugins.md and the plugin-host spec [sprint 1] (test: make test-one T=test/plugins_git_docs.rb)

## 4. The explorer shows each file's git state (sprint task 2, explorer-git)

- [x] 2.1 The explorer rows of a modified, an added, an untracked, and a deleted file carry `M A ? D` right-aligned in cyan, green, dim, and red, a folder holding a change a cyan dot, nothing outside a repository [sprint 2] (test: make test-one T=test/plugins_explorer_git.rb)
- [x] 2.2 The letters come from the status reader as a task on the async port, a path holding a format code point shown as a marker, a slow git leaving keys handled [sprint 2] (test: make test-one T=test/editor_explorer_git.rb)

## 5. Push and pull as jobs (sprint task 3, git-push-pull)

- [x] 3.1 A dedicated host request takes the word push or pull and builds `git push` and `git pull --ff-only --no-edit`, refusing a remote, a URL, or a refspec [sprint 3] (test: make test-one T=test/use_cases_git_transport.rb)
- [x] 3.2 The environment of the two jobs: GIT_ALLOW_PROTOCOL `https:ssh`, no terminal prompt, no GIT_SSH_COMMAND, GIT_SSH, GIT_ASKPASS, or SSH_ASKPASS, the policy words on the command line [sprint 3] (test: make test-one T=test/use_cases_git_transport_env.rb)
- [x] 3.3 A command and its key push and pull as jobs whose lines are shown as untrusted text, whose status is reported, and which a cancel stops, the branch counts refreshed at the end [sprint 3] (test: make test-one T=test/editor_git_push_pull.rb)
- [x] 3.4 A pull that moved HEAD marks the open buffers of its files changed on disk and refreshes the signs, a pull that cannot fast-forward ending with its status [sprint 3] (test: make test-one T=test/editor_git_pull_buffers.rb)

## 6. The diff and the blame (sprint task 4, git-diff-blame)

- [x] 4.1 A command and its key open the file's diff against HEAD in a scratch buffer beside it, colored by the plugin's tokenizer, a tracked check first, a note for an unsaved buffer [sprint 4] (test: make test-one T=test/editor_git_diff.rb)
- [x] 4.2 A command and its key show the blame of the cursor's line in a float with its commit, author, and date as safe text, a line not committed yet shown so [sprint 4] (test: make test-one T=test/editor_git_blame.rb)
- [x] 4.3 An untracked file, a new buffer, a path outside the tree, a repository with no commit, and a file added and not committed answered with a message and no git run beyond the check [sprint 4] (dup-of: 4.1)
  the tracked check first, the checks of the filter drivers, HEAD, and whether HEAD holds the file, and each refusal message were the work of 4.1 and 4.2, whose chain already holds; test/editor_git_diff_refusals.rb adds a row for every refusal and both keys as proof, passing at once, so it has no red commit of its own

## 7. The findings of the review round 1

- [x] 5.1 The pull runs with no filter-driver check (finding: The pull runs with no filter-driver check) [review] (test: make test-one T=test/editor_git_pull_filters.rb)
- [x] 5.2 git --git-dir and --work-tree skip the trusted -C directory check (finding: git --git-dir and --work-tree skip the trusted -C directory check) [review] (test: make test-one T=test/use_cases_git_dirs.rb)
- [x] 5.3 The -C scan reads past the subcommand and refuses git grep -C 3 (finding: The -C scan reads past the subcommand and refuses git grep -C 3) [review] (test: make test-one T=test/use_cases_git_subcommand_dirs.rb)
- [x] 5.4 A refused git submit after a reroot leaves the old root's marks (finding: A refused git submit after a reroot leaves the old root's marks) [review] (test: make test-one T=test/editor_explorer_git_reroot.rb)
- [x] 5.5 A pull whose root and HEAD read fails runs with no trusted-root check on the repository (finding: A pull whose root and HEAD read fails runs with no trusted-root check on the repository) [review] (test: make test-one T=test/editor_git_pull_root.rb)
- [x] 5.6 A file name can make the git panel's rows take diff colors (finding: A file name can make the git panel's rows take diff colors) [review] (test: make test-one T=test/editor_git_diff_marker.rb)

## 8. The findings of the review round 3

- [x] 6.1 Push runs with no repository-root trusted check, the pull has one (finding: Push runs with no repository-root trusted check, the pull has one) [review] (test: make test-one T=test/editor_git_push_root.rb)
- [x] 6.2 A narrow explorer colors the last character of a name with the git mark's group (finding: A narrow explorer colors the last character of a name with the git mark's group) [review] (test: make test-one T=test/plugins_explorer_git_narrow.rb)
- [x] 6.3 SafeText does not blank every invisible format character it says it does (finding: SafeText does not blank every invisible format character it says it does) [review] (test: make test-one T=test/plugins_git_invisible.rb)

## 9. The findings of the review round 4

- [x] 7.1 The diff and the blame run git from the working directory with no check of the repository root (finding: The diff and the blame run git from the working directory with no check of the repository root) [review] (test: make test-one T=test/editor_git_view_root.rb)
- [x] 7.2 A push or pull started while a pull runs clears the pull's HEAD and the buffers are never marked (finding: A push or pull started while a pull runs clears the pull's HEAD and the buffers are never marked) [review] (test: make test-one T=test/editor_git_transport_busy.rb)
- [x] 7.3 The git-panel spec still says the root is accepted only inside the working directory (finding: The git-panel spec still says the root is accepted only inside the working directory) [review] (test: sh tools/git_tools_docs_test.sh spec)
- [x] 7.4 Host#cancel_task and run_program comments do not say what docs/plugins.md now says (finding: Host#cancel_task and run_program comments do not say what docs/plugins.md now says) [review] (test: sh tools/git_tools_docs_test.sh comments)
- [x] 7.5 Host#commit comment lists cannot run git as a failure and omits the message length refusal (finding: Host#commit comment lists cannot run git as a failure and omits the message length refusal) [review] (test: sh tools/git_tools_docs_test.sh commit)

## 10. The findings of the review round 5

- [x] 8.1 Explorer shows A or D for a conflicted file the spec says is M (finding: Explorer shows A or D for a conflicted file the spec says is M) [review] (test: make test-one T=test/plugins_explorer_git_conflict.rb)
- [x] 8.2 Test labels still say the 2.18 host after the version moved to 2.20 (finding: Test labels still say the 2.18 host after the version moved to 2.20) [review] (test: sh tools/git_tools_docs_test.sh labels)

## 11. The findings of the review round 6

- [x] 9.1 The panel and the explorer read the root from the first line of a multi-line rev-parse answer (finding: The panel and the explorer read the root from the first line of a multi-line rev-parse answer) [review] (test: make test-one T=test/editor_git_root_lines.rb)

## 12. The findings of the review round 7

- [x] 10.1 The diff and blame root reader strips a trailing CR with chomp and accepts a root git did not name (finding: The diff and blame root reader strips a trailing CR with chomp and accepts a root git did not name) [review] (test: make test-one T=test/editor_git_root_cr.rb)
- [x] 10.2 SafeText leaves invisible format characters outside its list shown as they are (finding: SafeText leaves invisible format characters outside its list shown as they are) [review] (test: make test-one T=test/plugins_git_format_ranges.rb)
- [x] 10.3 Host commit and transport run git in the working directory with no trusted-root check of the repository above it (finding: Host commit and transport run git in the working directory with no trusted-root check of the repository above it) [review] (test: sh tools/git_tools_docs_test.sh owner)

## 13. The findings of the review round 8

- [x] 11.1 The commit-scopes guard passes a branch that adds no change with any task scope (finding: The commit-scopes guard passes a branch that adds no change with any task scope) [review] (test: sh tools/readme_rewrite_test.sh review-scopes-none)
- [ ] 11.2 Unquoted $tasks splits on a space in the repository path (finding: Unquoted $tasks splits on a space in the repository path) [review] (test: sh tools/readme_rewrite_test.sh review-scopes-space)

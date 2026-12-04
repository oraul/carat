feat(git): add the git plugin and the explorer git state

## Summary

Adds the compiled git plugin, which lists the changed files in a panel, stages and unstages a file, commits, pushes, pulls, shows the diff of the current file against HEAD, and blames the cursor line, and makes the explorer show each file's git state. Carat could only show the branch and the signs of one file, and a repository's configuration is untrusted text, so every git process runs on the async port as a task or a job with the safety words and a trusted-root check, never a blocking call on the editor thread.

---

## Changes

- Add the git plugin with a panel of changed files read from the porcelain status, right-aligned letters, Enter to open a file, and stage and unstage of the file under the cursor
- Add a host-built commit request run as a job with hooks and signing off, its message read through a prompt, and a refusal of commit, push, and pull argv on the generic program and task requests
- Add a dedicated host request that takes only the word push or pull and builds the argv and the environment itself, run as a job a cancel stops, with the open buffers of a pull's files marked changed on disk
- Add the diff against HEAD in a scratch buffer beside the file and the blame of the cursor line in a float, each behind a tracked check and a check of the repository root
- Add git state to the explorer rows as M, A, question mark, and D letters in color, a dot on a folder holding a change, read as a task on the async port
- Add the refusal of status, add, diff, blame, pull, and commit while the repository's own configuration sets a filter driver
- Add safe text for every name git prints: bytes that are not UTF-8, control characters, and invisible format characters are blanked or marked, and a name cannot take the diff colors
- Document every command, key, and option in docs/plugins.md, docs/actions.md, the codebase map, the README, and the git-panel, plugin-host, and file-explorer specs

---

## Testing

- Run the tests of every task test first, each red before its fix and green after, checked by the tdd step of the workflow in a throwaway worktree, all pass
- Run the tools test of the docs checks with sh tools/git_tools_docs_test.sh, all groups pass
- Run the security review of the diff over seven rounds, every finding fixed test first, and the last round reported no open finding
- Run the code review of the diff over the same rounds, every finding fixed test first, and the last round reported no open finding

---

## Notes

None

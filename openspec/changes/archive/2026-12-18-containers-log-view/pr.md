feat(containers): open the logs in a wrapped, followed tab

## Summary

Opens a container's logs in a buffer tab of their own, wrapped at the last text cell, following the tail, with each level toned, and gives the containers panel and the log tab a head row and a question-mark key hints dock. Logs opened in a 24 to 36 column right slot cut every line, never followed the tail, had no tone and an empty keymap, so a user could not read them or learn their keys. The host builds the wrapped page itself and keeps the log state off the buffer in a per-buffer store, so the load rows of tools/load_budget.txt hold their figures on main.

---

## Changes

- Add the log tab: plugin.containers.logs is tab or split, follow_container_logs takes the place, the plugin API goes to 2.27, and a second open of a container focuses its tab, titled by its name and made unique when the name is taken
- Add the wrapped log page: a line wraps at the last text cell with a faint continuation mark, and a resize rebuilds the rows once, 0.15 seconds after the last one, on the same source line
- Add the followed tail: the view anchors to the bottom, pauses on any motion up and counts the new lines, G resumes, and the scroll keys page half the rows
- Add the levels: ERROR, WARN, INFO and DEBUG get a mark and tone in the unicode and ascii sets, and the search count is drawn in the log view by position with no record per match
- Add the panel head row with the count and its keys, ordered name, state and image columns with toned states, restarting, starting and stopping shown with a dim ellipsis, and paging with the scroll keys
- Add the core action hints.window and bind the question mark in the panel and the log tab so the dock opens over the focused buffer's own keys, with shorter labels where the dock cut them
- Move the log classes into existing files as nested classes, add no file under carat for them, and read a nested class as a holder of its own in the lint, so no load row is raised
- Fix :bd N of a log in a split to close every window of the log, let go of a closed log's page when its job is cancelled, and stop the request id scan of a row at the row's end
- Document the keys and options in docs/actions.md and docs/plugins.md, name keymap.logs in docs/architecture.md, update docs/codebase-map.md, and archive the change with its delta specs
- Add one entry to docs/deferred.md asking whether the whole-library load rows may follow the library's file count when a feature adds a file

---

## Testing

- Run every task's own test through the tdd proof, 42 tasks each with a red commit that failed first and a fix that passed, all confirmed
- Run make lint, passes
- Run make docs-lint, passes
- Run make test-one on test/domain_log_scan.rb and test/editor_key_hints_window.rb after the last fix, both pass
- Read the result of the security review of the diff, no open finding
- Read the result of the code review, which raised findings 9.1 to 9.6 and 10.1, each recorded as a review task with a test that failed first, and all are closed

---

## Notes

The branch was set aside while main moved, and main was merged into it as one merge commit, the WIP commit staying in history; the use cases are readerless with typed instance variables and the new files keep the escape ratchet and strict RBS. The council that decided the load rows while the user was away raised no row of tools/load_budget.txt, cut the domain rows by taking the log state off Domain::Buffer, and nested each new class in an existing file; the user may overrule that, and folding the log state into buffer.rb was rejected because it would grow every domain test's analysis. The deferred entry asks the user to rule on the whole-library rows.

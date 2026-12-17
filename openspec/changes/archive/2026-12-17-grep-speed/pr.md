perf(grep): restore grep results on backspace, paste once

## Summary

The grep picker answers a backspace without searching again, and a paste into the command line runs one search and one prompt update. A key of the grep benchmark scenario takes 2.2 ms against 3.5 ms, and a key of the new paste scenario 1.6 ms against 15.8 ms, since a backspace rescanned 30,000 lines for results the key before had computed and a paste ran one search per pasted character. The picker keeps the states a narrowing replaces, and a backspace to one of those queries takes its state back, with the rows, their order, and the counts of a search from nothing.

---

## Changes

- Change the grep picker to keep up to eight states a narrowing replaced, so a backspace to a query searched a key before restores its matches and checks no line.
- Change the picker to drop every kept state when a file is added or a new listing starts, so a backspace never shows the rows of a file set that changed.
- Change the command line to gather the characters of a bracketed paste and insert them once at the paste end, so a paste runs one PreviewSearch or one live prompt update instead of one per character.
- Add the grep-paste scenario to the key benchmark, which pastes a string into the grep picker as one bracketed chunk.
- Lower grep in SCENARIO_BUDGETS from 1100 to 528 and add grep-paste at 321, each one above its measured figure of 527.5 and 320.5 objects per key, and update the comments and docs that cite them.
- Add the tests editor_grep_memo, editor_grep_memo_files, and editor_paste_cmdline, and tools/grep_speed_test.sh, whose groups check the figures design.md records and the budgets, comments, and docs that follow them.
- Document the figures before and after, each naming Spinel 22c7b3d3, in the change design, and list the new tests and script in the codebase map.

---

## Testing

- Run the three new carat tests with make test-one, editor_grep_memo, editor_grep_memo_files, and editor_paste_cmdline, all pass.
- Run sh tools/grep_speed_test.sh over all its groups, all pass.
- Run the workflow tdd proof over the 14 test and fix pairs, every one confirmed as failing before its fix and passing after.
- Measure the grep and grep-paste scenarios of the key benchmark with bench/run.sh at Spinel 22c7b3d3 on one pinned core, three runs each: grep 3.5 to 2.2 ms per key with 527.5 objects both before and after, grep-paste 15.8 to 1.6 ms per key with 2097.5 objects falling to 320.5.
- The security review of the diff found nothing open at the final head.
- The code review of the diff ran six rounds, each finding was applied as a test first task (the load budget row order, the usage comment, the groups run by tools_test.sh, the stale budget in comments, the deferred entry, and the closed-change figures), and the last round found nothing open.

---

## Notes

Spinel stays at 22c7b3d3 after the gated bump (#427) and no budget, ratio, cap, or guard is raised. A typed key still checks up to the line budget, so the 50 typed keys of the grep scenario keep their 3.1 ms, since making a narrowing faster would change which lines a key checks, which the spec fixes.

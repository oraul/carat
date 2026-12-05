feat(ui): polish floats, finder, hints, start screen, and spinner

## Summary

Redraws the existing surfaces of the editor to the look that docs/design.md decides: floats, splits, diagnostics, glyphs, the finder, the key hints, the start screen, the selected row, and the progress spinner. The shipped code differed from design.md in the places its section 7 lists, and this closes every one of those rows without changing a key, a command, an option, or a file format.

---

## Changes

- Dim the window text behind a modal float to the guide tone, draw float and notice titles from the left corner with a dim count, give the grep title the one name and count form, and move the float key box queries into the float painter
- Join the finder query, list, and preview in one frame with its keys in the border, draw folders dim and matched letters sapphire, mark the grep preview line, and style rows with checked group ids
- Add set_float_footer, plugin API 2.21, to draw a float footer in its bottom border, join floats that share an edge with tee glyphs, and let a float span carry the dim PmenuExtra group
- Dock the key hints above the status bar in four columns and draw the start screen gem in half blocks, with a test card of its tone letters
- Draw a menu selected row as the one accent look, the sidebar header bright with no fill, and the tab head in its own groups
- Show progress as a dim ellipsis and one spinner cell, and show the cursor line diagnostic after its code with an underline that keeps the selection, search, and pair highlights
- Draw split separators from the border style and ascii, give each glyph one meaning, and name the key in the finder and explorer empty views
- Read a palette key cell group, resolve a plugin unlisted float once, and bound a style_float span column and a token length
- Document the new look in docs/examples.md, docs/design.md, docs/plugins.md, docs/compatibility.md, and the Option.icons comment, and sync the delta specs of the archived facet-polish change
- Answer a failed text from a bare plugin host option and working directory so make diagnose resolves its readers, and expect the grep bench picker title with its counts
- Fix the commit-scopes group of tools/guard_lows_test.sh to judge commit scopes against the tasks.md the branch itself adds, including a change it archives by rename and more than one added change, and keep the groups that prove it
- Keep the grep picker allocations per key under main, with no per-row string in the matched columns, one list for every row, and a preview left as it is for an unchanged line, and give grep a budget of 1100 in PICKER_BUDGETS
- Keep the finder allocations per key at main, 382.0 against 383.0, by building a file row once for each path instead of once for each key, and give the finder a budget of 384 in PICKER_BUDGETS

---

## Testing

- Run every task test first through make test-one or its own tools test script, each red before its fix and green after, and confirm all 44 task pairs with the tdd step of the workflow, run exit 0
- Run make bench-budget, the grep bench now expects the picker title ending in its counts and a grep key allocates 606.9 objects, under the budget of 1100 and under main's 684.0, and a finder key allocates 382.0, under the budget of 384 and under main's 383.0
- Run the security review of the worktree diff, no finding is open
- Run the code review of the worktree diff in rounds, round 1 raised six findings and later rounds ten more, all sixteen closed test first as review tasks 8.1 to 8.6, 10.1, 11.1, 11.2, 12.1, 13.1, 14.1, 16.1, 17.1, 18.1, and 18.2, and the last round has no finding

---

## Notes

None

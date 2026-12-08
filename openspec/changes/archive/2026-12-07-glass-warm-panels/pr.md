feat(panels): move the side panels and lists onto the Glass warm grid

## Summary

Moves the side panels and the lists onto the Glass warm grid: a width that follows the screen, row fills that reach the panel edge, aligned git, palette, and grep columns, and one cut shape for long labels. The refinement council measured fixed 30 and 40 cell panels, fills one cell short, an empty-folder sentence that looks selected, ragged columns, and labels cut in two ways, and this is the fourth of the five look sprints that fix them. Painter constants and placement rules change only, with no new hex value.

---

## Changes

- Add the host request side_width (plugin API 2.23) that answers clamp(cols - 87, 24, 36) cells, so the explorer and the git panel open at that width unless an explicit width option is set, and ship plugin.explorer.width as 0
- Change the git panel to one left edge, one coloured letter column at cols - 2, the bar, fill, and bold label of a list row, and Staged and Changes groups in sentence case
- Change the explorer to mark only the cursor row with the bar, the fill, and a bold label, and to give the current file a bright name only when the cursor is elsewhere
- Change the palette to drop its id column, write keys in carat notation right-aligned two cells after the description, show the selected command id dim in the bottom border, and build the keys once when it opens
- Change grep rows to columns: the path padded to the widest and cut from the left, right-aligned line numbers, and code stripped of leading blanks, ending in a dim ellipsis when cut
- Change the palette, finder, explorer, git panel, and winbar to one cut shape, with trailing spaces trimmed before the dim ellipsis
- Fix row fills to cover the whole panel row including the edge cell, and draw no fill on empty-state rows such as the git panel No changes note
- Fix the plugin-version test group to pin API 2.23 after the bump
- Document the new request and the layouts in docs/plugins.md, docs/design.md, docs/compatibility.md, and docs/codebase-map.md, and archive the glass-warm-panels change with its delta specs merged into the file-explorer, git-panel, command-palette, file-finder, breadcrumbs, and plugin-host specs

---

## Testing

- Run tools/workflow.sh tdd on every task pair in a throwaway worktree, all tasks confirmed: each test fails before its fix and passes after
- Run the security review of the worktree diff, no open finding
- Run the code review of the worktree diff over two rounds: it raised two findings, the plugin-version group pinned to API 2.22 and the git panel No changes row taking the selected fill, both fixed test first, and the last round raised none

---

## Notes

None

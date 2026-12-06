feat(reading): navigate the reading view by place, heading, link, search

## Summary

Makes the markdown reading view navigable: it keeps your place when you toggle, rebuilds itself on write and on resize, and lets you jump by heading, follow links, and search the drawn text. The reading council found that every toggle lost your place, the view never reflowed, and there was no way to find a section or follow a link, and the refinement council's reading fixes (tables, headings, callouts, code band, lists) are folded in at the head of the sprint. A row-to-source map carries each drawn row's source line both ways, and the later features build on it.

---

## Changes

- Add a row-to-source map so toggling to the view and back keeps the cursor's place, and ToggleReading takes only the state
- Add the keymap.reading scope with q to leave the view and i, a, and o to open the source at the mapped line, and refuse every edit of a reading view with one dim message
- Rebuild the view on write and after a debounced resize through the async port, in slices for a large file, cancelled on leave
- Add heading jumps with ]] and [[, the outline on gO, the heading on the window's third row, and the section in the winbar
- Add link stepping, following with the target shown in the status bar, return with the jump keys, and footnote jumps, with a link target that keeps balanced parentheses and angle forms whole
- Add search over the drawn text with /, ?, n, and N, with the match count shown in the reading view
- Change tables to fit the measure with identifiers kept whole, to breathe by rows, and to fall back to records, with the header in the new group markup.table.head, and paint the cursor line over the whole table row or record
- Change blocks so later headings are bold, callouts read in full strength, the code band and right edge are one, blank rows keep one rhythm, and ordered lists align in one column
- Cap the views kept for the jump back at eight and release a view once the jump list comes back to it
- Document the design and the requirements in the archived change and its synced specs, and update design.md, the codebase map, and the default config

---

## Testing

- Run every test of the change's 24 tasks red then green in a throwaway worktree with the workflow's tdd step, all confirmed
- Run the build, the stage checks the diff needs, and the gates, including the type diagnosis and the scenario-name gate, fixing what each reported until all pass
- Run the security review of the worktree diff, no open finding after the last round
- Run the code review of the worktree diff in three rounds, five findings in the first two rounds all fixed test first, the last round with no finding

---

## Notes

The palette values of Glass warm round 2, the diagram flip and Mermaid drawing, and eased scrolling are out of scope and left to other changes. Compatibility notes are unchanged because the keys of the later themes are recorded as each is applied.

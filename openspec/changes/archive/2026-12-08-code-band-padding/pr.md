feat(reading): pad the code band and give the cursor line its own index

## Summary

Draws the Markdown reading view's code band as a padded band: one width for every block, two empty cells inside each side, and a fill row above and below the code. The council's measurements showed tokens drawn on the page ground, a ragged right edge, no right inset on wrapped rows, and a cursor line sharing the band's colour index at 256 colours. The band now has a layer of its own so tokens keep the band ground, and the cursor line takes its own 256-colour index.

---

## Changes

- Add a band layer of highlight groups so the tokens of a band keep the band ground on and off the cursor line, and read the split cell's guard from the sidebar layer only.
- Change every band to one width with two empty cells on each side of the code, a word wrap at a space or , ( . with a hanging indent, and the label ending at the measure end with a 2-cell gap.
- Change a list item's code block to stand on the item's text column with the item's indent stripped, ending the open item at a column-0 fence, a table, or a footnote definition.
- Add one fill-only band row above and one below the code where a band is drawn, each carrying its fence line, and let the search pass these rows without a scan.
- Change the 256-colour cursor line to its own index, 233 in carat-dark and 230 in carat-light, apart from the band's.
- Document candidate C's text in the reading view and formula lines of docs/design.md, and bring the markdown-reading and color-themes specs to match.
- Add tools/code_band_docs_test.sh, wired into tools/tools_test.sh and listed in docs/codebase-map.md, to check the design text, comments, and map.

---

## Testing

- Run the test-first pairs of every task in a throwaway worktree with the tdd step, each red before its fix and green after, all confirmed.
- Run the new and changed carat tests through make, all pass.
- Run sh tools/code_band_docs_test.sh for the design, comment, layout, map, and row comment checks, all pass.
- Run the security review, the result is no finding.
- Run the code review over three rounds, six findings in total, all closed by test-first tasks, and the last round has no finding.

---

## Notes

The code review findings are recorded as review tasks 6.1 to 8.2 in the archived change. The mermaid diagrams sprint and the motion sprint follow and take this band rule and this cursor-line index. A per-block wrap toggle and centring a wide block are left out.

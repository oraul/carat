feat(reading): draw the reading view as a page, not an editor buffer

## Summary

Draws the Markdown reading view as a page: a centred measure with a margin, headings by tone and space, frameless tables, code on a raised band, and a reading winbar and status bar in place of the editor chrome. The reading council the user decided on 2026-12-04 found the view looked like an editor buffer, with text at column 0, every heading bold, code spans in the added colour, boxes around tables, code, and quotes, and chrome that repeated the file name and showed the encoding and cursor. The formatter now takes one surface value, reading or float, so the documentation floats keep their look while the reading view gains its own, on the current palette and still formatted synchronously within READING_RAW_LIMIT.

---

## Changes

- Add DocsSurface, a reading or float value carrying the measure, the margin, and the figure width, taken by FormatDocs and MarkdownText.wrap in place of the framed flag, with the floats drawn as before and a toggle submitting no task
- Change the reading view to wrap at a centred measure of min(72, W - 4) with a left margin, figures to W - 4, and draw headings by tone and space with no marks
- Change inline marks so a code span sits on the raise with its markers kept, links are underlined, strong is bold, and strike is drawn, and draw lists with faint bullets, nesting, hanging numbers, and task lists, and quotes and callouts dim with no bar
- Change tables to draw frameless with a dim header and one faint rule, falling back to records when they cannot fit, with cells sliced at the unescaped pipe in one pass
- Change fenced code to a raise band hung 2 cells into the margin with a label and faint wrapped-row marks, resolve short fence names through the filetype table, and keep a 2-cell indent when there is no colour
- Add the centred thematic break, images as the word image and their alt text, footnote superscripts with the notes collected under a rule, front matter as one dim row, and a mermaid fence as a band labelled diagram · not drawn
- Add the reading winbar, the file name, a faint separator, and the section with a blank row under it, and the reading status bar, the pill, reading, and the position
- Add the reading highlight ids and tones on the current palette roles of both themes, and the ReadingState and SyntaxLines helpers beside the formatter, with one shared empty style list and one pass to shift a page
- Document the reading glyphs, the link underline, strong bold, and the Reading view element in docs/design.md, the quote and border rows in docs/compatibility.md, a test helper naming pitfall in docs/spinel-notes.md, and the new files in the code map
- Update the markdown-reading, hover-docs, color-themes, breadcrumbs, and status-bar specs and archive the change, with a test for every task and tools/reading_look_test.sh for the doc rows

---

## Testing

- Run sh tools/workflow.sh tdd on the change, which confirms all 26 tasks, each red commit failing before its fix and passing after, task 7.1 by a search that finds nothing, run exit 0
- Run the check stages the diff needs in verify at the head, among them the full test suite, make diagnose with no warning, and the key budget bench, all pass after the two verify fixes
- Run BASE=origin/main sh tools/gates.sh pr-body on this body, passes
- Run the security review, a reviewer agent reading the diff from origin main, and it found no security finding in any round
- Run the code review, a reviewer agent reading the same diff, whose first round found two findings, the compatibility rows and the quadratic indent, both closed by test-first review tasks, and the next round ended with no open finding

---

## Notes

The colour values stay those of the current palette, since Glass warm round 2 retunes them later, and navigation, re-wrap on resize, and the drawing of diagrams are left to the next two sprints of track D. Task 7.1 is closed as gone because the planning change that wrote the sprint had already moved markdown-reading-e and the fixed backlog entries. The two commits after the archive are verify fixes, test helpers renamed so make diagnose passes and one shared empty style list that puts the finder key back at the 382 objects of main, under its budget, and the late review reads them before the push.

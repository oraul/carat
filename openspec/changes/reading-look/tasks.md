# Tasks

## 1. The surface and the measure (sprint tasks 1 and 4)

- [x] 1.1 Give FormatDocs and MarkdownText.wrap one surface value, reading or float, in place of the framed flag, the floats unchanged and a toggle submitting no task [sprint 1] (test: make test-one T=test/use_cases_docs_surface.rb)
- [x] 1.2 Wrap the reading view at a centred measure of min(72, W - 4) with a left margin, figures to W - 4 [sprint 4] (test: make test-one T=test/use_cases_toggle_reading.rb)

## 2. Design rows and tones (sprint tasks 2 and 3)

- [x] 2.1 Record the reading glyphs, the link underline, strong bold, and the Reading view element in docs/design.md [sprint 2] (test: sh tools/reading_look_test.sh design-rows)
- [x] 2.2 Add the reading highlight ids and tones on the current palette's roles in both themes [sprint 3] (test: make test-one T=test/domain_theme.rb)

## 3. Headings, inline marks, lists, and quotes (sprint tasks 5 to 8)

- [x] 3.1 Draw headings by tone and space, with no marks [sprint 5] (test: make test-one T=test/domain_reading_headings.rb)
- [x] 3.2 Keep the markers inside a code span and draw inline marks on the raise, underlined, bold, and struck [sprint 6] (test: make test-one T=test/domain_reading_inline.rb)
- [x] 3.3 Tidy the documentation formatter's periodic findings: one CODE_INDENT, one heading helper, Buffer.from_docs, rows into the test [sprint 6] (test: make test-one T=test/domain_buffer_from_docs.rb)
- [x] 3.4 Draw lists with faint bullets, nested levels, hanging numbers, and task lists [sprint 7] (test: make test-one T=test/domain_reading_lists.rb)
- [x] 3.5 Draw quotes and callouts in dim with no bar [sprint 8] (test: make test-one T=test/domain_reading_quotes.rb)

## 4. Tables (sprint task 9)

- [x] 4.1 Draw a frameless table with a dim header, one faint rule, and its cells' marks kept [sprint 9] (test: make test-one T=test/domain_reading_tables.rb)
- [x] 4.2 Draw a table that cannot fit as records, never scrolling or falling back to source, ending at another block [sprint 9] (test: make test-one T=test/domain_reading_records.rb)
- [x] 4.3 Slice a table cell at once at its unescaped pipe and share the cut-finding loop of cell_lines and wrap [sprint 9] (test: make test-one T=test/domain_table_cells.rb)
- [x] 4.4 Take a continuation row's hang from the parsed row kind and replace last_line= with DocsText#append_to_last [sprint 9] (test: make test-one T=test/domain_reading_hang.rb)

## 5. Code, rules, images, footnotes, and diagrams (sprint tasks 10, 11, and 13)

- [x] 5.1 Draw a fenced block as a raise band hung 2 cells into the margin with a label and faint wrapped-row marks [sprint 10] (test: make test-one T=test/domain_reading_code.rb)
- [x] 5.2 Highlight a fence named by a short name as its filetype [sprint 10] (test: make test-one T=test/adapters_hover.rb)
- [x] 5.3 Keep a 2-cell code indent in place of the band without colour [sprint 10] (test: make test-one T=test/use_cases_reading_colour.rb)
- [x] 5.4 Draw the thematic break as a centred rule and an image as the word image and its alt text [sprint 11] (test: make test-one T=test/domain_reading_rules.rb)
- [x] 5.5 Draw footnote references as superscripts and collect the notes under a rule [sprint 11] (test: make test-one T=test/domain_reading_footnotes.rb)
- [x] 5.6 Draw front matter as one dim row and let its title stand in for a missing H1 [sprint 11] (test: make test-one T=test/domain_reading_front_matter.rb)
- [x] 5.7 Show a mermaid fence as a band labelled diagram · not drawn [sprint 13] (test: make test-one T=test/domain_reading_diagram.rb)

## 6. The reading chrome (sprint task 12)

- [x] 6.1 Draw the reading winbar as the file name, a faint separator, and the section [sprint 12] (test: make test-one T=test/adapters_winbar_reading.rb)
- [x] 6.2 Draw the reading status bar as the pill, reading, and the position [sprint 12] (test: make test-one T=test/adapters_status_bar.rb)
- [x] 6.3 Match the sample page cell for cell in an 80 by 46 window [sprint 12] (test: make test-one T=test/adapters_frame_presenter.rb)

## 7. Queue and backlog (sprint tasks 1, 6, 9, and 10)

- [x] 7.1 Move markdown-reading-e out of Pool item 7 and the entries the tasks fix out of their backlog files, done by the planning change that wrote the sprint, so no entry is left to move [sprint 1] (gone: grep -rnE "vim-folds-d., .markdown-reading-e|Documentation floats draw tables|split_cells copies each cell|periodic findings|short name is never highlighted|cell_lines repeats|A pipe line right after a table|Findings of markdown-reading-c" docs/queue-feature.md docs/backlog)

## 8. Review round 1.1

- [ ] 8.1 Say the reading view draws quotes indented and dim with no bar, and bars and borders only in the floats (finding: compatibility.md still says the reading view draws quote bars and table borders) [review] (test: sh tools/reading_look_test.sh compat-rows)
- [ ] 8.2 Shift a reading page's rows and spans in one pass (finding: DocsText#indent scans every span for each row, so place is quadratic in rows times spans) [review] (test: make test-one T=test/domain_docs_text_shift.rb)

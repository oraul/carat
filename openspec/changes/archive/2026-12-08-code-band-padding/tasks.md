# Tasks

## 1. The band ground (sprint task 1)

- [x] 1.1 Add the band layer to Highlight and the themes [sprint 1] (test: make test-one T=test/domain_theme.rb)
- [x] 1.2 Draw a band's tokens on the band ground, on and off the cursor line [sprint 1] (test: make test-one T=test/domain_reading_band_ground.rb)
- [x] 1.3 Keep the split cell's guard to the sidebar layer [sprint 1] (test: make test-one T=test/adapters_frame_presenter.rb)

## 2. The band's width, insets, wrap, and label (sprint task 2)

- [x] 2.1 Give every band one width, two-cell insets, and the label at the measure end [sprint 2] (test: make test-one T=test/domain_reading_code.rb)
- [x] 2.2 Wrap at a space or , ( . with a hanging indent [sprint 2] (test: make test-one T=test/domain_reading_wrap.rb)
- [x] 2.3 Stand a list item's block on the item's text column, its indent stripped [sprint 2] (test: make test-one T=test/domain_reading_lists.rb)
- [x] 2.4 Follow the same formula below 80 columns and on the edge document [sprint 2] (test: make test-one T=test/domain_reading_edges.rb)

## 3. The pad rows (sprint task 3)

- [x] 3.1 Add a fill row above and below a band where a band is drawn [sprint 3] (test: make test-one T=test/domain_reading_band_pads.rb)
- [x] 3.2 Land the toggle and the position on the pad rows and their fence lines [sprint 3] (test: make test-one T=test/use_cases_reading_position.rb)
- [x] 3.3 Keep the search off the pad rows [sprint 3] (test: make test-one T=test/domain_search_pad_rows.rb)

## 4. The cursor line's 256 index (sprint task 4)

- [x] 4.1 Give the 256-colour cursor line an index of its own [sprint 4] (test: make test-one T=test/domain_theme_cursor_line.rb)

## 5. The rule text (sprint task 5)

- [x] 5.1 Write design.md's reading view and formula lines as candidate C [sprint 5] (test: sh tools/code_band_docs_test.sh design)

## 6. Review round 1

- [x] 6.1 A table or a footnote definition at column 0 leaves item_column set, so a later indented fence is read as the item's block (finding: A table or footnote definition at column 0 leaves item_column set, so a later indented fence is read as the item's block) [review] (test: make test-one T=test/domain_reading_item_end.rb)
- [x] 6.2 The item_column paragraph in the class comment starts at column 0 (finding: The item_column paragraph in the class comment starts at column 0) [review] (test: sh tools/code_band_docs_test.sh comments)

## 7. Review round 2

- [x] 7.1 Comments of band and band_line are laid out raggedly (finding: Comments of band and band_line are laid out raggedly) [review] (test: sh tools/code_band_docs_test.sh layout)
- [x] 7.2 test/domain_reading_item_end.rb is listed under Window tests (finding: test/domain_reading_item_end.rb is listed under Window tests) [review] (test: sh tools/code_band_docs_test.sh map)

## 8. Review round 3

- [x] 8.1 A column-0 fence leaves item_column set, so a later indented fence is read as the item's block (finding: A column-0 fence leaves item_column set, so a later indented fence is read as the item's block) [review] (test: make test-one T=test/domain_reading_item_fence.rb)
- [x] 8.2 The row comment says the page's band holds its code from cell 4 but the table expects 6 (finding: The row comment says the page's band holds its code from cell 4 but the table expects 6) [review] (test: sh tools/code_band_docs_test.sh rowcomment)

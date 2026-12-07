# Tasks

## 1. Synchronized output (sprint task 8)

- [x] 1.1 Bracket every frame in synchronized output and end leave with it, never querying the mode [sprint 8] (test: make test-one T=test/adapters_screen_presenter.rb)

## 2. The grid (sprint task 1)

- [x] 2.1 Put the grid into docs/design.md as its binding layout rules, with sections 1 and 8 in agreement [sprint 1] (test: sh tools/glass_warm_grid_test.sh)

## 3. The gutter (sprint task 2)

- [x] 3.1 Give every window the sign column and 2 cells after the numbers, so code starts at x+6 [sprint 2] (test: make test-one T=test/adapters_frame_presenter.rb)

## 4. Chrome text on col 1 (sprint task 3)

- [x] 4.1 Start a tab label on col 1 with the mark at col 12, and draw a reading view's active tab as TabLineSel [sprint 3] (test: make test-one T=test/adapters_tab_bar.rb)
- [x] 4.2 Start command-line text and a message's info glyph on col 1 [sprint 3] (test: make test-one T=test/editor_messages.rb)
- [x] 4.3 Drop the visual-mode echo from the command line and show the bar cursor in every query [sprint 3] (test: make test-one T=test/editor_visual.rb)

## 5. The status bar (sprint task 4)

- [x] 5.1 Fill the pill to 9 cells for every mode, call O-PENDING PENDING, put the file at col 11, and show 7 segments [sprint 4] (test: make test-one T=test/adapters_status_bar.rb)
- [x] 5.2 Hold the position in a fixed 7-cell field, let transient segments grow leftward of the branch, group the counts, and drop segments in one order [sprint 4] (test: make test-one T=test/adapters_status_fields.rb)
- [x] 5.3 Right-align the pending keys to cols - 2 [sprint 4] (test: make test-one T=test/editor_key_hints.rb)

## 6. Splits (sprint task 5)

- [x] 6.1 Meet splits with a joint, drop the rule above a lower winbar, paint the split cell on the winbar background, and draw the focused winbar file bold [sprint 5] (test: make test-one T=test/editor_windows.rb)

## 7. The message edge (sprint task 6)

- [x] 7.1 Cut a diagnostic message so its dim ellipsis sits at cols - 2 [sprint 6] (test: make test-one T=test/adapters_message_edge.rb)

## 8. The start screen (sprint task 7)

- [x] 8.1 Centre the start hints on the gem with keys at the widest key plus 2, and draw no cursor there [sprint 7] (test: make test-one T=test/editor_start_screen.rb)

## 9. Review findings (round 1)

- [x] 9.1 compatibility.md still says visual modes show -- VISUAL -- on the message row (finding: compatibility.md still says visual modes show -- VISUAL -- on the message row) [review] (test: sh tools/glass_warm_review_test.sh visual)
- [x] 9.2 design.md section 8 and 9 drop order names the removed encoding and omits the percent, and cuts the file from the left (finding: design.md section 8 and 9 drop order names the removed encoding and omits the percent, and cuts the file from the left) [review] (test: sh tools/glass_warm_review_test.sh drop)
- [x] 9.3 compatibility.md paragraph above the status bar table still lists the encoding as a dim segment (finding: compatibility.md paragraph above the status bar table still lists the encoding as a dim segment) [review] (test: sh tools/glass_warm_review_test.sh encoding)

## 10. Review findings (round 2)

- [x] 10.1 Hit-enter question is drawn on col 0 against the grid's no-text rule (finding: Hit-enter question is drawn on col 0 against the grid's no-text rule) [review] (test: make test-one T=test/adapters_hit_enter.rb)

## 11. Review findings (round 3)

- [x] 11.1 compatibility.md still says a buffer with no signs has no sign column (finding: compatibility.md still says a buffer with no signs has no sign column) [review] (test: sh tools/glass_warm_review_test.sh signcolumn)
- [x] 11.2 compatibility.md cursor-shape sentence omits the hit-enter question's bar cursor (finding: compatibility.md cursor-shape sentence omits the hit-enter question's bar cursor) [review] (test: sh tools/glass_warm_review_test.sh cursorshape)

## 12. Review findings (round 4)

- [x] 12.1 plugins.md still lists the old editor segment priorities and the encoding (finding: plugins.md still lists the old editor segment priorities and the encoding) [review] (test: sh tools/glass_warm_review_test.sh plugins)
- [x] 12.2 Cursor-shape sentence at the end of the cursor section omits the hit-enter bar and the hidden start-screen cursor (finding: Cursor-shape sentence at the end of the cursor section omits the hit-enter bar and the hidden start-screen cursor) [review] (test: sh tools/glass_warm_review_test.sh cursorend)

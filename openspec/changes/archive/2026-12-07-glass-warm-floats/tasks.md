# Tasks

## 1. The list inset (sprint task 1)

- [x] 1.1 Start the finder's file preview text at j+4 with the bar column empty, as the grep preview does [sprint 1] (test: make test-one T=test/editor_float_inset_preview.rb)
- [x] 1.2 Stand the palette's rows on pad, bar, space, text so the query and the rows share col 17 at 120 [sprint 1] (test: make test-one T=test/editor_float_inset_palette.rb)
- [x] 1.3 Start the empty sentence at the list column in the finder, grep, and palette [sprint 1] (test: make test-one T=test/editor_float_inset_empty.rb)

## 2. The hover block (sprint task 1)

- [x] 2.1 Start a hover's fenced code on the prose column, marked by its fill and not by an indent [sprint 1] (test: make test-one T=test/editor_float_inset_hover.rb)

## 3. Modal placement of the finder and grep (sprint task 2)

- [x] 3.1 Place the finder and grep on row 2 to rows - 4 at width min(cols - 2, 140), centred by floor [sprint 2] (test: make test-one T=test/editor_modal_finder_place.rb)
- [x] 3.2 Place the palette and pick lists on row 2 at width min(cols - 2, 94), centred by floor [sprint 2] (test: make test-one T=test/editor_modal_palette_place.rb)
- [x] 3.3 Keep the finder's frame and its join while no file matches, the preview pane empty [sprint 2] (test: make test-one T=test/editor_modal_finder_empty.rb)

## 4. The quiet backdrop (sprint task 2)

- [x] 4.1 Draw no cursor line and no bold number behind a modal float, and every backdrop cell in GUIDE on BG [sprint 2] (test: make test-one T=test/adapters_modal_backdrop.rb)

## 5. The depth step (sprint task 3)

- [x] 5.1 Draw a depth step in SHADOW under modal floats only, the float one column and one row smaller [sprint 3] (test: make test-one T=test/adapters_depth_step.rb)
- [x] 5.2 Reword design.md's no-shadows rule to the narrowed depth step [sprint 3] (test: sh tools/glass_warm_floats_test.sh shadow)

## 6. Cursor popups (sprint task 4)

- [x] 6.1 Anchor a hover or blame float on the cursor column and clamp its right border to cols - 2 [sprint 4] (test: make test-one T=test/adapters_popup_anchor.rb)
- [x] 6.2 Flip a hover above when it does not fit above the status bar [sprint 4] (test: make test-one T=test/adapters_popup_flip.rb)
- [x] 6.3 Pad blame labels to 7 cells plus 2 so the values share a column [sprint 4] (test: make test-one T=test/editor_popup_blame.rb)

## 7. The completion frame (sprint task 5)

- [x] 7.1 Frame the completion menu with the shared inset and the bar off the border [sprint 5] (test: make test-one T=test/editor_completion_frame.rb)
- [x] 7.2 Join the docs pane on the right when 24 cells fit and only with documentation [sprint 5] (test: make test-one T=test/editor_completion_docs.rb)
- [x] 7.3 Draw the completion's detail column dim [sprint 5] (test: make test-one T=test/editor_completion_detail.rb)

## 8. The notice frame (sprint task 6)

- [x] 8.1 Stack the notices in one frame of one width joined by tee rows [sprint 6] (test: make test-one T=test/adapters_notice_frame.rb)
- [x] 8.2 Paint a notice's title on FLOAT and mark it by its level glyph [sprint 6] (test: make test-one T=test/adapters_notice_title.rb)
- [x] 8.3 Wrap a long notice to three rows and end it in a dim ellipsis [sprint 6] (test: make test-one T=test/adapters_notice_wrap.rb)

## 9. The key hint columns (sprint task 7)

- [x] 9.1 Lay the key hints in four columns, three under 100 columns, of short labels [sprint 7] (test: make test-one T=test/editor_hint_columns.rb)
- [x] 9.2 Stand two cells between the hints of every border [sprint 7] (test: make test-one T=test/editor_hint_borders.rb)
- [x] 9.3 Draw group labels in regular weight [sprint 7] (dup-of: 9.1)

## 10. Review findings (round 1)

- [x] 10.1 Blame float anchor column is fixed at -2 whatever option.winborder draws (finding: Blame float anchor column is fixed at -2 whatever option.winborder draws) [review] (test: make test-one T=test/editor_popup_blame_border.rb)

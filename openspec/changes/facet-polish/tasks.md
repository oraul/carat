# Tasks

## 1. Floats and the painter (sprint tasks 1 and 2)

- [x] 1.1 Dim the window text behind a modal float to the GUIDE tone, never under NO_COLOR nor behind a non-modal float [sprint 1] (test: make test-one T=test/adapters_float_dim.rb)
- [x] 1.2 Draw float and notice titles from the left corner with the count dim [sprint 2] (test: make test-one T=test/adapters_float_painter.rb)
- [x] 1.3 Give the grep title the one `Name N/M` form [sprint 2] (test: make test-one T=test/editor_finder_grep.rb)
- [x] 1.4 Move the float key's box queries into FloatPainter [sprint 2] (test: make test-one T=test/adapters_float_boxes.rb)

## 2. Splits and diagnostics (sprint tasks 3 and 9)

- [x] 2.1 Draw the split separators from the border style and ascii [sprint 3] (test: make test-one T=test/adapters_frame_presenter.rb)
- [x] 2.2 Show the cursor line's diagnostic after its code [sprint 9] (test: make test-one T=test/editor_lsp.rb)

## 3. Glyphs (sprint task 4)

- [x] 3.1 Give each glyph one meaning [sprint 4] (test: make test-one T=test/domain_icons.rb)

## 4. Plugin tokens and bounds (sprint task 5)

- [x] 4.1 Read a key cell's group in the palette and push the name's length as the token's [sprint 5] (test: make test-one T=test/editor_palette.rb)
- [x] 4.2 Resolve a plugin's unlisted float once for set_float_lines and style_float [sprint 5] (test: make test-one T=test/use_cases_plugin_floats.rb)
- [x] 4.3 Check a style_float span at column 1 << 40 and a token of length 1 << 40 [sprint 5] (test: make test-one T=test/editor_floats.rb)

## 5. The finder and empty views (sprint tasks 6 and 12)

- [x] 5.1 Join the finder's query, list, and preview in one frame with its keys in the border [sprint 6] (test: make test-one T=test/editor_finder.rb)
- [ ] 5.2 Mark the grep preview's matched line as design.md decides [sprint 6] (test: make test-one T=test/editor_finder_grep_preview.rb)
- [x] 5.3 Style the finder's rows with checked group ids [sprint 6] (test: make test-one T=test/editor_finder_groups.rb)
- [ ] 5.4 Name the key in the finder's and the explorer's empty views [sprint 12] (test: make test-one T=test/editor_empty_states.rb)
- [x] 5.5 Draw a float's footer in its bottom border with set_float_footer, API 2.19 [sprint 6] (test: make test-one T=test/editor_float_footer.rb)
- [x] 5.6 Join two floats that share an edge with the tee glyphs [sprint 6] (test: make test-one T=test/editor_float_joint.rb)
- [x] 5.7 Let a float span carry PmenuExtra, the dim group [sprint 6] (test: make test-one T=test/use_cases_plugin_syntax.rb)
- [ ] 5.8 Draw the finder's folders dim and its matched letters sapphire [sprint 6] (test: make test-one T=test/editor_finder_rows.rb)

## 6. Key hints and the start screen (sprint tasks 7 and 8)

- [ ] 6.1 Dock the key hints above the status bar [sprint 7] (test: make test-one T=test/editor_key_hints.rb)
- [ ] 6.2 Draw a test card of the start screen's gem [sprint 8] (test: make test-one T=test/domain_start_gem.rb)
- [ ] 6.3 Draw the gem in half blocks [sprint 8] (test: make test-one T=test/editor_start_screen.rb)

## 7. One accent and the spinner (sprint tasks 10 and 11)

- [ ] 7.1 Draw a menu's selected row as section 5's selected row [sprint 10] (test: make test-one T=test/adapters_selected_row.rb)
- [ ] 7.2 Draw the sidebar header's shown title bright with no fill and the head in its own groups [sprint 10] (test: make test-one T=test/adapters_tab_bar.rb)
- [ ] 7.3 Show progress as a dim ellipsis and one spinner cell [sprint 11] (test: make test-one T=test/adapters_status_bar.rb)

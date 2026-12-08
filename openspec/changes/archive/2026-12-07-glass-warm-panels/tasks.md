# Tasks

## 1. The panel width (sprint task 1)

- [x] 1.1 Answer a sidebar's width by clamp(cols - 87, 24, 36) through the host request side_width, API 2.23 [sprint 1] (test: make test-one T=test/editor_side_width.rb)
- [x] 1.2 Open the explorer at the sidebar width unless an explicit width is set [sprint 1] (test: make test-one T=test/editor_panel_width_explorer.rb)
- [x] 1.3 Open the git status panel at the same width, an explicit width still winning [sprint 1] (test: make test-one T=test/editor_panel_width_git.rb)

## 2. The row fills (sprint task 2)

- [x] 2.1 Run the explorer's cursor-row and selection fills over the sidebar's edge cell [sprint 2] (test: make test-one T=test/adapters_row_fill_explorer.rb)
- [x] 2.2 Run the git panel's row fill from its edge cell [sprint 2] (test: make test-one T=test/adapters_row_fill_git.rb)
- [x] 2.3 Draw no cursor-row fill on an empty-state row [sprint 2] (test: make test-one T=test/adapters_row_fill_empty.rb)

## 3. The git panel rows (sprint task 3)

- [x] 3.1 Put the git panel's title on the rows' column [sprint 3] (test: make test-one T=test/editor_git_panel_title.rb)
- [x] 3.2 Stand the git letters in one coloured column at cols - 2 [sprint 3] (test: make test-one T=test/editor_git_panel_letters.rb)
- [x] 3.3 Mark the git panel's cursor row with the bar, the fill, and a bold label [sprint 3] (test: make test-one T=test/editor_git_panel_cursor.rb)
- [x] 3.4 Group the git panel's entries under Staged and Changes in sentence case [sprint 3] (test: make test-one T=test/editor_git_panel_groups.rb)

## 4. The explorer row (sprint task 4)

- [x] 4.1 Mark the explorer's cursor row with the bar, the fill, and a bold file label [sprint 4] (test: make test-one T=test/editor_explorer_cursor_row.rb)
- [x] 4.2 Give the current file a bright name only when the cursor is elsewhere [sprint 4] (test: make test-one T=test/editor_explorer_current_name.rb)
- [x] 4.3 Keep the cursor row visible in light at 256 colors [sprint 4] (test: make test-one T=test/adapters_explorer_light_row.rb)

## 5. The palette rows (sprint task 5)

- [x] 5.1 Draw no id column in the palette rows and run the description to the key column minus 2 [sprint 5] (test: make test-one T=test/editor_palette_columns.rb)
- [x] 5.2 Write the palette keys in carat notation, right-aligned to r - 2 [sprint 5] (test: make test-one T=test/editor_palette_keys.rb)
- [x] 5.3 Show the selected command's id dim in the palette's bottom border [sprint 5] (test: make test-one T=test/editor_palette_id.rb)
- [x] 5.4 Build the palette's key strings once when it opens [sprint 5] (test: make test-one T=test/editor_palette_keys_once.rb)

## 6. The grep columns (sprint task 6)

- [x] 6.1 Draw grep rows as columns, the path padded to the widest and cut from the left [sprint 6] (test: make test-one T=test/editor_grep_path_column.rb)
- [x] 6.2 Right-align the grep line numbers and strip the code's leading whitespace [sprint 6] (test: make test-one T=test/editor_grep_number_code.rb)
- [x] 6.3 End a grep line cut at the list's edge in a dim ellipsis [sprint 6] (test: make test-one T=test/editor_grep_cut.rb)

## 7. The cut mark (sprint task 7)

- [x] 7.1 Trim trailing spaces before the ellipsis in the palette and keep it off the free column [sprint 7] (test: make test-one T=test/editor_cut_palette.rb)
- [x] 7.2 Cut the finder's rows with one shape [sprint 7] (test: make test-one T=test/editor_cut_finder.rb)
- [x] 7.3 Cut the explorer's names with one shape [sprint 7] (test: make test-one T=test/editor_cut_explorer.rb)
- [x] 7.4 Cut the git panel's rows with one shape [sprint 7] (test: make test-one T=test/editor_cut_git.rb)
- [x] 7.5 Cut the winbar's path with one shape [sprint 7] (test: make test-one T=test/adapters_cut_winbar.rb)

## 8. Review findings (rounds 1.1 and 1.2)

- [x] 8.1 plugin-version group still pins API 2.22 after the bump to 2.23 (finding: plugin-version group still pins API 2.22 after the bump to 2.23) [review] (test: sh tools/async_port_test.sh plugin-version)
- [x] 8.2 The git panel's No changes row takes the selected-row fill (finding: The git panel's No changes row takes the selected-row fill) [review] (test: make test-one T=test/editor_git_panel_notes.rb)

## 9. CI fix (metrics-compare)

- [ ] 9.1 Build each grep row once, so a key allocates no more than main's [ci] (test: make test-one T=test/editor_grep_row_cache.rb)

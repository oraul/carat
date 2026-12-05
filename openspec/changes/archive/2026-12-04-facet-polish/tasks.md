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
- [x] 5.2 Mark the grep preview's matched line as design.md decides [sprint 6] (test: make test-one T=test/editor_finder_grep_preview.rb)
- [x] 5.3 Style the finder's rows with checked group ids [sprint 6] (test: make test-one T=test/editor_finder_groups.rb)
- [x] 5.4 Name the key in the finder's and the explorer's empty views [sprint 12] (test: make test-one T=test/editor_empty_states.rb)
- [x] 5.5 Draw a float's footer in its bottom border with set_float_footer, API 2.21 [sprint 6] (test: make test-one T=test/editor_float_footer.rb)
- [x] 5.6 Join two floats that share an edge with the tee glyphs [sprint 6] (test: make test-one T=test/editor_float_joint.rb)
- [x] 5.7 Let a float span carry PmenuExtra, the dim group [sprint 6] (test: make test-one T=test/use_cases_plugin_syntax.rb)
- [x] 5.8 Draw the finder's folders dim and its matched letters sapphire [sprint 6] (test: make test-one T=test/editor_finder_rows.rb)

## 6. Key hints and the start screen (sprint tasks 7 and 8)

- [x] 6.1 Dock the key hints above the status bar [sprint 7] (test: make test-one T=test/editor_key_hints.rb)
- [x] 6.2 Draw a test card of the start screen's gem [sprint 8] (test: make test-one T=test/domain_start_gem.rb)
- [x] 6.3 Draw the gem in half blocks [sprint 8] (test: make test-one T=test/editor_start_screen.rb)

## 7. One accent and the spinner (sprint tasks 10 and 11)

- [x] 7.1 Draw a menu's selected row as section 5's selected row [sprint 10] (test: make test-one T=test/adapters_selected_row.rb)
- [x] 7.2 Draw the sidebar header's shown title bright with no fill and the head in its own groups [sprint 10] (test: make test-one T=test/adapters_tab_bar.rb)
- [x] 7.3 Show progress as a dim ellipsis and one spinner cell [sprint 11] (test: make test-one T=test/adapters_status_bar.rb)

## 8. Review round 1

- [x] 8.1 Diagnostic underline overwrites the selection, search, and pair highlights (finding: Diagnostic underline overwrites the selection, search, and pair highlights) [review] (test: make test-one T=test/adapters_diagnostic_selection.rb)
- [x] 8.2 Start screen doc still gives the old minimum size and the progress bar (finding: Start screen doc still gives the old minimum size and the progress bar) [review] (test: make test-one T=test/docs_start_screen_review.rb)
- [x] 8.3 UI group count is 70 and the five other new groups are not named (finding: UI group count is 70 and the five other new groups are not named) [review] (test: make test-one T=test/docs_theme_groups_review.rb)
- [x] 8.4 Finder empty-list text in the doc is the old `No match` (finding: Finder empty-list text in the doc is the old `No match`) [review] (test: make test-one T=test/docs_finder_empty_review.rb)
- [x] 8.5 README still describes the bottom-row diagnostic and the progress bar (finding: README still describes the bottom-row diagnostic and the progress bar) [review] (test: make test-one T=test/docs_readme_progress_review.rb)
- [x] 8.6 Option.icons comment still says the ascii set draws the progress bar (finding: Option.icons comment still says the ascii set draws the progress bar) [review] (test: make test-one T=test/config_icons_comment_review.rb)

## 9. Verify

- [x] 9.1 Answer a failed text from a bare host's option and working directory, so make diagnose leaves their readers resolved (test: make test-one T=test/use_cases_plugin_host_base.rb)
- [x] 9.2 Check the grep bench's picker title against the counts the picker now shows, "Grep 0/151000" (test: make bench-budget)

## 10. Review round 3

- [x] 10.1 commit-scopes reads a deleted or unrelated tasks.md as the branch's change (finding: commit-scopes reads a deleted or unrelated tasks.md as the branch's change) [review] (test: sh tools/guard_lows_test.sh commit-scopes-diff)

## 11. Review round 3.2

- [x] 11.1 commit-scopes skips a change the branch archives by rename (finding: commit-scopes skips a change the branch archives by rename) [review] (test: sh tools/guard_lows_test.sh commit-scopes-rename)
- [x] 11.2 commit-scopes judges every scope against only the first added tasks.md (finding: commit-scopes judges every scope against only the first added tasks.md) [review] (test: sh tools/guard_lows_test.sh commit-scopes-many)

## 12. Review round 3.1

- [x] 12.1 Pull request text says README.md is documented, but the branch leaves README.md unchanged (finding: Pull request text says README.md is documented, but the branch leaves README.md unchanged) [review] (test: make test-one T=test/docs_pr_text_review.rb)

## 13. Review round 3.2

- [x] 13.1 Pull request text counts 35 task pairs and nine review tasks, tasks.md now has 36 and ten (finding: Pull request text counts 35 task pairs and nine review tasks, tasks.md now has 36 and ten) [review] (test: make test-one T=test/docs_pr_counts_review.rb)

## 14. Review round 6.1

- [x] 14.1 The merge keeps main's own_tasks_md under the branch's comments and caller (finding: The merge keeps main's own_tasks_md under the branch's comments and caller) [review] (test: sh tools/guard_lows_test.sh commit-scopes-cwd)

## 15. Metrics

- [x] 15.1 Keep the grep picker's allocations per key near main's, as the finder's styling of its rows allocated 1306.9 against 684.0 (test: make bench-budget PICKER_BUDGETS=grep:1100)

## 16. Review round 8.1

- [x] 16.1 Merge resolution drops the regression tests of review tasks 10.1, 11.1, 11.2 and 14.1 (finding: Merge resolution drops the regression tests of review tasks 10.1, 11.1, 11.2 and 14.1) [review] (test: sh tools/guard_lows_test.sh commit-scopes-proofs)

## 17. Review round 8.2

- [x] 17.1 commit-scopes-proofs re-runs the five groups that the default run and tools_test.sh already run (finding: commit-scopes-proofs re-runs the five groups that the default run and tools_test.sh already run) [review] (test: sh tools/guard_lows_test.sh commit-scopes-once)

## 18. Review round 8.3

- [x] 18.1 Pull request text counts 40 task pairs and thirteen review tasks, tasks.md now has 41 and fourteen (finding: Pull request text counts 40 task pairs and thirteen review tasks, tasks.md now has 41 and fourteen) [review] (test: make test-one T=test/docs_pr_review_list.rb)
- [x] 18.2 commit-scopes-own none case pattern weakened to the scope alone, no longer proves the no-tasks.md message (finding: commit-scopes-own none case pattern weakened to the scope alone, no longer proves the no-tasks.md message) [review] (test: sh tools/guard_lows_test.sh commit-scopes-message)

## 19. Metrics, CI

- [ ] 19.1 Keep the finder's allocations per key at main's 383.0, as the styled rows allocated 488.0 and metrics-compare fails (test: make bench-budget PICKER_BUDGETS=finder:384)

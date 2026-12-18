# Tasks

## 1. The log tab's place and name (sprint task 1)

- [x] 1.1 Read plugin.containers.logs, raise the API to 2.27, and give follow_container_logs a place [sprint 1] (test: make test-one T=test/plugins_container_log_place.rb)
- [x] 1.2 Open the logs in a buffer tab named after the container, focused, and close the panel [sprint 1] (test: make test-one T=test/editor_containers_log_tab.rb)
- [x] 1.3 Focus the tab of a second open of the same container, with no second buffer [sprint 1] (test: make test-one T=test/editor_containers_log_again.rb)
- [x] 1.4 Open the logs in a full-height right edge slot under split [sprint 1] (test: make test-one T=test/editor_containers_log_split.rb)
- [x] 1.5 Restate the right-slot rows of the logs tests for the tab, proved by rows of the tab test [sprint 1] (dup-of: 1.2)

## 2. The log tab's keys, head row, and cells (sprint task 1)

- [x] 2.1 Give the log buffer its own keymap, q closing the tab and ending the follow [sprint 1] (test: make test-one T=test/editor_containers_log_keys.rb)
- [x] 2.2 Paint the head row with the name, the state, the follow state, and the keys [sprint 1] (test: make test-one T=test/editor_containers_log_head.rb)
- [x] 2.3 Lay the log rows, the marks, and the status bar at 80x24, 120x36, and 160x48 [sprint 1] (test: make test-one T=test/editor_containers_log_cells.rb)

## 3. The wrapped log page (sprint task 2)

- [x] 3.1 Wrap a line at the last text cell by the page's rule [sprint 2] (test: make test-one T=test/domain_log_wrap.rb)
- [x] 3.2 Build the log's rows from its source lines, one set_lines per arriving line, the trim in sources [sprint 2] (test: make test-one T=test/editor_containers_log_wrap.rb)
- [x] 3.3 Rebuild the rows once, 0.15 seconds after the last resize, with the cursor on the same source line [sprint 2] (test: make test-one T=test/editor_containers_log_rebuild.rb)
- [x] 3.4 Draw the faint wrap mark in the mark column of every continuation row [sprint 2] (test: make test-one T=test/editor_containers_log_marks.rb)
- [x] 3.5 Hold the allocations per key of a 10000-line page in a logs scenario of the benchmark [sprint 2] (test: make test-one T=test/editor_containers_log_alloc.rb)

## 4. The followed tail (sprint task 3)

- [x] 4.1 Follow the tail anchored to the bottom while the cursor is on the last row [sprint 3] (test: make test-one T=test/editor_containers_log_follow.rb)
- [x] 4.2 Pause on any motion off the last row, count the new lines, and resume with G [sprint 3] (test: make test-one T=test/editor_containers_log_pause.rb)
- [x] 4.3 Page half the log rows with the scroll keys and keep the text under a paused cursor on a trim [sprint 3] (test: make test-one T=test/editor_containers_log_paging.rb)

## 5. The levels and the count (sprint task 4)

- [x] 5.1 Classify a line's level from its first 80 bytes, a line with none taking the one before it [sprint 4] (test: make test-one T=test/domain_log_level.rb)
- [x] 5.2 Mark and tone the levels, with no fill, in the unicode and ascii sets [sprint 4] (test: make test-one T=test/editor_containers_log_levels.rb)
- [x] 5.3 Draw the match count in the log view and keep the mark column out of search [sprint 4] (test: make test-one T=test/editor_containers_log_count.rb)
- [x] 5.4 Count the matches of a search on a log page by position, with no record per match [sprint 4] (test: make test-one T=test/editor_containers_log_tally.rb)

## 6. The panel's head and states (sprint task 5)

- [x] 6.1 Paint the panel's head row with the count and its keys [sprint 5] (test: make test-one T=test/editor_containers_head.rb)
- [x] 6.2 Order the columns name, state, and image, tone the states, and start the rows at col 1 [sprint 5] (test: make test-one T=test/editor_containers_columns.rb)
- [x] 6.3 Show restarting, starting, and stopping with a dim ellipsis until the task ends [sprint 5] (test: make test-one T=test/editor_containers_doing.rb)
- [x] 6.4 Page the panel with the scroll keys, half its rows [sprint 5] (test: make test-one T=test/editor_containers_paging.rb)

## 7. The window's own keys (sprint task 6)

- [x] 7.1 Add the core action hints.window that opens the dock over the focused buffer's own keys [sprint 6] (test: make test-one T=test/editor_key_hints_window.rb)
- [x] 7.2 Bind the question mark in the panel and the log tab, and shorten the labels the dock cuts [sprint 6] (test: make test-one T=test/editor_key_hints_panel.rb)

## 8. The load rows held (the council's decision, while the user was away)

- [x] 8.1 Take the log state off Domain::Buffer: the log classes nested in ContainerListener, kept per buffer id in a store, beside tabbed bools [sprint 6] (test: make test-one T=test/domain_buffer_logged.rb)
- [x] 8.2 Nest LogRebuild and LogTask in ReadingRebuild, which rebuilds reading pages, so no file is new [sprint 6] (test: make test-one T=test/adapters_assembly.rb)
- [x] 8.3 Nest ContainerNames and ContainerText in ContainerLogView [sprint 6] (test: make test-one T=test/plugins_container_requests.rb)
- [x] 8.4 Nest LogLines in FakeContainers, the double that pushes the lines [sprint 6] (test: make test-one T=test/doubles_fake_containers.rb)
- [x] 8.5 Nest HintsHandler in PaletteHandler, the other discovery handler [sprint 6] (test: make test-one T=test/editor_key_hints.rb)
- [x] 8.6 Hold every row of tools/load_budget.txt at its figure on main, none raised [sprint 6] (test: sh tools/narrow_loads_test.sh budget)
- [x] 8.7 Read a class nested in a file as a holder of its own in the shared holder rule of the lint [sprint 6] (test: make test-one T=test/lint.rb)
- [x] 8.8 Narrow the requires of the place test to the files it names, and give it its row [sprint 6] (test: sh tools/narrow_loads_test.sh rest)
- [x] 8.9 Read the planner's proposal rows for a change with delta specs by its own proposal and no skip_specs [sprint 6] (test: sh tools/workflow_test.sh plans-into-proposals)
- [x] 8.10 Read the matches a screen highlights as spans written into one reused hit, so the logs scenario holds its budget on main's match record [sprint 6] (test: make test-one T=test/domain_search.rb)

## 9. Findings of the review

- [x] 9.1 Log tab title is the container name, so two logs or the panel can share one scratch buffer (finding: Log tab title is the container name, so two logs or the panel can share one scratch buffer) [review] (test: make test-one T=test/editor_containers_log_titles.rb)
- [x] 9.2 :bd N on a log in a split, from another window, swaps a file buffer into the right edge slot (finding: :bd N on a log in a split, from another window, swaps a file buffer into the right edge slot) [review] (test: make test-one T=test/editor_containers_log_delete.rb)
- [x] 9.3 The logs budget comment gives a figure of 75.0, but task 8.10 left the scenario at 66.8 (finding: The logs budget comment gives a figure of 75.0, but task 8.10 left the scenario at 66.8) [review] (test: sh tools/narrow_loads_test.sh scenario)
- [x] 9.4 architecture.md scope list omits the new keymap.logs scope (finding: architecture.md scope list omits the new keymap.logs scope) [review] (test: make test-one T=test/docs_keymap_scopes_review.rb)
- [x] 9.5 A closed log's page is held until the next log is followed, though the comments say none is held (finding: A closed log's page is held until the next log is followed, though the comments say none is held) [review] (test: make test-one T=test/editor_containers_log_forget.rb)
- [x] 9.6 Proposal says docs/architecture.md is unchanged, but the delivery changed it (finding: Proposal says docs/architecture.md is unchanged, but the delivery changed it) [review] (test: make test-one T=test/docs_log_proposal_review.rb)

## 10. Findings of the review, round 2.4

- [x] 10.1 LogLevel.tones rescans the whole source line for a request id on every row, so a long wrapped line costs rows times bytes (finding: LogLevel.tones rescans the whole source line for a request id on every row, so a long wrapped line costs rows times bytes) [review] (test: make test-one T=test/domain_log_scan.rb)

# Tasks

## 1. The record filter on the host (sprint task 1)

- [x] 1.1 Find a literal in a line by ASCII smartcase and charge the scan to the search budget [sprint 1] (test: make test-one T=test/domain_log_filter.rb)
- [x] 1.2 Group the page's sources into records and hide the sources a filter drops, with no rows [sprint 1] (test: make test-one T=test/domain_log_records.rb)
- [x] 1.3 Raise the API to 2.28 and give filter_container_logs, which stores the pattern and fails for a buffer that is no log [sprint 1] (test: make test-one T=test/plugins_container_log_filter.rb)
- [x] 1.4 Rebuild the filtered page as one paced task, the pattern becoming the last search [sprint 1] (test: make test-one T=test/editor_containers_log_filter.rb)
- [x] 1.5 Test an arriving line against the filter and append a matching record whole [sprint 1] (test: make test-one T=test/editor_containers_log_filter_follow.rb)
- [x] 1.6 Stop a pathological pattern at the budget with E363 and keep the page [sprint 1] (dup-of: 1.4)

## 2. The & prompt, the readout, and Esc (sprint task 1)

- [x] 2.1 Open the live prompt with & on the command line, the token under the cursor as its placeholder [sprint 1] (test: make test-one T=test/editor_containers_log_prompt.rb)
- [x] 2.2 Show the match count at the right of the command line while the prompt is open [sprint 1] (test: make test-one T=test/editor_containers_log_prompt_count.rb)
- [x] 2.3 Show the filter readout and the filter's keys in the head row [sprint 1] (test: make test-one T=test/editor_containers_log_readout.rb)
- [x] 2.4 Clear the filter with Esc, reopen it with &, and clear it with an empty & [sprint 1] (test: make test-one T=test/editor_containers_log_clear.rb)
- [x] 2.5 Add the filter keys to the log tab's dock and the docs rows and the design text [sprint 1] (test: make test-one T=test/editor_containers_log_filter_dock.rb)
- [x] 2.6 Hold the allocations of the filter keys in the logs scenario of the benchmark [sprint 1] (test: make test-one T=test/editor_containers_log_filter_alloc.rb)

## 3. Jumps between errors and warnings (sprint task 2)

- [x] 3.1 Scan the kept levels for the next and previous record of a level without allocating [sprint 2] (test: make test-one T=test/domain_log_jump.rb)
- [x] 3.2 Bind ]e [e ]w [w in the log tab, pausing the follow and saying no more errors at an end [sprint 2] (test: make test-one T=test/editor_containers_log_jumps.rb)
- [x] 3.3 Add the jumps to the dock, the docs rows, and the head strip [sprint 2] (test: make test-one T=test/editor_containers_log_jumps_dock.rb)

## 4. Open the code a log line names (sprint task 3)

- [x] 4.1 Read the path and the line of a path:line in a source line, the token under the cursor first [sprint 3] (test: make test-one T=test/domain_log_path.rb)
- [x] 4.2 Open the file at that line in a new tab with enter and gF, the log tab staying [sprint 3] (test: make test-one T=test/editor_containers_log_open.rb)
- [x] 4.3 Refuse a line with no path, a path outside the project, and a path that does not exist [sprint 3] (test: make test-one T=test/editor_containers_log_open_refused.rb)
- [x] 4.4 Add the open keys to the dock and the docs rows [sprint 3] (test: make test-one T=test/editor_containers_log_open_dock.rb)

## 5. Search the whole token (sprint task 4)

- [x] 5.1 Read the token under the cursor, the run of letters, digits, and . : / _ - with brackets and quotes stripped [sprint 4] (test: make test-one T=test/domain_log_token.rb)
- [x] 5.2 Bind * and # in the log tab to the literal whole-token search, counted and pausing the follow [sprint 4] (test: make test-one T=test/editor_containers_log_token.rb)
- [x] 5.3 Add the token keys to the dock and the docs rows [sprint 4] (test: make test-one T=test/editor_containers_log_token_dock.rb)

## 6. Restart and copy from the log (sprint task 5)

- [x] 6.1 Restart the tab's container with r, the head row reading restarting until the task ends [sprint 5] (test: make test-one T=test/editor_containers_log_restart.rb)
- [x] 6.2 Follow again into the same tab once a restart succeeds after the follow ended [sprint 5] (test: make test-one T=test/editor_containers_log_refollow.rb)
- [x] 6.3 Copy the cursor's record whole into the unnamed register with y [sprint 5] (test: make test-one T=test/editor_containers_log_yank.rb)
- [x] 6.4 Add r and y to the dock and the docs rows [sprint 5] (test: make test-one T=test/editor_containers_log_act_dock.rb)

## 7. Review round 1.1

- [x] 7.1 plan_slice splits a record when its later lines arrive after the plan passed its head (finding: plan_slice splits a record when its later lines arrive after the plan passed its head) [review] (test: make test-one T=test/domain_log_records_continued.rb)
- [x] 7.2 The & placeholder reads the wrapped row, not the source line the token search reads (finding: The & placeholder reads the wrapped row, not the source line the token search reads) [review] (test: make test-one T=test/editor_containers_log_prompt_wrapped.rb)
- [x] 7.3 A filter text over 256 bytes is dropped without a message (finding: A filter text over 256 bytes is dropped without a message) [review] (test: make test-one T=test/editor_containers_log_prompt_long.rb)

## 8. Review round 1.2

- [x] 8.1 The code map does not list the classes this change adds (finding: The code map does not list the classes this change adds) [review] (test: make test-one T=test/docs_log_grep_map_review.rb)
- [x] 8.2 design.md names a LogFilterTask and LogRebuild#watch that are not what the code has (finding: design.md names a LogFilterTask and LogRebuild#watch that are not what the code has) [review] (test: make test-one T=test/docs_log_grep_design_review.rb)
- [x] 8.3 The follow_container_logs row lists only the old keymap.logs keys (finding: The follow_container_logs row lists only the old keymap.logs keys) [review] (test: make test-one T=test/docs_log_grep_keys_review.rb)
- [x] 8.4 The source-line column of a wrapped row is computed three times, and the token scan twice (finding: The source-line column of a wrapped row is computed three times, and the token scan twice) [review] (test: make test-one T=test/domain_log_source_col.rb)

## 9. Review round 1.3

- [x] 9.1 The 2.28 docs say the containers plugin's & prompt uses filter_container_logs (finding: The 2.28 docs say the containers plugin's & prompt uses filter_container_logs) [review] (test: make test-one T=test/docs_log_grep_plugins_review.rb)
- [x] 9.2 A filter the budget stopped leaves its pattern as the last search (finding: A filter the budget stopped leaves its pattern as the last search) [review] (test: make test-one T=test/editor_containers_log_stopped_search.rb)

## 10. Review round 1.4

- [x] 10.1 A dropped filter task leaves its text as the last search when the wanted text returns to the shown filter (finding: A dropped filter task leaves its text as the last search when the wanted text returns to the shown filter) [review] (test: make test-one T=test/editor_containers_log_dropped_search.rb)
- [x] 10.2 source_at answers source 0, a hidden source, for a filtered page that shows no rows (finding: source_at answers source 0, a hidden source, for a filtered page that shows no rows) [review] (test: make test-one T=test/editor_containers_log_empty_view.rb)

## 11. Review round 2.1

- [x] 11.1 A line arriving under a filter is scanned with no charge to the search budget (finding: A line arriving under a filter is scanned with no charge to the search budget) [review] (test: make test-one T=test/domain_log_arrival_cost.rb)

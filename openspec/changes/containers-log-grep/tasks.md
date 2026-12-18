# Tasks

## 1. The record filter on the host (sprint task 1)

- [ ] 1.1 Find a literal in a line by ASCII smartcase and charge the scan to the search budget [sprint 1] (test: make test-one T=test/domain_log_filter.rb)
- [ ] 1.2 Group the page's sources into records and hide the sources a filter drops, with no rows [sprint 1] (test: make test-one T=test/domain_log_records.rb)
- [ ] 1.3 Raise the API to 2.28 and give filter_container_logs, which stores the pattern and fails for a buffer that is no log [sprint 1] (test: make test-one T=test/plugins_container_log_filter.rb)
- [ ] 1.4 Rebuild the filtered page as one paced task, the pattern becoming the last search [sprint 1] (test: make test-one T=test/editor_containers_log_filter.rb)
- [ ] 1.5 Test an arriving line against the filter and append a matching record whole [sprint 1] (test: make test-one T=test/editor_containers_log_filter_follow.rb)
- [ ] 1.6 Stop a pathological pattern at the budget with E363 and keep the page [sprint 1] (test: make test-one T=test/editor_containers_log_filter_budget.rb)

## 2. The & prompt, the readout, and Esc (sprint task 1)

- [ ] 2.1 Open the live prompt with & on the command line, the token under the cursor as its placeholder [sprint 1] (test: make test-one T=test/editor_containers_log_prompt.rb)
- [ ] 2.2 Show the match count at the right of the command line while the prompt is open [sprint 1] (test: make test-one T=test/editor_containers_log_prompt_count.rb)
- [ ] 2.3 Show the filter readout and the filter's keys in the head row [sprint 1] (test: make test-one T=test/editor_containers_log_readout.rb)
- [ ] 2.4 Clear the filter with Esc, reopen it with &, and clear it with an empty & [sprint 1] (test: make test-one T=test/editor_containers_log_clear.rb)
- [ ] 2.5 Add the filter keys to the log tab's dock and the docs rows and the design text [sprint 1] (test: make test-one T=test/editor_containers_log_filter_dock.rb)
- [ ] 2.6 Hold the allocations of the filter keys in the logs scenario of the benchmark [sprint 1] (test: make test-one T=test/editor_containers_log_filter_alloc.rb)

## 3. Jumps between errors and warnings (sprint task 2)

- [ ] 3.1 Scan the kept levels for the next and previous record of a level without allocating [sprint 2] (test: make test-one T=test/domain_log_jump.rb)
- [ ] 3.2 Bind ]e [e ]w [w in the log tab, pausing the follow and saying no more errors at an end [sprint 2] (test: make test-one T=test/editor_containers_log_jumps.rb)
- [ ] 3.3 Add the jumps to the dock, the docs rows, and the head strip [sprint 2] (test: make test-one T=test/editor_containers_log_jumps_dock.rb)

## 4. Open the code a log line names (sprint task 3)

- [ ] 4.1 Read the path and the line of a path:line in a source line, the token under the cursor first [sprint 3] (test: make test-one T=test/domain_log_path.rb)
- [ ] 4.2 Open the file at that line in a new tab with enter and gF, the log tab staying [sprint 3] (test: make test-one T=test/editor_containers_log_open.rb)
- [ ] 4.3 Refuse a line with no path, a path outside the project, and a path that does not exist [sprint 3] (test: make test-one T=test/editor_containers_log_open_refused.rb)
- [ ] 4.4 Add the open keys to the dock and the docs rows [sprint 3] (test: make test-one T=test/editor_containers_log_open_dock.rb)

## 5. Search the whole token (sprint task 4)

- [ ] 5.1 Read the token under the cursor, the run of letters, digits, and . : / _ - with brackets and quotes stripped [sprint 4] (test: make test-one T=test/domain_log_token.rb)
- [ ] 5.2 Bind * and # in the log tab to the literal whole-token search, counted and pausing the follow [sprint 4] (test: make test-one T=test/editor_containers_log_token.rb)
- [ ] 5.3 Add the token keys to the dock and the docs rows [sprint 4] (test: make test-one T=test/editor_containers_log_token_dock.rb)

## 6. Restart and copy from the log (sprint task 5)

- [ ] 6.1 Restart the tab's container with r, the head row reading restarting until the task ends [sprint 5] (test: make test-one T=test/editor_containers_log_restart.rb)
- [ ] 6.2 Follow again into the same tab once a restart succeeds after the follow ended [sprint 5] (test: make test-one T=test/editor_containers_log_refollow.rb)
- [ ] 6.3 Copy the cursor's record whole into the unnamed register with y [sprint 5] (test: make test-one T=test/editor_containers_log_yank.rb)
- [ ] 6.4 Add r and y to the dock and the docs rows [sprint 5] (test: make test-one T=test/editor_containers_log_act_dock.rb)

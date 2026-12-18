# Design

## Context

The plan has five tasks, all from the user's decision of 2026-12-09 on the containers panel council. `containers-log-view` (archived, #436) gave the log tab: the page (`Domain::ContainerListener::LogPage`, kept per buffer id in `LogViews`), the head row, the follow, the levels, the count, and the `?` dock. This change builds on them; rows and columns are 0-based.

## Decisions

- Five themes, one per plan task in the plan's order, task 1 in two (the host's filter first, then the `&` prompt, the readout, and `Esc`), and a last one for the budgets and the docs. A start applies one theme.
- The load rows hold: by the council's verdict recorded in the archived design of containers-log-view, and the user's answer in the archived deferred change ("raise no row, add no new file"), no file is added under `carat/` and no row of `tools/load_budget.txt` is raised. A new class is nested in the file whose concern it is: the filter's functions and the records in `carat/domain/container_listener.rb` (beside LogWrap, LogLevel, and LogPage, which no domain test of another row loads), its task in `carat/adapters/reading_rebuild.rb` beside LogTask, the request in `ContainerRequests`. The log state stays off `Domain::Buffer`: it is the page's and the head's, kept by buffer id. Each new test has its own row at the figure it loads (`make new-test` writes it), measured on the toolchain of Spinel 26bc71e3.
- The plugin API's minor goes up by one from main's 2.27 to 2.28 with `filter_container_logs(buffer, pattern)`: it stores the pattern on the buffer's page and nothing else (O(1) in the key), failing with a message for a buffer that is not one of the plugin's log buffers. The frame notices a page whose wanted pattern is not the shown one, as it notices a changed width (`LogRebuild#watch`), and starts one paced task (`LogFilterTask`, nested in `reading_rebuild.rb`): a newer pattern cancels the older task, and the task ends with one reload of the rows, so there is no flicker and the buffer stays unmodified.
- A record is a line with a level word (`LogLevel.word_start`) plus the lines after it with none; a line before any level line is a record of its own. The page keeps for each source the first source of its record, and a source the filter hides holds no rows (the page's `starts` and `row_source` already say which row is which), so the cursor, the trim, and the rebuild of a width need no second structure.
- The filter's text is one literal, smartcase on ASCII (any ASCII capital makes it case-sensitive), found by a byte scan; each test is charged the line's bytes times the pattern's length to a `SearchBudget` of `SEARCH`, so at most 10000 lines of 4096 bytes are tested, in slices of the task under the frame's pacing. A pattern the budget cannot pay for stops the task with E363 and leaves the page as it was; lines that arrive during the scan are tested by the filter shown, so none is lost.
- The pattern becomes the last search through `LastSearch#remember` with the literal compiled as a very-nomagic pattern, so the tint, `n` and `N`, and the `[n/N]` count of the log view (by position) work with no new search code.
- Each docs/design.md text lands with the task that makes it true; each key has a docs row and a table-driven test; every delta scenario is named by a test as a `# Scenario` comment.
- Performance: nothing is allocated per key or per frame; the logs scenario of `bench/keys.rb` gains the `&` and filter keys and `make bench-budget` passes. `make metrics-compare` is read against main before the change ends: a write of an instance variable from a parameter costs analysis rounds (docs/spinel-notes.md).

## Risks

- The plan is large; a task that cannot close in a start goes on to the next start, never half done, and a budget that cannot be held is asked about by name, never raised.

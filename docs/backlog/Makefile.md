# Backlog: Makefile

## The analysis budget warns on every build and passes a non-numeric rounds value

- Where: `Makefile:164` (`ANALYSIS_MS` 30000, the figure of task 4.2 of compile-root-cause at d6d4a5f0, down from 45000, against 39.0 s and 92.3 s at #95); `tools/analysis_budget.sh:67` (the rounds test). Periodic quality at 9a92265.
- Why it matters: a warning on every build carries no signal, and a broken figure passes.
- Fix outline: refresh the threshold per root, and refuse a non-numeric value with a case. Queue item `run-budgets-tidy`.
- Also: docs/architecture.md, tools/analysis_budget.sh
- Rechecked: at 13ec4862, the pin of the backlog-sweep delivery: the rounds half is fixed, `tools/analysis_budget.sh` refuses a value that is not digits before it compares (:67 to :73), and docs/architecture.md holds no analysis figure any more; moved here from the sprint file whole, with its Where line pointed at today's lines. Rechecked at d6d4a5f0, the pin of compile-root-cause: the threshold half is fixed, `ANALYSIS_MS` is 30000 (task 4.2, measured: bin/carat.rb analyzes in 24.5 s, the editor tests in 24.0 to 25.7 s, the runner in 69.6 to 77.5 s before its split, the figures in docs/spinel-notes.md), so both halves are fixed and the entry stays only until the planner moves it.
- Category: pipeline
- Added: 2026-11-10

## The finder budget adds about 25 seconds to bench-budget

- Where: `Makefile` (`bench-budget`, `SCENARIO_BUDGETS`), `bench/keys.rb` (`FINDER_FILES`, 10,000).
- Why: the finder scenario builds a 10,000-file fixture for each run, and `--budget` runs it twice at the development flags, which is the longest part of the stage.
- Fix: run the finder budget at a smaller file count through an environment variable of `bench/keys.rb` and keep the full count for `make bench`, after checking that the allocations per key at that count match the full one.
- Also: bench/keys.rb
- Rechecked: at 13ec4862, the pin of the backlog-sweep delivery: still open, `FINDER_FILES` is 10_000 in `bench/keys.rb:162` and `SCENARIO_BUDGETS` runs the finder at 20 and 120 keys; the fix needs the allocations per key at a smaller file count shown equal to the full one, a measured run of the toolchain at the pin, which the delivery has not; moved here from the sprint file whole.
- Category: pipeline
- Added: 2026-11-22

## lh-winbar and n have no allocation budget in bench-budget

- Where: `Makefile` (`bench-budget`, `SCENARIO_BUDGETS`), `bench/keys.rb` (`lh-winbar`, `n` in `SCENARIOS`).
- Why: `make bench` runs `lh-winbar` and `n` now, since `bench/run.sh` runs the names `bench/keys.rb` lists, but no maximum covers them, so a regression in their allocations per key goes unseen; the picker-speed plan's note on the default scenario list asks both to run by default with a budget.
- Fix: record the allocations per key of `lh-winbar` and `n` at 20 and 120 keys and add a maximum for each to `SCENARIO_BUDGETS`, each under twice its figure, with a row in `tools/tools_test.sh` showing that bench-budget fails on a doubled figure, as the rows of the other budgets do.
- Also: bench/run.sh, tools/tools_test.sh
- Rechecked: at the pin of the backlog-sweep delivery: the list half is fixed, `bench/run.sh` runs the names `bench/keys.rb --list` prints; the budget half stands, `SCENARIO_BUDGETS` holds lh-float, finder, palette, grep, reading, and cmdline-tab, and their figures need a measured run of the toolchain, which the delivery has not since it has no installed toolchain; moved here from the sprint file with the entry of the default scenario list, its Where line pointed at today's lines.
- Category: pipeline
- Added: 2026-11-22

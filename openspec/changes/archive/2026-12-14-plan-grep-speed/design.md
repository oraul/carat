# Design

## Context

- main is at 2d472b65 and Spinel is pinned at d6d4a5f0.
- Track A holds compile-root-cause (`docs/sprints/sprint.20261211T110417Z.md`), the gated Spinel bump (`docs/sprints/sprint.20261210T134632Z.md`), and make-test-workflow (`docs/sprints/sprint.20261211T110418Z.md`), in that order.
- The bench's grep scenario (`bench/keys.rb:161`) types `count` then five `<BS>` into the grep picker over 150 files of 1,000 lines. At d6d4a5f0 a key takes about 18 ms and 528.5 allocations; its budget is grep:1100 in SCENARIO_BUDGETS (`Makefile:37`). It was 24.4 ms on 2026-12-05.
- `Grep#search` (`carat/plugins/finder/grep.rb:181`) narrows from the last results only when the new query adds to the last terms (`narrows?`, `:740`). A backspace widens the query and rescans from the first stored line, up to LINE_BUDGET.
- `HandleKey#paste` (`carat/use_cases/handle_key.rb:212`) gathers pasted characters in normal and visual mode and `end_paste` (`:193`) puts them once. In the command-line mode (`:224`) each character calls EditCommandLine, which runs PreviewSearch, and follow, which runs `PluginHost#follow_prompt` (`carat/use_cases/plugins/plugin_host.rb:243`) for a picker.

## Decisions

- One sprint with two tasks, by the user's decision. Task 1 (grep) comes first and task 2 (paste) second, in the order the user asked for them. The sprint is not split.
- No security item is in the request, so none comes first.
- Task 1 measures before it changes anything. The memo of the last queries' results is the hypothesis from reading the code, not a decision. The task makes the change its figures support, and its design names those figures by part: typing apart from backspace, and the scan, rank, row building, and render.
- Task 2's fix follows the normal-mode path already in the code: gather at `paste`, apply at `end_paste`. EditCommandLine already takes a string. A pasted newline or tab stays dropped, so a paste never runs the command.
- The bench's `encode` (`bench/keys.rb:250`) wraps each pasted code in its own marks. So the paste scenario writes one bracketed chunk of its own, as a terminal sends it.
- Budgets only ever go down. Grep's is lowered to its measured figure if it fell. The new paste scenario gets a budget set at its figure after the fix. Every other scenario's budget holds, and no test is skipped or loosened.
- The sprint goes last on track A and starts only when the user asks. `docs/queue-feature.md` holds track A's order, but it is at its budget of 6,976 bytes, so the order is recorded in the sprint's Decisions line and here and the queue is not touched.
- No item moves: no backlog entry, queue line, or deferred entry holds this work.

## Risks

- A memo of search results could show stale results after the file set changes. Task 1's test covers a file added, changed, and dropped.
- Gathering a paste in the command line could hide a character from the prompt until PASTE_END. The input controller sends PASTE_END after every read's keys, so the text appears in the same frame. Task 2's tests compare the final text, cursor, and results with typing.
- Task 2 touches `handle_key.rb` and the bench, and task 1 touches `grep.rb` and the bench. Both are in the same sprint, so they never meet in parallel deliveries.

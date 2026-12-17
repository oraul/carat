# Design

## Context

- main is at 2dbe9675 (the gated Spinel bump, #427) and Spinel is pinned at 22c7b3d3, the toolchain of the worktree. The plan's figures were measured at d6d4a5f0 and its Where lines cite main at 2d472b65; every Where line is read again below and every before figure is measured again at 22c7b3d3, on this machine (four cores), each figure naming its pin.
- The plan is `openspec/changes/grep-speed/plan.md`, two tasks in the user's order ("And the plan grep after the bump", 2026-12-14): the grep picker per key (plan task 1, `[sprint 1]`), then the paste into the command line (plan task 2, `[sprint 2]`). Both are speed changes: no editor behavior changes, the rows, their order, the text, the cursor, and the highlights stay what they are, so the change holds no delta spec (`skip_specs: true`).
- The tasks run in three themes by the code they touch, one contributor start a theme, each test first: the memo of the grep search (tasks 1.1 to 1.4), the paste of the command line (task 2.1), the bench scenario of the paste (tasks 3.x). The figures of the design are checked by the groups of one new script, `tools/grep_speed_test.sh`, run as rows of `tools/tools_test.sh`, as `tools/verify_speed_test.sh` was for its change; the carat code is checked by `make test-one` rows.

## The user's decisions for this change

- The order: the plan after the bump, which merged (#427, main 2dbe9675, SPINEL_REF 22c7b3d3).
- No budget, ratio, cap, or guard is raised: SCENARIO_BUDGETS, ALLOC_BUDGET, ANALYSIS_*, the escape ratchet, and the 600 s guard stay as they are; a budget is only lowered to a measured figure. No test is skipped, disabled, or loosened, and no assertion is lost. Code this change adds or edits is typed for `--strict-rbs` and keeps the escape ratchet (`tools/escape_budget.txt`): it adds no `untyped`.
- A test that runs spinel or spin puts the toolchain on its own PATH (`PATH="${PREFIX:-$root/tmp/.toolchain}/bin:$PATH"`). Nothing is written to the main checkout's `tmp/.toolchain`, `tmp/.spinel`, `tmp/.spinel-newest`, or `tmp/.toolchain-newest`; the worktree's `tmp/.toolchain` and `tmp/.spinel` are links to the main checkout's, read only. Scratch files live outside the worktree; work set aside never uses a bare `git stash`. The default awk is mawk (gawk is at /usr/bin/gawk and the awk alternative is never switched), so a script that needs an awk feature mawk lacks does not use it.
- Nothing is sent to Spinel or its maintainers: no issue, pull request, comment, patch, or report.

## Where the plan's lines are at main 2dbe9675

Read again at 2dbe9675; the lines that moved since 2d472b65 are marked.

- carat/plugins/finder/grep.rb: LINE_BUDGET :39, search :181, narrows? :740, rank :767 (all as the plan has them), split_terms :698, line_score :716, measure :681, row_text :251, build_row :288.
- bench/keys.rb: the grep scenario :161, GREP_FILES :165, GREP_LINES :166, encode :250, press :262 (as the plan has them).
- Makefile: SCENARIO_BUDGETS :37 (as the plan), bench-budget :606 (the plan says :460), profile :620 (the plan says :474), metrics :612.
- tools/metrics.sh: DEFAULT_SCENARIOS :45, grep among them.
- carat/use_cases/handle_key.rb: end_paste :193, paste :212, the command-line branch :225 (the plan says :224), follow :241.
- carat/use_cases/edit_command_line.rb: call :22, the PreviewSearch call :32. carat/use_cases/plugins/plugin_host.rb: follow_prompt :243. carat/adapters/input_controller.rb: PASTE_END after a read's keys :275. carat/adapters/key_decoder.rb: encode wraps one pasted code :71, the paste decode :199 to :224. carat/adapters/screen_presenter.rb: ENTER :40. carat/domain/key.rb: PASTE_END :57, PASTED :62.
- The tests the new ones sit beside: test/editor_grep_cut_allocs.rb, test/editor_grep_row_cache.rb, test/editor_finder_grep.rb (grep), test/editor_cmdline_edit.rb, test/editor_insert.rb (the paste rows are there, not in test/editor_normal.rb, which holds the one about waiting keys), and test/use_cases_plugin_files.rb (the live prompt that counts each change of its text).

## What the code does (read at main)

- Grep#search splits the query into terms, and when every old term lies inside a new one (narrows?) it checks the kept matches again and continues the scan where the last search stopped, with the budget the kept matches leave; any other query, a backspace included, scans from the first stored line, up to LINE_BUDGET (30,000) lines. So every key checks about 30,000 lines (typing: the kept matches plus new lines; widening: 30,000 from the start), and the work of the key before is dropped, since `@found` is replaced by a new array on every search and nothing reads the old one again.
- A query that widens is always one the picker searched a key before when the user typed it by a backspace: the terms the old search narrowed from. That is the memo: the state a narrowing replaces (its terms, its matches, how far it scanned) kept, a small stack of them, and a backspace to the terms of one of them takes its state back and drops the ones above it.
- Typing a character into the command line while a paste is read: HandleKey#paste calls EditCommandLine for each pasted character and then follow, so PreviewSearch (the `/` and `?` prompt) or PluginHost#follow_prompt (a plugin's live prompt, the finder's pickers) runs once per character; in normal and visual mode the characters are gathered in `@pasted` and put once at PASTE_END (`end_paste`). The decoder drops the keys of a read that follow a paste's end mark (the `@dropping` flag), so nothing typed can come between the gathered text and PASTE_END.

## Grep figures before

Measured at the pin of the worktree's toolchain, on this machine, the benchmark pinned to one core (`taskset`), the grep scenario of bench/keys.rb: 150 files of 1,000 generated Ruby lines and a.rb of 1,000, 151,000 stored lines, the keys `count` then five `<BS>`, 100 keys. The plan's own figures at d6d4a5f0 (about 18 ms and 528.5 allocations per key) were measured on another machine; the allocations are comparable (527.5 here), the milliseconds are not, so every figure of this change is compared with the ones measured here.

- pin: Spinel 22c7b3d3, four cores, 15 GB
- ms per key: 3.67 3.49 3.46
- allocations per key: 527.5
- typed keys: handle 3.24 ms, render 0.47 ms, allocations 572
- backspaces that search: handle 3.25 ms, render 0.48 ms, allocations 483
- backspace to empty: handle 0.02 ms, render 0.37 ms
- scan: 2.3 to 3.5 ms
- rank: 0.02 to 0.06 ms
- rows: 0.00 to 1.40 ms
- render: 0.35 to 0.50 ms

How the figures were taken:

- ms per key and allocations per key: three runs of `bench/run.sh grep` over the binary `make bench` builds (handling plus render, 29,334 bytes per key).
- The typed keys (`c`, `o`, `u`, `n`, `t`), the backspaces that search (to `coun`, `cou`, `co`, `c`), and the backspaces to the empty query: a copy of bench/keys.rb in the scratch directory printing the milliseconds of every key, three runs of 100 keys. A backspace costs what a typed key does, since both check about 30,000 lines. The allocations of a typed key and of a backspace are the means of the five of each in a cycle, counted with `SPINEL_ALLOC_REPORT` over 5, 10, and 15 keys (572 and 483, 527.5 on average): the search allocates few objects, and the rows, styles, and floats of the render allocate most of them, so a change that saves scanning saves milliseconds and next to no allocations.
- The parts of a key: a program of the scratch directory that builds a Grep over the same 151,000 lines and times Grep#search (the scan is the whole of it but the rank), Grep#rank sent apart, and 50 calls of row_text, over three rounds of the keys of the scenario; the render is the frame's. The scan is about 85 percent of a key. A row is built once for its columns and kept, so only the rows a key shows for the first time cost.

What this says: half of the keys of the scenario are backspaces, each rescanning 30,000 lines for results the key before computed. A memo of the last results turns those 40 scans of 100 keys into a restore and a rank, about 3.3 ms off each of them, while the 50 typed keys keep their scan (the line budget and its results are the search's own, and stay as they are).

## Grep figures after

Measured the same way as the figures before, on the tree with the memo (tasks 1.2 and 1.3), at the same pin, on the same machine, the benchmark pinned to one core.

- pin: Spinel 22c7b3d3, four cores, 15 GB
- ms per key: 2.23 2.28 2.10
- allocations per key: 527.5
- typed keys: handle 3.10 ms, render 0.47 ms, allocations 572
- backspaces that search: handle 0.54 ms, render 0.46 ms, allocations 483
- backspace to empty: handle 0.02 ms, render 0.37 ms
- scan: 0.01 to 3.53 ms
- rank: 0.02 to 0.12 ms
- rows: 0.00 to 1.82 ms
- render: 0.35 to 0.50 ms
- budget: grep 528 in SCENARIO_BUDGETS, from 1100

What this says:

- A key of the scenario takes 2.2 ms against 3.5 ms (about 1.6 times as fast): the 40 backspaces that search take 1.0 ms with their render, 0.54 ms of handling, against 3.7 ms, and the 50 typed keys keep their scan of 3.1 ms, since the memo reuses results and the line budget of a narrowing is the search's own. The scan column of a backspace is the restore of a kept state, 0.01 to 0.03 ms (a copy of the matches of the first 30,000 lines), and what is left of its 0.54 ms is the rank (0.02 to 0.12 ms), the float and style updates, and the first build of the rows a screen shows for the first time.
- The allocations per key are the same to the object, 527.5 and 29,334 bytes: a restore makes the one array of matches a search from nothing makes, takes the terms the query's split already made, and cuts the kept lists in place (a first version that sliced the kept lists afresh allocated 530.2 per key, and was changed for that). The budget is lowered to one above the figure, 528, as the finder's is one above its own; it was 1100, and no other scenario's budget changes.
- The rows, their order, and the counts of every key are those of a search from nothing: the test of task 1.2 asserts it for typing, backspace, and a query typed again, within the line budget and past it, and the existing grep tests, among them the spec's scenario that a backspace starts the search again with the counts marked, pass as they were.
- Not changed, and left for the user: a typed key still checks about 30,000 lines (the kept matches and new lines up to the budget), so the 50 typed keys of the scenario are the 3.1 ms; making a narrowing faster would change which lines a key checks, which the spec fixes (`Each key searches a bounded number of lines`).

## Theme 1: the memo of the grep search

Grep keeps, besides the state of the last search (`@terms`, `@found`, `@scanned`), the states a narrowing replaced, up to PAST = 8 of them, held flat in five arrays of its own (the terms of every state one after the other and where each state's end, the matches the same way, and the scanned count of each), since Spinel pins no list of lists of integers. A state is copied once, when a narrowing replaces it, and copied once when it is taken back, a few microseconds against a scan of 30,000 lines.

- A search whose terms narrow the last search's, and are not the last search's terms, first keeps the last state, dropping the oldest when PAST are kept.
- A search whose terms are the terms of a kept state (a backspace to a query searched a key before) takes that state back, drops it and every state above it, checks no line, and ranks.
- Any other search, one that neither narrows nor repeats a kept query, drops every kept state: a widening to a query the stack does not hold scans from the start as it does today.
- A file added (`add_file`) or a new listing (`start`) drops every kept state, so a backspace never serves rows of the files as they were: the picker builds a new Grep when it opens, and while the files stream in, grow searches again under the typed text.
- What a backspace shows is exactly what a search from nothing shows, over the line budget too, so the spec's scenario (a backspace starts the search again, 30,000 lines checked, the counts marked with `+`) and the grep tests that assert it stay as they are. A kept state holds every match of the lines it scanned in line order (a narrowing checks the kept matches again and continues the scan, so its matches are those of all its lines), and a narrowing goes on past the first LINE_BUDGET lines, where a search from nothing stops, so a state is taken back with the matches of its first LINE_BUDGET lines only (a prefix of its matches, since they are in line order) and its scanned count cut to that: its rows, their order, and its counts are those of the search from nothing, and typing on from it narrows as it does from one.
- Grep#checks counts the lines a search checked (the kept matches checked again and the lines scanned), so a test can say that a backspace checked none. It adds no `untyped`, and the memo touches no other method's signature.

The tests (theme 1): a Grep over a small corpus (every line within LINE_BUDGET) typed `a`, `al`, `alp`, `alph`, `alpha`, then backspaced to `a`: at each key its rows and counts equal those of a new Grep searched for that query alone, and each backspace checks no line; two terms, a query that changes (not narrowing), a query typed again after a backspace, and more keys than PAST are in it; a Grep over 60,000 lines (past the budget) typed `a`, `ab`, `abc` and backspaced to `ab` and `a` shows what a search from nothing shows and checks no line; a file added after the typing, a new listing, and a changed file give the rows of a search from nothing and check lines again.

## Theme 2: the paste of the command line

In the command line mode HandleKey gathers the pasted characters of a read, as normal mode does, and at PASTE_END gives EditCommandLine the whole text once and follows once, so a paste of N characters runs one PreviewSearch or one follow_prompt. A character that cannot be inserted (a pasted newline or tab, which stay dropped so a paste never runs a command, and a character the key code does not print) is left out of the gathered text as today. EditCommandLine already takes a string and puts it at the cursor, so a paste in the middle of the line goes where typing the same characters would put it. Keys sent with no paste marks are decoded as typed keys and keep today's path. The text gathered at a PASTE_END is put before anything else and is empty at the next one.

The tests (theme 2): a bracketed paste of 5 characters into the `/` prompt runs PreviewSearch once (counted by a reader of the use case) and ends with the command-line text, cursor, and search highlight typing the same characters gives; into a live prompt it delivers one change (a test plugin counts on_prompt_change) and the finder's grep picker ends with the floats typing gives; a paste in the middle of the line puts the text at the cursor; a pasted newline and tab are dropped; typing searches after every key; keys with no marks keep today's behavior.

## Theme 3: the bench scenario of the paste

bench/keys.rb gets a scenario, `grep-paste`, over the same grep files: one bracketed paste of `Report12` (8 characters; the line `module Report12` of every file holds it, so the picker finds rows and builds its floats, which a string no line holds would not) into the grep picker, then `<C-w>` to clear the prompt (the finder binds `<C-u>` to page up, so it cannot clear it), 100 keys, 50 pastes. The first text tried, `Report1234`, is in no generated line, so it timed a search that finds nothing; it was replaced before any figure below was taken. The scenario's keys name the paste as `paste:TEXT` before the notation of the keys that follow, and `encode` writes it as one bracketed chunk: the keys of the table are encoded one by one, each pasted code in a bracket of its own, so a paste of several characters needs a chunk of its own. Its allocation budget is added to SCENARIO_BUDGETS after the fix, set one above the measured figure (the check fails at the number), the figures recorded here before and after. The time of the scenario has no budget (machines differ); `make metrics` is not changed.

## Paste figures before

Measured at the pin of the worktree's toolchain, on this machine, the benchmark pinned to one core (`taskset`), the grep-paste scenario of bench/keys.rb (the grep picker over 150 files of 1,000 generated Ruby lines, a paste of `Report12` and a `<C-w>`, 100 keys, 50 pastes), on a copy of the tree before the paste fix (commit ae35e366, with the grep memo and the scenario of task 3.1), three runs of 100 keys:

- pin: Spinel 22c7b3d3, four cores, 15 GB
- ms per key: 15.70 15.81 15.83
- allocations per key: 2097.5

What this says: a paste key takes about 31 ms (eight searches of the picker, one per pasted character, each followed by the update of its floats) and a `<C-w>` key about 0.4 ms; 114,197 bytes per key.

## Paste figures after

Measured the same way on the tree with the paste fix (task 2.1) and the scenario, at the same pin on the same machine:

- pin: Spinel 22c7b3d3, four cores, 15 GB
- ms per key: 1.66 1.62 1.62
- allocations per key: 320.5
- budget: grep-paste 321 in SCENARIO_BUDGETS

What this says:

- A key of the scenario takes 1.6 ms against 15.8 ms (about 9.7 times as fast), and allocates 320.5 objects against 2097.5 (17,823 bytes against 114,197): a paste of eight characters runs one search and one update of the picker where it ran eight.
- The same figure, to the object, at 20 and 120 keys (the sizes of make bench-budget) as at 200 and 1,200. The budget is one above it, as the grep's and the finder's are, and no other scenario's budget changes.
- Not changed: the search of one paste still checks up to the line budget (about 30,000 lines, a few milliseconds), the cost of one key of the grep scenario.

## Risks

- A memo of results that outlives a change of the file set serves stale rows: add_file and start drop it, and a test fails if either does not.
- A gathered paste text that is never put (a read that ends without PASTE_END) would lose characters: the input controller sends PASTE_END after every read's keys, and a test types the paste in two reads.
- The grep scenario's allocation budget is lowered only to what the scenario measures after the change (527.5 and below), never raised; every other scenario's budget is held.

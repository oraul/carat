# Design: Glass warm look one

## Tests

Each task has its own test, since the workflow's tdd proves one command per task: a carat task runs `make test-one T=test/NAME.rb`; the tools task runs its own script's test. Rows are written first and fail before the fix; where a sprint file names screen rows, they are checked at 80x24, 120x36, and 160x48, rows and columns 0-based. Existing rows that a behavior change moves are updated in that task's fix commit, never loosened. No task adds an allocation per key; the budgets (lh 21, lh-float 21, finder 382 of 384) hold.

## Synchronized output (theme 1, task 8)

`ScreenPresenter#present` builds one string: `\e[?2026h`, the existing cursor hide, the frame, the existing cursor show, `\e[?2026l`. The two brackets are constant frozen strings (`SYNC_BEGIN`, `SYNC_END`), so a frame costs 16 bytes and no allocation per key. An unchanged frame writes the same bracket around the cursor alone. `LEAVE` ends with `\e[?2026l`, so a frame cut off by an exit never leaves a terminal holding updates. Nothing is ever asked of the terminal: no DECRQM, no `$p` query, no option; a terminal that does not know the private mode ignores it. Tests that compare raw bytes (editor_screen, editor_colorscheme, smoke_editor, drivers_main_loop, the presenter test) are updated once.

## The grid (theme 2, task 1)

docs/design.md gets the grid of the sprint file as a section of its own, and sections 1 (Alignment, Spacing) and 8 (the explorer's width clamp(cols - 87, 24, 36), the gutter's code at x+6, the status bar's drop order, key hints in columns of floor((cols - 4)/n)) are made to agree. tools/glass_warm_grid_test.sh reads the file.

## Gutter, chrome, status bar, splits, message edge, start hints (themes 3 to 8)

Painter constants and placement rules only, no hex. `Window#gutter_width` always adds the sign column and 2 (task 2). `TabBar#paint_tab` and the command line move to col 1 (task 3). `StatusBar` gets a fixed pill, a fixed position field, transient segments entering left of the branch, and one drop order in `fit` (task 4). The horizontal split drops its rule row and a split cell on a winbar row takes the winbar background (task 5). `LinePainter` cuts a diagnostic message so its `…` sits at cols - 2 (task 6). `StartScreen` places keys at the widest key + 2 and the cursor is hidden while it shows (task 7). The hit-enter question and the listing lines above it start on col 1 like every other message-row text, the cursor after it (review round 2).

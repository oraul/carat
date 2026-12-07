# Design: Glass warm look two

## Tests

Each task has its own test, since the workflow's tdd proves one command per task: a carat task runs `make test-one T=test/NAME.rb`, its own new file for the cell rows of the task, never a file another task names. Rows are written first and fail before the fix; the screen rows of the sprint file are checked at 80x24, 120x36, and 160x48, rows and columns 0-based. Existing rows that a behavior change moves are updated in that task's fix commit, never loosened. No task adds an allocation per key; the budgets (lh 26.0, j 27.0, insert 26.0 held, finder 382 of 384) hold, which `make bench-budget` shows.

## The list inset (theme 1)

One row anatomy in every list float: pad, bar, space, text, the text at b+4. The finder's list rows already carry `▎ ` or two spaces in their text; its file preview rows get the two spaces too (the bar column stays empty, as in the grep preview, whose rows carry them already), built once with the rows the host copies; the finder's two box keys per refill are integers now, which pays for the prefix strings in allocations per key. The palette's rows start with two spaces, and its float is barred (`FloatWindow#barred`), so the painter draws the selected row's bar, its own glyph, in the first of them in PmenuMarkSel (a pipe under NO_COLOR and `option.icons ascii`) and not in the padding cell; a text under 8 cells keeps its cells for the label and is not barred. The query (`>` at b+2, text at b+4) and the rows share a column; the columns of a row are counted from the text, so their cut and match marks move by two. The empty sentence of the finder, grep, and palette and the grep hint take the two spaces.

## The hover block (theme 2)

A fenced block of a documentation float (not a reading page) keeps no indent: its text is flush with the prose and its RAISE span covers the code from column 0. The indent stays on the reading surface, whose band draws it from the margin.

## Placement, the depth step, popups, completion, notices, hints (themes 3 to 9)

Painter constants and placement rules only. `FloatWindow#place` and the finder's and palette's box give modal floats row 2, their width and centring; `FloatPainter` dims every backdrop cell in GUIDE on BG under a modal float and draws the depth step in the SHADOW group after the float; a cursor popup places at anchor - 2 and flips by the rule of the grid; the completion takes the finder's frame; notices share one frame; the key hint dock lays its entries in columns of floor((cols - 4)/n).

## Cursor popups (theme 6)

`FloatWindow.anchor_col(edge)` is the spec column of a cursor popup, minus the border and the padding, so the first text column is the cursor's; the hover and the peek float take it from the edge the winborder draws, the blame float of the git plugin, which cannot read the option, uses the bordered value. `FloatWindow#place` keeps the right border of a bordered cursor box at cols - 2 (the box moves left; the borderless completion still follows its cell to the edge, until its own frame in theme 7). The hover and the peek float count the text rows under the cursor as rows - 5 less the cursor row, so a box with its two borders ends on rows - 3 at most, and flip above otherwise. The blame rows pad their label to 9 cells in `BlameReader`, so the values share a column; the float's width follows its widest row.

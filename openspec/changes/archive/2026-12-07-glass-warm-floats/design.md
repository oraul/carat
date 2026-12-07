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

`FloatWindow.anchor_col(edge)` is the spec column of a cursor popup, minus the border and the padding, so the first text column is the cursor's; the hover and the peek float take it from the edge the winborder draws, the blame float of the git plugin cannot read the option, so it asks the host for the frame its border would draw (`Host#float_frame`) and takes `anchor_col` from that edge, so its first text column is the cursor's under `option.winborder none` as under every other style (the bordered value is only the fallback when the host refuses). `FloatWindow#place` keeps the right border of a bordered cursor box at cols - 2 (the box moves left; the borderless completion still follows its cell to the edge, until its own frame in theme 7). The hover and the peek float count the text rows under the cursor as rows - 5 less the cursor row, so a box with its two borders ends on rows - 3 at most, and flip above otherwise. The blame rows pad their label to 9 cells in `BlameReader`, so the values share a column; the float's width follows its widest row.

## The completion frame (theme 7)

`OpenCompletionPopup` frames the menu: a bordered, barred float whose rows start with two spaces, so the painter draws the selected row's bar at b+2 as it does for the palette, the kind at b+4, and the label at b+6 on the word; its column is the word's less the border, the padding, the two cells, the icon, and its space, never under the border's own minimum of 1. The rows the box may take are counted as the hover counts them (a box ends on rows - 3 at most) and the height is cut to them, so the spec's height is the placed one. `ShowCompletionDocs` joins its pane on the menu's right border: the pane has the menu's rows and height (a longer text is cut, a shorter one leaves empty rows), its left border is the menu's right one, and the painter, which draws the lower float first, turns the shared corners into tees; the pane is not drawn when fewer than 24 cells remain before the last column but one, and never goes to the menu's left. The detail's cells carry PmenuExtra tokens built with the rows, only for a menu with a detail; the painter draws a PmenuExtra cell of the selected row in PmenuExtraSel, since the selection moves without a refill.


## The notice frame (theme 8)

`FloatPainter` keeps a box per notice in its key, all of one left and right column, so the presenter's row comparison is unchanged, and paints them as one frame: the width is `min(widest + 4, 60, floor(cols / 2))` (at least 6, so a title fits), the right border on cols - 2. A box is its border row and its text rows (`Notices.rows_of`, one to three); the first border row has the frame's corners, a later one `├` and `┤` of the border style (blank under none and solid), and the last box has the frame's closing row too. The title is the level's icon (`option.icons`, ASCII when plain) on the float layer. `Notices` breaks the text at the last blank that lets a row fit, and the third row of a longer text is cut short of the mark, trailing blanks left out, and ends in a dim `…` (`...` under ascii); the walks are by bytes, so painting allocates nothing.

## The group labels of the key hints (theme 9)

The group labels of the dock already drew regular at 24 bits and 256 colors before this change, so no behavior changes for this task and it is served by 9.1 (`dup-of: 9.1`, one sprint acceptance entry): `PmenuMatch` carries attribute 0 there, and its sapphire (clay) is the whole mark. At 16 colors `PmenuMatch` is bold, a deliberate rule pinned across the theme: bold stands in for tone where the palette has too few colors, as design.md does for table headers. It stays: changing it would reach the finder, the palette, and the popup, which are outside this sprint, and a new group would shift every group id. So the task adds no group and changes no theme row; `test/adapters_hint_group.rb` stays as a regression pin that `make test` runs: it draws the dock at 24 bits and 256 colors, fails when a label cell turns bold, and pins the 16-color exception so it stays explicit.

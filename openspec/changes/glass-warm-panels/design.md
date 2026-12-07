# Design: Glass warm look three

## Tests

Each task has its own test, since the workflow's tdd proves one command per task: a carat task runs `make test-one T=test/NAME.rb`, its own new file for the cell rows of the task, never a file another task names. Rows are written first and fail before the fix; the screen rows of the sprint file are checked at 80x24, 120x36, and 160x48, rows and columns 0-based. Existing rows that a behavior change moves (the explorer at 30 cells and the git panel at 40 at 80 columns) are updated in that task's fix commit, never loosened. No task adds an allocation per key; the budgets (lh 26.0, j 27.0, insert 26.0 held, finder 382 of 384) hold, which `make bench-budget` shows.

## The panel width (theme 1)

The rule is a pure function of the screen's columns, `Layout.sidebar_width(cols)` = clamp(cols - 87, 24, 36): 24 at 80, 33 at 120, 36 at 160, the sidebar's own cells; the layout's 1-cell edge comes on top (25, 34, 37). A plugin cannot read the screen, and its rows are as wide as its window (the explorer pads its git letters to the width, the git panel its two letters), so the rule reaches it as a request: `Host#side_width(side)` (API 2.23) answers a `Response` whose number is the width a sidebar of that side opens at when the plugin asks for the default: the slot's size option (`option.layout.left_width`, `right_width`) when positive, else the rule over the screen's columns. The bottom panel is a height, not a width, and the request fails for it; so does a side that is no side. The base `Host` answers a failure, as `option` does, so a host that cannot answer keeps the plugin's old default (30 for the explorer, 40 for the git panel).

The explorer's and the git panel's own option defaults become 0, "the rule"; a positive value wins as before, the git panel's at least 12. The shipped `plugin.explorer.width` line becomes 0 with them. The git panel in the bottom slot keeps its 40 rows, and the diff keeps `plugin.git.diff_width` 60 (the diff as a split is deferred).

## Side panels and lists (themes 2 to 7)

Painter constants and placement rules only. The presenter's row fills start on the sidebar's edge cell, the bar stays on the cursor row alone in every list, a label is cut with the dim `…` right after its last kept character, and the palette builds its carat-notation keys once when it opens. Each theme states its own design in this file when it starts.

## The row fills (theme 2)

The sidebar's edge cell is a layout separator column, painted after the windows as a blank cell of the sidebar layer. On the sidebar's own text rows it now takes the fill of the cell beside it: the cursor-line layer when that cell holds the cursor row's fill, the selection fill (PmenuLabelSel over the sidebar layer) when it holds a marked row's, the panel tone otherwise, so the highlight runs from the edge cell over the whole panel row, col 0 to w for the explorer, cols - w - 1 to the last column for the right-hand git panel. The header row above the text and the rows below it keep the panel tone. An empty-state row, one dim sentence (a single comment-group token over the whole line), takes no cursor-row fill: it keeps the sidebar layer under the cursor, so it never reads as a selected row. No plugin API changes; the rule reads what the presenter already holds.

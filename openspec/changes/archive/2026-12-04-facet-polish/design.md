# Design

## Context

The sprint file `docs/sprints/sprint.20261202T093540Z.md` holds twelve tasks, each with its tests named in "Accepted when". `docs/design.md` is binding for the look.

## Decisions

- Seven themes, by the code each touches: (1) floats, `float_painter.rb` and the finder's grep title; (2) the frame presenter's separators and diagnostic text; (3) the icon glyphs; (4) the plugin request bounds and the palette tokens; (5) the finder and explorer plugins; (6) key hints and the start screen; (7) `one-accent` and `status-spinner`. A start applies one theme, test first.
- A test command is used by one task, so a task whose rows belong to a file another task also changes gets a new test file made with `make new-test`, named after what it proves.
- Modal floats (task 1): `FloatWindow` gets a mutable `modal` member, false by default, the way `centered` is. `FollowPalette` sets it on the palette's float, and `UiRequests#float_prompt` sets it on the float a plugin attaches to its prompt (the finder and the pick lists), so no plugin API member is added and the API version stays. `FloatPainter#dimming?(floats)` (false under NO_COLOR) tells the presenter, which appends it to the layout key, so opening and closing a modal float repaints every window row. Before the floats are drawn, the painter rewrites the cells of rows 0 to rows - 2 whose group (layer removed, `Highlight.base`) is Normal, LineNr, or a syntax, icon, or markup group, to `IblIndent` (the GUIDE foreground) keeping the cell's layer; blank cells, bars, tabs, and the message row stay as they are. NO_COLOR draws nothing dimmed.
- Titles (task 2): `paint_title` starts at the cell after the corner with a blank before and after; a trailing word that starts with a digit (`2069`, `3/120`) is drawn in MsgDim with the layer of its surface, the rest in the float's title group. A notice title has no count and is only moved to the left.
- Box queries (task 2): `FloatPainter` gains class methods over a key (`box_count`, `box_top`, `box_bottom`, `box_left`, `box_right`, `covers?`) so only it knows the offsets within a `STRIDE` group; `FramePresenter` walks boxes by index with them.
- Grep title (task 2): `Grep L/N`, the matching lines shown over the lines read; the file count leaves the title.
- Docs: `docs/design.md` section 7 loses a row in the commit that closes it, with the sentence that names the closing item.

## Risks

- Every snapshot that holds a float title changes with task 2 (`make snapshots`, the diff reviewed).
- The dim rewrites cells each frame while a modal float is open; it is one pass over the window rows, and only while one is open.

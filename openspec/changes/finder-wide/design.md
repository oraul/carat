# Design

## Context

The sprint file `docs/sprints/sprint.20261209T091142Z.md` has three tasks in the page's order: the box and the list (`finder-wide-box`), the wrap in the host float painter (`float-wrap`), and the paging keys (`finder-page-keys`). The user's decision of 2026-12-09 ("Going with your recommendation", finder option 3) and their words are in the sprint file; this change does not ask again.

The finder (`carat/plugins/finder/plugin.rb`) sizes its boxes in `refresh` from `host.float_frame(true)`: the host's margin, the frame's cells (`box_width(0)`, 4 under a drawn border: border and pad on each side), the shared edge (`edge`, 1), and the depth step (`step`, 1 where drawn). Today `room = min(cols - 2 * margin, MAX_ROOM)` and `split_width` gives the list a third of it.

## Decisions

- Three themes, one per sprint task, in the sprint's order; a start applies one theme. Each theme's rows are written first in a new test and fail before the fix; the existing finder tests whose rows depend on the box are restated in the fix commit of the task that changes them.
- Theme 1 (task 1.1): `MAX_ROOM` goes, so `room = cols - 2 * margin` and `left = margin`, which is column 1 at the host's margin of 1. The list's text width beside a preview is `wL = clamp(P + 2, LIST_FLOOR, min(I - 82, I / 2))` with `I = cols - 10`, the floor winning where the minimum is under it, so the joint stands on `left + wL + 3`. `I` counts the step's cell at every colour depth, so the joint is the same at 24 bits, 256 colours, 16 colours, and under `NO_COLOR`. `P` is the widest path of the whole listing in display cells (`SafeText.cells` of `SafeText.of`), measured once in `open` over `@paths` (the project's files for the finder and grep, so their joints match; the listed buffers; the recent files) and kept in an integer, so no key and no match count measures anything and a resize reuses it. Grep keeps its own path column (a third of its list, giving way before the code column gets fewer than 16 cells), so only the list's width changes for it.
- The preview's text room is what the frame leaves, `room - step - wL - 2 * frame + join`, unchanged; `min(I - 82, I / 2)` keeps it at 80 text cells or more where the screen has them.
- Theme 2 (the wrap): `FloatOptions` gains a trailing `wrap` field, false by default through `FloatOptions.at`, and a plugin API minor above main's when this change delivers; the painter maps each row to a line piece from `window.top` and paints the mark column from offsets, with no allocation per frame, and the finder builds the pieces only on a highlight move. The shared wrap rule is MarkdownText's band rule (`HANG_LIMIT` 24, `WRAP_WINDOW` 16). Its tasks are written in `tasks.md`; its delta specs are written with it.
- Theme 3 (the paging keys): a kept list top (`@top`) replaces `list_top`'s derived one, reset to 0 when the query changes, so `<C-n>` and `<C-p>` scroll only when the highlight leaves the rows; the two keys are two entries of `KEYS`, bound in the finder's prompt alone, so `:` and the palette keep `<C-u>` as `cmdline.delete_line`. Its tasks are written in `tasks.md`; its delta specs are written with it.
- The log sprints (`docs/sprints/sprint.20261209T091140Z.md`, `091141Z`) run in parallel and will most likely merge first. Where this change's text builds on theirs (the section 8 keys line, the logs float in the Centring text, the API minor), the state of main when the work is done and when the branch is pushed decides: text of theirs that is not on main yet is written here so it reads correctly alone and needs only a merge when theirs lands; the API minor is one above main's at delivery. The files of the log sprints are touched only where this change's tasks name them.

## Risks

- The 160- and 200-column rows of the existing finder tests move (no cap, a different list width); each is restated and read, not regenerated blindly.
- `make bench-budget` must stay with the finder at 384 or less and grep under 1100: `P` is read once per open, and the box changes only on a resize or a picker switch, every refill in place.

# Design

## Context

The council (2026-12-09) judged four designs for the containers panel, its logs, and a log grep against the user's day and against `docs/design.md`. A finder section was added when the user found the finder too small. Both judges picked C, the pager tab (9 and 8.5 out of 10). It is the only design that shows the whole error and its 7 stack frames on one screen at 80x24 (exactly 20 rows), and it gives the logs the full width everywhere (77, 117, and 157 text columns at 80, 120, and 160). For the finder they picked option 3: the float spans the screen, the list is as wide as the widest path, and preview lines wrap instead of ending in `…`. The user accepted the recommendation as a whole.

## Decisions

- Three sprints, one file each, in the order the request gives: the log view, then the log grep, then the finder. The council called the first two "two medium sprints". The finder is a third because it touches other code (the finder plugin and the float painter), so its delivery rarely meets the log sprints'.
- The tasks follow the code they touch and the page's parts. Sprint 1 has six: tab place, wrap, follow, levels and count, panel head, `?` dock. Sprint 2 has five: filter, jumps, open path, token search, restart and copy. Sprint 3 has the page's two tasks (the box and list, then the wrap in the host painter), plus the paging keys the user decided.
- The judges' grafts are taken as the page lists them. One choice is named in the files: `?` is the dock in the panel and the log tab, so backward search gives way there. `/` then `N` still searches up. The precedent specialist's `g?` was not chosen.
- The page has two texts for the paging keys: the common "a page (the visible rows)" and the finder section's decided "half a page, floor(list rows / 2)". The decided one wins everywhere. The panel and the log view keep the editor's half-page scroll, and the design.md keys line is written with the half page.
- Each design.md text lands with the task that makes it true. Where a page text names a later sprint's part, the later sprint adds those words: the log tab's filter readout comes in sprint 2, and the finder's lists in the keys line come in sprint 3. The `↪` row joins sprint 1's words for log views with sprint 3's for previews in one sentence.
- Every value, rule, key, and number is copied from the council's inputs into the sprint files, which name no council report. That covers the cells at 80x24, 120x36, 160x48, and 200x50, the wrap rules, the 9-line error record and its 20 rows at 80x24, the panel fixture's columns, the paging sequence, and the border keys. The wrap rows were checked against the rule before they were written.
- Each sprint raises the plugin API's minor by one from main's when it delivers: 2.26, 2.27, then 2.28 in the planned order.
- The later ideas go to the feature Pool as one item, `logs-later`. They are not tasks. The stacked finder list is already a deferred entry, and the Pool line points to it.
- Every Where line gives the lines at planning (f34e1c1). Only plan commits came after f2b7a94, the build the council read.

## Risks

- Sweep eight (`docs/sprints/sprint.20261209T055814Z.md`) runs after these sprints and touches the same files: frame_presenter.rb, plugin_api.rb, show_key_hints.rb, open_scratch, and default.caratrc. It starts from main after them and re-points its entries. Its entry "The hints read only the editor keymap" stays its own.
- Option 3 reverses the honest cut of the preview, the user's choice of 2026-12-07. The user's new words replace it. The `…` stays for names and menus.
- The log page is a host-built projection, the reading view's pattern, and the follow touches the cursor clamp that runs on every closed transaction. The logs scenario in bench/keys.rb and `make bench-budget` hold the allocation budgets.

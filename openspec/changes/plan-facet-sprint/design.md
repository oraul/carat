# Design

## Context

The Facet waves line, Pool item 6 of `docs/queue-feature.md`, names ten items and no more. The queue's history gives some of them backlog headings: the sprint-30 queue gave `float-polish` the float key heading, the sprint-23 plan gave `plugin-ui-tokens` the 4 float span entries, and finder-rows' 3 findings went to `finder-refined`; one more finder heading names `float-polish`'s title work itself.

## Decisions

- One sprint, no split, ten tasks in the user's order, as the request says. The disputed security Low (3) of `plugin-ui-tokens` stays fifth: the user's order wins over security-first ordering, and the Low's own fix, a start column bounded by LONGEST_SPAN on both span paths, landed with plugin-host-lows at 8505506, so the task confirms it with a row instead of reopening it.
- Each task's Entry carries the whole queue line, the item's part of it, the `docs/design.md` text that defines the item, and every folded backlog entry whole, so nothing moved is lost.
- The folded headings move with their items, out of their backlog files in the same commit, so none sits in two places. The token length heading also landed with plugin-host-lows (plugin_syntax.rb:84 cuts it); it moves anyway and its task keeps a row for it.
- Where and Accepted when name the code at HEAD: the float titles that section 7 places in `frame_presenter.rb` at `6bb8f2a` are painted by `carat/adapters/float_painter.rb:341` now.
- `float-polish` takes the left title and dim count; `finder-refined` takes the bottom-border keys and the joined frame, as the design's Finder note names it.

## Risks

- Ten medium items make a large delivery: the contributor's ten starts may not close every task, and what it leaves goes to `docs/sprints/deferred.md` with its whole entry.

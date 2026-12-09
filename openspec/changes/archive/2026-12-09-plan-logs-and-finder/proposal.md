# Proposal: plan the log view, the log grep, and the wide finder

## Why

On 2026-12-09 the user saw the containers panel council's page and answered: "Going with your recommendation". That accepts candidate C, the pager tab, with the judges' grafts, and finder option 3. The user's needs that led there: "I need to see the logs, and they can't be cut"; "Maybe the log can have a grep too"; "The potential of the logs to debug stuff"; keys that can be seen, like the finder's; a finder float that is "so small and not readable anymore" on a laptop screen of 120 to 200 columns; and "I want the ctrl d and u to page up and page down the list please". Today the logs sit in a sidebar of 24 to 36 columns that shows 16% to 22% of their text, the panel names no key, and the finder stops at 140 columns and cuts its preview lines. The deliver workflow delivers sprint files, so this plan writes the work into three.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261209T091140Z.md`, "the logs are whole" (change containers-log-view, branch feature/containers-log-view), six tasks: the logs in a tab named after the container with a head row, every log line wrapped with the faint ↪, the follow anchored to the bottom with pause and G, level marks and tones with the match count, the panel's head with its count and keys and toned states, and `?` opening the key hints dock over a buffer's own keys.
- Add `docs/sprints/sprint.20261209T091141Z.md`, "grep the logs" (change containers-log-grep, branch feature/containers-log-grep), five tasks: the `&` record filter, `]e [e ]w [w`, `⏎`/`gF` on a path:line, `*` and `#` on a whole token, and `r` restart with `y` copying the record.
- Add `docs/sprints/sprint.20261209T091142Z.md`, finder option 3 (change finder-wide, branch feature/finder-wide), three tasks: the float as wide as the screen with the list sized to the widest path, preview lines wrapped by a wrap option of the host's float painter, and `<C-d>`/`<C-u>` moving the highlight half a page.
- Queue the three in order on track A of `docs/queue-feature.md`, right after the Spinel bump and before the deferred sprint. Record the decision in its Decisions, and the council's later ideas as Pool item 9. Three older lines get shorter to stay within the lane's byte budget.

## Out of scope

- Any delivery.
- The later ideas, recorded in the Pool and not planned: K on a JSON line in a float, :Logs since, an error count in the status bar while the log tab is hidden, K on an exited container, two containers side by side, an error sent to a future AI panel, and a name-first or stacked finder list. The earlier out of scope stays: a shell inside a container, Compose, remote hosts, image building.
- Backlog and queue items. No backlog entry or queue line holds these items, so none moves. `docs/sprints/deferred.md` stays as it is.
- Any sprint file already written.

## Impact

- Three new sprint files under `docs/sprints/` and `docs/queue-feature.md`.
- No delta specs (`skip_specs: true`). Each delivery writes the specs for containers, key-hints, search, layout-slots, plugin-windows, and file-finder that its tasks name.

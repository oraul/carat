# Design

## Context

The request names every item: five docs/queue-backlog.md Pool items, the three items of Sprint 33 of docs/queue-feature.md, every entry of docs/sprints/deferred.md, and a containers sprint whose scope the user defined on 2026-12-03, no backlog entry holding it. The facet sprint and the git sprint deliver first, after the architecture-and-map sprint now being delivered.

## Decisions

- Four sprint files, one second apart in the delivery order: security and guards, features, deferred, containers. Each file's Decisions line records the order and its own choices.
- One task per queue item, each item's backlog entries moved into it whole. Duplicates of one finding move together: both entries headed "RISKY_CONFIG omits pager keys", the sprint-4 copy of "InputController calls handle twice", and the two later OSC 11 entries (sprint-26 note 51, sprint-30 note 77), so no copy is left behind.
- skill-guard's backlog entry was deleted with its file in the v1 removal (2573b13); its Entry quotes the queue line and that entry as it stood.
- `ex-range-tidy` leaves docs/queue-backlog.md with ex-files-lows: it was split from an earlier ex-files change and named only headings ex-files-lows also names.
- "### The current row's label is not bold" was already moved into the facet sprint's one-accent; explorer-look cites it and does not move it twice.
- The deferred sprint groups by file: three deliver.js entries in one task, the two AnsiTerminal held-reply entries in one; the SocketChannel write and the runner's counters stay apart because the counters wait on the user's choice of what the editor shows. Checked at HEAD, no deferred entry names only removed v1 code, so none is closed as such; its first task closes the backlog entries that do.
- The containers sprint keeps the user's four tasks and order. The container command names a program, so, as with the language commands, it is read only from the user's file, never a project file; every container process goes through the process and async ports.
- Guard edits land one at a time: skill-guard, then risky-config-pager in the security sprint, then the deferred sprint's message-file guard.

## Risks

- The features sprint's background-theme and the deferred sprint's AnsiTerminal task change the same held reply; the delivery order keeps them apart.
- A guard change runs from origin's main only after it merges, so a matcher that names Skill before the guard judges it would refuse every Skill call; skill-guard lands both in one change.
- The runner's-counters task may be deferred again if the user has not chosen where the counts show.

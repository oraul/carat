# Design

## Context

Three of the four tasks come from the user's request alone, with no queue line or backlog entry: `spinel-bump`, `spinel-notes-recheck`, and `concurrency-facts`. The fourth, `spinel-workarounds`, is one name on Pool item 10 of `docs/queue-feature.md`, and six backlog entries name it as their queue item.

## Decisions

- One sprint, no split, four tasks in the user's order, as the request says: the bump first, since the other three judge facts at the new pin.
- The bump's failures are fixed in carat's code, never by pinning an older Spinel; the Accepted when of task 1 is `make spinel-rev` naming the new commit, the vendored header regenerated with no diff, and `make check` passing at the new pin, with test-build and diagnose seconds recorded as `docs/spinel-notes.md` asks of a bump past 2440954d1.
- `concurrency-facts` records the facts the user checked at 13ec4862 in sections 1, 2.1, 8.4, and 13 of `docs/architecture.md`; the contributor confirms each against Spinel's sources at that commit before writing it, and a fact that does not hold stops the task rather than being written. Carat's concurrency stays threads and queues.
- `spinel-workarounds` is judged after `spinel-notes-recheck`, so a workaround is removed only where the recheck finds its note gone; its Entry carries the whole queue line, the item's part, and the six folded entries whole, so nothing moved is lost.
- Only `spinel-workarounds` leaves Pool item 10; the line keeps its other five items.
- Where names the code at HEAD: the folded entries' line numbers are older (the dispatch calls are now `handle_key.rb:298` and `:323`, the ex range guard `ex_range.rb:52`).

## Risks

- About 2876 Spinel commits may bring more build, test, diagnose, or bench failures than one delivery closes; what a contributor start leaves open goes to `docs/sprints/deferred.md` with its whole entry, and the bump is not merged half done, since the pin and its fixes land together.

## Review round 1

The code review found the sprint's Where lines stale against HEAD: the notes' line numbers for the dated facts (:13 to :16, :25) and the compile-time note (:50) are each one line off, the gateway's and SymbolOutline's reader counts are the old entry's, and only 3 of the 17 `Carat::Json.element` reads of test/lint.rb are named. Tasks 2.1 and 2.2 correct them in the sprint file, with `tools/sprint_refs_test.sh` checking each cited line against the file it cites. The security review found nothing: the diff is documentation and plans.

docs(plan): plan the log view, the log grep, and the wide finder

## Summary

Plans the log view, the log grep, and the wide finder as three sprint files, on the user's answer of 2026-12-09, "Going with your recommendation", to the containers panel council's page. The logs sit in a sidebar that shows about a fifth of their text, the panel names no key, and the finder stops at 140 columns and cuts its preview lines, and the deliver workflow only delivers sprint files; this change plans only and changes no editor behavior.

---

## Changes

- Add docs/sprints/sprint.20261209T091140Z.md, the logs are whole (containers-log-view), six tasks: the logs in a tab named after the container, every line wrapped, the follow anchored to the bottom, level marks with the match count, the panel's head with its keys, and a question mark opening the key hints
- Add docs/sprints/sprint.20261209T091141Z.md, grep the logs (containers-log-grep), five tasks: a record filter, jumps between errors and warnings, opening a path and line, search on a whole token, and restart and copy of a record
- Add docs/sprints/sprint.20261209T091142Z.md, finder option 3 (finder-wide), three tasks: a float as wide as the screen, preview lines wrapped by the float painter, and ctrl d and ctrl u moving the highlight half a page
- Queue the three in order on track A of docs/queue-feature.md, right after Spinel bump two and before the deferred sprint, and record the decision there
- Add Pool item 9 to docs/queue-feature.md for the council's later ideas, and shorten three older lines to stay within the lane's byte budget
- Add the OpenSpec change plan-logs-and-finder with its proposal and design, archived with no delta spec

---

## Testing

- Run sh tools/workflow.sh sprint-check on each of the three new sprint files, the tests of the change's three tasks, and all pass with 6, 5, and 3 tasks
- Run the security review of the worktree diff, which found no issue: the diff holds only docs and OpenSpec files and no code, secret, URL, or email address
- Run the code review of the worktree diff, which left no finding open and added no review task to the change
- Run BASE=origin/main sh tools/gates.sh pr-body on this body, and it passes

---

## Notes

No item leaves a queue or a backlog file, since the work comes from the request alone, and the entries of docs/sprints/deferred.md stay deferred. The later ideas are recorded in the Pool and not planned: a JSON line in a float, a since option for the log command, an error count in the status bar, an exited container, two containers side by side, an error sent to a future AI panel, and a name-first or stacked finder list. Each delivery writes the specs for containers, key hints, search, layout slots, plugin windows, and the file finder that its tasks name.

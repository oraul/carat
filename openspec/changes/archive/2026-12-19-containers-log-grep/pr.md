feat(containers): grep the logs with a record filter and log keys

## Summary

The containers log tab gains a grep: `&` filters the log by record with the token under the cursor as its placeholder, `]e` `[e` `]w` `[w` jump between errors and warnings, enter and `gF` open the file a `path:line` names, `*` and `#` search the whole token, and `r` and `y` restart the container and copy the record. This is the second part of the containers panel work, built on the log tab of the first part, so a request id or an error with its whole stack trace is found by key and no longer by eye.

---

## Changes

- Add the record filter: `&` opens a live prompt on the command line, a record being a line with a level and the lines after it with none, shown whole when any of its lines holds the text (one ASCII smartcase literal), with matches tinted, `n` and `N` with the count, the follow going on inside the filter, and `Esc` clearing it.
- Add the host request `filter_container_logs(buffer, pattern)` and take the plugin API from 2.27 to 2.28; it stores the pattern, the page rebuilds as one paced task under the search budget, and a pattern the budget cannot pay for stops with E363 and leaves the page as it was.
- Add `]e` `[e` `]w` `[w`, an integer scan over the kept levels that walks the shown records inside a filter and says no more errors or no more warnings at an end.
- Add enter and `gF` on a log line with a `path:line` to open that file at that line in a new tab, the log tab staying, with refusals for a line with no path, a path outside the project, and a path that does not exist.
- Add `*` and `#` in the log tab to search the whole token under the cursor as a literal, which a wrapped token reads from its source line.
- Add `r` to restart the tab's container, following the logs again into the same tab after a restart of an ended log, and `y` to copy the cursor's record whole into the unnamed register.
- Show the filter readout and the keys in the head row, and list every new key in the dock of the log tab, the docs rows of docs/actions.md and docs/plugins.md, and docs/design.md.
- Fix the findings of the reviews: a record kept whole when its lines arrive after its head, the `&` placeholder read from the source line, a message for a filter over 256 bytes, the last search put back when a filter stops or is dropped, no hidden source read in a log view a filter emptied, and a line arriving under a filter scanned at a capped cost.
- Document the classes of the change in docs/codebase-map.md and the containers and plugin-host delta specs; the new classes are nested in existing files, so no file is added under carat and no row of tools/load_budget.txt is raised, each new test having its own row.

---

## Testing

- Run the tdd proof of every task of the change, test first, each failing test red before its fix and green after, all confirmed at the head.
- Run make docs-lint, all checks pass.
- Run the security review of the diff against main in several rounds, the findings of each round fixed test first, the last round with no finding: the security review found nothing open.
- Run the code review of the diff against main in several rounds, twelve findings in all, each closed by a task of its own with a red test, the last round with no finding: the code review found nothing open.

---

## Notes

The load budget holds by the council's verdict recorded in the archived design of containers-log-view and the earlier answer in the archived deferred change: no file is added under carat, the log state stays off Domain::Buffer, and no row of tools/load_budget.txt is raised. The plan counts the council's error record as 9 lines, but the Completed 504 line holds a level word and opens a record of its own, so the copy of that record holds 8 lines; the design says so. Out of scope and left for later: K on a JSON line in a float, a since filter, an error count while the log tab is hidden, K on an exited container, two containers side by side, a shell inside a container, Compose, remote hosts, and image building.

# Design

## Context

The request names ten backlog files, 377 entries: docs/backlog/docs/codebase-map.md.md (73), carat/adapters/json_rpc_language_gateway.rb.md (63), _general.md (61), Makefile.md (43), docs/architecture.md.md (30), carat/use_cases/handle_key.rb.md (30), CLAUDE.md.md (22), carat/domain/keymap.rb.md (21), carat/domain/buffer_list.rb.md (17), and bench/run.sh.md (17). The architecture sprint rewrites the map and the architecture, the tools sprint edits tools/rules.sh and tools/tools_test.sh, and the security sprint changes the gateway's path_of, HandleKey's paste and step, and runs the benchmark, all before this sprint delivers on track A, so the triage happens at delivery.

## Decisions

- One sprint file, 10 tasks, one per backlog file, in the user's order, no split. Within each task the security entries come first (the gateway 3, the Makefile 2, bench/run.sh 1, the general file 1, which names only the retired docs/backlog.md).
- Each Where line gives the file's lines at planning (522f852) and the lines the entries cite, so the delivery knows where to look; it re-points every live entry against main at delivery.
- Every entry moves whole into its task's Entry, so the ten backlog files are left empty and are removed. A script checked that every line of every file below its title is in the sprint file, indented, before the removal.
- Queue items were matched by their sprint-32 sweep note numbers, which the entries carry: `tools-bugs` (Makefile:209, sprint-26 note 1, its last part) leaves the queue, its line in task 4's Entry; `bench-scenarios` keeps sweep 88 (bench/profile.sh), `tools-lows-c` keeps 49, `plugin-host-tidy-b` drops 37, `domain-names-tidy` drops 11, `keymap-grammar-tidy` drops 9, `map-currency` keeps 65 (its 19 went to the tools sprint with docs/backlog/tools/gates.sh.md), `testing-tidy` drops 78, `lsp-gateway-split` keeps 44.
- The gateway entry "## Definition target paths keep decoded control bytes" names `bidi-controls` as its owner, but that feature Pool line names no gateway part, so it stays; the same defect is the security sprint's task 5, so task 2 closes the entry citing that sprint's row when it fixed it.
- The security sprint's task 4 moved two HandleKey headings already; their duplicates left in the file are closed in task 6 citing its rows when it fixed them.
- The keymap's sprint-14 tidy entry also names frame_presenter.rb and process_runner.rb, which this sweep leaves out; their parts move to those files' backlogs.
- The general file's live entries tied to one file may be fixed or moved to that file's backlog, as the user allowed; one tied to another file of this sprint is fixed here, since those backlog files are removed.
- The deferred sprint's task 1 named the kept backlog files outside tools/; it is narrowed to exclude these ten, its Entry unchanged.
- docs/spinel-notes.md cited `docs/backlog/Makefile.md` in backticks, which docs-lint checks as a path; it cites the sprint file now.
- tools/workflow_test.sh's v1-records row checked that CLAUDE.md.md, Makefile.md, and _general.md stay; all three are removed, so it checks the backlog files of frame_presenter.rb and process_runner.rb, which the user left out on purpose; the tools/tools_test.sh case running the group is renamed, as the cases gate asks of a changed tool script.

## Risks

- The sprint file is large (377 entries, about 285 KB). The contributor reads it from disk task by task, and a deferred task's whole entry goes to docs/sprints/deferred.md, so nothing is lost if a task is left.
- The architecture sprint, being delivered now, cites the map and architecture backlog files without moving them; its delivery finds their entries in this sprint file, and an entry it closes is closed here as fixed by it.

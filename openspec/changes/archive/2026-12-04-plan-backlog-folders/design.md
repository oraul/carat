# Design

## Context

The backlog holds 298 files at planning (2e10ebe). The request leaves out the 30 files of the plan-backlog-sweeps run's file sweeps (their sprint files were not on main when this plan started, so the list in the request was used) and 33 files held until Glass warm round 2 merges. The other 235 files, 439 entries, go into three folder sweeps whose folders the request names.

## Decisions

- Three sprint files, one second apart, each task one folder, or part of a large folder split by file name: carat/domain into a to g, h to q, and r to z; test into a to d (adapters_, domain_, drivers_) and e to z. The request counted sweep six as 14 tasks; the repository root's two files, carat.rb and README.md, are one task each to make that count.
- Each task's Where gives every source file's lines at planning and the lines its entries cite, found by script; its Accepted when asks every entry closed as gone, re-pointed, or fixed with a row that fails first, the security entries first, and a look-changing entry recorded in docs/sprints/deferred.md for after round 2.
- Every entry moves whole, indented two spaces in its task's Entry under a "From FILE (N):" line. A script checked that every line of every moved file below its title is in the sprint files, before the files were removed; each file is in exactly one task.
- Queue items were matched by the sprint-32 sweep note numbers the entries carry, and by the queue names they cite: `insert-copy` (plugin_events.rb, last_change.rb), `bench-scenarios` (88, bench/profile.sh), `map-currency` (65, docs/plugins.md), and `lsp-gateway-split` (44, hover_request.rb) leave; the rest are narrowed. The Pool numbers in the sprint files are those at planning.
- `docs/queue-feature.md` was 8 bytes under its budget of 6,976; the long order bullet is condensed to the tracks and their sprint files, and the duplicate track B sentence of the track D bullet dropped, to fit the folder sweeps bullet.
- `tools/readme_rewrite_test.sh`, run by make tools-test, read docs/backlog/README.md.md and docs/backlog/docs/conventions.md.md, which this plan removes; its entry reader drops a sprint Entry's two-space indent and its two groups read the sweep sprints, checking the entries' text and location lines as before and that the two backlog files are gone.
- The deferred sprint's task 1 is narrowed as the file sweep plan narrowed it, its Entry unchanged.

## Risks

- The sprint files are large (about 140 KB each). The contributor reads them task by task, and a task left unfinished goes whole to docs/sprints/deferred.md.
- The plan-backlog-sweeps run edits the same queue files; whichever merges second resolves the queue lines against the other.

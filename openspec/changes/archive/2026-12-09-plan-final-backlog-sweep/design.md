# Design

## Context

At planning (f2b7a94), `docs/backlog/` holds 33 files and 246 headings. These are the files the hold listed in `docs/queue-backlog.md`. The request estimated about 270 entries, but the files hold 246. All 33 source files exist on main. The first sweep's ten backlog files are no longer on main, because its plan moved them into its sprint file, so this plan has nothing of theirs to touch. Sweeps two to seven already hold every other backlog file.

## Decisions

- One sprint file, as the request asks. No file is too large for one task: the largest, frame_presenter.rb, has 41 entries.
- 18 tasks. The twelve files with nine or more entries get a task each. The small files are grouped by folder: the finder, the explorer, the discovery use cases, and the plugin host requests. carat/domain is split into status slots, start art, float window, and diagnostic in one task, and highlight and themes in another. The small rendering adapters share one task. config/default.caratrc and carat/doubles/fake_terminal.rb get one task each.
- Security first. Tasks 1 to 4 hold the security entries: the finder's preview path and rows, grep's format code points, the explorer's names, a server's progress title, and the state directory's link check. Every task fixes its security entries first. docs/compatibility.md comes last, because a code fix that changes a compatibility row writes that row in its own task.
- The recipe of the earlier sweeps applies. Each entry is closed as gone with the removal named, re-pointed at its current lines, or fixed test first. Each task's Where gives every source file's length at f2b7a94, plus the lines its entries cite, found by script.
- The look rule changes now that round 2 has merged. A live entry is fixed to what `docs/design.md` states. Only a fix that needs an unstated look goes to `docs/sprints/deferred.md`.
- Every entry moves whole, indented two spaces under a "From FILE (N):" line. Before the files were removed, a script checked that every line below each file's title appears in the sprint file in order.
- Queue items were matched by the sprint-32 sweep note numbers, the headings and locations they quote, and their original queue lines. An item leaves the queue when its last backlog part moves here and its other parts are in earlier sweeps. Its line is copied whole into one task's Entry, and the other tasks cite it. The other Pool lines stay. Once `docs/backlog/` is empty, every backlog entry they name is in a sprint file.
- Some entries have a twin or a citation in another sprint. The features sprint's task 3 keeps its twin entries, and sweep eight, delivered first, fixes its own. The async and git sprints cited three entries without moving them, so those are held here and close as gone where those deliveries answered them.
- `docs/backlog/.gitkeep` keeps the folder. The docs name it (a backticked path that `make docs-lint` checks), and the v1-records group changes into it.

## Risks

- The sprint file is large (about 215 KB). The contributor reads it task by task, and a task left unfinished goes whole to `docs/sprints/deferred.md`.
- Sweeps two to seven deliver before sweep eight on track A. Sweep two makes its own git_signs and plugin_api.rb parts, which touch the files of tasks 12 and 13, so those tasks start from main after it.

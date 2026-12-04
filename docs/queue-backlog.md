# Queue: backlog

Every fix is accepted with `lh` 26.0, `j` 27.0, `insert` 26.0 held.

## Sprint 33

Drained: both its items were sweeps of workflow v1's own files, removed with it (Decisions).

## Pool

1. `assembly-tidy` (T6, estimated medium, Assembly): `editor_assembly.rb:725` make_state_directories skips a file; `bin/carat.rb:43` close before stop (sweep 17); completion close local, gateway require, config value name, 2 labels; 6 headings.
2. `bench-scenarios` (T1 pipeline defect, estimated small): `bench/profile.sh:27` (88); its bench/run.sh parts (sweep 34, 75, 47, 76) planned into docs/sprints/sprint.20261204T002453Z.md.
3. `tools-lows-c` (T1 pipeline defects, estimated medium): sweep 49; its sweep 4 and 16 (Makefile) planned into docs/sprints/sprint.20261204T002453Z.md, 51 (ci_scope.sh) and 54 (metrics.sh) into docs/sprints/sprint.20261203T225535Z.md.
4. `render-tidy-c` (T6, estimated medium, Presenters): StartArt's 4 headings; illegal bytes as hex markers.
5. `comment-wrap-tidy`, `messages-tidy-b` (T6, estimated small each): batch 3's rest, sweep 6, 39, 58, 62, 77; sweep 5, 40, the history rule in two callers.
6. `design-drift-sync` (T2 user request, docs, estimated small): `docs/design.md` sections 3 and 7, `docs/compatibility.md:527`.
7. `paste-tidy` (T6, estimated medium, Input and idle); `config-trust-tidy` (T3 security Low (4), estimated large, pushed back 5, reason: the user's UI track, critical d carat/domain/config.rb); `plugin-host-tidy-b` (sweep 35, 36, 38, 86, 87; its 37 planned into docs/sprints/sprint.20261204T002453Z.md), `render-tidy-b`, `recent-files-tidy` (T6, estimated medium each).
8. T1 defect (estimated small): `main-docs-lint`.
9. `ci-trust-lows` (sweep Lows 1 to 3, its ci_scope.sh:99 part planned into docs/sprints/sprint.20261203T225535Z.md) (T1, estimated medium, critical b, reason: one guard edit at a time).
10. Sweep-32 groups (T6, estimated medium each; the parts in docs/sprints/sprint.20261204T002453Z.md: 9, 11, 18, 30 to 32, 45, 63, 70 to 73, 78, 83, 85): `domain-names-tidy` (7, 8, 57, 59), `keymap-grammar-tidy` (10), `use-case-dups` (24 to 27, 61, 68, 69, 84), `map-currency` (65; its 19 in docs/sprints/sprint.20261203T225535Z.md), `testing-tidy` (66, 67, 77, 79, 80), `domain-tidy` (12, 13, 20, 22, 28, 29, 33, 41 to 43, 56, 74, 81, 82); `lsp-gateway-split` (44, estimated large).
11. `drivers-lsp-lows-b` (T3 Lows, estimated large, pushed back 9, reason: Device drivers not picked, critical a carat/drivers/disk_files.rb); `config-guards-c`, `-e`, `-f`, `sweep-bugs`, `editing-tidy`, `explorer-sweep`, `cmdline-tidy`, `docs-currency` (T6, estimated medium each); `plugin-api-requests` (T5, estimated large); `plugin-host-move` (T6, estimated large).

## Decisions

- Removed (T2 user request, 2026-11-30, "Remove all v1 things please"): workflow v1 went with its files, and with it Sprint 33's two sweeps of them and the Pool items about its workflows, run state, lanes, briefs, and records: review-record-lows, hand-merge-record, moved-main-resume, lane-guard-lows-d, cache-reuse-b, merge-path-tidy, build-tools-lows, the v1 parts of tools-lows-c and lane-guard-lows-c, the v1 defects of the T1 lists, and the efficiency list. The planner plans from what is left.
- Security first (T0): none; no High or Medium at confidence 8 or above is unfixed.
- Planned (T2 user request, 2026-12-03): `skill-guard`, `risky-config-pager`, `ex-files-lows`, `key-input-lows`, and `lane-guard-lows-c` (its parts left after the v1 removal) into docs/sprints/sprint.20261203T220600Z.md, the security and guards sprint, delivered after the git sprint; `ex-range-tidy` left with them, every heading it named (the ex addresses, ExRange's unread member, GlobalArgs, GlobalMarks#active?, the count ranges) being one of ex-files-lows' and moved with it; the Pool renumbered.
- Planned (T2 user request, 2026-12-03, "put in the plan sprint all tools files in the same sprint"): every entry of the 16 backlog files under docs/backlog/tools/ (236) into docs/sprints/sprint.20261203T225535Z.md, the tools sprint, delivered after the README sprint; `sprint-29-lows`, whose entries are all in those files, left Pool item 6 with them; the tools parts of `tools-lows-c`, `ci-trust-lows`, and `tools-bugs` moved with their entries, the rest of each line kept; `scan-scheme-host` and `ruby-guard` hold no backlog entry, so they stayed, until the next decision.
- Planned (T2 user request, 2026-12-03, amending the tools sprint): `ruby-guard` (tools/agent_guard.sh) into task 1 and `scan-scheme-host` (critical b tools/scan_text.sh) into task 5 of docs/sprints/sprint.20261203T225535Z.md, each with its queue line as its Entry, so Pool item 8 keeps `main-docs-lint`; the user asked to put every tools file in the same sprint, and with no answer within 5 minutes to whether to add these two, the user's standing rule applied the recommendation, add both.
- Planned (T2 user request, 2026-12-04, "per file, these files, one sprint"): every entry of ten backlog files (377), docs/backlog/docs/codebase-map.md.md, carat/adapters/json_rpc_language_gateway.rb.md, _general.md, Makefile.md, docs/architecture.md.md, carat/use_cases/handle_key.rb.md, CLAUDE.md.md, carat/domain/keymap.rb.md, carat/domain/buffer_list.rb.md, and bench/run.sh.md, into docs/sprints/sprint.20261204T002453Z.md, the sweep sprint, delivered after the security sprint; `tools-bugs`, whose last part (Makefile:209) is in Makefile.md, left Pool item 9 with it; `bench-scenarios`, `tools-lows-c`, `plugin-host-tidy-b`, `domain-names-tidy`, `keymap-grammar-tidy`, `map-currency`, `testing-tidy`, and `lsp-gateway-split` narrowed to their parts outside those files.

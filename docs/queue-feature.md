# Queue: features

Folded findings are in `docs/backlog/`. Every feature is also accepted with a docs row, a table-driven test per command, key, and option, and `lh` 26.0, `j` 27.0, `insert` 26.0 held.

## Sprint 33

Drained: its three items planned into docs/sprints/sprint.20261203T220601Z.md (Decisions).

## Pool

1. `sidebar-head-tidy` (T6, estimated medium, Presenters): surface-edges-fix's 4 headings; `frame_presenter.rb:765` repeats `slot.rb:78`, `:715` reads the branch through the status bar.
2. `tab-bar-tidy` (T6, estimated small): "### The tab mark under a focused float"; tab-name-parent's re-scan per width (`tab_bar.rb:213`, sweep note 46) and stale first-tab spec scenarios.
3. `terminal-colors` (T6, estimated medium, Presenters): ui-groups-c's 3 findings: NO_COLOR still writes `38;5;`, 16-color StatusLine and StatusLineDim differ by bold only, `TERM=xterm` read as 256.
4. `explorer-folders` (T2 user request, estimated small): folder colors.
5. `finder-word`, `panel-surface` (T2, estimated small each): 3 headings.
6. `finder-preview-gutter` (estimated small), `grep-finish`, `explorer-filter`, `finder-ranking`, `finder-layout`, `explorer-file-ops`, `search-count` (T2, estimated medium each, pushed back 5 to 9, reason: the user's explorer, terminal, and name-safety items first).
7. `vim-folds-d`, `markdown-reading-e` (T2, estimated medium each, pushed back 5, 9, reason: UI first).
8. Debugger (T2 user request, estimated medium each, pushed back 5, reason: UI first; its async items planned into docs/sprints/sprint.20261202T105008Z.md): `debug-keys`, `debug-breakpoints`, `debug-channel`, `debug-session` (large), `debug-stepping`, `debug-panel`, `debug-console`, `debug-more`.
9. `tree-spike`, `mermaid-spike`, `markdown-preview`, `mermaid-flowchart`, `mermaid-sequence` (T2, estimated medium each, pushed back 8, reason: after the UI track); `lint-panel`, `claude-bridge`, `claude-workflow` (T2, estimated large each; `git-panel` planned into docs/sprints/sprint.20261202T134859Z.md; `dockerfile-support`, `containers-panel`, and `containers-logs` planned into docs/sprints/sprint.20261203T220603Z.md).
10. `vim-increment` (T2, estimated small); `language-any`, `vim-macros-marks` (T2, estimated medium each; `git-push-pull` and `git-diff-blame` planned into docs/sprints/sprint.20261202T134859Z.md).
11. T5 (estimated medium each, pushed back 10, reason: after the UI track): `theme-tuning`, `semantic-highlight` (large), `plugin-protocol-a`, `formatting`, `plugin-protocol-b`, `release-build`, `sample-plugin`, `dogfooding`, `ux-fixes-b`, `definition-tab`, `finder-pickers`, `filetype-rules`, `syntax-definitions`, `syntax-forms`, `syntax-embedded`, `javascript-syntax`, `html-syntax`, `csv-viewer` (large).
12. `bidi-controls` (T3 security Low, estimated small, pushed back 16, reason: its name part is `finder-path-safe`, planned into docs/sprints/sprint.20261203T220601Z.md): sprint-30 sweep notes 34 (finder preview rows), 45 (explorer names, check at HEAD), soft hyphen; `insert-copy` (T4, estimated small).
13. `light-theme-contrast` (T2 user request, estimated small): the light theme's BORDER `#c9cdd9` and SEARCH `#f7e3a1`, the open questions of design section 3.

## Decisions

- Security first (T0): none; sprint-32 review 3 Lows (6), (6), (4), sweep 3 Lows (5), (4), (3), none High or Medium, none disputed.
- 3 features, 3 backlog (T2): items 1 to 3 from Pool 3, 7, 8 of sprint-32's queue, the user's tab and explorer items behind the pushed-back reason delivered (explorer-rows, tab-name-parent).
- Hold (T2 user request, 2026-11-23): lifted entirely on 2026-12-02 (the user's words: "Lift the hold entirely"); the Spinel bump, async, and workflow-fixes sprints merged; the sprint files deliver in this order: docs/sprints/sprint.20261203T120216Z.md (architecture and map, being delivered now), then, by the user's request of 2026-12-03 for a README sprint, docs/sprints/sprint.20261203T223853Z.md (README rewrite), then, by the user's request of 2026-12-04 for a commit guard sprint, docs/sprints/sprint.20261204T092013Z.md (commit guard: the guard refuses a commit subject over 72 characters, and deferred.md's GROUP and area-to-group entries), then, by the user's request of 2026-12-03 for a tools sprint, docs/sprints/sprint.20261203T225535Z.md (tools, every backlog entry of the files under tools/), then docs/sprints/sprint.20261202T093540Z.md (facet design), docs/sprints/sprint.20261202T134859Z.md (git), then, by the user's request of 2026-12-03 for four sprints, docs/sprints/sprint.20261203T220600Z.md (security and guards), then, by the user's request of 2026-12-04 for a sweep sprint, docs/sprints/sprint.20261204T002453Z.md (sweep, every entry of the ten largest backlog files but frame_presenter.rb's and process_runner.rb's), then docs/sprints/sprint.20261203T220601Z.md (features, Sprint 33's three items), docs/sprints/sprint.20261203T220602Z.md (deferred, every entry of docs/sprints/deferred.md), and docs/sprints/sprint.20261203T220603Z.md (containers, from Pool 9); run as tracks (the user's request of 2026-12-04): A, architecture, README, commit guard, tools, security, sweep, deferred; B, facet, features; C, git, containers.
- Aging (T2): `background-theme` and `finder-path-safe` pushed back 6, drawn now.
- Size (T2): medium each, 2 to 3 testable parts in one area; the last two rows under budget (tab-name-parent 561,129 on 2.5M, ui-groups-c 712,345 on 1.2M), no size-up; explorer-rows went over (1,412,911 on 1.2M).
- Placed (T6): ui-groups-c findings as Pool 3; tab-name-parent findings as Pool 2; explorer-rows findings in item 1.

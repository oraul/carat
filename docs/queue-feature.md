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
7. `vim-folds-d` (T2, estimated medium, pushed back 5, reason: UI first; `markdown-reading-e` planned into docs/sprints/sprint.20261204T152748Z.md).
8. Debugger (T2 user request, estimated medium each, pushed back 5, reason: UI first; its async items planned into docs/sprints/sprint.20261202T105008Z.md): `debug-keys`, `debug-breakpoints`, `debug-channel`, `debug-session` (large), `debug-stepping`, `debug-panel`, `debug-console`, `debug-more`.
9. `tree-spike`, `markdown-preview` (T2, estimated medium each, pushed back 8, reason: after the UI track; `mermaid-spike`, `mermaid-flowchart`, and `mermaid-sequence` planned into docs/sprints/sprint.20261204T152750Z.md); `lint-panel`, `claude-bridge`, `claude-workflow` (T2, estimated large each; `git-panel` planned into docs/sprints/sprint.20261202T134859Z.md; `dockerfile-support`, `containers-panel`, and `containers-logs` planned into docs/sprints/sprint.20261203T220603Z.md).
10. `vim-increment` (T2, estimated small); `language-any`, `vim-macros-marks` (T2, estimated medium each; `git-push-pull` and `git-diff-blame` planned into docs/sprints/sprint.20261202T134859Z.md).
11. T5 (estimated medium each, pushed back 10, reason: after the UI track): `theme-tuning`, `semantic-highlight` (large), `plugin-protocol-a`, `formatting`, `plugin-protocol-b`, `release-build`, `sample-plugin`, `dogfooding`, `ux-fixes-b`, `definition-tab`, `finder-pickers`, `filetype-rules`, `syntax-definitions`, `syntax-forms`, `syntax-embedded`, `javascript-syntax`, `html-syntax`, `csv-viewer` (large).
12. `bidi-controls` (T3 security Low, estimated small, pushed back 16, reason: its name part is `finder-path-safe`, planned into docs/sprints/sprint.20261203T220601Z.md): sprint-30 sweep notes 34 (finder preview rows), 45 (explorer names, check at HEAD), soft hyphen.
13. `light-theme-contrast` (T2 user request, estimated small): the light theme's BORDER `#c9cdd9` and SEARCH `#f7e3a1`, the open questions of design section 3.

## Decisions

- Security first (T0): none; sprint-32 review 3 Lows (6), (6), (4), sweep 3 Lows (5), (4), (3), none High or Medium, none disputed.
- 3 features, 3 backlog (T2): items 1 to 3 from Pool 3, 7, 8 of sprint-32's queue, the user's tab and explorer items behind the pushed-back reason delivered (explorer-rows, tab-name-parent).
- Order (T2 user requests, 2026-12-02 to 2026-12-04; the 2026-11-23 hold lifted on 2026-12-02, "Lift the hold entirely"): merged since: #359 to #365; the waiting sprints run as tracks: A, tools (docs/sprints/sprint.20261203T225535Z.md), sweep one (docs/sprints/sprint.20261204T002453Z.md), deferred (docs/sprints/sprint.20261203T220602Z.md), sweeps two to seven, below; B, below; C, containers (docs/sprints/sprint.20261203T220603Z.md); D, below.
- Track D (T2 user request, 2026-12-04, "Both on D now (Recommended)"): docs/sprints/sprint.20261204T152748Z.md, docs/sprints/sprint.20261204T152749Z.md, docs/sprints/sprint.20261204T152750Z.md, in order.
- Glass warm round 2 (T2 user request, 2026-12-05): Glass warm A, every fix, as carat-dark and -light, the blue as carat-blue, adaptive-ruler tables ("Go with your recommendation"); #ded6ca text, a quiet NORMAL pill, bold reading headings ("approve the first 3 please"); no eased scrolling ("About the scrolling, I don't know... it seems buggy sometimes, this is the only exception that I don't want (at least for now)"); Facet renamed Glass warm; design.md opens with its user ("I'm a developer that focus everything in backend and now I'm a lot of time using Claude code terminal and reading a lot of documentation. So I stay a long time seeing the terminal."). B: docs/sprints/sprint.20261205T113100Z.md to 113104Z, Decisions there, then docs/sprints/sprint.20261203T220601Z.md; reading-nav tasks 7 to 9; six bugs deferred.
- Workflow hardening (T2 user request, 2026-12-04, "And about the workflow, put as priority to fix"): docs/sprints/sprint.20261204T180731Z.md goes first, ahead of tracks A to D, once it shares no code with a running delivery; the user's overlap rule: deliveries sharing no code may run together, docs/, openspec/, Makefile, tools/tools_test.sh allowed.
- Sweeps two to four (T2 user request, 2026-12-04, "plan three times the same idea", "For the ones that will affect the glass warmer, set on hold and add other files"): docs/sprints/sprint.20261204T215000Z.md, docs/sprints/sprint.20261204T215001Z.md, docs/sprints/sprint.20261204T215002Z.md, ten backlog files each, on track A in that order after sweep one and deferred; workflow hardening keeps its priority over every waiting sprint; the overlap rule now also allows carat/adapters/editor_assembly.rb, test/lint.rb, bench/keys.rb, and README.md. On hold until Glass warm round 2 merges: the backlog files round 2 touches, listed in docs/queue-backlog.md, left in place as the next sweep's candidates.
- Folder sweeps (T2 user request, 2026-12-04, "Get like at least 10 folders per sprint"): on A after sweep four, in order: five, use cases (docs/sprints/sprint.20261204T221834Z.md), six, core and edges (docs/sprints/sprint.20261204T221835Z.md), seven, tests, docs, specs, CI (docs/sprints/sprint.20261204T221836Z.md); the same priority and overlap rule; `insert-copy` left Pool 12 with its entries.
- Aging (T2): `background-theme` and `finder-path-safe` pushed back 6, drawn now.
- Size (T2): medium each, 2 to 3 testable parts in one area; the last two rows under budget (tab-name-parent 561,129 on 2.5M, ui-groups-c 712,345 on 1.2M), no size-up; explorer-rows went over (1,412,911 on 1.2M).
- Placed (T6): ui-groups-c findings as Pool 3; tab-name-parent findings as Pool 2; explorer-rows findings in item 1.

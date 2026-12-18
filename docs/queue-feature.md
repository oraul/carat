# Queue: features

Folded findings are in `docs/backlog/`. Every feature is also accepted with a docs row, a table-driven test per command, key, and option, and `lh` 26.0, `j` 27.0, `insert` 26.0 held.

## Sprint 33

Drained: its three items planned into the change features (Decisions).

## Pool

1. `explorer-folders` (T2 user request, estimated small): folder colors.
2. `finder-preview-gutter` (estimated small), `grep-finish`, `explorer-filter`, `finder-ranking`, `finder-layout`, `explorer-file-ops`, `search-count` (T2, estimated medium each, pushed back 5 to 9, reason: the user's explorer, terminal, and name-safety items first).
3. `vim-folds-d` (T2, estimated medium, pushed back 5, reason: UI first; `markdown-reading-e` planned into the reading-view look sprint).
4. Debugger (T2 user request, estimated medium each, pushed back 5, reason: UI first; its async items planned into the async sprint): `debug-keys`, `debug-breakpoints`, `debug-channel`, `debug-session` (large), `debug-stepping`, `debug-panel`, `debug-console`, `debug-more`.
5. `tree-spike`, `markdown-preview` (T2, estimated medium each, pushed back 8, reason: after the UI track; `mermaid-spike`, `mermaid-flowchart`, and `mermaid-sequence` planned into mermaid-diagrams); `lint-panel`, `claude-bridge`, `claude-workflow` (T2, estimated large each; `git-panel` planned into the git sprint; `dockerfile-support`, `containers-panel`, and `containers-logs` planned into the containers sprint).
6. `vim-increment` (T2, estimated small); `language-any`, `vim-macros-marks` (T2, estimated medium each; `git-push-pull` and `git-diff-blame` planned into the git sprint).
7. T5 (estimated medium each, pushed back 10, reason: after the UI track): `theme-tuning`, `semantic-highlight` (large), `plugin-protocol-a`, `formatting`, `plugin-protocol-b`, `release-build`, `sample-plugin`, `dogfooding`, `ux-fixes-b`, `definition-tab`, `finder-pickers`, `filetype-rules`, `syntax-definitions`, `syntax-forms`, `syntax-embedded`, `javascript-syntax`, `html-syntax`, `csv-viewer` (large).
8. `light-theme-contrast` (T2 user request, estimated small): the light theme's BORDER `#c9cdd9` and SEARCH `#f7e3a1`, the open questions of design section 3.
9. `logs-later` (T2 user request, 2026-12-09, estimated small or medium each, after the log sprints): K on a JSON line in a float, :Logs since (an API minor), an error count in the status bar while the log tab is hidden, K on an exited container, two containers side by side, an error and its trace to a future AI panel (after `claude-bridge`), a name-first or stacked finder list (the stacked one also in docs/deferred.md).

## Decisions

- Security first (T0): none; sprint-32 review 3 Lows (6), (6), (4), sweep 3 Lows (5), (4), (3), none High or Medium, none disputed.
- 3 features, 3 backlog (T2): items 1 to 3 from Pool 3, 7, 8 of sprint-32's queue, the user's tab and explorer items behind the pushed-back reason delivered (explorer-rows, tab-name-parent).
- Order (T2 user requests, 2026-12-02 to 2026-12-13; the 2026-11-23 hold lifted on 2026-12-02, "Lift the hold entirely"): merged since: #359 to #401; the waiting sprints run as tracks: A, build time (RBS in the order its widening origins measured: rbs-use-cases, rbs-plugins, rbs-adapters, rbs-domain, rbs-tests, rbs-strict), build-repeats beside the last two, root cause, bump three (gated), Makefile; on hold: logs, deferred, sweeps two to eight, below; B, below; C, containers; D, below.
- Track D (T2 user request, 2026-12-04, "Both on D now (Recommended)"): reading-look, reading-nav, mermaid-diagrams, in order.
- Glass warm round 2 (T2 user request, 2026-12-05; the user's words and choices in the palette sprint's Decisions): B: the palette sprint to glass-warm-motion, Decisions there, then features; reading-nav tasks 7 to 9; six bugs deferred.
- Code bands (T2 user request, 2026-12-07, "Nice! So apply the recommendations"): candidate C, every condition; B after look three, before motion and mermaid: the code band sprint.
- Preview (T2 user request, 2026-12-07, "Go on preview B and keep the planner choice"): B with the grafts, grep at thirds; B after code bands, before containers: the preview sprint; D's stack deferred; code bands task 4 keeps 233/230.
- Synchronized output (T2 user request, 2026-12-05, words in look one): task 8, first.
- Workflow hardening (T2 user request, 2026-12-04, "And about the workflow, put as priority to fix"): merged (#371); the user's overlap rule: deliveries sharing no code may run together, docs/, openspec/, Makefile, tools/tools_test.sh allowed.
- Shared tdd command (T2 user request, 2026-12-06, option A): merged; several tasks may share one test file and its command.
- Sweeps two to four (T2 user request, 2026-12-04, the user's words in their Decisions): backlog-sweep-two to backlog-sweep-four, ten backlog files each, on A in order after sweep one and deferred; the overlap rule widened (Decisions there). The files round 2 touched: sweep eight.
- Folder sweeps (T2 user request, 2026-12-04, "Get like at least 10 folders per sprint"): backlog-sweep-five to backlog-sweep-seven, on A in order after sweep four; the same overlap rule; `insert-copy` left Pool 12 with its entries.
- Sweep eight (T2 user request, 2026-12-09, "the last backlog sweep"): backlog-sweep-eight, the 33 held files, on A right after sweep seven, before mermaid-diagrams, glass-warm-motion, and features; the same overlap rule; `sidebar-head-tidy`, `tab-bar-tidy`, `terminal-colors`, `finder-word`, `panel-surface`, `bidi-controls` left the Pool with their entries.
- Logs and finder (T2 user request, 2026-12-09, "Going with your recommendation"): the containers council's C, the pager tab, and finder option 3: containers-log-view, containers-log-grep, finder-wide; the later ideas in Pool 9.
- Spinel bump three (T2 user request, 2026-12-10, "Only a next bump please"): spinel-bump-three, the newest Spinel at delivery, the workarounds it drops, the new support where simpler; after root cause, gated (build-repeats); never an older pin or a raised budget; merged (#427).
- Spinel bump four (T2 user request, 2026-12-17, "Put in the queue to be done after this two tasks the spinel bump"): spinel-bump-four next, gated as three; then use-case-readers-language and its chain.
- Build time (T2 user requests, 2026-12-11, "Let's focus on full RBS"): make-test-workflow, RBS by layer, root cause, Makefile; rbs-domain typed carat/domain/.
- Tools test speed (T2 user request, 2026-12-14, "Please"): tools-test-speed right after plans-into-changes, before make-test-workflow and spinel-bump-three (never two Makefile deliveries at once); cf-solve-notes may run beside it.
- Aging (T2): `background-theme` and `finder-path-safe` pushed back 6, drawn now.
- Size (T2): medium each, 2 to 3 testable parts in one area (sprint 33's measured rows in this file's history).

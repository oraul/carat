# Queue: backlog

Ordered by `docs/goals.md`. Every fix is accepted with `lh` 26.0, `j` 27.0, `insert` 26.0 held.

## Sprint 33

The user's decision of 2026-11-29 (Decisions): after `split-guard-names`, the two large deliveries below, each one delivery, red/green per heading; no feature this sprint, the hold of 2026-11-24 kept.

The user-approved exception (2026-11-24, renewed 2026-11-29): both items are pipeline defect fixes, lifting the one-pipeline limit.

1. `workflow-sweep` (T2 user request, pipeline defect, security entries 6, estimated large, the user-approved exception, critical a .claude/workflows/deliver-change.js). Where: `.claude/workflows/deliver-change.js` and its cases in `tools/tools_test.sh`. Why: the workflow's backlog holds 193 entries, 6 of them security; the run of 2026-11-29 stopped in its plan step on the split guard, which `split-guard-names` fixes. Outcome: each entry fixed or recorded not fixed with the reason in docs/findings/workflow-sweep.md. Accepted when each fixed heading's tools-test case fails at the base and passes at the head, and `make check` passes. User decisions: one delivery (2026-11-29). Backlog: every heading of the delivery workflow's backlog file, the brief carrying them as its work list.
2. `run-state-sweep` (T2 user request, pipeline defect, security Lows (4), (4), (3), (3), (3), (2), estimated large, the user-approved exception, critical a tools/run_state.sh). Where: `tools/run_state.sh` groom, groom_proof, backlog_pick, plan_apply, history, backlog_move, plan_needed, sprint_state, review_due, OUTPUT_SHARE, TIER_PRICES, push_branch, squash_commit, carried_backed, moved_change, merge_main, lane_open, settled_round; cases in `tools/tools_test.sh`. Why: 102 headings left by run-state-backlog-b: 56 not done (a fixed proof takes a carrying branch's commit, Low (4); a real directory at a shared-state path, Low (4); a security note after a later sprint plan skips the planner, Low (3); the untracked sprint marker, Low (3); the listed proof accepts a comma, Low (2)), 46 fixed by #337 without a red/green test. Outcome: as item 1, in docs/findings/run-state-sweep.md; the pinned-git headings weighed against the user's "Remove the pinned git only" (2026-11-23). Accepted when as item 1. User decisions: one delivery (2026-11-29). Backlog: every heading of `docs/backlog/tools/run_state.sh.md`.

## Pool

1. `review-record-lows` (T1 pipeline defect, estimated medium, critical b .claude/workflows/deliver-change.js): the prompt's fixed_in_place; a carried review on the moved line (`deliver-change.js:1248`); reviews rerun after a moved main read all its commits; checked against workflow-sweep's list. Its squash_commit and security-record headings are run-state-sweep's.
2. `ex-files-lows` (T6 security Low (5), estimated medium, area 12, critical a carat/use_cases/files/make_path.rb): `make_path.rb:33` a parent swapped for a link after ResolveInside; `substitute_args.rb:42` dead branch and count reader; `register_count.rb:28`; 5 headings.
3. `assembly-tidy` (T6, estimated medium, area 4): `editor_assembly.rb:725` make_state_directories skips a file; `bin/carat.rb:43` close before stop (sweep 17); completion close local, gateway require, config value name, 2 labels; 6 headings.
4. `hand-merge-record` (T1 pipeline defect, estimated small, critical b tools/run_state.sh): lane-guard-lows, hand-merged as 6f0ecc3 (#328), has no `merged` and no history row.
5. `bench-scenarios` (T1 pipeline defect, estimated small): `bench/run.sh:88` omits lh-winbar, n, cmdline-tab, grep (sweep 34, 75); `:25` no trap (47, 76); `bench/profile.sh:27` (88).
6. `tools-lows-c` (T1 pipeline defects, estimated medium): sweep 4 (`Makefile:213` toolchain-clean removes every lane worktree), 15 (`lane_facts.sh:78`), 16, 49, 51, 52 (`open_pr.sh:138` WAIT_STEP 0 loops), 54.
7. `moved-main-resume` (T1 pipeline defect, estimated small): "A merge refused on a moved main" and "A records change that resumes into the planner".
8. `lane-guard-lows-c` (T1 security Lows (3), estimated medium, critical a .claude/workflows/sprint-planning.js): `sprint-planning.js:293` recordNotes; `tools/spec_validate.sh:20`, gateway path_of; the Notes phase heading.
9. `lane-guard-lows-d` (T1 pipeline defect, estimated small, critical b .claude/workflows/deliver-change.js): `deliver-change.js:428` prose edit refused 1 push (lsp-container-b retro 12).
10. `render-tidy-c` (T6, estimated medium, area 13): StartArt's 4 headings; illegal bytes as hex markers.
11. `key-input-lows` (T6 security Low (4), estimated medium, area 5, critical a carat/adapters/key_decoder.rb): `key_decoder.rb:186`, `handle_key.rb:186`, 24 allocations per key; 11 headings.
12. `ex-range-tidy` (T6, estimated medium, area 12): `:.,+3s`, `:/foo/d`, `:'a,'bd`, ExRange's unread member, GlobalArgs, GlobalMarks#active?, :d and :s count ranges.
13. `comment-wrap-tidy`, `messages-tidy-b` (T6, estimated small each): batch 3's rest, sweep 6, 39, 58, 62, 77; sweep 5, 40, the history rule in two callers.
14. `risky-config-pager` (T1 security Low (3), estimated small, critical b tools/rules.sh): `tools/rules.sh:60`, alone, first.
15. `sprint-29-lows` (T1 security Lows (6), (5), (4), estimated medium, critical a tools/gates.sh); `design-drift-sync` (T2 user request, docs, estimated small): `docs/design.md` sections 3 and 7, `docs/compatibility.md:527`.
16. `cache-reuse-b`, `merge-path-tidy`, `build-tools-lows` (T1, estimated medium each, critical b .claude/workflows/deliver-change.js).
17. `paste-tidy` (T6, estimated medium, area 5); `config-trust-tidy` (T3 security Low (4), estimated large, pushed back 5, reason: the user's UI track, critical d carat/domain/config.rb); `plugin-host-tidy-b` (sweep 35 to 38, 86, 87), `render-tidy-b`, `recent-files-tidy` (T6, estimated medium each).
18. T1 defects (estimated small each): `check-escape-lane-build`, `main-docs-lint`, `scan-scheme-host` (critical b tools/scan_text.sh), `ruby-guard`, `quality-rate-frozen`, `stopped-total-unset`, `resume-tokens-id`, `brief-label-cut` (sweep 21), `self-check-none` (explorer-rows notes 3, 4).
19. `pipeline-lows-b`, `ci-trust-lows` (sweep Lows 1 to 3), `tools-bugs`, `quality-tasks-check`, `security-advisories-record`, `backlog-per-file-b`, `review-trust-lows-c` (T1, estimated medium each, critical b, reason: one guard edit at a time).
20. `skill-guard` (T1, Medium (6), estimated small, pushed back 11, reason: one guard edit at a time, critical a tools/agent_guard.sh); `lane-name-guards`, `groom-findings-refs`, `plan-apply-stale`, `plan-brief-amend`, `plan-cut-first` (T1, estimated small each).
21. Efficiency (T1, estimated small each, pushed back 12, reason: user trims first): `records-bench-skip`, `budget-recalibrate`, `records-queue-lint`, `merge-wait-bound`, `head-drop`, `package-one-start`, `nonblocking-round` (2,038 output on a Low outside its files), `card-once`, `split-at-placement`, `check-scope-skip`, `brief-outcome-only`, `metrics-stage-compare`, `bench-timing-drop`, `check-share` (check 74,957 and merge 75,242 of 334,737 output), `security-zero-cap`, `decision-finding-skip`, `changes-from-diff` (run-state-backlog-b note 6, prtext 12,945).
22. Sweep-32 groups (T6, estimated medium each): `domain-names-tidy` (7, 8, 11, 57, 59), `keymap-grammar-tidy` (9, 10), `use-case-dups` (24 to 27, 61, 68, 69, 84), `map-currency` (18, 19, 30 to 32, 63, 65, 83, 85), `testing-tidy` (66, 67, 77 to 80), `domain-tidy` (12, 13, 20, 22, 28, 29, 33, 41 to 43, 56, 74, 81, 82); `lsp-gateway-split` (44, 45, 70 to 73, estimated large).
23. `drivers-lsp-lows-b` (T3 Lows, estimated large, pushed back 9, reason: area 17 not picked, critical a carat/drivers/disk_files.rb); `config-guards-c`, `-e`, `-f`, `sweep-bugs`, `editing-tidy`, `explorer-sweep`, `cmdline-tidy`, `docs-currency` (T6, estimated medium each); `plugin-api-requests` (T5, estimated large); `plugin-host-move` (T6, estimated large).

## Decisions

- Security first (T0): none; no High or Medium at confidence 8 or above is unfixed, the run state holds no periodic review note.
- User first (T2 user request, 2026-11-29): "finish this split first and after do this two big tasks": `split-guard-names` now, then `workflow-sweep` and `run-state-sweep`, each one delivery; the user's decision overrode the size check (rule 3, large outside the roadmap, 193 and 102 headings) and the sprint rule (3 backlog, one pipeline item).
- Fold (T2 user request): run-state-backlog-c, -d, -e (34 headings each, approved 2026-11-24) become one delivery, `run-state-sweep`, by the user's 2026-11-29 decision of one delivery per backlog file; Pool 1 `workflow-backlog` is `workflow-sweep`, its stopped run's name.
- Order (T2): `workflow-sweep` first, the stopped run (2026-11-29) resumed before a new one; both critical a.
- Estimate (T1): `split-guard-names` medium: the last ten backlog rows ran 445,161 to 1,335,257 total and 44 to 149 minutes, past small's 25 minutes; the last two (large) stayed under 2.5M, so no size up.
- Folded (T1): run-state-trust-lows, base-figures-trust, records-timing-escape, overrun-once, merge-main-pin, review-record-lows' squash_commit and security record, in `run-state-sweep`; tools-lows-c's sweep 14 and 53 and lane-guard-lows-d's OUTPUT_SHARE stay folded there.
- Kept from sprint-32 (T1): groom 17 listed, 2 fixed, 6 merged, 0 gone; 80 sweep entries filed in groups above.
